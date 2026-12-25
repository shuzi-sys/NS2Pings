-- NS2Pings ping wheel targeting: big-map/minimap context detection, world /
-- commander / map raycasts and quick pings. Methods attach to GUIPingWheel
-- after its class exists.

Script.Load("lua/NS2Pings/PingUtil.lua")
Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")

PingWheelTargeting = PingWheelTargeting or {}

local kTag = "[NS2PINGS]"

local kCommanderPingRange = 1000
local kMapPingTraceHeight = 500
local kMapPingTraceDown = 1000

-- Ping target selection: world plus players/structures and dropped weapons,
-- without held weapons, triggers, pathing, ragdolls, loose props, or
-- invisible collision geometry.
local kMaxPingRange = 100
-- Trace fractions are normalized over the 100-unit ray, so 0.01 is ~1 unit.
-- Ties within this tolerance prefer the entity trace, then select_visible.
local kPingTraceTieTolerance = 0.01

-- Set kAllowAirPing to false to restore "No target" when nothing is hit.
local kAllowAirPing = true
local kAirPingDistance = 40

local kPingTargetMask = CreateMaskExcludingGroups(
    PhysicsGroup.TriggerGroup,
    PhysicsGroup.PathingGroup,
    PhysicsGroup.CollisionGeometryGroup,
    PhysicsGroup.RagdollGroup,
    PhysicsGroup.CommanderPropsGroup,
    PhysicsGroup.AllowBulletsPropsGroup,
    PhysicsGroup.WeaponGroup,
    PhysicsGroup.ProjectileGroup,
    PhysicsGroup.WebsGroup,
    PhysicsGroup.PlayerControllersGroup,
    PhysicsGroup.BigPlayerControllersGroup)

local function GetMinimapCursorInfo(cursorX, cursorY)

    local minimapScript = ClientUI and ClientUI.GetScript and ClientUI.GetScript("GUIMinimapFrame") or nil
    if not minimapScript or not minimapScript.GetMinimapItem then
        return nil
    end

    local containsPoint, withinX, withinY = GUIItemContainsPoint(
        minimapScript:GetMinimapItem(), cursorX, cursorY)
    if not containsPoint then
        return nil
    end

    local size = minimapScript:GetMinimapSize()
    if not size or size.x <= 0 or size.y <= 0 then
        return nil
    end

    return withinX / size.x, withinY / size.y

end

local function GetBigMapScript()
    local minimap = ClientUI and ClientUI.GetScript and ClientUI.GetScript("GUIMinimapFrame") or nil
    if not minimap or not minimap.GetMinimapItem or not minimap.background then
        return nil
    end
    return minimap
end

local function IsBigMapOpenForNonCommander()

    local minimap = GetBigMapScript()
    if not minimap then
        return false
    end

    local player = Client.GetLocalPlayer()
    if not player or (player.isa and player:isa("Commander")) then
        return false
    end

    if not GUIMinimapFrame or minimap.comMode ~= GUIMinimapFrame.kModeBig then
        return false
    end

    return minimap.visible ~= false and minimap.background:GetIsVisible()

end

local function IsBigMapPingContext()

    if not IsBigMapOpenForNonCommander() then
        return false
    end

    local player = Client.GetLocalPlayer()
    if not player then
        return false
    end

    if PlayerUI_GetIsSpecating and PlayerUI_GetIsSpecating() then
        return false
    end

    if PlayerUI_IsAReadyRoomPlayer and PlayerUI_IsAReadyRoomPlayer() then
        return false
    end

    if not (PlayerUI_IsOnMarineTeam() or PlayerUI_IsOnAlienTeam()) then
        return false
    end

    -- Dead players may ping, but only through the big map. GetPlayerIsSpawning
    -- can be true while they choose a hive/base, so it must not block this map
    -- context. The first-person path is blocked separately in GetOpenGate and
    -- AcquireQuickPingTarget.
    if not HasMixin(player, "Live") then
        return false
    end

    return true

end

local function GetBigMapCursorInfo()
    local minimap = GetBigMapScript()
    if not minimap or not GUIMinimapFrame or minimap.comMode ~= GUIMinimapFrame.kModeBig then
        return nil
    end

    local cursorX, cursorY = Client.GetCursorPosScreen()
    local containsPoint, withinX, withinY = GUIItemContainsPoint(
        minimap:GetMinimapItem(), cursorX, cursorY)
    if not containsPoint then
        return nil
    end

    local size = minimap:GetMinimapSize()
    if not size or size.x <= 0 or size.y <= 0 then
        return nil
    end

    return withinX / size.x, withinY / size.y, cursorX, cursorY
end

function GUIPingWheel:IsBigMapPingContext()
    return IsBigMapPingContext()
end

