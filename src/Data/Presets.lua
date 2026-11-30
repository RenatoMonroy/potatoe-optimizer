local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Graphics Presets (CVar Maps)
-------------------------------------------------------------------------------

ns.Data.presets = {
	[1] = { -- Low
		groundEffectDist = 70, groundEffectFade = 70, groundEffectDensity = 16,
		terrainLodDist = 128, TerrainLodDiv = 128,
		lodObjectMinSize = 5, lodObjectCullSize = 95, lodObjectCullDist = 5,
		entityLodDist = 1, entityLodOffset = 1, maxLightDist = 1,
		wmoLodDist = 100, lodObjectFadeScale = 50, entityShadowFadeScale = 1,
		doodadLodScale = 1, wmoDoodadDist = 600,
	},
	[2] = { -- Fair
		groundEffectDist = 110, groundEffectFade = 110, groundEffectDensity = 48,
		terrainLodDist = 256, TerrainLodDiv = 128,
		lodObjectMinSize = 5, lodObjectCullSize = 72, lodObjectCullDist = 13,
		entityLodDist = 5, entityLodOffset = 5, maxLightDist = 9,
		wmoLodDist = 200, lodObjectFadeScale = 50, entityShadowFadeScale = 10,
		doodadLodScale = 65, wmoDoodadDist = 700,
	},
	[3] = { -- Good
		groundEffectDist = 185, groundEffectFade = 185, groundEffectDensity = 80,
		terrainLodDist = 384, TerrainLodDiv = 256,
		lodObjectMinSize = 10, lodObjectCullSize = 32, lodObjectCullDist = 15,
		entityLodDist = 6, entityLodOffset = 6, maxLightDist = 50,
		wmoLodDist = 300, lodObjectFadeScale = 50, entityShadowFadeScale = 12,
		doodadLodScale = 80, wmoDoodadDist = 800,
	},
	[4] = { -- High
		groundEffectDist = 260, groundEffectFade = 260, groundEffectDensity = 128,
		terrainLodDist = 512, TerrainLodDiv = 384,
		lodObjectMinSize = 15, lodObjectCullSize = 24, lodObjectCullDist = 20,
		entityLodDist = 7, entityLodOffset = 7, maxLightDist = 72,
		wmoLodDist = 400, lodObjectFadeScale = 72, entityShadowFadeScale = 14,
		doodadLodScale = 95, wmoDoodadDist = 900,
	},
	[5] = { -- Very High
		groundEffectDist = 290, groundEffectFade = 290, groundEffectDensity = 144,
		terrainLodDist = 640, TerrainLodDiv = 512,
		lodObjectMinSize = 20, lodObjectCullSize = 16, lodObjectCullDist = 23,
		entityLodDist = 8, entityLodOffset = 8, maxLightDist = 113,
		wmoLodDist = 500, lodObjectFadeScale = 72, entityShadowFadeScale = 14,
		doodadLodScale = 110, wmoDoodadDist = 1000,
	},
	[6] = { -- Ultra
		groundEffectDist = 320, groundEffectFade = 320, groundEffectDensity = 160,
		terrainLodDist = 768, TerrainLodDiv = 640,
		lodObjectMinSize = 20, lodObjectCullSize = 14, lodObjectCullDist = 25,
		entityLodDist = 9, entityLodOffset = 9, maxLightDist = 131,
		wmoLodDist = 1000, lodObjectFadeScale = 75, entityShadowFadeScale = 16,
		doodadLodScale = 125, wmoDoodadDist = 1500,
	},
	[7] = { -- Ultra High (Pushed toward Uber on visible distance detail; lights and entities stay moderate)
		groundEffectDist = 400, groundEffectFade = 400, groundEffectDensity = 192,
		terrainLodDist = 1024, TerrainLodDiv = 896, -- Biggest FPS cost of the preset; kept close to the original 896/768
		lodObjectMinSize = 26, lodObjectCullSize = 8, lodObjectCullDist = 60,
		entityLodDist = 20, entityLodOffset = 20, maxLightDist = 256,
		wmoLodDist = 2000, lodObjectFadeScale = 125, entityShadowFadeScale = 30,
		doodadLodScale = 170, wmoDoodadDist = 2250,
	},
	[8] = { -- Uber
		groundEffectDist = 500, groundEffectFade = 500, groundEffectDensity = 256,
		terrainLodDist = 1796, TerrainLodDiv = 1536,
		lodObjectMinSize = 1000, lodObjectCullSize = 1, lodObjectCullDist = 200,
		entityLodDist = 200, entityLodOffset = 200, maxLightDist = 1024,
		wmoLodDist = 2000, lodObjectFadeScale = 150, entityShadowFadeScale = 100,
		doodadLodScale = 200, wmoDoodadDist = 2500,
	},
	[11] = { -- City Performance (Fixed Copy of the Custom 1 Defaults)
		groundEffectDist = 40, groundEffectFade = 40, groundEffectDensity = 16,
		terrainLodDist = 384, TerrainLodDiv = 128,
		lodObjectMinSize = 20, lodObjectCullSize = 38, lodObjectCullDist = 25,
		entityLodDist = 10, entityLodOffset = 10, maxLightDist = 48,
		wmoLodDist = 350, lodObjectFadeScale = 82, entityShadowFadeScale = 10,
		doodadLodScale = 75,
	},
	[12] = { -- City Quality (Fixed Copy of the Custom 2 Defaults)
		groundEffectDist = 80, groundEffectFade = 80, groundEffectDensity = 32,
		terrainLodDist = 768, TerrainLodDiv = 256,
		lodObjectMinSize = 20, lodObjectCullSize = 34, lodObjectCullDist = 30,
		entityLodDist = 20, entityLodOffset = 20, maxLightDist = 96,
		wmoLodDist = 700, lodObjectFadeScale = 82, entityShadowFadeScale = 20,
		doodadLodScale = 150,
	},
}

