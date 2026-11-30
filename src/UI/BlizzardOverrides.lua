local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Blizzard Settings Overrides — See Notes.md: blizzard-overrides-overview
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- Row Lookup — See Notes.md: row-lookup-guarding
-------------------------------------------------------------------------------

local function RowSetting(data)
	if type(data) ~= "table" then return nil end
	return data.sliderSetting or data.setting
end

-- See Notes.md: visit-rows
local function VisitRows(visit)
	local layouts = SettingsPanel and SettingsPanel.categoryLayouts
	if type(layouts) ~= "table" then return nil end
	for _, layout in pairs(layouts) do
		if type(layout) == "table" and type(layout.GetInitializers) == "function" then
			local initializers = layout:GetInitializers()
			if type(initializers) == "table" then
				for _, initializer in ipairs(initializers) do
					local data = type(initializer) == "table" and initializer.data or nil
					if type(data) == "table" then
						local a, b, c = visit(initializer, data)
						if a ~= nil then return a, b, c end
					end
				end
			end
		end
	end
end

-- The row's setting variable, when it has a single one.
local function RowVariable(data)
	local setting = RowSetting(data)
	if setting and type(setting.GetVariable) == "function" then
		return setting:GetVariable()
	end
end

-- See Notes.md: find-row-composite-dropdowns
local function FindRow(variable)
	return VisitRows(function(initializer, data)
		if RowVariable(data) == variable then
			return initializer, data, false
		end
		if type(data.settings) == "table" and data.settings[variable] then
			return initializer, data, true
		end
	end)
end

-- See Notes.md: find-row-by-name
local function FindRowByName(rowName)
	local wanted = tostring(rowName):lower()
	return VisitRows(function(initializer, data)
		if type(data.name) == "string" and data.name:lower() == wanted then
			return initializer, data, type(data.settings) == "table" and not RowSetting(data)
		end
	end)
end

-- See Notes.md: tag-note
local function TagNote(text, extraLine)
	local note = ns.r .. (extraLine or ("Modified by " .. ns.AddonName)) .. "|r"
	return type(text) == "string" and (text .. "\n\n" .. note) or note
end

-------------------------------------------------------------------------------
-- Max Foreground FPS Slider Uncap (Always On) — See Notes.md: max-fps-slider-uncap
-------------------------------------------------------------------------------

local RAISED_MAX_FPS = 1000 -- replacement slider maximum
local RAISED_MAX_TARGET_FPS = 300 -- Target FPS slider maximum; the targetFPS CVar tops out here
local MAX_FPS_STEP = 2 -- FPS increment per slider step, replacing the stock 1

-- Variable of the proxy setting behind the "Max Foreground FPS" checkbox+slider row.
local FPS_SLIDER_VARIABLE = "PROXY_FOREGROUND_FPS"

-- See Notes.md: fps-stock-capture
local fpsStock

-- True when the row was found and patched (or already wide enough), false if not located yet.
function ns.UI:ApplyMaxFPSSliderPatch()
	local _, data = FindRow(FPS_SLIDER_VARIABLE)
	if not (data and type(data.sliderOptions) == "table") then
		return false
	end

	local options = data.sliderOptions
	fpsStock = fpsStock or {
		maxValue = options.maxValue,
	}
	if type(fpsStock.maxValue) ~= "number" or RAISED_MAX_FPS <= fpsStock.maxValue then
		return true
	end

	options.maxValue = RAISED_MAX_FPS
	-- options.steps is a step *count*: recompute so each step is MAX_FPS_STEP FPS.
	if type(options.minValue) == "number" then
		options.steps = (RAISED_MAX_FPS - options.minValue) / MAX_FPS_STEP
	end

	return true
end

-------------------------------------------------------------------------------
-- Blizzard Settings PotatoeOptimizer Reacts to or Overrides — See Notes.md: modified-settings-schema
-------------------------------------------------------------------------------

-- See Notes.md: target-fps-row-lookup
local TARGET_FPS_VARIABLE = "PROXY_TARGET_FPS"
local TARGET_FPS_ALTERNATES = { "targetFPS", "useTargetFPS" }
local TARGET_FPS_ROW_NAME = "Target FPS"

