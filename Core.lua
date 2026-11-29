local addonName, ns = ...

ns.ADDON_NAME = addonName
ns.TITLE = "GB Tooltip Manager"

ns.DEFAULTS = {
	enabled = true,
	locked = true,
	anchor = {
		point = "BOTTOMRIGHT",
		relativePoint = "BOTTOMRIGHT",
		x = -100,
		y = 140,
	},
}

local function CopyDefaults(dst, src)
	if type(dst) ~= "table" then
		dst = {}
	end
	for key, value in pairs(src) do
		if type(value) == "table" then
			dst[key] = CopyDefaults(dst[key], value)
		elseif dst[key] == nil then
			dst[key] = value
		end
	end
	return dst
end

function ns.Print(msg)
	print("|cff33cc66" .. ns.TITLE .. ":|r " .. tostring(msg))
end

local function PrintSlashHelp()
	ns.Print("Commands:")
	print("  /gbtt - Open settings panel")
	print("  /gbtt lock - Lock and hide the tooltip anchor")
	print("  /gbtt unlock - Unlock and show the tooltip anchor")
	print("  /gbtt toggle - Toggle anchor lock state")
	print("  /gbtt reset - Reset anchor to the default position")
end

local function HandleSlashCommand(input)
	local command = (input or ""):match("^%s*(%S*)"):lower()

	if command == "" or command == "options" or command == "config" then
		if ns.OpenOptions then
			ns.OpenOptions()
		end
	elseif command == "lock" then
		ns.SetLocked(true)
		ns.Print("Tooltip anchor locked.")
	elseif command == "unlock" then
		ns.SetLocked(false)
		ns.Print("Tooltip anchor unlocked. Drag to move, or right-click to lock.")
	elseif command == "toggle" then
		local nowLocked = not ns.db.locked
		ns.SetLocked(nowLocked)
		ns.Print(nowLocked and "Tooltip anchor locked." or "Tooltip anchor unlocked.")
	elseif command == "reset" then
		ns.ResetAnchorPosition()
		ns.Print("Tooltip anchor position reset to default.")
	else
		PrintSlashHelp()
	end
end

local function RegisterSlashCommands()
	SLASH_GBTTM1 = "/gbtt"
	SLASH_GBTTM2 = "/gbtooltip"
	SlashCmdList["GBTTM"] = HandleSlashCommand
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:SetScript("OnEvent", function(self, event, loadedAddon)
	if event ~= "ADDON_LOADED" or loadedAddon ~= addonName then
		return
	end

	GBTooltipManagerDB = CopyDefaults(GBTooltipManagerDB, ns.DEFAULTS)
	ns.db = GBTooltipManagerDB

	if ns.InitAnchor then
		ns.InitAnchor()
	end
	if ns.InitOptions then
		ns.InitOptions()
	end

	RegisterSlashCommands()
	self:UnregisterEvent("ADDON_LOADED")
end)
