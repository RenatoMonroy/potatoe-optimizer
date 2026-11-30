local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Adaptive Performance Steps — See Notes.md: adaptive-performance-data
-------------------------------------------------------------------------------

ns.Data.adaptivePerformanceSteps = {
	-- Step:                                                     1      2      3      4      5
	{ cvar = "vrsParticles",          mode = "set",    steps = { "2x2", "2x2", "2x2", "2x2", "2x2" } },
	{ cvar = "animFrameSkipLOD",      mode = "set",    steps = { 1,     1,     1,     1,     1     } },
	{ cvar = "SkyCloudLOD",           mode = "set",    steps = { nil,   1,     1,     1,     1     } },
	{ cvar = "SSAOType",              mode = "set",    steps = { nil,   nil,   1,     1,     1     } },
	{ cvar = "particleMTDensity",     mode = "scale",  steps = { 0.85,  0.70,  0.55,  0.40,  0.25  }, min = 10 },
	{ cvar = "groundEffectDensity",   mode = "scale",  steps = { 0.85,  0.70,  0.55,  0.40,  0.25  }, min = 16 },
	{ cvar = "horizonStart",          mode = "scale",  steps = { 0.85,  0.70,  0.55,  0.40,  0.25  }, min = 400 },
	{ cvar = "entityShadowFadeScale", mode = "scale",  steps = { nil,   0.85,  0.70,  0.55,  0.40  }, min = 1 },
	{ cvar = "maxLightDist",          mode = "scale",  steps = { nil,   0.85,  0.70,  0.55,  0.40  }, min = 1 },
	{ cvar = "terrainLodDist",        mode = "scale",  steps = { nil,   0.85,  0.70,  0.55,  0.40  }, min = 128 },
	{ cvar = "TerrainLodDiv",         mode = "scale",  steps = { nil,   0.85,  0.70,  0.55,  0.40  }, min = 128 },
	{ cvar = "groundEffectDist",      mode = "scale",  steps = { nil,   nil,   0.85,  0.70,  0.55  }, min = 40 },
	{ cvar = "groundEffectFade",      mode = "scale",  steps = { nil,   nil,   0.85,  0.70,  0.55  }, min = 40 },
	{ cvar = "weatherDensity",        mode = "cap",    steps = { 2,     2,     1,     1,     0     } },
	{ cvar = "shadowBlendCascades",   mode = "cap",    steps = { 0,     0,     0,     0,     0     } },
	{ cvar = "shadowSoft",            mode = "cap",    steps = { nil,   0,     0,     0,     0     } },
	{ cvar = "shadowTextureSize",     mode = "cap",    steps = { nil,   1024,  1024,  512,   512   } },
	{ cvar = "specular",              mode = "cap",    steps = { nil,   nil,   0,     0,     0     } },
	{ cvar = "ssaoMagicNormals",      mode = "cap",    steps = { nil,   nil,   nil,   0,     0     } },
	{ cvar = "clusteredShading",      mode = "cap",    steps = { nil,   nil,   nil,   0,     0     } },
	{ cvar = "sunShafts",             mode = "cap",    steps = { nil,   nil,   nil,   0,     0     } },
}