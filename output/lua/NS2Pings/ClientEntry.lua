-- NS2Pings client entry.
-- Creates the ping wheel and ping display GUIScripts once a local player exists.

-- Single debug switch for the mod. Set to false to silence NS2Pings prints.
NS2PINGS_DEBUG = true

local kTag = "[NS2PINGS]"

local function DebugPrint(message)
    if NS2PINGS_DEBUG then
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

local wheelScriptName = "NS2Pings/GUIPingWheel"
local displayScriptName = "NS2Pings/GUIPingDisplay"

local scriptFailures = {}
local updateHookRegistered = false

local OnUpdateClientFallback

local function IsScriptFailed(scriptName)
    return scriptFailures[scriptName] == true
end

local function RemoveUpdateFallbackHook()
    if updateHookRegistered then
        updateHookRegistered = false
        local removed = Event.RemoveHook("UpdateClient", OnUpdateClientFallback)
        DebugPrint(kTag .. " UpdateClient fallback removed=" .. tostring(removed))
    end
end

local function TryCreateGUIScript(scriptName)

    if IsScriptFailed(scriptName) then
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
        scriptFailures[scriptName] = true
        Print(kTag .. " ERROR: CreateGUIScriptSingle failed name=" .. scriptName)
        return false
    end

    Print(kTag .. " scriptCreated name=" .. scriptName)
    return true

end

local function RegisterUpdateFallback()

    if updateHookRegistered or IsScriptFailed(wheelScriptName) then
        return
    end

    updateHookRegistered = true
    Event.Hook("UpdateClient", OnUpdateClientFallback)
    DebugPrint(kTag .. " UpdateClient fallback registered")

end

OnUpdateClientFallback = function()

    TryCreateGUIScript(displayScriptName)

    if IsScriptFailed(wheelScriptName) then
        RemoveUpdateFallbackHook()
        return
    end

    if TryCreateGUIScript(wheelScriptName) then
        RemoveUpdateFallbackHook()
        return
    end

    if IsScriptFailed(wheelScriptName) then
        RemoveUpdateFallbackHook()
    end

end

local function OnLocalPlayerChanged()

    local localPlayer = Client.GetLocalPlayer()
    local screenApiAvailable = Client.GetScreenWidth ~= nil and Client.GetScreenHeight ~= nil
    local manager = GetGUIManager and GetGUIManager()
    local existingScript = manager and manager:GetGUIScriptSingle(wheelScriptName)

    DebugPrint(kTag .. " LocalPlayerChanged player=" .. tostring(localPlayer ~= nil)
        .. " screenApiAvailable=" .. tostring(screenApiAvailable)
        .. " scriptExists=" .. tostring(existingScript ~= nil))

    TryCreateGUIScript(displayScriptName)

    if existingScript or IsScriptFailed(wheelScriptName) then
        RemoveUpdateFallbackHook()
        return
    end

    if TryCreateGUIScript(wheelScriptName) or IsScriptFailed(wheelScriptName) then
        RemoveUpdateFallbackHook()
        return
    end

    if not screenApiAvailable then
        RegisterUpdateFallback()
    end

end

Event.Hook("LocalPlayerChanged", OnLocalPlayerChanged)
