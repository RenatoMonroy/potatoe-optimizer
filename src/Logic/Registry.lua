local ADDON, ns = ...

local Registry = ns.Registry

-------------------------------------------------------------------------------
-- Setting Registry — See Notes.md: registry-overview
-------------------------------------------------------------------------------

Registry.entries  = {}   -- [key] = entry
Registry.ordered  = {}   -- entries in creation order
Registry.settings = {}   -- [key] = Blizzard setting object (for programmatic SetValue)

function Registry:Add(entry)
	if Registry.entries[entry.key] then
		return Registry.entries[entry.key]
	end
	Registry.entries[entry.key] = entry
	table.insert(Registry.ordered, entry)
	return entry
end

function Registry:Get(key)
	return Registry.entries[key]
end

function Registry:BindSetting(key, setting)
	Registry.settings[key] = setting
end

-------------------------------------------------------------------------------
-- Seeding — See Notes.md: registry-seeding
-------------------------------------------------------------------------------

function Registry:SeedValue(entry)
	if POTATOEOPT_SETTINGS[entry.key] ~= nil then return end
	POTATOEOPT_SETTINGS[entry.key] = entry.default
end

-------------------------------------------------------------------------------
-- Lookups Used by the Apply Engine
-------------------------------------------------------------------------------

-- All global-scope entries with a CVar (login enforcement set).
function Registry:GetGlobalCVarEntries()
	local list = {}
	for _, entry in ipairs(Registry.ordered) do
		if entry.scope == "global" and entry.cvar then
			list[#list + 1] = entry
		end
	end
	return list
end

-- All entries belonging to one content type.
function Registry:GetContentEntries(contentVar)
	local list = {}
	for _, entry in ipairs(Registry.ordered) do
		if entry.scope == "content" and entry.contentVar == contentVar then
			list[#list + 1] = entry
		end
	end
	return list
end

-- The active content type's entry wins over a global one. Used by CVAR_UPDATE reapply.
function Registry:FindActiveEntryForCVar(cvar)
	local activeType = POTATOEOPT_SETTINGS and POTATOEOPT_SETTINGS.lastAppliedContentType

	if activeType then
		local key = activeType .. "_" .. cvar
		local entry = Registry.entries[key]
		if entry then return entry end
	end

	for _, entry in ipairs(Registry.ordered) do
		if entry.scope == "global" and entry.cvar == cvar then
			return entry
		end
	end

	return nil
end

-- Programmatically sets a widget's value through the normal proxy-setting path.
function Registry:SetWidgetValue(key, value)
	local setting = Registry.settings[key]
	if setting then
		setting:SetValue(value)
		return true
	end
	-- No widget (e.g. filtered out on this client); update storage only.
	if Registry.entries[key] then
		POTATOEOPT_SETTINGS[key] = value
	end
	return false
end
