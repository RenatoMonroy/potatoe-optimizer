local ADDON, ns = ...

local UI = ns.UI
local Apply = ns.Apply
local Backup = ns.Backup

------------------------------------------------------------------------------
-- Panel Construction — See Notes.md: panel-construction-order
------------------------------------------------------------------------------

EventUtil.ContinueOnAddOnLoaded(ADDON, function()

	-- 1. Disable Superseded Addons ------------------------------------------

	C_AddOns.DisableAddOn("HyperframePlus")
	C_AddOns.DisableAddOn("NoMoreInputLag!")

	ns.AddonInit = true

	-- 2. Saved Variables ----------------------------------------------------

	POTATOEOPT_SETTINGS = POTATOEOPT_SETTINGS or {}
	local isNewUser = (next(POTATOEOPT_SETTINGS) == nil)

	if isNewUser then
		POTATOEOPT_SETTINGS.reloaded = false
		POTATOEOPT_SETTINGS.NewLogin = true
		-- lastAppliedContentType stays unset so DeterminePreset assigns it from the player's actual location.
		POTATOEOPT_SETTINGS.preset = 0
		Backup:CreateBaseline()	-- Moved from step 2 to here so that the baseline is created on first use, not every login. Backfill will ensure that new CVars are added to the baseline on every login.
	end

	-- See Notes.md: nameplate-defer-global
	if POTATOEOPT_SETTINGS.Combat_nameplateShowAllDisable == nil then
		for _, ct in ipairs(ns.Data.contentTypes) do
			if POTATOEOPT_SETTINGS[ct.variable .. "_nameplateShowAllDisable"] == true then
				POTATOEOPT_SETTINGS.Combat_nameplateShowAllDisable = true
				break
			end
		end
	end

	-- Stale keys from when PotatoeOptimizer managed RenderFormat (HDR Tuner owns it now).
	POTATOEOPT_SETTINGS.Experimental_RenderFormat = nil
	POTATOEOPT_SETTINGS.renderFormatResetDone = nil

	-- Set by the tutorial's final Reload UI button (Onboarding.lua ShowTutorialReloadPrompt).
	if POTATOEOPT_SETTINGS.pendingTutorialComplete then
		POTATOEOPT_SETTINGS.pendingTutorialComplete = nil
		UI:ShowFinalMessage()
	end
	-- Left over from the old flow (reload before the tutorial); nothing sets it anymore.
	POTATOEOPT_SETTINGS.pendingWelcomeMessage = nil

	-- 3. Backfill CVars -------------------------------------------------------

	Backup:Backfill()

	-- 4. Panels ---------------------------------------------------------------

	-- Sections built only from definition tables are wrapped in
	-- UI:AnyDefinitionAvailable so a header is skipped on clients where every
	-- row under it is filtered out. See Notes.md: definition-availability-predicate

	local parentCategory = UI:CreateCategory(ns.AddonName)
	ns.ParentCategory = parentCategory

	-- 5. Addon ------------------------------------------------------------------

	UI:CreateHeader(parentCategory, "Addon Settings", "Controls how PotatoeOptimizer behaves, including login messages, loading optimizations, and adaptive performance.")

	UI:CreateCheckboxes(parentCategory, ns.Data.addonSettingsCheckboxes, { keyPrefix = "Global_", scope = "global" })
	UI:CreateSliders(parentCategory, ns.Data.addonSettingsSliders, { keyPrefix = "Global_", scope = "global" })

	-- Optimization Profiles ---------------------------------------------------

	UI:CreateHeader(parentCategory, "Optimization Profiles", "One-click profiles that apply a full set of graphics, addon, and content settings tuned for a particular tradeoff between performance and visual quality.")

	UI:CreateButton(
		parentCategory,
		"Apply Performance Settings",
		"Apply",
		function()
			Apply:OptimizePerformanceSettings()
		end,
		"Maximizes frame rate and responsiveness above all else, stripping back visual effects for low-end systems or competitive play." .. ns.g .. "\n\nFor best results, click Restart Audio/Video below once these changes have been applied." .. ns.r .. "\n\nThe game may briefly pause while applying these settings.\n\n" .. ns.r .. "These settings only need to be applied once and will overwrite any changed settings."
	)

	UI:CreateButton(
		parentCategory,
		"Apply Balanced Settings",
		"Apply",
		function()
			Apply:OptimizeBalancedSettings()
		end,
		"Balances performance and visual quality across graphics, addon, and content settings for most systems." .. ns.g .. "\n\nFor best results, click Restart Audio/Video below once these changes have been applied." .. ns.r .. "\n\nThe game may briefly pause while applying these settings.\n\n" .. ns.r .. "These settings only need to be applied once and will overwrite any changed settings."
	)

	-- See Notes.md: onboarding-tour-button-initializers
	ns.QualitySettingsButtonInitializer = UI:CreateButton(
		parentCategory,
		"Apply Quality Settings",
		"Apply",
		function()
			Apply:OptimizeQualitySettings()
			UI:OnboardingQualitySettingsApplied()
		end,
		"Prioritizes visual fidelity with a higher-end profile suited for mid- to high-end systems." .. ns.g .. "\n\nFor best results, click Restart Audio/Video below once these changes have been applied." .. ns.r .. "\n\nThe game may briefly pause while applying these settings.\n\n" .. ns.r .. "These settings only need to be applied once and will overwrite any changed settings."
	)

	UI:CreateButton(
		parentCategory,
		"Apply Ultra Quality Settings",
		"Apply",
		function()
			Apply:OptimizeUltraQualitySettings()
		end,
		"Pushes visual fidelity as far as practical with longer view distances and richer effects, suited for high-end systems and screenshots." .. ns.g .. "\n\nFor best results, click Restart Audio/Video below once these changes have been applied." .. ns.r .. "\n\nThe game may briefly pause while applying these settings.\n\n" .. ns.r .. "These settings only need to be applied once and will overwrite any changed settings."
	)

	-- Help & Support ---------------------------------------------------------

	UI:CreateHeader(parentCategory, "Help & Support", "Have a question, found a bug, or just want to chat? Join the Discord.")

	-- See Notes.md: onboarding-tour-button-initializers
	ns.DiscordButtonInitializer = UI:CreateButton(parentCategory, "Discord", "Copy Link", function()
		UI:ShowCopyableText("PotatoeOptimizer Discord", "https://discord.gg/Jnry6pVy73")
		UI:OnboardingDiscordLinkClicked()
	end, "Opens a copyable Discord invite link for questions or support.")

	-- Diagnostic Tools ----------------------------------------------------------

	UI:CreateHeader(parentCategory, "Diagnostic Tools", "Inspect the CVars PotatoeOptimizer manages and measure live performance so setting changes can be verified against real numbers.")

	UI:CreateButton(parentCategory, "Console Variable Manager", "Open", function()
			if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("ConsoleVariableManager") then
				ConsoleVariableManagerAddon:CreateUI()
			else
				UI:ShowCopyableText("Download Console Variable Manager", "https://www.curseforge.com/wow/addons/consolevariablemanager")
			end
		end, "Opens the Console Variable Manager addon for real-time CVar browsing and editing, including hidden CVars not exposed elsewhere."
		.. ns.r .. "\n\nRequires the separate Console Variable Manager addon (it can be downloaded from CurseForge)."
		.. ns.b .. "\n\nSlash Command: " .. ns.w .. "/cvm")

	UI:CreateButton(parentCategory, "Performance Metrics", "Open", function()
			if C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded("PerformanceMetrics") then
				PerformanceMetricsAddon:ShowMetrics()
			else
				UI:ShowCopyableText("Download Performance Metrics", "https://www.curseforge.com/wow/addons/performance-metrics")
			end
		end, "Opens a movable window showing live frame rate, frame time percentiles, network latency, and addon memory and CPU use."
		.. ns.g .. "\n\nMeasure with the 1% Low row rather than FPS, a stutter that ruins a pull barely moves the average. "
		.. "Change one setting at a time, click Reset Samples, then let it run for a few seconds before comparing."
		.. ns.r .. "\n\nRequires the separate Performance Metrics addon (it can be downloaded from CurseForge)."
		.. ns.b .. "\n\nSlash Command: " .. ns.w .. "/pm")
		
	-- Engine Controls ----------------------------------------------------------

	UI:CreateHeader(parentCategory, "Engine Controls", "Manual engine maintenance tools that can help resolve visual or audio glitches and reclaim memory without reloading the game.")

	UI:CreateButton(parentCategory, "Clean Addon Memory", "Clean", function()
		ns:CollectGarbage()
	end, "Runs the Lua garbage collection command. This can free up unused addon memory and may improve performance.")

	UI:CreateButton(parentCategory, "Compact VRAM", "Compact", function()
		ns:RunGpuDefragMeasure(3)
	end, "Runs the GPU memory defragmentation command. This can reduce VRAM fragmentation and may improve performance.")

	UI:CreateButton(parentCategory, "Restart Audio/Video", "Restart", function()
		ns:RestartAudioVideo()
	end, "Restarts the audio engine and graphics system. Useful when the game's sound or visuals glitch out, or when applying addon settings that require a restart." .. ns.r .. "\n\nThe game will briefly pause while applying these settings.")

	-- Uninstall -----------------------------------------------------------------

	UI:CreateHeader(parentCategory, "Uninstall Addon", "Restores all settings to their state before PotatoeOptimizer was first used and removes the addon's saved data.")

	UI:CreateButton(parentCategory, "Uninstall Addon", "Uninstall", function()
		if ns.uninstallPending then return end
		ns.uninstallPending = true
		UI:ShowConfirm(
			"PotatoeOptimizer Uninstall",
			"Are you sure you want to uninstall PotatoeOptimizer?\n\n" .. ns.r .. "Uninstalling the addon will restore your settings to their state from when you first used the addon.",
			"Yes", function() Backup:RestoreSettings() end,
			"No", function() ns.uninstallPending = false end
		)
	end, "Restores your settings to their state before the addon was first used, then disables the addon and reloads the game.\n\n"
		.. ns.b .. "Backup Date: " .. ns.w
		.. ((POTATOEOPT_BACKUP and POTATOEOPT_BACKUP.LastBackupDate) and tostring(POTATOEOPT_BACKUP.LastBackupDate) or "N/A"))

	-- Content Settings ------------------------------------------------------------

	local contentSettingsCategory = UI:CreateSubcategory(parentCategory, "Content Settings")
	ns.ContentSettingsCategory = contentSettingsCategory

	UI:CreateHeader(contentSettingsCategory, "Shortcuts", "Quickly access settings by content type or custom presets.")

	local contentCategories = {} -- [contentVar] = category

	UI:CreateButton(contentSettingsCategory, "Custom Presets", "Open", function()
		ns:OpenSettingsCategory(ns.CustomPresetsCategory and ns.CustomPresetsCategory.ID)
	end, "Opens the Custom Presets settings page where you can configure two fully custom graphics presets that can be applied to any content type.")

	for _, ct in ipairs(ns.Data.contentTypes) do
		if ns.Data:IsContentTypeAvailable(ct) then
			UI:CreateButton(contentSettingsCategory, ct.name, "Open", function()
				local category = contentCategories[ct.variable]
				ns:OpenSettingsCategory(category and category.ID)
			end, "Opens the " .. ct.name .. " settings page.")
		end
	end

	-- Custom Presets ---------------------------------------------------------------

	local customPresetsCategory = UI:CreateSubcategory(contentSettingsCategory, "Custom Presets")
	ns.CustomPresetsCategory = customPresetsCategory

	if UI:AnyDefinitionAvailable(ns.Data.customPresetSliders) then
		UI:CreateHeader(customPresetsCategory, "Custom 1", "Create your own graphics preset that can be applied to any content type.")
		UI:CreateSliders(customPresetsCategory, ns.Data.customPresetSliders, { keyPrefix = "Custom_", scope = "custom" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.custom2PresetSliders) then
		UI:CreateHeader(customPresetsCategory, "Custom 2", "Create your own graphics preset that can be applied to any content type.")
		UI:CreateSliders(customPresetsCategory, ns.Data.custom2PresetSliders, { keyPrefix = "Custom2_", scope = "custom2" })
	end

	-- Per Content Type ----------------------------------------------------------------

	for _, ct in ipairs(ns.Data.contentTypes) do
		if ns.Data:IsContentTypeAvailable(ct) then
			local contentCategory = UI:CreateSubcategory(contentSettingsCategory, ct.name)
			contentCategories[ct.variable] = contentCategory

			local opts = { keyPrefix = ct.variable .. "_", scope = "content", contentVar = ct.variable }

			-- Graphics Preset
			UI:CreateHeader(contentCategory, "Graphics Preset", "Applies a pre-defined graphics preset that adjusts View Distance, Environmental Detail, and Ground Clutter settings to balance visuals and performance.")

			UI:CreateCheckbox(contentCategory, {
				name = "Reduce Ground Effect Density",
				variable = "ReduceGroundEffectDensity",
				isCVar = false,
				default = false,
				special = "ReduceGroundEffectDensity",
				tooltip = ns:GenerateTooltip(
					"Lowers Ground Effect Density to its minimum and Ground Effect Fade to 0 regardless of the selected Graphics Preset, thinning out grass and foliage so items on the ground are easier to spot.",
					"May slightly improve performance.",
					"User Preference"
				),
			}, opts)

			-- Carry over the checkbox state saved under its old standalone-checkbox key.
			local oldCustomKey = opts.keyPrefix .. "UseCustomViewDistances"
			if POTATOEOPT_SETTINGS[oldCustomKey] ~= nil then
				if POTATOEOPT_SETTINGS[opts.keyPrefix .. "CustomViewDistance_CheckBox"] == nil then
					POTATOEOPT_SETTINGS[opts.keyPrefix .. "CustomViewDistance_CheckBox"] = POTATOEOPT_SETTINGS[oldCustomKey]
				end
				POTATOEOPT_SETTINGS[oldCustomKey] = nil
			end

			UI:CreateCheckboxSlider(contentCategory, opts,
				{
					name = "Custom View Distance",
					variable = "CustomViewDistance",
					min = 1250, max = 19600, step = 250,
					default = 1600,
					special = "CustomViewDistance",
					tooltip = ns:GenerateTooltip(
						"Controls the distance at which terrain and world map objects, like important buildings and structures, are rendered. Horizon Start is automatically set to one third of the View Distance.",
						"A lower value may improve performance."
					),
				},
				{
					name = "Custom View Distance",
					default = false,
					special = "UseCustomViewDistances",
					tooltip = ns:GenerateTooltip(
						"Overrides the View Distance from the selected Graphics Preset with the slider value.",
						nil,
						"User Preference"
					),
				})

			UI:CreateDropdown(contentCategory, {
				name = "Graphics Preset",
				variable = ct.variable,
				isCVar = false,
				special = "GraphicsPreset",
				values = ns.Data.presetOrder,
				labels = ns.Data.presetOrderLabels,
				default = ct.defaultPreset,
				tooltip = ct.tooltip,
			}, { keyPrefix = "GraphicsPresets_", scope = "global", contentVar = ct.variable })

			UI:CreateButton(contentCategory, "Show Preset Settings", "View", function()
				UI:ShowPresetInfoPopup(ct)
			end, "Displays the View Distance, Environmental Detail, and Ground Clutter values used by the currently selected Graphics Preset for " .. ct.name .. ".")

			-- Combat Settings
			UI:CreateHeader(contentCategory, "Combat Settings", "These options help optimize performance during combat scenarios for the selected content type.")

			UI:CreateCheckboxes(contentCategory, ns.Data.combatSettingsCheckboxes, { keyPrefix = opts.keyPrefix, scope = "content", contentVar = ct.variable })

			UI:CreateCheckboxSlider(contentCategory, opts,
				{
					name = "Nameplate Max Distance",
					variable = "nameplateMaxDistance",
					min = 10,
					max = ns.nameplateGameDefault,
					step = 1,
					default = ns.nameplateAddonDefault,
					special = "NameplateMaxDistance",
					tooltip = "Controls the maximum distance at which nameplates are visible." .. ns.g .. "\n\nA lower value may improve performance by reducing CPU and GPU workloads." .. ns.b .. "\n\nRecommended: " .. ns.w .. ns.nameplateAddonDefault .. ns.b .. "\nDefault: " .. ns.w .. ns.nameplateGameDefault .. ns.r .. "\n\nThis setting cannot be modified during combat.\n\nGrey and unavailable while Defer to Other Addons (Combat Settings > Nameplates) is enabled. Disable it there if you want PotatoeOptimizer to manage this setting again.",
				},
				{
					name = "Nameplate Max Distance",
					default = false,
					special = "NameplateMaxDistanceEnable",
					enabledIf = function() return not POTATOEOPT_SETTINGS.Combat_nameplateShowAllDisable end,
					tooltip = "Leave this option disabled to allow other addons to manage the Nameplate Max Distance setting." .. ns.b .. "\n\nRecommended: " .. ns.w .. "Enabled" .. ns.r .. "\n\nToggling this option or restoring defaults will reset all Nameplate Max Distance checkboxes across all content types.\n\nThis setting cannot be modified during combat.\n\nGrey and unavailable while Defer to Other Addons (Combat Settings > Nameplates) is enabled. Disable it there if you want PotatoeOptimizer to manage this setting again.",
				})

			-- Graphics Settings
			UI:CreateHeader(contentCategory, "Graphics Settings", "These options optimize graphical effects to improve performance for the selected content type.")

			UI:CreateCheckboxes(contentCategory, ns.Data.graphicsSettingsCheckboxes, { keyPrefix = opts.keyPrefix, scope = "content", contentVar = ct.variable })
			UI:CreateSliders(contentCategory, ns.Data.graphicsSettingsSliders, opts)
			UI:CreateDropdown(contentCategory, ns.Data.renderScaleDropdown, opts)
			UI:CreateDropdowns(contentCategory, ns.Data.graphicsSettingsDropdowns, opts)

			-- User Interface
			if UI:AnyDefinitionAvailable(ns.Data.userInterfaceCheckboxes) then
				UI:CreateHeader(contentCategory, "User Interface", "These options control user interface elements, such as the Talking Head frame, unit frame portraits, and the names and titles displayed in the game world for the selected content type.")
				UI:CreateCheckboxes(contentCategory, ns.Data.userInterfaceCheckboxes, { keyPrefix = opts.keyPrefix, scope = "content", contentVar = ct.variable })
			end

			-- Sync Settings
			UI:CreateHeader(contentCategory, "Sync Settings", "These options sync content type settings with all content types or a specific one, making addon configuration faster.")

			local syncValues, syncLabels = { "Select" }, { "Select" }
			for _, target in ipairs(ns.Data.contentTypes) do
				if target.variable ~= ct.variable and ns.Data:IsContentTypeAvailable(target) then
					table.insert(syncValues, target.variable)
					table.insert(syncLabels, target.name)
				end
			end

			UI:CreateDropdown(contentCategory, {
				name = "Sync With",
				variable = "SyncWith",
				isCVar = false,
				special = "SyncWith",
				values = syncValues,
				labels = syncLabels,
				default = "Select",
				tooltip = "Copies all settings from the current content type to the selected content type." .. ns.r .. "\n\nExisting settings for the selected type will be overwritten.",
			}, { keyPrefix = ct.variable .. "_", scope = "global", contentVar = ct.variable })

			UI:CreateButton(contentCategory, "Sync All", "Sync", function()
				Apply:SyncToAll(ct.variable)
			end, "Apply the current settings to all content types, ensuring consistency across all presets." .. ns.r .. "\n\nExisting settings for other types will be overwritten.")
		end
	end

	-- Advanced Settings --------------------------------------------------------------

	local advancedCategory = UI:CreateSubcategory(parentCategory, "Advanced Settings")

	if UI:AnyDefinitionAvailable(ns.Data.advancedCameraCheckboxes) then
		UI:CreateHeader(advancedCategory, "Camera", "Controls camera-related effects, including spline-based camera smoothing and dynamic field of view adjustments while Skyriding or using D.R.I.V.E.")
		UI:CreateCheckboxes(advancedCategory, ns.Data.advancedCameraCheckboxes, { keyPrefix = "Advanced_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.advancedGraphicsEngineSliders, ns.Data.advancedGraphicsEngineDropdowns) then
		UI:CreateHeader(advancedCategory, "Graphics Engine", "Low-level asynchronous rendering engine timings that affect how the game schedules background work. These settings are preconfigured for most systems and adjustments are only recommended for advanced users.")
		UI:CreateSliders(advancedCategory, ns.Data.advancedGraphicsEngineSliders, { keyPrefix = "Advanced_", scope = "global" })
		UI:CreateDropdowns(advancedCategory, ns.Data.advancedGraphicsEngineDropdowns, { keyPrefix = "Advanced_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.advancedMiscCheckboxes) then
		UI:CreateHeader(advancedCategory, "Miscellaneous", "Low-level engine CVars that affect rendering, performance, and system behavior. These settings are preconfigured for most systems and adjustments are only recommended for advanced users.")
		UI:CreateCheckboxes(advancedCategory, ns.Data.advancedMiscCheckboxes, { keyPrefix = "Advanced_", scope = "global" })
	end

	-- Audio Settings -------------------------------------------------------------------

	local audioCategory = UI:CreateSubcategory(parentCategory, "Audio Settings")

	if UI:AnyDefinitionAvailable(ns.Data.audioSystemSliders, ns.Data.audioSystemDropdowns) then
		UI:CreateHeader(audioCategory, "Audio Engine", "Core audio engine settings that control memory allocation, file caching, sound output quality, and audio variety.")
		UI:CreateSliders(audioCategory, ns.Data.audioSystemSliders, { keyPrefix = "Audio_", scope = "global" })
		UI:CreateDropdowns(audioCategory, ns.Data.audioSystemDropdowns, { keyPrefix = "Audio_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.dspCheckboxes, ns.Data.dspSliders) then
		UI:CreateHeader(audioCategory, "Digital Signal Processing", "Controls audio post-processing effects applied to in-game sounds, including high-pass filtering and DSP buffer allocation.")
		UI:CreateCheckboxes(audioCategory, ns.Data.dspCheckboxes, { keyPrefix = "Audio_", scope = "global" })
		UI:CreateSliders(audioCategory, ns.Data.dspSliders, { keyPrefix = "Audio_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.gameplaySoundsCheckboxes) then
		UI:CreateHeader(audioCategory, "Gameplay Sounds", "Toggles specific categories of in-game sound effects, such as armor movement and footstep sounds.")
		UI:CreateCheckboxes(audioCategory, ns.Data.gameplaySoundsCheckboxes, { keyPrefix = "Audio_", scope = "global" })
	end

	-- Combat Settings ---------------------------------------------------------------------

	local combatCategory = UI:CreateSubcategory(parentCategory, "Combat Settings")
	ns.CombatSettingsCategory = combatCategory

	if UI:AnyDefinitionAvailable(ns.Data.cameraDropdowns) then
		UI:CreateHeader(combatCategory, "Camera", "Controls how the camera behaves during gameplay, including how it tracks and reorients relative to your character while channeling or moving.")
		UI:CreateDropdowns(combatCategory, ns.Data.cameraDropdowns, { keyPrefix = "Combat_", scope = "global" })
	end

	UI:CreateHeader(combatCategory, "Nameplates", "Controls whether PotatoeOptimizer manages the Always Show Nameplates and Nameplate Max Distance settings on every Content Settings page, or defers them to another addon.")
	-- See Notes.md: onboarding-tour-button-initializers
	local nameplateCheckboxOpts = { keyPrefix = "Combat_", scope = "global" }
	UI:CreateCheckboxes(combatCategory, ns.Data.nameplateCheckboxes, nameplateCheckboxOpts)
	ns.NameplateDeferInitializer = nameplateCheckboxOpts.siblings.nameplateShowAllDisable

	if not ns.isNotRetail then
		UI:CreateHeader(combatCategory, "Responsiveness", "Controls how quickly the game reacts to your inputs, including dynamic Spell Queue Window adjustments and the update rate of assisted combat highlights.")
		UI:CreateCheckboxes(combatCategory, ns.Data.responsivenessCheckboxes, { keyPrefix = "Combat_", scope = "global" })
		UI:CreateSliders(combatCategory, ns.Data.responsivenessSliders, { keyPrefix = "Combat_", scope = "global" })

		UI:CreateButton(combatCategory, "Enable Single Buffering", "Enable", function()
			ns.Responsiveness:EnableSingleBuffering()
		end, "Sets Max Frame Latency to 1, enabling single buffering instead of double or triple buffering, then restarts the graphics engine to apply the change."
			.. ns.g .. "\n\nThis can reduce input lag by minimizing the number of frames queued between your inputs and the display."
			.. ns.r .. "\n\nThis must be run at each login because the game resets the value to 2, which is hardcoded and cannot be changed by the addon.\n\nThe game will briefly pause while the graphics engine restarts."
			.. ns.b .. "\n\nSlash Command: " .. ns.w .. "/popt sbuf")
	end

	if UI:AnyDefinitionAvailable(ns.Data.visualFeedbackCheckboxes) then
		UI:CreateHeader(combatCategory, "Visual Feedback", "Controls UI overlays and indicators on unit frames that display real-time combat information, such as incoming heals, health changes, and hit indicators.")
		UI:CreateCheckboxes(combatCategory, ns.Data.visualFeedbackCheckboxes, { keyPrefix = "Combat_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.visualImpactCheckboxes) then
		UI:CreateHeader(combatCategory, "Visual Impact", "Controls how visual impact effects from melee, projectile, and ranged attacks interact with character models and collision geometry.")
		UI:CreateCheckboxes(combatCategory, ns.Data.visualImpactCheckboxes, { keyPrefix = "Combat_", scope = "global" })
	end

	-- Experimental Settings ---------------------------------------------------------------------

	local experimentalCategory = UI:CreateSubcategory(parentCategory, "Experimental Settings")

	if UI:AnyDefinitionAvailable(ns.Data.experimentalLoadingCheckboxes) then
		UI:CreateHeader(experimentalCategory, "Loading", "Experimental CVars that change how the game reads data from disk. These can affect loading times and stability." .. ns.r .. "\n\nAdjust with caution.")
		UI:CreateCheckboxes(experimentalCategory, ns.Data.experimentalLoadingCheckboxes, { keyPrefix = "Experimental_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.experimentalRenderingCheckboxes, ns.Data.experimentalRenderingSliders) then
		UI:CreateHeader(experimentalCategory, "Rendering", "Experimental rendering CVars that may have known visual glitches or stability issues." .. ns.r .. "\n\nAdjust with caution.")
		UI:CreateCheckboxes(experimentalCategory, ns.Data.experimentalRenderingCheckboxes, { keyPrefix = "Experimental_", scope = "global" })
		UI:CreateSliders(experimentalCategory, ns.Data.experimentalRenderingSliders, { keyPrefix = "Experimental_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.experimentalDiagnosticsCheckboxes) then
		UI:CreateHeader(experimentalCategory, "Diagnostics", "Debugging CVars that help the game diagnose crashes and memory leaks. Disabling them trades a small amount of overhead for less useful crash and leak reports." .. ns.r .. "\n\nAdjust with caution.")
		UI:CreateCheckboxes(experimentalCategory, ns.Data.experimentalDiagnosticsCheckboxes, { keyPrefix = "Experimental_", scope = "global" })
	end

	-- Graphics Settings ---------------------------------------------------------------------

	local graphicsCategory = UI:CreateSubcategory(parentCategory, "Graphics Settings")
	ns.GraphicsSettingsCategory = graphicsCategory

	if UI:AnyDefinitionAvailable(ns.Data.graphicsEngineCheckboxes) then
		UI:CreateHeader(graphicsCategory, "Graphics Engine", "Low-level rendering engine settings that affect text rendering quality and post-process sharpening.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.graphicsEngineCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.ambientOcclusionCheckboxes, ns.Data.ambientOcclusionSliders, ns.Data.ambientOcclusionDropdowns) then
		UI:CreateHeader(graphicsCategory, "Ambient Occlusion", "Controls ambient occlusion, which adds subtle shadowing around objects and in crevices to improve perceived depth and realism. The ASSAO sliders fine-tune the shape, strength, and sharpness of this shading.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.ambientOcclusionCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateSliders(graphicsCategory, ns.Data.ambientOcclusionSliders, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateDropdowns(graphicsCategory, ns.Data.ambientOcclusionDropdowns, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.lightingCheckboxes) then
		UI:CreateHeader(graphicsCategory, "Lighting", "Controls lighting effects applied to characters and the environment, including emissive character details, transparent object lighting, and fullscreen visual effects.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.lightingCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.liquidsCheckboxes, ns.Data.liquidsSliders) then
		UI:CreateHeader(graphicsCategory, "Liquids", "Controls rendering effects for water and other liquid surfaces, including ripple detail and reflection resolution.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.liquidsCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateSliders(graphicsCategory, ns.Data.liquidsSliders, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.particlesCheckboxes, ns.Data.particlesSliders, ns.Data.particlesDropdowns) then
		UI:CreateHeader(graphicsCategory, "Particles", "Controls the density, render range, shading quality, and footprint effects of particle systems such as spells and environmental overlays.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.particlesCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateSliders(graphicsCategory, ns.Data.particlesSliders, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateDropdowns(graphicsCategory, ns.Data.particlesDropdowns, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.shadowsCheckboxes, ns.Data.shadowsSliders, ns.Data.shadowsDropdowns) then
		UI:CreateHeader(graphicsCategory, "Shadows", "Controls shadow rendering quality and performance, including cascade count, texture resolution, edge blending, and soft shadow filtering.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.shadowsCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateSliders(graphicsCategory, ns.Data.shadowsSliders, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateDropdowns(graphicsCategory, ns.Data.shadowsDropdowns, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.texturesCheckboxes, ns.Data.texturesSliders) then
		UI:CreateHeader(graphicsCategory, "Textures", "Controls character component texture compression, detail level, and how much memory the game reserves for caching them.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.texturesCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateSliders(graphicsCategory, ns.Data.texturesSliders, { keyPrefix = "Graphics_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.volumetricFogCheckboxes, ns.Data.volumetricFogDropdowns) then
		UI:CreateHeader(graphicsCategory, "Volumetric Fog", "Controls light scattering and shadow casting within volumetric fog effects, and the texture precision used to render them.")
		UI:CreateCheckboxes(graphicsCategory, ns.Data.volumetricFogCheckboxes, { keyPrefix = "Graphics_", scope = "global" })
		UI:CreateDropdowns(graphicsCategory, ns.Data.volumetricFogDropdowns, { keyPrefix = "Graphics_", scope = "global" })
	end

	-- Load Settings ---------------------------------------------------------------------

	local loadCategory = UI:CreateSubcategory(parentCategory, "Load Settings")

	if UI:AnyDefinitionAvailable(ns.Data.componentLoadingSliders) then
		UI:CreateHeader(loadCategory, "Component Loading", "Controls how much character texture and component loading work the game performs each frame.")
		UI:CreateSliders(loadCategory, ns.Data.componentLoadingSliders, { keyPrefix = "Load_", scope = "global" })
	end

	if UI:AnyDefinitionAvailable(ns.Data.preloadCheckboxes, ns.Data.preloadSliders) then
		UI:CreateHeader(loadCategory, "Preload", "Controls which world data is preloaded into memory and how far ahead of the player terrain and object data is streamed and loaded. These settings are preconfigured for most systems and adjustments are only recommended for advanced users.")
		UI:CreateCheckboxes(loadCategory, ns.Data.preloadCheckboxes, { keyPrefix = "Load_", scope = "global" })
		UI:CreateSliders(loadCategory, ns.Data.preloadSliders, { keyPrefix = "Load_", scope = "global" })
	end

	-- Initial UI State -------------------------------------------------------------------

	-- Reuses the special handler so initial state and later toggles share one implementation.
	ns.Apply.SpecialHandlers.HidePlayerHitIndicator(nil, POTATOEOPT_SETTINGS.Combat_HidePlayerHitIndicator)

	-- New User Setup Window ------------------------------------------------------------------

	-- See Notes.md: panels-new-user-setup-complete
	if isNewUser then
		UI:ShowSetupStarting()
	end
end)
