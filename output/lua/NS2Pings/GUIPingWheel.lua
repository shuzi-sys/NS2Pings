-- NS2Pings ping wheel: input state machine, lifecycle, cursor ownership,
-- projection and sound hooks. Target acquisition lives in PingWheelTargeting;
-- drawing and layout live in PingWheelView.

Script.Load("lua/NS2Pings/PingUtil.lua")
Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")
Script.Load("lua/NS2Pings/PingUISounds.lua")
Script.Load("lua/NS2Pings/PingVanillaPing.lua")

class 'GUIPingWheel' (GUIScript)

Script.Load("lua/NS2Pings/PingWheelTargeting.lua")
Script.Load("lua/NS2Pings/PingWheelView.lua")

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

-- Big-map ping placement (non-commander). The wheel reuses the compact
-- commander minimap look; only the target acquisition differs.
local kMapWheelRadius = 50
local kMapFooterOffsetY = 40
local kMapFooterLayer = (kGUILayerBigMap or 15) + 1

-- Sectors and selection zones, relative to Rout.
local kSectorCount = #PingActionDefs.sectorKeys
local kSectorAngle = 2 * math.pi / kSectorCount
local kBaseCenterMarkerRadiusScale = 0.25
local kMinCenterMarkerRadiusScale = 0.05
local kInverseOvershootMaxPercent = 200

local kProjectionPrintInterval = 0.25
local kPollGraceSeconds = 0.15
local kPollFalseReadingsToClose = 2
local kRepeatPrintEvery = 30

local function ClampWheelRadius(radius)
    local minDim = math.min(Client.GetScreenWidth(), Client.GetScreenHeight())
    return Clamp(radius, minDim * 0.03, minDim * 0.45)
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

    self:InitializeView()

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

    PingUtil.DebugPrint(kTag .. " GUIPingWheel uninitialized")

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
        if not PingWheelTargeting.IsBigMapPingContext() then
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
    if not isCommander and PingWheelTargeting.IsBigMapOpenForNonCommander() then
        if not PingWheelTargeting.IsBigMapPingContext() then
            return false, "map_blocked"
        end
        if not MouseTracker_GetIsVisible() then
            return false, "map_locked"
        end
        if not self.wheelOpen and not PingWheelTargeting.GetBigMapCursorInfo() then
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

    if not isCommander and PingWheelTargeting.IsBigMapPingContext() then
        context.mapMMX, context.mapMMY, context.mapCursorX, context.mapCursorY = PingWheelTargeting.GetBigMapCursorInfo()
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
        context.mmX, context.mmY = PingWheelTargeting.GetMinimapCursorInfo(context.cursorX, context.cursorY)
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
        PingUtil.DebugPrint(kTag .. " OPEN_PENDING delay=" .. string.format("%.2f", delay)
            .. " key=" .. tostring(key)
            .. " t=" .. PingUtil.FormatTime())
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
        PingUtil.DebugPrint(kTag .. " OPEN_BLOCKED reason=" .. reason .. " t=" .. PingUtil.FormatTime())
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

local function ShowOwnedCursor()
    if MouseTracker_GetIsVisible() then
        return false
    end
    MouseTracker_SetIsVisible(true, "ui/Cursor_MenuDefault.dds", true)
    return true
end

local function HideOwnedCursor()
    if MouseTracker_GetIsVisible() then
        MouseTracker_SetIsVisible(false)
    end
end

function GUIPingWheel:ShowMapCursor()

    if not ShowOwnedCursor() then
        return false
    end

    self.mapCursorOwned = true
    PingUtil.DebugPrint(kTag .. " MAP_CURSOR show t=" .. PingUtil.FormatTime())
    return true

end

