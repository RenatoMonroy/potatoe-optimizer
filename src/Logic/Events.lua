local ADDON, ns = ...

local Apply = ns.Apply
local CVars = ns.CVars

-------------------------------------------------------------------------------
-- Session Flag Hooks
-------------------------------------------------------------------------------

hooksecurefunc("ReloadUI", function()
	if POTATOEOPT_SETTINGS ~= nil then
		POTATOEOPT_SETTINGS.reloaded = true
		POTATOEOPT_SETTINGS.loggedOut = false
	end
end)

hooksecurefunc("Logout", function()
	if POTATOEOPT_SETTINGS ~= nil then
		POTATOEOPT_SETTINGS.loggedOut = true
		POTATOEOPT_SETTINGS.reloaded = false
	end
end)

hooksecurefunc("Quit", function()
	if POTATOEOPT_SETTINGS ~= nil then
		POTATOEOPT_SETTINGS.loggedOut = true
		POTATOEOPT_SETTINGS.reloaded = false
	end
end)

hooksecurefunc("ForceQuit", function()
	if POTATOEOPT_SETTINGS ~= nil then
		POTATOEOPT_SETTINGS.loggedOut = true
		POTATOEOPT_SETTINGS.reloaded = false
	end
end)

-- Re-applies nameplate defaults when the user hits "Defaults" on a Content Settings page.
if SettingsPanel and SettingsPanel.SetCurrentCategorySettingsToDefaults then
	hooksecurefunc(SettingsPanel, "SetCurrentCategorySettingsToDefaults", function(self)
		local category = self:GetCurrentCategory()
		if category then
			local parentCategory = category:GetParentCategory()
			if parentCategory and parentCategory:GetName() == "Content Settings" then
				Apply:ApplyNameplateMaxDistanceDefaults()
			end
		end
	end)
end

-------------------------------------------------------------------------------
-- Main Event Handler
-------------------------------------------------------------------------------

local debounceTimerRosterUpdate

-- The game's own quality sliders overwrite these CVars this addon manages; they are
-- re-applied after a delay and kept out of the external sync until then.
local qualityDependents = {
	graphicsParticleDensity   = { "weatherDensity", "particleMTDensity" },
	graphicsTextureResolution = { "componentTextureLevel" },
	graphicsLiquidDetail      = { "rippleDetail" },
	graphicsShadowQuality     = { "shadowSoft", "shadowBlendCascades", "shadowTextureSize", "shadowNumCascades" },
	graphicsComputeEffects    = { "clusteredShading" },
	graphicsDepthEffects      = { "sunShafts" },
}

-- See Notes.md: on-login-settings-applied
local function OnLoginSettingsApplied()
	if ns.reset then return end
	ns.AddonInit = false

	if POTATOEOPT_SETTINGS.NewLogin then
		POTATOEOPT_SETTINGS.NewLogin = false
		ns.UI:ShowSetupComplete()
	elseif POTATOEOPT_SETTINGS.reloaded == false then
		ns:Announce(ns.g .. "All settings have been successfully applied. You can now make changes.")
	end
end

