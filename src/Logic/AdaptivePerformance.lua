local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Adaptive Performance (PotatoeOptimizer > Addon Settings; Retail Only)
--   See Notes.md: adaptive-performance-overview
-------------------------------------------------------------------------------

if ns.isNotRetail then return end

local CVars = ns.CVars
local Adaptive = ns.Adaptive

local MAX_LEVEL = 5

local SAMPLE_INTERVAL      = 1     -- seconds between FPS samples
local WRITE_INTERVAL       = 0.25  -- seconds between staggered CVar writes
local SETTLE_AFTER_STEP    = 5     -- samples ignored after a step change
local SETTLE_AFTER_PAUSE   = 10    -- samples ignored after a loading screen or preset transition

local LOW_RATIO            = 0.90  -- below target * this counts as a low sample
local STABLE_RATIO         = 0.97  -- at or above target * this counts as a stable sample
local HEADROOM_RATIO       = 1.15  -- at or above target * this counts as a headroom sample

local LOWER_AFTER          = 6     -- leaky low-sample score needed to step down
local RAISE_AFTER_HEADROOM = 20    -- consecutive headroom samples needed to step up
local RAISE_AFTER_STABLE   = 60    -- consecutive stable samples needed to step up (capped frame rates)

local BOUNCE_WINDOW        = 45    -- seconds after a step up in which a step back down counts as a bounce
local MAX_RAISE_HOLD       = 8     -- cap on the bounce multiplier for a step's raise requirement

-- Steps live in Data\AdaptivePerformance.lua. See Notes.md: adaptive-performance-steps
local definitions = ns.Data.adaptivePerformanceSteps

local definitionsByKey = {}
for _, def in ipairs(definitions) do
	definitionsByKey[def.cvar:lower()] = def
end

-------------------------------------------------------------------------------
-- State
-------------------------------------------------------------------------------

local level = 0
local held = {} -- [lowercase cvar] = { baseline = raw value, applied = live value after our write, verify, drift }
local writing = false

local sampleTicker, writeTicker
local writeCursor = 1

local settleUntil = 0
local lowScore, stableStreak, headroomStreak = 0, 0, 0
local raiseHold = {}   -- [level] = multiplier on the raise requirement out of that level
local lastRaise        -- { time, from } for bounce detection

-- Never runs alongside Dynamic Render Scale. See Notes.md: dynamic-render-scale-adaptive-exclusion
local function IsEnabled()
	return POTATOEOPT_SETTINGS and POTATOEOPT_SETTINGS.Global_AdaptivePerformance == true
		and POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale ~= true
end

local function Debug(msg)
	if ns.debug then
		ns:Print("Adaptive: " .. msg)
	end
end

-------------------------------------------------------------------------------
-- Step Values
-------------------------------------------------------------------------------

-- The step value in force at `lvl`, or nil when the CVar is untouched at that level.
local function StepFor(def, lvl)
	for i = lvl, 1, -1 do
		if def.steps[i] ~= nil then
			return def.steps[i]
		end
	end
	return nil
end

local function ActiveStep(def)
	return StepFor(def, level)
end

local function Adjust(def, baseline, step)
	if def.mode == "set" then
		return step
	end

	local num = tonumber(baseline)
	if not num then return baseline end

	if def.mode == "cap" then
		return math.min(num, step)
	end

	-- scale: never above the baseline, never below the floor (unless the baseline already is).
	local scaled = math.floor(num * step + 0.5)
	return math.min(num, math.max(def.min or 0, scaled))
end

-------------------------------------------------------------------------------
-- Overlay — See Notes.md: adaptive-performance-overlay
-------------------------------------------------------------------------------

CVars.overlay = function(cvar, value)
	if writing then return value end

	local key = tostring(cvar):lower()
	local h = held[key]
	if not h then return value end

	local def = definitionsByKey[key]
	local step = ActiveStep(def)
	-- Booleans become "0"/"1" so cap/scale can compare them numerically.
	value = CVars:Normalize(value)
	h.baseline = value
	if step == nil then
		-- Mid-way through stepping back up: this write is the release.
		held[key] = nil
		return value
	end

	-- The game may clamp the value; the next sample records what actually landed.
	h.verify = true
	h.drift = nil
	return Adjust(def, value, step)
