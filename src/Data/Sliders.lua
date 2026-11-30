local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Slider Definitions
--   variable : saved-variable suffix; also the CVar name when isCVar ~= false
--   format   : optional right-label formatter ("bytesMB", "MB", "ms")
--   decimals : true when the value uses two decimal places
-------------------------------------------------------------------------------

-- PotatoeOptimizer - Addon Settings
ns.Data.addonSettingsSliders = {}

-- Content Settings - <Type> - Graphics Settings
ns.Data.graphicsSettingsSliders = {
	{ -- Multi-Texture Particle Density
		name = "Multi-Texture Particle Density",
		variable = "particleMTDensity",
		min = 0, max = 100, step = 5,
		default = 70,
		tooltip = ns:GenerateTooltip(
			"Controls the density of multi-textured particle effects, which layer several textures into one particle, such as inner flames, spell effects, and environmental overlays.",
			"A lower setting may improve performance by reducing or disabling these effects, lowering particle processing load in CPU-heavy encounters.",
			"25",
			"70",
			"Changing the Particle Density setting will re-apply this value."
		)
	},
	{ -- Violence Level
		name = "Violence Level",
		variable = "violenceLevel",
		min = 0, max = 5, step = 1,
		default = 2,
		tooltip = ns:GenerateTooltip(
			"Controls the intensity of in-game blood, gore, and other violent effects.",
			"A lower value may improve performance.",
			"0",
			"2"
		)
	},
	{ -- Weather Density
		name = "Weather Density",
		variable = "weatherDensity",
		min = 0, max = 3, step = 1,
		default = 2,
		tooltip = ns:GenerateTooltip(
			"Controls the intensity of in-game weather effects, including ash, rain, and snow.",
			"A lower value may improve performance.",
			"0",
			"2",
			"Compute Effects and Particle Density must be enabled to display these effects.\n\nChanging the Particle Density setting will re-apply this value for the current preset."
		)
	}
}

-- Audio Settings - Audio System
ns.Data.audioSystemSliders = {
	{ -- Cache Size
		name = "Cache Size",
		variable = "Sound_MaxCacheSizeInBytes",
		min = 0, max = 1073741824, step = 67108864,
		default = 134217728,
		format = "bytesMB",
		tooltip = ns:GenerateTooltip(
			"Controls the total size of the audio cache.",
			"Larger values may reduce sound loading times but will increase memory usage.",
			"0 MB",
			"128 MB"
		)
	},
	{ -- Max Cacheable Size
		name = "Max Cacheable Size",
		variable = "Sound_MaxCacheableSizeInBytes",
		min = 0, max = 1048572, step = 174762,
		default = 174762,
		format = "bytesMB",
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Controls the maximum size of an audio file that can be cached.",
			"Sounds exceeding this limit will stream from disk during playback, which may affect performance on slower drives.",
			"0.00 MB",
			"0.17 MB"
		)
	},
	{ -- Sound Variation Cap
		name = "Sound Variation Cap",
		variable = "SoundPerf_VariationCap",
		min = 2, max = 32, step = 1,
		default = 32,
		tooltip = ns:GenerateTooltip(
			"Controls the maximum number of sound kit variations played globally.",
			"Lower values may improve performance and reduce memory usage but will decrease audio variety.",
			"2",
			"32"
		)
	},
}

-- Audio Settings - Digital Signal Processing
ns.Data.dspSliders = {
	{ -- DSP Buffer Size
		name = "DSP Buffer Size",
		variable = "Sound_DSPBufferSize",
		min = 0, max = 536870912, step = 67108864,
		default = 0,
		format = "bytesMB",
		tooltip = ns:GenerateTooltip(
			"Controls the size of the DSP buffer.",
			"Higher values may improve performance but increase memory usage.",
			"0 MB",
			"0 MB",
			"Has no effect when DSP Effects is disabled."
		)
	},
}