-- See Notes.md: target-fps-entry-locked
local TARGET_FPS_ENTRY = {
	variable = TARGET_FPS_VARIABLE,
	altVariables = TARGET_FPS_ALTERNATES,
	rowName = TARGET_FPS_ROW_NAME,
	note = ("PotatoeOptimizer keeps this enabled at %d FPS so Variable Rate Shading, Dynamic Render Scale, and loading screen performance have a frame rate target to work against."):format(ns.targetFPSDefault),
	disable = true,
}

local MODIFIED_SETTINGS = {
	-- See Notes.md: modified-settings-fps-slider-entry
	{ variable = FPS_SLIDER_VARIABLE,
		note = "PotatoeOptimizer raises this slider's cap from 200 to 1000 FPS." },

	-- These six (five on Forever) are watched live: Logic\Events.lua's CVAR_UPDATE handler re-applies on change.
	{ variable = "graphicsShadowQuality",     frameKey = "ShadowQuality",
		note = "Re-applies PotatoeOptimizer's Soft Shadows, Shadow Blend Cascades, Shadow Texture Size, and Shadow Cascades settings." },
	{ variable = "graphicsParticleDensity",   frameKey = "ParticleDensity",
		note = "Re-applies PotatoeOptimizer's Weather Density and Multi-Texture Particle Density settings." },
	{ variable = "graphicsLiquidDetail",      frameKey = "LiquidDetail",
		note = "Re-applies PotatoeOptimizer's Ripple Detail setting." },
	{ variable = "graphicsTextureResolution", frameKey = "TextureResolution",
		note = "Re-applies PotatoeOptimizer's Component Texture Level setting." },
	{ variable = "graphicsComputeEffects",    frameKey = "ComputeEffects",
		note = "Re-applies PotatoeOptimizer's Clustered Shading setting." },

	-- See Notes.md: modified-settings-lod-aggregates
	{ variable = "graphicsViewDistance",      frameKey = "ViewDistance",
		note = "PotatoeOptimizer manages this setting under Content Settings.", disable = true },
	{ variable = "graphicsEnvironmentDetail", frameKey = "EnvironmentDetail",
		note = "PotatoeOptimizer manages this setting under Content Settings.", disable = true },
	{ variable = "graphicsGroundClutter",     frameKey = "GroundClutter",
		note = "PotatoeOptimizer manages this setting under Content Settings.", disable = true },

	-- Per-content Spell Density dropdown owns this CVar now.
	{ variable = "graphicsSpellDensity",      frameKey = "SpellDensity",
		note = "PotatoeOptimizer manages this setting under Content Settings.", disable = true },

	-- See Notes.md: render-scale-row
	{ variable = "PROXY_RESOLUTION_RENDER_SCALE", tooltipFrameKey = "Tooltip",
		note = "PotatoeOptimizer manages this setting under Content Settings.", disable = true },

	-- See Notes.md: resample-quality-row
	{ variable = "ResampleQuality", tooltipFrameKey = "Tooltip",
		note = "PotatoeOptimizer automatically manages this setting when Render Scale changes.", disable = true },
}

-- Forever hides the Sunshafts option, so Depth Effects has nothing to re-apply there.
if not ns.isForever then
	table.insert(MODIFIED_SETTINGS, 7, { variable = "graphicsDepthEffects", frameKey = "DepthEffects",
		note = "Re-applies PotatoeOptimizer's Sunshafts setting." })
end

-- See Notes.md: target-fps-conditional-registration
if not ns.isNotRetail then
	table.insert(MODIFIED_SETTINGS, TARGET_FPS_ENTRY)
end

-- See Notes.md: entry-extra-line
local function EntryExtraLine(entry)
	local lines = entry.note
	if entry.redirect then
		local line = ns.b .. "Use " .. ns.w .. entry.redirect .. ns.b .. " instead." .. "|r"
		lines = lines and (lines .. "\n" .. line) or line
	end
	if entry.disable and not entry.note then
		lines = ns.r .. "This setting is locked because PotatoeOptimizer manages it." .. "|r"
	end
	return lines
