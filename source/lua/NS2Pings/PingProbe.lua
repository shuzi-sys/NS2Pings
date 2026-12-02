-- NS2Pings diagnostic GUIScript. Unreferenced since Step 2.
-- Step 1: log input only. It does not draw and does not consume events.

class 'PingProbe' (GUIScript)

local DEBUG = false

local kTag = "[NS2PINGS]"

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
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

local function GetAliveLabel(player)
    return player ~= nil and HasMixin(player, "Live") and player:GetIsAlive()
end

function PingProbe:Initialize()

    self.eventCount = 0
    self.pDownCount = 0
    self.pUpCount = 0
    self.lastKeyDownState = nil

    DebugPrint(kTag .. " PingProbe initialized")

end

function PingProbe:Uninitialize()

    DebugPrint(kTag .. " PingProbe uninitialized")

end

function PingProbe:SendKeyEvent(key, down)

    local now = Shared.GetTime()
    local player = Client.GetLocalPlayer()
    local alive = GetAliveLabel(player)
    local chat = ChatUI_EnteringChatMessage()
    local menu = MainMenu_GetIsOpened()
    local dead = PlayerUI_GetIsDead()
    local focused = Client.GetIsWindowFocused()
    local stateP = Input_GetIsKeyDown(InputKey.P)

    if key == InputKey.P then

        self.eventCount = self.eventCount + 1
        if down then
            self.pDownCount = self.pDownCount + 1
        else
            self.pUpCount = self.pUpCount + 1
        end

        DebugPrint(kTag .. " P down=" .. tostring(down)
            .. " n=" .. tostring(self.eventCount)
            .. " d=" .. tostring(self.pDownCount)
            .. " u=" .. tostring(self.pUpCount)
            .. " t=" .. string.format("%.3f", now)
            .. " alive=" .. tostring(alive)
            .. " class=" .. GetPlayerClassLabel(player)
            .. " chat=" .. tostring(chat)
            .. " menu=" .. tostring(menu)
            .. " dead=" .. tostring(dead)
            .. " focus=" .. tostring(focused)
            .. " stateP=" .. tostring(stateP))

        return false

    end

    -- Log other input to confirm the probe does not swallow anything.
    -- Mouse movement is skipped because it fires every frame.
    if key ~= InputKey.MouseX and key ~= InputKey.MouseY then

        DebugPrint(kTag .. " OTHER key=" .. tostring(key)
            .. " down=" .. tostring(down)
            .. " t=" .. string.format("%.3f", now)
            .. " chat=" .. tostring(chat)
            .. " menu=" .. tostring(menu))

    end

    return false

end

function PingProbe:Update(deltaTime)

    -- This runs after InputHandler has updated _keyState, so it shows
    -- whether P is still considered down after the event was handled.
    local isDown = Input_GetIsKeyDown(InputKey.P)
    if isDown ~= self.lastKeyDownState then

        self.lastKeyDownState = isDown

        local player = Client.GetLocalPlayer()
        DebugPrint(kTag .. " KEYSTATE P=" .. tostring(isDown)
            .. " t=" .. string.format("%.3f", Shared.GetTime())
            .. " alive=" .. tostring(GetAliveLabel(player))
            .. " class=" .. GetPlayerClassLabel(player)
            .. " chat=" .. tostring(ChatUI_EnteringChatMessage())
            .. " menu=" .. tostring(MainMenu_GetIsOpened())
            .. " dead=" .. tostring(PlayerUI_GetIsDead())
            .. " focus=" .. tostring(Client.GetIsWindowFocused()))

    end

end
