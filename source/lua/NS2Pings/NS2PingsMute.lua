-- Local ping mute state.
--
-- Mutes are per client and never sent to the server. The scoreboard stores
-- client index, SteamID32 and entity id so a ping can be filtered even if one
-- of those identifiers is unavailable when the network message arrives.

NS2PingsMute = NS2PingsMute or {}

NS2PingsMute.mutedClientIndices = NS2PingsMute.mutedClientIndices or {}
NS2PingsMute.mutedSteamIds = NS2PingsMute.mutedSteamIds or {}
NS2PingsMute.mutedEntityIds = NS2PingsMute.mutedEntityIds or {}

local function SetTableValue(tbl, key, muted)
    if not key or key == 0 then
        return
    end
    tbl[key] = muted and true or nil
end

function NS2PingsMute.SetMuted(clientIndex, steamId, entityId, muted)
    SetTableValue(NS2PingsMute.mutedClientIndices, clientIndex, muted)
    SetTableValue(NS2PingsMute.mutedSteamIds, steamId, muted)
    SetTableValue(NS2PingsMute.mutedEntityIds, entityId, muted)
end

function NS2PingsMute.IsMutedForPlayer(clientIndex, steamId)
    if clientIndex and NS2PingsMute.mutedClientIndices[clientIndex] then
        return true
    end
    if steamId and steamId ~= 0 and NS2PingsMute.mutedSteamIds[steamId] then
        return true
    end
    return false
end

function NS2PingsMute.IsMessageMuted(message)
    if not message then
        return false
    end

    local source = Shared and Shared.GetEntity and Shared.GetEntity(message.sourcePlayerId) or nil
    local clientIndex = source and source.GetClientIndex and source:GetClientIndex() or nil

    if clientIndex and NS2PingsMute.mutedClientIndices[clientIndex] then
        return true
    end

    if clientIndex and GetSteamIdForClientIndex then
        local steamId = GetSteamIdForClientIndex(clientIndex)
        if steamId and steamId ~= 0 and NS2PingsMute.mutedSteamIds[steamId] then
            return true
        end
    end

    return NS2PingsMute.mutedEntityIds[message.sourcePlayerId] == true
end

function NS2PingsMute.Clear()
    NS2PingsMute.mutedClientIndices = {}
    NS2PingsMute.mutedSteamIds = {}
    NS2PingsMute.mutedEntityIds = {}
end
