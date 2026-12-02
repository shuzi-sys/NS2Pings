-- NS2Pings Step 0: world-to-screen projection probe.
-- No wheel, no cursor, no click consumption. Only validates the projection.

class 'PingProjectionProbe' (GUIScript)

local DEBUG = NS2PINGS_DEBUG ~= false

local kTag = "[NS2PINGS]"

local kAnchorDistance = 10.0
local kBehindDot = 0.1
local kMarkerBaseSize = 16
local kPrintInterval = 0.25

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

function PingProjectionProbe:Initialize()

    self.probeOpen = false
    self.anchorDir = nil
    self.lastPrintTime = 0
    self.lastBlockedReason = nil
    self.markerSize = GUIScale(kMarkerBaseSize)
    if not self.markerSize or self.markerSize <= 0 then
        self.markerSize = kMarkerBaseSize
    end

    self.marker = GetGUIManager():CreateGraphicItem()
    self.marker:SetSize(Vector(self.markerSize, self.markerSize, 0))
    self.marker:SetColor(Color(0.1, 1.0, 0.3, 0.9))
    self.marker:SetLayer(kGUILayerDebugUI)
    self.marker:SetIsVisible(false)

    -- Same precedent as GUIPing: world-projected GUI updates every frame.
    self.updateInterval = 0

    DebugPrint(kTag .. " PingProjectionProbe initialized")

end

function PingProjectionProbe:Uninitialize()

    if self.marker then
        GUI.DestroyItem(self.marker)
        self.marker = nil
    end

    DebugPrint(kTag .. " PingProjectionProbe uninitialized")

end

function PingProjectionProbe:OnResolutionChanged(oldX, oldY, newX, newY)

    self.markerSize = GUIScale(kMarkerBaseSize)
    if not self.markerSize or self.markerSize <= 0 then
        self.markerSize = kMarkerBaseSize
    end

    if self.marker then
        self.marker:SetSize(Vector(self.markerSize, self.markerSize, 0))
    end

end

function PingProjectionProbe:CanOpen()

    if ChatUI_EnteringChatMessage() then
        return false, "chat"
    end

    if MainMenu_GetIsOpened() then
        return false, "menu"
    end

    if not Client.GetLocalPlayer() then
        return false, "no_player"
    end

    return true, "ok"

end

function PingProjectionProbe:LogBlocked(reason)

    if self.lastBlockedReason ~= reason then
        self.lastBlockedReason = reason
        DebugPrint(kTag .. " PROBE_BLOCKED reason=" .. reason .. " t=" .. FormatTime())
    end

end

function PingProjectionProbe:OpenProbe()

    local player = Client.GetLocalPlayer()
    local coords = GetRenderCameraCoords()

    if not player or not coords then
        DebugPrint(kTag .. " PROBE_OPEN_FAILED no_player_or_camera")
        return false
    end

    self.anchorDir = Vector(coords.zAxis)
    self.probeOpen = true
    self.lastPrintTime = 0
    self.lastBlockedReason = nil

    DebugPrint(kTag .. " PROBE_OPEN t=" .. FormatTime()
        .. " origin=" .. FormatVector(coords.origin)
        .. " anchorDir=" .. FormatVector(self.anchorDir)
        .. " distance=" .. tostring(kAnchorDistance)
        .. " fovDeg=" .. string.format("%.1f", math.deg(Client.GetEffectiveFov(player)))
        .. " res=" .. tostring(Client.GetScreenWidth()) .. "x" .. tostring(Client.GetScreenHeight()))

    return true

end

function PingProjectionProbe:CloseProbe(reason)

    if not self.probeOpen then
        return
    end

    self.probeOpen = false
    self.anchorDir = nil

    if self.marker then
        self.marker:SetIsVisible(false)
    end

    DebugPrint(kTag .. " PROBE_CLOSE reason=" .. reason .. " t=" .. FormatTime())

end

function PingProjectionProbe:Update(deltaTime)

    if not self.probeOpen then
        return
    end

    if ChatUI_EnteringChatMessage() then
        self:CloseProbe("chat")
        return
    end

    if MainMenu_GetIsOpened() then
        self:CloseProbe("menu")
        return
    end

    local player = Client.GetLocalPlayer()
    if not player then
        self:CloseProbe("no_player")
        return
    end

    local coords = GetRenderCameraCoords()
    if not coords then
        self:CloseProbe("no_camera")
        return
    end

    local currentDir = coords.zAxis
    local dot = currentDir:DotProduct(self.anchorDir)

    if dot <= kBehindDot then
        if self.marker then
            self.marker:SetIsVisible(false)
        end
        if Shared.GetTime() - self.lastPrintTime >= kPrintInterval then
            self.lastPrintTime = Shared.GetTime()
            DebugPrint(kTag .. " PROBE t=" .. FormatTime()
                .. " valid=false reason=behind"
                .. " dot=" .. string.format("%.3f", dot)
                .. " origin=" .. FormatVector(coords.origin)
                .. " anchorDir=" .. FormatVector(self.anchorDir)
                .. " currentDir=" .. FormatVector(currentDir))
        end
        return
    end

    local anchorPoint = coords.origin + self.anchorDir * kAnchorDistance
    local screenPos = Client.WorldToScreen(anchorPoint)
    local screenCenter = Vector(Client.GetScreenWidth() / 2, Client.GetScreenHeight() / 2, 0)
    local distance = (screenPos - screenCenter):GetLength()
    local onScreen = IsOnScreen(screenPos)

    if self.marker then
        if onScreen then
            self.marker:SetPosition(Vector(screenPos.x - self.markerSize / 2, screenPos.y - self.markerSize / 2, 0))
            self.marker:SetIsVisible(true)
        else
            self.marker:SetIsVisible(false)
        end
    end

    if Shared.GetTime() - self.lastPrintTime >= kPrintInterval then
        self.lastPrintTime = Shared.GetTime()
        DebugPrint(kTag .. " PROBE t=" .. FormatTime()
            .. " valid=true"
            .. " dot=" .. string.format("%.3f", dot)
            .. " pos=" .. FormatVector(screenPos)
            .. " center=" .. FormatVector(screenCenter)
            .. " dist=" .. string.format("%.1f", distance)
            .. " onScreen=" .. tostring(onScreen)
            .. " anchor=" .. FormatVector(anchorPoint)
            .. " origin=" .. FormatVector(coords.origin)
            .. " anchorDir=" .. FormatVector(self.anchorDir)
            .. " currentDir=" .. FormatVector(currentDir)
            .. " fovDeg=" .. string.format("%.1f", math.deg(Client.GetEffectiveFov(player)))
            .. " res=" .. tostring(Client.GetScreenWidth()) .. "x" .. tostring(Client.GetScreenHeight()))
    end

end

function PingProjectionProbe:SendKeyEvent(key, down)

    if key ~= InputKey.P then
        return false
    end

    if down then

        if self.probeOpen then
            return true
        end

        local canOpen, reason = self:CanOpen()
        if not canOpen then
            self:LogBlocked(reason)
            return false
        end

        local opened = self:OpenProbe()
        return opened

    end

    if self.probeOpen then
        self:CloseProbe("up")
        return true
    end

    self.lastBlockedReason = nil
    return false

end
