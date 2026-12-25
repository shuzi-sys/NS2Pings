-- NS2Pings client ping sounds. Each received NS2PingsPingShow creates one
-- positional client sound instance; no entity and no extra network message.

Script.Load("lua/NS2Pings/PingLabels.lua")
Script.Load("lua/NS2Pings/PingConfig.lua")

PingSounds = PingSounds or {}

local kTag = "[NS2PINGS]"
local DEBUG = NS2PINGS_DEBUG ~= false

-- TEMP: use the game's common bank (common.fsb) via its official ping event
-- until the custom per-type sounds are finalized.
local kTemporaryPingSound = "sound/NS2.fev/common/ping"

-- Keep the ping directional (panning) but remove distance attenuation:
-- the listener is always inside minDistance, so FMOD keeps full volume.
local kPingSoundMinDistance = 100000
local kPingSoundMaxDistance = 100001

-- Per-type configuration. Add sound files with the matching default names in
-- source/soundsrc/; missing files are skipped safely. Changing volume or
-- distance only needs this table.
PingSounds.definitions = {
    marker = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    caution = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    push = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    on_my_way = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    lets_fight = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    help = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    scan_vision = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    enemy_missing = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
    spotted = { file = kTemporaryPingSound, volume = 1.0, minDistance = kPingSoundMinDistance, maxDistance = kPingSoundMaxDistance },
}

-- Provisional global gain for all ping sounds. The final instance volume is:
--   def.volume * PingSounds.volumeScale * soundVolumeOption (manual .wav only)
-- For .fev events the engine applies soundVolume, so the factor is 1.0 here.
PingSounds.volumeScale = 1.0

local function GetSoundEffectVolumeOption()
    if Client and Client.GetOptionInteger then
        local value = Client.GetOptionInteger("soundVolume", 90) or 90
        return math.max(0, math.min(1, value / 100)), value
    end
    return 1, 100
end

local function DebugPrint(message)
    if DEBUG then
        Print(message)
    end
end

local function GetDefaultFile(key)
    return "sound/ping_" .. tostring(key) .. ".wav"
end

local function GetSoundIndexSafe(path)
    if not path or not Shared or not Shared.GetSoundIndex then
        return 0
    end
    local ok, value = pcall(Shared.GetSoundIndex, path)
    if not ok then
        return 0
    end
    return value or 0
end

local function PrecacheDefinition(key, def)
    if not def then
        return
    end

    local path = def.file or GetDefaultFile(key)
    def.file = path

    local fileExists = false
    if GetFileExists then
        local ok, value = pcall(GetFileExists, path)
        fileExists = ok and value == true
    end
    local isFev = string.find(path, ".fev", 1, true) ~= nil
    local canPrecache = fileExists or isFev
    -- .fev events go through the engine's SFX bus. Raw .wav via
    -- Client.CreateSoundEffect did not, so only .wav gets the manual option.
    def.applySoundVolume = not isFev

    local index = 0
    local variant = "none"
    local precacheResult = "skipped"
    local localResult = "skipped"

    if canPrecache then

        if PrecacheAsset then
            local ok, value = pcall(PrecacheAsset, path)
            precacheResult = ok and tostring(value) or ("error:" .. tostring(value))
        end

        if Client and Client.PrecacheLocalSound then
            local ok, value = pcall(Client.PrecacheLocalSound, path)
            localResult = ok and "ok" or ("error:" .. tostring(value))
        end

        index = GetSoundIndexSafe(path)
        variant = "path"

        if index == 0 then
            local noExt = string.gsub(path, "%.wav$", "")
            index = GetSoundIndexSafe(noExt)
            variant = "noext"
        end

        if index == 0 then
            local base = string.match(path, "([^/\\]+)%.wav$") or path
            index = GetSoundIndexSafe(base)
            variant = "base"
        end

        if index == 0 then
            local base = string.match(path, "([^/\\]+)%.wav$") or path
            index = GetSoundIndexSafe("/" .. base)
            variant = "slashbase"
        end

    end

    DebugPrint(kTag .. " PINGSOUND resolve key=" .. tostring(key)
        .. " file=" .. tostring(path)
        .. " exists=" .. tostring(fileExists)
        .. " fev=" .. tostring(isFev)
        .. " precache=" .. tostring(precacheResult)
        .. " local=" .. tostring(localResult)
        .. " variant=" .. tostring(variant)
        .. " index=" .. tostring(index)
        .. " manualVolume=" .. tostring(def.applySoundVolume))

    if index == 0 then
        def.index = 0
        DebugPrint(kTag .. " PINGSOUND missing key=" .. tostring(key) .. " file=" .. tostring(path))
        return
    end

    def.index = index
    DebugPrint(kTag .. " PINGSOUND precached key=" .. tostring(key)
        .. " file=" .. tostring(path)
        .. " index=" .. tostring(index)
        .. " variant=" .. tostring(variant))