-------------------------------------------------------------------------------
-- Preset View Distances (Applied Alongside the Preset CVar Maps)
-------------------------------------------------------------------------------

ns.Data.presetViewDistances = {
	[1] = { farclip = 1000,  horizonClip = 750,   horizonStart = 400  },
	[2] = { farclip = 1000,  horizonClip = 800,   horizonStart = 800  },
	[3] = { farclip = 1600,  horizonClip = 1350,  horizonStart = 1000 },
	[4] = { farclip = 3200,  horizonClip = 2950,  horizonStart = 1600 },
	[5] = { farclip = 4000,  horizonClip = 3750,  horizonStart = 3200 },
	[6] = { farclip = 4050,  horizonClip = 3800,  horizonStart = 4000 },
	[7] = { farclip = 10000, horizonClip = 9750,  horizonStart = 4800 },
	[8] = { farclip = 19600, horizonClip = 19350, horizonStart = 5600 },
	[11] = { farclip = 1000, horizonClip = 750,   horizonStart = 500  },
	[12] = { farclip = 1500, horizonClip = 1250,  horizonStart = 1000 },
}

-------------------------------------------------------------------------------
-- Preset Display Info (Ordered Cvar -> Common Name, for the Info Popup)
-------------------------------------------------------------------------------

ns.Data.presetDisplayInfo = {}
for _, slider in ipairs(ns.Data.customPresetSliders) do
	table.insert(ns.Data.presetDisplayInfo, { cvar = slider.variable, name = slider.name })
end
table.insert(ns.Data.presetDisplayInfo, { cvar = "groundEffectFade", name = "Ground Effect Fade" })
table.insert(ns.Data.presetDisplayInfo, { cvar = "entityLodOffset",  name = "Entity LOD Offset" })
table.insert(ns.Data.presetDisplayInfo, { cvar = "wmoDoodadDist",    name = "WMO Doodad Distance" })

-------------------------------------------------------------------------------
-- Global Settings Applied at Every Login
-------------------------------------------------------------------------------

ns.Data.globalSettings = {
	unitClutterInstancesOnly = 0,
	unitClutterPlayerThreshold = 5,
	unitClutter = 1,
	componentTexCacheSize = 32,
	bodyQuota = 82,
	assaoFadeOutFrom = 45,
	vrsValarUseWeberFechner = 1,
	M2ForceAdditiveParticleSort = 1,
	volumeFogInterior = 0,
	terrainMipLevel = 1,

	-- See Notes.md: target-fps-frame-limiter
	maxFPSLoading = ns.targetFPSDefault + ns.maxFPSLoadingMargin,
}

-- See Notes.md: target-fps-frame-limiter
if not ns.isNotRetail then
	ns.Data.globalSettings.useTargetFPS = 1
	ns.Data.globalSettings.targetFPS = ns.targetFPSDefault
end

-------------------------------------------------------------------------------
-- Logout Settings (Applied at Logout When Login Optimizations Is Enabled)
-------------------------------------------------------------------------------

ns.Data.optimizedLogoutSettings = {
	entityLodDist = 1,
	entityLodOffset = 1,
	entityShadowFadeScale = 1,
	farclip = 1000,
	horizonClip = 750,
	horizonStart = 400,
	groundEffectDensity = 16,
	groundEffectDist = 40,
	groundEffectFade = 40,
	lodObjectCullDist = 1,
	lodObjectCullSize = 100,
	lodObjectFadeScale = 50,
	lodObjectMinSize = 1,
	maxLightDist = 1,
	terrainLodDist = 128,
	TerrainLodDiv = 128,
	wmoLodDist = 1,
	doodadLodScale = 1,
	wmoDoodadDist = 501,
}

