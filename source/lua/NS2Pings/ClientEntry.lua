-- NS2Pings client entry.
-- Step 2: creates the world-anchored wheel with sector placeholders.
-- Set kUseProjectionProbe to true to go back to the Step 0 projection probe.

-- Single debug switch for the mod. Set to false to silence NS2Pings prints.
NS2PINGS_DEBUG = false

local kUseProjectionProbe = false

local DEBUG = NS2PINGS_DEBUG

local kTag = "[NS2PINGS]"

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
end

Print(kTag .. " ClientEntry start")

if not GetGUIManager then
    Print(kTag .. " ERROR: GetGUIManager is nil")
    return
end

local guiManager = GetGUIManager()
if not guiManager then
    Print(kTag .. " ERROR: GUIManager is nil")
    return
end

local player = Client.GetLocalPlayer()
local hasPlayerSendKeyEvent = Player ~= nil and Player.SendKeyEvent ~= nil

DebugPrint(kTag .. " loadOrder playerSendKeyEvent=" .. tostring(hasPlayerSendKeyEvent) .. " localPlayer=" .. tostring(player ~= nil))

local scriptName = kUseProjectionProbe and "NS2Pings/PingProjectionProbe" or "NS2Pings/GUIPingWheel"
local displayScriptName = "NS2Pings/GUIPingDisplay"

local scriptCreationFailed = false
local displayScriptCreationFailed = false
local updateHookRegistered = false

local OnLocalPlayerChanged
local OnUpdateClientFallback

local function RemoveUpdateFallbackHook()
    if updateHookRegistered then
        updateHookRegistered = false
        local removed = Event.RemoveHook("UpdateClient", OnUpdateClientFallback)
        DebugPrint(kTag .. " UpdateClient fallback removed=" .. tostring(removed))
    end
end

local function CleanupFallback()
    RemoveUpdateFallbackHook()
end

local function TryCreateScript()

    if scriptCreationFailed then
        return false
    end

    local manager = GetGUIManager and GetGUIManager()
    if not manager then
        return false
    end

    if manager:GetGUIScriptSingle(scriptName) then
        return true
    end

    if not Client or not Client.GetScreenWidth or not Client.GetScreenHeight then
        return false
    end

    if not Client.GetLocalPlayer() then
        return false
    end

    local createdScript = manager:CreateGUIScriptSingle(scriptName)
    if not createdScript then
        scriptCreationFailed = true
        Print(kTag .. " ERROR: CreateGUIScriptSingle failed name=" .. scriptName)
        return false
    end

    Print(kTag .. " scriptCreated name=" .. scriptName)
    return true

end

-- The display is independent of the wheel and is created for every local
-- player, including the commander and spectators.
local function TryCreateDisplayScript()

    if displayScriptCreationFailed then
        return false
    end

    local manager = GetGUIManager and GetGUIManager()
    if not manager then
        return false
    end

    if manager:GetGUIScriptSingle(displayScriptName) then
        return true
    end

    if not Client or not Client.GetScreenWidth or not Client.GetScreenHeight then
        return false
    end

    if not Client.GetLocalPlayer() then
        return false
    end

    local createdScript = manager:CreateGUIScriptSingle(displayScriptName)
    if not createdScript then
        displayScriptCreationFailed = true
        Print(kTag .. " ERROR: CreateGUIScriptSingle failed name=" .. displayScriptName)
        return false
    end

    Print(kTag .. " scriptCreated name=" .. displayScriptName)
    return true

end

local function RegisterUpdateFallback()

    if updateHookRegistered or scriptCreationFailed then
        return
    end

    updateHookRegistered = true
    Event.Hook("UpdateClient", OnUpdateClientFallback)
    DebugPrint(kTag .. " UpdateClient fallback registered")

end

OnUpdateClientFallback = function()

    TryCreateDisplayScript()

    if scriptCreationFailed then
        RemoveUpdateFallbackHook()
        return
    end

    if TryCreateScript() then
        CleanupFallback()
        return
    end

    if scriptCreationFailed then
        RemoveUpdateFallbackHook()
    end

end

OnLocalPlayerChanged = function()

    local localPlayer = Client.GetLocalPlayer()
    local screenApiAvailable = Client.GetScreenWidth ~= nil and Client.GetScreenHeight ~= nil
    local manager = GetGUIManager and GetGUIManager()
    local existingScript = manager and manager:GetGUIScriptSingle(scriptName)

    DebugPrint(kTag .. " LocalPlayerChanged player=" .. tostring(localPlayer ~= nil)
        .. " screenApiAvailable=" .. tostring(screenApiAvailable)
        .. " scriptExists=" .. tostring(existingScript ~= nil))

    TryCreateDisplayScript()

    if existingScript then
        CleanupFallback()
        return
    end

    if scriptCreationFailed then
        CleanupFallback()
        return
    end

    if TryCreateScript() then
        CleanupFallback()
        return
    end

    if scriptCreationFailed then
        CleanupFallback()
        return
    end

    if not screenApiAvailable then
        RegisterUpdateFallback()
    end

end

Event.Hook("LocalPlayerChanged", OnLocalPlayerChanged)
