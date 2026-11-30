local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Checkbox Definitions
--   variable : saved-variable suffix; also the CVar name when isCVar ~= false
--   isCVar   : false when the setting is addon-internal (no CVar write)
--   special  : name of a handler in Logic\Apply.lua for non-standard behavior
-------------------------------------------------------------------------------

-- PotatoeOptimizer - Addon Settings
ns.Data.addonSettingsCheckboxes = {
	{ -- Adaptive Performance
		name = "Adaptive Performance",
		variable = "AdaptivePerformance",
		isCVar = false,
		special = "AdaptivePerformance",
		-- retailOnly = true,
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting gradually lowers a set of graphics settings across five steps while your frame rate stays below your target FPS, then restores them one step at a time once it has recovered.",
			"Each step trims settings that can change without a restart or flicker, such as particle density, ground clutter, weather, light distance, and shadow softness. Steps down only after FPS stays low for several seconds, and steps up only after a much longer stable period, so brief dips and spikes are ignored.",
			"User Preference",
			"Disabled",
			"Your saved settings and the values shown in PotatoeOptimizer are never changed; the reductions sit on top of them and are removed when FPS recovers, when this is disabled, or at logout.\n\nRaising a step back up is held during combat.\n\nEnabling this disables Dynamic Render Scale, since both adjust graphics toward the same target FPS and would fight each other."
		)
	},
	{ -- Chat Messages
		name = "Chat Messages",
		variable = "DisplayCurrentPreset",
		isCVar = false,
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays a message whenever the content type changes, such as transitioning from World to City, as well as login messages.",
			"Enabling this option helps inform you of upcoming visual changes based on the newly applied preset and warns against changing settings during addon initialization.",
			"Enabled"
		)
	},
	{ -- Login Optimizations
		name = "Login Optimizations",
		variable = "manageLogoutSettings",
		isCVar = false,
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting adjusts various graphics settings and console variables to enhance loading times for your next login.",
			"Enabling this option may reduce loading times but may negatively affect the appearance of the character login screen. Disabling this option retains the last-used graphics preset but may increase loading times.",
			"Enabled"
		)
	},
	{ -- Lower View Distance
		name = "Lower View Distance",
		variable = "LowerViewDistance",
		isCVar = false,
		special = "LowerViewDistance",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting automatically lowers the view distance while indoors.",
			"Enabling this option may improve performance by not rendering distant objects in enclosed spaces.",
			"Enabled"
		)
	},
	{ -- Restart Tutorial
		name = "Restart Tutorial",
		variable = "RestartTutorial",
		isCVar = false,
		special = "RestartTutorial",
		default = false,
		tooltip = ns:GenerateTooltip(
			"Checking this box re-opens the new user experience tutorial from the beginning.",
			nil,
			nil,
			nil,
			"This box unchecks itself automatically after starting the tutorial."
		)
	},
}

