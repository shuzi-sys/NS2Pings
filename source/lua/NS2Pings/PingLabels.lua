-- NS2Pings ping labels, indexed by key with English fallback values.

PingLabels = PingLabels or {}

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

PingLabels.labels = {
    caution = "Caution",
    push = "Push",
    on_my_way = "On my way",
    lets_fight = "Let's fight",
    help = "Help",
    scan_vision = "Scan / need vision",
    enemy_missing = "Enemy missing",
    spotted = "We've been spotted",
    marker = "Marker",
    no_target = "No target",
    distance_units = "%d units",
    help_hold_release = "Hold and release on desired ping",
    help_click_cancel = "Press click to cancel",
}

PingLabels.descriptions = {
    caution = "Leaves a caution mark, use on ally to ask to leave",
    push = "Indicates pushing desire",
    on_my_way = "Indicates current course",
    lets_fight = "Indicates fight intention in desired zone",
    help = "Asks for allies help",
    scan_vision = "Asks for vision in desired zone",
    enemy_missing = "Indicates an enemy disappeared at mark",
    -- UNVERIFIED: the task did not supply a spotted description; this
    -- provisional text reuses the existing label and should be replaced.
    spotted = "We've been spotted",
    marker = "Leaves a blank marker",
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
}

PingLabels.icons = {
    caution = "ui/ping_icon_caution.dds",
    push = "ui/ping_icon_push.dds",
    on_my_way = "ui/ping_icon_on_my_way.dds",
    lets_fight = "ui/ping_icon_lets_fight.dds",
    help = "ui/ping_icon_help.dds",
    scan_vision = "ui/ping_icon_scan.dds",
    enemy_missing = "ui/ping_icon_enemy_missing.dds",
    spotted = "ui/ping_icon_spotted.dds",
}

function PingLabels.Get(key)
    return PingLabels.labels[key] or key or ""
end

function PingLabels.GetDescription(key)
    return PingLabels.descriptions[key] or key or ""
end

function PingLabels.GetIcon(key)
    return PingLabels.icons[key]
end

function PingLabels.GetColor(key)
    local c = PingLabels.colors[key]
    if c then
        return Color(c[1], c[2], c[3], 1)
    end
    return Color(1, 1, 1, 1)
end

function PingLabels.GetSectorKey(sector)
    return PingLabels.sectorKeys[sector] or "marker"
end

function PingLabels.GetTypeKey(pingType)
    if pingType == 0 then
        return "marker"
    end
    return PingLabels.GetSectorKey(pingType)
end