-------------------------------------------------------------------------------
-- Profile Settings — See Notes.md: profile-settings-merge
-------------------------------------------------------------------------------

local function MergeSettings(shared, overrides)
	local merged = {}
	for k, v in pairs(shared) do merged[k] = v end
	for k, v in pairs(overrides or {}) do merged[k] = v end
	return merged
end

-- allContent (optional) applies to every content type: it overrides the shared
-- per-content values, and overridesByContent[ct] overrides it in turn.
local function MergeSettingsByContent(sharedByContent, overridesByContent, allContent)
	local merged = {}
	for ct, values in pairs(sharedByContent) do
		merged[ct] = MergeSettings(MergeSettings(values, allContent), overridesByContent and overridesByContent[ct])
	end
	return merged
end

ns.Data.sharedSettings = {
	-- Checkboxes
	AdvFlyingDynamicFOVEnabled = false,
	AutomaticallyReduceInputLag = true,
	componentCompress = true,
	componentEmissive = false,
	componentTextureLevel = true,
	DisplayCurrentPreset = true,
	DriveDynamicFOVEnabled = false,
	DynamicRenderScale = false,
	enableMemoryTrap = true,
	enableRefHistory = true,
	ffxDeath = true,
	FootstepSounds = false,
	forceClusteredShading = false,
	groundEffectAnimation = false,
	GxAllowCachelessShaderMode = false,
	HidePlayerHitIndicator = true,
	ImpactModelCollisionMelee = false,
	ImpactModelCollisionMissile = false,
	ImpactModelCollisionRanged = false,
	LowerViewDistance = true,
	manageLogoutSettings = true,
	pathSmoothing = false,
	preloadPlayerModels = false,
	raidFramesDisplayIncomingHeals = true,
	ResampleAlwaysSharpen = true,
	ResampleSharpenAutoDisable = true,
	rippleDetail = false,
	sceneOcclusionEnable = true,
	shadowBlendCascades = false,
	shadowSoft = true,
	showfootprintparticles = false,
	showTempMaxHealthLoss = false,
	sortDiskReads = false,
	Sound_EnableArmorFoleySoundForOthers = false,
	Sound_EnableArmorFoleySoundForSelf = false,
	Sound_EnableDSPEffects = false,
	SplineOpt = false,
	ssaoMagicNormals = false,
	sunShafts = false,
	unitsLookAtPlayers = false,
	volumeFogDisableLightScattering = true,
	volumeFogDisableShadows = true,
	worldPreloadHighResTextures = false,
	worldPreloadNonCritical = false,

	-- Dropdowns
	cameraSmoothTrackingStyle = 0,
	graphicsSpellDensity = 0,
	Sound_OutputSampleRate = 8000,
	volumeFogUse16BitTexture = 0,

	-- Sliders
	assaoDetailShadowStrength = 1,
	assaoHorizonAngleThresh = 0.4,
	assaoRadius = 1.50,
	assaoShadowMult = 1.1,
	assaoShadowPower = 1.50,
	assaoSharpness = 0.02,
	assistedCombatIconUpdateRate = 0.1,
	AutomaticallyReduceInputLagOffset = 5,
	componentTexLoadLimit = 8,
	DynamicRenderScaleMin = 0.333333,
	EmitterCombatRange = 0,
	MaxCharacterComponentLoadStartsPerFrame = 2,
	NonEmitterCombatRange = 0,
	preloadLoadingDistObject = 0,
	preloadLoadingDistTerrain = 0,
	Sound_DSPBufferSize = 0,
	Sound_MaxCacheableSizeInBytes = 0,
	Sound_MaxCacheSizeInBytes = 0,
	SoundPerf_VariationCap = 2,

	-- Graphics Preset
	EpicBattleground = 3,
	LargeRaid = 3,
}

