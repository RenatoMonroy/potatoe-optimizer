local ADDON, ns = ...

local UI = ns.UI

-------------------------------------------------------------------------------
-- Unified Message Window — See Notes.md: onboarding-window-overview
-------------------------------------------------------------------------------

local WAITING_TEXT = "PotatoeOptimizer is starting for the first time.\n\nPlease wait while your settings are configured.\n\nThis window will update when setup is complete."

local COMPLETE_TEXT = "Setup is complete!\n\nClick ".. ns.b .. "Restart" .. ns.w .. " below to restart the graphics and sound engines.\n\nThe tutorial will begin once the restart finishes."

local WELCOME_TEXT = "Click the " .. ns.b .. "Continue" .. ns.w .. " button below to start the new user experience tutorial."

local TUTORIAL_RELOAD_TEXT = "You're all set!\n\nClick " .. ns.b .. "Reload UI" .. ns.w .. " below to save your settings and finish the tutorial."

local FINAL_TEXT = "The tutorial is complete!"
	.. "\n\nType " .. ns.b .. "/popt" .. ns.w .. " to open the addon settings, or " .. ns.b .. "/popt help" .. ns.w .. " to view available slash commands."
	.. ns.r .. "\n\nIf you're unhappy with the addon, use the Uninstall button under the PotatoeOptimizer category before disabling or uninstalling it."

