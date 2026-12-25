-- NS2Pings client UI sounds.
--
-- Team-specific hover sounds are taken from the game's commander interface
-- (lua/Commander_Buttons.lua):
--   marine: sound/NS2.fev/common/hovar            -> common.fsb
--   alien : sound/NS2.fev/alien/common/alien_menu/hover -> alien.fsb
--
-- The wheel-open sound is intentionally a separate logical slot. Its final
-- asset has not been chosen yet, so it currently uses the same per-team hover
-- event as a placeholder. Replace only openEvents when the final sound exists.

PingUISounds = PingUISounds or {}

local kTag = "[NS2PINGS]"
local DEBUG = NS2PINGS_DEBUG ~= false

local kMarine = kMarineTeamType or 1
local kAlien = kAlienTeamType or 2

PingUISounds.hoverEvents = {
    [kMarine] = "sound/NS2.fev/common/hovar",
    [kAlien] = "sound/NS2.fev/alien/common/alien_menu/hover",
}

-- Placeholder until the open sound is decided.
PingUISounds.openEvents = {
    [kMarine] = PingUISounds.hoverEvents[kMarine],
    [kAlien] = PingUISounds.hoverEvents[kAlien],
}

PingUISounds.assets = {}
PingUISounds.lastHoverTime = -100
PingUISounds.lastOpenTime = -100
PingUISounds.hoverInterval = 0.03
PingUISounds.openInterval = 0

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
end

local function GetTime()
    if Shared and Shared.GetTime then
        return Shared.GetTime()
    end
    return 0
end

function PingUISounds.GetAsset(eventPath)

    if not eventPath then
        return nil
    end
    local cached = PingUISounds.assets[eventPath]
    if cached ~= nil then
        return cached
    end

    local asset = eventPath
    if PrecacheAsset then
        local ok, value = pcall(PrecacheAsset, eventPath)
        if ok and value ~= nil and value ~= 0 then
            asset = value
        end
    end

    PingUISounds.assets[eventPath] = asset
    DebugPrint(kTag .. " PINGUI_PRECACHE event=" .. tostring(eventPath)
        .. " asset=" .. tostring(asset))

    return asset

end

function PingUISounds.Precache()

    for _, eventPath in pairs(PingUISounds.hoverEvents) do
        PingUISounds.GetAsset(eventPath)
    end

    for _, eventPath in pairs(PingUISounds.openEvents) do
        PingUISounds.GetAsset(eventPath)
    end

end

local function Play(kind, teamType, eventPath, timeField, interval)

    if not eventPath or not StartSoundEffect then
        return false
    end

    local now = GetTime()
    local last = PingUISounds[timeField] or -100
    if now - last < interval then
        return false
    end
    PingUISounds[timeField] = now

    local asset = PingUISounds.GetAsset(eventPath)
    local ok = pcall(StartSoundEffect, asset)
    if ok then
        DebugPrint(kTag .. " PINGUI_PLAY kind=" .. tostring(kind)
            .. " team=" .. tostring(teamType)
            .. " event=" .. tostring(eventPath))
    end

    return ok

end

function PingUISounds.PlayHover(teamType)

    local eventPath = PingUISounds.hoverEvents[teamType]
    if not eventPath then
        return false
    end

    return Play("hover", teamType, eventPath,
        "lastHoverTime", PingUISounds.hoverInterval)

end

function PingUISounds.PlayOpen(teamType)

    local eventPath = PingUISounds.openEvents[teamType]
    if not eventPath then
        return false
    end

    return Play("open", teamType, eventPath,
        "lastOpenTime", PingUISounds.openInterval)

end
