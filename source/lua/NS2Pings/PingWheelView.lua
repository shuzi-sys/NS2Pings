-- NS2Pings ping wheel view: GUI items, layout, selection highlight, debug
-- zones and target marker. Methods attach to GUIPingWheel after its class exists.

Script.Load("lua/NS2Pings/PingUtil.lua")
Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")

PingWheelView = PingWheelView or {}

local kTag = "[NS2PINGS]"
local kBehindDot = 0.1

local kSectorCount = #PingActionDefs.sectorKeys
local kSectorAngle = 2 * math.pi / kSectorCount
local kSectorOuterRadiusScale = 1.0
local kHelpOuterScale = 1.35
local kDebugCenterColor = Color(0.2, 0.65, 1.0, 0.55)
local kDebugSectorColor = Color(0.2, 1.0, 0.4, 0.28)
local kDebugOvershootColor = Color(1.0, 0.85, 0.2, 0.42)
local kDebugCenterOutline = Color(0.2, 0.65, 1.0, 0.95)
local kDebugSectorOutline = Color(0.2, 1.0, 0.4, 0.95)
local kDebugOvershootOutline = Color(1.0, 0.85, 0.2, 0.95)
local kWedgeTexture = "ui/sector_wedge_crop.dds"
-- Wedge marker geometry, relative to the wheel radius (Rout).
local kSectorWedgeWidthScale = 1.0667
local kSectorWedgeHeightScale = 0.5333
local kSectorWedgeCenterScale = 0.7447
-- The center image radius reaches the inner edge of the wedges. Its diameter
-- is twice that inner radius.
local kCenterTexture = "ui/wheel_center.dds"
local kCenterImageScale = 2 * (kSectorWedgeCenterScale - kSectorWedgeHeightScale / 2)
-- NS2 rotates GUI items counter-clockwise for positive angles (see
-- GUIMenuNewsFeedPullout and GUIWaypoints), so the clockwise sector order
-- from the top needs a negative sign.
local kRotationSign = -1

local kSectorIconSizeScale = 0.22
local kCenterTextGap = GUIScale(2)
local kCenterTextScale = 0.65
-- The description is two points smaller than the 20 pt Tiny font. Long
-- translations (notably the Spanish caution warning) then fit the centre
-- block without dropping lines.
local kCenterDescriptionFontPoints = 18
local kCenterDescriptionFontSize = 20
local kCenterDescriptionTextScale = kCenterTextScale
    * (kCenterDescriptionFontPoints / kCenterDescriptionFontSize)
local kCenterTextReferenceRadius = 90
local kCenterDescriptionWidthScale = 0.95
local kCenterDescriptionMaxLines = 4
local kNoTargetGap = GUIScale(4)
local kNoTargetOffsetY = GUIScale(18)
local kHelpGap = GUIScale(6)
local kHelpTextWidthScale = 3.0

local kPingMarkerSize = 8
local kPingMarkerColor = Color(0.2, 1.0, 1.0, 0.95)
local kNoTargetColor = Color(1.0, 0.35, 0.35, 1.0)
local kSectorColor = Color(0.15, 0.35, 0.55, 0.8)
local kSectorHoverColor = Color(0.2, 0.9, 1.0, 1.0)
local kSectorTextColor = Color(1, 1, 1, 0.9)

-- Marine keeps the wheel's existing colors. Alien uses the game's team color
-- (the same constant GUIPingDisplay uses): a darker normal wedge and a
-- brighter hover variant.
local function GetWheelTeamColors(teamType)
    local teamColor = teamType == kAlienTeamType and kAlienTeamColorFloat or kMarineTeamColorFloat
    local centerColor = Color(teamColor.r * 0.35, teamColor.g * 0.35, teamColor.b * 0.35, 0.55)
    if teamType == kAlienTeamType then
        local base = kAlienTeamColorFloat
        return Color(base.r * 0.45, base.g * 0.45, base.b * 0.45, 0.8),
            Color(base.r, base.g, base.b, 1.0),
            Color(base.r, base.g, base.b, 0.95),
            centerColor
    end
    return kSectorColor, kSectorHoverColor, kPingMarkerColor, centerColor