local function GetSetupFrame()
	if UI.SetupFrame then
		return UI.SetupFrame
	end

	local frame = CreateFrame("Frame", "PotatoeOptimizerSetupFrame", UIParent, "BasicFrameTemplateWithInset")
	frame:SetSize(320, 200)
	frame:SetPoint("CENTER", 0, 200)
	frame:SetFrameStrata("DIALOG")
	frame:SetToplevel(true)
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)

	-- No way out until Reload UI: no close button, and never added to UISpecialFrames (no Escape).
	frame.CloseButton:Hide()
	frame.CloseButton:EnableMouse(false)
	frame.CloseButton:SetScript("OnClick", nil)

	-- See Notes.md: onboarding-faux-close-button
	local fauxCloseButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	fauxCloseButton:SetSize(24, 24)
	fauxCloseButton:SetPoint("CENTER", frame.CloseButton, "CENTER", -2, 0)
	fauxCloseButton:SetText("")
	fauxCloseButton:EnableMouse(false)
	-- One level behind the frame so the border draws over its edges as a flat filled patch.
	fauxCloseButton:SetFrameLevel(frame:GetFrameLevel() - 1)

	frame.TitleText:ClearAllPoints()
	frame.TitleText:SetPoint("TOP", frame, "TOP", 0, -5)
	frame.TitleText:SetText("PotatoeOptimizer Setup")
	frame:Hide()

	frame.text = frame:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
	frame.text:SetPoint("TOPLEFT", frame.InsetBg, "TOPLEFT", 12, -14)
	frame.text:SetPoint("TOPRIGHT", frame.InsetBg, "TOPRIGHT", -12, -14)
	frame.text:SetJustifyH("LEFT")
	frame.text:SetJustifyV("TOP")
	frame.text:SetWordWrap(true)

	-- See Notes.md: onboarding-action-button-reuse
	frame.actionButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	frame.actionButton:SetSize(120, 22)
	frame.actionButton:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
	frame.actionButton:Hide()

	-- Second button, only shown for Yes/No confirmations (see ShowConfirmStage).
	frame.cancelButton = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	frame.cancelButton:SetSize(90, 22)
	frame.cancelButton:Hide()

	-- See Notes.md: onboarding-reset-single-button-layout
	local function ResetToSingleButtonLayout()
		frame.cancelButton:Hide()
		frame.actionButton:SetSize(120, 22)
		frame.actionButton:ClearAllPoints()
		frame.actionButton:SetPoint("BOTTOM", frame, "BOTTOM", 0, 14)
	end

	-- See Notes.md: onboarding-helptip-system
	local HELPTIP_SYSTEM = "PotatoeOptimizerSetupArrow"

	local function PointHelpTipAtActionButton()
		if not HelpTip then return end
		HelpTip:Show(frame, {
			text = "Click Here to Continue",
			buttonStyle = HelpTip.ButtonStyle.None,
			targetPoint = HelpTip.Point.BottomEdgeCenter,
			alignment = HelpTip.Alignment.Center,
			system = HELPTIP_SYSTEM,
		}, frame.actionButton)
	end

	local function HideHelpTipOnActionButton()
		if not HelpTip then return end
		HelpTip:Hide(frame, frame.actionButton)
		if HelpTip.HideAllSystem then
			HelpTip:HideAllSystem(HELPTIP_SYSTEM)
		end
	end

	-- See Notes.md: onboarding-reload-stage
	frame.ShowReloadStage = function(text, onReload, title)
		ResetToSingleButtonLayout()
		frame.TitleText:SetText(title or "PotatoeOptimizer Setup")
		frame.text:SetText(text)
		frame.actionButton:SetText("Reload UI")
		frame.actionButton:SetScript("OnClick", function()
			if onReload then onReload() end
			ReloadUI()
		end)
		frame.actionButton:Enable()
		frame.actionButton:Show()
		PointHelpTipAtActionButton()
	end

	-- Single Restart button; onRestarted decides what the window turns into once the engines are back.
	local function ShowRestartButton(restartText, title, onRestarted)
		ResetToSingleButtonLayout()
		frame.TitleText:SetText(title or "PotatoeOptimizer Setup")
		frame.text:SetText(restartText)
		frame.actionButton:SetText("Restart")
		frame.actionButton:SetScript("OnClick", function()
			-- Checked before any state change: a refusal below would strand the button disabled.
			if ns:InCombat() then
				ns:Print("The restart can't be done during combat. Try again once you're out of combat.")
				return
			end
			frame.actionButton:Disable()
			-- Nothing to point at while disabled and mid-restart; the next stage re-shows it.
			HideHelpTipOnActionButton()
			ns:RestartAudioVideo(onRestarted)
		end)
		frame.actionButton:Enable()
		frame.actionButton:Show()
		-- Anchored to the button itself: still correct once the next stage relabels it.
		PointHelpTipAtActionButton()
	end

	-- See Notes.md: onboarding-restart-stage
	frame.ShowRestartStage = function(restartText, reloadText, onReload, title)
		ShowRestartButton(restartText, title, function()
			frame.ShowReloadStage(reloadText, onReload, title)
		end)
	end

	-- First-install flow: Restart goes straight into the tutorial. The reload happens at the
	-- end of the tutorial instead, so the Quality Setting picked during it is saved too.
	frame.ResetToRestartStage = function()
		ShowRestartButton(COMPLETE_TEXT, nil, function()
			frame.ShowWelcomeStage()
		end)
	end

	-- See Notes.md: onboarding-welcome-stage
	frame.ShowWelcomeStage = function()
		frame.TitleText:SetText("PotatoeOptimizer Tutorial")
		frame.text:SetText(WELCOME_TEXT)

		frame.actionButton:SetSize(120, 22)
		frame.actionButton:ClearAllPoints()
		frame.actionButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 14)
		frame.actionButton:SetText("Continue")
		frame.actionButton:SetScript("OnClick", function()
			HideHelpTipOnActionButton()
			frame:Hide()
			UI:StartOnboardingTour()
		end)
		frame.actionButton:Enable()
		frame.actionButton:Show()

		frame.cancelButton:SetSize(120, 22)
		frame.cancelButton:ClearAllPoints()
		frame.cancelButton:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 14)
		frame.cancelButton:SetText("Close")
		frame.cancelButton:SetScript("OnClick", function()
			HideHelpTipOnActionButton()
			frame:Hide()
		end)
		frame.cancelButton:Enable()
		frame.cancelButton:Show()

		-- Default tip text is already "Click Here to Continue".
		PointHelpTipAtActionButton()
	end

	-- See Notes.md: onboarding-final-stage
	frame.ShowFinalStage = function()
		frame.TitleText:SetText("PotatoeOptimizer Tutorial")
		HideHelpTipOnActionButton()
		frame.text:SetText(FINAL_TEXT)

		ResetToSingleButtonLayout()
		frame.actionButton:SetText("Close")
		frame.actionButton:SetScript("OnClick", function()
			frame:Hide()
		end)
		frame.actionButton:Enable()
		frame.actionButton:Show()
	end

	-- See Notes.md: onboarding-confirm-stage
	frame.ShowConfirmStage = function(title, text, acceptText, onAccept, cancelText, onCancel)
		HideHelpTipOnActionButton()

		frame.TitleText:SetText(title)
		frame.text:SetText(text)

		frame.actionButton:SetSize(90, 22)
		frame.actionButton:ClearAllPoints()
		frame.actionButton:SetPoint("BOTTOMRIGHT", frame, "BOTTOM", -6, 14)
		frame.actionButton:SetText(acceptText)
		frame.actionButton:SetScript("OnClick", function()
			-- See Notes.md: onboarding-confirm-stage
			frame.actionButton:Disable()
			frame.cancelButton:Disable()
			if onAccept then onAccept() end
		end)
		frame.actionButton:Enable()
		frame.actionButton:Show()

		frame.cancelButton:ClearAllPoints()
		frame.cancelButton:SetPoint("BOTTOMLEFT", frame, "BOTTOM", 6, 14)
		frame.cancelButton:SetText(cancelText)
		frame.cancelButton:SetScript("OnClick", function()
			frame:Hide()
			if onCancel then onCancel() end
		end)
		frame.cancelButton:Enable()
		frame.cancelButton:Show()
	end

	UI.SetupFrame = frame
	return frame
