local ADDON, ns = ...

local UI = ns.UI
local Registry = ns.Registry

-------------------------------------------------------------------------------
-- Widget Factory (Built on InterfacePanelLib) — See Notes.md: widget-factory-overview
-------------------------------------------------------------------------------

local Panel = InterfacePanelLib:RegisterAddon(ADDON)
UI.Panel = Panel

-------------------------------------------------------------------------------
-- Categories / Layout
-------------------------------------------------------------------------------

function UI:CreateCategory(name)
	return Panel:CreateCategory({ Name = name })
end

function UI:CreateSubcategory(parentCategory, name)
	return Panel:CreateSubcategory({ Parent = parentCategory, Name = name })
end

function UI:CreateHeader(category, name, tooltip)
	return Panel:CreateHeader({ Category = category, Name = name, Tooltip = tooltip })
end

function UI:CreateButton(category, name, buttonText, callback, tooltip)
	return Panel:CreateButton({
		Category   = category,
		Name       = name,
		ButtonText = buttonText,
		OnClick    = callback,
		Tooltip    = tooltip,
	})
end

-------------------------------------------------------------------------------
-- Proxy Setting Registration
--   Builds the shared widget options for an entry: the proxy Get/SetValue pair
--   plus the entry's Registry bookkeeping (Add + SeedValue at creation, exactly
--   as before).
-------------------------------------------------------------------------------

-- See Notes.md: shift-mirror-dropdown-gesture
-- Checkboxes and sliders commit on the click itself, so Shift can simply be held.
-- Dropdowns cannot: holding Shift swallows the click that would open the menu, so
-- the menu has to be opened first and Shift held only for the selection.
local SHIFT_HINT = "\n\nShift-Click: " .. ns.w .. " Applies this setting to every content type."

local SHIFT_HINT_DROPDOWN = "\n\nShift-Click: " .. ns.w .. " Open this dropdown first, then hold Shift while clicking a value to apply it to every content type."

local SHIFT_WARN_DROPDOWN = "\n\nHolding Shift before opening the dropdown will stop it from opening."

-- See Notes.md: tooltip-recommended-from-quality
local RECOMMENDED_MARKER = "Recommended: " .. ns.w

local function FormatRecommendedValue(entry, def, value)
	if entry.widget == "checkbox" then
		return value and "Enabled" or "Disabled"
	end

	if entry.widget == "dropdown" then
		local numValue = tonumber(value)
		for i, option in ipairs(def.values or {}) do
			local numOption = tonumber(option)
			if option == value or (numOption and numValue and ns:IsNearlyEqual(numOption, numValue)) then
				return def.labels and def.labels[i] or tostring(option)
			end
		end
		return tostring(value)
	end

	local n = tonumber(value)
	if not n then return tostring(value) end
	if def.format == "bytesMB" then
		return string.format(def.decimals and "%.2f MB" or "%d MB", n / (1024 * 1024))
	elseif def.format == "ms" then
		return string.format("%d ms", n)
	elseif def.decimals then
		return string.format("%.2f", n)
	end
	return tostring(ns:Round(n, 2))
end

-- Swaps the text after "Recommended: " (up to the next color code or line break)
-- for the Quality profile's value. Tooltips without that line, or whose line
-- says "User Preference", are left alone.
local USER_PREFERENCE = "User Preference"