ns.Data.sharedSettingsByContent = {

	Arena = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = false,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = false,
		floatingCombatTextCombatDamage_v2 = true,
		floatingCombatTextCombatHealing_v2 = true,
		floatingCombatTextCombatLogPeriodicSpells_v2 = true,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateGameDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	Battleground = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		particleMTDensity = 15,
		weatherDensity = 0,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	EpicBattleground = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = false,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		particleMTDensity = 10,
		weatherDensity = 0,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	City = {
		nameplateShowAll = false,
		buffDurations = false,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = true,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		weatherDensity = 0,
		nameplateMaxDistance = 10,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	Delve = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = true,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = true,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = true,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = false,
		ReplaceMyPlayerPortrait = false,
		ReplaceOtherPlayerPortraits = false,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	Dungeon = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = true,
		floatingCombatTextCombatHealing_v2 = true,
		floatingCombatTextCombatLogPeriodicSpells_v2 = true,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = false,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	MythicDungeon = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = false,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = false,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
		RenderScale = 0.75,
	},

	Neighborhood = {
		nameplateShowAll = false,
		buffDurations = false,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = false,
		SkyCloudLOD = false,
		componentSpecular = true,
		ffxGlow = true,
		specular = true,
		hideTalkingHeadFrame = false,
		ReplaceMyPlayerPortrait = false,
		ReplaceOtherPlayerPortraits = false,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = true,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		nameplateMaxDistance = 10,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	LargeRaid = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = false,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = false,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
		RenderScale = 0.75,
	},

	SmallRaid = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = false,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = false,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = false,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = true,
		ReplaceMyPlayerPortrait = true,
		ReplaceOtherPlayerPortraits = true,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = false,
		UnitNamePlayerGuild = false,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
		RenderScale = 0.75,
	},

	Scenario = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = true,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = true,
		displaySpellActivationOverlays = false,
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		hideTalkingHeadFrame = false,
		ReplaceMyPlayerPortrait = false,
		ReplaceOtherPlayerPortraits = false,
		UnitNameEnemyPlayerName = false,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

	World = {
		nameplateShowAll = true,
		buffDurations = true,
		showDispelDebuffs = true,
		raidOptionDisplayPets = false,
		raidFramesDisplayPowerBars = true,
		raidFramesDisplayOnlyHealerPowerBars = true,
		floatingCombatTextCombatDamage_v2 = true,
		floatingCombatTextCombatHealing_v2 = false,
		floatingCombatTextCombatLogPeriodicSpells_v2 = true,
		displaySpellActivationOverlays = false,
		hideTalkingHeadFrame = false,
		ReplaceMyPlayerPortrait = false,
		ReplaceOtherPlayerPortraits = false,
		UnitNameEnemyPlayerName = true,
		UnitNameFriendlyPlayerName = true,
		UnitNameInteractiveNPC = true,
		UnitNamePlayerGuild = true,
		UnitNamePlayerPVPTitle = false,
		LowerViewDistanceMountCheck = false,
		ReduceGroundEffectDensity = false,
		CustomViewDistance_CheckBox = false,
		violenceLevel = 0,
		nameplateMaxDistance_CheckBox = true,
		CustomViewDistance = 1600,
	},

}

ns.Data.sharedCVars = {
	bloomUserMult = 0.6, -- 0-1 in 0.2 steps; Performance 0.4, Balanced 0.6, Quality 0.8, Ultra Quality 1 (1 costs ~5-6 FPS over 0.6)
	ffxAntiAliasingMode = 2,
	ResampleSharpness = 0.8,
	cameraFov = 85,
	graphicsOutlineMode = 1,
	GxMaxFrameLatency = 2,
	LowLatencyMode = 1,
	MSAAQuality = 0,
	physicsLevel = 0,
	shadowRt = 0,
	targetFPS = 60,
	useTargetFPS = 1,
}

-------------------------------------------------------------------------------
-- Performance Profile
-------------------------------------------------------------------------------

ns.Data.performanceSettings = MergeSettings(ns.Data.sharedSettings, {
	-- Checkboxes
	clusteredShading = false,
	shadowSoft = false, -- Bands at 512 shadow texture size and costs GPU time
	UseSlug = false,

	-- Dropdowns
	shadowTextureSize = 512,
	SSAOType = 1,
	ThreadPoolPerThreadAllocator = 1,
	vrsParticles = "2x2",

	-- Sliders
	assaoBlurPassCount = 0,
	assaoFadeOutTo = 50,
	assaoShadowClamp = 0.18,
	asyncHandlerTimeout = 100,
	asyncThreadSleep = 5,
	componentTexCacheSize = 256,
	preloadStreamingDistObject = 24,
	preloadStreamingDistTerrain = 96,
	reflectionDownscale = 4,
	shadowNumCascades = 1,

	-- Graphics Preset
	Arena = 3,
	Battleground = 2,
	City = 11,
	Delve = 3,
	Dungeon = 3,
	EpicBattleground = 2,
	LargeRaid = 2,
	MythicDungeon = 2,
	Neighborhood = 3,
	SmallRaid = 2,
	Scenario = 3,
	World = 3,
})

