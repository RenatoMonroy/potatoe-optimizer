local ADDON, ns = ...

local Apply = ns.Apply
local CVars = ns.CVars
local Registry = ns.Registry

-------------------------------------------------------------------------------
-- Scope Gating: Should a Changed/Enforced Setting Write Its CVar Right Now?
-------------------------------------------------------------------------------

function Apply:ShouldApply(entry)
	if entry.scope == "global" then
		return true
	elseif entry.scope == "content" then
		return entry.contentVar == POTATOEOPT_SETTINGS.lastAppliedContentType
	elseif entry.scope == "custom" then
		return POTATOEOPT_SETTINGS.preset == 9
	elseif entry.scope == "custom2" then
		return POTATOEOPT_SETTINGS.preset == 10
	end
	return false
end

-------------------------------------------------------------------------------
-- Render Scale (Also Manages ResampleQuality and, Optionally,
-- ResampleAlwaysSharpen)
-------------------------------------------------------------------------------

function Apply:ApplyRenderScale(scaleValue)
	scaleValue = tonumber(scaleValue)
	if not scaleValue then return end
	CVars:Set("RenderScale", scaleValue)
	-- See Notes.md: render-scale-read-back
	scaleValue = CVars:GetNumber("RenderScale", scaleValue)
	if scaleValue <= 1 then
		CVars:Set("ResampleQuality", 3) -- FSR
	elseif scaleValue > 1 then
		CVars:Set("ResampleQuality", 2) -- Bicubic
	end
	Apply:ApplyResampleAlwaysSharpen(scaleValue)
end

-- The active content type's currently-applied render scale.
local function GetActiveRenderScale()
	local activeType = POTATOEOPT_SETTINGS.lastAppliedContentType
	if not activeType then return nil end
	return tonumber(POTATOEOPT_SETTINGS[activeType .. "_RenderScale"])
end

-- The ResampleAlwaysSharpen value the given render scale calls for.
local function DesiredResampleAlwaysSharpen(scaleValue)
	if POTATOEOPT_SETTINGS.Graphics_ResampleSharpenAutoDisable and scaleValue and scaleValue > 1 then
		return false
	end
	return POTATOEOPT_SETTINGS.Graphics_ResampleAlwaysSharpen
end

-- See Notes.md: apply-resample-always-sharpen
function Apply:ApplyResampleAlwaysSharpen(scaleValue)
	scaleValue = scaleValue or GetActiveRenderScale()
	CVars:Set("ResampleAlwaysSharpen", DesiredResampleAlwaysSharpen(scaleValue))
end

-------------------------------------------------------------------------------
-- Dynamic Render Scale / Adaptive Performance Exclusion
-------------------------------------------------------------------------------

-- See Notes.md: dynamic-render-scale-adaptive-exclusion
function Apply:UncheckExclusive(key)
	if POTATOEOPT_SETTINGS[key] == true then
		Registry:SetWidgetValue(key, false)
	end
end

-------------------------------------------------------------------------------
-- Loading Screen Frame Cap (maxFPSLoading)
--   Raising it is just another entry in ns.Data.globalSettings, applied with
--   the rest of the login CVar map; only the logout half needs code. See
--   Core\Constants.lua for why the client default of 10 is a problem.
-------------------------------------------------------------------------------

-- See Notes.md: restore-loading-frame-cap
function Apply:RestoreLoadingFrameCap()
	local GetDefault = (C_CVar and C_CVar.GetCVarDefault) or GetCVarDefault
	local ok, default = pcall(GetDefault, "maxFPSLoading")

	CVars:Set("maxFPSLoading", (ok and tonumber(default)) or ns.maxFPSLoadingDefault)
end

-------------------------------------------------------------------------------
-- Nameplate Helpers
-------------------------------------------------------------------------------

local mirroringNameplates = false

-- See Notes.md: nameplate-defer-global
local function MirrorAcrossContentTypes(suffix, value)
	if mirroringNameplates then return end
	mirroringNameplates = true
	for _, ct in ipairs(ns.Data.contentTypes) do
		local key = ct.variable .. "_" .. suffix
		if Registry:Get(key) and POTATOEOPT_SETTINGS[key] ~= value then
			Registry:SetWidgetValue(key, value)
		end
	end
	mirroringNameplates = false
end

-- See Notes.md: nameplate-defer-global
local function NameplatesDeferred()
	return POTATOEOPT_SETTINGS.Combat_nameplateShowAllDisable == true
end