end

-- See Notes.md: find-entry-row
local function FindEntryRow(entry)
	local initializer, data, composite = FindRow(entry.variable)
	if data then return initializer, data, composite, entry.variable end

	for _, variable in ipairs(entry.altVariables or {}) do
		initializer, data, composite = FindRow(variable)
		if data then return initializer, data, composite, variable end
	end

	if entry.rowName then
		initializer, data, composite = FindRowByName(entry.rowName)
		if data then return initializer, data, composite, 'label "' .. entry.rowName .. '"' end
	end
end

-- See Notes.md: target-fps-slider-cap
local targetFPSStock

function ns.UI:ApplyTargetFPSSliderPatch()
	if ns.isNotRetail then return true end

	local _, data = FindEntryRow(TARGET_FPS_ENTRY)
	if not (data and type(data.sliderOptions) == "table") then
		return false
	end

	local options = data.sliderOptions
	targetFPSStock = targetFPSStock or { maxValue = options.maxValue }
	if type(targetFPSStock.maxValue) ~= "number" or RAISED_MAX_TARGET_FPS <= targetFPSStock.maxValue then
		return true
	end

	options.maxValue = RAISED_MAX_TARGET_FPS
	if type(options.minValue) == "number" then
		options.steps = (RAISED_MAX_TARGET_FPS - options.minValue) / MAX_FPS_STEP
	end

	return true
end

-------------------------------------------------------------------------------
-- Composite Rows (Advanced Quality Controls Section) — See Notes.md: composite-rows-overview
-------------------------------------------------------------------------------

-- See Notes.md: settings-tooltip-mechanism
local tooltipStock = setmetatable({}, { __mode = "k" })

local function AppendTooltipField(control, note)
	if type(control) ~= "table" then return end
	local stock = tooltipStock[control]
	if not stock then
		stock = { tooltipFunc = control.tooltipFunc, tooltipText = control.tooltipText }
		tooltipStock[control] = stock
	end

	if type(stock.tooltipFunc) == "function" then
		local original = stock.tooltipFunc
		control.tooltipFunc = function()
			original()
			SettingsTooltip:AddLine(" ")
			SettingsTooltip:AddLine(note, 1, 1, 1, true)
		end
	elseif type(stock.tooltipText) == "string" then
		control.tooltipText = stock.tooltipText .. "\n\n" .. note
	else
		control.tooltipText = note
	end
end

-- See Notes.md: tag-label-only-overlay
local function TagLabelOnly(control, note)
	if type(control) ~= "table" then return end
	local label = control.Text
	if type(label) ~= "table" or control.poptLabelOverlay then return end

	local overlay = CreateFrame("Frame", nil, control)
	local interactive = control.Control or control.SliderWithSteppers
	overlay:SetPoint("TOPLEFT", control, "TOPLEFT", 0, 0)
	overlay:SetPoint("BOTTOMLEFT", control, "BOTTOMLEFT", 0, 0)
	if type(interactive) == "table" then
		overlay:SetPoint("RIGHT", interactive, "LEFT", 0, 0)
	else
		overlay:SetPoint("RIGHT", label, "RIGHT", 0, 0)
	end
	overlay:SetFrameLevel(control:GetFrameLevel() + 1)
	overlay:EnableMouse(true)
	overlay:SetScript("OnEnter", function()
		if control.tooltipAnchorParent then
			SettingsTooltip:SetOwner(control.tooltipAnchorParent, control.tooltipAnchoring, control.tooltipXOffset, control.tooltipYOffset)
		else
			SettingsTooltip:SetOwner(control, control.tooltipAnchoring, control.tooltipXOffset, control.tooltipYOffset)
		end
		if type(control.tooltipFunc) == "function" then
			control.tooltipFunc()
		elseif type(control.tooltipText) == "string" then
			SettingsTooltip:SetText(control.tooltipText, nil, nil, nil, nil, true)
		end
		SettingsTooltip:AddLine(" ")
		SettingsTooltip:AddLine(note, 1, 1, 1, true)
		SettingsTooltip:Show()
	end)
	overlay:SetScript("OnLeave", function()
		SettingsTooltip:Hide()
	end)
	control.poptLabelOverlay = overlay