ns.Data.performanceSettingsByContent = MergeSettingsByContent(ns.Data.sharedSettingsByContent, {

	Arena = {
		particleMTDensity = 15,
		violenceLevel = 0,
	},

	Battleground = {
		violenceLevel = 0,
		nameplateMaxDistance = 54,
	},

	EpicBattleground = {
		violenceLevel = 0,
		nameplateMaxDistance = 54,
	},

	City = {
		particleMTDensity = 5,
	},

	Delve = {
		particleMTDensity = 10,
		weatherDensity = 0,
	},

	Dungeon = {
		particleMTDensity = 10,
	},

	MythicDungeon = {
		particleMTDensity = 10,
	},

	Neighborhood = {
		particleMTDensity = 30,
		weatherDensity = 0,
	},

	LargeRaid = {
		particleMTDensity = 5,
	},

	SmallRaid = {
		particleMTDensity = 5,
	},

	Scenario = {
		particleMTDensity = 10,
		weatherDensity = 0,
	},

	World = {
		animFrameSkipLOD = true,
		SkyCloudLOD = true,
		componentSpecular = false,
		ffxGlow = false,
		specular = false,
		particleMTDensity = 10,
		weatherDensity = 0,
		nameplateMaxDistance = ns.nameplateAddonDefault,
	},

}, {
	-- All content types
	RenderScale = 0.66,
})

ns.Data.performanceCVars = MergeSettings(ns.Data.sharedCVars, {
	bloomUserMult = 0.4,
	graphicsComputeEffects = 0,
	graphicsDepthEffects = 0,
	graphicsLightMode = 0,
	graphicsLiquidDetail = 0,
	graphicsPBRLiquidDetail = 0,
	graphicsParticleDensity = 1,
	graphicsShadowQuality = 1,
	graphicsSSAO = 0,
	graphicsSunshafts = 0,
	graphicsTextureResolution = 1,
	shadowMode = 0,
	textureFilteringMode = 1,
	vrsValar = 2,
})

-------------------------------------------------------------------------------
-- Balanced Profile
-------------------------------------------------------------------------------

ns.Data.balancedSettings = MergeSettings(ns.Data.sharedSettings, {
	-- Checkboxes
	clusteredShading = true,
	UseSlug = true,

	-- Dropdowns
	shadowTextureSize = 1024,
	SSAOType = 1,
	ThreadPoolPerThreadAllocator = 1,
	vrsParticles = "2x2",

	-- Sliders
	assaoBlurPassCount = 3,
	assaoFadeOutTo = 100,
	assaoShadowClamp = 0.98,
	asyncHandlerTimeout = 100,
	asyncThreadSleep = 5,
	componentTexCacheSize = 1024,
	preloadStreamingDistObject = 32,
	preloadStreamingDistTerrain = 128,
	reflectionDownscale = 3,
	shadowNumCascades = 3,

	-- Graphics Preset
	Arena = 5,
	Battleground = 3,
	City = 11,
	Delve = 5,
	Dungeon = 5,
	MythicDungeon = 3,
	Neighborhood = 5,
	SmallRaid = 3,
	Scenario = 5,
	World = 5,
})

ns.Data.balancedSettingsByContent = MergeSettingsByContent(ns.Data.sharedSettingsByContent, {

	Arena = {
		particleMTDensity = 20,
		violenceLevel = 3,
		RenderScale = 0.75,
	},

	Battleground = {
		violenceLevel = 2,
		nameplateMaxDistance = ns.nameplateGameDefault,
		RenderScale = 0.75,
	},

	EpicBattleground = {
		violenceLevel = 1,
		nameplateMaxDistance = ns.nameplateGameDefault,
		RenderScale = 0.75,
	},

	City = {
		particleMTDensity = 10,
		RenderScale = 0.75,
	},

	Delve = {
		particleMTDensity = 20,
		weatherDensity = 1,
		RenderScale = 0.75,
	},

	Dungeon = {
		particleMTDensity = 20,
		RenderScale = 0.75,
	},

	MythicDungeon = {
		particleMTDensity = 20,
	},

	Neighborhood = {
		particleMTDensity = 70,
		weatherDensity = 2,
		RenderScale = 0.75,
	},

	LargeRaid = {
		particleMTDensity = 10,
	},

	SmallRaid = {
		particleMTDensity = 15,
	},

	Scenario = {
		particleMTDensity = 20,
		weatherDensity = 1,
		RenderScale = 0.75,
	},

	World = {
		animFrameSkipLOD = false,
		SkyCloudLOD = false,
		componentSpecular = false,
		ffxGlow = true,
		specular = false,
		particleMTDensity = 20,
		weatherDensity = 2,
		nameplateMaxDistance = 54,
		RenderScale = 0.75,
	},

})

