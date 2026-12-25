-- Shared ping target classification and action rules.
--
-- Loaded by SharedEntry.lua and PingLabels.lua so the client preview and the
-- server authority use the same rules. The action is determined by the ping
-- type plus the entity that was hit; the ping point itself stays where it was
-- captured on the client.

NS2PingsPingType = NS2PingsPingType or {
    marker = 0,
    caution = 1,
    push = 2,
    on_my_way = 3,
    lets_fight = 4,
    help = 5,
    scan_vision = 6,
    enemy_missing = 7,
    spotted = 8,
}

NS2PingsAction = NS2PingsAction or {
    default = 0,
    attack = 1,
    defend = 2,
    pickup = 3,
    weld = 4,
    retreat = 5,
    build_resource_tower = 6,
    build_harvester = 7,
    build = 8,
}

local kActionKeyByValue = {
    [NS2PingsAction.attack] = "attack",
    [NS2PingsAction.defend] = "defend",
    [NS2PingsAction.pickup] = "pickup",
    [NS2PingsAction.weld] = "weld",
    [NS2PingsAction.retreat] = "retreat",
    [NS2PingsAction.build_resource_tower] = "build_resource_tower",
    [NS2PingsAction.build_harvester] = "build_harvester",
    [NS2PingsAction.build] = "build",
}

-- Visual keys are intentionally data-driven. Weld/Heal are the same action but
-- use a team-specific label/icon; both use the Help green in chat. Attack uses
-- the same red as the Caution ping. Build uses the Help icon/color temporarily.
-- When custom .dds art arrives, point iconKey/colorKey at the new keys and add
-- the matching PingLabels.icons/colors entries.
NS2PingsActionVisuals = NS2PingsActionVisuals or {
    [NS2PingsAction.attack] = { labelKey = "attack", iconKey = "target", colorKey = "caution" },
    [NS2PingsAction.defend] = { labelKey = "defend", iconKey = "push", colorKey = "push" },
    [NS2PingsAction.pickup] = { labelKey = "pickup", iconKey = "push", colorKey = "push" },
    [NS2PingsAction.weld] = {
        labelKey = "weld",
        iconKey = "push",
        colorKey = "help",
        teamVisuals = {
            -- 2 == kAlienTeamType. Use the literal so this table does not
            -- depend on the game having defined the global at load time.
            [2] = { labelKey = "heal", iconKey = "push", colorKey = "help" },
        },
    },
    [NS2PingsAction.retreat] = { labelKey = "retreat", iconKey = "push", colorKey = "push" },
    [NS2PingsAction.build_resource_tower] = { labelKey = "build_resource_tower", iconKey = "push", colorKey = "push" },
    [NS2PingsAction.build_harvester] = { labelKey = "build_harvester", iconKey = "push", colorKey = "push" },
    [NS2PingsAction.build] = { labelKey = "build", iconKey = "help", colorKey = "help", fallbackIconKey = "help" },
}

function NS2PingsGetActionKey(action)
    return kActionKeyByValue[action]
end

function NS2PingsGetActionVisual(action, teamType)

    local visual = NS2PingsActionVisuals[action]
    if not visual then
        return nil
    end

    local variant = teamType and visual.teamVisuals and visual.teamVisuals[teamType]
    if not variant then
        return visual
    end

    local merged = {}
    for key, value in pairs(visual) do
        merged[key] = value
    end
    for key, value in pairs(variant) do
        merged[key] = value
    end
    return merged

end

local function GetTeamRelation(player, entity)

    if not player or not entity or not entity.isa or not HasMixin then
        return nil
    end
    if not HasMixin(entity, "Team") then
        return nil
    end

    if GetAreEnemies and GetAreEnemies(player, entity) then
        return "enemy"
    end
    if GetAreFriends and GetAreFriends(player, entity) then
        return "friendly"
    end
    if not GetAreFriends and player.GetTeamNumber and entity.GetTeamNumber and
        player:GetTeamNumber() == entity:GetTeamNumber() then
        return "friendly"
    end

    return nil

end

local function GetHealthScalar(entity)
    if entity and HasMixin(entity, "Live") and entity.GetHealthScalar then
        return entity:GetHealthScalar()
    end
    return 0
end

local function GetHealthPercent(entity)
    local scalar = GetHealthScalar(entity)
    if not scalar then
        return 0
    end
    scalar = math.max(0, math.min(1, scalar))
    return math.floor(scalar * 100 + 0.5)
end

local function GetBuiltFraction(entity)
    if entity and entity.GetBuiltFraction then
        local fraction = entity:GetBuiltFraction()
        if fraction then
            return math.max(0, math.min(1, fraction))
        end
    end
    return 1
