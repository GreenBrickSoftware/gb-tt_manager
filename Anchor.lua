local _, ns = ...

local VALID_POINTS = {
	TOPLEFT = true,
	TOP = true,
	TOPRIGHT = true,
	LEFT = true,
	CENTER = true,
	RIGHT = true,
	BOTTOMLEFT = true,
	BOTTOM = true,
	BOTTOMRIGHT = true,
}

local function Round(num)
	return math.floor(num + 0.5)
end

local function SanitizeAnchorPosition(pos)
	local defaults = ns.DEFAULTS.anchor
	if type(pos) ~= "table" then
		pos = {}
	end

	if not VALID_POINTS[pos.point] then
		pos.point = defaults.point
	end
	if not VALID_POINTS[pos.relativePoint] then
		pos.relativePoint = defaults.relativePoint
	end
	if type(pos.x) ~= "number" then
		pos.x = defaults.x
	end
	if type(pos.y) ~= "number" then
		pos.y = defaults.y
	end

	return pos
end

local function ResolveTooltipPoint(anchorFrame)
	local cx, cy = anchorFrame:GetCenter()
	local width = UIParent:GetWidth()
	local height = UIParent:GetHeight()
	if cx and cy and width and height and width > 0 and height > 0 then
		local horiz = (cx < width * 0.5) and "LEFT" or "RIGHT"
		local vert = (cy < height * 0.5) and "BOTTOM" or "TOP"
		return vert .. horiz
	end

	local savedPoint = ns.db and ns.db.anchor and ns.db.anchor.point
	if savedPoint == "TOPLEFT" or savedPoint == "TOPRIGHT" or savedPoint == "BOTTOMLEFT" or savedPoint == "BOTTOMRIGHT" then
		return savedPoint
	end
	return "BOTTOMRIGHT"
end

local function ApplyAnchorPosition()
	if not ns.anchorFrame or not ns.db then
		return
	end

	local pos = SanitizeAnchorPosition(ns.db.anchor)
	ns.db.anchor = pos

	ns.anchorFrame:ClearAllPoints()
	ns.anchorFrame:SetPoint(pos.point, UIParent, pos.relativePoint, pos.x, pos.y)
end

local function SaveAnchorPosition(anchorFrame)
	local point, _, relativePoint, x, y = anchorFrame:GetPoint(1)
	if not point then
		return
	end

	ns.db.anchor.point = VALID_POINTS[point] and point or ns.DEFAULTS.anchor.point
	ns.db.anchor.relativePoint = VALID_POINTS[relativePoint] and relativePoint or ns.db.anchor.point
	ns.db.anchor.x = Round(x or 0)
	ns.db.anchor.y = Round(y or 0)

	if ns.RefreshOptions then
		ns.RefreshOptions()
	end
end