ns.Data.balancedCVars = MergeSettings(ns.Data.sharedCVars, {
	graphicsComputeEffects = 2,
	graphicsDepthEffects = 1,
	graphicsLightMode = 1,
	graphicsLiquidDetail = 2,
	graphicsPBRLiquidDetail = 1,
	graphicsParticleDensity = 3,
	graphicsShadowQuality = 3,
	graphicsSSAO = 2,
	graphicsSunshafts = 1,
	graphicsTextureResolution = 2,
	textureFilteringMode = 3,
	vrsValar = 1,
})

-------------------------------------------------------------------------------
-- Quality Profile
-------------------------------------------------------------------------------

ns.Data.qualitySettings = MergeSettings(ns.Data.sharedSettings, {
	-- Checkboxes
	clusteredShading = true,
	UseSlug = true,

	-- Dropdowns
	shadowTextureSize = 2048,
	SSAOType = 0,
	ThreadPoolPerThreadAllocator = 2,
	vrsParticles = "1x1",

	-- Sliders
	assaoBlurPassCount = 1,
	assaoFadeOutTo = 100,
	assaoShadowClamp = 0.98,
	asyncHandlerTimeout = 75,
	asyncThreadSleep = 0,
	componentTexCacheSize = 2048,
	preloadStreamingDistObject = 40,
	preloadStreamingDistTerrain = 160,
	reflectionDownscale = 2,
	shadowNumCascades = 4,

	-- Graphics Preset
	Arena = 5,
	Battleground = 4,
	City = 12,
	Delve = 5,
	Dungeon = 5,
	MythicDungeon = 4,
	Neighborhood = 5,
	SmallRaid = 4,
	Scenario = 5,
	World = 6,
})

ns.Data.qualitySettingsByContent = MergeSettingsByContent(ns.Data.sharedSettingsByContent, {

	Arena = {
		particleMTDensity = 25,
		violenceLevel = 3,
		RenderScale = 1,
	},

	Battleground = {
		violenceLevel = 2,
		nameplateMaxDistance = ns.nameplateGameDefault,
		RenderScale = 1,
	},

	EpicBattleground = {
		violenceLevel = 1,
		nameplateMaxDistance = ns.nameplateGameDefault,
		RenderScale = 1,
	},

	City = {
		particleMTDensity = 10,
		RenderScale = 1,
	},

	Delve = {
		particleMTDensity = 25,
		weatherDensity = 2,
		RenderScale = 1,
	},

	Dungeon = {
		particleMTDensity = 25,
		RenderScale = 1,
	},

	MythicDungeon = {
		particleMTDensity = 25,
	},

	Neighborhood = {
		particleMTDensity = 70,
		weatherDensity = 3,
		RenderScale = 1,
	},

	LargeRaid = {
		particleMTDensity = 15,
	},

	SmallRaid = {
		particleMTDensity = 20,
	},

	Scenario = {
		particleMTDensity = 25,
		weatherDensity = 2,
		RenderScale = 1,
	},

	World = {
		animFrameSkipLOD = false,
		SkyCloudLOD = false,
		componentSpecular = true,
		ffxGlow = true,
		specular = true,
		particleMTDensity = 25,
		weatherDensity = 3,
		nameplateMaxDistance = ns.nameplateGameDefault,
		RenderScale = 1,
	},

})

ns.Data.qualityCVars = MergeSettings(ns.Data.sharedCVars, {
	bloomUserMult = 0.8,
	graphicsComputeEffects = 2,
	graphicsDepthEffects = 1,
	graphicsLightMode = 2,
	graphicsLiquidDetail = 2,
	graphicsPBRLiquidDetail = 1,
	graphicsParticleDensity = 4,
	graphicsShadowQuality = 5,
	graphicsSSAO = 3,
	graphicsSunshafts = 1,
	graphicsTextureResolution = 2,
	textureFilteringMode = 5,
	vrsValar = 0,
})

-------------------------------------------------------------------------------
-- Ultra Quality Profile
-------------------------------------------------------------------------------

