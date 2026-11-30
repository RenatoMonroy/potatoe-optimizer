local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Slash Commands
-------------------------------------------------------------------------------

SLASH_POTATOEOPT1 = ns.SlashCommands.Command1
SLASH_POTATOEOPT2 = ns.SlashCommands.Command2

local presetCommands = {
	["low"]        = 1,
	["fair"]       = 2,
	["good"]       = 3,
	["high"]       = 4,
	["very high"]  = 5,
	["ultra"]      = 6,
	["ultra high"] = 7,
	["uber"]       = 8,
	["custom 1"]   = 9,
	["custom 2"]   = 10,
	["city"]       = 11, -- legacy alias for City Performance
	["city performance"] = 11,
	["city quality"]     = 12,
}

local function SlashCommandsHandler(msg)
	msg = string.lower(msg):gsub("^%s*(.-)%s*$", "%1"):gsub("%s+", " ")

	if msg == "help" then
		print("|c00ffffff/popt |c00ffff00\n- Opens the PotatoeOptimizer settings menu.")
		print("|c00ffffff/popt default |c00ffff00\n- Restores the addon's default settings. This does not revert your pre-addon settings (use the Uninstall button for that).")
		print("|c00ffffff/popt defrag |c00ffff00\n- Manually defragments and frees up suballocated GPU resources to optimize performance.")
		print("|c00ffffff/popt debug |c00ffff00\n- Toggles verbose diagnostic chat output. Resets to off at every login/reload.")
		print("|c00ffffff/popt preset_name |c00ffff00\n- Temporarily applies the specified graphics preset (low, fair, good, high, very high, ultra, ultra high, uber, city performance, city quality, custom 1, custom 2).")
		if not ns.isNotRetail then
			print("|c00ffffff/popt sbuf |c00ffff00\n- Enables single buffering and restarts the graphics engine. Must be re-run at each login.")
		end

	elseif presetCommands[msg] then
		ns.Apply:ApplyPreset(presetCommands[msg], true)
		-- Re-lowers view distance if the player is stood somewhere enclosed.
		ns.Content:UpdateViewDistance()

	elseif msg == "defaults" or msg == "default" then
		StaticPopup_Show("POTATOEOPT_DEFAULTS_CONFIRM")

	elseif msg == "defrag" then
		ns:RunGpuDefragMeasure(3)

	elseif msg == "sbuf" and not ns.isNotRetail then
		ns.Responsiveness:EnableSingleBuffering()

	elseif msg == "debug" then
		ns.debug = not ns.debug
		ns:Print("Debug output " .. (ns.debug and "enabled." or "disabled."))

	else
		ns:OpenSettingsCategory(ns.ParentCategory and ns.ParentCategory.ID)
	end
end

SlashCmdList["POTATOEOPT"] = SlashCommandsHandler