local function GetTraceField(trace, field)
    if not trace then
        return "nil"
    end
    local ok, value = pcall(function() return trace[field] end)
    if not ok then
        return "unavailable"
    end
    return tostring(value)
end

local function IsPingEntityTrace(trace)

    local entity = trace and trace.entity
    if not entity or not entity.isa then
        return false
    end

    -- Players and structures derive from ScriptActor. Keep the Player check
    -- explicit so a player is still an entity if the hierarchy changes.
    return entity:isa("Player") or entity:isa("ScriptActor")

end

local function FormatTraceSummary(trace)
    if not trace then
        return "nil"
    end
    local endPoint = trace.endPoint or Vector(0, 0, 0)
    local normal = trace.normal or Vector(0, 0, 0)
    return "f=" .. string.format("%.4f", trace.fraction or 1)
        .. " p=" .. PingUtil.FormatVector(endPoint)
        .. " n=" .. PingUtil.FormatVector(normal)
end

local function LogPingTarget(hit, kind, point, normal, entity, distance, traceSource, extra)
    local pointString = hit and PingUtil.FormatVector(point) or "none"
    local normalString = hit and PingUtil.FormatVector(normal) or "none"
    local entityString = entity and entity:GetClassName() or "nil"
    Print(kTag .. " PINGTARGET hit=" .. tostring(hit)
        .. " kind=" .. kind
        .. " point=" .. pointString
        .. " normal=" .. normalString
        .. " entity=" .. entityString
        .. " dist=" .. string.format("%.1f", distance)
        .. " trace=" .. traceSource
        .. (extra or ""))
end

local function SetPingTarget(wheel, hit, kind, point, normal, entity, distance, traceSource, extra)
    wheel.pingTarget = {
        hit = hit,
        kind = kind,
        point = point,
        normal = normal,
        entity = entity,
        distance = distance,
        traceSource = traceSource,
    }
    LogPingTarget(hit, kind, point, normal, entity, distance, traceSource, extra)
end