end

-- A structure that was placed but has not been armed/constructed yet.
-- ConstructMixin exposes constructionComplete through GetIsBuilt().
local function IsUnderConstruction(entity)
    return entity and entity.isa and HasMixin and HasMixin(entity, "Construct") and
        entity.GetIsBuilt and not entity:GetIsBuilt()
end

local function GetDisplayTechId(entity, fallback)
    if entity and entity.GetTechId then
        local techId = entity:GetTechId()
        if techId and techId ~= 0 then
            return techId
        end
    end
    return fallback or 0
end

local function MakeLiveInfoForPlayer(relation, category, entity, showHealth, player)

    local weldable = HasMixin(entity, "Weldable")
    local canBeWelded = false
    if weldable and entity.GetCanBeWelded and player then
        canBeWelded = entity:GetCanBeWelded(player) == true
    end

    local healable = entity.GetIsHealable and entity:GetIsHealable() == true or false
    local canBeHealed = entity.GetCanBeHealed and entity:GetCanBeHealed() == true or false
    local buildFraction = GetBuiltFraction(entity)

    return {
        category = category,
        targetEntity = entity,
        relation = relation,
        showHealth = showHealth == true,
        healthScalar = GetHealthScalar(entity),
        healthPercent = GetHealthPercent(entity),
        displayTechId = GetDisplayTechId(entity, 0),
        weldable = weldable,
        canBeWelded = canBeWelded,
        healable = healable,
        canBeHealed = canBeHealed,
        underConstruction = IsUnderConstruction(entity),
        buildFraction = buildFraction,
        buildPercent = math.floor(buildFraction * 100 + 0.5)
    }

end

local function MakeFixedInfo(category, entity, relation, displayTechId)

    return {
        category = category,
        targetEntity = entity,
        relation = relation,
        showHealth = false,
        healthScalar = 0,
        healthPercent = 0,
        displayTechId = displayTechId or 0,
        weldable = false,
        canBeWelded = false,
        healable = false,
        canBeHealed = false,
        underConstruction = false,
        buildFraction = 1,
        buildPercent = 100
    }

end

-- Returns a target description for the action resolver:
--   category: enemy_structure / friendly_structure / enemy_live / friendly_live
--             enemy_player / friendly_player / enemy_pickup / friendly_pickup
--             resource_point_marine / resource_point_alien
--   targetEntity: entity used for the chat name/tech id (attached structure for
--                 an occupied resource point)
--   underConstruction: structure placed but not armed yet
--   healthPercent: health + armor percentage (rounded, server-authoritative)
--   buildPercent: construction progress percentage
--   weldable / canBeWelded: marine repair
--   healable / canBeHealed: alien repair (LiveMixin)
function NS2PingsGetTargetInfo(entity, player)

    if not entity or not player then
        return nil
    end
    if not HasMixin or not entity.isa then
        return nil
    end

    -- Resource points are neutral map entities; handle them before Team.
    if entity:isa("ResourcePoint") then
        local attached = entity.GetAttached and entity:GetAttached() or nil
        if attached then
            return NS2PingsGetTargetInfo(attached, player)
        end
        local teamType = player.GetTeamType and player:GetTeamType() or nil
        if teamType == kMarineTeamType then
            return MakeFixedInfo("resource_point_marine", entity, nil, 0)
        elseif teamType == kAlienTeamType then
            return MakeFixedInfo("resource_point_alien", entity, nil, 0)
        end
        return nil
    end

    -- Hallucinations are never excluded: classify them by the type they
    -- emulate so a fake and a real entity produce the same action (balance).
    if entity:isa("Hallucination") and entity.GetAssignedTechId then
        local relation = GetTeamRelation(player, entity)
        if not relation then
            return nil
        end
        local assigned = entity:GetAssignedTechId()
        local isUnit = assigned == kTechId.Drifter or assigned == kTechId.Skulk or assigned == kTechId.Gorge or
            assigned == kTechId.Lerk or assigned == kTechId.Fade or assigned == kTechId.Onos
        local category = relation .. (isUnit and "_live" or "_structure")
        local info = MakeLiveInfoForPlayer(relation, category, entity, not isUnit, player)
        info.displayTechId = assigned or 0
        return info
    end

    local relation = GetTeamRelation(player, entity)
    if not relation then
        return nil
    end

    -- Players, including player hallucinations (they are Player subclasses).
    if entity:isa("Player") then
        if not entity.GetIsAlive or not entity:GetIsAlive() then
            return nil
        end
        local info = MakeLiveInfoForPlayer(relation, relation .. "_player", entity, false, player)
        info.displayTechId = 0
        return info
    end

    -- Dropped weapons.
    if entity:isa("Weapon") and entity.GetWeaponWorldState and entity:GetWeaponWorldState() then
        return MakeFixedInfo(relation .. "_pickup", entity, relation, GetDisplayTechId(entity, 0))
    end

    -- Pickups: Jetpack, Exosuit, etc. Exosuit shows health; the rest do not.
    if HasMixin(entity, "Pickupable") then
        local isExosuit = entity:isa("Exosuit")
        local info = MakeLiveInfoForPlayer(relation, relation .. "_pickup", entity, isExosuit, player)
        if not isExosuit then
            info.healthScalar = 0
            info.healthPercent = 0
        end
        return info
    end

    -- Mobile support/mechanical units.
    local isMacOrArc = entity:isa("MAC") or entity:isa("ARC")
    local isDrifterOrBabbler = entity:isa("Drifter") or entity:isa("Babbler")
    if isMacOrArc or isDrifterOrBabbler then
        if not entity.GetIsAlive or not entity:GetIsAlive() then
            return nil
        end
        return MakeLiveInfoForPlayer(relation, relation .. "_live", entity, isMacOrArc, player)
    end

    -- Static structures and other live team entities.
    if HasMixin(entity, "Live") then
        if not entity.GetIsAlive or not entity:GetIsAlive() then
            return nil
        end
        return MakeLiveInfoForPlayer(relation, relation .. "_structure", entity, true, player)
    end

    return nil

