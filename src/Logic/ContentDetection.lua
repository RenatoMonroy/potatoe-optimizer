local ADDON, ns = ...

local Content = ns.Content
local Apply = ns.Apply

-------------------------------------------------------------------------------
-- Content Detection
--   Determines the active content type (World, City, Dungeon, ...), applies
--   its graphics preset and per-type settings, and reacts to zone changes.
-------------------------------------------------------------------------------

local function TransitionToContent(contentVar, caller, onComplete)
	-- See Notes.md: transition-classification-done
	ns.determineRun = nil

	local changed = POTATOEOPT_SETTINGS.lastAppliedContentType ~= contentVar
	local firstSinceLoad = not ns.loginTransitionDone
	if changed then
		POTATOEOPT_SETTINGS.lastAppliedContentType = contentVar
		-- See Notes.md: transition-announce-timing
		if not ns.AddonInit or ns.loginTransitionDone then
			ns.pendingPresetAnnounce = contentVar
		end
	end
	ns.loginTransitionDone = true

	-- See Notes.md: transition-force-reapply
	Apply:ApplyPreset(POTATOEOPT_SETTINGS["GraphicsPresets_" .. contentVar], changed or firstSinceLoad)
	Apply:ApplyNeighborhoodPreloadStreaming(contentVar)
	Apply:ApplyContentSettings(contentVar, onComplete)
end

function Content:DeterminePreset(event, applyRegardless, caller, onComplete)
	if event == "PLAYER_LOGIN" then
		POTATOEOPT_SETTINGS.loggedOut = nil
	end

	-- See Notes.md: determine-preset-pending-completion
	if onComplete then
		ns.pendingContentApply = { onComplete = onComplete }
	end

	-- See Notes.md: determine-preset-newest-wins
	local run = {}
	ns.determineRun = run

	C_Timer.After(ns.timerDeterminePresetDelay, function()
		if ns.reset or ns.determineRun ~= run then return end

		if ns.zoneChangeTimer then
			ns.zoneChangeTimer:Cancel()
			ns.zoneChangeTimer = nil
		end

		-- Delve check
		local isDelve = false
		if C_PartyInfo and C_PartyInfo.IsDelveInProgress then
			isDelve = C_PartyInfo.IsDelveInProgress()
		end

		-- Mythic dungeon check
		local difficultyID = GetDungeonDifficultyID and GetDungeonDifficultyID() or 0

		local inInstance, instanceType = IsInInstance()

		if inInstance then
			if instanceType == "scenario" and not isDelve then
				ns:DefragGPU()
				TransitionToContent("Scenario", caller, onComplete)

			elseif instanceType == "scenario" and isDelve then
				ns:DefragGPU()
				TransitionToContent("Delve", caller, onComplete)

			elseif instanceType == "neighborhood" or instanceType == "interior" then
				ns:DefragGPU()
				TransitionToContent("Neighborhood", caller, onComplete)

			elseif instanceType == "raid" then
				local numPlayers = GetNumGroupMembers()
				ns:DefragGPU()
				if numPlayers > 19 then
					TransitionToContent("LargeRaid", caller, onComplete)
				elseif numPlayers > 2 then
					TransitionToContent("SmallRaid", caller, onComplete)
				else
					TransitionToContent("World", caller, onComplete)
				end

			elseif instanceType == "party" and difficultyID ~= 23 then
				ns:DefragGPU()
				TransitionToContent("Dungeon", caller, onComplete)

			elseif instanceType == "party" and difficultyID == 23 then
				ns:DefragGPU()
				TransitionToContent("MythicDungeon", caller, onComplete)

			elseif instanceType == "arena" then
				ns:DefragGPU()
				TransitionToContent("Arena", caller, onComplete)

			elseif instanceType == "pvp" then
				ns:DefragGPU()
				local instanceMapID = select(8, GetInstanceInfo())
				if ns.epicBattlegrounds[instanceMapID] then
					TransitionToContent("EpicBattleground", caller, onComplete)
				else
					TransitionToContent("Battleground", caller, onComplete)
				end

			else
				-- Unhandled instance type: nothing to apply, but the completion chain must not stall.
				ns.determineRun = nil
				local pendingComplete = onComplete or (ns.pendingContentApply and ns.pendingContentApply.onComplete)
				ns.pendingContentApply = nil
				if pendingComplete then pendingComplete() end
			end

		else
			C_Timer.After(1, function()
				if ns.reset or ns.determineRun ~= run then return end
				local mapID = C_Map.GetBestMapForUnit("player")
				if ns.cityMaps[mapID] then
					TransitionToContent("City", caller, onComplete)
				else
					TransitionToContent("World", caller, onComplete)
				end
			end)
		end
	end)
end

-------------------------------------------------------------------------------
-- Zone Change Handling
-------------------------------------------------------------------------------

function Content:ZoneChanged(event)
	if ns.zoneChangeTimer then
		ns.zoneChangeTimer:Cancel()
	end
	ns.zoneChangeTimer = C_Timer.NewTimer(ns.debounceInterval, function()
		ns.zoneChangeTimer = nil
		if not POTATOEOPT_SETTINGS.loggedOut then
			Content:DeterminePreset(event)
		end
	end)
end

-------------------------------------------------------------------------------
-- Lower View Distance in Enclosed Spaces (When the Option Is Enabled)
-- See Notes.md: enclosed-space-mount-probe-overview
-------------------------------------------------------------------------------

local MOUNT_TYPE_GROUND = 230