end

function PingSounds.Precache()
    for key, def in pairs(PingSounds.definitions) do
        PrecacheDefinition(key, def)
    end
end

function PingSounds.GetDefinition(pingType)
    local key = PingLabels and PingLabels.GetTypeKey and PingLabels.GetTypeKey(pingType) or nil
    if not key then
        return nil, nil
    end
    return PingSounds.definitions[key], key
end

function PingSounds.Play(pingType, origin)
    if not origin or not Client or not Client.CreateSoundEffect then
        return nil
    end

    local def, key = PingSounds.GetDefinition(pingType)
    if not def or not def.index or def.index == 0 then
        return nil
    end

    local optionScale, optionValue = GetSoundEffectVolumeOption()
    local volumeScale = PingSounds.volumeScale or 1
    local baseVolume = def.volume or 1
    local applySoundVolume = def.applySoundVolume ~= false
    local optionFactor = applySoundVolume and optionScale or 1
    local configVolume = PingConfig and PingConfig.GetSoundVolume() or 1
    local volumeMode = applySoundVolume and "manual" or "engine"
    local finalVolume = math.max(0, baseVolume * volumeScale * optionFactor * configVolume)

    if applySoundVolume and finalVolume <= 0 then
        DebugPrint(kTag .. " PINGSOUND muted key=" .. tostring(key)
            .. " base=" .. string.format("%.3f", baseVolume)
            .. " scale=" .. string.format("%.3f", volumeScale)
            .. " mode=" .. volumeMode
            .. " option=soundVolume optionValue=" .. tostring(optionValue)
            .. " final=0.000")
        return nil
    end

    local instance = Client.CreateSoundEffect(def.index)
    if not instance then
        return nil
    end

    local minDistance = def.minDistance or 2
    local maxDistance = def.maxDistance or 40
    if maxDistance <= minDistance then
        maxDistance = minDistance + 1
    end

    -- Follow AmbientSound.lua: Start first, then apply coords/positional/
    -- distance/volume to the playing instance.
    instance:Start()
    instance:SetCoords(Coords.GetTranslation(origin))
    instance:SetPositional(true)
    instance:SetMinDistance(minDistance)
    instance:SetMaxDistance(maxDistance)
    if SoundSystem and SoundSystem.Rolloff_Logarithmic then
        instance:SetRolloff(SoundSystem.Rolloff_Logarithmic)
    end
    instance:SetVolume(finalVolume)

    DebugPrint(kTag .. " PINGSOUND volume key=" .. tostring(key)
        .. " base=" .. string.format("%.3f", baseVolume)
        .. " scale=" .. string.format("%.3f", volumeScale)
        .. " mode=" .. volumeMode
        .. " option=soundVolume optionValue=" .. tostring(optionValue)
        .. " optionFactor=" .. string.format("%.3f", optionFactor)
        .. " configVolume=" .. string.format("%.3f", configVolume)
        .. " final=" .. string.format("%.3f", finalVolume))
    DebugPrint(kTag .. " PINGSOUND play key=" .. tostring(key)
        .. " index=" .. tostring(def.index)
        .. " point=" .. string.format("%.1f,%.1f,%.1f", origin.x, origin.y, origin.z)
        .. " volume=" .. string.format("%.3f", finalVolume)
        .. " min=" .. tostring(minDistance)
        .. " max=" .. tostring(maxDistance))

    return instance
end

PingSounds.Precache()
