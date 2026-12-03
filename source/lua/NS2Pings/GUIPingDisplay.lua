-- NS2Pings Step (d1): display server-emitted pings.
-- Provisional 2D sprite: a flat square with the type name and distance.

Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")
Script.Load("lua/NS2Pings/PingSounds.lua")
Script.Load("lua/NS2Pings/PingMinimapMarkers.lua")

class 'GUIPingDisplay' (GUIScript)

local kTag = "[NS2PINGS]"
local DEBUG = NS2PINGS_DEBUG ~= false

-- Provisional tuning.
local kMaxActivePings = 8
local kPingDisplayDuration = 10
local kPingShapeSize = GUIScale(16)
local kPingIconSizeScale = 1.8
local kPingScreenMargin = GUIScale(24)
local kPingLineGap = GUIScale(3)
local kPingShapeTextGap = GUIScale(6)
local kPingShapeNameGap = GUIScale(4)
local kPingNameMaxChars = 24
local kShowPingTypeText = true

-- Shape / line of sight.
local kEnablePingLOS = true
local kPingLOSInterval = 0.2
local kPingLOSShorten = 0.5
local kPingLOSWorldNormalOffset = 0.5
local kPingLOSEntityOffsetY = 8
local kPingLOSMinDistance = 1.0
local kPingSquareTexture = "ui/ping_square.dds"
local kPingTriangleTexture = "ui/ping_triangle.dds"

-- Must match NS2PingsPingShow.kind in SharedEntry.lua.
local kPingKindWorld = 0
local kPingKindEntity = 1
local kPingKindAir = 2

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
end

local function FormatVector(v)
    return string.format("%.1f,%.1f,%.1f", v.x, v.y, v.z)
end

local function FormatTime()
    return string.format("%.3f", Shared.GetTime())
end

local function GetTeamColor(teamNumber)
    if teamNumber == kMarineTeamType then
        return kMarineTeamColorFloat
    elseif teamNumber == kAlienTeamType then
        return kAlienTeamColorFloat
    end
    return Color(1, 1, 1, 1)
end

local function CreateText(parent, color)
    local text = GetGUIManager():CreateTextItem()
    text:SetAnchor(GUIItem.Middle, GUIItem.Center)
    text:SetTextAlignmentX(GUIItem.Align_Center)
    text:SetTextAlignmentY(GUIItem.Align_Center)
    text:SetFontName(Fonts.kAgencyFB_Small)
    text:SetScale(GetScaledVector())
    GUIMakeFontScale(text)
    text:SetColor(color)
    text:SetLayer(kGUILayerPlayerHUDForeground1)
    text:SetInheritsParentAlpha(true)
    text:SetIsVisible(false)
    parent:AddChild(text)
    return text
end

local kPingNameEllipsis = "…"

local function GetScaledTextHeight(textItem, text)
    if not textItem or not text or text == "" then
        return 0
    end
    local height = textItem:GetTextHeight(text)
    if not height then
        return 0
    end
    return height * textItem:GetScale().y
end

local function GetScaledTextWidth(textItem, text)
    if not textItem or not text or text == "" then
        return 0
    end
    local width = textItem:GetTextWidth(text)
    if not width then
        return 0
    end
    return width * textItem:GetScale().x
end

-- Splits by UTF-8 code point, not byte, so multi-byte names are not cut in half.
local function TruncateUtf8(text, maxChars)
    if not text or text == "" or not maxChars or maxChars <= 0 then
        return text
    end
    local chars = {}
    for char in string.gmatch(text, "[%z\1-\127\194-\244][\128-\191]*") do
        table.insert(chars, char)
        if #chars > maxChars then
            break
        end
    end
    if #chars <= maxChars then
        return text
    end
    local keep = math.max(0, maxChars - 1)
    if keep <= 0 then
        return kPingNameEllipsis
    end
    return table.concat(chars, "", 1, keep) .. kPingNameEllipsis
end