-- Ultra Quality favors effects with a clear visual payoff (light shafts, fog
-- scattering, specular, glow, water/footprint detail, audio) and leaves off
-- costly ones that are hard to see: ray-traced shadows, shadow cascade
-- blending, SSAO above High, and volumetric fog shadows.
-- Target: ~20 FPS below Quality (~240 FPS on the test system). Measured costs:
-- 125% render scale ~60 FPS from a 240 FPS base (only ~20-27 from 150-190),
-- World preset 7 ~20, graphicsLightMode 3 + graphicsComputeEffects 3 + fog
-- shadows ~50 in City. The budget goes to World preset 7 (Ultra High view
-- distance) and compute effects High (3); render scale and lighting stay at
-- Quality's levels.
-- City intentionally matches Quality (both preset 12; measured 248 vs 250 FPS,
-- worst frame 16.5 vs 15.5 ms): city walls block long sightlines, so a longer
-- view distance there would cost frames without a visible payoff.
ns.Data.ultraQualitySettings = MergeSettings(ns.Data.sharedSettings, {
	-- Checkboxes
	clusteredShading = true,
	componentEmissive = true,
	FootstepSounds = true,
	ImpactModelCollisionMelee = true,
	ImpactModelCollisionMissile = true,
	ImpactModelCollisionRanged = true,
	pathSmoothing = true,
	rippleDetail = true,
	showfootprintparticles = true,
	Sound_EnableDSPEffects = true,
	SplineOpt = true,
	ssaoMagicNormals = true,
	sunShafts = true,
	unitsLookAtPlayers = true,
	UseSlug = true,
	volumeFogDisableLightScattering = false,

	-- Dropdowns
	shadowTextureSize = 2048,
	SSAOType = 0,
	Sound_OutputSampleRate = 44100,
	ThreadPoolPerThreadAllocator = 2,
	vrsParticles = "1x1",

	-- Sliders
	assaoBlurPassCount = 1,
	assaoFadeOutTo = 200,
	assaoShadowClamp = 0.98,
	asyncHandlerTimeout = 75,
	asyncThreadSleep = 0,
	componentTexCacheSize = 2048,
	preloadStreamingDistObject = 48,
	preloadStreamingDistTerrain = 192,
	reflectionDownscale = 1,
	shadowNumCascades = 4,

	-- Graphics Preset
	Arena = 6,
	Battleground = 5,
	City = 12,
	Delve = 6,
	Dungeon = 6,
	EpicBattleground = 4,
	LargeRaid = 4,
	MythicDungeon = 5,
	Neighborhood = 6,
	SmallRaid = 5,
	Scenario = 6,
	World = 7,
})

ns.Data.ultraQualitySettingsByContent = MergeSettingsByContent(ns.Data.sharedSettingsByContent, {

	Arena = {
		particleMTDensity = 30,
		violenceLevel = 3,
	},

	Battleground = {
		violenceLevel = 2,
		nameplateMaxDistance = ns.nameplateGameDefault,
	},

	EpicBattleground = {
		violenceLevel = 2,
		nameplateMaxDistance = ns.nameplateGameDefault,
	},

	City = {
		particleMTDensity = 15,
		ReduceGroundEffectDensity = false,
	},

	Delve = {
		particleMTDensity = 30,
		weatherDensity = 3,
	},

	Dungeon = {
		particleMTDensity = 30,
	},

	MythicDungeon = {
		particleMTDensity = 30,
	},

	Neighborhood = {
		particleMTDensity = 70,
		weatherDensity = 3,
	},

	LargeRaid = {
		particleMTDensity = 20,
	},

	SmallRaid = {
		particleMTDensity = 25,
	},

	Scenario = {
		particleMTDensity = 30,
		weatherDensity = 3,
	},

	World = {
		animFrameSkipLOD = false,
		particleMTDensity = 30,
		weatherDensity = 3,
		nameplateMaxDistance = ns.nameplateGameDefault,
	},

}, {
	-- All content types
	RenderScale = 1,
	componentSpecular = true,
	ffxGlow = true,
	specular = true,
	SkyCloudLOD = false,
})

ns.Data.ultraQualityCVars = MergeSettings(ns.Data.sharedCVars, {
	bloomUserMult = 1,
	graphicsComputeEffects = 3,
	graphicsDepthEffects = 2,
	graphicsLightMode = 2,
	graphicsLiquidDetail = 3,
	graphicsPBRLiquidDetail = 1,
	graphicsParticleDensity = 5,
	graphicsShadowQuality = 5,
	graphicsSSAO = 3,
	graphicsSunshafts = 2,
	graphicsTextureResolution = 2,
	textureFilteringMode = 5,
	vrsValar = 0,
})

-------------------------------------------------------------------------------
-- CVars Restored to Game Defaults by /popt defaults
-------------------------------------------------------------------------------