end

-- Keep a single-line help/no-target label inside the wheel footprint. Long
-- translations wrap to at most two lines instead of running off screen.
local function FitTextToWidth(textItem, text, maxWidth, maxLines)
    if not textItem or not text or text == "" or not maxWidth or maxWidth <= 0 then
        return text
    end
    if PingUtil.GetScaledTextWidth(textItem, text) <= maxWidth then
        return text
    end
    return WordWrap(textItem, text, 0, maxWidth, maxLines or 2)
end

local function CreateWedge(parent, color)

    local item = GetGUIManager():CreateGraphicItem()
    item:SetSize(Vector(1, 1, 0))
    item:SetAnchor(GUIItem.Left, GUIItem.Top)
    item:SetTexture(kWedgeTexture)
    item:SetColor(color)
    item:SetLayer(kGUILayerPlayerHUD)
    item:SetIsVisible(false)
    parent:AddChild(item)

    return item

end


local function CreateSectorIcon(parent, textureName, color)

    local item = GetGUIManager():CreateGraphicItem()
    item:SetAnchor(GUIItem.Left, GUIItem.Top)
    item:SetTexture(textureName)
    item:SetColor(color)
    item:SetLayer(kGUILayerPlayerHUDForeground1)
    item:SetIsVisible(false)
    parent:AddChild(item)

    return item

end

local function CreateLabel(parent, key, color, labelText, fontName, scaleFactor)

    -- Follow the game's GUIPing location label: anchor middle/center,
    -- center-aligned text. No rotation or rotation offset.
    local text = GetGUIManager():CreateTextItem()
    text:SetAnchor(GUIItem.Middle, GUIItem.Center)
    text:SetTextAlignmentX(GUIItem.Align_Center)
    text:SetTextAlignmentY(GUIItem.Align_Center)
    text:SetFontName(fontName or Fonts.kAgencyFB_Small)
    text:SetScale(GetScaledVector())
    GUIMakeFontScale(text)
    if scaleFactor and scaleFactor ~= 1 then
        local scale = text:GetScale()
        text:SetScale(Vector(scale.x * scaleFactor, scale.y * scaleFactor, scale.z or 1))
    end
    local baseScale = text:GetScale()
    text.baseScale = Vector(baseScale.x, baseScale.y, baseScale.z or 1)
    text:SetColor(color)
    text:SetLayer(kGUILayerPlayerHUDForeground1)
    text:SetInheritsParentAlpha(true)
    text:SetText(labelText or PingLabels.Get(key))
    text:SetIsVisible(false)
    parent:AddChild(text)

    return text

end

function GUIPingWheel:ApplyWheelLayers()

    local minimapLayer = (kGUILayerBigMap or 15) + 1
    local baseLayer = self.minimapMode and minimapLayer or kGUILayerPlayerHUD
    local foregroundLayer = self.minimapMode and minimapLayer or kGUILayerPlayerHUDForeground1

    if self.root then
        self.root:SetLayer(baseLayer)
    end
    for _, item in ipairs(self.sectorItems or {}) do
        item:SetLayer(baseLayer)
    end
    for _, icon in pairs(self.sectorIcons or {}) do
        icon:SetLayer(foregroundLayer)
    end
    if self.centerImage then
        self.centerImage:SetLayer(baseLayer)
    end

    local texts = {
        self.centerText,
        self.centerDescriptionText,
        self.helpTopText,
        self.helpBottomText,
        self.noTargetText,
    }
    for _, text in ipairs(texts) do
        if text then
            text:SetLayer(foregroundLayer)
        end
    end

    -- The target marker is a separate top-level item, so it needs its layer
    -- raised explicitly when the wheel is drawn over the big map.
    if self.pingMarker then
        self.pingMarker:SetLayer(self.minimapMode and minimapLayer or kGUILayerPlayerHUDForeground1)
    end

end