function GUIPingWheel:AcquireCommanderPingTarget(screenX, screenY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"

    if player and screenX and screenY then

        local pick = Client.CreatePickingRayXY(screenX, screenY)
        if pick then

            pick = GetNormalizedVector(pick)
            local start = player:GetOrigin()
            local endPoint = start + pick * kCommanderPingRange
            local trace = Shared.TraceRay(start, endPoint, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - start):GetLength()
                traceSource = "commander_cursor"
            end

        end

    end

    SetPingTarget(self, hit, kind, point, normal, nil, distance, traceSource)

end

function GUIPingWheel:AcquireCommanderMinimapPingTarget(mmX, mmY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"

    if player and mmX and mmY and MinimapToWorld then

        local startPos = MinimapToWorld(player, mmX, mmY)
        if startPos then

            startPos.y = player:GetOrigin().y
            local endPos = startPos + Vector(0, -200, 0)
            local trace = Shared.TraceRay(startPos, endPos, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - startPos):GetLength()
                traceSource = "commander_minimap"
            end

        end

    end

    SetPingTarget(self, hit, kind, point, normal, nil, distance, traceSource)

end

-- Big map -> world -> floor. The primary trace is the same one used by the
-- commander minimap ping; the high trace is a fallback for maps where the
-- local player is not above the target floor.
function GUIPingWheel:AcquireMapPingTarget(mmX, mmY)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local distance = 0
    local traceSource = "none"
    local startY = 0
    local traceFraction = 1

    if player and mmX and mmY and MinimapToWorld then

        local startPos = MinimapToWorld(player, mmX, mmY)
        if startPos then

            startPos.y = player:GetOrigin().y
            startY = startPos.y
            local endPos = startPos + Vector(0, -200, 0)
            local trace = Shared.TraceRay(startPos, endPos, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

            if trace and trace.fraction < 1 then
                hit = true
                kind = "world"
                point = trace.endPoint
                normal = trace.normal or Vector(0, 0, 0)
                distance = (point - startPos):GetLength()
                traceSource = "map_cursor"
                traceFraction = trace.fraction
            else
                local heightmap = GetHeightmap()
                local elevation = nil
                if heightmap and heightmap.GetElevation then
                    elevation = heightmap:GetElevation(startPos.x, startPos.z)
                end
                if not elevation then
                    elevation = player:GetOrigin().y
                end

                local highStart = Vector(startPos.x, elevation + kMapPingTraceHeight, startPos.z)
                startY = highStart.y
                local highEnd = highStart + Vector(0, -kMapPingTraceDown, 0)
                local highTrace = Shared.TraceRay(highStart, highEnd, CollisionRep.Select, PhysicsMask.CommanderSelect, EntityFilterAll())

                if highTrace and highTrace.fraction < 1 then
                    hit = true
                    kind = "world"
                    point = highTrace.endPoint
                    normal = highTrace.normal or Vector(0, 0, 0)
                    distance = (point - highStart):GetLength()
                    traceSource = "map_cursor_high"
                    traceFraction = highTrace.fraction
                end
            end

        end

    end

    local worldX = point.x
    local worldZ = point.z
    local extra = " mm=" .. string.format("%.3f,%.3f", mmX or 0, mmY or 0)
        .. " startY=" .. string.format("%.1f", startY)
        .. " fraction=" .. string.format("%.3f", traceFraction)
        .. " xz=" .. string.format("%.1f,%.1f", worldX, worldZ)
    SetPingTarget(self, hit, kind, point, normal, nil, distance, traceSource, extra)

end

function GUIPingWheel:CanUseQuickPing()

    local player = Client.GetLocalPlayer()
    if not player then
        return false
    end

    if player.isa and player:isa("Commander") then
        return true
    end

    if not HasMixin(player, "Live") or player:GetIsAlive() then
        return true
    end

    -- Dead players may only quick-ping through the big map with the cursor
    -- unlocked.
    return IsBigMapPingContext() and MouseTracker_GetIsVisible()

end

function GUIPingWheel:AcquireQuickPingTarget()

    local player = Client.GetLocalPlayer()
    if not player then
        return nil
    end

    if not self:CanUseQuickPing() then
        return nil
    end

    if IsBigMapOpenForNonCommander() and MouseTracker_GetIsVisible() then
        local mmX, mmY = GetBigMapCursorInfo()
        if not mmX then
            return nil
        end
        self:AcquireMapPingTarget(mmX, mmY)
        return self.pingTarget
    end

    local isCommander = player.isa and player:isa("Commander") or false
    if isCommander then
        local cursorX, cursorY = Client.GetCursorPosScreen()
        local mmX, mmY = GetMinimapCursorInfo(cursorX, cursorY)
        if mmX ~= nil then
            self:AcquireCommanderMinimapPingTarget(mmX, mmY)
        else
            self:AcquireCommanderPingTarget(cursorX, cursorY)
        end
        return self.pingTarget
    end

    local coords = GetRenderCameraCoords()
    if not coords then
        return nil
    end
    self:AcquirePingTarget(coords)
    return self.pingTarget

end

function GUIPingWheel:QuickPing(pingType)

    local target = self:AcquireQuickPingTarget()
    if target and target.hit then
        Print(kTag .. " QUICK_PING type=" .. tostring(pingType)
            .. " kind=" .. tostring(target.kind)
            .. " trace=" .. tostring(target.traceSource)
            .. " point=" .. PingUtil.FormatVector(target.point))
        self:SendPingRequest(pingType, target)
    end

end

function GUIPingWheel:AcquirePingTarget(coords)

    self.pingTarget = nil

    local player = Client.GetLocalPlayer()
    local screenWidth = Client.GetScreenWidth()
    local screenHeight = Client.GetScreenHeight()
    local pick = Client.CreatePickingRayXY(screenWidth / 2, screenHeight / 2)

    local hit = false
    local kind = "none"
    local point = Vector(0, 0, 0)
    local normal = Vector(0, 0, 0)
    local entity = nil
    local distance = 0
    local traceSource = "none"
    local winner = "none"

    if coords and pick then

        pick = GetNormalizedVector(pick)
        local start = coords.origin
        local endPoint = start + pick * kMaxPingRange
        local filter = player and EntityFilterOne(player) or EntityFilterAll()

        local function RunTrace(label, collisionRep, mask)

            local attempt = Shared.TraceRay(start, endPoint, collisionRep, mask, filter)

            if PingUtil.IsDebugEnabled() then

                local attemptFraction = attempt and attempt.fraction or 1
                local attemptEnd = attempt and attempt.endPoint or Vector(0, 0, 0)
                local attemptNormal = attempt and attempt.normal or Vector(0, 0, 0)
                local attemptEntity = attempt and attempt.entity or nil

                PingUtil.DebugPrint(kTag .. " PINGTARGET_DEBUG trace=" .. label
                    .. " mask=" .. tostring(mask)
                    .. " origin=" .. PingUtil.FormatVector(start)
                    .. " dir=" .. PingUtil.FormatVector(pick)
                    .. " max=" .. tostring(kMaxPingRange)
                    .. " fraction=" .. string.format("%.4f", attemptFraction)
                    .. " endPoint=" .. PingUtil.FormatVector(attemptEnd)
                    .. " normal=" .. PingUtil.FormatVector(attemptNormal)
                    .. " entity=" .. (attemptEntity and attemptEntity:GetClassName() or "nil")
                    .. " surface=" .. GetTraceField(attempt, "surface")
                    .. " physicsGroup=" .. GetTraceField(attempt, "physicsGroup")
                    .. " hitGroup=" .. GetTraceField(attempt, "hitGroup"))

            end

            return attempt

        end

        -- Always run all three traces on the same ray. The closest hit wins so
        -- a wall seen only by bullets/Default can override a farther Select hit.
        local selectAttempt = RunTrace("select_visible", CollisionRep.Select, kPingTargetMask)
        local defaultAttempt = RunTrace("default_visible", CollisionRep.Default, kPingTargetMask)
        local bulletsAttempt = RunTrace("bullets", CollisionRep.Default, PhysicsMask.Bullets)

        local selectHit = selectAttempt ~= nil and (selectAttempt.fraction or 1) < 1
        local defaultHit = defaultAttempt ~= nil and (defaultAttempt.fraction or 1) < 1
        local bulletsHit = bulletsAttempt ~= nil and (bulletsAttempt.fraction or 1) < 1

        local entityTrace = (selectHit and IsPingEntityTrace(selectAttempt)) and selectAttempt or nil

        -- Entity hits are only valid while no world trace (Default/Bullets) is
        -- closer by more than the tolerance. A visible entity in front of a wall
        -- still wins; an entity behind a closer wall does not.
        local worldFraction = nil
        if defaultHit then
            worldFraction = defaultAttempt.fraction
        end
        if bulletsHit and (worldFraction == nil or bulletsAttempt.fraction < worldFraction) then
            worldFraction = bulletsAttempt.fraction
        end
        local entityAllowed = entityTrace ~= nil
            and (worldFraction == nil or entityTrace.fraction <= worldFraction + kPingTraceTieTolerance)

        local winningTrace = nil
        local winningSource = nil

        if entityAllowed then
            winningTrace = entityTrace
            winningSource = "select_visible"
            winner = "entity"
        else
            -- First trace on ties: select_visible, then default_visible, then bullets.
            local function Consider(trace, source)
                if not trace or (trace.fraction or 1) >= 1 then
                    return
                end
                if not winningTrace then
                    winningTrace = trace
                    winningSource = source
                elseif trace.fraction < winningTrace.fraction - kPingTraceTieTolerance then
                    winningTrace = trace
                    winningSource = source
                end
            end

            Consider(selectAttempt, "select_visible")
            Consider(defaultAttempt, "default_visible")
            Consider(bulletsAttempt, "bullets")

            winner = winningSource or "none"
        end

        if winningTrace then

            hit = true
            normal = winningTrace.normal or Vector(0, 0, 0)
            traceSource = winningSource

            if winner == "entity" then
                kind = "entity"
                entity = winningTrace.entity
                -- Mobile players use the exact hit point. Static targets keep
                -- the current origin snap (ResourcePoints must stay centred).
                if entity:isa("Player") then
                    point = winningTrace.endPoint or entity:GetOrigin()
                else
                    point = entity:GetOrigin()
                end
            else
                -- World winner: use the hit surface, even if the trace touched
                -- an entity. Only the select_visible entity path uses GetOrigin.
                kind = "world"
                point = winningTrace.endPoint
            end

            distance = (point - start):GetLength()

        elseif kAllowAirPing then

            hit = true
            kind = "air"
            point = start + pick * kAirPingDistance
            normal = Vector(0, 0, 0)
            distance = kAirPingDistance
            traceSource = "air"
            winner = "air"

            if PingUtil.IsDebugEnabled() then
                PingUtil.DebugPrint(kTag .. " PINGTARGET_DEBUG trace=air"
                    .. " kind=air"
                    .. " origin=" .. PingUtil.FormatVector(start)
                    .. " dir=" .. PingUtil.FormatVector(pick)
                    .. " dist=" .. tostring(kAirPingDistance)
                    .. " point=" .. PingUtil.FormatVector(point)
                    .. " normal=" .. PingUtil.FormatVector(normal))
            end

        end

        if PingUtil.IsDebugEnabled() then
            PingUtil.DebugPrint(kTag .. " PINGTARGET_TRACES"
                .. " select=" .. FormatTraceSummary(selectAttempt)
                .. " default=" .. FormatTraceSummary(defaultAttempt)
                .. " bullets=" .. FormatTraceSummary(bulletsAttempt)
                .. " winner=" .. tostring(winner))
        end

    end

    SetPingTarget(self, hit, kind, point, normal, entity, distance, traceSource)

end

PingWheelTargeting.GetMinimapCursorInfo = GetMinimapCursorInfo
PingWheelTargeting.GetBigMapScript = GetBigMapScript
PingWheelTargeting.IsBigMapOpenForNonCommander = IsBigMapOpenForNonCommander
PingWheelTargeting.IsBigMapPingContext = IsBigMapPingContext
PingWheelTargeting.GetBigMapCursorInfo = GetBigMapCursorInfo
