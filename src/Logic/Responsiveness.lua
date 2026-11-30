local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Responsiveness (Combat Settings > Responsiveness; Retail Only) — See Notes.md: responsiveness-overview
-------------------------------------------------------------------------------

if ns.isNotRetail then return end

local CVars = ns.CVars
local Responsiveness = ns.Responsiveness

local GCD_SPELL_ID = 61304
local UPDATE_THROTTLE = 0.5   -- seconds between event-driven updates
local WRITE_THRESHOLD = 4.9   -- ms of drift required before rewriting the CVar

local lastUpdate = 0

local IsSecret = (type(issecretvalue) == "function") and issecretvalue or function() return false end

-- See Notes.md: specialization-info-shim
local GetSpecialization = (C_SpecializationInfo and C_SpecializationInfo.GetSpecialization) or GetSpecialization
local GetSpecializationInfo = (C_SpecializationInfo and C_SpecializationInfo.GetSpecializationInfo) or GetSpecializationInfo

-- Druid shapeshift forms whose cooldown update triggers a recalculation (Feral/Guardian GCD).
local druidFormSpellIDs = {
	[5487]   = true, -- Bear Form
	[768]    = true, -- Cat Form
	[783]    = true, -- Travel Form
	[1066]   = true, -- Aquatic Form
	[33943]  = true, -- Flight Form
	[40120]  = true, -- Swift Flight Form
	[24858]  = true, -- Moonkin Form
	[114282] = true, -- Treant Form
}

-- Haste from Bloodlust-style effects, stripped/re-added around secret-haste estimates.
local heroismHaste = {
	[2825]   = 30, -- Bloodlust (Shaman, Horde)
	[32182]  = 30, -- Heroism (Shaman, Alliance)
	[80353]  = 30, -- Time Warp (Mage)
	[390386] = 30, -- Fury of the Aspects (Evoker)
	[264667] = 30, -- Primal Rage (Hunter)
	[90355]  = 30, -- Ancient Hysteria (Core Hound Pet)
	[160452] = 30, -- Netherwinds (Nether Ray Pet)
}

local function IsEnabled()
	return POTATOEOPT_SETTINGS and POTATOEOPT_SETTINGS.Combat_AutomaticallyReduceInputLag == true
end

local function GetOffset()
	return tonumber(POTATOEOPT_SETTINGS and POTATOEOPT_SETTINGS.Combat_AutomaticallyReduceInputLagOffset) or 0
end

-------------------------------------------------------------------------------
-- Haste
-------------------------------------------------------------------------------

function Responsiveness:GetHeroismHasteFraction()
	local best = 0
	for spellID, pct in pairs(heroismHaste) do
		local ok, aura = pcall(C_UnitAuras.GetPlayerAuraBySpellID, spellID)
		if ok and type(aura) == "table" and pct > best then
			best = pct
		end
	end
	return best / 100
end

function Responsiveness:StripHeroism(haste)
	local frac = self:GetHeroismHasteFraction()
	if frac > 0 then
		return ((100 + haste) / 100) / (1 + frac) * 100 - 100
	end
	return haste
end

function Responsiveness:CacheBaseHaste()
	local haste = GetHaste()
	if IsSecret(haste) then return end
	self.cachedBaseHaste = self:StripHeroism(haste)
end

-- Estimates from the cached base haste when the live value is secret.
function Responsiveness:GetUsableHaste()
	local haste = GetHaste()
	if not IsSecret(haste) then
		self.cachedBaseHaste = self:StripHeroism(haste)
		return haste
	end
	local base = self.cachedBaseHaste or 0
	local heroismFrac = self:GetHeroismHasteFraction()
	return ((100 + base) / 100) * (1 + heroismFrac) * 100 - 100
end

-------------------------------------------------------------------------------
-- GCD
-------------------------------------------------------------------------------

function Responsiveness:ReadGCDDuration()
	local cd = C_Spell.GetSpellCooldown(GCD_SPELL_ID)
	local duration = cd and cd.duration
	if IsSecret(duration) then return nil end
	if type(duration) ~= "number" then return nil end
	return duration
end

-- Fallback when the GCD isn't running: derives it from class/spec/shapeshift form.
local function GetBaseGCD()
	local _, class = UnitClass("player")
	local spec = GetSpecialization and GetSpecialization()
	local specID = spec and GetSpecializationInfo and GetSpecializationInfo(spec)

	if class == "DRUID" then
		local formID = GetShapeshiftFormID and GetShapeshiftFormID()
		if (specID == 103 and formID == 3) or (specID == 104 and formID == 1) then
			return 1.0
		end
	elseif class == "ROGUE" or class == "DEMONHUNTER" or class == "WARRIOR" or class == "DEATHKNIGHT" or class == "EVOKER" then
		return 1.0
	elseif class == "MONK" and (specID == 268 or specID == 269) then
		return 1.0
	end

	return 1.5