-- Combat Settings - Responsiveness
ns.Data.responsivenessSliders = {
	{ -- Input Lag Offset
		name = "Input Lag Offset",
		variable = "AutomaticallyReduceInputLagOffset",
		isCVar = false,
		special = "ReduceInputLagOffset",
		retailOnly = true,
		min = -40, max = 40, step = 5,
		default = 0,
		format = "ms",
		tooltip = ns:GenerateTooltip(
			"Controls the offset applied to the Spell Queue Window value calculated by Reduce Input Lag.",
			"A lower value prioritizes responsiveness, while a higher value favors system stability and frame consistency.",
			"5 ms",
			nil,
			"Has no effect when Reduce Input Lag is disabled."
		)
	},
	{ -- Assisted Highlight Update Rate
		name = "Assisted Highlight Update Rate",
		variable = "assistedCombatIconUpdateRate",
		min = 0, max = 0.25, step = 0.05,
		default = 0.1,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Controls how often, in seconds, the assisted combat highlight icon on the action bar is updated.",
			"A higher value may improve performance by updating the highlight less frequently.",
			"0.10",
			"0.10"
		)
	},
}

-- Experimental Settings - Rendering
ns.Data.experimentalRenderingSliders = {
	{ -- Dynamic Render Scale Minimum
		name = "Dynamic Render Scale Minimum",
		variable = "DynamicRenderScaleMin",
		indent = true,
		-- See Notes.md: dynamic-render-scale-forever-hidden
		available = function() return not ns.isForever end,
		min = 0.25, max = 0.75, step = 0.01,
		default = 0.333333,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Sets the lowest render scale Dynamic Render Scale is allowed to drop to while reducing resolution to hit your target FPS.",
			"Lower values allow more aggressive downscaling for a bigger performance gain, at the cost of a blurrier image under heavy GPU load.",
			"0.33",
			"0.33",
			"Has no effect unless Dynamic Render Scale is enabled."
		)
	},
}

-- Advanced Settings - Graphics Engine
ns.Data.advancedGraphicsEngineSliders = {
	{ -- Async Handler Timeout
		name = "Async Handler Timeout",
		variable = "asyncHandlerTimeout",
		min = 0, max = 250, step = 25,
		default = 100,
		format = "ms",
		tooltip = ns:GenerateTooltip(
			"Controls how long the main thread waits on asynchronous file reads, such as streamed textures and models.",
			"On faster systems, a lower setting may improve performance, while on slower systems, it may reduce performance or cause hitching" .. ns.dg .. " (restart required)" .. ns.g .. ".",
			"100 ms",
			"100 ms"
		)
	},
	{ -- Async Thread Sleep
		name = "Async Thread Sleep",
		variable = "asyncThreadSleep",
		min = 0, max = 50, step = 5,
		default = 0,
		format = "ms",
		tooltip = ns:GenerateTooltip(
			"Controls how long the asynchronous file-read thread sleeps between reads while streaming game data, such as textures and models.",
			"A higher value may slightly reduce CPU usage from the background read thread, but may slow how quickly textures and models stream in" .. ns.dg .. " (restart required)" .. ns.g .. ".",
			"5 ms",
			"0 ms"
		)
	},
}