function GUIPingWheel:RefreshWheelSlots()

    if not self.slotKeys or not self.sectorIcons then
        return
    end

    local changed = false
    local newKeys = {}
    for i = 1, kSectorCount do
        local key = PingConfig.GetWheelSlotKey(i)
        newKeys[i] = key
        if key ~= self.slotKeys[i] then
            changed = true
        end
    end

    if not changed then
        return
    end

    self.slotKeys = newKeys
    for i = 1, kSectorCount do
        self.slotEnabled[i] = newKeys[i] ~= nil
        if self.sectorIcons[i] then
            GUI.DestroyItem(self.sectorIcons[i])
            self.sectorIcons[i] = nil
        end
        local key = newKeys[i]
        if key then
            local iconPath = PingLabels.GetIcon(key)
            if not iconPath and key == "marker" then
                iconPath = "ui/ping_square.dds"
            end
            if iconPath and PingUtil.CheckIcon(iconPath) then
                self.sectorIcons[i] = CreateSectorIcon(self.root, iconPath, PingConfig.GetPingColor(key))
            end
        end
    end

end

function GUIPingWheel:InitializeView()

    self.root = GetGUIManager():CreateGraphicItem()
    self.root:SetAnchor(GUIItem.Left, GUIItem.Top)
    self.root:SetSize(Vector(0, 0, 0))
    self.root:SetLayer(kGUILayerPlayerHUD)
    self.root:SetIsVisible(false)

    self.slotKeys = {}
    self.slotEnabled = {}
    for i = 1, kSectorCount do
        local key = PingConfig.GetWheelSlotKey(i)
        self.slotKeys[i] = key
        self.slotEnabled[i] = key ~= nil
    end

    self.sectorItems = {}
    for i = 1, kSectorCount do
        self.sectorItems[i] = CreateWedge(self.root, kSectorColor)
    end

    self.sectorIcons = {}
    for i = 1, kSectorCount do
        local key = self.slotKeys[i]
        if key then
            local iconPath = PingLabels.GetIcon(key)
            if not iconPath and key == "marker" then
                iconPath = "ui/ping_square.dds"
            end
            if iconPath and PingUtil.CheckIcon(iconPath) then
                self.sectorIcons[i] = CreateSectorIcon(self.root, iconPath, PingConfig.GetPingColor(key))
            end
        end
    end

    self.centerImage = nil
    if PingUtil.CheckIcon(kCenterTexture) then
        self.centerImage = GetGUIManager():CreateGraphicItem()
        self.centerImage:SetAnchor(GUIItem.Left, GUIItem.Top)
        self.centerImage:SetTexture(kCenterTexture)
        self.centerImage:SetColor(kSectorColor)
        self.centerImage:SetLayer(kGUILayerPlayerHUD)
        self.centerImage:SetIsVisible(false)
        self.root:AddChild(self.centerImage)
    end

    self.centerText = CreateLabel(self.root, "marker", kSectorTextColor, nil, Fonts.kAgencyFB_Tiny, kCenterTextScale)
    self.centerDescriptionText = CreateLabel(self.root, "marker", kSectorTextColor, "", Fonts.kAgencyFB_Tiny, kCenterDescriptionTextScale)
    self.helpTopText = CreateLabel(self.root, "help_click_cancel", kSectorTextColor)
    self.helpBottomText = CreateLabel(self.root, "help_hold_release", kSectorTextColor)
    self.centerBlockBottom = nil

    self.noTargetText = CreateLabel(self.root, "no_target", kNoTargetColor)
    self.noTargetText:SetPosition(Vector(0, kNoTargetOffsetY, 0))
    self.noTargetText:SetIsVisible(false)

    self.pingMarker = GetGUIManager():CreateGraphicItem()
    self.pingMarker:SetAnchor(GUIItem.Left, GUIItem.Top)
    self.pingMarker:SetSize(Vector(kPingMarkerSize, kPingMarkerSize, 0))
    self.pingMarker:SetColor(kPingMarkerColor)
    self.pingMarker:SetLayer(kGUILayerPlayerHUDForeground1)
    self.pingMarker:SetIsVisible(false)

end