end

-------------------------------------------------------------------------------
-- Spell Queue Window
-------------------------------------------------------------------------------

function Responsiveness:UpdateSpellQueueWindow(force)
	local now = GetTime()
	if not force and now - lastUpdate < UPDATE_THROTTLE then return end
	lastUpdate = now

	-- Read every update (even with a live GCD) so the base haste cache stays fresh.
	local haste = self:GetUsableHaste()
	local _, _, _, lagWorld = GetNetStats()

	-- The live GCD is already haste-adjusted; only the class/spec fallback needs it applied.
	local adjustedGCD = self:ReadGCDDuration()
	if not adjustedGCD or adjustedGCD <= 0 then
		adjustedGCD = GetBaseGCD() / ((100 + haste) / 100)
	end

	local adjustedGCD_ms = adjustedGCD * 1000
	local value = ns:Round(math.max(adjustedGCD_ms * 0.1 + lagWorld, 50) + GetOffset(), 2)
	local currentValue = CVars:GetNumber("SpellQueueWindow", 0)

	if force or math.abs(value - currentValue) > WRITE_THRESHOLD then
		CVars:Set("SpellQueueWindow", value)
	end
end

function Responsiveness:RestoreSpellQueueWindow()
	local GetDefault = C_CVar.GetCVarDefault or GetCVarDefault
	CVars:Set("SpellQueueWindow", GetDefault("SpellQueueWindow"))
end

-------------------------------------------------------------------------------
-- Single Buffering
--   The game hardcodes GxMaxFrameLatency back to 2 at every login and the
--   value only takes effect after a graphics engine restart, so this has to
--   be re-run each session.
-------------------------------------------------------------------------------

function Responsiveness:EnableSingleBuffering()
	-- See Notes.md: heavy-graphics-combat-guard
	if ns:InCombat() then
		ns:Print("Single buffering restarts the graphics engine, so it can't be enabled during combat. Try again once you're out of combat.")
		return false
	end
	CVars:Set("GxMaxFrameLatency", 1, true)
	C_Timer.After(1, function()
		-- Combat can start inside the one-second delay; the restart is the expensive half.
		if ns:InCombat() then
			ns:Print("Combat started before the graphics engine could restart. Run /popt sbuf again once you're out of combat.")
			return
		end
		ConsoleExec("gxRestart")
	end)
	return true
end

-------------------------------------------------------------------------------
-- Special Handlers (Referenced by `special` in the Data Definitions)
-------------------------------------------------------------------------------

ns.Apply.SpecialHandlers.ReduceInputLag = function(entry, value)
	if value == true then
		Responsiveness:UpdateSpellQueueWindow(true)
	else
		Responsiveness:RestoreSpellQueueWindow()
	end
end

ns.Apply.SpecialHandlers.ReduceInputLagOffset = function(entry, value)
	if IsEnabled() then
		Responsiveness:UpdateSpellQueueWindow(true)
	end
end

-------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------

local frame = CreateFrame("Frame")
frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
frame:RegisterUnitEvent("UNIT_SPELL_HASTE", "player")
frame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_UPDATE", "player")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")
frame:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")

frame:SetScript("OnEvent", function(self, event, ...)
	if not POTATOEOPT_SETTINGS then return end

	if event == "SPELL_UPDATE_COOLDOWN" then
		local spellID = ...
		if IsEnabled() and druidFormSpellIDs[spellID] then
			Responsiveness:UpdateSpellQueueWindow()
		end

	elseif event == "UNIT_SPELL_HASTE" then
		if IsEnabled() then
			Responsiveness:UpdateSpellQueueWindow()
		end

	elseif event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
		if IsEnabled() then
			Responsiveness:UpdateSpellQueueWindow(true)
		end

	elseif event == "PLAYER_ENTERING_WORLD" then
		if IsEnabled() then
			C_Timer.After(10, function()
				if IsEnabled() then
					Responsiveness:UpdateSpellQueueWindow(true)
				end
			end)
		end

	elseif event == "PLAYER_REGEN_ENABLED" then
		Responsiveness:CacheBaseHaste()
		if IsEnabled() then
			Responsiveness:UpdateSpellQueueWindow(true)
		end

	elseif event == "PLAYER_EQUIPMENT_CHANGED" then
		C_Timer.After(1, function()
			Responsiveness:CacheBaseHaste()
		end)
	end
end)
