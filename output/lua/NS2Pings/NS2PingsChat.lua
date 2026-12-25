-- Client-side chat printer for received pings.
--
-- GUIChat:AddMessage is the vanilla display path for a colored chat line. It
-- takes the player-name color as a packed integer and a single message color.
-- To show the ping text in the ping color while keeping the health/location
-- suffix white, chat templates contain a "|" separator: the text before it is
-- the colored core and the text after it is the white suffix. The suffix is a
-- separate text item attached to the vanilla chat line so it can keep its own
-- color and fade with the line.

Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingChatStrings.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")

NS2PingsChat = NS2PingsChat or {}

local kMessageColorDarken = 0.8
local kDefaultAction = NS2PingsAction and NS2PingsAction.default or 0
local kWhiteColor = Color(1, 1, 1, 1)

local function GetPingColor(key)
    if PingConfig and PingConfig.GetPingColor then
        return PingConfig.GetPingColor(key)
    end
    return Color(1, 1, 1, 1)
end

local function GetMessageColor(ping)

    local action = ping.action or kDefaultAction
    if action ~= kDefaultAction then
        local visual = PingLabels.GetActionVisual(action, ping.team, ping.targetTechId)
        local colorKey = visual and visual.colorKey or "push"
        if colorKey == "team" then
            return ColorIntToColor(GetColorForTeamNumber(ping.team))
        end
        return GetPingColor(colorKey)
    end

    local typeKey = PingLabels.GetTypeKey(ping.pingType)
    if typeKey == "marker" then
        return ColorIntToColor(GetColorForTeamNumber(ping.team))
    end

    return GetPingColor(typeKey)

end

local function SplitChatText(text)

    local core, suffix = string.match(text, "^(.-)|(.*)$")
    if core then
        return core, suffix
    end
    return text, ""

end

local function GetBaseChatText(ping, locationName)
    local typeKey = PingLabels.GetTypeKey(ping.pingType)
    return PingChatStrings.Format("ping_" .. typeKey, locationName)
end

function NS2PingsChat.BuildMessage(ping)

    local locationName = ping.locationName or PingChatStrings.Get("unknown_location")
    local playerName = ping.sourceName or PingChatStrings.Get("unknown_player")
    local action = ping.action or kDefaultAction
    local text = nil

    if action == kDefaultAction then

        text = GetBaseChatText(ping, locationName)

    else

        local visual = PingLabels.GetActionVisual(action, ping.team, ping.targetTechId)
        local actionKey = visual and visual.labelKey or nil

        if not actionKey then
            text = GetBaseChatText(ping, locationName)
        else
            local targetName = ping.targetName
            if not targetName or targetName == "" then
                targetName = NS2PingsLocale.Get("target_unknown")
            end

            local chatKey = nil
            if action == NS2PingsAction.build then
                chatKey = "chat_" .. actionKey
            elseif ping.showHealth then
                chatKey = "chat_" .. actionKey .. "_health"
            else
                chatKey = "chat_" .. actionKey
            end

            text = NS2PingsLocale.Get(chatKey, {
                target = targetName,
                health = ping.healthPercent or 0,
                build = ping.buildPercent or 0,
                location = locationName,
            })
        end

    end

    local core, suffix = SplitChatText(text)
    return playerName, core, suffix

end

local function GetScaleX(item)
    local scale = item.GetScale and item:GetScale() or nil
    return scale and scale.x or 1
end

local function GetTextWidth(item, text)
    if not item or not item.GetTextWidth then
        return 0
    end
    return item:GetTextWidth(text or "") * GetScaleX(item)
end

local function HideSuffix(message)
    if message and message.ns2pingsSuffixItem then
        message.ns2pingsSuffixItem:SetIsVisible(false)
    end
    if message then
        message.ns2pingsSuffixWhite = false
    end
end

local function GetSuffixItem(message, textItem, background)

    local suffix = message.ns2pingsSuffixItem
    if suffix then
        return suffix
    end

    suffix = GUIManager:CreateTextItem()
    suffix:SetFontName(Fonts.kAgencyFB_Small)
    suffix:SetScale(textItem:GetScale())
    if GUIMakeFontScale then
        GUIMakeFontScale(suffix)
    end
    suffix:SetAnchor(GUIItem.Left, GUIItem.Center)
    suffix:SetTextAlignmentX(GUIItem.Align_Min)
    suffix:SetTextAlignmentY(GUIItem.Align_Center)
    suffix:SetDropShadowEnabled(true)
    background:AddChild(suffix)

    message.ns2pingsSuffixItem = suffix
    return suffix