-- Graphics Settings - Ambient Occlusion
ns.Data.ambientOcclusionSliders = {
	{ -- ASSAO Fade Out Distance
		name = "ASSAO Fade Out Distance",
		variable = "assaoFadeOutTo",
		min = 50, max = 300, step = 50,
		default = 300,
		tooltip = ns:GenerateTooltip(
			"Sets the distance from the camera at which Ambient Occlusion is fully faded out and no longer rendered on distant geometry.",
			"Has minimal impact on performance.",
			"100",
			"300"
		)
	},
	{ -- ASSAO Horizon Angle Thresh
		name = "ASSAO Horizon Angle Thresh",
		variable = "assaoHorizonAngleThresh",
		min = 0.3, max = 0.7, step = 0.1,
		default = 0.4,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Limits self-shadowing by ignoring occlusion from samples at shallow, grazing angles to the surface, which reduces artifacts and banding on flat or curved surfaces.",
			"Has minimal impact on performance.",
			"0.40",
			"0.40"
		)
	},
	{ -- ASSAO Radius
		name = "ASSAO Radius",
		variable = "assaoRadius",
		min = 1, max = 2, step = 0.05,
		default = 1.85,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Sets the radius, in world units, of the area sampled around each pixel to find nearby occluding geometry — determines how far Ambient Occlusion shadows can spread from a surface.",
			"A lower setting significantly improves performance, as a larger radius requires sampling more geometry per pixel.",
			"1.50",
			"1.85"
		)
	},
	{ -- ASSAO Shadow Clamp
		name = "ASSAO Shadow Clamp",
		variable = "assaoShadowClamp",
		min = 0, max = 1, step = 0.02,
		default = 0.98,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Caps the maximum darkness Ambient Occlusion shadows can reach on any single pixel, preventing tight corners and crevices from crushing to pure black.",
			"Has minimal impact on performance.",
			"0.98",
			"0.98"
		)
	},
	{ -- ASSAO Shadow Multiplier
		name = "ASSAO Shadow Multiplier",
		variable = "assaoShadowMult",
		min = 0, max = 3, step = 0.1,
		default = 1.1,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Applies a linear multiplier to the calculated Ambient Occlusion strength, controlling how dark the final shadows appear.",
			"Has minimal impact on performance.",
			"1.10",
			"1.10"
		)
	},
	{ -- ASSAO Shadow Power
		name = "ASSAO Shadow Power",
		variable = "assaoShadowPower",
		min = 0, max = 2, step = 0.02,
		default = 1.34,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Applies an exponential curve to the Ambient Occlusion strength after the multiplier, sharpening shadow contrast — higher values push already-dark areas darker while leaving lightly occluded areas mostly unaffected.",
			"Has minimal impact on performance.",
			"1.50",
			"1.34"
		)
	},
	{ -- ASSAO Shadow Strength
		name = "ASSAO Shadow Strength",
		variable = "assaoDetailShadowStrength",
		min = 0, max = 3, step = 1,
		default = 0,
		tooltip = ns:GenerateTooltip(
			"Adds fine, high-resolution contact shadowing sampled from immediately neighboring pixels, picking up small-scale detail in crevices that the main radius-based pass misses.",
			"Has minimal impact on performance.",
			"1",
			"0",
			"SSAO must be set to High or higher for this setting to have an effect."
		)
	},
	{ -- ASSAO Sharpness
		name = "ASSAO Sharpness",
		variable = "assaoSharpness",
		min = 0, max = 1, step = 0.02,
		default = 0.98,
		decimals = true,
		tooltip = ns:GenerateTooltip(
			"Controls how strongly the post-process blur favors preserving sharp occlusion edges over smoothing them out, trading edge detail for reduced noise.",
			"Has minimal impact on performance.",
			"0.02",
			"0.98"
		)
	},
	{ -- SSAO Blur Pass Count
		name = "SSAO Blur Pass Count",
		variable = "assaoBlurPassCount",
		-- Only acts when SSAOType = 1; inert on clients without that CVar (Forever).
		available = function() return ns.CVars:Get("SSAOType") ~= nil end,
		min = 0, max = 6, step = 1,
		default = 2,
		tooltip = ns:GenerateTooltip(
			"Controls the number of blur passes applied to ASSAO effects.",
			"A lower setting may improve performance.",
			"3",
			"2",
			"Ambient Occlusion Type must be set to SSAO for this setting to have an effect."
		)
	},
}

-- Graphics Settings - Liquids
ns.Data.liquidsSliders = {
	{ -- Reflection Downscale
		name = "Reflection Downscale",
		variable = "reflectionDownscale",
		min = 0, max = 4, step = 1,
		default = 0,
		-- No visible effect under Forever's liquid rendering.
		available = function() return not ns.isForever end,
		tooltip = ns:GenerateTooltip(
			"Reduces the resolution of liquid surface reflections.",
			"A higher setting improves performance by lowering the CPU and GPU load from rendering liquid reflections, but slightly reduces reflection quality.",
			"3",
			"0"
		)
	},
}

