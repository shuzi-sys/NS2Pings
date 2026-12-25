-- NS2Pings server entry: validates ping requests, resolves target actions,
-- and emits display pings to the pinger's team and spectators.
-- Per-player token bucket: max 3 tokens, one regenerated every 6 seconds.
local kTag = "[NS2PINGS]"

Script.Load("lua/NS2Pings/PingActionDefs.lua")

local kPingTypeMin = PingActionDefs.PingTypeMin
local kPingTypeMax = PingActionDefs.PingTypeMax

local kKindWorld = PingActionDefs.PingKind.world
local kKindEntity = PingActionDefs.PingKind.entity
local kKindAir = PingActionDefs.PingKind.air

local function FormatVector(v)
    return string.format("%.1f,%.1f,%.1f", v.x, v.y, v.z)
end

local function IsFiniteNumber(value)
    return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
end

local function IsFiniteVector(v)
    if not v then
        return false
    end
    local ok, x, y, z = pcall(function()
        return v.x, v.y, v.z
    end)
    return ok and IsFiniteNumber(x) and IsFiniteNumber(y) and IsFiniteNumber(z)
end

local gNextPingId = 1

-- Per-player ping token bucket: at most 3 pings, one token regenerated every
-- 2 seconds. Keyed by the player entity; weak keys let disconnected players be
-- collected without an explicit cleanup hook.
local kPingBucketMax = 3
local kPingBucketRegenInterval = 6
local gPingBuckets = setmetatable({}, {
    __mode = "k"
})

local function GetPingBucket(player, now)

    local bucket = gPingBuckets[player]
    if not bucket then
        bucket = {
            tokens = kPingBucketMax,
            lastUpdate = now
        }
        gPingBuckets[player] = bucket
        return bucket
    end

    local elapsed = now - bucket.lastUpdate
    if elapsed > 0 then
        bucket.tokens = math.min(kPingBucketMax, bucket.tokens + elapsed / kPingBucketRegenInterval)
        bucket.lastUpdate = now
    end

    return bucket

end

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

-- Per-player ping cooldown. Only valid requests reach this point, so invalid
-- messages never consume a token.
local function AcceptPing(player, pingType, kind, point, normal)

    local now = Shared.GetTime()
    local bucket = GetPingBucket(player, now)

    if bucket.tokens < 1 then
        local wait = (1 - bucket.tokens) * kPingBucketRegenInterval
        return false, string.format("cooldown tokens=%.2f wait=%.2fs", bucket.tokens, wait)
    end

    bucket.tokens = bucket.tokens - 1
    return true, "ok"

end

local function RejectPing(reason, player)
    Print(kTag .. " PING_REQUEST_REJECT reason=" .. tostring(reason) .. " player=" ..
              tostring(player and player:GetName() or "nil") .. " id=" .. tostring(player and player:GetId() or "nil"))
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

    local pingType, kind, point, normal, targetEntityId = ParseNS2PingsPingMessage(message)

    if not IsFiniteNumber(pingType) or pingType % 1 ~= 0 or pingType < kPingTypeMin or pingType > kPingTypeMax then
        return RejectPing("type=" .. tostring(pingType), player)
    end

    if not IsFiniteNumber(kind) or (kind ~= kKindWorld and kind ~= kKindEntity and kind ~= kKindAir) then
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

    if not team or (teamNumber ~= kMarineTeamType and teamNumber ~= kAlienTeamType) or
        (teamType ~= kMarineTeamType and teamType ~= kAlienTeamType) then
        return RejectPing("no_team team=" .. tostring(teamNumber) .. " teamType=" .. tostring(teamType), player)
    end

    local accepted, acceptReason = AcceptPing(player, pingType, kind, point, normal)
    if not accepted then
        return RejectPing(acceptReason or "not_accepted", player)
    end

    -- Resolve the target and the dynamic action on the server. The client's
    -- point is static (captured when the wheel opened); no trace is repeated
    -- from the player's current position, so moving while holding the wheel is
    -- allowed. The target id is used only for classification/name/health and is
    -- never broadcast. Also this way pinging an entity only reveals it's location
    -- when ping was first traced but doesnt give it's current location (useful
    -- for pinging enemies as targets)
    local target = nil
    if targetEntityId and targetEntityId ~= 0 then
        target = Shared.GetEntity(targetEntityId)
    end

    local action, targetInfo = PingActionDefs.ResolvePingAction(pingType, target, player)
    if action == nil or action == PingActionDefs.Action.default then
        action = PingActionDefs.Action.default
    end

    local targetName = ""
    local targetTechId = 0
    local healthPercent = 0
    local showHealth = false
    local buildPercent = 0
    local showBuild = false

    -- Resource-point build pings are location-only. A structure that is still
    -- under construction uses the new generic Build action and does carry the
    -- target/tech id plus construction progress.
    local locationOnly = action == PingActionDefs.Action.build_resource_tower or
        action == PingActionDefs.Action.build_harvester

    if action ~= PingActionDefs.Action.default and targetInfo and not locationOnly then
        local targetEntity = targetInfo.targetEntity
        if targetEntity then
            if targetEntity:isa("Player") then
                targetName = targetEntity:GetName() or ""
            else
                targetTechId = targetInfo.displayTechId or 0
            end
            if action == PingActionDefs.Action.build then
                buildPercent = targetInfo.buildPercent or 0
                showBuild = true
            elseif targetInfo.showHealth then
                healthPercent = targetInfo.healthPercent or 0
                showHealth = true
            end
        end
    end

    Print(kTag .. " PING_REQUEST player=" .. tostring(player:GetName()) .. " id=" .. tostring(player:GetId()) ..
              " team=" .. tostring(teamNumber) .. " type=" .. tostring(pingType) .. " kind=" .. tostring(kind) ..
              " point=" .. FormatVector(point) .. " normal=" .. FormatVector(normal) .. " target=" ..
              tostring(targetEntityId) .. " action=" .. tostring(action) .. " targetName=" .. tostring(targetName) ..
              " targetTechId=" .. tostring(targetTechId) .. " health=" .. tostring(healthPercent) .. " showHealth=" ..
              tostring(showHealth) .. " build=" .. tostring(buildPercent) .. " showBuild=" .. tostring(showBuild))

    -- Emit the ping to the pinger's team and to the spectators.
    local pingId = gNextPingId
    gNextPingId = gNextPingId + 1

    local showMessage = BuildNS2PingsPingShowMessage(pingId, pingType, kind, point, normal, teamNumber, player:GetId(),
        action, targetName, targetTechId, healthPercent, showHealth, buildPercent, showBuild)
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

    Print(kTag .. " PING_EMIT id=" .. tostring(pingId) .. " from=" .. tostring(player:GetName()) .. " team=" ..
              tostring(teamNumber) .. " type=" .. tostring(pingType) .. " kind=" .. tostring(kind) .. " point=" ..
              FormatVector(point) .. " recipients=" .. tostring(recipientCount) .. " teams=" ..
              FormatTeamList(recipientTeams))

    return true

end

Server.HookNetworkMessage("NS2PingsPing", OnNS2PingsPing)

Print(kTag .. " ServerEntry loaded")
