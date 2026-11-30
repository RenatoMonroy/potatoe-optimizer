local ADDON, ns = ...

local UI = ns.UI

-------------------------------------------------------------------------------
-- Preset Info Popup
--   Shows the view distance / LOD values used by the graphics preset
--   currently selected for a content type.
-------------------------------------------------------------------------------

local function GetPresetInfoFrame()
	if UI.PresetInfoFrame then
		return UI.PresetInfoFrame
	end

	local maxRows = #ns.Data.presetDisplayInfo

	local frame = CreateFrame("Frame", "PotatoeOptimizerPresetInfoFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(300, 348)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame.CloseButton:SetScript("OnClick", function() frame:Hide() end)
	frame.TitleText:ClearAllPoints()
	frame.TitleText:SetPoint("TOP", frame, "TOP", 0, -5)
	frame:Hide()

	tinsert(UISpecialFrames, "PotatoeOptimizerPresetInfoFrame")

	frame.rows = {}
	for i = 1, maxRows do
		local row = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
		row:SetJustifyH("LEFT")
		if i == 1 then
			row:SetPoint("TOPLEFT", frame.InsetBg, "TOPLEFT", 12, -12)
		else
			row:SetPoint("TOPLEFT", frame.rows[i - 1], "BOTTOMLEFT", 0, -6)
		end
		frame.rows[i] = row
	end

	UI.PresetInfoFrame = frame
	return frame
end

function UI:ShowPresetInfoPopup(contentType)
	local frame = GetPresetInfoFrame()

	local preset = POTATOEOPT_SETTINGS["GraphicsPresets_" .. contentType.variable] or contentType.defaultPreset
	local presetName = ns.Data.presetNames[preset] or "Unknown"

	frame.TitleText:SetText(contentType.name .. " (" .. presetName .. ")")

	local values = ns.Apply:GetPresetDisplayValues(preset)
	for i, row in ipairs(frame.rows) do
		local entry = values[i]
		if entry then
			row:SetText(ns.b .. entry.name .. ": " .. ns.w .. tostring(entry.value))
			row:Show()
		else
			row:Hide()
		end
	end

	frame:Show()
end
