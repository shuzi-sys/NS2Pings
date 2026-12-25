-- One-shot suppression for the game's official ping paths.
--
-- The plugin sets a token when it handles a key that is also bound to
-- PingLocation. It then returns false so other actions on that key keep
-- working. Two post-hooks consume the same token for the same input event:
--
--   * GUIRequestMenu suppresses the on-foot VoiceOver ping (kVoiceId.Ping).
--   * Commander_Ping suppresses the commander ping (CommanderPing).
--
-- The token stays valid for one input event, so both consumers can check it,
-- but it expires quickly and never suppresses a later, separate press.

NS2PingsVanillaPing = NS2PingsVanillaPing or {}

local kTokenLifetime = 0.25
local kEventWindow = 0.05

function NS2PingsVanillaPing.SuppressNext(key, down)
    local state = NS2PingsVanillaPing
    state.pendingKey = key
    state.pendingDown = down
    state.pendingTime = Shared.GetTime()
    state.firstMatchTime = nil
end

function NS2PingsVanillaPing.Clear()
    local state = NS2PingsVanillaPing
    state.pendingKey = nil
    state.pendingDown = nil
    state.pendingTime = nil
    state.firstMatchTime = nil
end

function NS2PingsVanillaPing.ShouldSuppress(key, down)

    local state = NS2PingsVanillaPing
    if state.pendingKey == nil then
        return false
    end

    local now = Shared.GetTime()

    if now - (state.pendingTime or 0) > kTokenLifetime then
        state:Clear()
        return false
    end

    if state.pendingKey ~= key or state.pendingDown ~= down then
        return false
    end

    if state.firstMatchTime == nil then
        state.firstMatchTime = now
    elseif now - state.firstMatchTime > kEventWindow then
        state:Clear()
        return false
    end

    return true

end
