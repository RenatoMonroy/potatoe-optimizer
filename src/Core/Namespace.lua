local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Addon Namespace
--   Every file receives this private table via `local ADDON, ns = ...`.
--   Nothing is written to _G except SavedVariables (POTATOEOPT_SETTINGS, POTATOEOPT_BACKUP),
--   slash command globals, and named frames required by the game.
-------------------------------------------------------------------------------

ns.AddonName     = "PotatoeOptimizer"
ns.AddonFileName = ADDON

-------------------------------------------------------------------------------
-- Colors
-------------------------------------------------------------------------------

ns.b  = "\124cnBATTLENET_FONT_COLOR:"
ns.dg = "\124cFF40BC40"
ns.g  = "\124cnGREEN_FONT_COLOR:"
ns.o  = "\124cnORANGE_FONT_COLOR:"
ns.r  = "\124cnRED_FONT_COLOR:"
ns.p  = "\124cnTRANSMOGRIFY_FONT_COLOR:"
ns.w  = "\124cnWHITE_FONT_COLOR:"
ns.y  = "\124cnYELLOW_FONT_COLOR:"

-------------------------------------------------------------------------------
-- Client Version Flags
-------------------------------------------------------------------------------

ns.isCrusade   = (WOW_PROJECT_ID == WOW_PROJECT_BURNING_CRUSADE_CLASSIC)
ns.isCataclysm = (WOW_PROJECT_ID == WOW_PROJECT_CATACLYSM_CLASSIC)
ns.isMists     = (WOW_PROJECT_ID == WOW_PROJECT_MISTS_CLASSIC)
ns.isClassic   = (WOW_PROJECT_ID == WOW_PROJECT_CLASSIC)
-- See Notes.md: forever-detection
local WOW_PROJECT_FOREVER = 18
ns.isForever   = (WOW_PROJECT_ID == WOW_PROJECT_FOREVER)
	or (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE and (select(4, GetBuildInfo()) or 0) < 100000)
ns.isRetail    = (WOW_PROJECT_ID == WOW_PROJECT_MAINLINE) or ns.isForever

-- See Notes.md: mists-classic-treated-as-retail
ns.isNotRetail = ns.isCrusade or ns.isCataclysm or ns.isClassic

-------------------------------------------------------------------------------
-- Runtime State
-------------------------------------------------------------------------------

ns.debug     = false
ns.reset     = false   -- true while uninstalling / restoring defaults
ns.AddonInit = false   -- true while the login apply sequence is running
ns.combat    = false
ns.externalSyncReady = false -- set once login enforcement has run; gates the external CVar sync

-- See Notes.md: uninstall-pending-flag
ns.uninstallPending = false

-- Cleared by the first LOADING_SCREEN_DISABLED once addons finish loading (Events.lua).
ns.loadingScreen  = true
ns.pendingEnforce = nil        -- in-flight EnforceGlobalSettings run; retried after loading screens
ns.pendingContentApply = nil   -- in-flight ApplyContentSettings run; its completion is adopted by the next run if cancelled
ns.pendingPresetAnnounce = nil -- content type whose "preset has been applied" message is awaiting apply completion
ns.determineRun = nil          -- token for the newest DeterminePreset chain; superseded/loading-screen chains bail out. Cleared once the chain hands off to the apply, so non-nil also means "still classifying"
ns.loginTransitionDone = false -- set by the first content transition after login (which stays silent)

-------------------------------------------------------------------------------
-- Timers (Seconds)
-------------------------------------------------------------------------------

ns.timerEventDelay           = 4     -- CVAR_UPDATE reaction delay
ns.timerGlobalSettingsLogin  = 5     -- apply global cvar map after login
ns.timerEnforceLogin         = 6     -- enforce saved settings + determine preset
ns.timerDeterminePresetDelay = 1     -- debounce inside DeterminePreset
ns.timerSettingsAppliedLogin = 13    -- login GPU check pacing (UI\ConsoleListener.lua)
ns.debounceInterval          = 2     -- zone change debounce

ns.zoneChangeTimer = nil
ns.applyTicker     = nil   -- staggered content settings apply (Apply.lua); cancelled on loading screens
ns.batchTicker     = nil   -- staggered global CVar batch (CVars.lua); cancelled on loading screens

-------------------------------------------------------------------------------
-- Event Frames (Created Here So Every Module Can Register Against Them)
-------------------------------------------------------------------------------

ns.EventFrame        = CreateFrame("Frame")
ns.ContentEventFrame = CreateFrame("Frame")

-------------------------------------------------------------------------------
-- Module Tables
-------------------------------------------------------------------------------

ns.CVars          = {}
ns.Registry       = {}
ns.Backup         = {}
ns.Apply          = {}
ns.Content        = {}
ns.Responsiveness = {}
ns.Adaptive       = {}
ns.UI             = {}
ns.Data           = {}