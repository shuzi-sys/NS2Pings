-- NS2Pings game-side configuration access.
--
-- Values are stored in the client config by the Mods -> PINGS menu. This
-- module is intentionally defensive: if the option API is unavailable (tests,
-- early load, menu VM), it falls back to the defaults in PingConfigDefs.

Script.Load("lua/NS2Pings/PingConfigDefs.lua")

PingConfig = PingConfig or {}

local function GetOptionValue(definition)

    if not definition then
        return nil
    end

    if not Client then
        return definition.default
    end

    if definition.type == "bool" then
        if Client.GetOptionBoolean then
            return Client.GetOptionBoolean(definition.path, definition.default)
        end
    elseif definition.type == "float" then
        if Client.GetOptionFloat then
            return Client.GetOptionFloat(definition.path, definition.default)
        end
    elseif definition.type == "int" then
        local getter = Client.GetOptionInteger or Client.GetOptionInt
        if getter then
            return getter(definition.path, definition.default)
        end
    elseif definition.type == "string" then
        if Client.GetOptionString then
            return Client.GetOptionString(definition.path, definition.default)
        end
    end

    return definition.default

end

function PingConfig.Get(key)
    return GetOptionValue(PingConfigDefs.optionByKey[key])
end

function PingConfig.GetBool(key)
    return PingConfig.Get(key) == true
end

function PingConfig.GetFloat(key)
    local value = PingConfig.Get(key)
    return tonumber(value) or 0
end

function PingConfig.GetInt(key)
    local value = PingConfig.Get(key)
    return math.floor(tonumber(value) or 0)
end

function PingConfig.GetString(key)
    local value = PingConfig.Get(key)
    return value ~= nil and tostring(value) or ""
end

function PingConfig.GetDetailedWheelSize()
    return PingConfig.GetFloat("pings_detailedWheelSize")
end

function PingConfig.GetSimplifiedWheelSize()
    return PingConfig.GetFloat("pings_simplifiedWheelSize")
end

function PingConfig.IsSimpleWheel()
    return PingConfig.GetInt("pings_wheelStyle") == 1
end

function PingConfig.GetWheelOvershootPercent()
    return PingConfig.GetFloat("pings_wheelOvershoot")
end

function PingConfig.GetSelectionOuterScale()
    local percent = math.max(0, math.min(300, PingConfig.GetWheelOvershootPercent()))
    return 1 + percent / 100
end

function PingConfig.GetWheelInverseOvershootPercent()
    return math.max(0, math.min(200, PingConfig.GetFloat("pings_wheelInverseOvershoot")))
end

function PingConfig.GetOpenWheelDelay()
    return math.max(0, math.min(2, PingConfig.GetFloat("pings_openDelay")))
end

function PingConfig.GetWheelDebugZones()
    return PingConfig.GetBool("pings_wheelDebugZones")
end

function PingConfig.GetWheelCursorMode()
    return PingConfig.GetBool("pings_wheelCursor")
end

function PingConfig.GetPingDuration()
    return math.max(1, math.min(20, PingConfig.GetFloat("pings_pingDuration")))
end

function PingConfig.GetColorblindMode()
    local mode = PingConfig.GetInt("pings_colorblindMode")
    return math.max(0, math.min(3, mode))
end

function PingConfig.GetPingColor(key)
    if PingLabels and PingLabels.GetColor then
        return PingLabels.GetColor(key, PingConfig.GetColorblindMode())
    end
    return Color(1, 1, 1, 1)
end

function PingConfig.GetWorldHideOccluded()
    return PingConfig.GetBool("pings_worldHideOccluded")
end

function PingConfig.GetChatMessages()
    return PingConfig.GetBool("pings_chatMessages")
end

function PingConfig.GetWorldPingScale()
    return math.max(0.2, math.min(2.0, PingConfig.GetFloat("pings_worldScale")))
end

function PingConfig.GetWorldPingOpacity()
    return math.max(0, math.min(1, PingConfig.GetFloat("pings_worldOpacity") / 100))
