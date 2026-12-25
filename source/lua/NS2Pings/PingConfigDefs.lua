-- NS2Pings option definitions.
--
-- This file is loaded in both the main-menu VM (to build the PINGS category in
-- the Mods tab) and the game VM (to read the values). It must stay free of
-- game-only globals.
--
-- Labels are resolved through NS2PingsLocale at load time. Changing the game
-- language restarts the client, so the menu is rebuilt with the new labels.

Script.Load("lua/NS2Pings/PingLabels.lua")

if not NS2PingsLocale and Script and Script.Load then
    Script.Load("lua/NS2Pings/Localization/Localization.lua")
end

PingConfigDefs = PingConfigDefs or {}

PingConfigDefs.typeKeys = PingLabels.typeKeys
PingConfigDefs.typeByKey = PingLabels.typeByKey
PingConfigDefs.keyByType = PingLabels.keyByType

-- Dropdown choices. Stored value 0 = None, 1..8 = sectors, 9 = marker.
local typeChoices = {
    { value = 0, displayString = NS2PingsLocale.Get("choice_none") },
}
for typeNumber = 1, 8 do
    table.insert(typeChoices, {
        value = typeNumber,
        displayString = PingLabels.Get(PingLabels.keyByType[typeNumber]),
    })
end
table.insert(typeChoices, {
    value = 9,
    displayString = PingLabels.Get("marker"),
})

PingConfigDefs.typeChoices = typeChoices

local function MakeSlots()

    local slots = {}
    for i = 1, 8 do
        table.insert(slots, {
            key = "pings_wheelSlot" .. i,
            path = "NS2Pings/wheel_slot" .. i,
            type = "int",
            widget = "dropdown",
            default = i,
            choices = typeChoices,
            label = NS2PingsLocale.Get("wheel_slot", { number = i }),
        })
    end
    table.insert(slots, {
        key = "pings_wheelCenter",
        path = "NS2Pings/wheel_center",
        type = "int",
        widget = "dropdown",
        default = 9,
        choices = typeChoices,
        label = NS2PingsLocale.Get("wheel_center"),
    })
    return slots

end

local controls = {
    {
        key = "pings_openWheel",
        action = "OpenWheel",
        path = "input/NS2Pings_OpenWheel",
        type = "string",
        widget = "keybind",
        default = "MouseButton2",
        bindGroup = "ns2pings_ping",
        label = NS2PingsLocale.Get("opt_pings_openWheel"),
    },
    {
        key = "pings_mapCursor",
        action = "MapCursor",
        path = "input/NS2Pings_MapCursor",
        type = "string",
        widget = "keybind",
        default = "MouseButton2",
        bindGroup = "ns2pings_cursor",
        label = NS2PingsLocale.Get("opt_pings_mapCursor"),
    },
}

for typeNumber = 0, 8 do
    local key = PingLabels.keyByType[typeNumber]
    table.insert(controls, {
        key = "pings_quick_" .. key,
        action = "Quick_" .. key,
        path = "input/NS2Pings_Quick_" .. key,
        type = "string",
        widget = "keybind",
        default = "None",
        bindGroup = "ns2pings_ping",
        label = NS2PingsLocale.Get("quick_ping", { name = PingLabels.Get(key) }),
    })
end

table.insert(controls, {
    key = "pings_suppressVanillaPing",
    path = "NS2Pings/suppress_vanilla_ping",
    type = "bool",
    widget = "checkbox",
    default = true,
    label = NS2PingsLocale.Get("opt_pings_suppressVanillaPing"),
})

