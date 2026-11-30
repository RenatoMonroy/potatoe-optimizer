local ADDON, ns = ...

local CVars = ns.CVars

-------------------------------------------------------------------------------
-- Low-Level CVar Service
--   Every CVar write in the addon goes through CVars:Set so that value
--   normalization, no-op skipping, combat queueing, and error safety are
--   handled in exactly one place.
-------------------------------------------------------------------------------

-- Convert a Lua value to the string form CVars expect.
function CVars:Normalize(value)
	if type(value) == "boolean" then
		return value and "1" or "0"
	end
	return tostring(value)
end

-- Safe read; returns nil for unknown CVars.
function CVars:Get(cvar)
	local ok, value = pcall(C_CVar.GetCVar, cvar)
	if ok then return value end
	return nil
end

-- Numeric read with fallback.
function CVars:GetNumber(cvar, fallback)
	return tonumber(CVars:Get(cvar)) or fallback
end

-- True when the CVar's current value differs from `value`.
function CVars:IsDifferent(cvar, value)
	local current = CVars:Get(cvar)
	if current == nil then return false end -- unknown cvar: nothing to do

	-- Compare numerically when both sides are numbers to tolerate "1" vs "1.0".
	local numCurrent, numValue = tonumber(current), tonumber(value)
	if numCurrent ~= nil and numValue ~= nil then
		return not ns:IsNearlyEqual(numCurrent, numValue)
	end

	return tostring(current) ~= CVars:Normalize(value)
end

-- True when two CVar values are the same, comparing numerically where possible.
function CVars:ValuesMatch(a, b)
	local numA, numB = tonumber(a), tonumber(b)
	if numA ~= nil and numB ~= nil then
		return ns:IsNearlyEqual(numA, numB)
	end
	return CVars:Normalize(a) == CVars:Normalize(b)
end

-------------------------------------------------------------------------------
-- Self-Write Tracking — See Notes.md: self-write-tracking
-------------------------------------------------------------------------------

local SELF_WRITE_TTL = 3

CVars.selfWrites = {} -- [lowercase cvar] = { { value, expires }, ... }
CVars.overlay = nil   -- function(cvar, value) -> value actually written; set by Logic\AdaptivePerformance.lua