local function CreateAnchorFrame()
	local template = BackdropTemplateMixin and "BackdropTemplate" or nil
	local anchor = CreateFrame("Frame", "GBTooltipManagerAnchor", UIParent, template)
	anchor:SetSize(180, 44)
	anchor:SetFrameStrata("DIALOG")
	anchor:SetClampedToScreen(true)
	anchor:SetMovable(true)
	anchor:EnableMouse(true)
	anchor:RegisterForDrag("LeftButton")
	if anchor.SetDontSavePosition then
		anchor:SetDontSavePosition(true)
	end

	if anchor.SetBackdrop then
		anchor:SetBackdrop({
			bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
			tile = true,
			tileSize = 16,
			edgeSize = 12,
			insets = { left = 3, right = 3, top = 3, bottom = 3 },
		})
		anchor:SetBackdropColor(0.08, 0.14, 0.10, 0.88)
		anchor:SetBackdropBorderColor(0.20, 0.80, 0.40, 0.95)
	else
		local bg = anchor:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(0.08, 0.14, 0.10, 0.88)
	end

	local label = anchor:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	label:SetPoint("TOP", anchor, "TOP", 0, -8)
	label:SetText("Tooltip Anchor")

	local hint = anchor:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	hint:SetPoint("BOTTOM", anchor, "BOTTOM", 0, 8)
	hint:SetText("Drag to move | Right-click to lock")
	hint:SetTextColor(0.75, 0.75, 0.75)

	anchor:SetScript("OnDragStart", function(self)
		if ns.db and not ns.db.locked then
			if GameTooltip and not GameTooltip:IsForbidden() then
				GameTooltip:Hide()
			end
			self:StartMoving()
		end
	end)

	anchor:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		self:SetUserPlaced(false)
		SaveAnchorPosition(self)
	end)

	anchor:SetScript("OnMouseUp", function(_, button)
		if button == "RightButton" and ns.db and not ns.db.locked then
			ns.SetLocked(true)
			ns.Print("Tooltip anchor locked.")
		end
	end)

	anchor:SetScript("OnEnter", function(self)
		if not ns.db or not GameTooltip or GameTooltip:IsForbidden() then
			return
		end
		GameTooltip_SetDefaultAnchor(GameTooltip, self)
		GameTooltip:SetText(ns.TITLE, 0.2, 0.8, 0.4)
		if ns.db.enabled then
			GameTooltip:AddLine("Default tooltips will anchor here.", 1, 1, 1, true)
		else
			GameTooltip:AddLine("Custom tooltip anchor is currently disabled.", 1, 0.6, 0.2, true)
		end
		GameTooltip:AddLine("Left-drag to move. Right-click to lock.", 0.7, 0.7, 0.7, true)
		GameTooltip:Show()
	end)

	anchor:SetScript("OnLeave", function()
		if GameTooltip and not GameTooltip:IsForbidden() then
			GameTooltip:Hide()
		end
	end)

	return anchor
end

function ns.SetEnabled(enabled)
	if not ns.db then
		return
	end
	ns.db.enabled = enabled and true or false
	if ns.RefreshOptions then
		ns.RefreshOptions()
	end
end

function ns.SetLocked(locked)
	if not ns.db then
		return
	end
	ns.db.locked = locked and true or false
	if ns.anchorFrame then
		if ns.db.locked then
			ns.anchorFrame:Hide()
		else
			ns.anchorFrame:Show()
		end
	end
	if ns.RefreshOptions then
		ns.RefreshOptions()
	end
end

function ns.ResetAnchorPosition()
	if not ns.db then
		return
	end
	local defaults = ns.DEFAULTS.anchor
	ns.db.anchor.point = defaults.point
	ns.db.anchor.relativePoint = defaults.relativePoint
	ns.db.anchor.x = defaults.x
	ns.db.anchor.y = defaults.y

	ApplyAnchorPosition()
	if ns.RefreshOptions then
		ns.RefreshOptions()
	end
end

function ns.GetAnchorPositionSummary()
	if not ns.db or not ns.db.anchor then
		return "Unavailable"
	end
	local pos = SanitizeAnchorPosition(ns.db.anchor)
	return string.format("%s (%d, %d)", pos.point, pos.x, pos.y)
end

local function OnSetDefaultAnchor(tooltip)
	if not ns.db or not ns.db.enabled or not ns.anchorFrame then
		return
	end
	if not tooltip or tooltip ~= GameTooltip or tooltip:IsForbidden() then
		return
	end

	local point = ResolveTooltipPoint(ns.anchorFrame)
	tooltip:ClearAllPoints()
	tooltip:SetPoint(point, ns.anchorFrame, point, 0, 0)
end

function ns.InitAnchor()
	ns.anchorFrame = CreateAnchorFrame()
	ApplyAnchorPosition()
	ns.SetLocked(ns.db.locked)

	hooksecurefunc("GameTooltip_SetDefaultAnchor", OnSetDefaultAnchor)
end
