-- NS2Pings shared entry: network messages used for ping requests and display.
-- Step (c): client -> server request.
-- Step (d1): server -> clients display message.

if NS2PINGS_DEBUG == nil then
    NS2PINGS_DEBUG = false
end

local kTag = "[NS2PINGS]"

NS2PingsPingKind = {
    world = 0,
    entity = 1,
    air = 2,
}

-- Field types verified against the game's own network messages:
--   * pingType/kind use the same "integer (min to max)" form as other
--     integer fields (for example GameData's "integer (0 to 65535)").
--   * point/normal use "vector", the type the game uses for world positions
--     and normals in CommanderPing, GorgeBuildStructure and Hitreg.
local kNS2PingsPingMessage =
{
    pingType = "integer (0 to 8)",
    kind = "integer (0 to 2)",
    point = "vector",
    normal = "vector",
}

Shared.RegisterNetworkMessage("NS2PingsPing", kNS2PingsPingMessage)

function BuildNS2PingsPingMessage(pingType, kind, point, normal)

    local message = {}
    message.pingType = pingType
    message.kind = kind
    message.point = point
    message.normal = normal
    return message

end

function ParseNS2PingsPingMessage(message)

    return message.pingType, message.kind, message.point, message.normal

end

-- Server -> clients. sourcePlayerId is the pinging player's entity id, kept
-- for the chat step. team is the pinging player's team (1 marine, 2 alien).
local kNS2PingsPingShowMessage =
{
    pingId = "integer",
    pingType = "integer (0 to 8)",
    kind = "integer (0 to 2)",
    point = "vector",
    normal = "vector",
    team = "integer (1 to 2)",
    sourcePlayerId = "entityid",
}

Shared.RegisterNetworkMessage("NS2PingsPingShow", kNS2PingsPingShowMessage)

function BuildNS2PingsPingShowMessage(pingId, pingType, kind, point, normal, team, sourcePlayerId)

    local message = {}
    message.pingId = pingId
    message.pingType = pingType
    message.kind = kind
    message.point = point
    message.normal = normal
    message.team = team
    message.sourcePlayerId = sourcePlayerId
    return message

end

function ParseNS2PingsPingShowMessage(message)

    return message.pingId, message.pingType, message.kind, message.point, message.normal, message.team, message.sourcePlayerId

end

Print(kTag .. " SharedEntry loaded messages=NS2PingsPing,NS2PingsPingShow")
