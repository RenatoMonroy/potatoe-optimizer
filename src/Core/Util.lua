local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Chat Output
-------------------------------------------------------------------------------

local NAME_COLOR           = "|cffdd70dd"
local DEFAULT_BRACKET_COLOR = ns.y

-- Matches a leading ns.* color code so the prefix brackets can match the message's own color.
local function LeadingColor(msg)
	return msg:match("^(|cn[%u_]+:)") or msg:match("^(|c%x%x%x%x%x%x%x%x)")
end

local function BuildPrefix(msg)
	local color = LeadingColor(msg) or DEFAULT_BRACKET_COLOR
	return color .. "[" .. NAME_COLOR .. "PotatoeOptimizer" .. color .. "]:"
end

function ns:Print(msg)
	print(BuildPrefix(msg) .. " " .. msg)
end

-- Respects the "Chat Messages" addon option.
function ns:Announce(msg)
	if POTATOEOPT_SETTINGS and POTATOEOPT_SETTINGS.Global_DisplayCurrentPreset then
		ns:Print(msg)
	end
end

-- Removable chat announcements were removed deliberately. Retracting a printed line
-- meant calling ScrollingMessageFrame:RemoveMessagesByPredicate with an insecure
-- closure on every chat frame, which taints each frame's message buffer. Blizzard's
-- player-report flow runs that same buffer machinery and then compares a secret
-- lineID, so the tainted buffer broke reporting. Tidying one line is not worth it.
-- See Notes.md: no-removable-announcements

-------------------------------------------------------------------------------
-- Math Helpers
-------------------------------------------------------------------------------

function ns:Round(value, precision)
	local multiplier = 10 ^ (precision or 0)
	return math.floor(value * multiplier + 0.5) / multiplier
end

function ns:IsNearlyEqual(a, b, tolerance)
	tolerance = tolerance or 0.0001
	return math.abs(a - b) <= tolerance
end

-------------------------------------------------------------------------------
-- Tooltip Builder
-------------------------------------------------------------------------------

function ns:GenerateTooltip(description, performanceImpact, addonDefault, gameDefault, additionalInfo)
	local tooltip = description

	if performanceImpact then
		tooltip = tooltip .. "\n\n" .. ns.g .. performanceImpact
	end

	if addonDefault then
		tooltip = tooltip .. ns.b .. "\n\nRecommended: " .. ns.w .. addonDefault
	end

	if gameDefault then
		tooltip = tooltip .. ns.b .. "\nDefault: " .. ns.w .. gameDefault
	end

	if additionalInfo then
		tooltip = tooltip .. ns.r .. "\n\n" .. additionalInfo
	end

	return tooltip
end

-------------------------------------------------------------------------------
-- Memory / GPU Maintenance
-------------------------------------------------------------------------------

function ns:CollectGarbage()
	local before = collectgarbage("count")
	collectgarbage()
	local after = collectgarbage("count")
	local freed = before - after
	ns:Print(string.format("Garbage Collected: %.2f KB (%.2f MB).", freed, freed / 1024))
end

-- See Notes.md: restart-audio-video
function ns:RestartAudioVideo(onComplete)
	-- See Notes.md: heavy-graphics-combat-guard
	if ns:InCombat() then
		ns:Print("Restarting the audio and video engines pauses the game, so it can't be done during combat. Try again once you're out of combat.")
		return false
	end
	Sound_GameSystem_RestartSoundSystem()
	C_Timer.After(2.5, function()
		RestartGx()
	end)
	C_Timer.After(5, function()
		ns.CVars:Set("GxFullscreenResolution", "auto", true)
		if onComplete then onComplete() end
	end)
end

function ns:DefragGPU()
	-- Defragmenting stalls the GPU briefly; skip rather than hitch mid-fight.
	-- Silent by design: nothing here was user-initiated. See Notes.md: defrag-combat-skip
	if ns:InCombat() then return false end
	ConsoleExec("DefragmentGPU")
	if ns.debug then
		C_Timer.After(5, function()
			ConsoleExec("GxCurrentGPU")
		end)
	end
end

-------------------------------------------------------------------------------
-- VRAM Defrag with Before/After Measurement (via CONSOLE_MESSAGE)
-------------------------------------------------------------------------------

function ns:ParseTotalUsedMB(line)
	if not line or not line:find("Total Used") then return nil end
	local num, unit = line:match("Total%s+Used[:%s]*([%d%,%.]+)%s*([GM]B)")
	if not num or not unit then return nil end
	num = tonumber((num:gsub(",", ""))) or 0
	return (unit == "GB") and (num * 1024) or num
end

ns.DefragmentGPU = {
	running  = false,
	beforeMB = nil,
	afterMB  = nil,
	waitSec  = 3,
}

function ns.DefragmentGPU:Start(waitSec)
	if self.running then return end
	self.running  = true
	self.beforeMB = nil
	self.afterMB  = nil
	self.waitSec  = tonumber(waitSec) or 3

	if not self.frame then
		self.frame = CreateFrame("Frame")

		local runner = self

		self.frame:SetScript("OnEvent", function(_, event, msg)
			if event ~= "CONSOLE_MESSAGE" or not msg then return end
			local usedMB = ns:ParseTotalUsedMB(msg)
			if not usedMB then return end

			if not runner.beforeMB then
				runner.beforeMB = usedMB
				ConsoleExec("DefragmentGPU")
				C_Timer.After(runner.waitSec, function()
					ConsoleExec("GxMemReport")
				end)
				return
			end

			if not runner.afterMB then
				runner.afterMB = usedMB
				local freed = runner.beforeMB - runner.afterMB
				if freed > 0 then
					ns:Print(string.format("VRAM Reclaimed: %.2f MB", freed))
				elseif freed < 0 then
					ns:Print("VRAM Optimized.")
				else
					ns:Print("VRAM Stable.")
				end
				runner:Stop()
				if runner.onDone then
					pcall(runner.onDone, runner.beforeMB, runner.afterMB, freed)
				end
			end
		end)
	end

	self.frame:RegisterEvent("CONSOLE_MESSAGE")
	ConsoleExec("GxMemReport")
end

function ns.DefragmentGPU:Stop()
	if self.frame then self.frame:UnregisterEvent("CONSOLE_MESSAGE") end
	self.running = false
end

function ns:RunGpuDefragMeasure(waitSec, onDone)
	-- See Notes.md: heavy-graphics-combat-guard
	if ns:InCombat() then
		ns:Print("The GPU defragmenter pauses the game briefly, so it can't be run during combat. Try again once you're out of combat.")
		return false
	end
	ns.DefragmentGPU.onDone = onDone
	ns.DefragmentGPU:Start(waitSec)
	return true
end

-------------------------------------------------------------------------------
-- Combat
-------------------------------------------------------------------------------

-- Canonical in-combat test. ns.combat is the event-driven flag; the two API calls
-- cover the window where it can be stale. See Notes.md: in-combat-helper
function ns:InCombat()
	return ns.combat or UnitAffectingCombat("player") or InCombatLockdown()
end

-------------------------------------------------------------------------------
-- Settings Panel
-------------------------------------------------------------------------------

-- Settings.OpenToCategory routes through the protected OpenSettingsPanel(), which the
-- game blocks for addons in combat. See Notes.md: settings-open-combat-guard
function ns:OpenSettingsCategory(categoryID)
	if not categoryID then return false end
	if ns:InCombat() then
		ns:Print("The settings panel can't be opened during combat. Try again once you're out of combat.")
		return false
	end
	Settings.OpenToCategory(categoryID)
	return true
end
