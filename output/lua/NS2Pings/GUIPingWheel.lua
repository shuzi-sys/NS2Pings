-- NS2Pings Step 3: world-anchored wheel with sector wedges, labels, and
-- crosshair-based selection.

Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")
Script.Load("lua/NS2Pings/PingUISounds.lua")
Script.Load("lua/NS2Pings/NS2PingsVanillaPing.lua")

class 'GUIPingWheel' (GUIScript)

local DEBUG = NS2PINGS_DEBUG ~= false

local kTag = "[NS2PINGS]"

-- World anchor.
local kAnchorDistance = 10.0
local kBehindDot = 0.1

-- Wheel angular radius, then projected to pixels.
local kWheelHalfAngle = math.rad(9)
local kMinRadiusFraction = 0.08
local kMaxRadiusFraction = 0.20
local kFallbackRadius = 170
local kPingWheelScale = 1.15
-- Commander wheel is screen-centered on the cursor, so it uses a fixed base
-- radius instead of the on-foot FOV projection.
local kCommanderWheelRadius = 150
local kCommanderMinimapWheelRadius = 50
local kCommanderPingRange = 1000

-- Big-map ping placement (non-commander). The wheel reuses the compact
-- commander minimap look; only the target acquisition differs.
local kMapWheelRadius = 50
local kMapPingTraceHeight = 500
local kMapPingTraceDown = 1000
local kMapFooterOffsetY = 40
local kMapFooterLayer = (kGUILayerBigMap or 15) + 1
local kMapFooterText = "Press scroll button to unlock for ping placement"

-- Sectors, selection zones, and wedge layout, relative to Rout.
local kSectorCount = 8
local kSectorAngle = 2 * math.pi / kSectorCount
local kBaseCenterMarkerRadiusScale = 0.25
local kMinCenterMarkerRadiusScale = 0.05
local kInverseOvershootMaxPercent = 200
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

-- Ping target selection: world plus players/structures and dropped weapons,
-- without held weapons, triggers, pathing, ragdolls, loose props, or
-- invisible collision geometry.
local kMaxPingRange = 100
-- Trace fractions are normalized over the 100-unit ray, so 0.01 is ~1 unit.
-- Ties within this tolerance prefer the entity trace, then select_visible.
local kPingTraceTieTolerance = 0.01
local kPingMarkerSize = 8
local kPingMarkerColor = Color(0.2, 1.0, 1.0, 0.95)
local kNoTargetColor = Color(1.0, 0.35, 0.35, 1.0)

-- Set kAllowAirPing to false to restore "No target" when nothing is hit.
local kAllowAirPing = true
local kAirPingDistance = 40

local kPingTargetMask = CreateMaskExcludingGroups(
    PhysicsGroup.TriggerGroup,
    PhysicsGroup.PathingGroup,
    PhysicsGroup.CollisionGeometryGroup,
    PhysicsGroup.RagdollGroup,
    PhysicsGroup.CommanderPropsGroup,
    PhysicsGroup.AllowBulletsPropsGroup,
    PhysicsGroup.WeaponGroup,
    PhysicsGroup.ProjectileGroup,
    PhysicsGroup.WebsGroup,
    PhysicsGroup.PlayerControllersGroup,
    PhysicsGroup.BigPlayerControllersGroup)

local kProjectionPrintInterval = 0.25
local kPollGraceSeconds = 0.15
local kPollFalseReadingsToClose = 2
local kRepeatPrintEvery = 30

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

local function GetMinimapCursorInfo(cursorX, cursorY)

    local minimapScript = ClientUI and ClientUI.GetScript and ClientUI.GetScript("GUIMinimapFrame") or nil
    if not minimapScript or not minimapScript.GetMinimapItem then
        return nil
    end

    local containsPoint, withinX, withinY = GUIItemContainsPoint(
        minimapScript:GetMinimapItem(), cursorX, cursorY)
    if not containsPoint then
        return nil
    end

    local size = minimapScript:GetMinimapSize()
    if not size or size.x <= 0 or size.y <= 0 then
        return nil
    end

    return withinX / size.x, withinY / size.y

end

local function GetBigMapScript()
    local minimap = ClientUI and ClientUI.GetScript and ClientUI.GetScript("GUIMinimapFrame") or nil
    if not minimap or not minimap.GetMinimapItem or not minimap.background then
        return nil
    end
    return minimap
end

local function IsBigMapOpenForNonCommander()

    local minimap = GetBigMapScript()
    if not minimap then
        return false
    end

    local player = Client.GetLocalPlayer()
    if not player or (player.isa and player:isa("Commander")) then
        return false
    end

    if not GUIMinimapFrame or minimap.comMode ~= GUIMinimapFrame.kModeBig then
        return false
    end

    return minimap.visible ~= false and minimap.background:GetIsVisible()

end

local function IsBigMapPingContext()

    if not IsBigMapOpenForNonCommander() then
        return false
    end

    local player = Client.GetLocalPlayer()
    if not player then
        return false
    end

    if PlayerUI_GetIsSpecating and PlayerUI_GetIsSpecating() then
        return false
    end

    if PlayerUI_IsAReadyRoomPlayer and PlayerUI_IsAReadyRoomPlayer() then
        return false
    end

    if not (PlayerUI_IsOnMarineTeam() or PlayerUI_IsOnAlienTeam()) then
        return false
    end

    -- Dead players may ping, but only through the big map. GetPlayerIsSpawning
    -- can be true while they choose a hive/base, so it must not block this map
    -- context. The first-person path is blocked separately in GetOpenGate and
    -- AcquireQuickPingTarget.
    if not HasMixin(player, "Live") then
        return false
    end

    return true

end

local function GetBigMapCursorInfo()
    local minimap = GetBigMapScript()
    if not minimap or not GUIMinimapFrame or minimap.comMode ~= GUIMinimapFrame.kModeBig then
        return nil
    end

    local cursorX, cursorY = Client.GetCursorPosScreen()
    local containsPoint, withinX, withinY = GUIItemContainsPoint(
        minimap:GetMinimapItem(), cursorX, cursorY)
    if not containsPoint then
        return nil
    end

    local size = minimap:GetMinimapSize()
    if not size or size.x <= 0 or size.y <= 0 then
        return nil
    end

    return withinX / size.x, withinY / size.y, cursorX, cursorY
end

local function ClampWheelRadius(radius)
    local minDim = math.min(Client.GetScreenWidth(), Client.GetScreenHeight())
    return Clamp(radius, minDim * 0.03, minDim * 0.45)
end

function GUIPingWheel:IsBigMapPingContext()
    return IsBigMapPingContext()
end

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
end

local function FormatTime()
    return string.format("%.3f", Shared.GetTime())
end

local function FormatVector(v)
    return string.format("%.1f,%.1f,%.1f", v.x, v.y, v.z)
end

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

-- Keep a single-line help/no-target label inside the wheel footprint. Long
-- translations wrap to at most two lines instead of running off screen.
local function FitTextToWidth(textItem, text, maxWidth, maxLines)
    if not textItem or not text or text == "" or not maxWidth or maxWidth <= 0 then
        return text
    end
    if GetScaledTextWidth(textItem, text) <= maxWidth then
        return text
    end
    return WordWrap(textItem, text, 0, maxWidth, maxLines or 2)
end

local function GetTraceField(trace, field)
    if not trace then
        return "nil"
    end
    local ok, value = pcall(function() return trace[field] end)
    if not ok then
        return "unavailable"
    end
    return tostring(value)
end

local function IsPingEntityTrace(trace)

    local entity = trace and trace.entity
    if not entity or not entity.isa then
        return false
    end

    -- Players and structures derive from ScriptActor. Keep the Player check
    -- explicit so a player is still an entity if the hierarchy changes.
    return entity:isa("Player") or entity:isa("ScriptActor")

end

