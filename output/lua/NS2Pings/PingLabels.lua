-- NS2Pings ping labels, indexed by key with English fallback values.

PingLabels = PingLabels or {}

Script.Load("lua/NS2Pings/PingActionDefs.lua")

if not NS2PingsLocale and Script and Script.Load then
    Script.Load("lua/NS2Pings/Localization/Localization.lua")
end

PingLabels.sectorKeys = {
    "caution",
    "push",
    "on_my_way",
    "lets_fight",
    "help",
    "scan_vision",
    "enemy_missing",
    "spotted",
}

-- Canonical ping types. Type 0 is the center marker; types 1..8 match the
-- eight wheel sectors.
PingLabels.typeKeys = {
    "marker",
    "caution",
    "push",
    "on_my_way",
    "lets_fight",
    "help",
    "scan_vision",
    "enemy_missing",
    "spotted",
}

PingLabels.typeByKey = {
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

PingLabels.keyByType = {
    [0] = "marker",
    [1] = "caution",
    [2] = "push",
    [3] = "on_my_way",
    [4] = "lets_fight",
    [5] = "help",
    [6] = "scan_vision",
    [7] = "enemy_missing",
    [8] = "spotted",
}

-- Fixed ping colors, independent of the player's team. Sector keys match
-- PingLabels.sectorKeys; marker has no icon.
PingLabels.colors = {
    spotted = { 1.0, 1.0, 1.0 },
    caution = { 0.9, 0.2, 0.2 },
    enemy_missing = { 1.0, 0.85, 0.2 },
    help = { 0.3, 0.85, 0.3 },
    lets_fight = { 0.65, 0.65, 0.65 },
    on_my_way = { 0.45, 0.85, 1.0 },
    push = { 0.7, 0.4, 0.95 },
    scan_vision = { 0.2, 0.4, 1.0 },
    pickup = { 205 / 255, 245 / 255, 1.0 },
}

PingLabels.icons = {
    caution = "ui/ping_icon_caution.dds",
    push = "ui/ping_icon_push.dds",
    on_my_way = "ui/ping_icon_on_my_way.dds",
    lets_fight = "ui/ping_icon_lets_fight.dds",
    help = "ui/ping_icon_help.dds",
    scan_vision = "ui/ping_icon_scan.dds",
    enemy_missing = "ui/ping_icon_enemy_missing.dds",
    spotted = "ui/rifle.dds",
    target = "ui/ping_icon_target.dds",
}

-- High-contrast palettes. Icons and labels remain the primary channel; these
-- colors are an additional, redundant cue.
PingLabels.colorblindModeNames = {
    [1] = "protanopia",
    [2] = "deuteranopia",
    [3] = "tritanopia",
}

PingLabels.colorblindPalettes = {
    protanopia = {
        caution = { 0.835, 0.369, 0.000 },
        push = { 0.690, 0.486, 1.000 },
        on_my_way = { 0.337, 0.706, 0.914 },
        lets_fight = { 1.000, 1.000, 1.000 },
        help = { 0.000, 0.620, 0.451 },
        scan_vision = { 0.000, 0.898, 0.659 },
        enemy_missing = { 0.941, 0.894, 0.259 },
        spotted = { 0.741, 0.741, 0.741 },
    },
    deuteranopia = {
        caution = { 0.835, 0.369, 0.000 },
        push = { 0.690, 0.486, 1.000 },
        on_my_way = { 0.337, 0.706, 0.914 },
        lets_fight = { 1.000, 1.000, 1.000 },
        help = { 0.000, 0.620, 0.451 },
        scan_vision = { 0.000, 0.898, 0.659 },
        enemy_missing = { 0.941, 0.894, 0.259 },
        spotted = { 0.741, 0.741, 0.741 },
    },
    tritanopia = {
        caution = { 0.843, 0.098, 0.110 },
        push = { 0.690, 0.486, 1.000 },
        on_my_way = { 0.969, 0.506, 0.749 },
        lets_fight = { 1.000, 1.000, 1.000 },
        help = { 0.102, 0.588, 0.255 },
        scan_vision = { 0.000, 0.898, 0.659 },
        enemy_missing = { 0.992, 0.682, 0.380 },
        spotted = { 0.741, 0.741, 0.741 },
    },
}

local kAlienTeam = kAlienTeamType or 2

-- Pickup icons use the game's help-screen renders. Keys are kTechId names and
-- are resolved lazily so PingLabels can load before kTechId exists in tests.
local kPickupIconSpecs = {
    Rifle = { texture = "ui/helpScreen/icons/rifle.dds", width = 344, height = 139 },
    Pistol = { texture = "ui/helpScreen/icons/pistol.dds", width = 273, height = 173 },
    Shotgun = { texture = "ui/helpScreen/icons/shotgun.dds", width = 342, height = 109 },
    HeavyMachineGun = { texture = "ui/helpScreen/icons/machine_gun.dds", width = 362, height = 180 },
    GrenadeLauncher = { texture = "ui/helpScreen/icons/grenade_launcher.dds", width = 360, height = 157 },
    Flamethrower = { texture = "ui/helpScreen/icons/flamethrower.dds", width = 362, height = 138 },
    Welder = { texture = "ui/helpScreen/icons/welder.dds", width = 233, height = 208 },
    Jetpack = { texture = "ui/helpScreen/icons/jetpack.dds", width = 173, height = 202 },
    DropExosuit = { texture = "ui/ping_icon_exo.dds", width = 128, height = 128 },
    Exosuit = { texture = "ui/ping_icon_exo.dds", width = 128, height = 128 },
    DualMinigunExosuit = { texture = "ui/ping_icon_exo.dds", width = 128, height = 128 },
    ClawRailgunExosuit = { texture = "ui/ping_icon_exo.dds", width = 128, height = 128 },
}

local kActionIconSpecs = {
    attack = { texture = "ui/ping_icon_target.dds", width = 128, height = 128, tintKey = "caution" },
    build_marine = { texture = "ui/marine_welder.dds", width = 128, height = 128, tintKey = "native" },
    build_alien = { texture = "ui/gorge_spit.dds", width = 128, height = 128, tintKey = "native" },
    weld = { texture = "ui/marine_welder.dds", width = 128, height = 128, tintKey = "native" },
    heal = { texture = "ui/gorge_spit.dds", width = 128, height = 128, tintKey = "native" },
    defend = {
        texture = "ui/marine_buildmenu.dds",
        coords = { 255, 177, 304, 228 },
        width = 49,
        height = 51,
        tintKey = "help",
    },
    rt_marine = {
        texture = "ui/objectives_alien.dds",
        coords = { 256, 0, 512, 256 },
        width = 256,
        height = 256,
        tintKey = "team",
    },
    rt_alien = {
        texture = "ui/objectives_marine.dds",
        coords = { 256, 0, 512, 256 },
        width = 256,
        height = 256,
        tintKey = "team",
    },
}

local gPickupIconById = nil

local function GetPickupIconSpec(techId)

    if not techId or techId == 0 or not kTechId then
        return nil
    end

    if not gPickupIconById then
        gPickupIconById = {}
        for name, spec in pairs(kPickupIconSpecs) do
            local id = kTechId[name]
            if id then
                gPickupIconById[id] = spec
            end
        end
    end

    return gPickupIconById[techId]

end

local function GetTeamColor(team)

    -- The default marker uses these float colors in the world display and the
    -- minimap, so use the same source for team-tinted icons.
    local color = kMarineTeamColorFloat
    if team == kAlienTeam then
        color = kAlienTeamColorFloat
    end
    if color then
        return Color(color.r or 1, color.g or 1, color.b or 1, 1)
    end

    if GetColorForTeamNumber and ColorIntToColor then
        return ColorIntToColor(GetColorForTeamNumber(team))
    end

    return Color(1, 1, 1, 1)

end

local function MakeIconSpec(spec, colorKey, tintKey)

    return {
        texture = spec.texture,
        coords = spec.coords,
        width = spec.width,
        height = spec.height,
        colorKey = colorKey or "push",
        tintKey = tintKey or spec.tintKey or colorKey or "push",
    }

end

-- Shared color identifier: the same action colorKey drives the chat text
-- (GetActionVisual) and the action icon (GetPingIconSpec).
local function GetActionColorKey(action, teamType, targetTechId)
    local visual = PingLabels.GetActionVisual
        and PingLabels.GetActionVisual(action, teamType, targetTechId) or nil
    return visual and visual.colorKey or "push"
end

function PingLabels.FitIconSize(target, width, height)

    target = target or 0
    if not width or width <= 0 or not height or height <= 0 then
        return target, target
    end

    local scale = target / math.max(width, height)
    return width * scale, height * scale

end

function PingLabels.GetPingIconSpec(ping)

    if not ping then
        return nil
    end

    local action = ping.action or NS2PingsAction.default
    local team = ping.team
    local techId = ping.targetTechId

    if action == NS2PingsAction.default then
        local typeKey = PingLabels.GetTypeKey(ping.pingType)
        return {
            texture = PingLabels.GetIcon(typeKey),
            colorKey = typeKey,
            tintKey = typeKey,
        }
    end

    local pickupSpec = GetPickupIconSpec(techId)
    if pickupSpec and (action == NS2PingsAction.defend or action == NS2PingsAction.pickup) then
        return MakeIconSpec(pickupSpec, GetActionColorKey(action, team, techId), "pickup")
    end

    if action == NS2PingsAction.attack then
        local colorKey = GetActionColorKey(action, team, techId)
        return MakeIconSpec(kActionIconSpecs.attack, colorKey, colorKey)
    end

    if action == NS2PingsAction.defend then
        return MakeIconSpec(kActionIconSpecs.defend, GetActionColorKey(action, team, techId), "help")
    end

    if action == NS2PingsAction.build_resource_tower then
        return MakeIconSpec(kActionIconSpecs.rt_marine, GetActionColorKey(action, team, techId), "team")
    end

    if action == NS2PingsAction.build_harvester then
        return MakeIconSpec(kActionIconSpecs.rt_alien, GetActionColorKey(action, team, techId), "team")
    end

    if action == NS2PingsAction.build then
        local spec = team == kAlienTeam and kActionIconSpecs.build_alien or kActionIconSpecs.build_marine
        return MakeIconSpec(spec, GetActionColorKey(action, team, techId), "native")
    end

    if action == NS2PingsAction.weld then
        local spec = team == kAlienTeam and kActionIconSpecs.heal or kActionIconSpecs.weld
        return MakeIconSpec(spec, GetActionColorKey(action, team, techId), "native")
    end

    local colorKey = GetActionColorKey(action, team, techId)
    return {
        texture = PingLabels.GetIcon("push"),
        colorKey = colorKey,
        tintKey = colorKey,
    }

end

function PingLabels.GetPingIconColor(ping)

    local spec = ping and ping.iconSpec or (ping and PingLabels.GetPingIconSpec(ping)) or nil
    local tintKey = spec and (spec.tintKey or spec.colorKey) or "push"

    if tintKey == "native" then
        return Color(1, 1, 1, 1)
    elseif tintKey == "team" or tintKey == "marker" then
        return GetTeamColor(ping and ping.team)
    elseif tintKey == "pickup" then
        return PingLabels.GetColor("pickup")
    end

    if PingConfig and PingConfig.GetPingColor then
        return PingConfig.GetPingColor(tintKey)
    end

    return PingLabels.GetColor(tintKey)

end

function PingLabels.Get(key)
    if NS2PingsLocale then
        return NS2PingsLocale.Get(key)
    end
    return key or ""
end

function PingLabels.GetDescription(key)
    if NS2PingsLocale then
        return NS2PingsLocale.Get(tostring(key) .. "_desc")
    end
    return key or ""
end

function PingLabels.GetIcon(key)
    return PingLabels.icons[key]
end

-- Resolve label + chat color for a dynamic action. The target tech id lets a
-- pickup use the Help green for its chat text even when the action itself is
-- Defend or Pick up.
function PingLabels.GetActionVisual(action, teamType, targetTechId)

    local visual = NS2PingsGetActionVisual and NS2PingsGetActionVisual(action, teamType) or nil
    if not visual then
        return nil
    end

    local iconKey = visual.iconKey or "push"
    local iconPath = PingLabels.GetIcon(iconKey)
    if not iconPath then
        local fallbackKey = visual.fallbackIconKey or "push"
        iconKey = fallbackKey
        iconPath = PingLabels.GetIcon(fallbackKey)
        if not iconPath and fallbackKey ~= "push" then
            iconKey = "push"
            iconPath = PingLabels.GetIcon("push")
        end
    end

    local colorKey = visual.colorKey or "push"
    local pickupSpec = GetPickupIconSpec(targetTechId)

    if action == NS2PingsAction.defend then
        colorKey = "help"
    elseif pickupSpec and action == NS2PingsAction.pickup then
        colorKey = "help"
    elseif action == NS2PingsAction.build_resource_tower or action == NS2PingsAction.build_harvester then
        colorKey = "team"
    end

    return {
        labelKey = visual.labelKey,
        iconKey = iconKey,
        iconPath = iconPath,
        colorKey = colorKey,
    }

end

function PingLabels.GetColor(key, mode)
    local palette = PingLabels.colors
    local modeName = PingLabels.colorblindModeNames[mode or 0]
    if modeName and PingLabels.colorblindPalettes[modeName] then
        palette = PingLabels.colorblindPalettes[modeName]
    end

    local c = palette[key] or PingLabels.colors[key]
    if c then
        return Color(c[1], c[2], c[3], 1)
    end
    return Color(1, 1, 1, 1)
end

function PingLabels.GetSectorKey(sector)
    return PingLabels.sectorKeys[sector] or "marker"
end

-- Type key for a ping type. Type 0 is the center marker; the rest are sectors.
function PingLabels.GetTypeKey(pingType)
    if pingType == 0 then
        return "marker"
    end
    return PingLabels.GetSectorKey(pingType)
end
