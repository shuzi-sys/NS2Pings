-- NS2Pings server entry: validates ping requests, then emits display pings.
-- Step (c): client -> server request.
-- Step (d1): server -> same team + spectators. No cooldown yet.

local kTag = "[NS2PINGS]"

local kPingTypeMin = 0
local kPingTypeMax = 8

local kKindWorld = 0
local kKindEntity = 1
local kKindAir = 2

local function FormatVector(v)
    return string.format("%.1f,%.1f,%.1f", v.x, v.y, v.z)
end

local function IsFiniteNumber(value)
    return type(value) == "number"
        and value == value
        and value ~= math.huge
        and value ~= -math.huge
end

local function IsFiniteVector(v)
    if not v then
        return false
    end
    local ok, x, y, z = pcall(function() return v.x, v.y, v.z end)
    return ok and IsFiniteNumber(x) and IsFiniteNumber(y) and IsFiniteNumber(z)
end

local gNextPingId = 1

local function AddPingRecipient(recipients, seen, recipient)
    if not recipient then
        return
    end
    local id = recipient:GetId()
    if not seen[id] then
        seen[id] = true
        table.insert(recipients, recipient)
    end
end

-- Same team (includes the pinger, the commander and dead TeamSpectators on
-- that team) plus the global spectator team (both teams' pings).
local function GetPingRecipients(teamNumber)

    local recipients = {}
    local seen = {}
    local gamerules = GetGamerules()
    if not gamerules then
        return recipients
    end

    local team = gamerules.GetTeam and gamerules:GetTeam(teamNumber) or nil
    if team then
        for _, recipient in ipairs(team:GetPlayers()) do
            AddPingRecipient(recipients, seen, recipient)
        end
    end

    local spectatorTeam = gamerules.GetSpectatorTeam and gamerules:GetSpectatorTeam() or nil
    if spectatorTeam then
        for _, recipient in ipairs(spectatorTeam:GetPlayers()) do
            AddPingRecipient(recipients, seen, recipient)
        end
    end

    return recipients

end

local function FormatTeamList(recipientTeams)
    local teams = {}
    for teamNumber, _ in pairs(recipientTeams) do
        table.insert(teams, teamNumber)
    end
    table.sort(teams)
    return table.concat(teams, ",")
end

-- Step (g) hook: add the cooldown/rate limit here later. Returning false
-- rejects the request; today every valid request is accepted.
local function AcceptPing(player, pingType, kind, point, normal)
    return true
end

local function RejectPing(reason, player)
    Print(kTag .. " PING_REQUEST_REJECT reason=" .. tostring(reason)
        .. " player=" .. tostring(player and player:GetName() or "nil")
        .. " id=" .. tostring(player and player:GetId() or "nil"))
    return false
end

local function OnNS2PingsPing(client, message)

    local player = client and client:GetControllingPlayer() or nil
    if not player then
        return RejectPing("no_player", nil)
    end

    if not message then
        return RejectPing("no_message", player)
    end

    local pingType, kind, point, normal = ParseNS2PingsPingMessage(message)

    if not IsFiniteNumber(pingType) or pingType % 1 ~= 0
        or pingType < kPingTypeMin or pingType > kPingTypeMax then
        return RejectPing("type=" .. tostring(pingType), player)
    end

    if not IsFiniteNumber(kind)
        or (kind ~= kKindWorld and kind ~= kKindEntity and kind ~= kKindAir) then
        return RejectPing("kind=" .. tostring(kind), player)
    end

    if not IsFiniteVector(point) or not IsFiniteVector(normal) then
        return RejectPing("non_finite_point_or_normal", player)
    end

    -- Only on-foot players on a marine or alien team. Do not validate the
    -- position itself.
    local team = player:GetTeam()
    local teamNumber = player:GetTeamNumber()
    local teamType = team and team:GetTeamType() or nil

    if not team
        or (teamNumber ~= kMarineTeamType and teamNumber ~= kAlienTeamType)
        or (teamType ~= kMarineTeamType and teamType ~= kAlienTeamType) then
        return RejectPing("no_team team=" .. tostring(teamNumber) .. " teamType=" .. tostring(teamType), player)
    end

    if not AcceptPing(player, pingType, kind, point, normal) then
        return RejectPing("not_accepted", player)
    end

    Print(kTag .. " PING_REQUEST player=" .. tostring(player:GetName())
        .. " id=" .. tostring(player:GetId())
        .. " team=" .. tostring(teamNumber)
        .. " type=" .. tostring(pingType)
        .. " kind=" .. tostring(kind)
        .. " point=" .. FormatVector(point)
        .. " normal=" .. FormatVector(normal))

    -- Step (d1): emit the ping to the pinger's team and to the spectators.
    local pingId = gNextPingId
    gNextPingId = gNextPingId + 1

    local showMessage = BuildNS2PingsPingShowMessage(pingId, pingType, kind, point, normal, teamNumber, player:GetId())
    local recipients = GetPingRecipients(teamNumber)
    local recipientCount = 0
    local recipientTeams = {}

    for _, recipient in ipairs(recipients) do
        local recipientClient = recipient:GetClient()
        if recipientClient then
            Server.SendNetworkMessage(recipientClient, "NS2PingsPingShow", showMessage, true)
            recipientCount = recipientCount + 1
            recipientTeams[recipient:GetTeamNumber()] = true
        end
    end

    Print(kTag .. " PING_EMIT id=" .. tostring(pingId)
        .. " from=" .. tostring(player:GetName())
        .. " team=" .. tostring(teamNumber)
        .. " type=" .. tostring(pingType)
        .. " kind=" .. tostring(kind)
        .. " point=" .. FormatVector(point)
        .. " recipients=" .. tostring(recipientCount)
        .. " teams=" .. FormatTeamList(recipientTeams))

    return true

end

Server.HookNetworkMessage("NS2PingsPing", OnNS2PingsPing)

Print(kTag .. " ServerEntry loaded")