PingConfigDefs.sections = {
    {
        label = NS2PingsLocale.Get("section_general"),
        entries = {
            {
                key = "pings_pingDuration",
                path = "NS2Pings/ping_duration",
                type = "float",
                widget = "slider",
                default = 3,
                min = 1,
                max = 20,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_pingDuration"),
            },
            {
                key = "pings_chatMessages",
                path = "NS2Pings/chat_messages",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_chatMessages"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_accessibility"),
        entries = {
            {
                key = "pings_colorblindMode",
                path = "NS2Pings/colorblind_mode",
                type = "int",
                widget = "dropdown",
                default = 0,
                choices = {
                    { value = 0, displayString = NS2PingsLocale.Get("choice_default") },
                    { value = 1, displayString = NS2PingsLocale.Get("choice_protanopia") },
                    { value = 2, displayString = NS2PingsLocale.Get("choice_deuteranopia") },
                    { value = 3, displayString = NS2PingsLocale.Get("choice_tritanopia") },
                },
                label = NS2PingsLocale.Get("opt_pings_colorblindMode"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_world3d"),
        entries = {
            {
                key = "pings_worldShape",
                path = "NS2Pings/world_showShape",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldShape"),
            },
            {
                key = "pings_worldIcon",
                path = "NS2Pings/world_showIcon",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldIcon"),
            },
            {
                key = "pings_worldName",
                path = "NS2Pings/world_showName",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldName"),
            },
            {
                key = "pings_worldType",
                path = "NS2Pings/world_showType",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldType"),
            },
            {
                key = "pings_worldDistance",
                path = "NS2Pings/world_showDistance",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldDistance"),
            },
            {
                key = "pings_worldLocation",
                path = "NS2Pings/world_showLocation",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_worldLocation"),
            },
            {
                key = "pings_worldScale",
                path = "NS2Pings/world_scale",
                type = "float",
                widget = "slider",
                default = 1,
                min = 0.2,
                max = 2.0,
                decimals = 2,
                label = NS2PingsLocale.Get("opt_pings_worldScale"),
            },
            {
                key = "pings_worldOpacity",
                path = "NS2Pings/world_opacity",
                type = "float",
                widget = "slider",
                default = 100,
                min = 0,
                max = 100,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_worldOpacity"),
            },
            {
                key = "pings_worldHideOccluded",
                path = "NS2Pings/world_hide_occluded",
                type = "bool",
                widget = "checkbox",
                default = false,
                label = NS2PingsLocale.Get("opt_pings_worldHideOccluded"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_map2d"),
        entries = {
            {
                key = "pings_mapIcon",
                path = "NS2Pings/map_showIcon",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_mapIcon"),
            },
            {
                key = "pings_mapName",
                path = "NS2Pings/map_showName",
                type = "bool",
                widget = "checkbox",
                default = true,
                label = NS2PingsLocale.Get("opt_pings_mapName"),
            },
            {
                key = "pings_mapOpacity",
                path = "NS2Pings/map_opacity",
                type = "float",
                widget = "slider",
                default = 100,
                min = 0,
                max = 100,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_mapOpacity"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_wheel"),
        entries = {
            {
                key = "pings_detailedWheelSize",
                path = "NS2Pings/detailed_wheel_size",
                type = "float",
                widget = "slider",
                default = 1,
                min = 1,
                max = 3,
                decimals = 2,
                label = NS2PingsLocale.Get("opt_pings_detailedWheelSize"),
            },
            {
                key = "pings_simplifiedWheelSize",
                path = "NS2Pings/simplified_wheel_size",
                type = "float",
                widget = "slider",
                default = 1,
                min = 1,
                max = 3,
                decimals = 2,
                label = NS2PingsLocale.Get("opt_pings_simplifiedWheelSize"),
            },
            {
                key = "pings_wheelStyle",
                path = "NS2Pings/wheel_style",
                type = "int",
                widget = "dropdown",
                default = 0,
                choices = {
                    { value = 0, displayString = NS2PingsLocale.Get("choice_detailed") },
                    { value = 1, displayString = NS2PingsLocale.Get("choice_simplified") },
                },
                label = NS2PingsLocale.Get("opt_pings_wheelStyle"),
            },
            {
                key = "pings_wheelCursor",
                path = "NS2Pings/wheel_cursor",
                type = "bool",
                widget = "checkbox",
                default = false,
                label = NS2PingsLocale.Get("opt_pings_wheelCursor"),
            },
            {
                key = "pings_wheelOvershoot",
                path = "NS2Pings/wheel_overshoot",
                type = "float",
                widget = "slider",
                default = 90,
                min = 0,
                max = 300,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_wheelOvershoot"),
            },
            {
                key = "pings_wheelInverseOvershoot",
                path = "NS2Pings/inverse_overshoot",
                type = "float",
                widget = "slider",
                default = 0,
                min = 0,
                max = 200,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_wheelInverseOvershoot"),
            },
            {
                key = "pings_openDelay",
                path = "NS2Pings/open_delay",
                type = "float",
                widget = "slider",
                default = 0,
                min = 0,
                max = 2.0,
                decimals = 2,
                label = NS2PingsLocale.Get("opt_pings_openDelay"),
            },
            {
                key = "pings_wheelDebugZones",
                path = "NS2Pings/debug_wheel_zones",
                type = "bool",
                widget = "checkbox",
                default = false,
                label = NS2PingsLocale.Get("opt_pings_wheelDebugZones"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_wheel_contents"),
        entries = MakeSlots(),
    },
    {
        label = NS2PingsLocale.Get("section_audio"),
        entries = {
            {
                key = "pings_soundVolume",
                path = "NS2Pings/sound_volume",
                type = "float",
                widget = "slider",
                default = 100,
                min = 0,
                max = 100,
                decimals = 0,
                label = NS2PingsLocale.Get("opt_pings_soundVolume"),
            },
        },
    },
    {
        label = NS2PingsLocale.Get("section_controls"),
        entries = controls,
    },
}

PingConfigDefs.allEntries = {}
PingConfigDefs.optionByKey = {}
PingConfigDefs.keybindByAction = {}

for _, section in ipairs(PingConfigDefs.sections) do
    for _, entry in ipairs(section.entries) do
        table.insert(PingConfigDefs.allEntries, entry)
        PingConfigDefs.optionByKey[entry.key] = entry
        if entry.action then
            PingConfigDefs.keybindByAction[entry.action] = entry
        end
    end
end

-- Convert a stored wheel slot value to a ping type. 0 = empty, 9 = marker.
function PingConfigDefs.SlotValueToType(value)
    if value == nil or value == 0 then
        return nil
    end
    if value == 9 then
        return 0
    end
    return value
end
