local ADDON, ns = ...

-------------------------------------------------------------------------------
-- Console Listener
--   Parses GxListGPUs / GxCurrentGPU output and warns when the game is
--   running on an integrated GPU while a discrete GPU is available.
-------------------------------------------------------------------------------

local listenerFrame = CreateFrame("Frame", "POTATOEOPT_ConsoleListenerFrame")
listenerFrame:RegisterEvent("CONSOLE_MESSAGE")

local gpuList = {}
local currentGPU = nil

local function ResetGpuData()
	gpuList = {}
	currentGPU = nil
end

listenerFrame:SetScript("OnEvent", function(self, event, msg)
	if not msg then return end

	local gpuNameDiscrete = msg:match("^(.-)%s%[Discrete%]$")
	local gpuNameIntegrated = msg:match("^(.-)%s%[Integrated%]$")
	local currentGpuName = msg:match("^(.-)%s%d+%.?%d*GB")

	if gpuNameDiscrete then
		table.insert(gpuList, { name = gpuNameDiscrete, type = "Discrete" })
	elseif gpuNameIntegrated then
		table.insert(gpuList, { name = gpuNameIntegrated, type = "Integrated" })
	elseif currentGpuName then
		currentGPU = currentGpuName
	end
end)

local function CheckGPU()
	if ns.reset then return end
	if not POTATOEOPT_SETTINGS or POTATOEOPT_SETTINGS.reloaded ~= false then return end

	ResetGpuData()

	ConsoleExec("GxListGPUs")
	C_Timer.After(1, function()
		ConsoleExec("GxCurrentGPU")
	end)

	C_Timer.After(2, function()
		local hasDiscrete, hasIntegrated = false, false
		for _, gpu in ipairs(gpuList) do
			if gpu.type == "Discrete" then hasDiscrete = true end
			if gpu.type == "Integrated" then hasIntegrated = true end
		end

		if hasDiscrete and hasIntegrated and currentGPU then
			for _, gpu in ipairs(gpuList) do
				if gpu.name == currentGPU and gpu.type == "Integrated" then
					ns:Print(ns.r .. "You're currently using the integrated GPU. It's recommended to switch to your discrete GPU for better performance.")
					break
				end
			end
		end
	end)
end

C_Timer.After(ns.timerSettingsAppliedLogin + 4.5, CheckGPU)