local function ApplyNameplateShowAllForActiveType()
	local activeType = POTATOEOPT_SETTINGS.lastAppliedContentType
	if not activeType then return end

	if NameplatesDeferred() then
		if ns.debug then
			ns:Print("nameplateShowAll: deferred to another addon, not writing.")
		end
		return
	end

	local value = POTATOEOPT_SETTINGS[activeType .. "_nameplateShowAll"]
	if value ~= nil then
		if ns.debug then
			ns:Print("nameplateShowAll: applying " .. tostring(value) .. " for " .. tostring(activeType)
				.. " (combat=" .. tostring(CVars:InCombat()) .. ", live=" .. tostring(CVars:Get("nameplateShowAll")) .. ")")
		end
		CVars:Set("nameplateShowAll", value)
	end
end

local function ApplyNameplateMaxDistanceForActiveType()
	local activeType = POTATOEOPT_SETTINGS.lastAppliedContentType
	if not activeType then return end

	if NameplatesDeferred() then return end

	local enabledKey = activeType .. "_nameplateMaxDistance_CheckBox"
	if POTATOEOPT_SETTINGS[enabledKey] ~= true then return end -- user opted out

	local value = POTATOEOPT_SETTINGS[activeType .. "_nameplateMaxDistance"]
	if value ~= nil then
		CVars:Set("nameplateMaxDistance", value)
	end
end

-- Used by the SettingsPanel "Defaults" hook for Content Settings pages.
function Apply:ApplyNameplateMaxDistanceDefaults()
	for _, ct in ipairs(ns.Data.contentTypes) do
		local sliderKey = ct.variable .. "_nameplateMaxDistance"
		if Registry:Get(sliderKey) then
			Registry:SetWidgetValue(sliderKey .. "_CheckBox", false)
			Registry:SetWidgetValue(sliderKey, ns.nameplateAddonDefault)
		end
	end
end

-------------------------------------------------------------------------------
-- Special Handlers (Referenced by `special` in the Data Definitions)
-------------------------------------------------------------------------------

