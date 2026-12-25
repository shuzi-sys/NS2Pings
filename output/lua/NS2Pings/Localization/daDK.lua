-- NS2Pings localization: daDK.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "daDK", {

    -- Ping names.
    caution = "Forsigtig",
    push = "Ryk frem",
    on_my_way = "På vej",
    lets_fight = "Lad os kæmpe",
    help = "Hjælp",
    scan_vision = "Scan / brug for udsyn",
    enemy_missing = "Fjende mangler",
    spotted = "V?ben her",
    marker = "Markør",

    -- Ping descriptions.
    caution_desc = "Efterlader en forsigtighedsmarkering; på en allieret beder den om at trække sig",
    push_desc = "Angiver ønske om at rykke frem",
    on_my_way_desc = "Angiver den nuværende rute",
    lets_fight_desc = "Angiver ønske om kamp i det ønskede område",
    help_desc = "Beder allierede om hjælp",
    scan_vision_desc = "Beder om udsyn i det ønskede område",
    enemy_missing_desc = "Angiver, at en fjende forsvandt ved markeringen",
    spotted_desc = "Brug for at markere et sted med v?ben",
    marker_desc = "Efterlader en tom markering",

    -- Wheel.
    no_target = "Intet mål",
    distance_units = "%{distance}d enheder",
    help_hold_release = "Hold og slip på det ønskede ping",
    help_click_cancel = "Klik for at annullere",
    wheel_slot = "Plads %{number}d",
    wheel_center = "Midten af hjulet",

    -- Chat.
    chat_ping_marker = "Markør| (%{location}s)",
    chat_ping_caution = "Forsigtig| (%{location}s)",
    chat_ping_push = "Ryk frem| (%{location}s)",
    chat_ping_on_my_way = "På vej| (%{location}s)",
    chat_ping_lets_fight = "Lad os kæmpe| (%{location}s)",
    chat_ping_help = "Hjælp| (%{location}s)",
    chat_ping_scan_vision = "Scan / brug for udsyn| (%{location}s)",
    chat_ping_enemy_missing = "Fjende mangler| (%{location}s)",
    chat_ping_spotted = "V?ben her| (%{location}s)",
    chat_unknown_player = "Ukendt",
    chat_unknown_location = "Ukendt sted",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Dæmp pings",
    scoreboard_unmute_pings = "Slå pings til",

    -- Options: sections.
    section_general = "Generelt",
    section_accessibility = "Tilgængelighed",
    section_world3d = "Verdens-ping (3D)",
    section_map2d = "Kort-ping (2D)",
    section_wheel = "Hjul",
    section_wheel_contents = "Hjulets indhold",
    section_audio = "Lyd",
    section_controls = "Styring",

    -- Options: shared choices.
    choice_none = "Ingen",
    choice_default = "Standard",
    choice_protanopia = "Protanopi",
    choice_deuteranopia = "Deuteranopi",
    choice_tritanopia = "Tritanopi",
    choice_detailed = "Detaljeret",
    choice_simplified = "Forenklet",

    -- Options: templates.
    quick_ping = "Hurtigt ping: %{name}s",
    reset_options = "Nulstil Pings-indstillinger",
    category_pings = "PINGS",
    map_footer_unbound = "Kortmarkøren er ikke tildelt i Pings-indstillingerne",
    map_footer_bound = "Tryk på %{key}s for at låse pingplacering op",

    -- Pretty key names.
    key_MouseButton0 = "venstre museknap",
    key_MouseButton1 = "højre museknap",
    key_MouseButton2 = "musehjul",
    key_MouseButton3 = "mus 4",
    key_MouseButton4 = "mus 5",

    -- Option labels.
    opt_pings_openWheel = "Åbn ping-hjul",
    opt_pings_mapCursor = "Lås kortmarkør op",
    opt_pings_suppressVanillaPing = "Undertryk officielt ping på delte taster",
    opt_pings_pingDuration = "Ping-varighed (sekunder)",
    opt_pings_chatMessages = "Vis ping-beskeder i chatten",
    opt_pings_colorblindMode = "Ping-farver",
    opt_pings_worldShape = "Vis dækningsmarkør",
    opt_pings_worldIcon = "Vis ikon for ping-type",
    opt_pings_worldName = "Vis navn på afsender",
    opt_pings_worldType = "Vis tekst for ping-type",
    opt_pings_worldDistance = "Vis afstand",
    opt_pings_worldLocation = "Vis stednavn",
    opt_pings_worldScale = "Ping-størrelse på skærmen",
    opt_pings_worldOpacity = "Ping-gennemsigtighed på skærmen (%)",
    opt_pings_worldHideOccluded = "Skjul dækkede pings",
    opt_pings_mapIcon = "Vis ping-ikon",
    opt_pings_mapName = "Vis navn på afsender",
    opt_pings_mapOpacity = "Ping-gennemsigtighed på kortet (%)",
    opt_pings_detailedWheelSize = "Størrelse på detaljeret hjul",
    opt_pings_simplifiedWheelSize = "Størrelse på forenklet hjul",
    opt_pings_wheelStyle = "Hjulstil første person/kommandør",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Markeringsoverskridelse (%)",
    opt_pings_wheelInverseOvershoot = "Omvendt overskridelse (%)",
    opt_pings_openDelay = "Forsinkelse ved åbning af hjul (sekunder)",
    opt_pings_wheelDebugZones = "Fejlfinding: vis hjulzoner",
    opt_pings_soundVolume = "Ping-lydstyrke (%)",

    -- Dynamic ping actions.
    attack = "Angrib",
    defend = "Forsvar",
    pickup = "Optag",
    weld = "Svejs",
    retreat = "Tilbagetrækning",
    build_resource_tower = "Byg ressource-tårn",
    build_harvester = "Byg harvester",
    build = "Byg",
    heal = "Hele",
    target_unknown = "Ukendt mål",
    chat_attack = "Angrib %{target}s| (%{location}s)",
    chat_attack_health = "Angrib %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Forsvar %{target}s| (%{location}s)",
    chat_defend_health = "Forsvar %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Svejs %{target}s| (%{location}s)",
    chat_weld_health = "Svejs %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Træk dig tilbage fra %{target}s| (%{location}s)",
    chat_retreat_health = "Træk dig tilbage fra %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Byg ressource-tårn| (%{location}s)",
    chat_build_harvester = "Byg harvester| (%{location}s)",
    chat_pickup = "Optag %{target}s| (%{location}s)",
    chat_pickup_health = "Optag %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Byg %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Hele %{target}s| (%{location}s)",
    chat_heal_health = "Hele %{target}s| (%{health}d%%) (%{location}s)",
})