local function ResolvePingerName(sourcePlayerId)
    if not sourcePlayerId then
        return nil
    end
    local sourcePlayer = Shared.GetEntity(sourcePlayerId)
    if not sourcePlayer or not sourcePlayer.GetName then
        return nil
    end
    local name = sourcePlayer:GetName()
    if not name or name == "" or name == "No Name" then
        return nil
    end
    return TruncateUtf8(name, kPingNameMaxChars)
end

local function ClampBlockPosition(value, minValue, maxValue)
    if minValue > maxValue then
        return (minValue + maxValue) * 0.5
    end
    return Clamp(value, minValue, maxValue)
end

local gPingTextureStatus = nil

local function CheckPingTextures()
    if gPingTextureStatus then
        return gPingTextureStatus
    end

    gPingTextureStatus = { square = false, triangle = false }

    local manager = GetGUIManager()
    if not manager then
        return gPingTextureStatus
    end

    local function Check(name)
        local item = manager:CreateGraphicItem()
        item:SetTexture(name)
        local ok = item:GetTextureWidth() > 0 and item:GetTextureHeight() > 0
        GUI.DestroyItem(item)
        if not ok then
            Print(kTag .. " PING_TEXTURE missing name=" .. tostring(name))
        end
        return ok
    end

    gPingTextureStatus.square = Check(kPingSquareTexture)
    gPingTextureStatus.triangle = Check(kPingTriangleTexture)
    return gPingTextureStatus
end

local function CreatePingIcon(parent, textureName, color, size)
    size = size or kPingShapeSize
    local item = GetGUIManager():CreateGraphicItem()
    item:SetAnchor(GUIItem.Left, GUIItem.Top)
    item:SetSize(Vector(size, size, 0))
    if textureName then
        item:SetTexture(textureName)
    end
    item:SetColor(color)
    item:SetLayer(kGUILayerPlayerHUDForeground1)
    item:SetIsVisible(false)
    parent:AddChild(item)
    return item
end

NS2PingsIconStatus = NS2PingsIconStatus or {}

local function CheckPingIcon(textureName)
    if not textureName then
        return false
    end
    if NS2PingsIconStatus[textureName] ~= nil then
        return NS2PingsIconStatus[textureName]
    end
    local manager = GetGUIManager()
    if not manager then
        NS2PingsIconStatus[textureName] = false
        return false
    end
    local item = manager:CreateGraphicItem()
    item:SetTexture(textureName)
    local ok = item:GetTextureWidth() > 0 and item:GetTextureHeight() > 0
    GUI.DestroyItem(item)
    NS2PingsIconStatus[textureName] = ok
    if not ok then
        Print(kTag .. " PING_ICON missing name=" .. tostring(textureName))
    end
    return ok
end

local function ApplyPingShapeVisibility(ping)

    if not ping.showShape then
        if ping.squareItem then ping.squareItem:SetIsVisible(false) end
        if ping.triangleItem then ping.triangleItem:SetIsVisible(false) end
        if ping.fallbackItem then ping.fallbackItem:SetIsVisible(false) end
        return
    end

    local textures = CheckPingTextures()
    local shape = ping.shape or "triangle"
    local showSquare = shape == "square" and textures.square and ping.squareItem ~= nil
    local showTriangle = shape == "triangle" and textures.triangle and ping.triangleItem ~= nil
    if ping.squareItem then
        ping.squareItem:SetIsVisible(showSquare)
    end
    if ping.triangleItem then
        ping.triangleItem:SetIsVisible(showTriangle)
    end
    if ping.fallbackItem then
        ping.fallbackItem:SetIsVisible(not (showSquare or showTriangle))
    end
end

