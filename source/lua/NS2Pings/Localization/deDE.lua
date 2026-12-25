-- NS2Pings localization: deDE.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "deDE", {

    -- Ping names.
    caution = "Vorsicht",
    push = "Vorrücken",
    on_my_way = "Bin unterwegs",
    lets_fight = "Kämpfen",
    help = "Hilfe",
    scan_vision = "Scan / Sicht nötig",
    enemy_missing = "Feind verschwunden",
    spotted = "Waffen hier",
    marker = "Markierung",

    -- Ping descriptions.
    caution_desc = "Setzt eine Vorsichtsmarkierung; auf einen Verbündeten setzen, um ihn zum Rückzug aufzufordern",
    push_desc = "Zeigt die Absicht, vorzurücken",
    on_my_way_desc = "Zeigt die aktuelle Route",
    lets_fight_desc = "Zeigt die Absicht, im gewünschten Bereich zu kämpfen",
    help_desc = "Bittet Verbündete um Hilfe",
    scan_vision_desc = "Bittet um Sicht im gewünschten Bereich",
    enemy_missing_desc = "Zeigt an, dass ein Feind an der Markierung verschwunden ist",
    spotted_desc = "Verwenden, um eine Stelle mit Waffen zu markieren",
    marker_desc = "Setzt eine leere Markierung",

    -- Wheel.
    no_target = "Kein Ziel",
    distance_units = "%{distance}d Einheiten",
    help_hold_release = "Halten und auf dem gewünschten Ping loslassen",
    help_click_cancel = "Klicken zum Abbrechen",
    wheel_slot = "Radposition %{number}d",
    wheel_center = "Radmitte",

    -- Chat.
    chat_ping_marker = "Markierung| (%{location}s)",
    chat_ping_caution = "Vorsicht| (%{location}s)",
    chat_ping_push = "Vorrücken| (%{location}s)",
    chat_ping_on_my_way = "Bin unterwegs| (%{location}s)",
    chat_ping_lets_fight = "Kämpfen| (%{location}s)",
    chat_ping_help = "Hilfe| (%{location}s)",
    chat_ping_scan_vision = "Scan / Sicht nötig| (%{location}s)",
    chat_ping_enemy_missing = "Feind verschwunden| (%{location}s)",
    chat_ping_spotted = "Waffen hier| (%{location}s)",
    chat_unknown_player = "Unbekannt",
    chat_unknown_location = "Unbekannter Ort",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Pings stummschalten",
    scoreboard_unmute_pings = "Pings wieder einschalten",

    -- Options: sections.
    section_general = "Allgemein",
    section_accessibility = "Barrierefreiheit",
    section_world3d = "Welt-Ping (3D)",
    section_map2d = "Karten-Ping (2D)",
    section_wheel = "Rad",
    section_wheel_contents = "Radinhalt",
    section_audio = "Audio",
    section_controls = "Steuerung",

    -- Options: shared choices.
    choice_none = "Keine",
    choice_default = "Standard",
    choice_protanopia = "Protanopie",
    choice_deuteranopia = "Deuteranopie",
    choice_tritanopia = "Tritanopie",
    choice_detailed = "Detailliert",
    choice_simplified = "Vereinfacht",

    -- Options: templates.
    quick_ping = "Schnell-Ping: %{name}s",
    reset_options = "Pings-Optionen zurücksetzen",
    category_pings = "PINGS",
    map_footer_unbound = "Der Kartenzeiger ist in den Pings-Einstellungen nicht zugewiesen",
    map_footer_bound = "%{key}s drücken, um die Ping-Platzierung freizuschalten",

    -- Pretty key names.
    key_MouseButton0 = "linke Maustaste",
    key_MouseButton1 = "rechte Maustaste",
    key_MouseButton2 = "Mittlere Maustaste",
    key_MouseButton3 = "Maus 4",
    key_MouseButton4 = "Maus 5",

    -- Option labels.
    opt_pings_openWheel = "Ping-Rad öffnen",
    opt_pings_mapCursor = "Kartenzeiger freischalten",
    opt_pings_suppressVanillaPing = "Offiziellen Ping auf gemeinsamen Tasten unterdrücken",
    opt_pings_pingDuration = "Ping-Dauer (Sekunden)",
    opt_pings_chatMessages = "Ping-Nachrichten im Chat anzeigen",
    opt_pings_colorblindMode = "Ping-Farben",
    opt_pings_worldShape = "Okkusionsmarkierung anzeigen",
    opt_pings_worldIcon = "Ping-Typ-Symbol anzeigen",
    opt_pings_worldName = "Namen des Pingenden anzeigen",
    opt_pings_worldType = "Ping-Typ-Text anzeigen",
    opt_pings_worldDistance = "Entfernung anzeigen",
    opt_pings_worldLocation = "Ortsnamen anzeigen",
    opt_pings_worldScale = "Bildschirm-Ping-Größe",
    opt_pings_worldOpacity = "Bildschirm-Ping-Deckkraft (%)",
    opt_pings_worldHideOccluded = "Verdeckte Pings ausblenden",
    opt_pings_mapIcon = "Ping-Symbol anzeigen",
    opt_pings_mapName = "Namen des Pingenden anzeigen",
    opt_pings_mapOpacity = "Karten-Ping-Deckkraft (%)",
    opt_pings_detailedWheelSize = "Größe des detaillierten Rads",
    opt_pings_simplifiedWheelSize = "Größe des vereinfachten Rads",
    opt_pings_wheelStyle = "Rad-Stil erste Person/Kommandant",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Auswahl-Überschreitung (%)",
    opt_pings_wheelInverseOvershoot = "Umgekehrte Überschreitung (%)",
    opt_pings_openDelay = "Verzögerung beim Öffnen des Rads (Sekunden)",
    opt_pings_wheelDebugZones = "Debug: Radzonen anzeigen",
    opt_pings_soundVolume = "Ping-Lautstärke (%)",

    -- Dynamic ping actions.
    attack = "Angreifen",
    defend = "Verteidigen",
    pickup = "Aufnehmen",
    weld = "Schweißen",
    retreat = "Rückzug",
    build_resource_tower = "Ressourcenturm bauen",
    build_harvester = "Harvester bauen",
    build = "Bauen",
    heal = "Heilen",
    target_unknown = "Unbekanntes Ziel",
    chat_attack = "Angreifen %{target}s| (%{location}s)",
    chat_attack_health = "Angreifen %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Verteidigen %{target}s| (%{location}s)",
    chat_defend_health = "Verteidigen %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Schweißen %{target}s| (%{location}s)",
    chat_weld_health = "Schweißen %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Rückzug von %{target}s| (%{location}s)",
    chat_retreat_health = "Rückzug von %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Ressourcenturm bauen| (%{location}s)",
    chat_build_harvester = "Harvester bauen| (%{location}s)",
    chat_pickup = "Aufnehmen %{target}s| (%{location}s)",
    chat_pickup_health = "Aufnehmen %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Bauen %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Heilen %{target}s| (%{location}s)",
    chat_heal_health = "Heilen %{target}s| (%{health}d%%) (%{location}s)",
})