end

-------------------------------------------------------------------------------
-- Writes
-------------------------------------------------------------------------------

-- True when the CVar changed.
local function Write(def, value)
	return CVars:Set(def.cvar, value)
end

local function WriteHeld(def, h, step)
	writing = true
	local wrote = Write(def, Adjust(def, h.baseline, step))
	writing = false
	h.applied = CVars:Get(def.cvar)
	h.verify = nil
	h.drift = nil
	return wrote
end

-- Brings one CVar in line with the current level. True when a write was made.
local function SyncDefinition(def)
	local key = def.cvar:lower()
	local step = ActiveStep(def)
	local h = held[key]

	if step == nil then
		if not h then return false end
		held[key] = nil
		return Write(def, h.baseline)
	end

	if not h then
		local live = CVars:Get(def.cvar)
		if live == nil then return false end -- not on this client
		h = { baseline = live }
		held[key] = h
	end
	return WriteHeld(def, h, step)
end

local function StopWrites()
	if writeTicker then
		writeTicker:Cancel()
		writeTicker = nil
	end
end

-- Walks the definitions, one real write per tick; no-ops don't use a tick.
local function SyncNext()
	while writeCursor <= #definitions do
		local def = definitions[writeCursor]
		writeCursor = writeCursor + 1
		if SyncDefinition(def) then return end
	end
	StopWrites()
end

local function SyncAll()
	StopWrites()
	writeCursor = 1
	SyncNext()
	if writeCursor <= #definitions then
		writeTicker = C_Timer.NewTicker(WRITE_INTERVAL, SyncNext)
	end
end

-- Puts every held CVar back at once. See Notes.md: adaptive-performance-logout
function Adaptive:ReleaseAll()
	StopWrites()
	level = 0
	for key, h in pairs(held) do
		held[key] = nil
		Write(definitionsByKey[key], h.baseline)
	end
end

-------------------------------------------------------------------------------
-- External Changes — See Notes.md: adaptive-performance-drift
-------------------------------------------------------------------------------

local function CheckDrift()
	if writeTicker then return end
	for key, h in pairs(held) do
		local def = definitionsByKey[key]
		local step = ActiveStep(def)
		local live = CVars:Get(def.cvar)
		if step == nil then
			-- No longer reduced at this level: hand it back.
			held[key] = nil
		elseif live ~= nil then
			if h.verify then
				h.applied = live
				h.verify = nil
			elseif not CVars:ValuesMatch(live, h.applied) then
				-- Seen twice so the external sync has already shown it in the widget.
				if h.drift then
					Debug(def.cvar .. " changed externally to " .. tostring(live))
					h.baseline = live
					WriteHeld(def, h, step)
				else
					h.drift = true
				end
			else
				h.drift = nil
			end
		end
	end
end

-------------------------------------------------------------------------------
-- Controller
-------------------------------------------------------------------------------

local function ResetScores()
	lowScore, stableStreak, headroomStreak = 0, 0, 0
end

local function GetTargetFPS()
	local target = ns.targetFPSDefault
	if CVars:GetNumber("useTargetFPS", 0) == 1 then
		target = CVars:GetNumber("targetFPS", target)
	end
	if CVars:GetNumber("useMaxFPS", 0) == 1 then
		local cap = CVars:GetNumber("maxFPS", 0)
		if cap > 0 and cap < target then
			target = cap
		end
	end
	return target
end

local function IsBackgroundCapped(fps, lowThreshold)
	if CVars:GetNumber("useMaxFPSBk", 0) ~= 1 then return false end
	local cap = CVars:GetNumber("maxFPSBk", 0)
	return cap > 0 and cap < lowThreshold and fps <= cap + 1
end