local function CreatePingItems(ping)

    local root = GetGUIManager():CreateGraphicItem()
    root:SetAnchor(GUIItem.Left, GUIItem.Top)
    root:SetSize(Vector(0, 0, 0))
    root:SetLayer(kGUILayerPlayerHUD)
    root:SetIsVisible(true)

    local textures = CheckPingTextures()
    local color = GetTeamColor(ping.team)

    local showShape = PingConfig.GetWorldShowShape()
    local showIcon = PingConfig.GetWorldShowIcon()
    local showName = PingConfig.GetWorldShowName()
    local showType = PingConfig.GetWorldShowType() and kShowPingTypeText
    local showDistance = PingConfig.GetWorldShowDistance()
    local showLocation = PingConfig.GetWorldShowLocation()

    local squareItem = nil
    local triangleItem = nil
    local fallbackItem = nil
    if showShape then
        if textures.square then
            squareItem = CreatePingIcon(root, kPingSquareTexture, color)
            squareItem:SetPosition(Vector(-kPingShapeSize / 2, -kPingShapeSize / 2, 0))
        end

        if textures.triangle then
            triangleItem = CreatePingIcon(root, kPingTriangleTexture, color)
            -- The texture points down; put the bottom edge at the ping point.
            triangleItem:SetPosition(Vector(-kPingShapeSize / 2, -kPingShapeSize, 0))
        end

        -- Old flat square, used only when a texture is missing.
        fallbackItem = CreatePingIcon(root, nil, color)
        fallbackItem:SetPosition(Vector(-kPingShapeSize / 2, -kPingShapeSize / 2, 0))
    end

    -- Layout is measured from the real scaled text height. With the shape
    -- enabled, keep the historical layout; without it, stack the remaining
    -- elements around the ping point.
    local shapeTop = showShape and -kPingShapeSize or 0
    local shapeBottom = showShape and kPingShapeSize / 2 or 0
    local blockTop = shapeTop
    local blockBottom = shapeBottom

    local iconKey = PingLabels.GetTypeKey(ping.pingType)
    local iconPath = PingLabels.GetIcon(iconKey)
    local iconItem = nil
    local iconSize = kPingShapeSize * kPingIconSizeScale
    local iconTop = nil
    if showIcon and iconPath and CheckPingIcon(iconPath) then
        iconItem = CreatePingIcon(root, iconPath, PingLabels.GetColor(iconKey), iconSize)
        local iconCenterY = shapeTop - kPingShapeNameGap - iconSize / 2
        iconItem:SetPosition(Vector(-iconSize / 2, iconCenterY - iconSize / 2, 0))
        iconTop = iconCenterY - iconSize / 2
        blockTop = iconTop
    end

    local nameText = nil
    local nameWidth = 0
    if showName and ping.sourceName and ping.sourceName ~= "" then
        nameText = CreateText(root, kNeutralFontColor)
        nameText:SetText(ping.sourceName)
        local nameHeight = GetScaledTextHeight(nameText, ping.sourceName)
        nameWidth = GetScaledTextWidth(nameText, ping.sourceName)
        local nameAnchorTop = iconTop or shapeTop
        local nameCenterY = nameAnchorTop - kPingShapeNameGap - nameHeight / 2
        nameText:SetPosition(Vector(0, nameCenterY, 0))
        blockTop = nameCenterY - nameHeight / 2
    end

    local cursorY = shapeBottom + kPingShapeTextGap

    local typeText = nil
    local typeWidth = 0
    if showType then
        typeText = CreateText(root, kNeutralFontColor)
        local typeString = PingLabels.Get(PingLabels.GetTypeKey(ping.pingType))
        typeText:SetText(typeString)
        local typeHeight = GetScaledTextHeight(typeText, typeString)
        typeWidth = GetScaledTextWidth(typeText, typeString)
        local typeCenterY = cursorY + typeHeight / 2
        typeText:SetPosition(Vector(0, typeCenterY, 0))
        blockBottom = math.max(blockBottom, typeCenterY + typeHeight / 2)
        cursorY = typeCenterY + typeHeight / 2 + kPingLineGap
    end

    local distanceText = nil
    local distanceMaxWidth = 0
    if showDistance then
        distanceText = CreateText(root, kNeutralFontColor)
        local distanceTemplate = PingLabels.Get("distance_units")
        local distanceString = string.format(distanceTemplate, 0)
        distanceText:SetText(distanceString)
        local distanceHeight = GetScaledTextHeight(distanceText, distanceString)
        distanceMaxWidth = GetScaledTextWidth(distanceText, string.format(distanceTemplate, 9999))
        local distanceCenterY = cursorY + distanceHeight / 2
        distanceText:SetPosition(Vector(0, distanceCenterY, 0))
        blockBottom = math.max(blockBottom, distanceCenterY + distanceHeight / 2)
        cursorY = distanceCenterY + distanceHeight / 2 + kPingLineGap
    end

    local locationText = nil
    local locationWidth = 0
    if showLocation and ping.locationName and ping.locationName ~= "" then
        locationText = CreateText(root, kNeutralFontColor)
        locationText:SetText(ping.locationName)
        local locationHeight = GetScaledTextHeight(locationText, ping.locationName)
        locationWidth = GetScaledTextWidth(locationText, ping.locationName)
        local locationCenterY = cursorY + locationHeight / 2
        locationText:SetPosition(Vector(0, locationCenterY, 0))
        blockBottom = math.max(blockBottom, locationCenterY + locationHeight / 2)
    end

    ping.root = root
    ping.showShape = showShape
    ping.showIcon = showIcon
    ping.showName = showName
    ping.showType = showType
    ping.showDistance = showDistance
    ping.showLocation = showLocation
    ping.squareItem = squareItem
    ping.triangleItem = triangleItem
    ping.fallbackItem = fallbackItem
    ping.nameText = nameText
    ping.nameWidth = nameWidth
    ping.typeText = typeText
    ping.typeWidth = typeWidth
    ping.distanceText = distanceText
    ping.distanceMaxWidth = distanceMaxWidth
    ping.locationText = locationText
    ping.locationWidth = locationWidth
    ping.iconItem = iconItem
    ping.iconSize = iconItem and iconSize or 0
    ping.blockTop = blockTop
    ping.blockBottom = blockBottom

    -- Created here so the existing NS2PingsPingShow handler triggers the ping
    -- and its positional client sound together, with no extra network message.
    if PingSounds and PingSounds.Play then
        ping.soundInstance = PingSounds.Play(ping.pingType, ping.point)
    end

    ApplyPingShapeVisibility(ping)