local function ApplyQualityRecommendation(entry, def, tooltip)
	if type(tooltip) ~= "string" or not def then return tooltip end

	local _, markerEnd = tooltip:find(RECOMMENDED_MARKER, 1, true)
	if not markerEnd then return tooltip end
	if tooltip:sub(markerEnd + 1, markerEnd + #USER_PREFERENCE) == USER_PREFERENCE then return tooltip end

	local value = ns.Apply:GetTooltipRecommendedValue(entry)
	if value == nil then return tooltip end

	local rest = tooltip:sub(markerEnd + 1)
	local stop = rest:find("[\124\n]")
	local tail = stop and rest:sub(stop) or ""
	return tooltip:sub(1, markerEnd) .. FormatRecommendedValue(entry, def, value) .. tail
end

local function BuildProxyOptions(category, entry, displayName, tooltip, def)
	-- Kept on the entry so the shift-click announcement can name the setting.
	entry.name = displayName

	Registry:Add(entry)
	Registry:SeedValue(entry)

	tooltip = ApplyQualityRecommendation(entry, def, tooltip)

	-- See Notes.md: shift-mirror-overview
	local mirrorable = ns.Apply:IsShiftMirrorable(entry)
	if mirrorable then
		if entry.widget == "dropdown" then
			tooltip = (tooltip or "") .. ns.b .. SHIFT_HINT_DROPDOWN .. ns.r .. SHIFT_WARN_DROPDOWN
		else
			tooltip = (tooltip or "") .. ns.b .. SHIFT_HINT
		end
	end

	return {
		Category = category,
		Name     = displayName,
		Variable = entry.key,
		Type     = entry.kind,
		Default  = entry.default,
		Tooltip  = tooltip,
		GetValue = function()
			local value = POTATOEOPT_SETTINGS[entry.key]
			if value == nil then
				value = entry.default
				POTATOEOPT_SETTINGS[entry.key] = value
			end
			return value
		end,
		SetValue = function(value)
			if entry.kind == "number" and entry.decimals then
				value = ns:Round(value, 2)
			end
			POTATOEOPT_SETTINGS[entry.key] = value
			-- Adopting a value another addon already wrote to the CVar: just store it.
			if ns.Apply:IsAdoptingExternal() then return end
			ns.Apply:OnSettingChanged(entry, value)

			-- Checked last so the clicked widget always lands first, and skipped while a
			-- mirror is already running (SetWidgetValue re-enters this same setter).
			if mirrorable and IsShiftKeyDown() and not ns.Apply:IsMirroring() then
				ns.Apply:MirrorToAllContentTypes(entry, value)
			end
		end,
	}
end

-------------------------------------------------------------------------------
-- Checkbox
-------------------------------------------------------------------------------

-- def fields: name, variable, default, tooltip, isCVar, special, parent, indent, enabledIf
-- opts fields: keyPrefix, scope, contentVar, indent, siblings
function UI:CreateCheckbox(category, def, opts)
	local entry = {
		key        = opts.keyPrefix .. def.variable,
		cvar       = (def.isCVar ~= false) and def.variable or nil,
		kind       = "boolean",
		widget     = "checkbox",
		default    = def.default,
		scope      = opts.scope,
		contentVar = opts.contentVar,
		special    = def.special,
	}

	local options = BuildProxyOptions(category, entry, def.name, def.tooltip, def)
	options.EnabledIf = def.enabledIf

	-- def.indent nests the row visually only, for a sub-option usable whatever the row above is set to.
	options.Indent = def.indent or opts.indent

	-- def.parent nests and greys this row under an earlier checkbox in the same list while it's unchecked.
	if def.parent and opts.siblings then
		options.Parent = opts.siblings[def.parent]
	end

	local initializer, setting = Panel:CreateCheckbox(options)
	if opts.siblings then
		opts.siblings[def.variable] = initializer
	end
	Registry:BindSetting(entry.key, setting)
	return initializer
end

-------------------------------------------------------------------------------
-- Slider
-------------------------------------------------------------------------------

-- Map the definition's format flags onto the library's formatter options.
local function ApplySliderFormatOptions(options, def)
	if def.format == "bytesMB" then
		options.Format      = "MB"
		options.FormatScale = 1024 * 1024
		if def.decimals then
			options.Decimals = 2
		end
	elseif def.format == "MB" then
		options.Format = "MB"
	elseif def.format == "ms" then
		options.Format = "ms"
	elseif def.decimals then
		options.Decimals = 2
	end
end

-- def fields: name, variable, min, max, step, default, tooltip, isCVar, special, format, decimals
function UI:CreateSlider(category, def, opts)
	local entry = {
		key        = opts.keyPrefix .. def.variable,
		cvar       = (def.isCVar ~= false) and def.variable or nil,
		kind       = "number",
		widget     = "slider",
		default    = def.default,
		min        = def.min,
		max        = def.max,
		decimals   = def.decimals,
		scope      = opts.scope,
		contentVar = opts.contentVar,
		special    = def.special,
	}

	local options = BuildProxyOptions(category, entry, def.name, def.tooltip, def)
	options.Min    = def.min
	options.Max    = def.max
	options.Step   = def.step
	options.Indent = def.indent or opts.indent
	ApplySliderFormatOptions(options, def)

	-- Same opts.siblings nesting as UI:CreateCheckbox's def.parent.
	if def.parent and opts.siblings then
		options.Parent = opts.siblings[def.parent]
	end

	-- See Notes.md: neighborhood-preload-streaming-override
	if def.neighborhoodOverride then
		local baseGetValue = options.GetValue
		options.GetValue = function()
			if POTATOEOPT_SETTINGS.lastAppliedContentType == "Neighborhood" then
				return def.max
			end
			return baseGetValue()
		end
		options.EnabledIf = function()
			return POTATOEOPT_SETTINGS.lastAppliedContentType ~= "Neighborhood"
		end
	end

	local initializer, setting = Panel:CreateSlider(options)
	Registry:BindSetting(entry.key, setting)
	return initializer
end

-------------------------------------------------------------------------------
-- Dropdown
--   Options carry the ACTUAL value (CVar value), not an index, so the saved
--   value can be applied directly at login without a mapping table.
-------------------------------------------------------------------------------

-- def fields: name, variable, values, labels, default, tooltip, isCVar, special, enabledIf
function UI:CreateDropdown(category, def, opts)
	local entry = {
		key        = opts.keyPrefix .. def.variable,
		cvar       = (def.isCVar ~= false) and def.variable or nil,
		kind       = type(def.default),
		widget     = "dropdown",
		default    = def.default,
		values     = def.values,
		scope      = opts.scope,
		contentVar = opts.contentVar,
		special    = def.special,
	}

	local options = BuildProxyOptions(category, entry, def.name, def.tooltip, def)
	options.EnabledIf = def.enabledIf

	local entries = {}
	for i, value in ipairs(def.values) do
		entries[i] = { Value = value, Label = def.labels[i] }
	end
	options.Options = entries

	local initializer, setting = Panel:CreateDropdown(options)
	Registry:BindSetting(entry.key, setting)
	return initializer
end

-------------------------------------------------------------------------------
-- Checkbox + Slider Composite (Nameplate Max Distance)
-------------------------------------------------------------------------------

-- See Notes.md: checkbox-slider-enabledif-fallback
local function ApplyCompositeEnabledOverlay(frame, enabledIf, tooltipText)
	if type(frame) ~= "table" then return end

	local overlay = frame.poptEnabledOverlay
	if not overlay then
		overlay = CreateFrame("Frame", nil, frame)
		overlay:SetAllPoints(frame)
		overlay:SetFrameLevel(frame:GetFrameLevel() + 10)
		overlay:EnableMouse(true)
		overlay:SetScript("OnEnter", function(self)
			SettingsTooltip:SetOwner(self, "ANCHOR_RIGHT")
			SettingsTooltip:SetText(tooltipText, nil, nil, nil, nil, true)
			SettingsTooltip:Show()
		end)
		overlay:SetScript("OnLeave", function()
			SettingsTooltip:Hide()
		end)
		frame.poptEnabledOverlay = overlay
	end

	local enabled = enabledIf()
	overlay:SetShown(not enabled)
	frame:SetAlpha(enabled and 1 or 0.5)
end

-- checkboxDef.enabledIf gates the whole row (checkbox and slider together), same as UI:CreateCheckbox's.
function UI:CreateCheckboxSlider(category, opts, sliderDef, checkboxDef)
	local sliderEntry = {
		key        = opts.keyPrefix .. sliderDef.variable,
		cvar       = nil, -- writes handled by the special handler
		kind       = "number",
		widget     = "slider",
		default    = sliderDef.default,
		min        = sliderDef.min,
		max        = sliderDef.max,
		scope      = opts.scope,
		contentVar = opts.contentVar,
		special    = sliderDef.special,
	}

	local checkboxEntry = {
		key        = opts.keyPrefix .. sliderDef.variable .. "_CheckBox",
		cvar       = nil,
		kind       = "boolean",
		widget     = "checkbox",
		default    = checkboxDef.default,
		scope      = opts.scope,
		contentVar = opts.contentVar,
		special    = checkboxDef.special,
	}

	local sliderOptions = BuildProxyOptions(category, sliderEntry, sliderDef.name, sliderDef.tooltip, sliderDef)
	sliderOptions.Min  = sliderDef.min
	sliderOptions.Max  = sliderDef.max
	sliderOptions.Step = sliderDef.step

	local checkboxOptions = BuildProxyOptions(category, checkboxEntry, checkboxDef.name, checkboxDef.tooltip, checkboxDef)

	local initializer, cbSetting, sliderSetting = Panel:CreateCheckboxSlider({
		Category   = category,
		Checkbox   = checkboxOptions,
		Slider     = sliderOptions,
		SearchTags = { checkboxDef.name, sliderDef.name },
		EnabledIf  = checkboxDef.enabledIf,
	})

	-- See Notes.md: checkbox-slider-enabledif-fallback
	if checkboxDef.enabledIf then
		hooksecurefunc(initializer, "InitFrame", function(_, frame)
			ApplyCompositeEnabledOverlay(frame, checkboxDef.enabledIf, checkboxDef.tooltip)
		end)
		if type(initializer.frame) == "table" then
			ApplyCompositeEnabledOverlay(initializer.frame, checkboxDef.enabledIf, checkboxDef.tooltip)
		end
	end

	Registry:BindSetting(sliderEntry.key, sliderSetting)
	Registry:BindSetting(checkboxEntry.key, cbSetting)
	return initializer
end

-------------------------------------------------------------------------------
-- Convenience: Create a Whole List of Widgets from a Definitions Table
-------------------------------------------------------------------------------

-- See Notes.md: definition-availability-predicate
local function IsDefinitionAvailable(def)
	if def.retailOnly and ns.isNotRetail then return false end
	if def.classicOnly and not ns.isNotRetail then return false end
	if def.available and not def.available() then return false end
	-- A CVar-backed setting only appears where the client actually has that CVar.
	if def.isCVar ~= false and ns.CVars:Get(def.variable) == nil then return false end
	return true
end

-- True when any definition across the given tables would produce a widget,
-- so a section header can be skipped when everything under it is filtered out.
function UI:AnyDefinitionAvailable(...)
	for i = 1, select("#", ...) do
		for _, def in ipairs(select(i, ...) or {}) do
			if IsDefinitionAvailable(def) then return true end
		end
	end
	return false
end

function UI:CreateCheckboxes(category, defs, opts)
	-- Collects each row's initializer so a later def can nest under an earlier one by name.
	opts.siblings = opts.siblings or {}
	for _, def in ipairs(defs) do
		if IsDefinitionAvailable(def) then
			UI:CreateCheckbox(category, def, opts)
		end
	end
end

function UI:CreateSliders(category, defs, opts)
	for _, def in ipairs(defs) do
		if IsDefinitionAvailable(def) then
			local sliderDef = def
			if opts.contentVar == "Neighborhood" and def.variable == "particleMTDensity" then
				sliderDef = {}
				for key, value in pairs(def) do
					sliderDef[key] = value
				end
				sliderDef.tooltip = def.tooltip .. " Recommended to set to 100 for Neighborhood content."
			end
			UI:CreateSlider(category, sliderDef, opts)
		end
	end
end

function UI:CreateDropdowns(category, defs, opts)
	for _, def in ipairs(defs) do
		if IsDefinitionAvailable(def) then
			UI:CreateDropdown(category, def, opts)
		end
	end
end
