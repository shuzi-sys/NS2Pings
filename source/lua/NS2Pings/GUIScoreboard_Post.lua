-- Post-hook of lua/GUIScoreboard.lua.
--
-- Adds a local "Mute pings" button to the existing player hover menu. It is
-- added after vanilla has built the menu, so it coexists with the vanilla
-- profile/mute buttons and with other mods that use the same extension point.

Script.Load("lua/NS2Pings/NS2PingsMute.lua")
Script.Load("lua/NS2Pings/PingChatStrings.lua")

if not GUIScoreboard then
    Print("[NS2PINGS] ERROR: GUIScoreboard is not available")
    return
end

if GUIScoreboard._ns2pingsMuteHookInstalled then
    return
end

local oldSendKeyEvent = GUIScoreboard.SendKeyEvent
if not oldSendKeyEvent then
    Print("[NS2PINGS] ERROR: GUIScoreboard.SendKeyEvent is missing")
    return
end

GUIScoreboard._ns2pingsMuteHookInstalled = true

local function GetMenuColors(menu)

    local bgColor = Color(0.5, 0.5, 0.5, 0.5)
    local bgHighlightColor = Color(1, 1, 1, 0.5)

    if menu and menu.links then
        for i = #menu.links, 1, -1 do
            local entry = menu.links[i]
            if entry and not entry.isSeparator and entry.bgColor and entry.bgHighlightColor then
                bgColor = entry.bgColor
                bgHighlightColor = entry.bgHighlightColor
                break
            end
        end
    end

    return bgColor, bgHighlightColor

end

local function AddMutePingsOption(scoreboard)

    local menu = scoreboard.hoverMenu
    if not menu or not menu.background or not menu.background:GetIsVisible() then
        return
    end

    local clientIndex = scoreboard.hoverPlayerClientIndex
    if not clientIndex or clientIndex == 0 then
        return
    end

    -- The local player keeps the vanilla menu only; pinging yourself is not a
    -- real use case and the testing hook is no longer needed.
    if Client and Client.GetLocalClientIndex
        and clientIndex == Client.GetLocalClientIndex() then
        return
    end

    local steamId = GetSteamIdForClientIndex and GetSteamIdForClientIndex(clientIndex) or nil
    local entityId = Scoreboard_GetPlayerData
        and Scoreboard_GetPlayerData(clientIndex, "EntityId")
        or nil

    local separatorIndex
    if menu.links then
        for index, entry in ipairs(menu.links) do
            if entry.isSeparator and entry.name == "muteOptions" then
                separatorIndex = index
                break
            end
        end
    end

    local muted = NS2PingsMute.IsMutedForPlayer(clientIndex, steamId)
    local label = PingChatStrings.Get(muted and "unmute_pings" or "mute_pings")
    local bgColor, bgHighlightColor = GetMenuColors(menu)

    local callback = function()
        local newMuted = not NS2PingsMute.IsMutedForPlayer(clientIndex, steamId)
        NS2PingsMute.SetMuted(clientIndex, steamId, entityId, newMuted)
        Print("[NS2PINGS] MUTE_PINGS client=" .. tostring(clientIndex)
            .. " steam=" .. tostring(steamId)
            .. " entity=" .. tostring(entityId)
            .. " muted=" .. tostring(newMuted))
    end

    menu:AddButton(label, bgColor, bgHighlightColor, Color(1, 1, 1, 1), callback, separatorIndex)
    menu:Show()

end

function GUIScoreboard:SendKeyEvent(key, down, amount)

    local menuWasVisible = self.hoverMenu
        and self.hoverMenu.background
        and self.hoverMenu.background:GetIsVisible()

    local result = oldSendKeyEvent(self, key, down, amount)

    if key == InputKey.MouseButton0 and down and not menuWasVisible then
        AddMutePingsOption(self)
    end

    return result

end

Print("[NS2PINGS] GUIScoreboard mute-pings post hook installed")