-- Content Settings - <Type> - Combat Settings
ns.Data.combatSettingsCheckboxes = {
	{ -- Always Show Nameplates
		name = "Always Show Nameplates",
		variable = "nameplateShowAll",
		special = "NameplateShowAll",
		default = false,
		enabledIf = function() return not POTATOEOPT_SETTINGS.Combat_nameplateShowAllDisable end,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays all nameplates in the game world.",
			"Disabling this option may improve performance by reducing CPU and GPU workloads.",
			"User Preference",
			"Disabled",
			"This setting cannot be modified during combat.\n\nGrey and unavailable while Defer to Other Addons (Combat Settings > Nameplates) is enabled. Disable it there if you want PotatoeOptimizer to manage this setting again."
		)
	},
	{ -- Buff Durations
		name = "Buff Durations",
		variable = "buffDurations",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays a numerical countdown for the remaining duration of buffs and debuffs on your character.",
			"Disabling this option may improve performance.",
			"User Preference",
			"Enabled"
		)
	},
	{ -- Display Only Dispellable Debuffs
		name = "Display Only Dispellable Debuffs",
		variable = "showDispelDebuffs",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows only dispellable debuffs on raid frames.",
			"Enabling this option may improve performance by limiting the number of debuffs rendered on raid frames.",
			"User Preference",
			"Enabled",
			"This setting cannot be modified during combat."
		)
	},
	{ -- Display Pets in Group Frames
		name = "Display Pets in Group Frames",
		variable = "raidOptionDisplayPets",
		special = "RaidOptionDisplayPets",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows player pets in the Party and Raid frames.",
			"Disabling this option may improve group performance by reducing CPU overhead from updating additional UI frames.",
			"User Preference",
			"Disabled",
			"This setting cannot be modified during combat."
		)
	},
	{ -- Display Power Bars
		name = "Display Power Bars",
		variable = "raidFramesDisplayPowerBars",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays a power bar on each Party and Raid frame.",
			"Disabling this option may improve group performance by removing a bar that updates on every power change for every group member, which is most noticeable in larger groups.",
			"Enabled",
			"Enabled",
			"Disabling this option is not recommended for healers.\n\nThis setting cannot be modified during combat."
		)
	},
	{ -- Display Only Healer Power Bars
		name = "Display Only Healer Power Bars",
		variable = "raidFramesDisplayOnlyHealerPowerBars",
		parent = "raidFramesDisplayPowerBars",
		indent = true,
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays power bars only on the Party and Raid frames of group members assigned the Healer role.",
			"Enabling this option may improve group performance while keeping healer mana visible, since the frames of every other group member stop processing power updates.",
			"Enabled",
			"Disabled",
			"Display Power Bars must be enabled for this setting to have an effect.\n\nThis setting cannot be modified during combat."
		)
	},
	{ -- Floating Combat Text Damage
		name = "Floating Combat Text Damage",
		variable = "floatingCombatTextCombatDamage_v2",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays floating text showing the damage dealt to enemies in real time.",
			"Disabling this option may improve performance.",
			"User Preference",
			"Enabled"
		)
	},
	{ -- Floating Combat Text Damage Over Time
		name = "Floating Combat Text Damage Over Time",
		variable = "floatingCombatTextCombatLogPeriodicSpells_v2",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays floating text showing the damage dealt over time to enemies in real time.",
			"Disabling this option may improve performance.",
			"User Preference",
			"Enabled"
		)
	},
	{ -- Floating Combat Text Healing
		name = "Floating Combat Text Healing",
		variable = "floatingCombatTextCombatHealing_v2",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays floating text showing the healing done to others in real time.",
			"Disabling this option may improve performance.",
			"User Preference",
			"Enabled"
		)
	},
	{ -- Show Spell Alerts
		name = "Show Spell Alerts",
		variable = "displaySpellActivationOverlays",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows spell activation overlays.",
			"Disabling this option may improve performance.",
			"Disabled",
			"Enabled",
			"This setting cannot be modified during combat."
		)
	},
}