end

-- Single dispatch point: the file is loaded once per client VM, while the GUI
-- script itself may be created/destroyed. This avoids duplicate message hooks.
local gPingDisplay = nil

local function OnPingShowMessage(message)
    if gPingDisplay then
        gPingDisplay:OnPingShow(message)
    end
end

if not NS2PingsPingShowHooked then
    NS2PingsPingShowHooked = true
    Client.HookNetworkMessage("NS2PingsPingShow", OnPingShowMessage)
end

function GUIPingDisplay:Initialize()
    self.pings = {}
    self.updateInterval = 0
    gPingDisplay = self
    PingMinimapMarkers.Initialize()
    CheckPingTextures()
    for _, iconPath in pairs(PingLabels.icons or {}) do
        CheckPingIcon(iconPath)
    end
    Print(kTag .. " GUIPingDisplay initialized")
end

function GUIPingDisplay:Uninitialize()
    if gPingDisplay == self then
        gPingDisplay = nil
    end
    self:DestroyAllPings("uninitialize")
    PingMinimapMarkers.Shutdown()
    DebugPrint(kTag .. " GUIPingDisplay uninitialized")
end

function GUIPingDisplay:DestroyPing(ping, reason)
    if not ping then
        return
    end
    PingMinimapMarkers.Detach(ping)
    if ping.soundInstance then
        if Client and Client.DestroySoundEffect then
            Client.DestroySoundEffect(ping.soundInstance)
        end
        ping.soundInstance = nil
    end
    if ping.root then
        GUI.DestroyItem(ping.root)
        ping.root = nil
        ping.squareItem = nil
        ping.triangleItem = nil
        ping.fallbackItem = nil
        ping.iconItem = nil
        ping.nameText = nil
        ping.typeText = nil
        ping.distanceText = nil
        ping.locationText = nil
    end
    Print(kTag .. " PING_EXPIRE id=" .. tostring(ping.id) .. " reason=" .. tostring(reason))
