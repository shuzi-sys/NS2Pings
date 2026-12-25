-- NS2Pings localization core.
--
-- Language files register their dictionary with NS2PingsLocale.Register and are
-- loaded with Script.Load. Only English and the active client locale are loaded.
--
-- The module never returns nil and never raises from Get/GetFor. Missing keys
-- fall back to English and then to the key itself; each missing key is logged
-- once per session.

NS2PingsLocale = NS2PingsLocale or {}

local kTag = "[NS2PINGS]"
local kDefaultNamespace = "NS2Pings"
local kFallbackCode = "enUS"

NS2PingsLocale.dictionaries = NS2PingsLocale.dictionaries or {}
NS2PingsLocale.missingLogged = NS2PingsLocale.missingLogged or {}
NS2PingsLocale.activeCode = NS2PingsLocale.activeCode or nil
NS2PingsLocale.defaultNamespace = NS2PingsLocale.defaultNamespace or kDefaultNamespace
NS2PingsLocale.fallbackCode = NS2PingsLocale.fallbackCode or kFallbackCode

-- FourCC and two-letter aliases. The game uses FourCC codes; Nicknames already
-- uses the first two letters, so both are accepted.
local kAliases = {
    en = "enUS", enGB = "enUS", enUS = "enUS",
    bg = "bgBG", bgBG = "bgBG",
    hr = "hrHR", hrHR = "hrHR",
    zh = "zhCN", zhCN = "zhCN", zhTW = "enUS",
    cs = "csCS", csCS = "csCS",
    da = "daDK", daDK = "daDK",
    nl = "nlNL", nlNL = "nlNL",
    fi = "fiFI", fiFI = "fiFI",
    fr = "frFR", frFR = "frFR",
    de = "deDE", deDE = "deDE",
    it = "itIT", itIT = "itIT",
    ja = "jaJA", jaJA = "jaJA", jaJP = "jaJA",
    ko = "koKR", koKR = "koKR", koKO = "koKR",
    no = "noNO", noNO = "noNO",
    pl = "plPL", plPL = "plPL",
    pt = "ptBR", ptBR = "ptBR", ptPT = "ptBR",
    ro = "roRO", roRO = "roRO",
    ru = "ruRU", ruRU = "ruRU",
    sr = "rsRS", rsRS = "rsRS", srRS = "rsRS",
    es = "esES", esES = "esES",
}

local kAliasesLower = {}
for key, value in pairs(kAliases) do
    kAliasesLower[string.lower(key)] = value
end

local function Log(message)
    if Print then
        Print(kTag .. " " .. message)
    end
end

local function LogOnce(identifier, message)
    if NS2PingsLocale.missingLogged[identifier] then
        return
    end
    NS2PingsLocale.missingLogged[identifier] = true
    Log(message)
end

function NS2PingsLocale.NormalizeLocale(code)

    if type(code) ~= "string" or code == "" then
        return kFallbackCode
    end

    local direct = kAliases[code]
    if direct then
        return direct
    end

    local lower = kAliasesLower[string.lower(code)]
    if lower then
        return lower
    end

    return kFallbackCode

end

function NS2PingsLocale.GetLanguage()

    if NS2PingsLocale.activeCode then
        return NS2PingsLocale.activeCode
    end

    local code = nil
    if Client and Client.GetOptionString then
        local ok, value = pcall(Client.GetOptionString, "locale", kFallbackCode)
        if ok then
            code = value
        end
    end

    if (not code or code == "") and Locale and Locale.GetLocale then
        local ok, value = pcall(Locale.GetLocale)
        if ok then
            code = value
        end
    end

    NS2PingsLocale.activeCode = NS2PingsLocale.NormalizeLocale(code)
    return NS2PingsLocale.activeCode

end

function NS2PingsLocale.ResetLanguage()
    NS2PingsLocale.activeCode = nil
    NS2PingsLocale.missingLogged = {}
end

function NS2PingsLocale.Register(namespace, code, dictionary)

    -- Accept Register(code, dictionary) for the default namespace.
    if type(code) == "table" and dictionary == nil then
        dictionary = code
        code = namespace
        namespace = NS2PingsLocale.defaultNamespace
    end

    if type(namespace) ~= "string" or namespace == "" then
        namespace = NS2PingsLocale.defaultNamespace
    end

    if type(code) ~= "string" or code == "" or type(dictionary) ~= "table" then
        return false
    end

    NS2PingsLocale.dictionaries[namespace] = NS2PingsLocale.dictionaries[namespace] or {}
    NS2PingsLocale.dictionaries[namespace][code] = dictionary
    return true

end

local function GetDictionary(namespace, code)
    local dictionaries = NS2PingsLocale.dictionaries[namespace]
    return dictionaries and dictionaries[code] or nil
end

function NS2PingsLocale.Load(namespace, basePath, code)

    if type(namespace) ~= "string" or namespace == "" then
        namespace = NS2PingsLocale.defaultNamespace
    end

    if type(basePath) ~= "string" or basePath == "" then
        basePath = "lua/NS2Pings/Localization/"
    elseif string.sub(basePath, -1) ~= "/" then
        basePath = basePath .. "/"
    end

    if not Script or not Script.Load then
        return false
    end

    local function LoadOne(language)

        language = NS2PingsLocale.NormalizeLocale(language)
        if GetDictionary(namespace, language) then
            return true
        end

        local path = basePath .. language .. ".lua"
        local ok, err = pcall(Script.Load, path)
        if not ok then
            LogOnce("load:" .. namespace .. ":" .. language,
                "failed to load localization file=" .. path .. " error=" .. tostring(err))
            return false
        end

        return GetDictionary(namespace, language) ~= nil

    end

    LoadOne(NS2PingsLocale.fallbackCode)

    local active = NS2PingsLocale.NormalizeLocale(code or NS2PingsLocale.GetLanguage())
    if active ~= NS2PingsLocale.fallbackCode then
        LoadOne(active)
    end

    return GetDictionary(namespace, active) ~= nil