function GUIPingWheel:UpdateMapPingMarker()

    if not self.pingMarker then
        return
    end

    if not self.wheelOpen or not self.mapMode or not self.wheelCenterScreen
        or not self.pingTarget or not self.pingTarget.hit then
        self.pingMarker:SetIsVisible(false)
        return
    end

    local half = kPingMarkerSize / 2
    self.pingMarker:SetPosition(Vector(
        self.wheelCenterScreen.x - half,
        self.wheelCenterScreen.y - half,
        0))
    self.pingMarker:SetIsVisible(true)

end

function GUIPingWheel:UpdatePingTargetMarker(coords)

    if not self.pingMarker then
        return
    end

    if not self.wheelOpen or not coords or not self.pingTarget or not self.pingTarget.hit then
        self.pingMarker:SetIsVisible(false)
        return
    end

    local point = self.pingTarget.point
    local toPoint = point - coords.origin
    local distance = toPoint:GetLength()

    if distance <= 0 then
        self.pingMarker:SetIsVisible(false)
        return
    end

    local direction = GetNormalizedVector(toPoint)
    if coords.zAxis:DotProduct(direction) <= kBehindDot then
        self.pingMarker:SetIsVisible(false)
        return
    end

    local screenPosition = Client.WorldToScreen(point)
    if not screenPosition or screenPosition.x ~= screenPosition.x or screenPosition.y ~= screenPosition.y then
        self.pingMarker:SetIsVisible(false)
        return
    end

    if not IsOnScreen(screenPosition) then
        self.pingMarker:SetIsVisible(false)
        return
    end

    local half = kPingMarkerSize / 2
    self.pingMarker:SetPosition(Vector(screenPosition.x - half, screenPosition.y - half, 0))
    self.pingMarker:SetIsVisible(true)

end

function GUIPingWheel:UpdateWheelLayout(radius)

    local width = radius * kSectorWedgeWidthScale
    local height = radius * kSectorWedgeHeightScale
    local centerDistance = radius * kSectorWedgeCenterScale

    local wheelTextScale = radius / GUIScale(kCenterTextReferenceRadius)
    local function ApplyWheelTextScale(text)
        if text and text.baseScale then
            text:SetScale(Vector(
                text.baseScale.x * wheelTextScale,
                text.baseScale.y * wheelTextScale,
                text.baseScale.z))
        end
    end
    ApplyWheelTextScale(self.centerText)
    ApplyWheelTextScale(self.centerDescriptionText)
    ApplyWheelTextScale(self.noTargetText)
    ApplyWheelTextScale(self.helpTopText)
    ApplyWheelTextScale(self.helpBottomText)

    -- The text scale is part of the wheel scale, so relay out the center when
    -- the projected radius changes.
    if self.lastCenterLayoutRadius ~= radius then
        self.lastCenterLayoutRadius = radius
        if self.highlightedType ~= nil then
            local selection = self.highlightedType
            self.highlightedType = nil
            self:SetSelectionHighlight(selection)
        end
    end

    for i, item in ipairs(self.sectorItems) do

        local theta = (i - 1) * kSectorAngle
        local centerX = math.sin(theta) * centerDistance
        local centerY = -math.cos(theta) * centerDistance

        item:SetSize(Vector(width, height, 0))
        item:SetPosition(Vector(centerX - width / 2, centerY - height / 2, 0))
        item:SetAngle(kRotationSign * theta)

    end

    local iconSize = radius * kSectorIconSizeScale
    for i = 1, kSectorCount do
        local icon = self.sectorIcons[i]
        if icon then
            local theta = (i - 1) * kSectorAngle
            local centerX = math.sin(theta) * centerDistance
            local centerY = -math.cos(theta) * centerDistance
            icon:SetSize(Vector(iconSize, iconSize, 0))
            icon:SetPosition(Vector(centerX - iconSize / 2, centerY - iconSize / 2, 0))
            local key = self.slotKeys and self.slotKeys[i]
            if key then
                icon:SetColor(PingConfig.GetPingColor(key))
            end
        end
    end

    if self.centerImage then
        local centerSize = radius * kCenterImageScale
        self.centerImage:SetSize(Vector(centerSize, centerSize, 0))
        self.centerImage:SetPosition(Vector(-centerSize / 2, -centerSize / 2, 0))
    end

    -- Selection overshoot must not move the help text. It is a selection-only
    -- tolerance; the text stays just outside the visual wheel.
    local helpDistance = radius * kHelpOuterScale + kHelpGap
    local helpMaxWidth = radius * kHelpTextWidthScale
    if self.helpTopText then
        self.helpTopText:SetText(FitTextToWidth(self.helpTopText,
            PingLabels.Get("help_click_cancel"), helpMaxWidth, 2))
        local topHeight = PingUtil.GetScaledTextHeight(self.helpTopText, self.helpTopText:GetText())
        self.helpTopText:SetPosition(Vector(0, -helpDistance - topHeight / 2, 0))
    end
    if self.helpBottomText then
        self.helpBottomText:SetText(FitTextToWidth(self.helpBottomText,
            PingLabels.Get("help_hold_release"), helpMaxWidth, 2))
        local bottomHeight = PingUtil.GetScaledTextHeight(self.helpBottomText, self.helpBottomText:GetText())
        self.helpBottomText:SetPosition(Vector(0, helpDistance + bottomHeight / 2, 0))
    end
    if self.noTargetText then
        self.noTargetText:SetText(FitTextToWidth(self.noTargetText,
            PingLabels.Get("no_target"), helpMaxWidth, 2))
        local noTargetHeight = PingUtil.GetScaledTextHeight(self.noTargetText, self.noTargetText:GetText())
        local noTargetY = self.centerBlockBottom
            and (self.centerBlockBottom + kNoTargetGap + noTargetHeight / 2)
            or kNoTargetOffsetY
        self.noTargetText:SetPosition(Vector(0, noTargetY, 0))
    end

    self:UpdateDebugZones(radius)

