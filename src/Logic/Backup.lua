local ADDON, ns = ...

local Backup = ns.Backup
local CVars = ns.CVars

-------------------------------------------------------------------------------
-- Managed CVar List
--   Built from the pure data definitions (no widgets required), so the
--   baseline snapshot can be taken BEFORE anything is seeded or applied.
-------------------------------------------------------------------------------

local checkboxTables = {
	"addonSettingsCheckboxes", "combatSettingsCheckboxes", "graphicsSettingsCheckboxes",
	"userInterfaceCheckboxes", "advancedCameraCheckboxes", "advancedMiscCheckboxes",
	"dspCheckboxes", "gameplaySoundsCheckboxes", "visualFeedbackCheckboxes",
	"visualImpactCheckboxes", "experimentalRenderingCheckboxes", "experimentalLoadingCheckboxes",
	"experimentalDiagnosticsCheckboxes", "graphicsEngineCheckboxes",
	"ambientOcclusionCheckboxes", "lightingCheckboxes", "liquidsCheckboxes", "particlesCheckboxes",
	"shadowsCheckboxes", "texturesCheckboxes", "volumetricFogCheckboxes", "preloadCheckboxes",
	"responsivenessCheckboxes",
}

local sliderTables = {
	"addonSettingsSliders", "graphicsSettingsSliders", "audioSystemSliders", "dspSliders",
	"advancedGraphicsEngineSliders",
	"ambientOcclusionSliders", "liquidsSliders", "particlesSliders", "shadowsSliders",
	"texturesSliders", "preloadSliders", "componentLoadingSliders", "responsivenessSliders",
	"experimentalRenderingSliders",
}

local dropdownTables = {
	"advancedGraphicsEngineDropdowns", "audioSystemDropdowns", "cameraDropdowns",
	"ambientOcclusionDropdowns", "graphicsSettingsDropdowns", "particlesDropdowns",
	"shadowsDropdowns", "volumetricFogDropdowns",
}

-- See Notes.md: user-facing-extra-cvars
local userFacingExtraCVars = { "nameplateMaxDistance", "RenderScale" }

-- See Notes.md: never-backup-cvars
local neverBackup = {
	-- Left raised, a loading screen renders uncapped. See Core\Constants.lua.
	maxFPSLoading = true,
	-- No longer managed by PotatoeOptimizer (HDR Tuner owns it); restoring it could clobber HDR Tuner.
	RenderFormat = true,
}

-- See Notes.md: internal-cvar-tables
local internalSliderTables = { "customPresetSliders", "custom2PresetSliders" }
local internalExtraCVars = {
	"farclip", "horizonClip", "horizonStart",
	"volumeFogLevel", "pvpOptionDisplayPets", "showPartyPets", "ResampleQuality",
	"SpellQueueWindow",
}