end

function PingConfig.GetMapPingOpacity()
    return math.max(0, math.min(1, PingConfig.GetFloat("pings_mapOpacity") / 100))
end

function PingConfig.GetSoundVolume()
    return math.max(0, PingConfig.GetFloat("pings_soundVolume") / 100)
end

function PingConfig.GetWorldShowShape()
    return PingConfig.GetBool("pings_worldShape")
end

function PingConfig.GetWorldShowIcon()
    return PingConfig.GetBool("pings_worldIcon")
end

function PingConfig.GetWorldShowName()
    return PingConfig.GetBool("pings_worldName")
end

function PingConfig.GetWorldShowType()
    return PingConfig.GetBool("pings_worldType")
end

function PingConfig.GetWorldShowDistance()
    return PingConfig.GetBool("pings_worldDistance")
end

function PingConfig.GetWorldShowLocation()
    return PingConfig.GetBool("pings_worldLocation")
end

function PingConfig.GetMapShowIcon()
    return PingConfig.GetBool("pings_mapIcon")
end

function PingConfig.GetMapShowName()
    return PingConfig.GetBool("pings_mapName")
end

function PingConfig.GetSuppressVanillaPing()
    return PingConfig.GetBool("pings_suppressVanillaPing")
end

function PingConfig.GetWheelSlotValue(slot)
    return PingConfig.GetInt("pings_wheelSlot" .. tostring(slot))
end

function PingConfig.GetWheelCenterValue()
    return PingConfig.GetInt("pings_wheelCenter")
end

function PingConfig.GetWheelSlotType(slot)
    return PingConfigDefs.SlotValueToType(PingConfig.GetWheelSlotValue(slot))
end

function PingConfig.GetWheelCenterType()
    return PingConfigDefs.SlotValueToType(PingConfig.GetWheelCenterValue())
end

function PingConfig.GetWheelSlotKey(slot)
    local pingType = PingConfig.GetWheelSlotType(slot)
    if pingType == nil then
        return nil
    end
    return PingConfigDefs.keyByType[pingType]
end

function PingConfig.GetWheelCenterKey()
    local pingType = PingConfig.GetWheelCenterType()
    if pingType == nil then
        return nil
    end
    return PingConfigDefs.keyByType[pingType]
end

function PingConfig.GetKeyName(action)
    local definition = PingConfigDefs.keybindByAction[action]
    if not definition then
        return nil
    end
    local value = GetOptionValue(definition)
    if value == nil or value == "" or value == "None" then
        return nil
    end
    return tostring(value)
end

function PingConfig.GetKey(action)
    local name = PingConfig.GetKeyName(action)
    if not name or not InputKey then
        return nil
    end
    return InputKey[name]
end

function PingConfig.GetPrettyKeyName(action)
    local name = PingConfig.GetKeyName(action)
    if not name then
        return nil
    end
    if not NS2PingsLocale then
        return name
    end
    local key = "key_" .. name
    local text = NS2PingsLocale.Get(key)
    if text == key then
        return name
    end
    return text
end

function PingConfig.GetMapFooterText()
    local pretty = PingConfig.GetPrettyKeyName("MapCursor")
    if not pretty then
        return NS2PingsLocale.Get("map_footer_unbound")
    end
    return NS2PingsLocale.Get("map_footer_bound", { key = pretty })
end

function PingConfig.GetQuickPingKeyName(pingType)
    local key = PingConfigDefs.keyByType[pingType]
    if not key then
        return nil
    end
    return PingConfig.GetKeyName("Quick_" .. key)
end

function PingConfig.GetQuickPingKey(pingType)
    local key = PingConfigDefs.keyByType[pingType]
    if not key then
        return nil
    end
    return PingConfig.GetKey("Quick_" .. key)
end

function PingConfig.GetQuickPingTypeForKey(key)
    if key == nil then
        return nil
    end
    for pingType = 0, 8 do
        if PingConfig.GetQuickPingKey(pingType) == key then
            return pingType
        end
    end
    return nil
end