end

-- Debug visualization for the center marker hitbox, sector area and
-- overshoot ring (enabled by the wheel debug-zones option).
local function AddDebugCircle(linesItem, cx, cy, radius, color)
    local segments = 48
    local previous = Vector(cx + radius, cy, 0)
    for i = 1, segments do
        local angle = (i / segments) * math.pi * 2
        local point = Vector(cx + math.cos(angle) * radius, cy + math.sin(angle) * radius, 0)
        linesItem:AddLine(previous, point, color)
        previous = point
    end
end

function GUIPingWheel:DestroyDebugZones()
    if not self.debugZoneItems then
        return
    end
    for _, item in ipairs(self.debugZoneItems) do
        GUI.DestroyItem(item)
    end
    self.debugZoneItems = nil
end

function GUIPingWheel:UpdateDebugZones(radius)

    if not PingConfig.GetWheelDebugZones()
        or not self.wheelOpen
        or not self.wheelCenterScreen
        or radius <= 0 then
        if self.debugZoneItems then
            for _, item in ipairs(self.debugZoneItems) do
                item:SetIsVisible(false)
            end
        end
        return
    end

    if not self.debugZoneItems then
        self.debugZoneItems = {}
        for i = 1, 3 do
            local item = GetGUIManager():CreateGraphicItem()
            item:SetTexture(kCenterTexture)
            item:SetAnchor(GUIItem.Left, GUIItem.Top)
            item:SetIsVisible(false)
            table.insert(self.debugZoneItems, item)
        end

        local linesItem = GetGUIManager():CreateLinesItem()
        linesItem:SetAnchor(GUIItem.Left, GUIItem.Top)
        linesItem:SetPosition(Vector(0, 0, 0))
        linesItem:SetIsVisible(false)
        table.insert(self.debugZoneItems, linesItem)
    end

    local centerScale, outerScale = self:GetWheelZoneScales()
    local definitions = {
        { item = self.debugZoneItems[1], scale = outerScale, color = kDebugOvershootColor },
        { item = self.debugZoneItems[2], scale = kSectorOuterRadiusScale, color = kDebugSectorColor },
        { item = self.debugZoneItems[3], scale = centerScale, color = kDebugCenterColor },
    }
    local layer = self.minimapMode and (kGUILayerBigMap or 15) or (kGUILayerPlayerHUD - 1)
    local centerX = self.wheelCenterScreen.x
    local centerY = self.wheelCenterScreen.y

    for _, definition in ipairs(definitions) do
        local diameter = radius * definition.scale * 2
        definition.item:SetSize(Vector(diameter, diameter, 0))
        definition.item:SetPosition(Vector(centerX - diameter / 2, centerY - diameter / 2, 0))
        definition.item:SetColor(definition.color)
        definition.item:SetLayer(layer)
        definition.item:SetIsVisible(true)
    end

    local linesItem = self.debugZoneItems[4]
    linesItem:ClearLines()
    AddDebugCircle(linesItem, centerX, centerY, radius * centerScale, kDebugCenterOutline)
    AddDebugCircle(linesItem, centerX, centerY, radius * kSectorOuterRadiusScale, kDebugSectorOutline)
    AddDebugCircle(linesItem, centerX, centerY, radius * outerScale, kDebugOvershootOutline)
    linesItem:SetLayer(layer)
    linesItem:SetIsVisible(true)

    if PingUtil.IsDebugEnabled() and Shared.GetTime() - (self.lastDebugZonesLogTime or 0) >= 1 then
        self.lastDebugZonesLogTime = Shared.GetTime()
        Print(kTag .. " DEBUG_ZONES center=" .. PingUtil.FormatVector(Vector(centerX, centerY, 0))
            .. " radius=" .. string.format("%.1f", radius)
            .. " centerScale=" .. string.format("%.3f", centerScale)
            .. " outerScale=" .. string.format("%.3f", outerScale)
            .. " layer=" .. tostring(layer))
    end