-- See Notes.md: build-managed-cvar-list
function Backup:BuildManagedCVarList()
	local seen, list = {}, {}

	local function add(cvar)
		if cvar and not seen[cvar] and not neverBackup[cvar] then
			seen[cvar] = true
			list[#list + 1] = cvar
		end
	end

	local function addTables(tableNames)
		for _, tableName in ipairs(tableNames) do
			for _, def in ipairs(ns.Data[tableName] or {}) do
				if def.isCVar ~= false then add(def.variable) end
			end
		end
	end

	addTables(checkboxTables)
	addTables(sliderTables)
	addTables(dropdownTables)

	for _, cvar in ipairs(userFacingExtraCVars) do add(cvar) end

	for _, presetMap in pairs(ns.Data.presets) do
		for cvar in pairs(presetMap) do add(cvar) end
	end

	addTables(internalSliderTables)

	for cvar in pairs(ns.Data.globalSettings) do add(cvar) end
	for cvar in pairs(ns.Data.performanceCVars) do add(cvar) end
	for cvar in pairs(ns.Data.optimizedLogoutSettings) do add(cvar) end

	for _, cvar in ipairs(internalExtraCVars) do add(cvar) end

	return list
end

-------------------------------------------------------------------------------
-- Baseline Backup — See Notes.md: baseline-backup-overview
-------------------------------------------------------------------------------

function Backup:CreateBaseline()
	POTATOEOPT_BACKUP = POTATOEOPT_BACKUP or {}
	POTATOEOPT_BACKUP.Baseline = {}
	local baseline = POTATOEOPT_BACKUP.Baseline

	for _, cvar in ipairs(Backup:BuildManagedCVarList()) do
		local current = CVars:Get(cvar)
		baseline[cvar] = current
	end

	POTATOEOPT_BACKUP.LastBackupDate = tostring(date("%m/%d/%y"))
	ReloadUI()
end

function Backup:Backfill()
	if not POTATOEOPT_BACKUP or not POTATOEOPT_BACKUP.Baseline then return end
	local baseline = POTATOEOPT_BACKUP.Baseline

	-- Drops anything an older version captured before it was excluded.
	for cvar in pairs(neverBackup) do
		baseline[cvar] = nil
	end

	local added = 0
	for _, cvar in ipairs(Backup:BuildManagedCVarList()) do
		if baseline[cvar] == nil then
			local current = CVars:Get(cvar)
			if current ~= nil then
				baseline[cvar] = current
				added = added + 1
			end
		end
	end

	if added > 0 and ns.debug then
		ns:Print(added .. " new setting(s) added to the backup with their current values.")
	end
end

-------------------------------------------------------------------------------
-- Reload Prompt
--   ReloadUI() is protected and must run on a hardware event; the user's
--   click on this popup's button provides it. pendingReloadFinalize runs on
--   that same click, immediately before the reload.
-------------------------------------------------------------------------------

StaticPopupDialogs["POTATOEOPT_RELOAD_PROMPT"] = {
	text = "The addon has been uninstalled.\n\n" .. ns.g .. "Reload your UI to finish.",
	button1 = "Reload",
	OnAccept = function()
		if ns.pendingReloadFinalize then
			ns.pendingReloadFinalize()
			ns.pendingReloadFinalize = nil
		end
		ReloadUI()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = false,
	preferredIndex = 3,
}

-------------------------------------------------------------------------------
-- Restore Defaults (/popt defaults)
-------------------------------------------------------------------------------

StaticPopupDialogs["POTATOEOPT_DEFAULTS_CONFIRM"] = {
	text = "Are you sure you want to restore PotatoeOptimizer defaults?\n\n" .. ns.r .. "Restoring defaults will reset all settings, disable the addon, but will not overwrite your existing backup when re-enabled.",
	button1 = "Yes",
	button2 = "No",
	OnAccept = function()
		Backup:ResetDefaults()
	end,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	preferredIndex = 3,
}

function Backup:ResetDefaults()
	ns.reset = true

	local GetDefault = C_CVar.GetCVarDefault or GetCVarDefault

	local cvarList = {}
	for _, cvar in ipairs(ns.Data.cvarsToReset) do
		local defaultValue = GetDefault(cvar)
		if defaultValue == nil and cvar == "maxFPSLoading" then
			-- Never leave this to chance: uncapped loading screens have real consequences.
			defaultValue = ns.maxFPSLoadingDefault
		end
		if defaultValue ~= nil then
			cvarList[#cvarList + 1] = { cvar, defaultValue }
		end
	end

	ns.pendingReloadFinalize = function()
		POTATOEOPT_SETTINGS = nil
		C_AddOns.DisableAddOn(ns.AddonFileName)
	end

	CVars:ApplyBatchedRaw(cvarList, function()
		StaticPopup_Show("POTATOEOPT_RELOAD_PROMPT")
	end)
end

-------------------------------------------------------------------------------
-- Uninstall (Restore the Pre-Addon Baseline)
--   Confirmed via the unified message window (UI\Onboarding.lua) instead of
--   a StaticPopup - see the Uninstall button in UI\Panels.lua.
-------------------------------------------------------------------------------

function Backup:RestoreSettings()
	ns.reset = true

	-- No backup to restore: fall back to the defaults flow.
	if not POTATOEOPT_BACKUP or not POTATOEOPT_BACKUP.Baseline or next(POTATOEOPT_BACKUP.Baseline) == nil then
		Backup:ResetDefaults()
		return
	end

	local actionBarsBit = CVars:Get("enableMultiActionBars")
	local GetDefault = C_CVar.GetCVarDefault or GetCVarDefault

	-- Restores the backup, keeps the action-bar layout, then forces safe graphics defaults.
	local cvarList = {}
	for name, value in pairs(POTATOEOPT_BACKUP.Baseline) do
		-- Older baselines still carry the addon's own value for these; skip them.
		if not neverBackup[name] then
			cvarList[#cvarList + 1] = { name, value }
		end
	end
	if actionBarsBit ~= nil then
		cvarList[#cvarList + 1] = { "enableMultiActionBars", actionBarsBit }
	end

	-- See Notes.md: restore-settings-loading-cap-fallback
	local ok, loadingDefault = pcall(GetDefault, "maxFPSLoading")
	cvarList[#cvarList + 1] = {
		"maxFPSLoading",
		(ok and tonumber(loadingDefault)) or ns.maxFPSLoadingDefault,
	}

	local safeDefaults = { "graphicsViewDistance", "graphicsEnvironmentDetail", "graphicsGroundClutter" }
	for _, name in ipairs(safeDefaults) do
		local defaultValue = GetDefault(name)
		if defaultValue then
			cvarList[#cvarList + 1] = { name, defaultValue }
		end
	end

	ns.pendingReloadFinalize = function()
		POTATOEOPT_SETTINGS = nil
		POTATOEOPT_BACKUP = nil
		C_AddOns.DisableAddOn(ns.AddonFileName)
	end

	CVars:ApplyBatchedRaw(cvarList, function()
		ns.UI:ShowRestartThenReloadPrompt(
			"The addon has been uninstalled.\n\nClick " .. ns.b .. "Restart" .. ns.w .. " below to restart the graphics and sound engines.\n\nThe button will then turn into Reload UI to finish.",
			"Click " .. ns.b .. "Reload UI" .. ns.w .. " below to finish.",
			function()
				if ns.pendingReloadFinalize then
					ns.pendingReloadFinalize()
					ns.pendingReloadFinalize = nil
				end
			end,
			"PotatoeOptimizer Uninstall"
		)
	end)
end
