-- NS2Pings -> PINGS category in the Mods tab.
--
-- Post-hook of lua/menu2/NavBar/Screens/Options/Mods/ModsMenuData.lua. At this
-- point gModsCategories contains the vanilla categories (manageMods first) and
-- the options menu has not been initialized yet.

Script.Load("lua/NS2Pings/PingConfigDefs.lua")

if not gModsCategories then
    return
end

for _, category in ipairs(gModsCategories) do
    if category.categoryName == "ns2pingsMods" then
        return
    end
end

local kWidgetClasses = {
    checkbox = OP_TT_Checkbox,
    slider = OP_TT_Number,
    dropdown = OP_TT_Choice,
    keybind = OP_TT_Keybind,
}

local function CreateEntry(definition)

    local widgetClass = kWidgetClasses[definition.widget]
    if not widgetClass then
        return nil
    end

    local params
    if definition.widget == "keybind" then
        params = {
            optionPath = definition.path,
            optionType = "string",
            default = definition.default,
            bindGroup = definition.bindGroup,
        }
    else
        params = {
            useResetButton = true,
            optionPath = definition.path,
            optionType = definition.type,
            default = definition.default,
        }
        if definition.widget == "slider" then
            params.minValue = definition.min
            params.maxValue = definition.max
            params.decimalPlaces = definition.decimals
        elseif definition.widget == "dropdown" then
            params.choices = definition.choices
        end
    end

    return {
        name = definition.key,
        class = widgetClass,
        params = params,
        properties = {
            { "Label", definition.label },
        },
    }

end

local entries = {}
for _, section in ipairs(PingConfigDefs.sections) do
    table.insert(entries,
    {
        name = "ns2pingsDivider_" .. tostring(#entries + 1),
        class = GUIMenuDividerWidget,
        properties =
        {
            { "Label", section.label },
        },
    })

    for _, definition in ipairs(section.entries) do
        local entry = CreateEntry(definition)
        if entry then
            table.insert(entries, entry)
        end
    end
end

local function SetOptionToDefault(definition)
    if definition.type == "bool" then
        Client.SetOptionBoolean(definition.path, definition.default)
    elseif definition.type == "float" then
        Client.SetOptionFloat(definition.path, definition.default)
    elseif definition.type == "int" then
        local setter = Client.SetOptionInteger or Client.SetOptionInt
        setter(definition.path, definition.default)
    elseif definition.type == "string" then
        Client.SetOptionString(definition.path, definition.default)
    end
end

local function ResetPingOptions()

    for _, definition in ipairs(PingConfigDefs.allEntries) do
        SetOptionToDefault(definition)
        local widget = GetOptionsMenu():GetOptionWidget(definition.key)
        if widget then
            widget:SetValue(definition.default)
        end
    end

    if Input_SyncInputOptions then
        Input_SyncInputOptions()
    end

end

table.insert(entries,
{
    name = "ns2pingsResetButton",
    class = GUIMenuButton,
    properties =
    {
        { "Label", PingLocale.Get("reset_options") },
    },
    postInit =
    {
        function(self)
            self:HookEvent(self, "OnPressed", ResetPingOptions)
        end,
    },
})

table.insert(gModsCategories,
{
    categoryName = "ns2pingsMods",
    entryConfig =
    {
        name = "ns2pingsModsEntry",
        class = GUIMenuCategoryDisplayBoxEntry,
        params =
        {
            label = PingLocale.Get("category_pings"),
        },
    },
    contentsConfig = ModsMenuUtils.CreateBasicModsMenuContents
    {
        layoutName = "ns2pingsModsOptions",
        contents = entries,
    },
})