end

-- Put the white suffix after the last line of the colored text. The suffix is
-- a separate text item so it can stay white and fade with the message.
function NS2PingsChat.AppendSuffix(chat, suffixText)

    if not suffixText or suffixText == "" then
        return
    end

    local messages = chat and chat.messages
    if not messages or #messages == 0 then
        return
    end

    local message = messages[#messages]
    local textItem = message and message.Message
    local secondItem = message and message.Message2
    local background = message and message.Background
    if not textItem or not secondItem or not background then
        return
    end

    local suffixItem = GetSuffixItem(message, textItem, background)
    local anchor = textItem
    local anchorText = textItem.GetText and textItem:GetText() or ""
    local secondText = secondItem.GetText and secondItem:GetText() or ""
    if secondText ~= "" then
        anchor = secondItem
        anchorText = secondText
    end

    local buffer = GUIScale and GUIScale(4) or 4
    local anchorPosition = anchor.GetPosition and anchor:GetPosition() or Vector(0, 0, 0)
    local anchorWidth = GetTextWidth(anchor, anchorText)
    local suffixWidth = GetTextWidth(suffixItem, suffixText)
    local suffixX = anchorPosition.x + anchorWidth
    local backgroundSize = background:GetSize()

    suffixItem:SetText(suffixText)
    suffixItem:SetColor(kWhiteColor)
    suffixItem:SetPosition(Vector(suffixX, anchorPosition.y, 0))
    suffixItem:SetIsVisible(true)

    background:SetSize(Vector(math.max(backgroundSize.x, suffixX + suffixWidth + buffer), backgroundSize.y, 0))
    message.ns2pingsSuffixWhite = true

end

-- The vanilla GUIChat fade changes the Message color. Keep the white suffix
-- color in sync with the same alpha.
function NS2PingsChat.UpdateMessageColors(chat)

    local messages = chat and chat.messages
    if not messages then
        return
    end

    for _, message in ipairs(messages) do
        local suffix = message.ns2pingsSuffixItem
        if message.ns2pingsSuffixWhite and suffix and message.Message then
            local alpha = 1
            if message.Message.GetColor then
                alpha = message.Message:GetColor().a or 1
            end
            suffix:SetColor(Color(1, 1, 1, alpha))
            suffix:SetIsVisible(true)
        end
    end

end

local function EnsureChatHooks(chat)

    if not chat or chat.ns2pingsHooksWrapped then
        return
    end

    local oldUpdate = chat.Update
    local oldAddMessage = chat.AddMessage
    if not oldUpdate or not oldAddMessage then
        return
    end

    chat.ns2pingsHooksWrapped = true

    function chat:Update(deltaTime)
        oldUpdate(self, deltaTime)
        NS2PingsChat.UpdateMessageColors(self)
    end

    function chat:AddMessage(...)
        -- Clear a suffix left over from the chat line that is about to be
        -- reused. Other messages keep their suffixes visible.
        if self.reuseMessages and self.reuseMessages[1] then
            HideSuffix(self.reuseMessages[1])
        end
        return oldAddMessage(self, ...)
    end

end

function NS2PingsChat.Print(ping)

    if not ping or ping.chatPrinted or not PingConfig.GetChatMessages() then
        return false
    end

    local chat = ClientUI and ClientUI.GetScript and ClientUI.GetScript("GUIChat") or nil
    if not chat or not chat.AddMessage then
        return false
    end

    local playerName, coreText, suffixText = NS2PingsChat.BuildMessage(ping)
    local playerColor = GetColorForTeamNumber(ping.team)
    local base = GetMessageColor(ping)
    local messageColor = Color(base.r * kMessageColorDarken, base.g * kMessageColorDarken, base.b * kMessageColorDarken,
        base.a or 1)

    local separator = NS2PingsLocale and NS2PingsLocale.Get("chat_player_separator") or ":"
    ping.chatPrinted = true

    EnsureChatHooks(chat)
    chat:AddMessage(playerColor, playerName .. separator, messageColor, coreText, false, false)
    NS2PingsChat.AppendSuffix(chat, suffixText)
    return true

end