function GUIPingWheel:HideMapCursor(reason)

    if not self.mapCursorOwned then
        self.mapCursorToggleConsumed = false
        return false
    end

    self.mapCursorOwned = false
    self.mapCursorToggleConsumed = false
    HideOwnedCursor()

    PingUtil.DebugPrint(kTag .. " MAP_CURSOR hide reason=" .. tostring(reason)
        .. " t=" .. PingUtil.FormatTime())
    return true

end

function GUIPingWheel:ShowWheelCursor()

    if not ShowOwnedCursor() then
        return false
    end

    self.wheelCursorOwned = true
    PingUtil.DebugPrint(kTag .. " WHEEL_CURSOR show t=" .. PingUtil.FormatTime())
    return true

end

function GUIPingWheel:HideWheelCursor(reason)

    if not self.wheelCursorOwned then
        return false
    end

    self.wheelCursorOwned = false
    HideOwnedCursor()

    PingUtil.DebugPrint(kTag .. " WHEEL_CURSOR hide reason=" .. tostring(reason)
        .. " t=" .. PingUtil.FormatTime())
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

    local show = PingWheelTargeting.IsBigMapPingContext() and not MouseTracker_GetIsVisible() and not self.wheelOpen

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

    local mapOpen = PingWheelTargeting.IsBigMapOpenForNonCommander()
    local context = mapOpen and PingWheelTargeting.IsBigMapPingContext()

    if self.mapCursorOwned then
        if not context then
            self:HideMapCursor("context_lost")
        elseif not MouseTracker_GetIsVisible() then
            -- Another system popped the cursor; drop ownership without
            -- popping someone else's cursor later.
            self.mapCursorOwned = false
            self.mapCursorToggleConsumed = false
        end
    elseif not mapOpen then
        self.mapCursorToggleConsumed = false
    end

    if self.wheelOpen and self.mapMode and not context then
        self:CloseWheel("map_closed")
    end

    self:UpdateMapFooter()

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
    if down and self:IsOfficialPingKey(key) and PingVanillaPing then
        PingVanillaPing.SuppressNext(key, down)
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
            PingUtil.DebugPrint(kTag .. " WHEEL t=" .. PingUtil.FormatTime()
                .. " valid=false reason=behind"
                .. " dot=" .. string.format("%.3f", dot)
                .. " origin=" .. PingUtil.FormatVector(coords.origin)
                .. " anchorDir=" .. PingUtil.FormatVector(self.anchorDir)
                .. " currentDir=" .. PingUtil.FormatVector(coords.zAxis))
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
        PingUtil.DebugPrint(kTag .. " WHEEL t=" .. PingUtil.FormatTime()
            .. " dot=" .. string.format("%.3f", dot)
            .. " center=" .. PingUtil.FormatVector(wheelCenter)
            .. " screenCenter=" .. PingUtil.FormatVector(screenCenter)
            .. " dist=" .. string.format("%.1f", distance)
            .. " radius=" .. string.format("%.1f", radius)
            .. " centerRadius=" .. string.format("%.1f", radius * centerScale)
            .. " wheelRadius=" .. string.format("%.1f", radius * PingWheelView.kSectorOuterRadiusScale)
            .. " selectionOuterRadius=" .. string.format("%.1f", radius * outerScale)
            .. " type=" .. (selectionType and tostring(selectionType) or "none")
            .. " key=" .. (selectionKey and tostring(selectionKey) or "none")
            .. " onScreen=" .. tostring(IsOnScreen(wheelCenter))
            .. " anchor=" .. PingUtil.FormatVector(anchorPoint)
            .. " origin=" .. PingUtil.FormatVector(coords.origin)
            .. " anchorDir=" .. PingUtil.FormatVector(self.anchorDir)
            .. " currentDir=" .. PingUtil.FormatVector(coords.zAxis)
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
    self.sectorColor, self.sectorHoverColor, self.markerColor, self.centerColor = PingWheelView.GetTeamColors(teamType)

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

    PingUtil.DebugPrint(kTag .. " OPEN t=" .. PingUtil.FormatTime()
        .. " class=" .. PingUtil.GetPlayerClassLabel(player)
        .. " team=" .. tostring(teamNumber)
        .. " teamType=" .. tostring(teamType)
        .. " sectors=" .. tostring(kSectorCount)
        .. " commander=" .. tostring(self.commanderMode)
        .. " mapMode=" .. tostring(self.mapMode)
        .. " anchorDir=" .. PingUtil.FormatVector(self.anchorDir or Vector(0, 0, 0))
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
        PingUtil.DebugPrint(kTag .. " LATCH SET reason=" .. reason .. " t=" .. string.format("%.3f", now))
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

    PingUtil.DebugPrint(kTag .. " CLOSE reason=" .. reason
        .. " t=" .. string.format("%.3f", now)
        .. " openFor=" .. string.format("%.3f", openFor)
        .. " repeatsIgnored=" .. tostring(self.repeatIgnoredCount))

end

function GUIPingWheel:SendPingRequest(pingType, target)

    if not target or not target.hit then
        return false
    end

    local kind = PingActionDefs.PingKind and PingActionDefs.PingKind[target.kind] or nil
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
        .. " point=" .. PingUtil.FormatVector(target.point)
        .. " normal=" .. PingUtil.FormatVector(target.normal)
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
            .. " point=" .. PingUtil.FormatVector(target.point)
            .. " kind=" .. tostring(target.kind)
            .. " entity=" .. entityName
            .. " dist=" .. string.format("%.1f", target.distance)
            .. " trace=" .. tostring(target.traceSource)
            .. " t=" .. PingUtil.FormatTime())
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
                    PingUtil.DebugPrint(kTag .. " REPEAT ignored count=" .. tostring(self.repeatIgnoredCount)
                        .. " t=" .. PingUtil.FormatTime()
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
                PingUtil.DebugPrint(kTag .. " CLICK select key=" .. tostring(key)
                    .. " t=" .. PingUtil.FormatTime())
                self:ConfirmSelection("select_click")
            end
            return true
        end

        if key == InputKey.MouseButton0 or key == InputKey.MouseButton1 or key == InputKey.MouseButton2 then
            if down then
                PingUtil.DebugPrint(kTag .. " CLICK cancel key=" .. tostring(key)
                    .. " t=" .. PingUtil.FormatTime())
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

    local mapOpen = PingWheelTargeting.IsBigMapOpenForNonCommander()
    local mapContext = mapOpen and PingWheelTargeting.IsBigMapPingContext()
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
                PingUtil.DebugPrint(kTag .. " OPEN_TAP target=" .. PingUtil.FormatVector(pending.context.target.point)
                    .. " t=" .. PingUtil.FormatTime())
                self:SendPingRequest(0, pending.context.target)
            end
        elseif now - pending.startTime >= delay then
            local canOpen, reason = self:GetOpenGate()

            -- The map target and cursor position were captured on press. If
            -- the cursor moved outside the map during the delay, the captured
            -- map context is still valid.
            if not canOpen and pending.context.mapMMX
                and PingWheelTargeting.IsBigMapOpenForNonCommander()
                and (reason == "map_locked" or reason == "map_outside") then
                canOpen = true
            end

            if canOpen then
                self.pendingOpen = nil
                if self:OpenWheel(pending.context) then
                    self.openKeyDown = pending.key
                    PingUtil.DebugPrint(kTag .. " OPEN_DELAYED key=" .. tostring(pending.key)
                        .. " t=" .. PingUtil.FormatTime())
                end
            else
                self.pendingOpen = nil
                self.openKeyDown = nil
                PingUtil.DebugPrint(kTag .. " OPEN_PENDING_CANCELLED key=" .. tostring(pending.key)
                    .. " reason=" .. tostring(reason)
                    .. " t=" .. PingUtil.FormatTime())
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
                PingUtil.DebugPrint(kTag .. " LATCH RESET poll key=false t=" .. PingUtil.FormatTime()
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