end

-- Shown as soon as a brand-new install begins the login apply chain.
function UI:ShowSetupStarting()
	local frame = GetSetupFrame()
	frame.text:SetText(WAITING_TEXT)
	frame.actionButton:Hide()
	frame:Show()
end

-- Re-shows the window even if the player closed it during the waiting state.
function UI:ShowSetupComplete()
	local frame = GetSetupFrame()
	frame.ResetToRestartStage()
	frame:Show()
end

-- See Notes.md: panels-pending-welcome-message
function UI:ShowWelcomeMessage()
	local frame = GetSetupFrame()
	frame.ShowWelcomeStage()
	frame:Show()
end

-- Last tutorial step: reload so everything changed during the tour (e.g. the Quality Setting)
-- is written to SavedVariables. Panels.lua shows the final message after the reload.
function UI:ShowTutorialReloadPrompt()
	local frame = GetSetupFrame()
	frame.ShowReloadStage(TUTORIAL_RELOAD_TEXT, function()
		if POTATOEOPT_SETTINGS then
			POTATOEOPT_SETTINGS.pendingTutorialComplete = true
		end
	end, "PotatoeOptimizer Tutorial")
	frame:Show()
end

-- See Notes.md: onboarding-final-message
function UI:ShowFinalMessage()
	local frame = GetSetupFrame()
	frame.ShowFinalStage()
	frame:Show()
end

-------------------------------------------------------------------------------
-- Guided In-Settings Tutorial — See Notes.md: onboarding-tour-overview
-------------------------------------------------------------------------------

local ONBOARDING_TOUR_SYSTEM = "PotatoeOptimizerOnboardingTour"

-- See Notes.md: onboarding-tour-stage-lifetime
local currentStage = nil

-- See Notes.md: onboarding-tour-closeable
local function ShowTourHelpTip(targetFrame, text, closeable)
	if not HelpTip or not targetFrame then return end
	local buttonStyle = HelpTip.ButtonStyle.None
	if closeable then
		buttonStyle = HelpTip.ButtonStyle.Close or HelpTip.ButtonStyle.None
	end
	-- See Notes.md: onboarding-tour-helptip-owner
	HelpTip:Show(UIParent, {
		text = text,
		buttonStyle = buttonStyle,
		targetPoint = HelpTip.Point.BottomEdgeCenter,
		alignment = HelpTip.Alignment.Center,
		system = ONBOARDING_TOUR_SYSTEM,
	}, targetFrame)
end