Apply.SpecialHandlers = {

	NameplateShowAll = function(entry, value)
		if Apply:ShouldApply(entry) then
			ApplyNameplateShowAllForActiveType()
		end
	end,

	NameplateShowAllDisable = function(entry, value)
		if value == false then
			-- PotatoeOptimizer takes the settings back over.
			ApplyNameplateShowAllForActiveType()
			ApplyNameplateMaxDistanceForActiveType()
		end
	end,

	NameplateMaxDistanceEnable = function(entry, value)
		MirrorAcrossContentTypes("nameplateMaxDistance_CheckBox", value)
		if value == true then
			ApplyNameplateMaxDistanceForActiveType()
		end
	end,

	NameplateMaxDistance = function(entry, value)
		if Apply:ShouldApply(entry) and not NameplatesDeferred() then
			local enabledKey = entry.contentVar .. "_nameplateMaxDistance_CheckBox"
			if POTATOEOPT_SETTINGS[enabledKey] == true then
				CVars:Set("nameplateMaxDistance", value)
			end
		end
	end,

	RaidOptionDisplayPets = function(entry, value)
		if Apply:ShouldApply(entry) then
			CVars:Set("raidOptionDisplayPets", value)
			CVars:Set("pvpOptionDisplayPets", value)
			CVars:Set("showPartyPets", value)
		end
	end,

	-- See Notes.md: hide-player-hit-indicator-via-event-unregister
	HidePlayerHitIndicator = function(entry, value)
		-- See Notes.md: isRetail-vs-isNotRetail - not available in Mists Classic.
		if not ns.isRetail then return end
		if value == true then
			PlayerFrame:UnregisterEvent("UNIT_COMBAT")
			PetFrame:UnregisterEvent("UNIT_COMBAT")
			ns.hitIndicatorHidden = true
		elseif ns.hitIndicatorHidden then
			PlayerFrame:RegisterUnitEvent("UNIT_COMBAT", "player", "vehicle")
			PetFrame:RegisterEvent("UNIT_COMBAT")
			ns.hitIndicatorHidden = false
		end
	end,

	LowerViewDistance = function(entry, value)
		if value == false then
			-- Restore the full preset (or custom override) view distances.
			local farclip, horizonClip, horizonStart = Apply:GetActiveViewDistances(POTATOEOPT_SETTINGS.lastAppliedContentType, POTATOEOPT_SETTINGS.preset)
			if horizonClip then
				CVars:Set("farclip", farclip)
				CVars:Set("horizonClip", horizonClip)
				CVars:Set("horizonStart", horizonStart)
			end
		else
			-- Takes effect immediately if already stood in an enclosed space.
			ns.Content:UpdateViewDistance()
		end
	end,

	-- See Notes.md: lower-view-distance-mount-check
	LowerViewDistanceMountCheck = function(entry, value)
		if Apply:ShouldApply(entry) then
			ns.Content:UpdateViewDistance()
		end
	end,

	RenderScale = function(entry, value)
		if POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale then return end
		if Apply:ShouldApply(entry) then
			Apply:ApplyRenderScale(value)
		end
	end,

	-- See Notes.md: dynamic-render-scale-handler
	DynamicRenderScale = function(entry, value)
		if value == true then
			Apply:UncheckExclusive("Global_AdaptivePerformance")
		end
		if Apply:ShouldApply(entry) then
			CVars:Set("DynamicRenderScale", value)
			if value then
				Apply:ApplyRenderScale(1.00)
			else
				Apply:ApplyRenderScale(GetActiveRenderScale())
			end
		end
	end,

	ResampleAlwaysSharpen = function(entry, value)
		if Apply:ShouldApply(entry) then
			Apply:ApplyResampleAlwaysSharpen()
		end
	end,

	ResampleSharpenAutoDisable = function(entry, value)
		if Apply:ShouldApply(entry) then
			Apply:ApplyResampleAlwaysSharpen()
		end
	end,

	CustomFarClip = function(entry, value)
		if Apply:ShouldApply(entry) then
			CVars:Set("farclip", value)
			CVars:Set("horizonClip", value - 250)
		end
	end,

	GraphicsPreset = function(entry, value)
		-- The originating click already scheduled one; the mirrored copies would only
		-- restart the same debounce eleven more times.
		if Apply:IsMirroring() then return end
		ns.Content:DeterminePreset(nil, true, "GraphicsPresetChanged")
	end,

	-- Re-applies the preset so the density is lowered, or restored to the preset's own value.
	ReduceGroundEffectDensity = function(entry, value)
		if Apply:ShouldApply(entry) then
			Apply:ApplyPreset(POTATOEOPT_SETTINGS.preset, true)
		end
	end,

	-- See Notes.md: use-custom-view-distances-toggle
	UseCustomViewDistances = function(entry, value)
		if Apply:ShouldApply(entry) then
			Apply:ApplyPreset(POTATOEOPT_SETTINGS.preset, true)
		end
	end,

	CustomViewDistance = function(entry, value)
		if Apply:ShouldApply(entry) and POTATOEOPT_SETTINGS[entry.contentVar .. "_CustomViewDistance_CheckBox"] then
			CVars:Set("farclip", value)
			CVars:Set("horizonClip", value - 250)
			CVars:Set("horizonStart", ns:Round(value / 3))
		end
	end,

	SyncWith = function(entry, value)
		if value == nil or value == "Select" then return end
		Apply:SyncWith(entry.contentVar, value)
		-- Snap the dropdown back to its placeholder after the copy.
		C_Timer.After(0.1, function()
			Registry:SetWidgetValue(entry.key, "Select")
		end)
	end,

	-- Momentary trigger, not a persisted toggle: unchecks itself right after starting the tutorial.
	RestartTutorial = function(entry, value)
		if value ~= true then return end
		C_Timer.After(0.1, function()
			Registry:SetWidgetValue(entry.key, false)
		end)
		ns.UI:ResetOnboardingTour()
		ns.UI:ShowWelcomeMessage()
	end,
}

