-- NS2Pings shared entry: network messages used for ping requests and display.
-- Step (c): client -> server request.
-- Step (d1): server -> clients display message.

Script.Load("lua/NS2Pings/PingActionDefs.lua")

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
    targetEntityId = "entityid",
}

Shared.RegisterNetworkMessage("NS2PingsPing", kNS2PingsPingMessage)

function BuildNS2PingsPingMessage(pingType, kind, point, normal, targetEntityId)

    local message = {}
    message.pingType = pingType
    message.kind = kind
    message.point = point
    message.normal = normal
    message.targetEntityId = targetEntityId or 0
    return message

end

function ParseNS2PingsPingMessage(message)

    return message.pingType, message.kind, message.point, message.normal, message.targetEntityId or 0

end

-- Server -> clients. sourcePlayerId is the pinging player's entity id, kept
-- for the chat step. team is the pinging player's team (1 marine, 2 alien).
-- targetEntityId is intentionally not broadcast: the point is static and the
-- target name/tech id and action are enough for every client to render.
local kNS2PingsPingShowMessage =
{
    pingId = "integer",
    pingType = "integer (0 to 8)",
    kind = "integer (0 to 2)",
    point = "vector",
    normal = "vector",
    team = "integer (1 to 2)",
    sourcePlayerId = "entityid",
    action = "integer (0 to 8)",
    targetName = "string (64)",
    targetTechId = "integer (0 to 65535)",
    healthPercent = "integer (0 to 100)",
    showHealth = "boolean",
    buildPercent = "integer (0 to 100)",
    showBuild = "boolean",
}

Shared.RegisterNetworkMessage("NS2PingsPingShow", kNS2PingsPingShowMessage)

function BuildNS2PingsPingShowMessage(pingId, pingType, kind, point, normal, team,
    sourcePlayerId, action, targetName, targetTechId, healthPercent, showHealth,
    buildPercent, showBuild)

    local message = {}
    message.pingId = pingId
    message.pingType = pingType
    message.kind = kind
    message.point = point
    message.normal = normal
    message.team = team
    message.sourcePlayerId = sourcePlayerId
    message.action = action or NS2PingsAction.default
    message.targetName = targetName or ""
    message.targetTechId = targetTechId or 0
    message.healthPercent = healthPercent or 0
    message.showHealth = showHealth == true
    message.buildPercent = buildPercent or 0
    message.showBuild = showBuild == true
    return message

end

function ParseNS2PingsPingShowMessage(message)

    return message.pingId, message.pingType, message.kind, message.point,
        message.normal, message.team, message.sourcePlayerId, message.action or 0,
        message.targetName or "", message.targetTechId or 0,
        message.healthPercent or 0, message.showHealth == true,
        message.buildPercent or 0, message.showBuild == true

end

Print(kTag .. " SharedEntry loaded messages=NS2PingsPing,NS2PingsPingShow")
