local ADDON, ns = ...

local UI = ns.UI

-------------------------------------------------------------------------------
-- Copyable Text Popup
--   A small window holding one line of text in a selected EditBox, so the
--   player can Ctrl+C it. Settings rows can't host an EditBox directly, so
--   this is reached via a button instead.
-------------------------------------------------------------------------------

local function GetCopyTextFrame()
	if UI.CopyTextFrame then
		return UI.CopyTextFrame
	end

	local frame = CreateFrame("Frame", "PotatoeOptimizerCopyTextFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(360, 110)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame.CloseButton:SetScript("OnClick", function() frame:Hide() end)
	frame.TitleText:ClearAllPoints()
	frame.TitleText:SetPoint("TOP", frame, "TOP", 0, -5)
	frame:Hide()

	tinsert(UISpecialFrames, "PotatoeOptimizerCopyTextFrame")

	frame.hint = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	frame.hint:SetPoint("TOPLEFT", frame.InsetBg, "TOPLEFT", 12, -14)
	frame.hint:SetPoint("TOPRIGHT", frame.InsetBg, "TOPRIGHT", -12, -14)
	frame.hint:SetJustifyH("LEFT")
	frame.hint:SetText("Press " .. ns.b .. "Ctrl+C" .. ns.w .. " to Copy:")

	local box = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
	box:SetSize(300, 20)
	box:SetPoint("TOP", frame.hint, "BOTTOM", 0, -12)
	box:SetAutoFocus(false)
	box:SetScript("OnEscapePressed", box.ClearFocus)
	box:SetScript("OnEnterPressed", box.ClearFocus)
	-- Read-only in spirit, not enforced: the text resets every time the window is shown.
	box:SetScript("OnKeyDown", function(self, key)
		if key == "C" and IsControlKeyDown() then
			-- Deferred a tick so the native clipboard copy finishes before the box disappears.
			C_Timer.After(0, function() frame:Hide() end)
		end
	end)
	frame.box = box

	UI.CopyTextFrame = frame
	return frame
end

-- title shows in the frame's title bar; text is pre-selected in the box.
function ns.UI:ShowCopyableText(title, text)
	local frame = GetCopyTextFrame()
	frame.TitleText:SetText(title)
	frame.box:SetText(text)
	frame:Show()
	frame.box:SetFocus()
	frame.box:HighlightText()
end