-------------------------------------------------------------------------------
-- Change Dispatch (Called by Every Widget's Proxy Setter)
-------------------------------------------------------------------------------

function Apply:OnSettingChanged(entry, value)
	if ns.reset then return end

	local handler = entry.special and Apply.SpecialHandlers[entry.special]
	if handler then
		handler(entry, value)
		return
	end

	if entry.cvar and Apply:ShouldApply(entry) then
		CVars:Set(entry.cvar, value)
	end
end

-------------------------------------------------------------------------------
-- Login Enforcement — See Notes.md: enforce-global-settings-overview
-------------------------------------------------------------------------------

function Apply:EnforceGlobalSettings(onComplete)
	-- See Notes.md: enforce-global-settings-pending
	local pending = { onComplete = onComplete }
	ns.pendingEnforce = pending

	local list = {}

	for _, entry in ipairs(Registry:GetGlobalCVarEntries()) do
		local value = POTATOEOPT_SETTINGS[entry.key]
		if value ~= nil and not entry.special then
			list[#list + 1] = { entry.cvar, value }
		end
	end

	CVars:ApplyBatched(list, function()
		if ns.pendingEnforce == pending then
			ns.pendingEnforce = nil
		end
		-- See Notes.md: resample-sharpen-enforced-separately
		Apply:ApplyResampleAlwaysSharpen()
		if onComplete then onComplete() end
	end)
end

-------------------------------------------------------------------------------
-- Content Settings — See Notes.md: apply-content-settings-overview
-------------------------------------------------------------------------------

local function ContentApplyPriority(entry)
	if entry.cvar and CVars:IsCombatRestricted(entry.cvar) then
		return 1
	end
	return 4
end

-- See Notes.md: apply-content-settings-overview
local function NeedsWrite(cvar, value)
	return CVars.pendingCombat[cvar] ~= nil or CVars:IsDifferent(cvar, value)
end

-- Mirrors what the ticker would do with the entry, without doing it.
local function ContentEntryNeedsApply(entry, value)
	if entry.special == "RenderScale" then
		if POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale then return false end
		local scale = tonumber(value)
		if not scale then return false end
		if NeedsWrite("RenderScale", scale) then return true end
		-- See Notes.md: resample-sharpen-enforced-separately
		local sharpen = DesiredResampleAlwaysSharpen(scale)
		if sharpen ~= nil and NeedsWrite("ResampleAlwaysSharpen", sharpen) then return true end
		if scale <= 1 then return NeedsWrite("ResampleQuality", 3) end
		if scale > 1 then return NeedsWrite("ResampleQuality", 2) end
		return false
	elseif entry.special == "NameplateShowAll" then
		if NameplatesDeferred() then return false end
		return NeedsWrite("nameplateShowAll", value)
	elseif entry.special == "NameplateMaxDistance" then
		if NameplatesDeferred() then return false end
		if POTATOEOPT_SETTINGS[entry.contentVar .. "_nameplateMaxDistance_CheckBox"] ~= true then return false end
		return NeedsWrite("nameplateMaxDistance", value)
	elseif entry.special == "RaidOptionDisplayPets" then
		return NeedsWrite("raidOptionDisplayPets", value)
			or NeedsWrite("pvpOptionDisplayPets", value)
			or NeedsWrite("showPartyPets", value)
	elseif entry.special then
		return false -- defer/enable toggles and event-driven settings: no CVar write
	end
	return entry.cvar ~= nil and NeedsWrite(entry.cvar, value)
end

function Apply:ApplyContentSettings(contentVar, onComplete)
	if not contentVar then return end

	if ns.applyTicker then
		ns.applyTicker:Cancel()
		ns.applyTicker = nil
	end

	-- See Notes.md: apply-content-settings-pending
	local pending = { onComplete = onComplete or (ns.pendingContentApply and ns.pendingContentApply.onComplete) }
	ns.pendingContentApply = pending

	local queue = {}
	for _, entry in ipairs(Registry:GetContentEntries(contentVar)) do
		local value = POTATOEOPT_SETTINGS[entry.key]
		if value ~= nil and ContentEntryNeedsApply(entry, value) then
			queue[#queue + 1] = { entry = entry, value = value }
		end
	end

	table.sort(queue, function(a, b)
		local aP = ContentApplyPriority(a.entry)
		local bP = ContentApplyPriority(b.entry)
		if aP == bP then
			return a.entry.key < b.entry.key
		end
		return aP < bP
	end)

	local function finish()
		if ns.pendingContentApply == pending then
			ns.pendingContentApply = nil
		end

		-- See Notes.md: apply-content-settings-finish
		ns.Content:UpdateViewDistance()

		-- See Notes.md: transition-announce-timing
		if ns.pendingPresetAnnounce == contentVar then
			ns.pendingPresetAnnounce = nil
			local ct = ns.Data:GetContentType(contentVar)
			ns:Announce("The |c00ffffff" .. (ct and ct.name or contentVar) .. "|c00ffff00 preset has been applied.")
		end

		if pending.onComplete then pending.onComplete() end
	end

	local index = 1
	local function applyNext()
		local item = queue[index]
		local entry, value = item.entry, item.value
		index = index + 1

		if entry.special == "RenderScale" then
			Apply:ApplyRenderScale(value)
		elseif entry.special == "NameplateShowAll" then
			ApplyNameplateShowAllForActiveType()
		elseif entry.special == "NameplateMaxDistance" then
			ApplyNameplateMaxDistanceForActiveType()
		elseif entry.special == "RaidOptionDisplayPets" then
			Apply.SpecialHandlers.RaidOptionDisplayPets(entry, value)
		elseif entry.cvar then
			CVars:Set(entry.cvar, value)
		end
	end

	if #queue == 0 then
		finish()
		return
	end

	-- See Notes.md: combat-restricted-batch-not-staggered
	repeat
		applyNext()
	until index > #queue or ContentApplyPriority(queue[index].entry) ~= 1

	if index > #queue then
		finish()
		return
	end

	ns.applyTicker = C_Timer.NewTicker(0.375, function(ticker)
		applyNext()
		if index > #queue then
			ticker:Cancel()
			ns.applyTicker = nil
			finish()
		end
	end)
end

-------------------------------------------------------------------------------
-- Neighborhood Preload Streaming Override
--   See Notes.md: neighborhood-preload-streaming-override
-------------------------------------------------------------------------------

local NEIGHBORHOOD_PRELOAD_STREAMING = {
	preloadStreamingDistObject = 64,
	preloadStreamingDistTerrain = 256,
}

function Apply:ApplyNeighborhoodPreloadStreaming(contentVar)
	if contentVar == "Neighborhood" then
		CVars:ApplyMap(NEIGHBORHOOD_PRELOAD_STREAMING)
	else
		CVars:Set("preloadStreamingDistObject", POTATOEOPT_SETTINGS.Load_preloadStreamingDistObject)
		CVars:Set("preloadStreamingDistTerrain", POTATOEOPT_SETTINGS.Load_preloadStreamingDistTerrain)
	end
end

-------------------------------------------------------------------------------
-- Custom Preset Settings (Built from Saved Slider Values)
-------------------------------------------------------------------------------

local customKeys = {
	"groundEffectDensity", "groundEffectDist", "terrainLodDist", "TerrainLodDiv",
	"lodObjectMinSize", "lodObjectCullSize", "lodObjectCullDist", "lodObjectFadeScale",
	"wmoLodDist", "doodadLodScale", "entityLodDist", "entityShadowFadeScale", "maxLightDist",
}

local function BuildCustomSettings(prefix)
	local settings = {}
	for _, k in ipairs(customKeys) do
		settings[k] = POTATOEOPT_SETTINGS[prefix .. k]
	end
	settings.entityLodOffset = POTATOEOPT_SETTINGS[prefix .. "entityLodDist"]
	settings.groundEffectFade = POTATOEOPT_SETTINGS[prefix .. "groundEffectDist"]
	return settings
end

-- CVar->value table for any preset 1-12 (also used by the info popup).
function Apply:GetPresetSettingsTable(preset)
	if ns.Data.presets[preset] then
		return ns.Data.presets[preset]
	elseif preset == 9 then
		local settings = BuildCustomSettings("Custom_")
		settings.farclip = POTATOEOPT_SETTINGS["Custom_farclip"]
		settings.horizonStart = POTATOEOPT_SETTINGS["Custom_horizonStart"]
		return settings
	elseif preset == 10 then
		local settings = BuildCustomSettings("Custom2_")
		settings.farclip = POTATOEOPT_SETTINGS["Custom2_farclip"]
		settings.horizonStart = POTATOEOPT_SETTINGS["Custom2_horizonStart"]
		return settings
	end
	return nil
end

-- Ordered { name, value } list for display.
function Apply:GetPresetDisplayValues(preset)
	local values = {}
	local settings = Apply:GetPresetSettingsTable(preset)
	if not settings then return values end

	for _, info in ipairs(ns.Data.presetDisplayInfo) do
		local value = settings[info.cvar]
		if value ~= nil then
			table.insert(values, { name = info.name, value = value })
		end
	end

	return values
end

-------------------------------------------------------------------------------
-- Preset Application
-------------------------------------------------------------------------------

local MIN_GROUND_EFFECT_DENSITY = 16

function Apply:ApplyPreset(preset, force)
	if ns.reset then return end
	preset = tonumber(preset)
	if not (preset and ns.Data.presetNames[preset]) then return end

	if POTATOEOPT_SETTINGS.preset == preset and not force then
		return
	end

	POTATOEOPT_SETTINGS.preset = preset

	if ns.Data.presets[preset] then
		CVars:ApplyMap(ns.Data.presets[preset])
	elseif preset == 9 then
		CVars:ApplyMap(BuildCustomSettings("Custom_"))
	elseif preset == 10 then
		CVars:ApplyMap(BuildCustomSettings("Custom2_"))
	end

	local contentVar = POTATOEOPT_SETTINGS.lastAppliedContentType

	-- Reduce Ground Effect Density: keeps the preset's grass distance but thins it to the minimum and removes the fade.
	if contentVar and POTATOEOPT_SETTINGS[contentVar .. "_ReduceGroundEffectDensity"] then
		CVars:Set("groundEffectDensity", MIN_GROUND_EFFECT_DENSITY)
		CVars:Set("groundEffectFade", 0)
	end

	local farclip, horizonClip, horizonStart = Apply:GetActiveViewDistances(contentVar, preset)
	if horizonClip then
		CVars:Set("farclip", farclip)
		CVars:Set("horizonClip", horizonClip)
		CVars:Set("horizonStart", horizonStart)
	end
end

-- Split out so the enclosed-space check can restore them without a full preset apply.
function Apply:GetPresetViewDistances(preset)
	preset = tonumber(preset)
	if not preset then return nil end

	local vd = ns.Data.presetViewDistances[preset]
	if vd then
		return vd.farclip, vd.horizonClip, vd.horizonStart
	elseif preset == 9 then
		return POTATOEOPT_SETTINGS["Custom_farclip"],
			(POTATOEOPT_SETTINGS["Custom_farclip"] or 1250) - 250,
			POTATOEOPT_SETTINGS["Custom_horizonStart"]
	elseif preset == 10 then
		return POTATOEOPT_SETTINGS["Custom2_farclip"],
			(POTATOEOPT_SETTINGS["Custom2_farclip"] or 1750) - 250,
			POTATOEOPT_SETTINGS["Custom2_horizonStart"]
	end
	return nil
end

-- The content type's own Use Custom View Distances override, or nil when unset.
function Apply:GetCustomViewDistances(contentVar)
	if not (contentVar and POTATOEOPT_SETTINGS[contentVar .. "_CustomViewDistance_CheckBox"]) then
		return nil
	end
	local farclip = POTATOEOPT_SETTINGS[contentVar .. "_CustomViewDistance"]
	if not farclip then return nil end
	return farclip, farclip - 250, ns:Round(farclip / 3)
end

-- Custom override if enabled, otherwise the preset's own view distances.
function Apply:GetActiveViewDistances(contentVar, preset)
	local farclip, horizonClip, horizonStart = Apply:GetCustomViewDistances(contentVar)
	if farclip then
		return farclip, horizonClip, horizonStart
	end
	return Apply:GetPresetViewDistances(preset)
end

-------------------------------------------------------------------------------
-- CVAR_UPDATE Reapply
--   When the game's own quality sliders change (e.g. Shadow Quality), they
--   overwrite CVars this addon manages. Re-apply the saved values for the
--   affected CVars, forcing the write to correct silent drift.
-------------------------------------------------------------------------------

function Apply:ReapplyCVars(cvarNames)
	for _, cvar in ipairs(cvarNames) do
		local entry = Registry:FindActiveEntryForCVar(cvar)
		if entry then
			local value = POTATOEOPT_SETTINGS[entry.key]
			if value ~= nil then
				if entry.special == "RenderScale" then
					Apply:ApplyRenderScale(value)
				elseif entry.special == "ResampleAlwaysSharpen" then
					Apply:ApplyResampleAlwaysSharpen()
				elseif not entry.special then
					CVars:Set(entry.cvar, value, true)
				end
			end
		end
	end
end

-------------------------------------------------------------------------------
-- External CVar Changes — See Notes.md: external-cvar-sync
--   A CVar this addon manages changed by another addon (or the game) is
--   adopted into the saved setting, so the widget shows the real value.
-------------------------------------------------------------------------------

local EXTERNAL_SYNC_DELAY = 0.5

local adoptingExternal = false
local pendingExternal  = {} -- [lowercase cvar] = { cvar = name, value = raw value }
local suppressedUntil  = {} -- [lowercase cvar] = GetTime() the suppression ends
local externalTimer
local cvarIndex, cvarIndexSize

-- True while an external value is being written into a widget; the widget's
-- setter skips its CVar write and shift-mirroring while this is set.
function Apply:IsAdoptingExternal()
	return adoptingExternal
end

-- Keeps the given CVars out of the external sync for a while (quality-slider dependents).
function Apply:SuppressExternalSync(cvarNames, seconds)
	local untilTime = GetTime() + seconds
	for _, cvar in ipairs(cvarNames) do
		suppressedUntil[cvar:lower()] = untilTime
	end
end

-- CVAR_UPDATE names may differ in case from the definitions; map back to the defined name.
local function CanonicalCVar(cvar)
	if cvarIndexSize ~= #Registry.ordered then
		cvarIndex, cvarIndexSize = {}, #Registry.ordered
		for _, entry in ipairs(Registry.ordered) do
			if entry.cvar then
				cvarIndex[entry.cvar:lower()] = entry.cvar
			end
		end
	end
	return cvarIndex[tostring(cvar):lower()]
end

-- Converts a raw CVar string into the entry's stored form; nil when it has none.
local function ToEntryValue(entry, raw)
	if entry.kind == "boolean" then
		local num = tonumber(raw)
		if num then return num ~= 0 end
		return raw == "true"
	end
	if entry.widget == "dropdown" then
		for _, option in ipairs(entry.values) do
			if CVars:ValuesMatch(option, raw) then return option end
		end
		return nil -- not one of the dropdown's options
	end
	if entry.kind == "number" then
		local num = tonumber(raw)
		if num and entry.decimals then
			num = ns:Round(num, 2)
		end
		return num
	end
	return raw
end

local function AdoptExternalValue(cvar, raw)
	local entry = Registry:FindActiveEntryForCVar(cvar)
	-- Specials translate between the widget and its CVar(s) themselves; leave them alone.
	if not entry or entry.special then return end

	local value = ToEntryValue(entry, raw)
	if value == nil or value == POTATOEOPT_SETTINGS[entry.key] then return end

	if ns.debug then
		ns:Print("External change: " .. tostring(cvar) .. " = " .. tostring(raw) .. " -> " .. entry.key)
	end

	adoptingExternal = true
	local ok, err = pcall(Registry.SetWidgetValue, Registry, entry.key, value)
	adoptingExternal = false
	if not ok and ns.debug then
		ns:Print("External sync failed for " .. entry.key .. ": " .. tostring(err))
	end
end

local function FlushExternalChanges()
	externalTimer = nil
	local queued = pendingExternal
	pendingExternal = {}
	if ns.reset then return end

	local now = GetTime()
	for key, change in pairs(queued) do
		-- Skipped if a quality slider is about to re-apply it, or if it changed again since.
		local current = CVars:Get(change.cvar)
		if (suppressedUntil[key] or 0) <= now
			and current ~= nil and CVars:ValuesMatch(current, change.value) then
			AdoptExternalValue(change.cvar, change.value)
		end
	end
end

-- Called for every CVAR_UPDATE; ignores this addon's own writes and unmanaged CVars.
function Apply:QueueExternalCVarChange(cvar, value)
	if ns.reset or not ns.externalSyncReady or type(cvar) ~= "string" then return end
	if value == nil then
		value = CVars:Get(cvar)
		if value == nil then return end
	end
	if CVars:ConsumeSelfWrite(cvar, value) then return end

	local name = CanonicalCVar(cvar)
	if not name then return end

	pendingExternal[name:lower()] = { cvar = name, value = value }
	if not externalTimer then
		externalTimer = C_Timer.NewTimer(EXTERNAL_SYNC_DELAY, FlushExternalChanges)
	end
end

-------------------------------------------------------------------------------
-- Sync Between Content Types
-------------------------------------------------------------------------------

local function CopyContentSettings(sourceVar, targetVar)
	local prefix = sourceVar .. "_"
	for _, entry in ipairs(Registry:GetContentEntries(sourceVar)) do
		local suffix = entry.key:sub(#prefix + 1)
		local targetKey = targetVar .. "_" .. suffix
		if Registry:Get(targetKey) then
			Registry:SetWidgetValue(targetKey, POTATOEOPT_SETTINGS[entry.key])
		end
	end

	-- Also copy the composite nameplate checkbox and the graphics preset.
	local cbKey = sourceVar .. "_nameplateMaxDistance_CheckBox"
	if POTATOEOPT_SETTINGS[cbKey] ~= nil and Registry:Get(targetVar .. "_nameplateMaxDistance_CheckBox") then
		Registry:SetWidgetValue(targetVar .. "_nameplateMaxDistance_CheckBox", POTATOEOPT_SETTINGS[cbKey])
	end

	local presetKey = "GraphicsPresets_" .. sourceVar
	if POTATOEOPT_SETTINGS[presetKey] ~= nil then
		Registry:SetWidgetValue("GraphicsPresets_" .. targetVar, POTATOEOPT_SETTINGS[presetKey])
	end
end

function Apply:SyncWith(sourceVar, targetVar)
	CopyContentSettings(sourceVar, targetVar)

	local source = ns.Data:GetContentType(sourceVar)
	local target = ns.Data:GetContentType(targetVar)
	ns:Announce("|c00ffffff" .. (source and source.name or sourceVar) .. "|c00ffff00 settings have been synced with |c00ffffff" .. (target and target.name or targetVar) .. "|c00ffff00 settings.")

	ns.Content:DeterminePreset(nil, true, "SyncWith")
end

function Apply:SyncToAll(sourceVar)
	for _, ct in ipairs(ns.Data.contentTypes) do
		if ct.variable ~= sourceVar and ns.Data:IsContentTypeAvailable(ct) then
			CopyContentSettings(sourceVar, ct.variable)
		end
	end

	local source = ns.Data:GetContentType(sourceVar)
	ns:Announce("|c00ffffff" .. (source and source.name or sourceVar) .. "|c00ffff00 settings have been synced with all content types.")

	ns.Content:DeterminePreset(nil, true, "SyncToAll")
end

-------------------------------------------------------------------------------
-- Shift-Click Mirroring
--   Holding SHIFT while changing a widget on a Content Settings page copies the
--   new value to the same setting on every other content type. The write path is
--   Registry:SetWidgetValue, exactly as Sync With / Sync All use, so the widget,
--   the saved variable, and the CVar all move together.
--
--   Only the content type that is currently active passes Apply:ShouldApply, so
--   mirroring writes at most one CVar no matter how many types it touches.
-------------------------------------------------------------------------------

local mirroringContentSetting = false

-- Specials that must never be mirrored by a shift-click.
local shiftMirrorExempt = {
	SyncWith                   = true,  -- an action trigger, not a stored value
	NameplateMaxDistanceEnable = true,  -- already mirrors itself, unconditionally
}

-- True while a shift-click mirror is in flight; special handlers use this to skip
-- work that only needs to happen once for the whole batch.
function Apply:IsMirroring()
	return mirroringContentSetting
end

-- The Graphics Preset dropdown is scope "global" but keyed per content type
-- ("GraphicsPresets_<type>"), so it needs its own test rather than the prefix one.
local function IsGraphicsPresetEntry(entry)
	return entry.scope == "global" and entry.key == "GraphicsPresets_" .. tostring(entry.contentVar)
end

function Apply:IsShiftMirrorable(entry)
	if not entry.contentVar then return false end
	if entry.special and shiftMirrorExempt[entry.special] then return false end
	return entry.scope == "content" or IsGraphicsPresetEntry(entry)
end

-- See Notes.md: shift-mirror-announce-debounce
local announceTimer

local function AnnounceMirror(entry)
	if announceTimer then
		announceTimer:Cancel()
	end
	announceTimer = C_Timer.NewTimer(1.5, function()
		announceTimer = nil
		ns:Announce(ns.y .. ns.w .. (entry.name or entry.key) .. ns.y .. " has been applied to all other content types.")
	end)
end

function Apply:MirrorToAllContentTypes(entry, value)
	if ns.reset or mirroringContentSetting then return 0 end

	local isPreset = IsGraphicsPresetEntry(entry)
	-- "Arena_particleDensity" -> "particleDensity" (contentVar plus its underscore).
	local suffix = not isPreset and entry.key:sub(#entry.contentVar + 2) or nil

	mirroringContentSetting = true

	local count = 0
	for _, ct in ipairs(ns.Data.contentTypes) do
		if ct.variable ~= entry.contentVar and ns.Data:IsContentTypeAvailable(ct) then
			local targetKey = isPreset and ("GraphicsPresets_" .. ct.variable)
				or (ct.variable .. "_" .. suffix)
			if Registry:Get(targetKey) and POTATOEOPT_SETTINGS[targetKey] ~= value then
				Registry:SetWidgetValue(targetKey, value)
				count = count + 1
			end
		end
	end

	mirroringContentSetting = false

	if count > 0 then
		AnnounceMirror(entry)
	end
end

-------------------------------------------------------------------------------
-- "Apply Recommended Settings" Button — See Notes.md: apply-recommended-settings
-------------------------------------------------------------------------------

local function GetRecommendedValue(entry, defaults, byContent)
	local suffix = entry.key:gsub("^[^_]*_", "")
	if entry.scope == "content" and entry.contentVar and byContent then
		local overrides = byContent[entry.contentVar]
		if overrides and overrides[suffix] ~= nil then
			return overrides[suffix]
		end
	end
	return defaults[suffix]
end

-- See Notes.md: tooltip-recommended-from-quality
function Apply:GetTooltipRecommendedValue(entry)
	return GetRecommendedValue(entry, ns.Data.qualitySettings, ns.Data.qualitySettingsByContent)
end

local function ApplyRecommendedSettings(recommended, recommendedByContent, cvarMap)
	ns.CVars:ApplyMap(cvarMap)

	for _, entry in ipairs(Registry.ordered) do
		local value = GetRecommendedValue(entry, recommended, recommendedByContent)
		if value ~= nil then
			Registry:SetWidgetValue(entry.key, value)
		end
	end
end

function Apply:OptimizePerformanceSettings()
	ApplyRecommendedSettings(ns.Data.performanceSettings, ns.Data.performanceSettingsByContent, ns.Data.performanceCVars)
end

function Apply:OptimizeBalancedSettings()
	ApplyRecommendedSettings(ns.Data.balancedSettings, ns.Data.balancedSettingsByContent, ns.Data.balancedCVars)
end

function Apply:OptimizeQualitySettings()
	ApplyRecommendedSettings(ns.Data.qualitySettings, ns.Data.qualitySettingsByContent, ns.Data.qualityCVars)
end

function Apply:OptimizeUltraQualitySettings()
	ApplyRecommendedSettings(ns.Data.ultraQualitySettings, ns.Data.ultraQualitySettingsByContent, ns.Data.ultraQualityCVars)
end