-- Content Settings - <Type> - Graphics Settings
ns.Data.graphicsSettingsCheckboxes = {
	{ -- Animation Level of Detail
		name = "Animation Level of Detail",
		variable = "animFrameSkipLOD",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting reduces animation frame frequency for distant objects and characters, skipping frames to lower CPU usage.",
			"Disabling this option may reduce performance by requiring full animation fidelity on all objects at all distances.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Cloud Level of Detail
		name = "Cloud Level of Detail",
		variable = "SkyCloudLOD",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting lowers the texture resolution used for clouds in the sky.",
			"Disabling this option may reduce performance and increase VRAM usage by requiring full-resolution cloud textures.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Component Specular
		name = "Component Specular",
		variable = "componentSpecular",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting adds specular highlights to character models, making armor and other surfaces appear shiny under direct light.",
			"Enabling this option may reduce performance.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Fullscreen Glow
		name = "Fullscreen Glow",
		variable = "ffxGlow",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting applies a full-screen glow post-processing effect, giving bright areas a softer, more luminous appearance, particularly in scenes with strong lighting or contrast.",
			"Enabling this option may reduce performance.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Lower View Distance When Mounting Is Blocked
		name = "Lower View Distance When Mounting Is Blocked",
		variable = "LowerViewDistanceMountCheck",
		isCVar = false,
		special = "LowerViewDistanceMountCheck",
		default = false,
		-- See Notes.md: can-probe-mount-restrictions
		available = function()
			return ns.Content.CanProbeMountRestrictions ~= nil
				and ns.Content:CanProbeMountRestrictions()
		end,
		tooltip = ns:GenerateTooltip(
			"When enabled, this content type's view distance is also lowered while mounting is blocked outdoors, not just while genuinely indoors.",
			"Enabling this option extends the performance benefit to enclosed outdoor areas of this content type that the indoor check alone does not catch.",
			"Disabled",
			nil,
			"Lower View Distance must be enabled under Addon Settings for this setting to have an effect."
		)
	},
	{ -- Terrain Specular
		name = "Terrain Specular",
		variable = "specular",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting applies specular lighting to the world, making surfaces like water, terrain, and metal appear shinier and more reflective under direct lighting.",
			"Enabling this option may reduce performance.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Content Settings - <Type> - User Interface
ns.Data.userInterfaceCheckboxes = {
	{ -- Ignore Talking Head
		name = "Ignore Talking Head",
		variable = "hideTalkingHeadFrame",
		isCVar = false, -- handled by TALKINGHEAD_REQUESTED event
		retailOnly = true,
		-- See Notes.md: isRetail-vs-isNotRetail - not available in Mists Classic or Forever.
		available = function() return ns.isRetail and not ns.isForever end,
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting automatically hides and silences the Talking Head frame whenever it appears.",
			"Enabling this option may improve performance by reducing CPU and GPU usage associated with rendering, updating UI elements, and processing sound.",
			"User Preference",
			"Disabled"
		)
	},
	{ -- Replace My Player Portrait
		name = "Replace My Player Portrait",
		variable = "ReplaceMyPlayerPortrait",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting replaces your player unit frame portrait with your class icon.",
			"Enabling this option may improve performance by replacing the animated portrait with a static class icon.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Replace Other Player Portraits
		name = "Replace Other Player Portraits",
		variable = "ReplaceOtherPlayerPortraits",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting replaces portraits in other players' unit frames with their class icons.",
			"Enabling this option may improve performance by replacing animated portraits with static class icons.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Show Enemy Player Names
		name = "Show Enemy Player Names",
		variable = "UnitNameEnemyPlayerName",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows the names of enemy players.",
			"Disabling this option may improve performance by reducing the number of visible names, lowering CPU and GPU load during heavy encounters.",
			"User Preference",
			"Enabled"
		)
	},
	{ -- Show Friendly Player Names
		name = "Show Friendly Player Names",
		variable = "UnitNameFriendlyPlayerName",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows the names of friendly players.",
			"Disabling this option may improve performance by reducing the number of visible names, lowering CPU and GPU load during heavy encounters.",
			"Enabled",
			"Enabled"
		)
	},
	{ -- Show Interactive NPC Names
		name = "Show Interactive NPC Names",
		variable = "UnitNameInteractiveNPC",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting shows the names of interactive NPCs.",
			"Disabling this option may improve performance by reducing the number of visible names, lowering CPU and GPU load during heavy encounters.",
			"User Preference",
			"Enabled",
			"Some NPC names may still be displayed even though they are not interactive, such as those wandering in cities."
		)
	},
	{ -- Show Guild Titles
		name = "Show Guild Titles",
		variable = "UnitNamePlayerGuild",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays guild titles in the game world.",
			"Disabling this option may improve performance.",
			"User Preference",
			"Enabled",
			"This setting cannot be modified during combat."
		)
	},
	{ -- Show Player Titles
		name = "Show Player Titles",
		variable = "UnitNamePlayerPVPTitle",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays player titles in the game world.",
			"Disabling this option may improve performance.",
			"Disabled",
			"Enabled",
			"This setting cannot be modified during combat."
		)
	},
}