-- See Notes.md: onboarding-tour-arrow-anchor
local function ResolveArrowAnchor(rowFrame)
	-- Checkbox rows only support OnClick on their CheckButton child, not the row frame itself.
	return rowFrame.Button or rowFrame.Checkbox or rowFrame
end

local function HideTourHelpTips()
	if not HelpTip then return end
	if HelpTip.HideAllSystem then
		HelpTip:HideAllSystem(ONBOARDING_TOUR_SYSTEM)
	end
end

-- See Notes.md: onboarding-find-initializer-row
local function FindInitializerRowFrame(initializer)
	if not initializer then return nil end
	if not (SettingsPanel and SettingsPanel.Container and SettingsPanel.Container.SettingsList
		and SettingsPanel.Container.SettingsList.ScrollBox) then
		return nil
	end

	local found
	local ok = pcall(function()
		SettingsPanel.Container.SettingsList.ScrollBox:ForEachFrame(function(rowFrame, elementData)
			if found then return end
			if elementData == initializer then
				found = rowFrame
			end
		end)
	end)
	if not ok then return nil end
	return found
end

-- See Notes.md: onboarding-find-category-row
local function FindCategoryRowFrame(category)
	if not (category and category.ID) then return nil end
	if not (SettingsPanel and SettingsPanel.CategoryList and SettingsPanel.CategoryList.ScrollBox) then
		return nil
	end

	local found
	local ok = pcall(function()
		SettingsPanel.CategoryList.ScrollBox:ForEachFrame(function(rowFrame, elementData)
			if found then return end
			local wrapper = elementData and elementData.data
			local cat = wrapper and wrapper.category
			if not cat then return end

			if cat == category then
				found = rowFrame
				return
			end

			if type(cat) == "table" and cat.ID == category.ID then
				found = rowFrame
			end
		end)
	end)
	if not ok then return nil end
	return found
end

-- See Notes.md: onboarding-hook-tip-dismissal
local function HookTipDismissal(stageId, onCloseDismiss)
	if not (HelpTip and HelpTip.framePool and HelpTip.framePool.EnumerateActive) then return end
	pcall(function()
		for activeFrame in HelpTip.framePool:EnumerateActive() do
			if activeFrame.HookScript then
				activeFrame.poptOnboardingDismissStage = stageId
				activeFrame.poptOnboardingDismissFn = onCloseDismiss
				if not activeFrame.poptOnboardingHideHooked then
					activeFrame.poptOnboardingHideHooked = true
					activeFrame:HookScript("OnHide", function()
						if currentStage ~= activeFrame.poptOnboardingDismissStage then return end
						local fn = activeFrame.poptOnboardingDismissFn
						if fn then fn() end
					end)
				end
			end
		end
	end)
end

-- See Notes.md: onboarding-try-point-tour-arrow
local function TryPointTourArrow(findFrameFn, text, stageId, onAdvance, onCloseDismiss, attemptsLeft)
	if currentStage ~= stageId then return end
	attemptsLeft = attemptsLeft or 25

	local rowFrame = findFrameFn()
	if rowFrame then
		local anchor = ResolveArrowAnchor(rowFrame)
		ShowTourHelpTip(anchor, text, onCloseDismiss ~= nil)

		if onCloseDismiss then
			HookTipDismissal(stageId, onCloseDismiss)
		end

		-- See Notes.md: onboarding-advance-hook-rehook
		if onAdvance then
			anchor.poptOnboardingAdvanceStage = stageId
			anchor.poptOnboardingAdvanceFn = onAdvance
			anchor:HookScript("OnClick", function()
				if currentStage ~= anchor.poptOnboardingAdvanceStage then return end
				HideTourHelpTips()
				local fn = anchor.poptOnboardingAdvanceFn
				if fn then fn() end
			end)
		end
	elseif attemptsLeft > 0 then
		C_Timer.After(0.2, function()
			TryPointTourArrow(findFrameFn, text, stageId, onAdvance, onCloseDismiss, attemptsLeft - 1)
		end)
	end
end

local settingsPanelHideHooked = false

-- Clears any in-progress tour state; called before the "Restart Tutorial" checkbox re-shows the welcome window.
function UI:ResetOnboardingTour()
	HideTourHelpTips()
	currentStage = nil