end

function GUIPingWheel:SetWheelVisible(visible)

    self.root:SetIsVisible(visible)

    if not visible and self.debugZoneItems then
        for _, item in ipairs(self.debugZoneItems) do
            item:SetIsVisible(false)
        end
    end

    for i, item in ipairs(self.sectorItems) do
        item:SetIsVisible(visible and self.slotEnabled[i] == true)
    end

    for i, icon in pairs(self.sectorIcons) do
        icon:SetIsVisible(visible and self.slotEnabled[i] == true)
    end

    if self.centerImage then
        self.centerImage:SetIsVisible(visible and not self.compactMode)
    end

    local showTexts = visible and not self.compactMode
    local hasSelection = self.highlightedType ~= nil
        and self:GetSlotKey(self.highlightedType) ~= nil
    if self.centerText then
        self.centerText:SetIsVisible(showTexts and hasSelection)
    end
    if self.centerDescriptionText then
        local hasDescription = self.centerDescriptionText:GetText() ~= ""
        self.centerDescriptionText:SetIsVisible(showTexts and hasSelection and hasDescription)
    end
    if self.helpTopText then
        self.helpTopText:SetIsVisible(showTexts)
    end
    if self.helpBottomText then
        self.helpBottomText:SetIsVisible(showTexts)
    end

    if self.noTargetText then
        self.noTargetText:SetIsVisible(showTexts and self.pingTarget ~= nil and not self.pingTarget.hit or false)
    end

    if not visible and self.pingMarker then
        self.pingMarker:SetIsVisible(false)
    end

end

function GUIPingWheel:ResetSectorHighlight()

    self.highlightedType = nil
    local sectorColor = self.sectorColor or kSectorColor

    for _, item in ipairs(self.sectorItems) do
        item:SetColor(sectorColor)
    end

    if self.centerText then
        self.centerText:SetColor(kSectorTextColor)
        self.centerText:SetIsVisible(false)
    end
    if self.centerDescriptionText then
        self.centerDescriptionText:SetColor(kSectorTextColor)
        self.centerDescriptionText:SetIsVisible(false)
    end
    self.centerBlockBottom = nil

    if self.noTargetText then
        self.noTargetText:SetPosition(Vector(0, kNoTargetOffsetY, 0))
    end

end