end

function GUIPingDisplay:DestroyAllPings(reason)
    if not self.pings then
        return
    end
    for i = #self.pings, 1, -1 do
        local ping = self.pings[i]
        self.pings[i] = nil
        self:DestroyPing(ping, reason or "cleanup")
    end
    self.pings = {}
end

function GUIPingDisplay:HasPing(id)
    for _, ping in ipairs(self.pings) do
        if ping.id == id then
            return true
        end
    end
    return false
end

function GUIPingDisplay:OnPingShow(message)
    if not message then
        return
    end

    local pingId = message.pingId
    local pingType = message.pingType
    local kind = message.kind
    local point = message.point
    local normal = message.normal
    local team = message.team
    local sourcePlayerId = message.sourcePlayerId

    if type(pingId) ~= "number" or type(pingType) ~= "number" or type(kind) ~= "number"
        or type(team) ~= "number" or not point or not normal then
        Print(kTag .. " PING_RECEIVE ignored reason=invalid_fields")
        return
    end

    if self:HasPing(pingId) then
        Print(kTag .. " PING_RECEIVE ignored reason=duplicate id=" .. tostring(pingId))
        return
    end

    -- The ping point does not move, so resolve the map location once here.
    -- GetLocationForPoint returns a Location entity or nil; GetName returns the
    -- map's display name (no Locale key).
    local locationName = nil
    if GetLocationForPoint and point then
        local location = GetLocationForPoint(point)
        if location then
            locationName = location:GetName()
            if locationName == "" then
                locationName = nil
            end
        end
    end

    -- Resolve the pinger once: the entity id can become invalid later.
    local sourceName = ResolvePingerName(sourcePlayerId)

    local ping = {
        id = pingId,
        pingType = pingType,
        kind = kind,
        point = point,
        normal = normal,
        team = team,
        sourcePlayerId = sourcePlayerId,
        sourceName = sourceName,
        locationName = locationName,
        receivedAt = Shared.GetTime(),
        shape = "triangle",
        los = true,
        losCandidate = nil,
        losCandidateCount = 0,
        nextLOSAt = 0,
    }

    CreatePingItems(ping)
    table.insert(self.pings, ping)
    PingMinimapMarkers.Attach(ping)

    Print(kTag .. " PING_RECEIVE id=" .. tostring(pingId)
        .. " type=" .. tostring(pingType)
        .. " kind=" .. tostring(kind)
        .. " point=" .. FormatVector(point)
        .. " team=" .. tostring(team)
        .. " location=" .. tostring(locationName or "nil"))

    while #self.pings > kMaxActivePings do
        local oldest = table.remove(self.pings, 1)
        self:DestroyPing(oldest, "capacity")
    end
end

local function GetIsGameEnded()
    local gameInfoList = Shared.GetEntitiesWithClassname("GameInfo")
    if gameInfoList and gameInfoList:GetSize() > 0 then
        local state = gameInfoList:GetEntityAtIndex(0):GetState()
        return state == kGameState.Team1Won or state == kGameState.Team2Won or state == kGameState.Draw
    end
    return false
end