local function FormatTraceSummary(trace)
    if not trace then
        return "nil"
    end
    local endPoint = trace.endPoint or Vector(0, 0, 0)
    local normal = trace.normal or Vector(0, 0, 0)
    return "f=" .. string.format("%.4f", trace.fraction or 1)
        .. " p=" .. FormatVector(endPoint)
        .. " n=" .. FormatVector(normal)
end

local function GetPlayerClassLabel(player)

    if not player then
        return "nil"
    end

    if player:isa("Commander") then
        return "Commander"
    end
    if player:isa("Spectator") then
        return "Spectator"
    end
    if player:isa("ReadyRoomPlayer") then
        return "ReadyRoomPlayer"
    end
    if player:isa("Exo") then
        return "Exo"
    end
    if player:isa("Marine") then
        return "Marine"
    end
    if player:isa("Alien") then
        return "Alien"
    end

    return "Other"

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
            if iconPath and CheckPingIcon(iconPath) then
                self.sectorIcons[i] = CreateSectorIcon(self.root, iconPath, PingConfig.GetPingColor(key))
            end
        end
    end

end

function GUIPingWheel:Initialize()

    self.wheelOpen = false
    self.wheelValid = false
    self.commanderMode = false
    self.minimapMode = false
    self.compactMode = false
    self.mapMode = false
    self.cursorMode = false
    self.mapCursorOwned = false
    self.wheelCursorOwned = false
    self.mapCursorToggleConsumed = false
    self.mapFooterText = nil
    self.openKeyDown = nil
    self.pendingOpen = nil
    self.latchKey = nil
    self.quickKeyDown = {}
    -- Physical key state seen by this script. This bridges the gap when
    -- another GUI consumes a key-down before InputHandler updates _keyState.
    self.heldKeys = {}
    NS2Pings_MapCursorActive = false
    self.waitForPUp = false
    self.latchFalseCount = 0
    self.latchBlockCount = 0
    self.pollFalseCount = 0
    self.openTime = 0
    self.repeatIgnoredCount = 0
    self.lastBlockedReason = nil
    self.anchorDir = nil
    self.wheelCenterScreen = nil
    self.radiusPixels = 0
    self.lastProjectionPrintTime = 0
    self.highlightedType = nil
    self.lastHoverSlot = nil
    self.hoverSoundArmed = false
    self.pingTarget = nil
    self.lastCenterLayoutRadius = nil
    self.debugZoneItems = nil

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
            if iconPath and CheckPingIcon(iconPath) then
                self.sectorIcons[i] = CreateSectorIcon(self.root, iconPath, PingConfig.GetPingColor(key))
            end
        end
    end

    self.centerImage = nil
    if CheckPingIcon(kCenterTexture) then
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

    -- GUIPing precedent: world-projected GUI updates every frame.
    self.updateInterval = 0

    if PingUISounds and PingUISounds.Precache then
        PingUISounds.Precache()
    end

    Print(kTag .. " GUIPingWheel initialized sectors=" .. tostring(kSectorCount))

end

function GUIPingWheel:Uninitialize()

    self:HideMapCursor("uninitialize")
    self:HideWheelCursor("uninitialize")
    self:DestroyMapFooter()
    self:DestroyDebugZones()
    self.pendingOpen = nil

    if self.wheelOpen then
        self:CloseWheel("uninitialize")
    end

    if self.pingMarker then
        GUI.DestroyItem(self.pingMarker)
        self.pingMarker = nil
    end

    if self.root then
        GUI.DestroyItem(self.root)
        self.root = nil
        self.sectorItems = nil
        self.sectorIcons = nil
        self.centerImage = nil
        self.centerText = nil
        self.centerDescriptionText = nil
        self.helpTopText = nil
        self.helpBottomText = nil
        self.noTargetText = nil
    end

    self.pingTarget = nil
    self.heldKeys = {}

    DebugPrint(kTag .. " GUIPingWheel uninitialized")

end

function GUIPingWheel:OnResolutionChanged(oldX, oldY, newX, newY)

    if self.mapFooterText then
        self.mapFooterText:SetScale(GetScaledVector())
        GUIMakeFontScale(self.mapFooterText)
        self.mapFooterText:SetPosition(Vector(0, GUIScale(-kMapFooterOffsetY), 0))
    end

    if self.wheelOpen then
        self:UpdateWheelProjection()
    end

end

-- Single gate for opening. Change this function only if the policy changes.
function GUIPingWheel:GetOpenGate()

    local player = Client.GetLocalPlayer()
    if not player then
        return false, "no_player"
    end

    if ChatUI_EnteringChatMessage() then
        return false, "chat"
    end

    if MainMenu_GetIsOpened() then
        return false, "menu"
    end

    local isCommander = player:isa("Commander")
    if not isCommander and (not HasMixin(player, "Live") or not player:GetIsAlive()) then
        -- Dead players only get the map-anchored ping path.
        if not IsBigMapPingContext() then
            return false, "dead"
        end
    end

    if PlayerUI_GetIsSpecating() then
        return false, "spectator"
    end

    if PlayerUI_IsAReadyRoomPlayer() then
        return false, "readyroom"
    end

    if not (PlayerUI_IsOnMarineTeam() or PlayerUI_IsOnAlienTeam()) then
        return false, "team"
    end

    -- While the regular player's big map is open, the world wheel must not
    -- open. The player first unlocks the cursor with the scroll button, then
    -- opens the compact map wheel over the map.
    if not isCommander and IsBigMapOpenForNonCommander() then
        if not IsBigMapPingContext() then
            return false, "map_blocked"
        end
        if not MouseTracker_GetIsVisible() then
            return false, "map_locked"
        end
        if not self.wheelOpen and not GetBigMapCursorInfo() then
            return false, "map_outside"
        end
    end

    return true, "ok"

end

-- Captures the target immediately. Delayed opening stores this context so the
-- ping point corresponds to the initial press, not to where the cursor is
-- after the delay.
function GUIPingWheel:CaptureOpenContext()

    local player = Client.GetLocalPlayer()
    local isCommander = player ~= nil and player.isa and player:isa("Commander") or false
    local context = { isCommander = isCommander }

    if not isCommander and IsBigMapPingContext() then
        context.mapMMX, context.mapMMY, context.mapCursorX, context.mapCursorY = GetBigMapCursorInfo()
        if not context.mapMMX then
            return nil, "map_outside"
        end
    end

    context.coords = GetRenderCameraCoords()
    if not context.coords and not context.mapMMX then
        return nil, "no_camera"
    end

    if isCommander then
        context.cursorX, context.cursorY = Client.GetCursorPosScreen()
        context.mmX, context.mmY = GetMinimapCursorInfo(context.cursorX, context.cursorY)
        if context.mmX ~= nil then
            self:AcquireCommanderMinimapPingTarget(context.mmX, context.mmY)
        else
            self:AcquireCommanderPingTarget(context.cursorX, context.cursorY)
        end
    elseif context.mapMMX ~= nil then
        self:AcquireMapPingTarget(context.mapMMX, context.mapMMY)
    else
        self:AcquirePingTarget(context.coords)
    end

    context.target = self.pingTarget
    return context

end

function GUIPingWheel:StartWheelOpen(key)

    local canOpen, reason = self:GetOpenGate()
    if not canOpen then
        self:LogBlocked(reason)
        return false
    end

    if self.waitForPUp then
        self.latchBlockCount = self.latchBlockCount + 1
        return true
    end

    local delay = PingConfig.GetOpenWheelDelay()
    if delay > 0 then
        local context, contextReason = self:CaptureOpenContext()
        if not context then
            Print(kTag .. " OPEN_FAILED " .. tostring(contextReason))
            return false
        end

        self.pendingOpen = {
            key = key,
            startTime = Shared.GetTime(),
            context = context,
        }
        self:ClaimOfficialPing(key, true)
        DebugPrint(kTag .. " OPEN_PENDING delay=" .. string.format("%.2f", delay)
            .. " key=" .. tostring(key)
            .. " t=" .. FormatTime())
        return false
    end

    if self:OpenWheel() then
        self.openKeyDown = key
        self:ClaimOfficialPing(key, true)
    end

    return false

