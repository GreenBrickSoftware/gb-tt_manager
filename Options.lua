local _, ns = ...

local PARENT_CATEGORY_NAME = "GreenBrickSoftware"
local controls = {}

local function SetCheckboxText(checkbox, text)
	local label = checkbox.Text or (checkbox:GetName() and _G[checkbox:GetName() .. "Text"])
	if label then
		label:SetText(text)
	end
end

function ns.RefreshOptions()
	if not ns.db then
		return
	end

	if controls.enableCheck then
		controls.enableCheck:SetChecked(ns.db.enabled)
	end
	if controls.lockCheck then
		controls.lockCheck:SetChecked(ns.db.locked)
	end
	if controls.toggleLockButton then
		controls.toggleLockButton:SetText(ns.db.locked and "Unlock Anchor" or "Lock Anchor")
	end
	if controls.positionText then
		controls.positionText:SetText("Saved Position: " .. ns.GetAnchorPositionSummary())
	end
end

function ns.OpenOptions()
	if InCombatLockdown and InCombatLockdown() then
		ns.Print("Cannot open settings while in combat.")
		return
	end

	if Settings and Settings.OpenToCategory and ns.settingsCategory then
		local categoryID = ns.settingsCategory.GetID and ns.settingsCategory:GetID() or ns.settingsCategory.ID
		if categoryID then
			Settings.OpenToCategory(categoryID)
			return
		end
	end

	if InterfaceOptionsFrame_OpenToCategory and ns.optionsPanel then
		InterfaceOptionsFrame_OpenToCategory(ns.optionsPanel)
		InterfaceOptionsFrame_OpenToCategory(ns.optionsPanel)
	end
end

local function BuildOptionsPanel()
	local panel = CreateFrame("Frame", "GBTooltipManagerOptionsPanel", UIParent)
	panel.name = ns.TITLE

	local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetText(ns.TITLE)

	local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
	subtitle:SetText("Anchor the default WoW tooltip to a fixed, draggable position on screen.")

	local enableCheck = CreateFrame("CheckButton", "GBTooltipManagerEnableCheck", panel, "UICheckButtonTemplate")
	enableCheck:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", -2, -16)
	SetCheckboxText(enableCheck, "Enable custom tooltip anchor")
	enableCheck:SetScript("OnClick", function(self)
		ns.SetEnabled(self:GetChecked())
	end)
	controls.enableCheck = enableCheck

	local lockCheck = CreateFrame("CheckButton", "GBTooltipManagerLockCheck", panel, "UICheckButtonTemplate")
	lockCheck:SetPoint("TOPLEFT", enableCheck, "BOTTOMLEFT", 0, -8)
	SetCheckboxText(lockCheck, "Lock tooltip anchor")
	lockCheck:SetScript("OnClick", function(self)
		ns.SetLocked(self:GetChecked())
	end)
	controls.lockCheck = lockCheck

	local lockHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	lockHint:SetPoint("TOPLEFT", lockCheck, "BOTTOMLEFT", 26, -2)
	lockHint:SetText("Uncheck to show the draggable anchor frame. Right-click the anchor to lock it again.")

	local toggleLockButton = CreateFrame("Button", "GBTooltipManagerToggleLockButton", panel, "UIPanelButtonTemplate")
	toggleLockButton:SetSize(140, 24)
	toggleLockButton:SetPoint("TOPLEFT", lockHint, "BOTTOMLEFT", -24, -16)
	toggleLockButton:SetText("Unlock Anchor")
	toggleLockButton:SetScript("OnClick", function()
		ns.SetLocked(not ns.db.locked)
	end)
	controls.toggleLockButton = toggleLockButton

	local resetButton = CreateFrame("Button", "GBTooltipManagerResetButton", panel, "UIPanelButtonTemplate")
	resetButton:SetSize(150, 24)
	resetButton:SetPoint("LEFT", toggleLockButton, "RIGHT", 12, 0)
	resetButton:SetText("Reset Position")
	resetButton:SetScript("OnClick", function()
		ns.ResetAnchorPosition()
		ns.Print("Tooltip anchor position reset to default.")
	end)

	local positionText = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	positionText:SetPoint("TOPLEFT", toggleLockButton, "BOTTOMLEFT", 2, -16)
	controls.positionText = positionText

	local slashHint = panel:CreateFontString(nil, "ARTWORK", "GameFontDisableSmall")
	slashHint:SetPoint("TOPLEFT", positionText, "BOTTOMLEFT", 0, -14)
	slashHint:SetText("Slash commands: /gbtt, /gbtt lock, /gbtt unlock, /gbtt toggle, /gbtt reset")

	panel:SetScript("OnShow", function()
		ns.RefreshOptions()
	end)
	panel.refresh = ns.RefreshOptions

	return panel
end

local function BuildParentPanel()
	local parentFrame = CreateFrame("Frame", "GBAddonSettingsParentPanel", UIParent)
	parentFrame.name = PARENT_CATEGORY_NAME

	local title = parentFrame:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 16, -16)
	title:SetText(PARENT_CATEGORY_NAME)

	local subtitle = parentFrame:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
	subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
	subtitle:SetText("Suite of lightweight World of Warcraft addons")

	return parentFrame
end

local function GetOrCreateModernParentCategory()
	_G.GBAddonSettings = _G.GBAddonSettings or {}
	local registry = _G.GBAddonSettings

	if not registry.parentCategory then
		local parentFrame = registry.parentFrame or BuildParentPanel()
		local parentCategory = Settings.RegisterCanvasLayoutCategory(parentFrame, PARENT_CATEGORY_NAME)
		Settings.RegisterAddOnCategory(parentCategory)
		registry.parentFrame = parentFrame
		registry.parentCategory = parentCategory
	end

	return registry.parentCategory
end

local function EnsureLegacyParentCategory()
	_G.GBAddonSettings = _G.GBAddonSettings or {}
	local registry = _G.GBAddonSettings

	if not registry.legacyParentFrame then
		local parentFrame = BuildParentPanel()
		InterfaceOptions_AddCategory(parentFrame)
		registry.legacyParentFrame = parentFrame
	end

	return registry.legacyParentFrame
end

function ns.InitOptions()
	local panel = BuildOptionsPanel()
	ns.optionsPanel = panel

	if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
		if Settings.RegisterCanvasLayoutSubcategory then
			local parentCategory = GetOrCreateModernParentCategory()
			local subCategory = Settings.RegisterCanvasLayoutSubcategory(parentCategory, panel, panel.name)
			Settings.RegisterAddOnCategory(subCategory)
			ns.settingsCategory = subCategory
		else
			local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
			Settings.RegisterAddOnCategory(category)
			ns.settingsCategory = category
		end
	elseif InterfaceOptions_AddCategory then
		EnsureLegacyParentCategory()
		panel.parent = PARENT_CATEGORY_NAME
		InterfaceOptions_AddCategory(panel)
	end

	ns.RefreshOptions()
end