-- Graphics Settings - Particles
ns.Data.particlesSliders = {
	{ -- Emitter Combat Range
		name = "Emitter Combat Range",
		variable = "EmitterCombatRange",
		min = 0, max = 6400, step = 100,
		default = 900,
		tooltip = ns:GenerateTooltip(
			"Controls the maximum distance at which lower-priority particle emitters remain at full or near-full fidelity when the player is in combat.",
			"A lower value may improve performance by culling or simplifying distant visual effects, reducing the number of active particle systems and overdraw.",
			"0",
			"900"
		)
	},
	{ -- Non Emitter Combat Range
		name = "Non Emitter Combat Range",
		variable = "NonEmitterCombatRange",
		min = 0, max = 6400, step = 100,
		default = 6400,
		tooltip = ns:GenerateTooltip(
			"Controls the maximum distance at which lower-priority particle emitters remain at full or near-full fidelity when the player is not in combat.",
			"A lower value may improve performance by culling or simplifying distant visual effects, reducing the number of active particle systems and overdraw.",
			"0",
			"6400"
		)
	},
}

-- Graphics Settings - Shadows
ns.Data.shadowsSliders = {
	{ -- Shadow Cascades
		name = "Shadow Cascades",
		variable = "shadowNumCascades",
		min = 1, max = 4, step = 1,
		default = 1,
		tooltip = ns:GenerateTooltip(
			"Controls how many distance-based shadow layers are used to maintain shadow quality across the scene.",
			"A higher value may reduce performance by increasing the number of full shadow-map rendering passes the GPU must execute each frame.",
			"3",
			"1",
			"Changing the Shadow Quality setting will re-apply this value."
		)
	},
}

-- Graphics Settings - Textures
ns.Data.texturesSliders = {
	-- Empty
}

-- Load Settings - Preload
ns.Data.preloadSliders = {
	{ -- Loading Distance (Objects)
		name = "Loading Distance (Objects)",
		variable = "preloadLoadingDistObject",
		min = 0, max = 512, step = 32,
		default = 512,
		tooltip = ns:GenerateTooltip(
			"Controls the distance at which object data is fully loaded into memory during loading screens.",
			"A lower value may improve loading times and reduce memory usage by deferring object loading until the data is needed.",
			"0",
			"512"
		)
	},
	{ -- Loading Distance (Terrain)
		name = "Loading Distance (Terrain)",
		variable = "preloadLoadingDistTerrain",
		min = 0, max = 1024, step = 64,
		default = 1024,
		tooltip = ns:GenerateTooltip(
			"Controls the distance at which terrain data is fully loaded into memory during loading screens.",
			"A lower value may improve loading times and reduce memory usage by deferring terrain loading until the data is needed.",
			"0",
			"1024"
		)
	},
	{ -- Streaming Distance (Objects)
		name = "Streaming Distance (Objects)",
		variable = "preloadStreamingDistObject",
		min = 0, max = 64, step = 8,
		default = 64,
		neighborhoodOverride = true,
		tooltip = ns:GenerateTooltip(
			"Controls the distance beyond the view range at which object data begins streaming into memory.",
			"A lower value may improve performance and reduce memory usage by streaming in less object data ahead of time.",
			"32",
			"64",
			"Forced to maximum and locked while inside a housing neighborhood, regardless of this setting, to prevent plot decor from popping in."
		)
	},
	{ -- Streaming Distance (Terrain)
		name = "Streaming Distance (Terrain)",
		variable = "preloadStreamingDistTerrain",
		min = 0, max = 256, step = 16,
		default = 256,
		neighborhoodOverride = true,
		tooltip = ns:GenerateTooltip(
			"Controls the distance beyond the view range at which terrain data begins streaming into memory.",
			"A lower value may improve performance and reduce memory usage by streaming in less terrain data ahead of time.",
			"128",
			"256",
			"Forced to maximum and locked while inside a housing neighborhood, regardless of this setting, to prevent plot decor from popping in."
		)
	},
}