function GUIPingDisplay:UpdatePingLOS(ping, coords, now)

    if not kEnablePingLOS or not ping.showShape then
        return
    end

    local player = Client.GetLocalPlayer()
    local filter = player and EntityFilterOne(player) or EntityFilterAll()

    local losPoint = ping.point
    if ping.kind == kPingKindWorld then
        local normal = ping.normal or Vector(0, 0, 0)
        losPoint = ping.point + normal * kPingLOSWorldNormalOffset
    elseif ping.kind == kPingKindEntity then
        losPoint = ping.point + Vector(0, kPingLOSEntityOffsetY, 0)
    end

    local toTarget = losPoint - coords.origin
    local distance = toTarget:GetLength()
    local clear = true

    if distance > kPingLOSMinDistance then
        local direction = GetNormalizedVector(toTarget)
        local endDistance = math.max(kPingLOSMinDistance, distance - kPingLOSShorten)
        local endPoint = coords.origin + direction * endDistance
        local trace = Shared.TraceRay(coords.origin, endPoint, CollisionRep.LOS, PhysicsMask.Bullets, filter)
        clear = trace == nil or trace.fraction >= 1
    end

    if clear ~= ping.losCandidate then
        ping.losCandidate = clear
        ping.losCandidateCount = 1
    else
        ping.losCandidateCount = (ping.losCandidateCount or 0) + 1
    end

    if ping.losCandidateCount >= 2 and clear ~= ping.los then
        ping.los = clear
        local newShape = clear and "triangle" or "square"
        if newShape ~= ping.shape then
            ping.shape = newShape
            ApplyPingShapeVisibility(ping)
            DebugPrint(kTag .. " PING_SHAPE id=" .. tostring(ping.id)
                .. " shape=" .. newShape
                .. " los=" .. tostring(clear)
                .. " t=" .. FormatTime())
        end
    end

end

function GUIPingDisplay:Update(deltaTime)
    local now = Shared.GetTime()

    if not self.pings or #self.pings == 0 then
        PingMinimapMarkers.Update(self.pings, now, kPingDisplayDuration)
        return
    end

    if GetIsGameEnded() then
        self:DestroyAllPings("game_end")
        PingMinimapMarkers.Update(self.pings, now, kPingDisplayDuration)
        return
    end

    local coords = GetRenderCameraCoords()
    if not coords then
        PingMinimapMarkers.Update(self.pings, now, kPingDisplayDuration)
        return
    end

    for i = #self.pings, 1, -1 do

        local ping = self.pings[i]
        local age = now - ping.receivedAt

        if age >= kPingDisplayDuration then
            table.remove(self.pings, i)
            self:DestroyPing(ping, "expired")
        elseif ping.root then
            if kEnablePingLOS and ping.showShape and now >= ping.nextLOSAt then
                ping.nextLOSAt = now + kPingLOSInterval
                self:UpdatePingLOS(ping, coords, now)
            end

            if ping.distanceText then
                local distance = (ping.point - coords.origin):GetLength()
                local distanceString = string.format(PingLabels.Get("distance_units"), math.floor(distance + 0.5))
                ping.distanceText:SetText(distanceString)
            end

            local distanceWidth = ping.distanceMaxWidth or 0
            local blockWidth = math.max(kPingShapeSize, ping.iconSize or 0, ping.nameWidth or 0, ping.typeWidth or 0, distanceWidth, ping.locationWidth or 0)
            local blockHalfWidth = blockWidth / 2

            local screenPosition = GetClampedScreenPosition(ping.point, kPingScreenMargin)
            local minX = kPingScreenMargin - blockHalfWidth
            local maxX = Client.GetScreenWidth() - kPingScreenMargin - blockHalfWidth
            local minY = kPingScreenMargin - ping.blockTop
            local maxY = Client.GetScreenHeight() - kPingScreenMargin - ping.blockBottom
            local rootX = ClampBlockPosition(screenPosition.x, minX, maxX)
            local rootY = ClampBlockPosition(screenPosition.y, minY, maxY)
            ping.root:SetPosition(Vector(rootX, rootY, 0))

            if ping.nameText then
                ping.nameText:SetIsVisible(true)
            end
            if ping.iconItem then
                ping.iconItem:SetIsVisible(true)
            end
            if ping.typeText then
                ping.typeText:SetIsVisible(true)
            end
            if ping.distanceText then
                ping.distanceText:SetIsVisible(true)
            end
            if ping.locationText then
                ping.locationText:SetIsVisible(true)
            end
        end

    end

    PingMinimapMarkers.Update(self.pings, now, kPingDisplayDuration)
end

function GUIPingDisplay:OnResolutionChanged(oldX, oldY, newX, newY)
    -- Text scale is handled by GUIMakeFontScale; nothing cached here.
    PingMinimapMarkers.OnResolutionChanged()
end