end

local function CanRepair(info, isAlien)
    if isAlien then
        -- Alien structures/units use LiveMixin:GetIsHealable().
        return info.healable == true
    end
    return info.weldable == true and info.canBeWelded == true
end

-- Marker on a friendly structure:
--   * not built yet       -> build / arm
--   * built but damaged   -> weld (marine) / heal (alien), or defend if not repairable
--   * built and full life -> defend
local function ResolveFriendlyStructureMarker(info, isAlien)
    if info.underConstruction then
        return "build"
    end
    if (info.healthPercent or 0) < 100 and CanRepair(info, isAlien) then
        return "weld"
    end
    return "defend"
end

-- Marker on a friendly unit (MAC/ARC/Drifter/Babbler):
--   * full life -> defend
--   * damaged   -> weld / heal, or defend if not repairable
local function ResolveFriendlyUnitMarker(info, isAlien)
    if (info.healthPercent or 0) < 100 and CanRepair(info, isAlien) then
        return "weld"
    end
    return "defend"
end

function NS2PingsResolvePingAction(pingType, entity, player)

    local info = NS2PingsGetTargetInfo(entity, player)
    if not info then
        return NS2PingsAction.default, nil
    end

    local teamType = nil
    if player then
        if player.GetTeamType then
            teamType = player:GetTeamType()
        elseif player.GetTeamNumber then
            teamType = player:GetTeamNumber()
        end
    end
    local isAlien = teamType == kAlienTeamType
    local category = info.category
    local actionKey = nil

    if pingType == NS2PingsPingType.marker then

        if category == "resource_point_marine" then
            actionKey = "build_resource_tower"
        elseif category == "resource_point_alien" then
            actionKey = "build_harvester"
        elseif category == "enemy_structure" or category == "enemy_live" or category == "enemy_player" then
            actionKey = "attack"
        elseif category == "enemy_pickup" then
            actionKey = "defend"
        elseif category == "friendly_structure" then
            actionKey = ResolveFriendlyStructureMarker(info, isAlien)
        elseif category == "friendly_live" then
            actionKey = ResolveFriendlyUnitMarker(info, isAlien)
        elseif category == "friendly_pickup" then
            actionKey = "pickup"
        end

    elseif pingType == NS2PingsPingType.caution then

        if category == "enemy_structure" or category == "enemy_live" or category == "enemy_player" or
            category == "enemy_pickup" then
            actionKey = "retreat"
        end

    elseif pingType == NS2PingsPingType.help then

        if category == "friendly_structure" then
            -- Help on a friendly structure always calls for defense,
            -- regardless of its construction state or health.
            actionKey = "defend"
        elseif category == "friendly_live" or category == "friendly_pickup" then
            if (info.healthPercent or 0) < 100 and CanRepair(info, isAlien) then
                actionKey = "weld"
            end
        elseif category == "enemy_pickup" then
            actionKey = "defend"
        end

    end

    if not actionKey then
        return NS2PingsAction.default, info
    end

    return NS2PingsAction[actionKey], info

end