-- Advanced Settings - Camera
ns.Data.advancedCameraCheckboxes = {
	{ -- Camera Spline Optimization
		name = "Camera Spline Optimization",
		variable = "SplineOpt",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting smooths camera movement by interpolating motion along camera paths during cutscenes and transitions.",
			"Enabling this option may reduce performance on GPU-limited systems while the camera is in motion.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Dynamic D.R.I.V.E. FOV
		name = "Dynamic D.R.I.V.E. FOV",
		variable = "DriveDynamicFOVEnabled",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting dynamically adjusts the field of view while you D.R.I.V.E.",
			"Disabling this option may improve performance while you D.R.I.V.E. and reduce motion sickness.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Dynamic Skyriding FOV
		name = "Dynamic Skyriding FOV",
		variable = "AdvFlyingDynamicFOVEnabled",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting dynamically adjusts the field of view while Skyriding.",
			"Disabling this option may improve performance while Skyriding and reduce motion sickness.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Advanced Settings - Miscellaneous
ns.Data.advancedMiscCheckboxes = {
	{ -- Path Smoothing
		name = "Path Smoothing",
		variable = "pathSmoothing",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting smooths the movement paths of units, reducing sharp direction changes as they travel.",
			"Disabling this option may improve performance by reducing CPU usage for unit path calculations.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Scene Occlusion
		name = "Scene Occlusion",
		variable = "sceneOcclusionEnable",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting skips rendering objects hidden behind other geometry, using CPU-based (software) occlusion culling.",
			"Enabling this option may improve GPU performance by reducing overdraw, but may increase CPU usage in dense areas like cities and raids where occlusion calculations become expensive.",
			"Enabled",
			"Enabled",
			"Performance results may vary depending on content type, system hardware, and current in-game conditions."
		)
	},
	{ -- Units Look At Players
		name = "Units Look At Players",
		variable = "unitsLookAtPlayers",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting makes NPCs and certain creatures visually follow or look at the player as they move.",
			"Enabling this option may reduce performance.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Audio Settings - Digital Signal Processing
ns.Data.dspCheckboxes = {
	{ -- DSP Effects
		name = "DSP Effects",
		variable = "Sound_EnableDSPEffects",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting applies high-pass filtering and audio processing effects to ambient, NPC, and player sounds.",
			"Enabling this option may reduce performance by increasing CPU usage for real-time audio processing.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Audio Settings - Gameplay Sounds
ns.Data.gameplaySoundsCheckboxes = {
	{ -- Armor Foley (Others)
		name = "Armor Foley (Others)",
		variable = "Sound_EnableArmorFoleySoundForOthers",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting plays sound effects generated by nearby players' armor movements.",
			"Enabling this option may reduce performance by increasing CPU usage for processing additional sound effects.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Armor Foley (Self)
		name = "Armor Foley (Self)",
		variable = "Sound_EnableArmorFoleySoundForSelf",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting plays sound effects generated by your armor movements.",
			"Enabling this option may reduce performance by increasing CPU usage for processing additional sound effects.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Footsteps
		name = "Footsteps",
		variable = "FootstepSounds",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting plays footstep sounds for nearby players, creatures, and your character.",
			"Enabling this option may reduce performance by increasing CPU usage for processing additional sound effects.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Combat Settings - Responsiveness
ns.Data.responsivenessCheckboxes = {
	{ -- Reduce Input Lag
		name = "Reduce Input Lag",
		variable = "AutomaticallyReduceInputLag",
		isCVar = false,
		special = "ReduceInputLag",
		retailOnly = true,
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting automatically reduces input lag by adjusting the Spell Queue Window based on your class, specialization, current haste, and world latency.",
			"Enabling this option improves responsiveness, especially during burst windows or high-haste situations, but may introduce minor CPU overhead from frequent adjustments as your GCD and haste change.",
			"Enabled",
			"Disabled",
			"Disabling this option reverts the Spell Queue Window to its default value of 0.4 seconds (400 ms)."
		)
	},
}

-- Combat Settings - Visual Feedback
ns.Data.visualFeedbackCheckboxes = {
	{ -- Display Incoming Heals
		name = "Display Incoming Heals",
		variable = "raidFramesDisplayIncomingHeals",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays a green overlay on unit frames indicating incoming heals on missing health.",
			"Disabling this option may improve performance by reducing CPU load from real-time UI updates.",
			"Enabled",
			"Enabled",
			"Disabling this option is not recommended for healers or tanks.\n\nApplies to all health frames, including boss frames, arena frames, party frames, and raid frames."
		)
	},
	{ -- Display Temporary Max Health Loss
		name = "Display Temporary Max Health Loss",
		variable = "showTempMaxHealthLoss",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays a darkened portion on the player health bar when maximum health is temporarily reduced.",
			"Disabling this option may improve performance by reducing CPU load from real-time UI updates.",
			"Disabled",
			"Enabled",
			"Disabling this option is not recommended for healers or tanks.\n\nApplies to all health frames, including boss frames, arena frames, party frames, and raid frames."
		)
	},
	{ -- Hide Hit Indicators
		name = "Hide Hit Indicators",
		variable = "HidePlayerHitIndicator",
		isCVar = false,
		special = "HidePlayerHitIndicator",
		retailOnly = true,
		-- See Notes.md: isRetail-vs-isNotRetail - not available in Mists Classic.
		available = function() return ns.isRetail end,
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting hides the hit indicator on the pet and player frames.",
			"Enabling this option may improve performance by reducing CPU load from real-time UI updates.",
			"Enabled",
			"Disabled",
			"Unlike the other settings on this page, this only affects the player and pet frames, not boss frames, arena frames, party frames, or raid frames."
		)
	},
}

-- Combat Settings - Visual Impact
ns.Data.visualImpactCheckboxes = {
	{ -- Impact Model Collision Melee
		name = "Impact Model Collision Melee",
		variable = "ImpactModelCollisionMelee",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting calculates melee attack impact positions using character model interaction and collision rules for visual effects.",
			"Disabling this option may improve performance by simplifying collision checks and impact calculations during combat, especially in crowded encounters.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Impact Model Collision Missile
		name = "Impact Model Collision Missile",
		variable = "ImpactModelCollisionMissile",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting calculates projectile spell impact positions using character model interaction and collision rules for visual effects.",
			"Disabling this option may improve performance by simplifying collision checks and impact calculations during combat, especially in crowded encounters.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Impact Model Collision Ranged
		name = "Impact Model Collision Ranged",
		variable = "ImpactModelCollisionRanged",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting calculates ranged weapon impact positions using character model interaction and collision rules for visual effects.",
			"Disabling this option may improve performance by simplifying collision checks and impact calculations during combat, especially in crowded encounters.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Combat Settings - Nameplates
ns.Data.nameplateCheckboxes = {
	{ -- Defer to Other Addons
		name = "Defer to Other Addons",
		variable = "nameplateShowAllDisable",
		isCVar = false,
		special = "NameplateShowAllDisable",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting stops PotatoeOptimizer from managing Always Show Nameplates and Nameplate Max Distance for every content type, so another addon (e.g., Plater) can control them instead.",
			nil,
			"Disabled",
			nil,
			"Applies globally, not per content type: the Always Show Nameplates and Nameplate Max Distance controls on every Content Settings page grey out while this is enabled. Disable it here to let PotatoeOptimizer manage them again.\n\nThis setting cannot be modified during combat."
		)
	},
}

-- Experimental Settings - Rendering
ns.Data.experimentalLoadingCheckboxes = {
	{ -- Sort Disk Reads
		name = "Sort Disk Reads",
		variable = "sortDiskReads",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting reorders pending disk reads by their physical position on the drive before issuing them.",
			"On a mechanical hard drive the read head has to physically travel to each position, so requests served in the order they arrive make it jump back and forth across the platter. Sorting them lets the head sweep through in a single pass, which cuts the stutter that happens while world assets stream in during play.\n\nSolid state drives have no head to move, so that saving does not apply to them. Sorting also groups nearby reads into fewer, larger operations though, and shedding that per-request overhead can still help a system whose limit is its processor rather than its drive.",
			"Disabled",
			"Disabled",
			"This setting has crashed the game during a loading screen in testing on macOS. The cause is unconfirmed and it was not reproduced on other systems, but treat instability as a real possibility.\n\nLonger loading screens are expected rather than a fault: a loading screen issues a large batch of reads at once and needs particular assets next to make progress, so reordering them by position can park a read the loader is waiting on behind closer but less urgent ones.\n\nMeasure the benefit rather than assuming it, and turn this off first if the game becomes unstable."
		)
	},
}

-- Experimental Settings - Rendering
ns.Data.experimentalRenderingCheckboxes = {
	{ -- Cacheless Shader Mode
		name = "Cacheless Shader Mode",
		variable = "GxAllowCachelessShaderMode",
		default = false,
		tooltip = ns:GenerateTooltip(
			"A CPU memory saving mode, if supported by your graphics backend. When enabled, shaders are fetched from disk as needed instead of being kept resident in memory.",
			"This mode may slightly increase the time objects take to appear the first time they are encountered, since their shaders must be read from disk on demand rather than already residing in memory. Computers without a solid state drive may want to disable this feature, as the added disk reads are more costly on slower storage.",
			"Disabled",
			"Disabled"
		)
	},
	{ -- Dynamic Render Scale
		name = "Dynamic Render Scale",
		variable = "DynamicRenderScale",
		special = "DynamicRenderScale",
		default = false,
		-- See Notes.md: dynamic-render-scale-forever-hidden
		available = function() return not ns.isForever end,
		tooltip = ns:GenerateTooltip(
			"Automatically lowers Render Scale when GPU-bound to help maintain your target FPS.",
			"This is a Blizzard beta feature and may cause hitching or behave poorly with Vsync enabled.",
			"Disabled",
			"Disabled",
			"Enabling this sets Render Scale to 100% and disables the Render Scale dropdown under every content type in Content Settings, since Blizzard's dynamic scaling manages that value instead.\n\nEnabling this also disables Adaptive Performance, since both adjust graphics toward the same target FPS and would fight each other."
		)
	},
}

-- Experimental Settings - Diagnostics
ns.Data.experimentalDiagnosticsCheckboxes = {
	{ -- Memory Access Trapping
		name = "Memory Access Trapping",
		variable = "enableMemoryTrap",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting watches the game's memory for invalid access, such as reading memory that has already been freed or writing past the end of a buffer, and stops the game at the moment it happens.",
			"Disabling this option may slightly improve performance by skipping these checks.",
			"Enabled",
			"Enabled",
			"When disabled, the same bug may crash the game later somewhere unrelated, or quietly corrupt data instead, leaving crash reports with much less information about what went wrong.\n\nRe-enable this while troubleshooting crashes."
		)
	},
	{ -- Reference History Tracking
		name = "Reference History Tracking",
		variable = "enableRefHistory",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting records what acquires and releases each reference to engine objects, such as models and textures, so the cause of a memory leak can be traced.",
			"Disabling this option may slightly improve performance by skipping this bookkeeping.",
			"Enabled",
			"Enabled",
			"When disabled, leak reports lose the history of what was still holding an object.\n\nRe-enable this while troubleshooting memory usage that keeps growing over long sessions."
		)
	},
}

-- Graphics Settings - Graphics Engine
ns.Data.graphicsEngineCheckboxes = {
	{ -- Always Resample Sharpen
		name = "Always Resample Sharpen",
		variable = "ResampleAlwaysSharpen",
		special = "ResampleAlwaysSharpen",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting applies sharpening as a post-process effect regardless of the current render scale.",
			"This option has little to no performance impact but may greatly improve visual clarity, especially on high-resolution displays.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Disable Sharpening Above 100% Scale
		name = "Disable Sharpening Above 100% Scale",
		variable = "ResampleSharpenAutoDisable",
		parent = "ResampleAlwaysSharpen",
		indent = true,
		isCVar = false,
		special = "ResampleSharpenAutoDisable",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting automatically disables Always Resample Sharpen whenever Render Scale is set above 100%.",
			"Sharpening is meant to counteract the softness of downscaled rendering. At a Render Scale above 100% the image is already supersampled with more detail than native resolution, so forcing sharpening on top of it can make the image look artificially harsh.",
			"Enabled"
		)
	},
	{ -- Slug Text Rendering
		name = "Slug Text Rendering",
		variable = "UseSlug",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting renders text using outline data to produce crisp text for game world objects, such as player names, nameplates, and floating combat text.",
			"Enabling this option may reduce performance in areas with a lot of displayed text, as it increases CPU and GPU usage for rendering.",
			"Enabled",
			"Enabled",
			"When disabled, this may make small text in the game world difficult to read."
		)
	},
}

