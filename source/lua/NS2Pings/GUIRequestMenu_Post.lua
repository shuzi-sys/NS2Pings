-- Post-hook of lua/GUIRequestMenu.lua.
--
-- On foot, the vanilla request menu maps the PingLocation binding to
-- kVoiceId.Ping and sends a VoiceMessage. The server turns that into
-- PingInViewDirection -> SetCommanderPing, which is the official "mark
-- position" ping.
--
-- When the plugin has claimed the same key, hide only PingLocation from the
-- binding lookup used by this call. Other voice requests and other actions on
-- that key still resolve normally. Because the vanilla method no longer finds
-- a voice request, it also stops consuming the key event, so InputHandler
-- keeps the physical key state and the ping wheel stays open while held.

Script.Load("lua/NS2Pings/NS2PingsVanillaPing.lua")

if not NS2PingsGUIRequestMenuWrapped and GUIRequestMenu then

    NS2PingsGUIRequestMenuWrapped = true

    local oldSendKeyEvent = GUIRequestMenu.SendKeyEvent

    function GUIRequestMenu:SendKeyEvent(key, down, amount)

        local baseGetIsBinding = GetIsBinding
        local suppress = oldSendKeyEvent
            and NS2PingsVanillaPing
            and NS2PingsVanillaPing.ShouldSuppress(key, down)
            and baseGetIsBinding
            and baseGetIsBinding(key, "PingLocation")

        if not suppress then
            return oldSendKeyEvent(self, key, down, amount)
        end

        if NS2PINGS_DEBUG then
            Print("[NS2PINGS] VANILLA_PING suppress path=request_menu key="
                .. tostring(key) .. " down=" .. tostring(down))
        end

        -- Shadow the binding lookup only for this event and only for
        -- PingLocation. Everything else the request menu does is untouched.
        GetIsBinding = function(bindingKey, optionKey)
            if bindingKey == key and optionKey == "PingLocation" then
                return false
            end
            return baseGetIsBinding(bindingKey, optionKey)
        end

        local ok, result = pcall(oldSendKeyEvent, self, key, down, amount)
        GetIsBinding = baseGetIsBinding

        if not ok then
            error(result)
        end

        return result

    end

end
