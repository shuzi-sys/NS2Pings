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

local function CreateCheckboxEntry(definition)
    return
    {
        name = definition.key,
        class = OP_TT_Checkbox,
        params =
        {
            useResetButton = true,
            optionPath = definition.path,
            optionType = "bool",
            default = definition.default,
        },
        properties =
        {
            { "Label", definition.label },
        },
    }
end

local function CreateSliderEntry(definition)
    return
    {
        name = definition.key,
        class = OP_TT_Number,
        params =
        {
            useResetButton = true,
            optionPath = definition.path,
            optionType = definition.type,
            default = definition.default,
            minValue = definition.min,
            maxValue = definition.max,
            decimalPlaces = definition.decimals,
        },
        properties =
        {
            { "Label", definition.label },
        },
    }
end

local function CreateDropdownEntry(definition)
    return
    {
        name = definition.key,
        class = OP_TT_Choice,
        params =
        {
            useResetButton = true,
            optionPath = definition.path,
            optionType = definition.type,
            default = definition.default,
            choices = definition.choices,
        },
        properties =
        {
            { "Label", definition.label },
        },
    }
end

local function CreateKeybindEntry(definition)
    return
    {
        name = definition.key,
        class = OP_TT_Keybind,
        params =
        {
            optionPath = definition.path,
            optionType = "string",
            default = definition.default,
            bindGroup = definition.bindGroup,
        },
        properties =
        {
            { "Label", definition.label },
        },
    }
end

local function CreateEntry(definition)
    if definition.widget == "checkbox" then
        return CreateCheckboxEntry(definition)
    elseif definition.widget == "slider" then
        return CreateSliderEntry(definition)
    elseif definition.widget == "dropdown" then
        return CreateDropdownEntry(definition)
    elseif definition.widget == "keybind" then
        return CreateKeybindEntry(definition)
    end
    return nil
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
        { "Label", NS2PingsLocale.Get("reset_options") },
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
            label = NS2PingsLocale.Get("category_pings"),
        },
    },
    contentsConfig = ModsMenuUtils.CreateBasicModsMenuContents
    {
        layoutName = "ns2pingsModsOptions",
        contents = entries,
    },
})