local function RecordSelfWrite(cvar, value)
	local key = tostring(cvar):lower()
	local list = CVars.selfWrites[key] or {}
	list[#list + 1] = { value = value, expires = GetTime() + SELF_WRITE_TTL }
	CVars.selfWrites[key] = list
end

-- True (and forgets the write) when this CVAR_UPDATE was caused by CVars:Set.
function CVars:ConsumeSelfWrite(cvar, value)
	local key = tostring(cvar):lower()
	local list = CVars.selfWrites[key]
	if not list then return false end

	local now, matched = GetTime(), false
	for i = #list, 1, -1 do
		local write = list[i]
		if write.expires < now then
			table.remove(list, i)
		elseif not matched and CVars:ValuesMatch(write.value, value) then
			table.remove(list, i)
			matched = true
		end
	end
	if #list == 0 then
		CVars.selfWrites[key] = nil
	end
	return matched
end

-------------------------------------------------------------------------------
-- Combat Queue: Combat-Restricted CVars Written During Combat Are Held and
-- Flushed on PLAYER_REGEN_ENABLED (Latest Value Wins)
-------------------------------------------------------------------------------

CVars.pendingCombat = {}

function CVars:InCombat()
	return ns:InCombat()
end

-- See Notes.md: is-combat-restricted-family-fallback
function CVars:IsCombatRestricted(cvar)
	if ns.combatRestricted[cvar] then return true end
	local lower = tostring(cvar):lower()
	return lower:find("^nameplate") ~= nil or lower:find("^unitname") ~= nil
end

function CVars:FlushCombatQueue()
	if next(CVars.pendingCombat) == nil then return end
	if CVars:InCombat() then return end -- keep the queue for the next flush

	-- Swapped out first so a mid-flush combat start re-queues into a fresh table.
	local queued = CVars.pendingCombat
	CVars.pendingCombat = {}
	for cvar, pending in pairs(queued) do
		if ns.debug then
			ns:Print("CVars: flushing " .. tostring(cvar) .. " = " .. tostring(pending.value))
		end
		CVars:Set(cvar, pending.value, pending.force)
	end
end

-------------------------------------------------------------------------------
-- Writes
-------------------------------------------------------------------------------

-- Skips no-op writes unless `force` is set. Combat-restricted CVars queue while in combat.
function CVars:Set(cvar, value, force)
	if ns.reset then return false end
	if value == nil then return false end

	-- See Notes.md: adaptive-performance-overlay
	if CVars.overlay then
		value = CVars.overlay(cvar, value)
	end

	-- Reading is safe in combat, so no-ops are filtered before queueing.
	if not force and not CVars:IsDifferent(cvar, value) then
		-- The value is already correct: drop any combat-queued write so the
		-- post-combat flush cannot roll it back to a stale value.
		CVars.pendingCombat[cvar] = nil
		return false
	end

	if CVars:IsCombatRestricted(cvar) and CVars:InCombat() then
		if ns.debug then
			ns:Print("CVars: queueing " .. tostring(cvar) .. " = " .. tostring(value) .. " (in combat)")
		end
		CVars.pendingCombat[cvar] = { value = value, force = force }
		return false
	end

	local safeValue = CVars:Normalize(value)
	-- Recorded first: CVAR_UPDATE can fire while SetCVar is still on the stack.
	RecordSelfWrite(cvar, safeValue)
	local ok, err = pcall(C_CVar.SetCVar, cvar, safeValue)
	if not ok and ns.debug then
		ns:Print("SetCVar failed for " .. tostring(cvar) .. ": " .. tostring(err))
	end
	return ok
end

-- Write a { cvar = value } map immediately.
function CVars:ApplyMap(map, force)
	if type(map) ~= "table" then return end
	for cvar, value in pairs(map) do
		CVars:Set(cvar, value, force)
	end
end

-- See Notes.md: apply-batched-spread-writes
function CVars:ApplyBatched(cvarList, onComplete, batchSize, interval)
	batchSize = batchSize or 3
	interval = interval or 0.1

	if ns.batchTicker then
		ns.batchTicker:Cancel()
		ns.batchTicker = nil
	end

	local index = 1

	local function step()
		local last = math.min(index + batchSize - 1, #cvarList)
		for i = index, last do
			CVars:Set(cvarList[i][1], cvarList[i][2], cvarList[i][3])
		end
		index = last + 1
		if index > #cvarList then
			if ns.batchTicker then
				ns.batchTicker:Cancel()
				ns.batchTicker = nil
			end
			if onComplete then onComplete() end
		end
	end

	if #cvarList == 0 then
		if onComplete then onComplete() end
	else
		step() -- first batch immediately, the rest on the ticker
		if index <= #cvarList then
			ns.batchTicker = C_Timer.NewTicker(interval, step)
		end
	end
end

-- Used by uninstall/reset: bypasses value comparison and writes every entry as given.
function CVars:ApplyBatchedRaw(cvarList, onComplete)
	local index = 1
	local batchSize = 3
	local interval = 0.1

	local function step()
		-- See Notes.md: apply-batched-raw-combat-pause
		if CVars:InCombat() then
			C_Timer.After(1, step)
			return
		end

		local last = math.min(index + batchSize - 1, #cvarList)
		for i = index, last do
			pcall(C_CVar.SetCVar, cvarList[i][1], tostring(cvarList[i][2]))
		end
		index = last + 1
		if index <= #cvarList then
			C_Timer.After(interval, step)
		elseif onComplete then
			onComplete()
		end
	end

	if #cvarList == 0 then
		if onComplete then onComplete() end
	else
		step()
	end
end