end

local function PlaceholderSet(template)
    local result = {}
    for name, spec in string.gmatch(template, "%%{(%w+)}([dsf]?)") do
        result[name] = spec
    end
    return result
end

local function SamePlaceholders(leftTemplate, rightTemplate)

    local left = PlaceholderSet(leftTemplate)
    local right = PlaceholderSet(rightTemplate)

    for name, spec in pairs(left) do
        if right[name] ~= spec then
            return false
        end
    end

    for name, spec in pairs(right) do
        if left[name] ~= spec then
            return false
        end
    end

    return true

end

local function FormatTemplate(template, params)

    if not params then
        return template
    end

    if StringReformat then
        local ok, result = pcall(StringReformat, template, params)
        if ok and type(result) == "string" then
            return result
        end
        return nil
    end

    -- Minimal fallback for unit tests and VMs without the game Utility.
    local ok, result = pcall(function()
        local replaced = string.gsub(template, "%%{(%w+)}[dsf]?", function(name)
            local value = params[name]
            if value == nil then
                return "%{" .. name .. "}"
            end
            return tostring(value)
        end)
        -- StringReformat treats %% as a literal percent sign.
        return (string.gsub(replaced, "%%%%", "%%"))
    end)

    if ok and type(result) == "string" then
        return result
    end

    return nil

end

local function ResolveTemplate(namespace, key)

    local code = NS2PingsLocale.GetLanguage()
    local active = GetDictionary(namespace, code)
    local fallback = GetDictionary(namespace, NS2PingsLocale.fallbackCode)

    local activeValue = active and active[key]
    local fallbackValue = fallback and fallback[key]

    if type(activeValue) == "string" and activeValue ~= "" then
        if type(fallbackValue) == "string" and fallbackValue ~= ""
            and not SamePlaceholders(activeValue, fallbackValue) then
            LogOnce("placeholders:" .. namespace .. ":" .. code .. ":" .. key,
                "placeholder mismatch key=" .. key .. " locale=" .. code .. "; using English")
            return fallbackValue
        end
        return activeValue
    end

    if type(fallbackValue) == "string" and fallbackValue ~= "" then
        if code ~= NS2PingsLocale.fallbackCode then
            LogOnce("missing:" .. namespace .. ":" .. code .. ":" .. key,
                "missing key=" .. key .. " locale=" .. code .. "; using English")
        end
        return fallbackValue
    end

    LogOnce("missing-all:" .. namespace .. ":" .. key,
        "missing key=" .. key .. " in every locale")
    return nil

end

function NS2PingsLocale.GetFor(namespace, key, params)

    if type(namespace) ~= "string" or namespace == "" then
        namespace = NS2PingsLocale.defaultNamespace
    end

    if type(key) ~= "string" or key == "" then
        return ""
    end

    local template = ResolveTemplate(namespace, key)
    if not template then
        return key
    end

    if params then
        local formatted = FormatTemplate(template, params)
        if formatted then
            return formatted
        end

        -- The active template could not be formatted (for example a stray %).
        -- Fall back to English before returning the raw template.
        local fallback = GetDictionary(namespace, NS2PingsLocale.fallbackCode)
        local english = fallback and fallback[key]
        if type(english) == "string" and english ~= "" and english ~= template then
            formatted = FormatTemplate(english, params)
            if formatted then
                return formatted
            end
        end

        LogOnce("format:" .. namespace .. ":" .. key,
            "could not format key=" .. key .. "; returning raw template")
        return template
    end

    return template

end

function NS2PingsLocale.Get(key, params)
    return NS2PingsLocale.GetFor(NS2PingsLocale.defaultNamespace, key, params)
end

function NS2PingsLocale.SetLanguage(code)

    NS2PingsLocale.activeCode = NS2PingsLocale.NormalizeLocale(code)
    NS2PingsLocale.missingLogged = {}
    NS2PingsLocale.Load(NS2PingsLocale.defaultNamespace,
        NS2PingsLocale.basePath or "lua/NS2Pings/Localization/",
        NS2PingsLocale.activeCode)
    return NS2PingsLocale.activeCode

end

function NS2PingsLocale.GetMissingKeys(namespace)

    namespace = namespace or NS2PingsLocale.defaultNamespace
    local active = GetDictionary(namespace, NS2PingsLocale.GetLanguage())
    local fallback = GetDictionary(namespace, NS2PingsLocale.fallbackCode)
    local missing = {}

    if fallback then
        for key in pairs(fallback) do
            if not (active and active[key]) then
                table.insert(missing, key)
            end
        end
    end

    table.sort(missing)
    return missing

end

NS2PingsLocale.basePath = NS2PingsLocale.basePath or "lua/NS2Pings/Localization/"
NS2PingsLocale.Load(NS2PingsLocale.defaultNamespace, NS2PingsLocale.basePath,
    NS2PingsLocale.GetLanguage())