-- Graphics Settings - Ambient Occlusion
ns.Data.ambientOcclusionCheckboxes = {
	{ -- Normals
		name = "Normals",
		variable = "ssaoMagicNormals",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting improves visual realism by making ambient occlusion shading more accurate.",
			"Enabling this option may reduce performance due to extra memory reads and per-pixel math.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Graphics Settings - Lighting
ns.Data.lightingCheckboxes = {
	{ -- Component Emissive
		name = "Component Emissive",
		variable = "componentEmissive",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays character tattoo-like effects and similar emissive details.",
			"Enabling this option may reduce performance by increasing visual complexity on certain models.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Forward Transparent Lighting
		name = "Forward Transparent Lighting",
		variable = "clusteredShading",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting allows forward transparent lighting, affecting how transparent objects interact with light.",
			"Enabling this option may reduce performance by increasing GPU usage, especially in dark environments.",
			"Enabled",
			"Enabled",
			"Changing the Compute Effects setting will re-apply this value."
		)
	},
	{ -- Force Forward Transparent Lighting
		name = "Force Forward Transparent Lighting",
		variable = "forceClusteredShading",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting forces all transparent objects to use forward transparent lighting.",
			"Enabling this option may reduce performance by applying higher-quality lighting to all transparent objects.",
			"Disabled",
			"Disabled",
			"Forward Transparent Lighting must be enabled for this setting to have an effect."
		)
	},
	{ -- Fullscreen Death
		name = "Fullscreen Death",
		variable = "ffxDeath",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting applies a full-screen desaturation effect, draining color from the screen while the player is dead.",
			"Enabling this option may slightly reduce performance while dead by adding a full-screen post-processing pass.",
			"Enabled",
			"Enabled"
		)
	},
	{ -- Sunshafts
		name = "Sunshafts",
		variable = "sunShafts",
		default = false,
		-- No visible effect under Forever's lighting model.
		available = function() return not ns.isForever end,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting adds visible beams of light scattering through fog, trees, and other obstructions when facing bright light sources.",
			"Enabling this option may reduce performance by increasing GPU usage associated with rendering fullscreen light-scattering effects.",
			"Disabled",
			"Disabled",
			"Can be enabled independently of Depth Effects.\n\nChanging the Depth Effects setting will re-apply this value."
		)
	},
}