function GUIPingWheel:SetSelectionHighlight(selectionSlot)

    if selectionSlot == self.highlightedType then
        return
    end
    self.highlightedType = selectionSlot
    local sectorColor = self.sectorColor or kSectorColor
    local sectorHoverColor = self.sectorHoverColor or kSectorHoverColor

    for i, item in ipairs(self.sectorItems) do
        local highlighted = self.slotEnabled[i] == true and i == selectionSlot
        item:SetColor(highlighted and sectorHoverColor or sectorColor)
    end

    local key = selectionSlot ~= nil and self:GetSlotKey(selectionSlot) or nil

    if key then

        local pingType = PingLabels.typeByKey[key]
        local player = Client.GetLocalPlayer()
        local targetEntity = self.pingTarget and self.pingTarget.entity or nil
        local action = pingType and targetEntity
            and PingActionDefs.ResolvePingAction(pingType, targetEntity, player)
            or (PingActionDefs.Action and PingActionDefs.Action.default or 0)
        local teamNumber = self.teamNumber
        if not teamNumber and player and player.GetTeamNumber then
            teamNumber = player:GetTeamNumber()
        end
        local actionVisual = action ~= (PingActionDefs.Action and PingActionDefs.Action.default or 0)
            and PingLabels.GetActionVisual(action, teamNumber) or nil

        local name = actionVisual and PingLabels.Get(actionVisual.labelKey) or PingLabels.Get(key)
        -- Dynamic actions show only their label; descriptions can be added
        -- without changing the resolver.
        local description = actionVisual and "" or PingLabels.GetDescription(key)

        local maxWidth = self.radiusPixels * kCenterDescriptionWidthScale
        local nameText = name
        if maxWidth > 0 then
            nameText = WordWrap(self.centerText, name, 0, maxWidth, 2)
        end
        self.centerText:SetText(nameText)
        self.centerText:SetColor(kSectorTextColor)

        local wrapped = ""
        if maxWidth > 0 then
            wrapped = WordWrap(self.centerDescriptionText, description, 0, maxWidth, kCenterDescriptionMaxLines)
        end
        self.centerDescriptionText:SetText(wrapped)
        self.centerDescriptionText:SetColor(kSectorTextColor)

        local nameHeight = PingUtil.GetScaledTextHeight(self.centerText, nameText)
        local descHeight = PingUtil.GetScaledTextHeight(self.centerDescriptionText, wrapped)
        local gap = descHeight > 0 and kCenterTextGap or 0
        local totalHeight = nameHeight + gap + descHeight

        local nameCenterY = -totalHeight / 2 + nameHeight / 2
        local descCenterY = nameCenterY + nameHeight / 2 + gap + descHeight / 2

        self.centerText:SetPosition(Vector(0, nameCenterY, 0))
        self.centerDescriptionText:SetPosition(Vector(0, descCenterY, 0))
        local centerVisible = self.wheelOpen and not self.compactMode
        self.centerText:SetIsVisible(centerVisible)
        self.centerDescriptionText:SetIsVisible(centerVisible and descHeight > 0)
        self.centerBlockBottom = descHeight > 0 and (descCenterY + descHeight / 2) or (nameCenterY + nameHeight / 2)

    else

        self.centerText:SetIsVisible(false)
        self.centerDescriptionText:SetIsVisible(false)
        self.centerBlockBottom = nil

    end

    if self.noTargetText then
        local noTargetHeight = PingUtil.GetScaledTextHeight(self.noTargetText, self.noTargetText:GetText())
        local y = self.centerBlockBottom and (self.centerBlockBottom + kNoTargetGap + noTargetHeight / 2) or kNoTargetOffsetY
        self.noTargetText:SetPosition(Vector(0, y, 0))
    end

    PingUtil.DebugPrint(kTag .. " HOVER type=" .. (key and tostring(PingLabels.typeByKey[key]) or "none")
        .. " key=" .. (key and tostring(key) or "none")
        .. " t=" .. PingUtil.FormatTime())

end

PingWheelView.GetTeamColors = GetWheelTeamColors
PingWheelView.kSectorOuterRadiusScale = kSectorOuterRadiusScale