ns.Data.cvarsToReset = {
	"buffDurations", "doodadLodScale", "DriveDynamicFOVEnabled", "worldPreloadNonCritical",
	"Sound_MaxCacheableSizeInBytes", "ssaoMagicNormals", "physicsLevel", "entityShadowFadeScale",
	"rippleDetail", "Sound_EnableDSPEffects", "ReplaceOtherPlayerPortraits", "maxLightDist",
	"groundEffectDensity", "groundEffectDist", "assaoShadowMult", "showDispelDebuffs",
	"farclip", "assaoRadius", "Sound_EnableArmorFoleySoundForSelf", "showfootprintparticles",
	"unitClutterPlayerThreshold", "componentSpecular", "floatingCombatTextCombatLogPeriodicSpells_v2",
	"assaoFadeOutFrom", "ImpactModelCollisionMelee", "TerrainLodDiv", "graphicsLiquidDetail",
	"entityLodOffset", "SkyCloudLOD", "terrainLodDist", "lodObjectCullSize",
	"preloadStreamingDistObject", "raidOptionDisplayPets", "ffxAntiAliasingMode",
	"UnitNameFriendlyPlayerName", "wmoLodDist", "wmoDoodadDist", "assaoShadowClamp",
	"sceneOcclusionEnable", "assaoShadowPower", "pathSmoothing", "GxAllowCachelessShaderMode",
	"FootstepSounds", "SSAOType", "AdvFlyingDynamicFOVEnabled", "unitClutter",
	"graphicsTextureResolution", "graphicsPBRLiquidDetail", "graphicsLightMode", "componentTexLoadLimit", "entityLodDist", "asyncHandlerTimeout",
	"Sound_DSPBufferSize", "assaoDetailShadowStrength", "ImpactModelCollisionMissile",
	"preloadPlayerModels", "ImpactModelCollisionRanged", "worldViewCullMaxJobs",
	"locateViewerMaxJobs", "Sound_OutputSampleRate", "ReplaceMyPlayerPortrait",
	"EmitterCombatRange", "graphicsOutlineMode", "preloadStreamingDistTerrain", "assaoSharpness",
	"horizonStart", "ffxNether", "graphicsParticleDensity", "worldPreloadHighResTextures",
	"occlusionMaxJobs", "showTempMaxHealthLoss", "bodyQuota", "graphicsDepthEffects",
	"UnitNamePlayerGuild", "shadowSoft", "particleMTDensity", "componentCompress",
	"textureFilteringMode", "weatherDensity", "NonEmitterCombatRange", "componentTextureLevel",
	"shadowNumCascades", "forceClusteredShading", "LowLatencyMode", "specular",
	"graphicsShadowQuality", "shadowTextureSize", "ResampleQuality",
	"MaxCharacterComponentLoadStartsPerFrame", "ResampleAlwaysSharpen", "UnitNamePlayerPVPTitle",
	"horizonClip", "assaoHorizonAngleThresh", "floatingCombatTextCombatHealing_v2", "SplineOpt",
	"violenceLevel", "assaoFadeOutTo", "lodObjectCullDist", "clusteredShading",
	"Sound_EnableArmorFoleySoundForOthers", "lodObjectMinSize", "cameraSmoothTrackingStyle",
	"animFrameSkipLOD", "ffxGlow", "preloadLoadingDistTerrain", "GxMaxFrameLatency",
	"worldIntersectMaxJobs", "nameplateShowAll", "UnitNameInteractiveNPC",
	"floatingCombatTextCombatDamage_v2", "preloadLoadingDistObject", "lodObjectFadeScale",
	"UseSlug", "unitsLookAtPlayers", "unitClutterInstancesOnly", "graphicsProjectedTextures",
	"graphicsSpellDensity", "graphicsSSAO", "MSAAQuality", "groundEffectFade",
	"shadowBlendCascades", "componentTexCacheSize", "SoundPerf_VariationCap",
	"UnitNameEnemyPlayerName", "asyncThreadSleep", "graphicsComputeEffects",
	"Sound_MaxCacheSizeInBytes", "ffxDeath", "raidFramesDisplayIncomingHeals",
	"reflectionDownscale", "assaoBlurPassCount", "componentEmissive", "shadowRt",
	"graphicsViewDistance", "graphicsEnvironmentDetail", "graphicsGroundClutter",
	"graphicsSunshafts", "displaySpellActivationOverlays", "groundEffectAnimation",
	"ThreadPoolPerThreadAllocator", "ThreadPoolLimitHP", "RenderScale", "vrsParticles",
	"volumeFogLevel", "pvpOptionDisplayPets", "showPartyPets", "nameplateMaxDistance",
	"GxFullscreenResolution", "SpellQueueWindow", "assistedCombatIconUpdateRate",
	"vrsValarUseWeberFechner", "sunShafts", "volumeFogDisableLightScattering",
	"volumeFogDisableShadows", "volumeFogUse16BitTexture", "DynamicRenderScale",
	"DynamicRenderScaleMin", "maxFPSLoading", "useTargetFPS", "targetFPS",
	"raidFramesDisplayPowerBars", "raidFramesDisplayOnlyHealerPowerBars", "sortDiskReads",
	"enableMemoryTrap", "enableRefHistory", "linear", "ResampleSharpness", "bloomUserMult"
}