-- Graphics Settings - Liquids
ns.Data.liquidsCheckboxes = {
	{ -- Ripple Detail
		name = "Ripple Detail",
		variable = "rippleDetail",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays ripple effects while walking on or through shallow water, including effects from other players.",
			"Enabling this option may reduce performance by increasing GPU particle processing.",
			"Disabled",
			"Enabled",
			"Changing the Liquid Detail setting will re-apply this value."
		)
	},
}

-- Graphics Settings - Particles
ns.Data.particlesCheckboxes = {
	{ -- Show Footprint Particles
		name = "Show Footprint Particles",
		variable = "showfootprintparticles",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting displays footprint particles while walking on certain surfaces, including effects from other players.",
			"Enabling this option may reduce performance by increasing GPU particle processing.",
			"Disabled",
			"Enabled"
		)
	},
}

-- Graphics Settings - Shadows
ns.Data.shadowsCheckboxes = {
	{ -- Shadow Blend Cascades
		name = "Shadow Blend Cascades",
		variable = "shadowBlendCascades",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting blends shadow cascade transitions, reducing visible lines between shadow levels.",
			"Enabling this option may significantly reduce performance by increasing GPU usage.",
			"Disabled",
			"Disabled",
			"Changing the Shadow Quality setting will re-apply this value."
		)
	},
	{ -- Soft Shadows
		name = "Soft Shadows",
		variable = "shadowSoft",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting softens the edges of rendered shadows.",
			"Enabling this option may significantly reduce performance by increasing GPU usage, and may cause shadow banding if the Shadow Texture Size is 512 MB.",
			"Enabled",
			"Disabled",
			"Changing the Shadow Quality setting will re-apply this value."
		)
	},
}