end

-- See Notes.md: reenable-on-hide
local reenableHooked = setmetatable({}, { __mode = "k" })

local function EnableRecursive(frame)
	if type(frame) ~= "table" then return end
	if type(frame.SetEnabled) == "function" then
		frame:SetEnabled(true)
	elseif type(frame.Enable) == "function" then
		frame:Enable()
	end
	if type(frame.EnableMouse) == "function" then
		frame:EnableMouse(true)
	end
end

-- See Notes.md: reenable-on-hide
local function HookReenableOnHide(frame)
	if reenableHooked[frame] or type(frame) ~= "table" or type(frame.HookScript) ~= "function" then return end
	reenableHooked[frame] = true
	frame:HookScript("OnHide", EnableRecursive)
end

-- See Notes.md: disable-recursive
local function DisableRecursive(frame)
	if type(frame) ~= "table" then return end
	if type(frame.SetEnabled) == "function" then
		frame:SetEnabled(false)
	elseif type(frame.Disable) == "function" then
		frame:Disable()
	end
	if type(frame.EnableMouse) == "function" then
		frame:EnableMouse(false)
	end
	HookReenableOnHide(frame)
	if type(frame.GetChildren) == "function" then
		for _, child in ipairs({ frame:GetChildren() }) do
			DisableRecursive(child)
		end
	end
end

-- See Notes.md: disable-composite-control
local function DisableCompositeControl(control)
	if type(control) ~= "table" then return end
	local target = control.Control or control.SliderWithSteppers
	DisableRecursive(target)
end

-- Initializers already hooked, so InitFrame isn't wrapped twice.
local hookedInitializers = {}

-- Initializers already given the disable predicate, so it isn't stacked (harmless but wasteful).
local disabledInitializers = {}

-- See Notes.md: composite-container-key
local COMPOSITE_CONTAINER_KEY = "BaseQualityControls"

-- See Notes.md: raid-tab-key
local RAID_TAB_KEY = "RaidTab"
local RAID_TAB_NOTE = "This tab is disabled by PotatoeOptimizer. Manage raid and battleground graphics settings under PotatoeOptimizer's Content Types instead."

-- See Notes.md: disable-tab-preserving-hover
local function DisableTabPreservingHover(tab)
	if type(tab) ~= "table" then return end
	if type(tab.SetEnabled) == "function" then
		tab:SetEnabled(false)
	elseif type(tab.Disable) == "function" then
		tab:Disable()
	end
end

-- See Notes.md: tag-raid-tab
local function TagRaidTab(tab)
	if type(tab) ~= "table" or tab.poptRaidTabOverlay then return end
	local overlay = CreateFrame("Frame", nil, tab)
	overlay:SetAllPoints(tab)
	overlay:SetFrameLevel(tab:GetFrameLevel() + 1)
	overlay:EnableMouse(true)
	overlay:SetScript("OnEnter", function()
		GameTooltip:SetOwner(tab, "ANCHOR_RIGHT")
		GameTooltip:SetText(ns.r .. RAID_TAB_NOTE .. "|r", nil, nil, nil, nil, true)
		GameTooltip:Show()
	end)
	overlay:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)
	tab.poptRaidTabOverlay = overlay
end

-- See Notes.md: tag-composite-frame
local function TagCompositeFrame(frame)
	if type(frame) ~= "table" then return end

	local container = frame[COMPOSITE_CONTAINER_KEY]
	if type(container) == "table" then
		for _, entry in ipairs(MODIFIED_SETTINGS) do
			local control = entry.frameKey and container[entry.frameKey]
			if control then
				local note = TagNote(nil, EntryExtraLine(entry))
				-- See Notes.md: tag-composite-frame-label-only
				TagLabelOnly(control, note)

				if entry.disable then
					DisableCompositeControl(control)
				end
			end
		end
	end

	local raidTab = frame[RAID_TAB_KEY]
	if type(raidTab) == "table" then
		DisableTabPreservingHover(raidTab)
		TagRaidTab(raidTab)
	end
