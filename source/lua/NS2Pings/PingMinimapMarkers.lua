-- NS2Pings minimap/map markers.
--
-- Draws a small ping-type icon plus the pinger's name at the ping's real 3D
-- position on every minimap/map instance (regular minimap, big map and the
-- marine HUD zoom minimap).
--
-- Deliberately omits the extra information shown by the 3D world marker:
-- distance, location name, ping-type text and line-of-sight state.

Script.Load("lua/NS2Pings/PingConfig.lua")

PingMinimapMarkers = PingMinimapMarkers or {}

local kTag = "[NS2PINGS]"

-- Layer 5 is kPingLayer inside GUIMinimap.lua: above the blips and below the
-- local player icon.
local kMarkerLayer = 5
local kBaseMarkerSize = 16
local kMarkerSizeScaleMin = 0.75
local kMarkerSizeScaleMax = 1.5
local kNameGap = 6
local kFadeTime = 1
local kFallbackIcon = "ui/ping_square.dds"

-- [pingId] = array of marker entries. Each entry owns one root item per
-- minimap instance so the same ping can be drawn on the minimap, the big map
-- and the zoom minimap at once.
local gEntries = {}

local function DebugPrint(message)
    if NS2PINGS_DEBUG ~= false then
        Print(message)
    end
end

