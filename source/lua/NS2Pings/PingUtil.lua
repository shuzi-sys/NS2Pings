-- NS2Pings shared client helpers: debug logging, formatting, text metrics
-- and texture existence checks. Loaded by the client UI/config modules.

PingUtil = PingUtil or {}

PingUtil.iconStatus = PingUtil.iconStatus or {}

function PingUtil.IsDebugEnabled()
    return NS2PINGS_DEBUG ~= false
end

function PingUtil.DebugPrint(message)
    if NS2PINGS_DEBUG ~= false then
        Print(message)
    end
end

function PingUtil.FormatTime()
    return string.format("%.3f", Shared.GetTime())
end

function PingUtil.FormatVector(v)
    return string.format("%.1f,%.1f,%.1f", v.x, v.y, v.z)
end

function PingUtil.GetScaledTextHeight(textItem, text)
    if not textItem or not text or text == "" then
        return 0
    end
    local height = textItem:GetTextHeight(text)
    if not height then
        return 0
    end
    return height * textItem:GetScale().y
end

function PingUtil.GetScaledTextWidth(textItem, text)
    if not textItem or not text or text == "" then
        return 0
    end
    local width = textItem:GetTextWidth(text)
    if not width then
        return 0
    end
    return width * textItem:GetScale().x
end

function PingUtil.GetPlayerClassLabel(player)

    if not player then
        return "nil"
    end

    if player:isa("Commander") then
        return "Commander"
    end
    if player:isa("Spectator") then
        return "Spectator"
    end
    if player:isa("ReadyRoomPlayer") then
        return "ReadyRoomPlayer"
    end
    if player:isa("Exo") then
        return "Exo"
    end
    if player:isa("Marine") then
        return "Marine"
    end
    if player:isa("Alien") then
        return "Alien"
    end

    return "Other"

end

function PingUtil.CheckIcon(textureName)

    if not textureName then
        return false
    end

    local status = PingUtil.iconStatus
    if status[textureName] ~= nil then
        return status[textureName]
    end

    local manager = GetGUIManager()
    if not manager then
        status[textureName] = false
        return false
    end

    local item = manager:CreateGraphicItem()
    item:SetTexture(textureName)
    local ok = item:GetTextureWidth() > 0 and item:GetTextureHeight() > 0
    GUI.DestroyItem(item)

    status[textureName] = ok
    if not ok then
        Print("[NS2PINGS] PING_ICON missing name=" .. tostring(textureName))
    end
    return ok

end
