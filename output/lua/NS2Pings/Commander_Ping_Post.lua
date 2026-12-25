-- Post-hook of lua/Commander_Ping.lua.
--
-- Suppresses only the official CommanderPing when the plugin has claimed the
-- same key event. Returning false lets Commander:SendKeyEvent continue with
-- its other bindings and fall through to Player.SendKeyEvent.

Script.Load("lua/NS2Pings/PingVanillaPing.lua")

if not PING_COMMANDER_PING_POST_INSTALLED then

    PING_COMMANDER_PING_POST_INSTALLED = true

    local oldCheck = CheckKeyEventForCommanderPing

    function CheckKeyEventForCommanderPing(key, down)

        if PingVanillaPing
            and PingVanillaPing.ShouldSuppress(key, down) then
            -- Preserve the vanilla side effect: any mouse button disarms the
            -- "ping button" mode.
            if down and SetCommanderPingEnabled then
                SetCommanderPingEnabled(false)
            end
            return false
        end

        return oldCheck(key, down)

    end

end