local function AddMinimap(list, seen, minimap)
    if minimap and minimap.minimap and minimap.background and not seen[minimap] then
        seen[minimap] = true
        list[#list + 1] = minimap
    end
end

-- The main minimap and the big map are the same GUIMinimapFrame instance in
-- different modes. Marines and Exos also have a second, zoomed instance owned
-- by GUIMarineHUD.
local function GetMinimapInstances()
    local list = {}
    local seen = {}
    if ClientUI and ClientUI.GetScript then
        AddMinimap(list, seen, ClientUI.GetScript("GUIMinimapFrame"))
        local marineHud = ClientUI.GetScript("Hud/Marine/GUIMarineHUD")
        if marineHud then
            AddMinimap(list, seen, marineHud.minimapScript)
        end
    end
    return list
end

local function DestroyEntry(entry)
    if entry and entry.root then
        GUI.DestroyItem(entry.root)
        entry.root = nil
    end
    if entry then
        entry.icon = nil
        entry.name = nil
        entry.minimap = nil
        entry.parent = nil
    end
end

local function ApplyStencil(entry, minimap)
    local stencil = minimap.stencilFunc
    if stencil == nil or entry.stencil == stencil then
        return
    end
    entry.stencil = stencil
    if entry.root.SetStencilFunc then
        entry.root:SetStencilFunc(stencil)
    end
    if entry.icon and entry.icon.SetStencilFunc then
        entry.icon:SetStencilFunc(stencil)
    end
    if entry.name and entry.name.SetStencilFunc then
        entry.name:SetStencilFunc(stencil)
    end
end

local function ApplySize(entry, minimap)
    local blipScale = minimap.GetBlipScale and minimap:GetBlipScale() or 1
    blipScale = Clamp(blipScale, kMarkerSizeScaleMin, kMarkerSizeScaleMax)
    local size = GUIScale(kBaseMarkerSize) * blipScale

    if math.abs(size - entry.size) > 0.01 then
        entry.size = size
        local width, height = PingLabels.FitIconSize(size, entry.sourceWidth, entry.sourceHeight)
        entry.iconWidth = width
        entry.iconHeight = height
        if entry.icon then
            entry.icon:SetSize(Vector(width, height, 0))
            entry.icon:SetPosition(Vector(-width * 0.5, -height * 0.5, 0))
        end
        if entry.name then
            if entry.icon then
                entry.name:SetPosition(Vector(0, height * 0.5 + GUIScale(kNameGap), 0))
            else
                entry.name:SetPosition(Vector(0, 0, 0))
            end
        end
    end
end

local function CreateEntry(minimap, ping)

    local showIcon = PingConfig.GetMapShowIcon()
    local showName = PingConfig.GetMapShowName()
    local hasName = ping.sourceName and ping.sourceName ~= ""

    if not showIcon and not (showName and hasName) then
        return nil
    end

    local iconSpec = PingLabels.GetPingIconSpec(ping)
    local iconPath = iconSpec and iconSpec.texture or kFallbackIcon
    local iconColor = PingLabels.GetPingIconColor(ping)

    local root = GetGUIManager():CreateGraphicItem()
    root:SetAnchor(GUIItem.Middle, GUIItem.Center)
    root:SetLayer(kMarkerLayer)
    root:SetIsVisible(false)
    minimap.minimap:AddChild(root)

    local icon = nil
    local sourceWidth = nil
    local sourceHeight = nil
    if showIcon then
        icon = GetGUIManager():CreateGraphicItem()
        icon:SetTexture(iconPath)
        if iconSpec and iconSpec.coords then
            local coords = iconSpec.coords
            icon:SetTexturePixelCoordinates(coords[1], coords[2], coords[3], coords[4])
        end
        icon:SetColor(iconColor)
        icon:SetLayer(0)
        icon:SetInheritsParentAlpha(true)
        root:AddChild(icon)

        sourceWidth = iconSpec and iconSpec.width or icon:GetTextureWidth()
        sourceHeight = iconSpec and iconSpec.height or icon:GetTextureHeight()
    end

    local name = nil
    if showName and hasName then
        name = GetGUIManager():CreateTextItem()
        name:SetAnchor(GUIItem.Middle, GUIItem.Center)
        name:SetTextAlignmentX(GUIItem.Align_Center)
        name:SetTextAlignmentY(GUIItem.Align_Center)
        name:SetFontSize(8)
        name:SetFontName(Fonts.kAgencyFB_Tiny)
        name:SetInheritsParentScaling(false)
        name:SetScale(GetScaledVector())
        GUIMakeFontScale(name)
        name:SetLayer(1)
        name:SetInheritsParentAlpha(true)
        name:SetColor(Color(1, 1, 1, 1))
        name:SetText(ping.sourceName)
        root:AddChild(name)
    end

    local entry = {
        minimap = minimap,
        parent = minimap.minimap,
        root = root,
        icon = icon,
        name = name,
        iconColor = iconColor,
        iconSpec = iconSpec,
        sourceWidth = sourceWidth,
        sourceHeight = sourceHeight,
        size = 0,
    }

    ApplyStencil(entry, minimap)
    ApplySize(entry, minimap)

    return entry

end

local function UpdateEntry(entry, ping, now, duration)

    local minimap = entry.minimap
    if not minimap or not minimap.minimap or not minimap.background then
        return
    end

    ApplySize(entry, minimap)
    ApplyStencil(entry, minimap)

    local mapX, mapY = minimap:PlotToMap(ping.point.x, ping.point.z)
    entry.root:SetPosition(Vector(mapX, mapY, 0))

    local visible = minimap.visible ~= false and minimap.background:GetIsVisible()

    -- PlotToMap returns map-centered coordinates, not 0..size: the minimap
    -- extents origin is the center of the map. Hide the marker only when the
    -- ping falls outside the map extents.
    local mapSize = minimap:GetMinimapSize()
    if mapSize then
        local halfX = mapSize.x * 0.5
        local halfY = mapSize.y * 0.5
        if math.abs(mapX) > halfX or math.abs(mapY) > halfY then
            visible = false
        end
    end

    local age = now - ping.receivedAt
    local alpha = 1
    local fadeStart = duration
    local fadeEnd = duration + kFadeTime
    if age >= fadeEnd then
        alpha = 0
    elseif age > fadeStart then
        alpha = math.max(0, (fadeEnd - age) / kFadeTime)
    end

    alpha = alpha * PingConfig.GetMapPingOpacity()

    entry.root:SetIsVisible(visible and alpha > 0)

    if entry.icon then
        local base = PingLabels.GetPingIconColor(ping)
        entry.iconColor = base
        entry.icon:SetColor(Color(base.r, base.g, base.b, alpha))
    end
    if entry.name then
        entry.name:SetColor(Color(1, 1, 1, alpha))
    end

end

local function IsCurrentMinimap(minimaps, minimap)
    for _, current in ipairs(minimaps) do
        if current == minimap then
            return true
        end
    end
    return false
end

local function ReconcileInstances(ping, list, minimaps)

    -- The minimap UI is not always available (e.g. while it is being rebuilt).
    -- Keep the current markers instead of destroying and recreating them.
    if #minimaps == 0 then
        return
    end

    -- Drop markers whose minimap instance or map item is gone. The marine HUD
    -- recreates its zoom minimap when the class or HUD settings change.
    for i = #list, 1, -1 do
        local entry = list[i]
        if not entry.minimap or not entry.minimap.minimap or not entry.minimap.background
            or entry.parent ~= entry.minimap.minimap
            or not IsCurrentMinimap(minimaps, entry.minimap) then
            DestroyEntry(entry)
            table.remove(list, i)
        end
    end

    -- Add a marker for every currently available minimap instance.
    for _, minimap in ipairs(minimaps) do
        local found = false
        for _, entry in ipairs(list) do
            if entry.minimap == minimap then
                found = true
                break
            end
        end
        if not found then
            local entry = CreateEntry(minimap, ping)
            if entry then
                list[#list + 1] = entry
            end
        end
    end

end

function PingMinimapMarkers.Initialize()
    PingMinimapMarkers.Shutdown()
end

function PingMinimapMarkers.Shutdown()
    for id, list in pairs(gEntries) do
        for i = #list, 1, -1 do
            DestroyEntry(list[i])
        end
        gEntries[id] = nil
    end
end

function PingMinimapMarkers.Attach(ping)
    if not ping or gEntries[ping.id] then
        return
    end
    local list = {}
    list.ping = ping
    gEntries[ping.id] = list
    for _, minimap in ipairs(GetMinimapInstances()) do
        list[#list + 1] = CreateEntry(minimap, ping)
    end
    DebugPrint(kTag .. " PING_MAP_ATTACH id=" .. tostring(ping.id)
        .. " markers=" .. tostring(#list))
end

-- keepFading lets the map marker outlive the world ping so its fade can start
-- after the configured duration.
function PingMinimapMarkers.Detach(ping, keepFading)
    if not ping then
        return
    end
    local list = gEntries[ping.id]
    if not list then
        return
    end
    if keepFading then
        list.ping = ping
        return
    end
    for i = #list, 1, -1 do
        DestroyEntry(list[i])
    end
    gEntries[ping.id] = nil
    DebugPrint(kTag .. " PING_MAP_DETACH id=" .. tostring(ping.id))
end

function PingMinimapMarkers.Update(pings, now, duration)
    now = now or Shared.GetTime()
    duration = duration or PingConfig.GetPingDuration()

    local minimaps = GetMinimapInstances()
    local active = {}

    if pings then
        for _, ping in ipairs(pings) do
            active[ping.id] = ping
            local list = gEntries[ping.id]
            if not list then
                list = {}
                gEntries[ping.id] = list
            end
            list.ping = ping
            ReconcileInstances(ping, list, minimaps)
            for _, entry in ipairs(list) do
                UpdateEntry(entry, ping, now, duration)
            end
        end
    end

    -- Markers removed from the display keep fading until their own end time.
    for id, list in pairs(gEntries) do
        if not active[id] then
            local ping = list.ping
            local age = ping and (now - ping.receivedAt) or math.huge
            if not ping or age >= duration + kFadeTime then
                for i = #list, 1, -1 do
                    DestroyEntry(list[i])
                end
                gEntries[id] = nil
            else
                ReconcileInstances(ping, list, minimaps)
                for _, entry in ipairs(list) do
                    UpdateEntry(entry, ping, now, duration)
                end
            end
        end
    end
end

function PingMinimapMarkers.OnResolutionChanged()
    for _, list in pairs(gEntries) do
        for _, entry in ipairs(list) do
            if entry.name then
                entry.name:SetScale(GetScaledVector())
                GUIMakeFontScale(entry.name)
            end
        end
    end
end