local function Paused()
	return ns.loadingScreen
		or ns.AddonInit
		or not ns.externalSyncReady
		or ns.zoneChangeTimer ~= nil
		or ns.determineRun ~= nil
		or ns.applyTicker ~= nil
		or ns.batchTicker ~= nil
end

local function ChangeLevel(newLevel)
	local now = GetTime()

	if newLevel > level then
		if lastRaise and lastRaise.from == newLevel and now - lastRaise.time < BOUNCE_WINDOW then
			raiseHold[newLevel] = math.min((raiseHold[newLevel] or 1) * 2, MAX_RAISE_HOLD)
			Debug("step " .. newLevel .. " bounced, raise hold now x" .. raiseHold[newLevel])
		end
		lastRaise = nil
	else
		lastRaise = { time = now, from = level }
	end

	level = newLevel
	ResetScores()
	settleUntil = now + SETTLE_AFTER_STEP
	SyncAll()
end

local function Tick()
	if ns.reset then
		Adaptive:Stop(true)
		return
	end
	if not IsEnabled() then return end

	CheckDrift()

	local now = GetTime()
	if Paused() then
		ResetScores()
		settleUntil = now + SETTLE_AFTER_PAUSE
		return
	end
	if now < settleUntil or writeTicker then return end

	if lastRaise and now - lastRaise.time >= BOUNCE_WINDOW then
		raiseHold[lastRaise.from] = math.max((raiseHold[lastRaise.from] or 1) / 2, 1)
		lastRaise = nil
	end

	local fps = GetFramerate()
	local target = GetTargetFPS()
	local lowThreshold = target * LOW_RATIO
	if IsBackgroundCapped(fps, lowThreshold) then return end

	if fps < lowThreshold then
		lowScore = lowScore + 1
	else
		lowScore = math.max(lowScore - 2, 0)
	end
	stableStreak   = (fps >= target * STABLE_RATIO) and stableStreak + 1 or 0
	headroomStreak = (fps >= target * HEADROOM_RATIO) and headroomStreak + 1 or 0

	if lowScore >= LOWER_AFTER then
		if level < MAX_LEVEL then
			ChangeLevel(level + 1)
		else
			lowScore = LOWER_AFTER
		end
	elseif level > 0 and not ns:InCombat() then
		local hold = raiseHold[level] or 1
		if headroomStreak >= RAISE_AFTER_HEADROOM * hold or stableStreak >= RAISE_AFTER_STABLE * hold then
			ChangeLevel(level - 1)
		end
	end
end

function Adaptive:Start()
	if sampleTicker then return end
	ResetScores()
	settleUntil = GetTime() + SETTLE_AFTER_PAUSE
	sampleTicker = C_Timer.NewTicker(SAMPLE_INTERVAL, Tick)
end

function Adaptive:Stop(discard)
	if sampleTicker then
		sampleTicker:Cancel()
		sampleTicker = nil
	end
	if discard then
		StopWrites()
		level = 0
		wipe(held)
	else
		Adaptive:ReleaseAll()
	end
	raiseHold = {}
	lastRaise = nil
end

function Adaptive:GetLevel()
	return level
end

-------------------------------------------------------------------------------
-- Special Handlers (Referenced by `special` in the Data Definitions)
-------------------------------------------------------------------------------

ns.Apply.SpecialHandlers.AdaptivePerformance = function(entry, value)
	if value == true then
		ns.Apply:UncheckExclusive("Experimental_DynamicRenderScale")
		Adaptive:Start()
	else
		Adaptive:Stop()
	end
end

-------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")

frame:SetScript("OnEvent", function(self, event)
	if not POTATOEOPT_SETTINGS then return end
	if event ~= "PLAYER_ENTERING_WORLD" then return end
	-- Both saved on (from before the exclusion existed): Dynamic Render Scale keeps the CVar it already set.
	if POTATOEOPT_SETTINGS.Global_AdaptivePerformance and POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale then
		ns.Apply:UncheckExclusive("Global_AdaptivePerformance")
	elseif IsEnabled() then
		Adaptive:Start()
	end
end)
