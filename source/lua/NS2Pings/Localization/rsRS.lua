-- NS2Pings localization: rsRS.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "rsRS", {

    -- Ping names.
    caution = "Oprez",
    push = "Napredovanje",
    on_my_way = "Na putu",
    lets_fight = "Borimo se",
    help = "Pomoć",
    scan_vision = "Skeniranje / potreban vid",
    enemy_missing = "Neprijatelj nestao",
    spotted = "Oru?je ovde",
    marker = "Marker",

    -- Ping descriptions.
    caution_desc = "Ostavlja oznaku opreza; na savezniku traži povlačenje",
    push_desc = "Pokazuje nameru napredovanja",
    on_my_way_desc = "Pokazuje trenutnu rutu",
    lets_fight_desc = "Pokazuje nameru borbe u željenoj zoni",
    help_desc = "Traži pomoć saveznika",
    scan_vision_desc = "Traži vid u željenoj zoni",
    enemy_missing_desc = "Pokazuje da je neprijatelj nestao kod oznake",
    spotted_desc = "Koristi da ozna?i? mesto sa oru?jem",
    marker_desc = "Ostavlja prazan marker",

    -- Wheel.
    no_target = "Nema cilja",
    distance_units = "%{distance}d jedinica",
    help_hold_release = "Drži i pusti na željenom pingu",
    help_click_cancel = "Klikni za otkazivanje",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Središte točka",

    -- Chat.
    chat_ping_marker = "Marker| (%{location}s)",
    chat_ping_caution = "Oprez| (%{location}s)",
    chat_ping_push = "Napredovanje| (%{location}s)",
    chat_ping_on_my_way = "Na putu| (%{location}s)",
    chat_ping_lets_fight = "Borimo se| (%{location}s)",
    chat_ping_help = "Pomoć| (%{location}s)",
    chat_ping_scan_vision = "Skeniranje / potreban vid| (%{location}s)",
    chat_ping_enemy_missing = "Neprijatelj nestao| (%{location}s)",
    chat_ping_spotted = "Oru?je ovde| (%{location}s)",
    chat_unknown_player = "Nepoznato",
    chat_unknown_location = "Nepoznata lokacija",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Isključi pingove",
    scoreboard_unmute_pings = "Uključi pingove",

    -- Options: sections.
    section_general = "Opšte",
    section_accessibility = "Pristupačnost",
    section_world3d = "Ping sveta (3D)",
    section_map2d = "Ping mape (2D)",
    section_wheel = "Točak",
    section_wheel_contents = "Sadržaj točka",
    section_audio = "Zvuk",
    section_controls = "Kontrole",

    -- Options: shared choices.
    choice_none = "Ništa",
    choice_default = "Podrazumevano",
    choice_protanopia = "Protanopija",
    choice_deuteranopia = "Deuteranopija",
    choice_tritanopia = "Tritanopija",
    choice_detailed = "Detaljno",
    choice_simplified = "Pojednostavljeno",

    -- Options: templates.
    quick_ping = "Brzi ping: %{name}s",
    reset_options = "Resetuj Pings opcije",
    category_pings = "PINGS",
    map_footer_unbound = "Kursor mape nije dodeljen u Pings podešavanjima",
    map_footer_bound = "Pritisni %{key}s da otključaš postavljanje pingova",

    -- Pretty key names.
    key_MouseButton0 = "levi taster",
    key_MouseButton1 = "desni taster",
    key_MouseButton2 = "srednji taster",
    key_MouseButton3 = "miš 4",
    key_MouseButton4 = "miš 5",

    -- Option labels.
    opt_pings_openWheel = "Otvori ping točak",
    opt_pings_mapCursor = "Otključaj kursor mape",
    opt_pings_suppressVanillaPing = "Potisni zvanični ping na zajedničkim tasterima",
    opt_pings_pingDuration = "Trajanje pinga (sekunde)",
    opt_pings_chatMessages = "Prikaži ping poruke u chatu",
    opt_pings_colorblindMode = "Boje pingova",
    opt_pings_worldShape = "Prikaži oznaku zaklonjenosti",
    opt_pings_worldIcon = "Prikaži ikonu tipa pinga",
    opt_pings_worldName = "Prikaži ime pošiljaoca",
    opt_pings_worldType = "Prikaži tekst tipa pinga",
    opt_pings_worldDistance = "Prikaži udaljenost",
    opt_pings_worldLocation = "Prikaži naziv lokacije",
    opt_pings_worldScale = "Veličina pinga na ekranu",
    opt_pings_worldOpacity = "Prozirnost pinga na ekranu (%)",
    opt_pings_worldHideOccluded = "Sakrij zaklonjene pingove",
    opt_pings_mapIcon = "Prikaži ikonu pinga",
    opt_pings_mapName = "Prikaži ime pošiljaoca",
    opt_pings_mapOpacity = "Prozirnost pinga na mapi (%)",
    opt_pings_detailedWheelSize = "Veličina detaljnog točka",
    opt_pings_simplifiedWheelSize = "Veličina pojednostavljenog točka",
    opt_pings_wheelStyle = "Stil točka iz prvog lica/kao komandant",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Prekoračenje izbora (%)",
    opt_pings_wheelInverseOvershoot = "Obrnuto prekoračenje (%)",
    opt_pings_openDelay = "Kašnjenje otvaranja točka (sekunde)",
    opt_pings_wheelDebugZones = "Debug: prikaži zone točka",
    opt_pings_soundVolume = "Jačina pingova (%)",

    -- Dynamic ping actions.
    attack = "Napadni",
    defend = "Brani",
    pickup = "Pokupi",
    weld = "Zavari",
    retreat = "Povlačenje",
    build_resource_tower = "Izgradi toranj resursa",
    build_harvester = "Izgradi harvester",
    build = "Izgradi",
    heal = "Izleči",
    target_unknown = "Nepoznat cilj",
    chat_attack = "Napadni %{target}s| (%{location}s)",
    chat_attack_health = "Napadni %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Brani %{target}s| (%{location}s)",
    chat_defend_health = "Brani %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Zavari %{target}s| (%{location}s)",
    chat_weld_health = "Zavari %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Povuci se sa %{target}s| (%{location}s)",
    chat_retreat_health = "Povuci se sa %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Izgradi toranj resursa| (%{location}s)",
    chat_build_harvester = "Izgradi harvester| (%{location}s)",
    chat_pickup = "Pokupi %{target}s| (%{location}s)",
    chat_pickup_health = "Pokupi %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Izgradi %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Izleči %{target}s| (%{location}s)",
    chat_heal_health = "Izleči %{target}s| (%{health}d%%) (%{location}s)",
})