-- Load Settings - Component Loading
ns.Data.componentLoadingSliders = {
	{ -- Component Texture Load Limit
		name = "Component Texture Load Limit",
		variable = "componentTexLoadLimit",
		min = 2, max = 16, step = 2,
		default = 16,
		tooltip = ns:GenerateTooltip(
			"Sets the maximum number of component textures the game may load per frame.",
			"Higher values may make characters appear fully textured more quickly but increase per-frame load. Lower values reduce load spikes but may delay texture appearance.",
			"8",
			"16"
		)
	},
	{ -- Max Character Component Load Starts Per Frame
		name = "Max Character Component Load Starts Per Frame",
		variable = "MaxCharacterComponentLoadStartsPerFrame",
		min = 1, max = 4, step = 1,
		default = 4,
		tooltip = ns:GenerateTooltip(
			"Controls how many character component load operations can begin per frame.",
			"Higher values allow faster character appearance updates but may increase frame-time spikes. Lower values smooth performance but may slow how quickly characters finish loading.",
			"2",
			"4"
		)
	},
}

-------------------------------------------------------------------------------
-- Custom Preset Sliders (Shared Shape for Custom 1 and Custom 2)
--   The prefix ("Custom_" / "Custom2_") is applied at widget-creation time;
--   `variable` here is the raw CVar name.
-------------------------------------------------------------------------------