-- Graphics Settings - Textures
ns.Data.texturesCheckboxes = {
	{ -- Component Compress
		name = "Component Compress",
		variable = "componentCompress",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting compresses character component textures, the composited textures that make up each character's skin, hair, and equipped armor.",
			"Enabling this option adds a small CPU cost when character textures are built, in exchange for lower memory usage.",
			"Enabled",
			"Enabled",
			"Disabling this option may increase VRAM and RAM usage, which can lead to performance issues on systems with limited memory."
		)
	},
	{ -- Component Texture Level
		name = "Component Texture Level",
		variable = "componentTextureLevel",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting lowers the level of detail for character component textures, which otherwise use full detail.",
			"Disabling this option may reduce performance and increase memory usage.",
			"Enabled",
			"Disabled",
			"Changing the Texture Resolution setting will re-apply this value."
		)
	},
	{ -- Ground Effect Animation
		name = "Ground Effect Animation",
		variable = "groundEffectAnimation",
		-- See Notes.md: isRetail-vs-isNotRetail - the CVar is inert on Retail but
		-- works on Mists Classic, which classicOnly (isNotRetail) would hide.
		-- Forever has no such CVar, so the existence check hides it there.
		available = function() return not ns.isRetail end,
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting animates ground effect objects, such as grass and flowers, causing them to move dynamically as you walk through them.",
			"Enabling this option may reduce performance by increasing GPU usage for dynamic object animations.",
			"Disabled",
			"Enabled",
			"Only supported in non-Retail versions of the game."
		)
	},
}

