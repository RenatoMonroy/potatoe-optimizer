local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Content Types
--   variable      : saved-variable prefix and internal identifier (no spaces)
--   defaultPreset : default graphics preset index (see ns.Data.presetNames)
--   notForever    : hidden on the Forever client, which has no such content
-------------------------------------------------------------------------------

-- See Notes.md: content-types-grouped-order
ns.Data.contentTypes = {
	{ name = "Arena",             variable = "Arena",            defaultPreset = 5, notForever = true,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in an Arena.", ns.graphicsTooltip, "Very High") },
	{ name = "Battleground",      variable = "Battleground",     defaultPreset = 4,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Battleground.", ns.graphicsTooltip, "High") },
	{ name = "Epic Battleground", variable = "EpicBattleground", defaultPreset = 3,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in an Epic Battleground.", ns.graphicsTooltip, "Good") },
	{ name = "City",              variable = "City",             defaultPreset = 11,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a City.", ns.graphicsTooltip, "City Performance") },
	{ name = "Delve",             variable = "Delve",            defaultPreset = 5, retailOnly = true, notForever = true,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Delve.", ns.graphicsTooltip, "Very High") },
	{ name = "Dungeon",           variable = "Dungeon",          defaultPreset = 5,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Dungeon.", ns.graphicsTooltip, "Very High") },
	{ name = "Mythic Dungeon",    variable = "MythicDungeon",    defaultPreset = 4, retailOnly = true, notForever = true,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Mythic Dungeon.", ns.graphicsTooltip, "High") },
	{ name = "Neighborhood",      variable = "Neighborhood",     defaultPreset = 6, retailOnly = true, notForever = true,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Neighborhood.", ns.graphicsTooltip, "Ultra") },
	{ name = "Small Raid",        variable = "SmallRaid",        defaultPreset = 3,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Small Raid.", ns.graphicsTooltip, "Good") },
	{ name = "Large Raid",        variable = "LargeRaid",        defaultPreset = 3,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Large Raid.", ns.graphicsTooltip, "Good") },
	{ name = "Scenario",          variable = "Scenario",         defaultPreset = 5, notForever = true,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in a Scenario.", ns.graphicsTooltip, "Very High") },
	{ name = "World",             variable = "World",            defaultPreset = 5,
		tooltip = ns:GenerateTooltip("Applies the chosen graphics preset while in the World.", ns.graphicsTooltip, "Very High") },
}

-- Look up a content type definition by its variable name.
function ns.Data:GetContentType(variable)
	for _, ct in ipairs(ns.Data.contentTypes) do
		if ct.variable == variable then
			return ct
		end
	end
	return nil
end

-- Whether a content type exists on the running client (and so gets a settings page and sync target).
function ns.Data:IsContentTypeAvailable(ct)
	if ct.retailOnly and ns.isNotRetail then return false end
	if ct.notForever and ns.isForever then return false end
	return true
end

-------------------------------------------------------------------------------
-- Graphics Preset Names (Dropdown Values Are the Preset Index 1-12)
--   The City presets were added after Custom 1/2, so they take indices 11-12
--   to keep saved preset indices valid; presetOrder lists them before the
--   custom presets.
-------------------------------------------------------------------------------

ns.Data.presetNames = {
	ns.r .. "Low",   -- 1
	ns.r .. "Fair",  -- 2
	"Good",          -- 3
	"High",          -- 4
	"Very High",     -- 5
	"Ultra",         -- 6
	"Ultra High",    -- 7
	"Uber",          -- 8
	"Custom 1",      -- 9
	"Custom 2",      -- 10
	"City Performance", -- 11
	"City Quality",     -- 12
}

ns.Data.presetOrder = { 1, 2, 3, 4, 5, 6, 7, 8, 11, 12, 9, 10 }

ns.Data.presetOrderLabels = {}
for i, preset in ipairs(ns.Data.presetOrder) do
	ns.Data.presetOrderLabels[i] = ns.Data.presetNames[preset]
end

-------------------------------------------------------------------------------
-- Dropdown Definitions
--   values  : actual values stored in POTATOEOPT_SETTINGS and written to the CVar
--   labels  : display labels (same length as values)
--   default : actual value (must appear in values)
-------------------------------------------------------------------------------

-- Advanced Settings - Graphics Engine
ns.Data.advancedGraphicsEngineDropdowns = {
	{ -- Per-Thread Allocator
		name = "Per-Thread Allocator",
		variable = "ThreadPoolPerThreadAllocator",
		values = { 0, 1, 2 },
		labels = { "Disabled", "Allow", "Force" },
		default = 1,
		tooltip = ns:GenerateTooltip(
			"Controls whether each CPU thread gets its own memory pool. 'Disabled' shares a single pool, 'Allow' lets the game decide, 'Force' always dedicates one per thread.",
			"'Force' may improve performance on CPU-limited systems by reducing thread contention in busy scenes like raids and large pulls" .. ns.dg .. " (restart required)" .. ns.g .. ".",
			"Allow",
			"Allow",
			"'Force' allocates approximately 300 MB of RAM per core."
		)
	},
}

-- Audio Settings - Audio System
ns.Data.audioSystemDropdowns = {
	{ -- Sample Rate
		name = "Sample Rate",
		variable = "Sound_OutputSampleRate",
		values = { 8000, 11025, 16000, 22050, 32000, 44100, 48000, 96000, 192000 },
		labels = { "8000 Hz", "11025 Hz", "16000 Hz", "22050 Hz", "32000 Hz", "44100 Hz", "48000 Hz", "96000 Hz", "192000 Hz" },
		default = 44100,
		tooltip = ns:GenerateTooltip(
			"Sets the audio playback sample rate.",
			"Lower values may improve performance by reducing CPU usage during real-time audio processing.",
			"8000 Hz",
			"44100 Hz",
			"Higher values offer no benefit if they exceed your speakers' supported frequency and may reduce performance due to increased CPU usage."
		)
	},
}

-- Combat Settings - Camera
ns.Data.cameraDropdowns = {
	{ -- Smooth Tracking Style
		name = "Smooth Tracking Style",
		variable = "cameraSmoothTrackingStyle",
		values = { 0, 4 },
		labels = { "Never Adjust Camera", "Always Adjust Camera" },
		default = 4,
		tooltip = ns:GenerateTooltip(
			"Controls whether the camera automatically reorients to follow your character's facing direction while channeling spells.",
			"Selecting 'Never Adjust Camera' may improve performance on GPU-limited systems by preventing unnecessary camera movements during heavy combat.",
			"Never Adjust Camera",
			"Always Adjust Camera"
		)
	},
}

-- Graphics Settings - Ambient Occlusion
ns.Data.ambientOcclusionDropdowns = {
	{ -- Ambient Occlusion Type
		name = "Ambient Occlusion Type",
		variable = "SSAOType",
		values = { 0, 1 },
		labels = { "ASSAO", "SSAO" },
		default = 0,
		tooltip = ns:GenerateTooltip(
			"Controls the ambient occlusion method used to simulate subtle shadowing around objects and in crevices.",
			"ASSAO provides more detailed ambient occlusion shading at a higher GPU workload compared to standard SSAO.",
			"SSAO",
			"ASSAO"
		)
	},
}

-- Content Settings - <Type> - Graphics Settings
ns.Data.renderScaleDropdown = {
	name = "Render Scale",
	variable = "RenderScale",
	special = "RenderScale",
	values = { 0.25, 0.33, 0.50, 0.66, 0.75, 0.99, 1.00, 1.25, 1.33, 1.50, 1.66, 2.00 },
	labels = { "25%", "33%", "50%", "66%", "75%", "99%", "100%", "125%", "133%", "150%", "166%", "200%" },
	default = 1.00,
	enabledIf = function() return not POTATOEOPT_SETTINGS.Experimental_DynamicRenderScale end,
	tooltip = ns:GenerateTooltip(
		"Sets the resolution at which the game world is rendered, independently of UI scale. Values below 100% improve performance; above 100% improve visual quality.",
		"Lower values may yield significant performance gains, especially when GPU bound.",
		"75%",
		"100%",
		"Resample Quality is automatically set to FSR when below 100% and Bicubic when above 100%.\n\nDisabled while Dynamic Render Scale is enabled, since Blizzard's dynamic scaling manages this value instead."
	)
}

-- Content Settings - <Type> - Graphics Settings
ns.Data.graphicsSettingsDropdowns = {
	{ -- Spell Density
		name = "Spell Density",
		variable = "graphicsSpellDensity",
		values = { 0, 1, 2 },
		labels = { "Essential", "Reduced", "Everything" },
		default = 0,
		tooltip = ns:GenerateTooltip(
			"Controls how many spell visual effects from other players are displayed.",
			"Lower values may improve performance by reducing particle and effect rendering in crowded scenes like raids and battlegrounds.",
			"Essential",
			"Reduced"
		)
	},
}

-- Graphics Settings - Particles
ns.Data.particlesDropdowns = {
	{ -- VRS Particles
		name = "VRS Particles",
		variable = "vrsParticles",
		values = { "1x1", "2x2"},
		labels = { "1x1", "2x2"},
		default = "1x1",
		tooltip = ns:GenerateTooltip(
			"Controls how often particle pixels are individually shaded.",
			"Higher values may improve performance by reducing GPU workload in heavy visual-effect scenes.",
			"2x2",
			"1x1",
			"Only takes effect when a large number of particles are on screen.\n\nRequires Variable Rate Shading (VRS) support."
		)
	},
}

-- Graphics Settings - Shadows
ns.Data.shadowsDropdowns = {
	{ -- Shadow Texture Size
		name = "Shadow Texture Size",
		variable = "shadowTextureSize",
		values = { 512, 1024, 2048 },
		labels = { "512 MB", "1024 MB", "2048 MB" },
		default = 1024,
		tooltip = ns:GenerateTooltip(
			"Controls the texture resolution for rendered shadows.",
			"Lower values reduce VRAM usage on dedicated GPUs and system memory on integrated GPUs, and may improve performance, but may reduce shadow quality.",
			"1024 MB",
			"1024 MB",
			"Changing the Shadow Quality setting will re-apply this value."
		)
	},
}

-- Graphics Settings - Volumetric Fog
ns.Data.volumetricFogDropdowns = {
	{ -- Texture Precision
		name = "Texture Precision",
		variable = "volumeFogUse16BitTexture",
		values = { 0, 1 },
		labels = { "8-bit", "16-bit" },
		default = 1,
		tooltip = ns:GenerateTooltip(
			"Controls the bit depth of the volumetric fog texture buffer. 16-bit stores smoother light and color gradients with less banding, 8-bit uses less GPU memory and bandwidth.",
			"8-bit may improve performance on GPU-limited or memory-bandwidth-limited systems" .. ns.dg .. " (restart required)" .. ns.g .. ".",
			"8-bit",
			"16-bit"
		)
	},
}

-------------------------------------------------------------------------------
-- Sync Settings Dropdown Options (Index 1 = No-Op Placeholder)
-------------------------------------------------------------------------------

ns.Data.syncOptions = { "Select" }
for _, ct in ipairs(ns.Data.contentTypes) do
	if ns.Data:IsContentTypeAvailable(ct) then
		table.insert(ns.Data.syncOptions, ct.name)
	end
end
