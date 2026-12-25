-- NS2Pings chat strings.
--
-- Keeps the original PingChatStrings.Get/Format API used by the chat printer
-- and the scoreboard menu, but resolves every string through the shared
-- localization module.

Script.Load("lua/NS2Pings/Localization/Localization.lua")

PingChatStrings = PingChatStrings or {}

local kKeyMap =
{
    ping_marker = "chat_ping_marker",
    ping_caution = "chat_ping_caution",
    ping_push = "chat_ping_push",
    ping_on_my_way = "chat_ping_on_my_way",
    ping_lets_fight = "chat_ping_lets_fight",
    ping_help = "chat_ping_help",
    ping_scan_vision = "chat_ping_scan_vision",
    ping_enemy_missing = "chat_ping_enemy_missing",
    ping_spotted = "chat_ping_spotted",
    unknown_player = "chat_unknown_player",
    unknown_location = "chat_unknown_location",
    mute_pings = "scoreboard_mute_pings",
    unmute_pings = "scoreboard_unmute_pings",
}

function PingChatStrings.Get(key)
    local mapped = kKeyMap[key] or key
    return NS2PingsLocale.Get(mapped)
end

function PingChatStrings.Format(key, ...)
    local mapped = kKeyMap[key] or key
    if select("#", ...) == 0 then
        return NS2PingsLocale.Get(mapped)
    end
    -- The only current caller passes the location name. Keep the width
    -- parameter name explicit so translations can reorder it.
    return NS2PingsLocale.Get(mapped, { location = ... })
end
