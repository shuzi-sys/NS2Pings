-- NS2Pings localization: noNO.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "noNO", {

    -- Ping names.
    caution = "Forsiktig",
    push = "Rykke frem",
    on_my_way = "På vei",
    lets_fight = "La oss kjempe",
    help = "Hjelp",
    scan_vision = "Scan / trenger sikt",
    enemy_missing = "Fiende mangler",
    spotted = "V?pen her",
    marker = "Markering",

    -- Ping descriptions.
    caution_desc = "Etterlater en forsiktighetsmarkering; på en alliert ber den om å trekke seg",
    push_desc = "Viser ønske om å rykke frem",
    on_my_way_desc = "Viser gjeldende rute",
    lets_fight_desc = "Viser ønske om kamp i ønsket område",
    help_desc = "Ber allierte om hjelp",
    scan_vision_desc = "Ber om sikt i ønsket område",
    enemy_missing_desc = "Viser at en fiende forsvant ved markeringen",
    spotted_desc = "Bruk for ? markere et sted med v?pen",
    marker_desc = "Etterlater en tom markering",

    -- Wheel.
    no_target = "Ingen mål",
    distance_units = "%{distance}d enheter",
    help_hold_release = "Hold og slipp på ønsket ping",
    help_click_cancel = "Klikk for å avbryte",
    wheel_slot = "Plass %{number}d",
    wheel_center = "Midten av hjulet",

    -- Chat.
    chat_ping_marker = "Markering| (%{location}s)",
    chat_ping_caution = "Forsiktig| (%{location}s)",
    chat_ping_push = "Rykke frem| (%{location}s)",
    chat_ping_on_my_way = "På vei| (%{location}s)",
    chat_ping_lets_fight = "La oss kjempe| (%{location}s)",
    chat_ping_help = "Hjelp| (%{location}s)",
    chat_ping_scan_vision = "Scan / trenger sikt| (%{location}s)",
    chat_ping_enemy_missing = "Fiende mangler| (%{location}s)",
    chat_ping_spotted = "V?pen her| (%{location}s)",
    chat_unknown_player = "Ukjent",
    chat_unknown_location = "Ukjent sted",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Demp pinger",
    scoreboard_unmute_pings = "Opphev demping av pinger",

    -- Options: sections.
    section_general = "Generelt",
    section_accessibility = "Tilgjengelighet",
    section_world3d = "Verdensping (3D)",
    section_map2d = "Kartping (2D)",
    section_wheel = "Hjul",
    section_wheel_contents = "Hjulinnhold",
    section_audio = "Lyd",
    section_controls = "Kontroller",

    -- Options: shared choices.
    choice_none = "Ingen",
    choice_default = "Standard",
    choice_protanopia = "Protanopi",
    choice_deuteranopia = "Deuteranopi",
    choice_tritanopia = "Tritanopi",
    choice_detailed = "Detaljert",
    choice_simplified = "Forenklet",

    -- Options: templates.
    quick_ping = "Rask ping: %{name}s",
    reset_options = "Tilbakestill Pings-innstillinger",
    category_pings = "PINGS",
    map_footer_unbound = "Kartmarkøren er ikke tilordnet i Pings-innstillingene",
    map_footer_bound = "Trykk %{key}s for å låse opp pingplassering",

    -- Pretty key names.
    key_MouseButton0 = "venstre museknapp",
    key_MouseButton1 = "høyre museknapp",
    key_MouseButton2 = "rulleknapp",
    key_MouseButton3 = "mus 4",
    key_MouseButton4 = "mus 5",

    -- Option labels.
    opt_pings_openWheel = "Åpne ping-hjul",
    opt_pings_mapCursor = "Lås opp kartmarkør",
    opt_pings_suppressVanillaPing = "Undertrykk offisiell ping på delte taster",
    opt_pings_pingDuration = "Pingvarighet (sekunder)",
    opt_pings_chatMessages = "Vis ping-meldinger i chatten",
    opt_pings_colorblindMode = "Pingfarger",
    opt_pings_worldShape = "Vis dekningsmarkør",
    opt_pings_worldIcon = "Vis ikon for pingtype",
    opt_pings_worldName = "Vis navn på pingutsteder",
    opt_pings_worldType = "Vis tekst for pingtype",
    opt_pings_worldDistance = "Vis avstand",
    opt_pings_worldLocation = "Vis stedsnavn",
    opt_pings_worldScale = "Pingstørrelse på skjermen",
    opt_pings_worldOpacity = "Pinggjennomsiktighet på skjermen (%)",
    opt_pings_worldHideOccluded = "Skjul dekket pinger",
    opt_pings_mapIcon = "Vis pingikon",
    opt_pings_mapName = "Vis navn på pingutsteder",
    opt_pings_mapOpacity = "Pinggjennomsiktighet på kartet (%)",
    opt_pings_detailedWheelSize = "Størrelse på detaljert hjul",
    opt_pings_simplifiedWheelSize = "Størrelse på forenklet hjul",
    opt_pings_wheelStyle = "Hjulstil førsteperson/kommandør",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Merkeoverskridelse (%)",
    opt_pings_wheelInverseOvershoot = "Omvendt overskridelse (%)",
    opt_pings_openDelay = "Forsinkelse før hjulet åpnes (sekunder)",
    opt_pings_wheelDebugZones = "Feilsøking: vis hjulsoner",
    opt_pings_soundVolume = "Pingvolum (%)",

    -- Dynamic ping actions.
    attack = "Angrip",
    defend = "Forsvar",
    pickup = "Plukk opp",
    weld = "Sveis",
    retreat = "Trekk tilbake",
    build_resource_tower = "Bygg ressurstårn",
    build_harvester = "Bygg harvester",
    build = "Bygg",
    heal = "Helbrede",
    target_unknown = "Ukjent mål",
    chat_attack = "Angrip %{target}s| (%{location}s)",
    chat_attack_health = "Angrip %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Forsvar %{target}s| (%{location}s)",
    chat_defend_health = "Forsvar %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Sveis %{target}s| (%{location}s)",
    chat_weld_health = "Sveis %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Trekk deg tilbake fra %{target}s| (%{location}s)",
    chat_retreat_health = "Trekk deg tilbake fra %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Bygg ressurstårn| (%{location}s)",
    chat_build_harvester = "Bygg harvester| (%{location}s)",
    chat_pickup = "Plukk opp %{target}s| (%{location}s)",
    chat_pickup_health = "Plukk opp %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Bygg %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Helbrede %{target}s| (%{location}s)",
    chat_heal_health = "Helbrede %{target}s| (%{health}d%%) (%{location}s)",
})
