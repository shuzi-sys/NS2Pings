-- Local ping mute state.
--
-- Mutes are per client and never sent to the server. The scoreboard stores
-- client index, SteamID32 and entity id so a ping can be filtered even if one
-- of those identifiers is unavailable when the network message arrives.

PingMute = PingMute or {}

PingMute.mutedClientIndices = PingMute.mutedClientIndices or {}
PingMute.mutedSteamIds = PingMute.mutedSteamIds or {}
PingMute.mutedEntityIds = PingMute.mutedEntityIds or {}

local function SetTableValue(tbl, key, muted)
    if not key or key == 0 then
        return
    end
    tbl[key] = muted and true or nil
end

function PingMute.SetMuted(clientIndex, steamId, entityId, muted)
    SetTableValue(PingMute.mutedClientIndices, clientIndex, muted)
    SetTableValue(PingMute.mutedSteamIds, steamId, muted)
    SetTableValue(PingMute.mutedEntityIds, entityId, muted)
end

function PingMute.IsMutedForPlayer(clientIndex, steamId)
    if clientIndex and PingMute.mutedClientIndices[clientIndex] then
        return true
    end
    if steamId and steamId ~= 0 and PingMute.mutedSteamIds[steamId] then
        return true
    end
    return false
end

function PingMute.IsMessageMuted(message)
    if not message then
        return false
    end

    local source = Shared and Shared.GetEntity and Shared.GetEntity(message.sourcePlayerId) or nil
    local clientIndex = source and source.GetClientIndex and source:GetClientIndex() or nil

    if clientIndex and PingMute.mutedClientIndices[clientIndex] then
        return true
    end

    if clientIndex and GetSteamIdForClientIndex then
        local steamId = GetSteamIdForClientIndex(clientIndex)
        if steamId and steamId ~= 0 and PingMute.mutedSteamIds[steamId] then
            return true
        end
    end

    return PingMute.mutedEntityIds[message.sourcePlayerId] == true
end

function PingMute.Clear()
    PingMute.mutedClientIndices = {}
    PingMute.mutedSteamIds = {}
    PingMute.mutedEntityIds = {}
end
