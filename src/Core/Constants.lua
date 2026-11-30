local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Slash Commands
-------------------------------------------------------------------------------

ns.SlashCommands = {
	Command1 = "/popt",
	Command2 = "/popt",
}

-------------------------------------------------------------------------------
-- City Map IDs (All Expansions and Game Versions, Treated as City Content)
-------------------------------------------------------------------------------

ns.cityMaps = {
	-- Classic-client capitals (Classic Era, Forever, and progression clients)
	[1453] = true, -- Stormwind City
	[1454] = true, -- Orgrimmar
	[1455] = true, -- Ironforge
	[1456] = true, -- Thunder Bluff
	[1457] = true, -- Darnassus
	[1458] = true, -- Undercity
	[1947] = true, -- The Exodar
	[1954] = true, -- Silvermoon City
	[1955] = true, -- Shattrath City

	-- Retail-client capitals (Vanilla / The Burning Crusade)
	[84]   = true, -- Stormwind City
	[85]   = true, -- Orgrimmar
	[86]   = true, -- Orgrimmar - Cleft of Shadow
	[87]   = true, -- Ironforge
	[88]   = true, -- Thunder Bluff
	[89]   = true, -- Darnassus
	[90]   = true, -- Undercity
	[103]  = true, -- The Exodar
	[110]  = true, -- Silvermoon City
	[111]  = true, -- Shattrath City

	-- Wrath of the Lich King
	[125]  = true, -- Dalaran (Northrend)
	[126]  = true, -- Dalaran (Northrend) - The Underbelly

	-- Mists of Pandaria
	[391]  = true, -- Shrine of Two Moons
	[392]  = true, -- Shrine of Two Moons (Upper)
	[393]  = true, -- Shrine of Seven Suns
	[394]  = true, -- Shrine of Seven Suns (Upper)

	-- Warlords of Draenor
	[622]  = true, -- Stormshield
	[624]  = true, -- Warspear

	-- Legion
	[627]  = true, -- Dalaran (Broken Isles)
	[628]  = true, -- Dalaran (Broken Isles) - The Underbelly

	-- Battle for Azeroth
	[1161] = true, -- Boralus
	[1165] = true, -- Dazar'alor

	-- Shadowlands
	[1670] = true, -- Oribos - Ring of Fates
	[1671] = true, -- Oribos - Ring of Transference
	[1672] = true, -- Oribos - The Broker's Den
	[1673] = true, -- Oribos - The Crucible

	-- Dragonflight
	[2112] = true, -- Valdrakken
	[2239] = true, -- Bel'ameth

	-- The War Within
	[2339] = true, -- Dornogal

	-- Midnight
	[2393] = true, -- Silvermoon City
}

-------------------------------------------------------------------------------
-- Epic Battleground Instance Map IDs
-------------------------------------------------------------------------------

ns.epicBattlegrounds = {
	[30]   = true, -- Alterac Valley
	[628]  = true, -- Isle of Conquest
	[2118] = true, -- Battle for Wintergrasp
	[1191] = true, -- Ashran
	[2197] = true, -- Korrak's Revenge
	[2799] = true, -- Slayer's Rise
}

-------------------------------------------------------------------------------
-- CVars That Cannot Be Written During Combat (Queued Until Combat Ends)
-------------------------------------------------------------------------------

ns.combatRestricted = {
	-- See Notes.md: is-combat-restricted-family-fallback
	nameplateMaxDistance          = true,
	nameplateShowAll              = true,
	UnitNamePlayerGuild           = true,
	UnitNamePlayerPVPTitle        = true,
	UnitNameInteractiveNPC        = true,
	UnitNameEnemyPlayerName       = true,
	UnitNameFriendlyPlayerName    = true,
	-- Unit/raid frame CVars: writing these in combat forces a relayout, blocked in lockdown.
	showDispelDebuffs             	= true,
	displaySpellActivationOverlays	= true,
	raidOptionDisplayPets         	= true,
	raidFramesDisplayPowerBars    	= true,
	raidFramesDisplayOnlyHealerPowerBars = true,
	pvpOptionDisplayPets          	= true,
	showPartyPets                 	= true,
}

-------------------------------------------------------------------------------
-- Frame Limiter and Loading Screen Frame Cap — See Notes.md: target-fps-frame-limiter
-------------------------------------------------------------------------------

ns.targetFPSDefault     = 60   -- targetFPS the frame limiter is pinned to
ns.maxFPSLoadingMargin  = 15   -- FPS added on top of targetFPS while loading
ns.maxFPSLoadingDefault = 10   -- client default, restored at logout

-------------------------------------------------------------------------------
-- Nameplate Defaults (Per Client Version)
-------------------------------------------------------------------------------

if ns.isCataclysm or ns.isCrusade then
	ns.nameplateAddonDefault = 33
	ns.nameplateGameDefault  = 33
elseif ns.isClassic then
	ns.nameplateAddonDefault = 20
	ns.nameplateGameDefault  = 20
elseif ns.isMists then
	ns.nameplateAddonDefault = 41
	ns.nameplateGameDefault  = 41
elseif ns.isForever then
	ns.nameplateAddonDefault = 45
	ns.nameplateGameDefault  = 45
else
	ns.nameplateAddonDefault = 44
	ns.nameplateGameDefault  = 60
end

-------------------------------------------------------------------------------
-- Shared Tooltip Text
-------------------------------------------------------------------------------

ns.graphicsTooltip = "These presets adjust the same settings as the game's View Distance, Environmental Detail, and Ground Clutter sliders but are better optimized for varying levels of performance. Low reduces all three settings below the game's default, while Uber increases them beyond the game's maximum. The City preset balances visuals by enhancing nearby details while reducing distant object complexity, making it best suited for cities and densely populated areas. The Custom 1 and Custom 2 presets can be manually adjusted in the Custom Presets subcategory under the PotatoeOptimizer category."