end

function GUIPingWheel:LogBlocked(reason)

    if self.lastBlockedReason ~= reason then
        self.lastBlockedReason = reason
        DebugPrint(kTag .. " OPEN_BLOCKED reason=" .. reason .. " t=" .. FormatTime())
    end

end

function GUIPingWheel:ComputeRadiusPixels(coords)

    local halfAngle = kWheelHalfAngle
    local forward = coords.zAxis
    local up = coords.yAxis

    local p0 = coords.origin + forward * kAnchorDistance
    local p1 = coords.origin + (forward * math.cos(halfAngle) + up * math.sin(halfAngle)) * kAnchorDistance

    local s0 = Client.WorldToScreen(p0)
    local s1 = Client.WorldToScreen(p1)

    local radius = (s1 - s0):GetLength()
    if not radius or radius ~= radius or radius <= 0 then
        radius = GUIScale(kFallbackRadius)
    end

    local minDim = math.min(Client.GetScreenWidth(), Client.GetScreenHeight())
    local sizeScale = self.compactMode and PingConfig.GetSimplifiedWheelSize() or PingConfig.GetDetailedWheelSize()
    local finalRadius = Clamp(radius, minDim * kMinRadiusFraction, minDim * kMaxRadiusFraction)
        * kPingWheelScale * sizeScale
    return Clamp(finalRadius, minDim * 0.03, minDim * 0.45)

end