-- See Notes.md: can-probe-mount-restrictions
function Content:CanProbeMountRestrictions()
	return C_MountJournal ~= nil
		and C_MountJournal.GetMountIDs ~= nil
		and C_MountJournal.GetMountInfoByID ~= nil
		and C_MountJournal.GetMountInfoExtraByID ~= nil
		and C_MountJournal.GetMountUsabilityByID ~= nil
end

-- A collected, always-available ground mount used as a probe; cached after first lookup.
local probeMountID

local function GetProbeMountID()
	if probeMountID then return probeMountID end
	if not (C_MountJournal and C_MountJournal.GetMountIDs
		and C_MountJournal.GetMountInfoByID and C_MountJournal.GetMountInfoExtraByID) then
		return nil
	end

	for _, mountID in ipairs(C_MountJournal.GetMountIDs()) do
		local _, _, _, _, _, _, _, isFactionSpecific, _, shouldHideOnChar, isCollected =
			C_MountJournal.GetMountInfoByID(mountID)
		if isCollected and not shouldHideOnChar and not isFactionSpecific then
			local mountTypeID = select(5, C_MountJournal.GetMountInfoExtraByID(mountID))
			if mountTypeID == MOUNT_TYPE_GROUND then
				probeMountID = mountID
				return mountID
			end
		end
	end
end

-- See Notes.md: mounting-blocked-unknown-is-false
local function MountingBlocked()
	if not C_MountJournal then return false end
	if IsMounted() or UnitOnTaxi("player") or UnitIsDeadOrGhost("player") then return false end

	local mountID = GetProbeMountID()
	if not mountID then return false end

	if C_MountJournal.GetMountUsabilityByID then
		local ok, isUsable = pcall(C_MountJournal.GetMountUsabilityByID, mountID, true)
		if ok then return not isUsable end
	end

	-- See Notes.md: can-probe-mount-restrictions
	local isUsable = select(5, C_MountJournal.GetMountInfoByID(mountID))
	return isUsable == false
end

local function InEnclosedSpace()
	-- Indoors is enclosed anywhere, instance or not.
	if IsIndoors() then return true end

	-- See Notes.md: enclosed-space-per-content-type
	local activeType = POTATOEOPT_SETTINGS.lastAppliedContentType
	if not activeType or not POTATOEOPT_SETTINGS[activeType .. "_LowerViewDistanceMountCheck"] then
		return false
	end

	return MountingBlocked()
end

-- See Notes.md: preset-transition-in-flight
local function PresetTransitionInFlight()
	return ns.loadingScreen
		or ns.zoneChangeTimer ~= nil
		or ns.determineRun ~= nil
		or ns.pendingContentApply ~= nil
		or ns.applyTicker ~= nil
end

-- See Notes.md: update-view-distance-stateless
function Content:UpdateViewDistance()
	if not POTATOEOPT_SETTINGS.Global_LowerViewDistance then return end

	-- See Notes.md: dont-race-the-preset
	if PresetTransitionInFlight() then
		ns.viewDistanceRecheck = true
		return
	end

	-- See Notes.md: view-distance-combat-lockdown
	if InCombatLockdown() then
		ns.viewDistanceRecheck = true
		return
	end
	ns.viewDistanceRecheck = nil

	local farclip, horizonClip, horizonStart
	if InEnclosedSpace() then
		local vd = ns.Data.presetViewDistances[1]
		farclip, horizonClip, horizonStart = vd.farclip, vd.horizonClip, vd.horizonStart

		-- See Notes.md: non-retail-enclosed-view-distance-bump
		if not ns.isRetail then
			farclip = farclip + 200
			horizonClip = horizonClip + 200
			horizonStart = horizonStart + 200
		end
	else
		farclip, horizonClip, horizonStart = Apply:GetActiveViewDistances(POTATOEOPT_SETTINGS.lastAppliedContentType, POTATOEOPT_SETTINGS.preset)
		-- No preset in force yet (mid-transition): the follow-up apply re-checks.
		if not horizonClip then return end
	end

	ns.CVars:Set("farclip", farclip)
	ns.CVars:Set("horizonClip", horizonClip)
	ns.CVars:Set("horizonStart", horizonStart)
end

-------------------------------------------------------------------------------
-- Events
-------------------------------------------------------------------------------

ns.ContentEventFrame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
ns.ContentEventFrame:RegisterEvent("PLAYER_UPDATE_RESTING")
ns.ContentEventFrame:RegisterEvent("ZONE_CHANGED_INDOORS")
ns.ContentEventFrame:RegisterEvent("ZONE_CHANGED")
ns.ContentEventFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
ns.ContentEventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")

ns.ContentEventFrame:SetScript("OnEvent", function(self, event, ...)
	if not POTATOEOPT_SETTINGS then return end

	if event == "ZONE_CHANGED_NEW_AREA" or event == "PLAYER_UPDATE_RESTING" then
		Content:ZoneChanged(event)
	elseif event == "ZONE_CHANGED_INDOORS" or event == "ZONE_CHANGED" then
		Content:UpdateViewDistance()
	elseif event == "PLAYER_REGEN_ENABLED" then
		if ns.viewDistanceRecheck then
			Content:UpdateViewDistance()
		end
	elseif event == "PLAYER_ENTERING_WORLD" then
		-- See Notes.md: player-entering-world-view-distance-recheck
		C_Timer.After(3, function()
			if ns.reset or ns.loadingScreen then return end
			Content:UpdateViewDistance()
		end)
	end
end)