end

-- See Notes.md: tag-composite-row
local function TagCompositeRow(initializer)
	if not initializer then return end
	if not hookedInitializers[initializer] and type(initializer.InitFrame) == "function" then
		hookedInitializers[initializer] = true
		hooksecurefunc(initializer, "InitFrame", function(_, frame)
			TagCompositeFrame(frame)
		end)
	end
	if type(initializer.frame) == "table" then
		TagCompositeFrame(initializer.frame)
	end
end

-- Mirrors TagCompositeFrame/TagCompositeRow, but for a plain row's own dedicated tooltip child.
local function TagPlainRowFrame(entry, note, frame)
	local target = type(frame) == "table" and frame[entry.tooltipFrameKey]
	AppendTooltipField(target, note)
end

local function TagPlainRowTooltipFrame(initializer, entry, note)
	if not (initializer and entry.tooltipFrameKey) then return end
	if not hookedInitializers[initializer] and type(initializer.InitFrame) == "function" then
		hookedInitializers[initializer] = true
		hooksecurefunc(initializer, "InitFrame", function(_, frame)
			TagPlainRowFrame(entry, note, frame)
		end)
	end
	if type(initializer.frame) == "table" then
		TagPlainRowFrame(entry, note, initializer.frame)
	end
end

-------------------------------------------------------------------------------
-- Plain Row Disable — See Notes.md: plain-row-disable-overview
-------------------------------------------------------------------------------

-- See Notes.md: setting-stock-capture
local settingStock = {}

-- Returns the number of rows tagged (or hooked, for composite rows) this pass.
function ns.UI:ApplyModifiedSettingTags()
	local tagged = 0
	for _, entry in ipairs(MODIFIED_SETTINGS) do
		local initializer, data, composite = FindEntryRow(entry)
		if data then
			if composite then
				TagCompositeRow(initializer)
			else
				local extra = EntryExtraLine(entry)

				if entry.tooltipFrameKey then
					-- See Notes.md: plain-row-dedicated-tooltip-frame
					TagPlainRowTooltipFrame(initializer, entry, TagNote(nil, extra))
				else
					local stock = settingStock[entry.variable]
					if not stock then
						stock = {
							tooltip       = data.tooltip,
							cbTooltip     = data.cbTooltip,
							sliderTooltip = data.sliderTooltip,
						}
						settingStock[entry.variable] = stock
					end

					data.tooltip = TagNote(stock.tooltip, extra)
					if stock.cbTooltip then
						data.cbTooltip = TagNote(stock.cbTooltip, extra)
					end
					if stock.sliderTooltip then
						data.sliderTooltip = TagNote(stock.sliderTooltip, extra)
					end
				end

				-- See Notes.md: plain-rows-only-disable
				if entry.disable then
					if initializer and not disabledInitializers[initializer]
						and type(initializer.AddModifyPredicate) == "function" then
						initializer:AddModifyPredicate(function() return false end)
						disabledInitializers[initializer] = true
					end
				end
			end

			tagged = tagged + 1
		end
	end
	return tagged
end

-------------------------------------------------------------------------------
-- Apply at Login and Settings-Panel Open — See Notes.md: apply-at-login-overview
-------------------------------------------------------------------------------

local warnedFPS, warnedTargetFPS = false, false

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
	ns.UI:ApplyMaxFPSSliderPatch()
	ns.UI:ApplyTargetFPSSliderPatch()
	ns.UI:ApplyModifiedSettingTags()
end)

if SettingsPanel and SettingsPanel.HookScript then
	SettingsPanel:HookScript("OnShow", function()
		if not ns.UI:ApplyMaxFPSSliderPatch() and not warnedFPS then
			warnedFPS = true
			ns:Print("Couldn't locate Blizzard's Max Foreground FPS slider, so its cap was not raised.")
		end

		if not ns.UI:ApplyTargetFPSSliderPatch() and not warnedTargetFPS then
			warnedTargetFPS = true
			ns:Print("Couldn't locate Blizzard's Target FPS slider, so its cap was not raised.")
		end

		ns.UI:ApplyModifiedSettingTags()
	end)
end