local function OnEvent(self, event, ...)

	if event == "PLAYER_LOGIN" then

		-- See Notes.md: dynamic-render-scale-forever-hidden
		if ns.isForever and POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale then
			POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale = false
			CVars:Set("DynamicRenderScale", false)
		end

		-- Some CVars only become readable after login; backfill them once available.
		C_Timer.After(2, function()
			if ns.reset then return end
			ns.Backup:Backfill()
		end)

		-- Also pins the frame limiter and raises the loading screen frame cap.
		C_Timer.After(ns.timerGlobalSettingsLogin, function()
			if ns.reset then return end
			CVars:ApplyMap(ns.Data.globalSettings)
		end)

		-- See Notes.md: enforce-then-determine-preset
		C_Timer.After(ns.timerEnforceLogin, function()
			if ns.reset then return end
			Apply:EnforceGlobalSettings(function()
				-- See Notes.md: external-cvar-sync
				ns.externalSyncReady = true
				ns.Content:DeterminePreset("PLAYER_LOGIN", true, "LoginSettings", OnLoginSettingsApplied)
			end)
		end)

		-- Login message for existing users; OnLoginSettingsApplied sends the completion message.
		if not POTATOEOPT_SETTINGS.NewLogin then
			if POTATOEOPT_SETTINGS.reloaded == false then
				C_Timer.After(0.5, function()
					ns:Announce("Settings are being applied. Please avoid making any changes until the process is complete.")
				end)
			else
				ns.AddonInit = false
			end
		end

	elseif event == "PLAYER_LOGOUT" then

		if not ns.reset and POTATOEOPT_SETTINGS then
			-- See Notes.md: adaptive-performance-logout
			if ns.Adaptive.ReleaseAll then
				ns.Adaptive:ReleaseAll()
			end

			if ns.zoneChangeTimer then
				ns.zoneChangeTimer:Cancel()
				ns.zoneChangeTimer = nil
			end

			if not POTATOEOPT_SETTINGS.reloaded then
				POTATOEOPT_SETTINGS.preset = 0
				POTATOEOPT_SETTINGS.lastAppliedContentType = "Nothing"

				-- See Notes.md: restore-loading-frame-cap-on-logout
				Apply:RestoreLoadingFrameCap()

				if POTATOEOPT_SETTINGS.Global_manageLogoutSettings == true then
					CVars:ApplyMap(ns.Data.optimizedLogoutSettings)
				end
			end
		end

	elseif event == "PLAYER_REGEN_DISABLED" then
		ns.combat = true

	elseif event == "PLAYER_REGEN_ENABLED" then
		ns.combat = false
		-- Write any combat-restricted CVars queued during combat.
		CVars:FlushCombatQueue()

	elseif event == "PLAYER_ENTERING_WORLD" then
		-- Safety net: a loading screen can eat PLAYER_REGEN_ENABLED and leave ns.combat stuck.
		ns.combat = UnitAffectingCombat("player") or InCombatLockdown()
		CVars:FlushCombatQueue()

	elseif event == "LOADING_SCREEN_ENABLED" then
		-- See Notes.md: loading-screen-enabled-cancel-batches
		ns.loadingScreen = true
		ns.determineRun = nil -- invalidate in-flight DeterminePreset chains
		if ns.applyTicker then
			ns.applyTicker:Cancel()
			ns.applyTicker = nil
		end
		if ns.batchTicker then
			ns.batchTicker:Cancel()
			ns.batchTicker = nil
		end

	elseif event == "LOADING_SCREEN_DISABLED" then
		ns.loadingScreen = false

		-- Re-runs a login enforcement batch the load cancelled, once the world has settled.
		if ns.pendingEnforce then
			local pending = ns.pendingEnforce
			C_Timer.After(2, function()
				-- Bails if superseded; the next LOADING_SCREEN_DISABLED retries.
				if ns.reset or ns.loadingScreen or ns.pendingEnforce ~= pending then return end
				Apply:EnforceGlobalSettings(pending.onComplete)
			end)

		-- See Notes.md: content-apply-retry-after-loading-screen
		elseif ns.pendingContentApply then
			C_Timer.After(2, function()
				if ns.reset or ns.loadingScreen then return end
				if not ns.pendingContentApply or ns.applyTicker or ns.zoneChangeTimer then return end
				ns.Content:DeterminePreset(nil, true, "LoadingScreenRetry")
			end)
		end

	elseif event == "GROUP_ROSTER_UPDATE" then
		if debounceTimerRosterUpdate then
			debounceTimerRosterUpdate:Cancel()
		end
		debounceTimerRosterUpdate = C_Timer.NewTimer(2.0, function()
			if POTATOEOPT_SETTINGS.lastAppliedContentType == "SmallRaid" or POTATOEOPT_SETTINGS.lastAppliedContentType == "LargeRaid" then
				POTATOEOPT_SETTINGS.preset = 0
				ns.Content:DeterminePreset(event)
			end
		end)

	elseif event == "TALKINGHEAD_REQUESTED" then
		local activeType = POTATOEOPT_SETTINGS.lastAppliedContentType
		-- See Notes.md: talkinghead-instant-hide
		if activeType and POTATOEOPT_SETTINGS[activeType .. "_hideTalkingHeadFrame"] then
			C_TalkingHead.IgnoreCurrentTalkingHead()
			-- Ignore() alone still lets the frame flash in, so drop alpha immediately.
			if TalkingHeadFrame then
				TalkingHeadFrame:SetAlpha(0)
				TalkingHeadFrame:Hide()
			end
		elseif TalkingHeadFrame then
			-- Undo an earlier suppression so a permitted talking head is visible again.
			TalkingHeadFrame:SetAlpha(1)
		end

	elseif event == "CVAR_UPDATE" then
		local cvar, value = ...

		-- print(cvar, value)

		-- Kept out of the external sync until just after the reapply below has run.
		local dependents = qualityDependents[cvar]
		if dependents then
			Apply:SuppressExternalSync(dependents, ns.timerEventDelay + 2)
		end

		-- Another addon's (or the game's) change to a widget's CVar shows up in the widget.
		Apply:QueueExternalCVarChange(cvar, value)

		-- The game's own quality sliders overwrite CVars this addon manages; re-apply after a delay.
		if cvar == "graphicsParticleDensity" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
			end)

		elseif cvar == "graphicsTextureResolution" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
				CVars:Set("terrainMipLevel", 1)
				C_Timer.After(ns.timerEventDelay, function()
					ns:DefragGPU()
				end)
			end)

		elseif cvar == "graphicsLiquidDetail" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
			end)

		elseif cvar == "graphicsShadowQuality" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
				C_Timer.After(ns.timerEventDelay, function()
					ns:DefragGPU()
				end)
			end)

		elseif cvar == "graphicsComputeEffects" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
			end)

		elseif cvar == "graphicsDepthEffects" then
			C_Timer.After(ns.timerEventDelay, function()
				Apply:ReapplyCVars(dependents)
			end)
		end
	end
end

-------------------------------------------------------------------------------
-- Registration
-------------------------------------------------------------------------------

ns.EventFrame:RegisterEvent("PLAYER_LOGIN")
ns.EventFrame:RegisterEvent("PLAYER_LOGOUT")
ns.EventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
ns.EventFrame:RegisterEvent("LOADING_SCREEN_ENABLED")
ns.EventFrame:RegisterEvent("LOADING_SCREEN_DISABLED")
ns.EventFrame:RegisterEvent("CVAR_UPDATE")
ns.EventFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
ns.EventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
ns.EventFrame:RegisterEvent("GROUP_ROSTER_UPDATE")

-- See Notes.md: isRetail-vs-isNotRetail - not available in Mists Classic or Forever.
if ns.isRetail and not ns.isForever then
	ns.EventFrame:RegisterEvent("TALKINGHEAD_REQUESTED")
end

ns.EventFrame:SetScript("OnEvent", function(self, event, ...)
	if not POTATOEOPT_SETTINGS and event ~= "PLAYER_LOGIN" then return end
	OnEvent(self, event, ...)
end)