end

-- Entry point: called by the welcome window's Continue button.
function UI:StartOnboardingTour()
	currentStage = "quality"

	if SettingsPanel and not settingsPanelHideHooked then
		settingsPanelHideHooked = true
		-- Safety net: don't leave a stale stage armed if the player closes the Settings window mid-tour.
		SettingsPanel:HookScript("OnHide", function()
			currentStage = nil
			HideTourHelpTips()
		end)
	end

	-- See Notes.md: onboarding-expand-category-tree
	ns:OpenSettingsCategory(ns.GraphicsSettingsCategory and ns.GraphicsSettingsCategory.ID)
	ns:OpenSettingsCategory(ns.ParentCategory and ns.ParentCategory.ID)

	TryPointTourArrow(function()
		return FindInitializerRowFrame(ns.QualitySettingsButtonInitializer)
	end, "Click Here to Apply the Quality Settings", "quality", nil)
end

-- See Notes.md: onboarding-finish-discord-stage
local function FinishDiscordStage()
	HideTourHelpTips()
	currentStage = nil
	UI:ShowTutorialReloadPrompt()
end

-- See Notes.md: onboarding-quality-settings-applied
function UI:OnboardingQualitySettingsApplied()
	if currentStage ~= "quality" then return end
	HideTourHelpTips()
	currentStage = "contentCategory"

	TryPointTourArrow(function()
		return FindCategoryRowFrame(ns.ContentSettingsCategory)
	end, "Click Here to Configure Settings Based on Where You're Located", "contentCategory", function()
		currentStage = "graphicsCategory"

		TryPointTourArrow(function()
			return FindCategoryRowFrame(ns.GraphicsSettingsCategory)
		end, "Click Here to Configure Graphics Settings", "graphicsCategory", function()
			currentStage = "nameplateDefer"
			-- Combat Settings page, where the nameplate Defer to Other Addons checkbox lives.
			ns:OpenSettingsCategory(ns.CombatSettingsCategory and ns.CombatSettingsCategory.ID)

			-- See Notes.md: onboarding-nameplate-defer-stage
			local function AdvanceToDiscordStage()
				if currentStage == "discord" then return end
				currentStage = "discord"
				-- Back to the root PotatoeOptimizer page, where the Discord button lives.
				ns:OpenSettingsCategory(ns.ParentCategory and ns.ParentCategory.ID)

				TryPointTourArrow(function()
					return FindInitializerRowFrame(ns.DiscordButtonInitializer)
				end, "Need Help or Have Questions? Join Our Discord! Otherwise, Click the X to Continue.", "discord", nil, FinishDiscordStage)
			end

			TryPointTourArrow(function()
				return FindInitializerRowFrame(ns.NameplateDeferInitializer)
			end, "If You Use Another Addon (e.g. Plater) for Nameplates, Check This Box. Otherwise, Click the X to Continue.",
				"nameplateDefer", AdvanceToDiscordStage, AdvanceToDiscordStage)
		end)
	end)
end

-- Called by Panels.lua after the Discord button's OnClick; a no-op when the tour isn't running.
function UI:OnboardingDiscordLinkClicked()
	if currentStage ~= "discord" then return end
	FinishDiscordStage()
end

-- Generic Yes/No confirmation with the setup window's look, replacing StaticPopup (e.g. Uninstall).
function UI:ShowConfirm(title, text, acceptText, onAccept, cancelText, onCancel)
	local frame = GetSetupFrame()
	frame.ShowConfirmStage(title, text, acceptText, onAccept, cancelText, onCancel)
	frame:Show()
end

-- See Notes.md: onboarding-show-reload-prompt
function UI:ShowReloadPrompt(text, onReload, title)
	local frame = GetSetupFrame()
	frame.ShowReloadStage(text, onReload, title)
	frame:Show()
end

-- See Notes.md: onboarding-show-restart-then-reload-prompt
function UI:ShowRestartThenReloadPrompt(restartText, reloadText, onReload, title)
	local frame = GetSetupFrame()
	frame.ShowRestartStage(restartText, reloadText, onReload, title)
	frame:Show()
end