function GUIPingWheel:AcquireCommanderPingTarget(screenX, screenY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"

    if player and screenX and screenY then

        local pick = Client.CreatePickingRayXY(screenX, screenY)
        if pick then

            pick = GetNormalizedVector(pick)
            local start = player:GetOrigin()
            local endPoint = start + pick * kCommanderPingRange
            local trace = Shared.TraceRay(start, endPoint, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - start):GetLength()
                traceSource = "commander_cursor"
            end

        end

    end

    self.pingTarget = {
        hit = hit,
        kind = kind,
        point = point,
        normal = normal,
        entity = nil,
        distance = distance,
        traceSource = traceSource,
    }

    local pointString = hit and FormatVector(point) or "none"
    local normalString = hit and FormatVector(normal) or "none"

    Print(kTag .. " PINGTARGET hit=" .. tostring(hit)
        .. " kind=" .. kind
        .. " point=" .. pointString
        .. " normal=" .. normalString
        .. " entity=nil"
        .. " dist=" .. string.format("%.1f", distance)
        .. " trace=" .. traceSource)

end

function GUIPingWheel:AcquireCommanderMinimapPingTarget(mmX, mmY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"

    if player and mmX and mmY and MinimapToWorld then

        local startPos = MinimapToWorld(player, mmX, mmY)
        if startPos then

            startPos.y = player:GetOrigin().y
            local endPos = startPos + Vector(0, -200, 0)
            local trace = Shared.TraceRay(startPos, endPos, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - startPos):GetLength()
                traceSource = "commander_minimap"
            end

        end

    end

    self.pingTarget = {
        hit = hit,
        kind = kind,
        point = point,
        normal = normal,
        entity = nil,
        distance = distance,
        traceSource = traceSource,
    }

    local pointString = hit and FormatVector(point) or "none"
    local normalString = hit and FormatVector(normal) or "none"

    Print(kTag .. " PINGTARGET hit=" .. tostring(hit)
        .. " kind=" .. kind
        .. " point=" .. pointString
        .. " normal=" .. normalString
        .. " entity=nil"
        .. " dist=" .. string.format("%.1f", distance)
        .. " trace=" .. traceSource)

end

-- Big map -> world -> floor. The primary trace is the same one used by the
-- commander minimap ping; the high trace is a fallback for maps where the
-- local player is not above the target floor.
function GUIPingWheel:AcquireMapPingTarget(mmX, mmY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"
    local startY = 0
    local traceFraction = 1

    if player and mmX and mmY and MinimapToWorld then

        local startPos = MinimapToWorld(player, mmX, mmY)
        if startPos then

            startPos.y = player:GetOrigin().y
            startY = startPos.y
            local endPos = startPos + Vector(0, -200, 0)
            local trace = Shared.TraceRay(startPos, endPos, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - startPos):GetLength()
                traceSource = "map_cursor"
                traceFraction = trace.fraction
            else
                local heightmap = GetHeightmap()
                local elevation = nil
                if heightmap and heightmap.GetElevation then
                    elevation = heightmap:GetElevation(startPos.x, startPos.z)
                end
                if not elevation then
                    elevation = player:GetOrigin().y
                end

                local highStart = Vector(startPos.x, elevation + kMapPingTraceHeight, startPos.z)
                startY = highStart.y
                local highEnd = highStart + Vector(0, -kMapPingTraceDown, 0)
                local highTrace = Shared.TraceRay(highStart, highEnd, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

                if highTrace and highTrace.fraction < 1 then
                    hit = true
                    kind = "world"
                    point = highTrace.endPoint
                    normal = highTrace.normal or Vector(0, 0, 0)
                    distance = (point - highStart):GetLength()
                    traceSource = "map_cursor_high"
                    traceFraction = highTrace.fraction
                end
            end

        end

    end

    self.pingTarget = {
        hit = hit,
        kind = kind,
        point = point,
        normal = normal,
        entity = nil,
        distance = distance,
        traceSource = traceSource,
    }

    local pointString = hit and FormatVector(point) or "none"
    local normalString = hit and FormatVector(normal) or "none"
    local worldX = point.x
    local worldZ = point.z

    Print(kTag .. " PINGTARGET hit=" .. tostring(hit)
        .. " kind=" .. kind
        .. " point=" .. pointString
        .. " normal=" .. normalString
        .. " entity=nil"
        .. " dist=" .. string.format("%.1f", distance)
        .. " trace=" .. traceSource
        .. " mm=" .. string.format("%.3f,%.3f", mmX or 0, mmY or 0)
        .. " startY=" .. string.format("%.1f", startY)
        .. " fraction=" .. string.format("%.3f", traceFraction)
        .. " xz=" .. string.format("%.1f,%.1f", worldX, worldZ))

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

function GUIPingWheel:ShowMapCursor()

    if MouseTracker_GetIsVisible() then
        return false
    end

    MouseTracker_SetIsVisible(true, "ui/Cursor_MenuDefault.dds", true)
    self.mapCursorOwned = true
    NS2Pings_MapCursorActive = true
    DebugPrint(kTag .. " MAP_CURSOR show t=" .. FormatTime())
    return true

end

function GUIPingWheel:HideMapCursor(reason)

    if not self.mapCursorOwned then
        self.mapCursorToggleConsumed = false
        return false
    end

    self.mapCursorOwned = false
    self.mapCursorToggleConsumed = false
    NS2Pings_MapCursorActive = false

    if MouseTracker_GetIsVisible() then
        MouseTracker_SetIsVisible(false)
    end

    DebugPrint(kTag .. " MAP_CURSOR hide reason=" .. tostring(reason)
        .. " t=" .. FormatTime())
    return true

end

function GUIPingWheel:ShowWheelCursor()

    if MouseTracker_GetIsVisible() then
        return false
    end

    MouseTracker_SetIsVisible(true, "ui/Cursor_MenuDefault.dds", true)
    self.wheelCursorOwned = true
    DebugPrint(kTag .. " WHEEL_CURSOR show t=" .. FormatTime())
    return true

end

function GUIPingWheel:HideWheelCursor(reason)

    if not self.wheelCursorOwned then
        return false
    end

    self.wheelCursorOwned = false

    if MouseTracker_GetIsVisible() then
        MouseTracker_SetIsVisible(false)
    end

    DebugPrint(kTag .. " WHEEL_CURSOR hide reason=" .. tostring(reason)
        .. " t=" .. FormatTime())
    return true

end

function GUIPingWheel:GetOrCreateMapFooter()

    if self.mapFooterText then
        return self.mapFooterText
    end

    local text = GetGUIManager():CreateTextItem()
    text:SetAnchor(GUIItem.Middle, GUIItem.Bottom)
    text:SetTextAlignmentX(GUIItem.Align_Center)
    text:SetTextAlignmentY(GUIItem.Align_Max)
    text:SetFontName(Fonts.kAgencyFB_Small)
    text:SetScale(GetScaledVector())
    GUIMakeFontScale(text)
    text:SetColor(Color(1, 1, 1, 0.85))
    text:SetLayer(kMapFooterLayer)
    text:SetText(PingConfig.GetMapFooterText())
    text:SetPosition(Vector(0, GUIScale(-kMapFooterOffsetY), 0))
    text:SetIsVisible(false)

    self.mapFooterText = text
    return text

end

function GUIPingWheel:DestroyMapFooter()

    if self.mapFooterText then
        GUI.DestroyItem(self.mapFooterText)
        self.mapFooterText = nil
    end

end

function GUIPingWheel:UpdateMapFooter()

    local show = IsBigMapPingContext() and not MouseTracker_GetIsVisible() and not self.wheelOpen

    if not show then
        if self.mapFooterText then
            self.mapFooterText:SetIsVisible(false)
        end
        return
    end

    local text = self:GetOrCreateMapFooter()
    local footerString = PingConfig.GetMapFooterText()
    if text:GetText() ~= footerString then
        text:SetText(footerString)
    end
    text:SetIsVisible(true)

end

function GUIPingWheel:UpdateMapPlacement()

    local mapOpen = IsBigMapOpenForNonCommander()
    local context = mapOpen and IsBigMapPingContext()

    if self.mapCursorOwned then
        if not context then
            self:HideMapCursor("context_lost")
        elseif not MouseTracker_GetIsVisible() then
            -- Another system popped the cursor; drop ownership without
            -- popping someone else's cursor later.
            self.mapCursorOwned = false
            self.mapCursorToggleConsumed = false
            NS2Pings_MapCursorActive = false
        end
    elseif not mapOpen then
        self.mapCursorToggleConsumed = false
    end

    if self.wheelOpen and self.mapMode and not context then
        self:CloseWheel("map_closed")
    end

    self:UpdateMapFooter()

end

function GUIPingWheel:CanUseQuickPing()

    local player = Client.GetLocalPlayer()
    if not player then
        return false
    end

    if player.isa and player:isa("Commander") then
        return true
    end

    if not HasMixin(player, "Live") or player:GetIsAlive() then
        return true
    end

    -- Dead players may only quick-ping through the big map with the cursor
    -- unlocked.
    return IsBigMapPingContext() and MouseTracker_GetIsVisible()

end

function GUIPingWheel:AcquireQuickPingTarget()

    local player = Client.GetLocalPlayer()
    if not player then
        return nil
    end

    if not self:CanUseQuickPing() then
        return nil
    end

    if IsBigMapOpenForNonCommander() and MouseTracker_GetIsVisible() then
        local mmX, mmY = GetBigMapCursorInfo()
        if not mmX then
            return nil
        end
        self:AcquireMapPingTarget(mmX, mmY)
        return self.pingTarget
    end

    local isCommander = player.isa and player:isa("Commander") or false
    if isCommander then
        local cursorX, cursorY = Client.GetCursorPosScreen()
        local mmX, mmY = GetMinimapCursorInfo(cursorX, cursorY)
        if mmX ~= nil then
            self:AcquireCommanderMinimapPingTarget(mmX, mmY)
        else
            self:AcquireCommanderPingTarget(cursorX, cursorY)
        end
        return self.pingTarget
    end

    local coords = GetRenderCameraCoords()
    if not coords then
        return nil
    end
    self:AcquirePingTarget(coords)
    return self.pingTarget

end

function GUIPingWheel:QuickPing(pingType)

    local target = self:AcquireQuickPingTarget()
    if target and target.hit then
        Print(kTag .. " QUICK_PING type=" .. tostring(pingType)
            .. " kind=" .. tostring(target.kind)
            .. " trace=" .. tostring(target.traceSource)
            .. " point=" .. FormatVector(target.point))
        self:SendPingRequest(pingType, target)
    end

end

function GUIPingWheel:AcquirePingTarget(coords)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local screenWidth = Client.GetScreenWidth()
    local screenHeight = Client.GetScreenHeight()
    local pick = Client.CreatePickingRayXY(screenWidth / 2, screenHeight / 2)

    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local entity = nil
    local distance = 0
    local traceSource = "none"
    local winner = "none"

    if coords and pick then

        pick = GetNormalizedVector(pick)
        local start = coords.origin
        local endPoint = start + pick * kMaxPingRange
        local filter = player and EntityFilterOne(player) or EntityFilterAll()

        local function RunTrace(label, collisionRep, mask)

            local attempt = Shared.TraceRay(start, endPoint, collisionRep, mask, filter)

            if DEBUG then

                local attemptFraction = attempt and attempt.fraction or 1
                local attemptEnd = attempt and attempt.endPoint or Vector(0, 0, 0)
                local attemptNormal = attempt and attempt.normal or Vector(0, 0, 0)
                local attemptEntity = attempt and attempt.entity or nil

                DebugPrint(kTag .. " PINGTARGET_DEBUG trace=" .. label
                    .. " mask=" .. tostring(mask)
                    .. " origin=" .. FormatVector(start)
                    .. " dir=" .. FormatVector(pick)
                    .. " max=" .. tostring(kMaxPingRange)
                    .. " fraction=" .. string.format("%.4f", attemptFraction)
                    .. " endPoint=" .. FormatVector(attemptEnd)
                    .. " normal=" .. FormatVector(attemptNormal)
                    .. " entity=" .. (attemptEntity and attemptEntity:GetClassName() or "nil")
                    .. " surface=" .. GetTraceField(attempt, "surface")
                    .. " physicsGroup=" .. GetTraceField(attempt, "physicsGroup")
                    .. " hitGroup=" .. GetTraceField(attempt, "hitGroup"))

            end

            return attempt

        end

        -- Always run all three traces on the same ray. The closest hit wins so
        -- a wall seen only by bullets/Default can override a farther Select hit.
        local selectAttempt = RunTrace("select_visible", CollisionRep.Select, kPingTargetMask)
        local defaultAttempt = RunTrace("default_visible", CollisionRep.Default, kPingTargetMask)
        local bulletsAttempt = RunTrace("bullets", CollisionRep.Default, PhysicsMask.Bullets)

        local selectHit = selectAttempt ~= nil and (selectAttempt.fraction or 1) < 1
        local defaultHit = defaultAttempt ~= nil and (defaultAttempt.fraction or 1) < 1
        local bulletsHit = bulletsAttempt ~= nil and (bulletsAttempt.fraction or 1) < 1

        local entityTrace = (selectHit and IsPingEntityTrace(selectAttempt)) and selectAttempt or nil

        -- Entity hits are only valid while no world trace (Default/Bullets) is
        -- closer by more than the tolerance. A visible entity in front of a wall
        -- still wins; an entity behind a closer wall does not.
        local worldFraction = nil
        if defaultHit then
            worldFraction = defaultAttempt.fraction
        end
        if bulletsHit and (worldFraction == nil or bulletsAttempt.fraction < worldFraction) then
            worldFraction = bulletsAttempt.fraction
        end
        local entityAllowed = entityTrace ~= nil
            and (worldFraction == nil or entityTrace.fraction <= worldFraction + kPingTraceTieTolerance)

        local winningTrace = nil
        local winningSource = nil

        if entityAllowed then
            winningTrace = entityTrace
            winningSource = "select_visible"
            winner = "entity"
        else
            -- First trace on ties: select_visible, then default_visible, then bullets.
            local function Consider(trace, source)
                if not trace or (trace.fraction or 1) >= 1 then
                    return
                end
                if not winningTrace then
                    winningTrace = trace
                    winningSource = source
                elseif trace.fraction < winningTrace.fraction - kPingTraceTieTolerance then
                    winningTrace = trace
                    winningSource = source
                end
            end

            Consider(selectAttempt, "select_visible")
            Consider(defaultAttempt, "default_visible")
            Consider(bulletsAttempt, "bullets")

            winner = winningSource or "none"
        end

        if winningTrace then

            hit = true
            normal = winningTrace.normal or Vector(0, 0, 0)
            traceSource = winningSource

            if winner == "entity" then
                kind = "entity"
                entity = winningTrace.entity
                -- Mobile players use the exact hit point. Static targets keep
                -- the current origin snap (ResourcePoints must stay centred).
                if entity:isa("Player") then
                    point = winningTrace.endPoint or entity:GetOrigin()
                else
                    point = entity:GetOrigin()
                end
            else
                -- World winner: use the hit surface, even if the trace touched
                -- an entity. Only the select_visible entity path uses GetOrigin.
                kind = "world"
                point = winningTrace.endPoint
            end

            distance = (point - start):GetLength()

        elseif kAllowAirPing then

            hit = true
            kind = "air"
            point = start + pick * kAirPingDistance
            normal = Vector(0, 0, 0)
            distance = kAirPingDistance
            traceSource = "air"
            winner = "air"

            if DEBUG then
                DebugPrint(kTag .. " PINGTARGET_DEBUG trace=air"
                    .. " kind=air"
                    .. " origin=" .. FormatVector(start)
                    .. " dir=" .. FormatVector(pick)
                    .. " dist=" .. tostring(kAirPingDistance)
                    .. " point=" .. FormatVector(point)
                    .. " normal=" .. FormatVector(normal))
            end

        end

        if DEBUG then
            DebugPrint(kTag .. " PINGTARGET_TRACES"
                .. " select=" .. FormatTraceSummary(selectAttempt)
                .. " default=" .. FormatTraceSummary(defaultAttempt)
                .. " bullets=" .. FormatTraceSummary(bulletsAttempt)
                .. " winner=" .. tostring(winner))
        end

    end

    self.pingTarget = {
        hit = hit,
        kind = kind,
        point = point,
        normal = normal,
        entity = entity,
        distance = distance,
        traceSource = traceSource,
    }

    local pointString = hit and FormatVector(point) or "none"
    local normalString = hit and FormatVector(normal) or "none"
    local entityString = entity and entity:GetClassName() or "nil"

    Print(kTag .. " PINGTARGET hit=" .. tostring(hit)
        .. " kind=" .. kind
        .. " point=" .. pointString
        .. " normal=" .. normalString
        .. " entity=" .. entityString
        .. " dist=" .. string.format("%.1f", distance)
        .. " trace=" .. traceSource)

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
        local topHeight = GetScaledTextHeight(self.helpTopText, self.helpTopText:GetText())
        self.helpTopText:SetPosition(Vector(0, -helpDistance - topHeight / 2, 0))
    end
    if self.helpBottomText then
        self.helpBottomText:SetText(FitTextToWidth(self.helpBottomText,
            PingLabels.Get("help_hold_release"), helpMaxWidth, 2))
        local bottomHeight = GetScaledTextHeight(self.helpBottomText, self.helpBottomText:GetText())
        self.helpBottomText:SetPosition(Vector(0, helpDistance + bottomHeight / 2, 0))
    end
    if self.noTargetText then
        self.noTargetText:SetText(FitTextToWidth(self.noTargetText,
            PingLabels.Get("no_target"), helpMaxWidth, 2))
        local noTargetHeight = GetScaledTextHeight(self.noTargetText, self.noTargetText:GetText())
        local noTargetY = self.centerBlockBottom
            and (self.centerBlockBottom + kNoTargetGap + noTargetHeight / 2)
            or kNoTargetOffsetY
        self.noTargetText:SetPosition(Vector(0, noTargetY, 0))
    end

    self:UpdateDebugZones(radius)

end

-- DEBUG: temporary visualization for the center marker hitbox, sector area,
-- and overshoot ring. Remove this block together with the debug option.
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

    if DEBUG and Shared.GetTime() - (self.lastDebugZonesLogTime or 0) >= 1 then
        self.lastDebugZonesLogTime = Shared.GetTime()
        Print(kTag .. " DEBUG_ZONES center=" .. FormatVector(Vector(centerX, centerY, 0))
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
            and NS2PingsResolvePingAction(pingType, targetEntity, player)
            or (NS2PingsAction and NS2PingsAction.default or 0)
        local teamNumber = self.teamNumber
        if not teamNumber and player and player.GetTeamNumber then
            teamNumber = player:GetTeamNumber()
        end
        local actionVisual = action ~= (NS2PingsAction and NS2PingsAction.default or 0)
            and PingLabels.GetActionVisual(action, teamNumber) or nil

        local name = actionVisual and PingLabels.Get(actionVisual.labelKey) or PingLabels.Get(key)
        -- Dynamic actions show only their label for now; descriptions can be
        -- added later without changing the resolver.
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

        local nameHeight = GetScaledTextHeight(self.centerText, nameText)
        local descHeight = GetScaledTextHeight(self.centerDescriptionText, wrapped)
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
        local noTargetHeight = GetScaledTextHeight(self.noTargetText, self.noTargetText:GetText())
        local y = self.centerBlockBottom and (self.centerBlockBottom + kNoTargetGap + noTargetHeight / 2) or kNoTargetOffsetY
        self.noTargetText:SetPosition(Vector(0, y, 0))
    end

    DebugPrint(kTag .. " HOVER type=" .. (key and tostring(PingLabels.typeByKey[key]) or "none")
        .. " key=" .. (key and tostring(key) or "none")
        .. " t=" .. FormatTime())

end

function GUIPingWheel:GetSlotKey(slot)
    if slot == 0 then
        return PingConfig.GetWheelCenterKey()
    end
    return self.slotKeys and self.slotKeys[slot] or nil
end

-- The first valid sector after opening is armed silently: the wheel-open sound
-- covers that moment. Subsequent sector changes play the team hover sound.
function GUIPingWheel:UpdateHoverSound(slot)

    local valid = slot ~= nil and slot >= 1
        and self.slotEnabled[slot] == true
        and self:GetSlotKey(slot) ~= nil

    if not self.hoverSoundArmed then
        self.hoverSoundArmed = true
        self.lastHoverSlot = valid and slot or nil
        return
    end

    if not valid then
        self.lastHoverSlot = nil
        return
    end

    if slot == self.lastHoverSlot then
        return
    end

    self.lastHoverSlot = slot

    if PingUISounds and PingUISounds.PlayHover then
        PingUISounds.PlayHover(self.teamType)
    end

end

function GUIPingWheel:GetSelectionOuterScale()
    return PingConfig.GetSelectionOuterScale()
end

-- Inverse overshoot shrinks the center marker hitbox. The sector hitbox starts
-- exactly at that same radius, so increasing this value moves sector selection
-- inward without ever covering the center marker completely.
function GUIPingWheel:GetWheelZoneScales()
    local percent = PingConfig.GetWheelInverseOvershootPercent()
    local t = percent / kInverseOvershootMaxPercent
    local centerScale = kBaseCenterMarkerRadiusScale
        + (kMinCenterMarkerRadiusScale - kBaseCenterMarkerRadiusScale) * t
    local outerScale = self:GetSelectionOuterScale()

    return centerScale, outerScale
end

function GUIPingWheel:IsOfficialPingKey(key)

    if not key or not PingConfig.GetSuppressVanillaPing() then
        return false
    end

    if not GetIsBinding then
        return false
    end

    return GetIsBinding(key, "PingLocation")

end

function GUIPingWheel:ClaimOfficialPing(key, down)
    if down and self:IsOfficialPingKey(key) and NS2PingsVanillaPing then
        NS2PingsVanillaPing.SuppressNext(key, down)
    end
end

function GUIPingWheel:GetSelectedSlot()

    if not self.wheelOpen or not self.wheelValid or not self.wheelCenterScreen or self.radiusPixels <= 0 then
        return nil
    end

    local selectionOrigin
    if self.commanderMode or self.mapMode or self.cursorMode then
        local cursorX, cursorY = Client.GetCursorPosScreen()
        selectionOrigin = Vector(cursorX, cursorY, 0)
    else
        selectionOrigin = Vector(Client.GetScreenWidth() / 2, Client.GetScreenHeight() / 2, 0)
    end

    local v = selectionOrigin - self.wheelCenterScreen
    local distance = v:GetLength()
    local centerScale, outerScale = self:GetWheelZoneScales()
    local centerRadius = self.radiusPixels * centerScale
    local outerRadius = self.radiusPixels * outerScale

    if distance > outerRadius then
        return nil
    end

    if distance <= centerRadius then
        return 0
    end

    local angle = math.atan2(v.y, v.x)
    local angleFromTop = (angle + math.pi / 2) % (2 * math.pi)
    local sectorIndex = math.floor((angleFromTop + kSectorAngle / 2) / kSectorAngle) % kSectorCount
    return sectorIndex + 1

end

function GUIPingWheel:GetSelection()

    if not self.wheelOpen or not self.wheelValid then
        return nil, nil
    end

    local slot = self:GetSelectedSlot()
    if slot == nil then
        return nil, nil
    end

    local key = self:GetSlotKey(slot)
    if not key then
        return nil, nil
    end

    return PingLabels.typeByKey[key], key

end

function GUIPingWheel:UpdateWheelProjection()

    if not self.wheelOpen then
        return false
    end

    if self.commanderMode or self.mapMode then

        if not self.wheelCenterScreen or self.radiusPixels <= 0 then
            self.wheelValid = false
            self:SetWheelVisible(false)
            return false
        end

        self.wheelValid = true
        self:UpdateWheelLayout(self.radiusPixels)
        self.root:SetPosition(Vector(self.wheelCenterScreen.x, self.wheelCenterScreen.y, 0))
        self:SetWheelVisible(true)

        if self.mapMode then
            self:UpdateMapPingMarker()
        else
            local commanderCoords = GetRenderCameraCoords()
            if commanderCoords then
                self:UpdatePingTargetMarker(commanderCoords)
            end
        end

        return true

    end

    if not self.anchorDir then
        return false
    end

    local coords = GetRenderCameraCoords()
    if not coords then
        self.wheelValid = false
        self:SetWheelVisible(false)
        return false
    end

    local dot = coords.zAxis:DotProduct(self.anchorDir)
    if dot <= kBehindDot then
        self.wheelValid = false
        self:SetWheelVisible(false)
        if Shared.GetTime() - self.lastProjectionPrintTime >= kProjectionPrintInterval then
            self.lastProjectionPrintTime = Shared.GetTime()
            DebugPrint(kTag .. " WHEEL t=" .. FormatTime()
                .. " valid=false reason=behind"
                .. " dot=" .. string.format("%.3f", dot)
                .. " origin=" .. FormatVector(coords.origin)
                .. " anchorDir=" .. FormatVector(self.anchorDir)
                .. " currentDir=" .. FormatVector(coords.zAxis))
        end
        return false
    end

    local anchorPoint = coords.origin + self.anchorDir * kAnchorDistance
    local wheelCenter = Client.WorldToScreen(anchorPoint)

    if not wheelCenter or wheelCenter.x ~= wheelCenter.x or wheelCenter.y ~= wheelCenter.y then
        self.wheelValid = false
        self:SetWheelVisible(false)
        return false
    end

    local radius = self:ComputeRadiusPixels(coords)
    self.wheelCenterScreen = wheelCenter
    self.radiusPixels = radius
    self.wheelValid = true

    self:UpdateWheelLayout(radius)
    self.root:SetPosition(Vector(wheelCenter.x, wheelCenter.y, 0))
    self:SetWheelVisible(true)
    self:UpdatePingTargetMarker(coords)

    if Shared.GetTime() - self.lastProjectionPrintTime >= kProjectionPrintInterval then
        self.lastProjectionPrintTime = Shared.GetTime()
        local player = Client.GetLocalPlayer()
        local screenCenter = Vector(Client.GetScreenWidth() / 2, Client.GetScreenHeight() / 2, 0)
        local distance = (wheelCenter - screenCenter):GetLength()
        local selectionType, selectionKey = self:GetSelection()
        local centerScale, outerScale = self:GetWheelZoneScales()
        DebugPrint(kTag .. " WHEEL t=" .. FormatTime()
            .. " dot=" .. string.format("%.3f", dot)
            .. " center=" .. FormatVector(wheelCenter)
            .. " screenCenter=" .. FormatVector(screenCenter)
            .. " dist=" .. string.format("%.1f", distance)
            .. " radius=" .. string.format("%.1f", radius)
            .. " centerRadius=" .. string.format("%.1f", radius * centerScale)
            .. " wheelRadius=" .. string.format("%.1f", radius * kSectorOuterRadiusScale)
            .. " selectionOuterRadius=" .. string.format("%.1f", radius * outerScale)
            .. " type=" .. (selectionType and tostring(selectionType) or "none")
            .. " key=" .. (selectionKey and tostring(selectionKey) or "none")
            .. " onScreen=" .. tostring(IsOnScreen(wheelCenter))
            .. " anchor=" .. FormatVector(anchorPoint)
            .. " origin=" .. FormatVector(coords.origin)
            .. " anchorDir=" .. FormatVector(self.anchorDir)
            .. " currentDir=" .. FormatVector(coords.zAxis)
            .. " fovDeg=" .. string.format("%.1f", player and math.deg(Client.GetEffectiveFov(player)) or 0)
            .. " res=" .. tostring(Client.GetScreenWidth()) .. "x" .. tostring(Client.GetScreenHeight()))
    end

    return true

end

function GUIPingWheel:OpenWheel(context)

    local contextReason
    if not context then
        context, contextReason = self:CaptureOpenContext()
    end
    if not context then
        Print(kTag .. " OPEN_FAILED " .. tostring(contextReason))
        return false
    end

    local player = Client.GetLocalPlayer()
    local isCommander = context.isCommander
    local coords = context.coords
    local mapMMX = context.mapMMX
    local mapMMY = context.mapMMY
    local mapCursorX = context.mapCursorX
    local mapCursorY = context.mapCursorY

    self.anchorDir = coords and coords.zAxis or nil
    self.wheelOpen = true
    self.wheelValid = false
    self.openTime = Shared.GetTime()
    self.pollFalseCount = 0
    self.repeatIgnoredCount = 0
    self.latchBlockCount = 0
    self.lastBlockedReason = nil
    self.lastProjectionPrintTime = Shared.GetTime()
    self.wheelCenterScreen = nil
    self.radiusPixels = 0
    self.pingTarget = context.target
    self.lastCenterLayoutRadius = nil

    local teamNumber = PlayerUI_GetTeamNumber()
    local teamType = PlayerUI_GetTeamType()

    self.commanderMode = isCommander
    self.mapMode = false
    self.minimapMode = false
    self.compactMode = false
    self.teamNumber = teamNumber
    self.teamType = teamType
    self.sectorColor, self.sectorHoverColor, self.markerColor, self.centerColor = GetWheelTeamColors(teamType)

    if self.pingMarker then
        self.pingMarker:SetColor(self.markerColor)
    end
    if self.centerImage then
        self.centerImage:SetColor(self.centerColor)
    end

    self:RefreshWheelSlots()
    self:ResetSectorHighlight()

    if self.commanderMode then

        local cursorX, cursorY = Client.GetCursorPosScreen()
        if context.cursorX ~= nil then
            cursorX = context.cursorX
            cursorY = context.cursorY
        end
        self.wheelCenterScreen = Vector(cursorX, cursorY, 0)

        if context.mmX ~= nil then
            self.minimapMode = true
            self.compactMode = true
            self.radiusPixels = ClampWheelRadius(
                GUIScale(kCommanderMinimapWheelRadius) * kPingWheelScale
                * PingConfig.GetSimplifiedWheelSize())
        else
            self.minimapMode = false
            self.compactMode = PingConfig.IsSimpleWheel()
            local wheelSize = self.compactMode
                and PingConfig.GetSimplifiedWheelSize()
                or PingConfig.GetDetailedWheelSize()
            self.radiusPixels = ClampWheelRadius(
                GUIScale(kCommanderWheelRadius) * kPingWheelScale * wheelSize)
        end

        self.wheelValid = true
        self:UpdateWheelLayout(self.radiusPixels)
        self:ApplyWheelLayers()
        self.root:SetPosition(Vector(cursorX, cursorY, 0))
        self:SetWheelVisible(true)
        self:UpdatePingTargetMarker(coords)

    elseif mapMMX ~= nil then

        self.mapMode = true
        self.minimapMode = true
        self.compactMode = true
        self.wheelCenterScreen = Vector(mapCursorX, mapCursorY, 0)
        self.radiusPixels = ClampWheelRadius(
            GUIScale(kMapWheelRadius) * kPingWheelScale
            * PingConfig.GetSimplifiedWheelSize())
        self.wheelValid = true
        self:UpdateWheelLayout(self.radiusPixels)
        self:ApplyWheelLayers()
        self.root:SetPosition(Vector(mapCursorX, mapCursorY, 0))
        self:SetWheelVisible(true)
        self:UpdateMapPingMarker()

    else

        self.minimapMode = false
        self.compactMode = PingConfig.IsSimpleWheel()
        self:ApplyWheelLayers()
        self:UpdateWheelProjection()

    end

    self.cursorMode = (not self.commanderMode) and (not self.mapMode)
        and PingConfig.GetWheelCursorMode()
    if self.cursorMode and self.wheelValid then
        self:ShowWheelCursor()
    end

    -- Keep the old click/attack protection only for on-foot pings.
    if not self.commanderMode and not self.mapMode then
        Input_ReleaseBinding("PrimaryAttack")
        Input_ReleaseBinding("SecondaryAttack")
    end

    self.lastHoverSlot = nil
    self.hoverSoundArmed = false

    if PingUISounds and PingUISounds.PlayOpen then
        PingUISounds.PlayOpen(teamType)
    end

    DebugPrint(kTag .. " OPEN t=" .. FormatTime()
        .. " class=" .. GetPlayerClassLabel(player)
        .. " team=" .. tostring(teamNumber)
        .. " teamType=" .. tostring(teamType)
        .. " sectors=" .. tostring(kSectorCount)
        .. " commander=" .. tostring(self.commanderMode)
        .. " mapMode=" .. tostring(self.mapMode)
        .. " anchorDir=" .. FormatVector(self.anchorDir or Vector(0, 0, 0))
        .. " distance=" .. tostring(kAnchorDistance)
        .. " selectionOuter=" .. string.format("%.1f", self.radiusPixels * self:GetSelectionOuterScale())
        .. " openingDownConsumed=false")

    return true

end

function GUIPingWheel:CloseWheel(reason)

    if not self.wheelOpen then
        self:HideWheelCursor("closed")
        self.cursorMode = false
        self.pendingOpen = nil
        self.openKeyDown = nil
        return
    end

    local now = Shared.GetTime()
    local openFor = now - self.openTime

    self.wheelOpen = false
    self.wheelValid = false
    self.commanderMode = false
    self.cursorMode = false
    self.mapMode = false
    self.minimapMode = false
    self.compactMode = false
    self:ApplyWheelLayers()
    self.pollFalseCount = 0
    self.anchorDir = nil
    self.wheelCenterScreen = nil
    self.radiusPixels = 0
    self.pingTarget = nil
    self.lastHoverSlot = nil
    self.hoverSoundArmed = false
    self:SetWheelVisible(false)
    self:ResetSectorHighlight()
    self:HideWheelCursor(reason)

    if reason ~= "up" then
        self.latchKey = self.openKeyDown or self.latchKey or PingConfig.GetKey("OpenWheel")
        self.waitForPUp = true
        self.latchFalseCount = 0
        self.latchBlockCount = 0
        DebugPrint(kTag .. " LATCH SET reason=" .. reason .. " t=" .. string.format("%.3f", now))
    else
        if self.heldKeys then
            if self.openKeyDown then
                self.heldKeys[self.openKeyDown] = false
            end
            if self.latchKey then
                self.heldKeys[self.latchKey] = false
            end
        end
        self.openKeyDown = nil
        self.latchKey = nil
        self.waitForPUp = false
        self.latchFalseCount = 0
        self.latchBlockCount = 0
    end

    DebugPrint(kTag .. " CLOSE reason=" .. reason
        .. " t=" .. string.format("%.3f", now)
        .. " openFor=" .. string.format("%.3f", openFor)
        .. " repeatsIgnored=" .. tostring(self.repeatIgnoredCount))

end

function GUIPingWheel:SendPingRequest(pingType, target)

    if not target or not target.hit then
        return false
    end

    local kind = NS2PingsPingKind and NS2PingsPingKind[target.kind] or nil
    if kind == nil then
        Print(kTag .. " PING_SEND skipped reason=kind kind=" .. tostring(target.kind))
        return false
    end

    if not target.point or not target.normal then
        Print(kTag .. " PING_SEND skipped reason=no_point_or_normal")
        return false
    end

    if not BuildNS2PingsPingMessage then
        Print(kTag .. " PING_SEND skipped reason=no_message")
        return false
    end

    local targetEntityId = target.entity and target.entity:GetId() or 0
    local message = BuildNS2PingsPingMessage(pingType, kind, target.point, target.normal, targetEntityId)
    Client.SendNetworkMessage("NS2PingsPing", message, true)

    Print(kTag .. " PING_SEND type=" .. tostring(pingType)
        .. " kind=" .. tostring(kind)
        .. " sourceKind=" .. tostring(target.kind)
        .. " point=" .. FormatVector(target.point)
        .. " normal=" .. FormatVector(target.normal)
        .. " target=" .. tostring(targetEntityId))

    return true

end

function GUIPingWheel:ConfirmSelection(reason)

    self:UpdateWheelProjection()
    local selectionType, selectionKey = self:GetSelection()
    local target = self.pingTarget
    if selectionType ~= nil and target and target.hit then
        local entityName = target.entity and target.entity:GetClassName() or "nil"
        Print(kTag .. " PING_SELECT type=" .. tostring(selectionType)
            .. " key=" .. tostring(selectionKey)
            .. " point=" .. FormatVector(target.point)
            .. " kind=" .. tostring(target.kind)
            .. " entity=" .. entityName
            .. " dist=" .. string.format("%.1f", target.distance)
            .. " trace=" .. tostring(target.traceSource)
            .. " t=" .. FormatTime())
        self:SendPingRequest(selectionType, target)
    end
    self:CloseWheel(reason)

end

function GUIPingWheel:SendKeyEvent(key, down)

    self.heldKeys = self.heldKeys or {}
    self.heldKeys[key] = down

    local openKey = PingConfig.GetKey("OpenWheel")
    local mapCursorKey = PingConfig.GetKey("MapCursor")
    local quickType = PingConfig.GetQuickPingTypeForKey(key)
    local officialPingKey = self:IsOfficialPingKey(key)

    if not down and quickType ~= nil then
        self.quickKeyDown[quickType] = nil
    end

    -- Delay is still pending: a tap sends the center marker at the target
    -- captured on the initial press; repeats are ignored.
    if self.pendingOpen then
        if key == self.pendingOpen.key then
            if down then
                return true
            end

            local pending = self.pendingOpen
            self.pendingOpen = nil
            self.openKeyDown = nil

            if pending.context and pending.context.target and pending.context.target.hit then
                self:SendPingRequest(0, pending.context.target)
            end

            return not officialPingKey
        end

        if key == InputKey.Escape and down then
            self.pendingOpen = nil
            self.openKeyDown = nil
            return true
        end
    end

    -- Wheel already open: resolve on the same key that opened it.
    if self.wheelOpen then

        if key == self.openKeyDown then
            if down then
                self.repeatIgnoredCount = self.repeatIgnoredCount + 1
                if self.repeatIgnoredCount % kRepeatPrintEvery == 0 then
                    DebugPrint(kTag .. " REPEAT ignored count=" .. tostring(self.repeatIgnoredCount)
                        .. " t=" .. FormatTime()
                        .. " openFor=" .. string.format("%.3f", Shared.GetTime() - self.openTime))
                end
                return true
            end

            self:ConfirmSelection("up")
            return not officialPingKey
        end

        if key == InputKey.Escape then
            if down then
                self:CloseWheel("escape")
                return true
            end
            return false
        end

        if key == InputKey.MouseButton0 and self.cursorMode then
            if down then
                DebugPrint(kTag .. " CLICK select key=" .. tostring(key)
                    .. " t=" .. FormatTime())
                self:ConfirmSelection("select_click")
            end
            return true
        end

        if key == InputKey.MouseButton0 or key == InputKey.MouseButton1 or key == InputKey.MouseButton2 then
            if down then
                DebugPrint(kTag .. " CLICK cancel key=" .. tostring(key)
                    .. " t=" .. FormatTime())
                self:CloseWheel("click")
            end
            return true
        end

        if quickType ~= nil then
            if down then
                self:ClaimOfficialPing(key, down)
            end
            return not officialPingKey
        end

        return false

    end

    local mapOpen = IsBigMapOpenForNonCommander()
    local mapContext = mapOpen and IsBigMapPingContext()
    local cursorVisible = MouseTracker_GetIsVisible()

    if mapOpen then

        if not mapContext then
            return false
        end

        -- First press on the shared unlock/ping key only unlocks the cursor.
        if not cursorVisible then
            if not down and key == mapCursorKey and self.mapCursorToggleConsumed then
                self.mapCursorToggleConsumed = false
                return not officialPingKey
            end
            if down and key == mapCursorKey then
                if self.mapCursorToggleConsumed then
                    return true
                end
                if self:ShowMapCursor() then
                    self.mapCursorToggleConsumed = true
                    self:ClaimOfficialPing(key, down)
                end
                return not officialPingKey
            end
            return false
        end

        if down then
            -- Ignore OS key repeats from the same press that just unlocked the
            -- cursor. A real second press is required to open the wheel.
            if key == mapCursorKey and self.mapCursorToggleConsumed then
                return true
            end

            if quickType ~= nil then
                if not self.quickKeyDown[quickType] then
                    self.quickKeyDown[quickType] = true
                    self:ClaimOfficialPing(key, down)
                    self:QuickPing(quickType)
                end
                return not officialPingKey
            end

            if key == openKey then
                return self:StartWheelOpen(key)
            end

            if key == mapCursorKey and self.mapCursorOwned then
                self:HideMapCursor("toggle")
                self.mapCursorToggleConsumed = true
                self:ClaimOfficialPing(key, down)
                return not officialPingKey
            end
        else
            if key == mapCursorKey and self.mapCursorToggleConsumed then
                self.mapCursorToggleConsumed = false
                return not officialPingKey
            end
            if quickType ~= nil then
                return not officialPingKey
            end
        end

        return false

    end

    if down then

        if quickType ~= nil then
            if not self.quickKeyDown[quickType] then
                self.quickKeyDown[quickType] = true
                self:ClaimOfficialPing(key, down)
                self:QuickPing(quickType)
            end
            return not officialPingKey
        end

        if key == openKey then
            return self:StartWheelOpen(key)
        end

    elseif quickType ~= nil then
        return not officialPingKey
    end

    return false

end

function GUIPingWheel:IsPollKeyDown(key)

    if key == nil then
        return false
    end

    if Input_GetIsKeyDown(key) then
        return true
    end

    -- Another GUI can consume a key-down before InputHandler updates
    -- _keyState. Use the state we saw in SendKeyEvent to keep a held wheel
    -- open in that case.
    return self.heldKeys ~= nil and self.heldKeys[key] == true

end

function GUIPingWheel:Update(deltaTime)

    -- Cursor/footer cleanup and map-close handling must run even while the
    -- wheel is closed.
    self:UpdateMapPlacement()

    if self.pendingOpen then
        local pending = self.pendingOpen
        local now = Shared.GetTime()
        local delay = PingConfig.GetOpenWheelDelay()

        if not self:IsPollKeyDown(pending.key) then
            -- Release event was lost: behave like a tap.
            self.pendingOpen = nil
            self.openKeyDown = nil
            if pending.context and pending.context.target and pending.context.target.hit then
                DebugPrint(kTag .. " OPEN_TAP target=" .. FormatVector(pending.context.target.point)
                    .. " t=" .. FormatTime())
                self:SendPingRequest(0, pending.context.target)
            end
        elseif now - pending.startTime >= delay then
            local canOpen, reason = self:GetOpenGate()

            -- The map target and cursor position were captured on press. If
            -- the cursor moved outside the map during the delay, the captured
            -- map context is still valid.
            if not canOpen and pending.context.mapMMX
                and IsBigMapOpenForNonCommander()
                and (reason == "map_locked" or reason == "map_outside") then
                canOpen = true
            end

            if canOpen then
                self.pendingOpen = nil
                if self:OpenWheel(pending.context) then
                    self.openKeyDown = pending.key
                    DebugPrint(kTag .. " OPEN_DELAYED key=" .. tostring(pending.key)
                        .. " t=" .. FormatTime())
                end
            else
                self.pendingOpen = nil
                self.openKeyDown = nil
                DebugPrint(kTag .. " OPEN_PENDING_CANCELLED key=" .. tostring(pending.key)
                    .. " reason=" .. tostring(reason)
                    .. " t=" .. FormatTime())
            end
        end
    end

    -- Poll is the primary source of truth for the physical key state. The
    -- opening key is configurable, so it cannot be hardcoded to P anymore.
    local pollKey = self.openKeyDown or self.latchKey or PingConfig.GetKey("OpenWheel")
    local keyDown = self:IsPollKeyDown(pollKey)

    -- The latch is reset by the poll, not only by the key-up event.
    if self.waitForPUp then
        if keyDown then
            self.latchFalseCount = 0
        else
            self.latchFalseCount = self.latchFalseCount + 1
            if self.latchFalseCount >= kPollFalseReadingsToClose then
                self.waitForPUp = false
                self.latchFalseCount = 0
                self.latchKey = nil
                if not self.wheelOpen then
                    self.openKeyDown = nil
                end
                DebugPrint(kTag .. " LATCH RESET poll key=false t=" .. FormatTime()
                    .. " blockedDowns=" .. tostring(self.latchBlockCount))
            end
        end
    end

    if not self.wheelOpen then
        return
    end

    -- Gate failures close immediately, without the poll grace period.
    local canOpen, reason = self:GetOpenGate()
    if not canOpen then
        self:CloseWheel(reason)
        return
    end

    local valid = self:UpdateWheelProjection()

    if valid then
        local slot = self:GetSelectedSlot()
        if slot ~= nil and self:GetSlotKey(slot) then
            self:SetSelectionHighlight(slot)
        else
            self:SetSelectionHighlight(nil)
            slot = nil
        end
        self:UpdateHoverSound(slot)
    else
        self:SetSelectionHighlight(nil)
        self:UpdateHoverSound(nil)
    end

    -- Ignore the poll during the first moments after opening.
    local now = Shared.GetTime()
    if now - self.openTime < kPollGraceSeconds then
        self.pollFalseCount = 0
        return
    end

    if keyDown then
        self.pollFalseCount = 0
    else
        self.pollFalseCount = self.pollFalseCount + 1
        if self.pollFalseCount >= kPollFalseReadingsToClose then
            self:CloseWheel("poll")
        end
    end

end