-- Graphics Settings - Volumetric Fog
ns.Data.volumetricFogCheckboxes = {
	{ -- Disable Light Scattering
		name = "Disable Light Scattering",
		variable = "volumeFogDisableLightScattering",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting disables light scattering within volumetric fog effects, such as god rays and atmospheric haze.",
			"Disabling light scattering may improve performance in fog-heavy areas by reducing the per-pixel lighting calculations volumetric fog requires.",
			"Enabled",
			"Disabled"
		)
	},
	{ -- Disable Shadows
		name = "Disable Shadows",
		variable = "volumeFogDisableShadows",
		default = false,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting disables shadow casting within volumetric fog effects, preventing objects from blocking light as it passes through fog.",
			"Disabling shadows in volumetric fog may improve performance in fog-heavy areas by reducing the shadow sampling volumetric fog requires.",
			"Enabled",
			"Disabled"
		)
	},
}

-- Load Settings - Preload
ns.Data.preloadCheckboxes = {
	{ -- High Resolution Textures
		name = "High Resolution Textures",
		variable = "worldPreloadHighResTextures",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting preloads high-resolution world textures into memory during loading screens.",
			"Disabling this option may improve loading times and reduce memory usage by streaming high-resolution textures in on demand instead.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Non-Critical Data
		name = "Non-Critical Data",
		variable = "worldPreloadNonCritical",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting preloads non-critical world data during loading screens.",
			"Disabling this option may improve loading times and reduce memory usage by loading this data on demand instead.",
			"Disabled",
			"Enabled"
		)
	},
	{ -- Player Models
		name = "Player Models",
		variable = "preloadPlayerModels",
		default = true,
		tooltip = ns:GenerateTooltip(
			"When enabled, this setting preloads player character models into memory.",
			"Disabling this option may improve loading times and reduce memory usage by loading models as players come into view instead.",
			"Disabled",
			"Enabled"
		)
	},
}