local function BuildCustomPresetSliders(defaults)
	return {
		{ name = "Far Clip", variable = "farclip", special = "CustomFarClip",
			min = 1000, max = 19600, step = 50, default = defaults.farclip,
			tooltip = ns:GenerateTooltip(
				"Controls the distance at which terrain and world map objects, like important buildings and structures, are rendered.",
				"A lower value may improve performance.",
				tostring(defaults.farclip)
			) },
		{ name = "Horizon Start", variable = "horizonStart",
			min = 400, max = 5600, step = 50, default = defaults.horizonStart,
			tooltip = ns:GenerateTooltip(
				"Sets the starting point of the horizon and controls the distance at which non-world map objects, like trees and rocks, are rendered.",
				"A lower value may improve performance.",
				tostring(defaults.horizonStart)
			) },
		{ name = "Ground Effect Density", variable = "groundEffectDensity",
			min = 16, max = 256, step = 16, default = defaults.groundEffectDensity,
			tooltip = ns:GenerateTooltip(
				"Sets the density of ground effects, such as grass, flowers, and other small ground clutter.",
				"A lower value may improve performance.",
				tostring(defaults.groundEffectDensity)
			) },
		{ name = "Ground Effect Distance", variable = "groundEffectDist",
			min = 40, max = 320, step = 1, default = defaults.groundEffectDist,
			tooltip = ns:GenerateTooltip(
				"Sets the rendering distance for ground effects.",
				"A lower value may improve performance.",
				tostring(defaults.groundEffectDist)
			) },
		{ name = "Terrain LOD Distance", variable = "terrainLodDist",
			min = 128, max = 5248, step = 128, default = defaults.terrainLodDist,
			tooltip = ns:GenerateTooltip(
				"Controls the terrain level of detail.",
				"This setting indirectly influences all other Terrain LOD settings, resulting in varying performance.",
				tostring(defaults.terrainLodDist)
			) },
		{ name = "Terrain LOD Divisor", variable = "TerrainLodDiv",
			min = 128, max = 5248, step = 128, default = defaults.TerrainLodDiv,
			tooltip = ns:GenerateTooltip(
				"Controls the terrain level of detail.",
				"This setting indirectly influences all other Terrain LOD object settings, resulting in varying performance.",
				tostring(defaults.TerrainLodDiv)
			) },
		{ name = "LOD Object Cull Distance", variable = "lodObjectCullDist",
			min = 1, max = 200, step = 1, default = defaults.lodObjectCullDist,
			tooltip = ns:GenerateTooltip(
				"Sets the minimum distance before objects can be culled; objects closer than this are always drawn.",
				"This setting indirectly influences all other LOD object settings, resulting in varying performance.",
				tostring(defaults.lodObjectCullDist),
				nil,
				"This setting can cause some game objects to not be visible until you're close to them. This can impact gameplay, as distant objects may not appear in time."
			) },
		{ name = "LOD Object Cull Size", variable = "lodObjectCullSize",
			min = 1, max = 100, step = 1, default = defaults.lodObjectCullSize,
			tooltip = ns:GenerateTooltip(
				"Sets the size at which objects are culled.",
				"This setting indirectly influences all other LOD object settings, resulting in varying performance.",
				tostring(defaults.lodObjectCullSize),
				nil,
				"This setting can cause some game objects to not be visible until you're close to them. This can impact gameplay, as distant objects may not appear in time."
			) },
		{ name = "LOD Object Fade Scale", variable = "lodObjectFadeScale",
			min = 50, max = 150, step = 2, default = defaults.lodObjectFadeScale,
			tooltip = ns:GenerateTooltip(
				"Sets the fade distance scaling for objects.",
				"This setting indirectly influences all other LOD object settings, resulting in varying performance.",
				tostring(defaults.lodObjectFadeScale),
				nil,
				"This setting can cause some game objects to not be visible until you're close to them. This can impact gameplay, as distant objects may not appear in time."
			) },
		{ name = "LOD Object Minimum Size", variable = "lodObjectMinSize",
			min = 0, max = 200, step = 2, default = defaults.lodObjectMinSize,
			tooltip = ns:GenerateTooltip(
				"Sets the minimum size of objects to apply level of detail.",
				"This setting indirectly influences all other LOD object settings, resulting in varying performance.",
				tostring(defaults.lodObjectMinSize),
				nil,
				"This setting can cause some game objects to not be visible until you're close to them. This can impact gameplay, as distant objects may not appear in time."
			) },
		{ name = "WMO LOD Distance", variable = "wmoLodDist",
			min = 200, max = 1000, step = 50, default = defaults.wmoLodDist,
			tooltip = ns:GenerateTooltip(
				"Sets the level of detail distance for world map objects.",
				"A lower value may improve performance.",
				tostring(defaults.wmoLodDist)
			) },
		{ name = "Doodad LOD Scale", variable = "doodadLodScale",
			min = 50, max = 200, step = 25, default = defaults.doodadLodScale,
			tooltip = ns:GenerateTooltip(
				"Sets the level of detail scale for doodads, the small world props such as barrels, crates, and fences.",
				"A lower value may improve performance.",
				tostring(defaults.doodadLodScale)
			) },
		{ name = "Entity LOD Distance", variable = "entityLodDist",
			min = 10, max = 200, step = 2, default = defaults.entityLodDist,
			tooltip = ns:GenerateTooltip(
				"Sets the distance at which entities use levels of detail.",
				"A lower value may improve performance.",
				tostring(defaults.entityLodDist)
			) },
		{ name = "Entity Shadow Fade Scale", variable = "entityShadowFadeScale",
			min = 10, max = 100, step = 2, default = defaults.entityShadowFadeScale,
			tooltip = ns:GenerateTooltip(
				"Sets the rendering distance for entity shadows.",
				"A lower value may improve performance.",
				tostring(defaults.entityShadowFadeScale)
			) },
		{ name = "Max Light Distance", variable = "maxLightDist",
			min = 8, max = 1024, step = 8, default = defaults.maxLightDist,
			tooltip = ns:GenerateTooltip(
				"Sets the distance at which light sources are rendered.",
				"A lower value may improve performance.",
				tostring(defaults.maxLightDist)
			) },
	}
end

ns.Data.customPresetSliders = BuildCustomPresetSliders({
	farclip = 1000, horizonStart = 500, groundEffectDensity = 16, groundEffectDist = 40,
	terrainLodDist = 384, TerrainLodDiv = 128, lodObjectCullDist = 25, lodObjectCullSize = 38,
	lodObjectFadeScale = 82, lodObjectMinSize = 20, wmoLodDist = 350, doodadLodScale = 75,
	entityLodDist = 10, entityShadowFadeScale = 10, maxLightDist = 48,
})

ns.Data.custom2PresetSliders = BuildCustomPresetSliders({
	farclip = 1500, horizonStart = 1000, groundEffectDensity = 32, groundEffectDist = 80,
	terrainLodDist = 768, TerrainLodDiv = 256, lodObjectCullDist = 30, lodObjectCullSize = 34,
	lodObjectFadeScale = 82, lodObjectMinSize = 20, wmoLodDist = 700, doodadLodScale = 150,
	entityLodDist = 20, entityShadowFadeScale = 20, maxLightDist = 96,
})
