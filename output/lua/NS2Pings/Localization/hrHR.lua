-- NS2Pings localization: hrHR.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "hrHR", {

    -- Ping names.
    caution = "Oprez",
    push = "Napredovanje",
    on_my_way = "Na putu",
    lets_fight = "Borimo se",
    help = "Pomoć",
    scan_vision = "Skeniranje / potreban vid",
    enemy_missing = "Neprijatelj nestao",
    spotted = "Oru?je ovdje",
    marker = "Marker",

    -- Ping descriptions.
    caution_desc = "Ostavlja oznaku opreza; na savezniku traži povlačenje",
    push_desc = "Pokazuje namjeru napredovanja",
    on_my_way_desc = "Pokazuje trenutačnu rutu",
    lets_fight_desc = "Pokazuje namjeru borbe u željenoj zoni",
    help_desc = "Traži pomoć saveznika",
    scan_vision_desc = "Traži vid u željenoj zoni",
    enemy_missing_desc = "Pokazuje da je neprijatelj nestao kod oznake",
    spotted_desc = "Koristi za ozna?avanje mjesta s oru?jem",
    marker_desc = "Ostavlja prazan marker",

    -- Wheel.
    no_target = "Nema cilja",
    distance_units = "%{distance}d jedinica",
    help_hold_release = "Drži i pusti na željenom pingu",
    help_click_cancel = "Klikni za otkazivanje",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Središte kotača",

    -- Chat.
    chat_ping_marker = "Marker| (%{location}s)",
    chat_ping_caution = "Oprez| (%{location}s)",
    chat_ping_push = "Napredovanje| (%{location}s)",
    chat_ping_on_my_way = "Na putu| (%{location}s)",
    chat_ping_lets_fight = "Borimo se| (%{location}s)",
    chat_ping_help = "Pomoć| (%{location}s)",
    chat_ping_scan_vision = "Skeniranje / potreban vid| (%{location}s)",
    chat_ping_enemy_missing = "Neprijatelj nestao| (%{location}s)",
    chat_ping_spotted = "Oru?je ovdje| (%{location}s)",
    chat_unknown_player = "Nepoznato",
    chat_unknown_location = "Nepoznata lokacija",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Isključi pingove",
    scoreboard_unmute_pings = "Uključi pingove",

    -- Options: sections.
    section_general = "Općenito",
    section_accessibility = "Pristupačnost",
    section_world3d = "Ping svijeta (3D)",
    section_map2d = "Ping karte (2D)",
    section_wheel = "Kotač",
    section_wheel_contents = "Sadržaj kotača",
    section_audio = "Zvuk",
    section_controls = "Upravljanje",

    -- Options: shared choices.
    choice_none = "Ništa",
    choice_default = "Zadano",
    choice_protanopia = "Protanopija",
    choice_deuteranopia = "Deuteranopija",
    choice_tritanopia = "Tritanopija",
    choice_detailed = "Detaljno",
    choice_simplified = "Pojednostavljeno",

    -- Options: templates.
    quick_ping = "Brzi ping: %{name}s",
    reset_options = "Resetiraj Pings opcije",
    category_pings = "PINGS",
    map_footer_unbound = "Kursor karte nije dodijeljen u Pings postavkama",
    map_footer_bound = "Pritisni %{key}s za otključavanje postavljanja pingova",

    -- Pretty key names.
    key_MouseButton0 = "lijevi gumb",
    key_MouseButton1 = "desni gumb",
    key_MouseButton2 = "srednji gumb",
    key_MouseButton3 = "miš 4",
    key_MouseButton4 = "miš 5",

    -- Option labels.
    opt_pings_openWheel = "Otvori ping kotač",
    opt_pings_mapCursor = "Otključaj kursor karte",
    opt_pings_suppressVanillaPing = "Potisni službeni ping na zajedničkim tipkama",
    opt_pings_pingDuration = "Trajanje pinga (sekunde)",
    opt_pings_chatMessages = "Prikaži ping poruke u chatu",
    opt_pings_colorblindMode = "Boje pingova",
    opt_pings_worldShape = "Prikaži oznaku zaklonjenosti",
    opt_pings_worldIcon = "Prikaži ikonu vrste pinga",
    opt_pings_worldName = "Prikaži ime pošiljatelja",
    opt_pings_worldType = "Prikaži tekst vrste pinga",
    opt_pings_worldDistance = "Prikaži udaljenost",
    opt_pings_worldLocation = "Prikaži naziv lokacije",
    opt_pings_worldScale = "Veličina pinga na zaslonu",
    opt_pings_worldOpacity = "Prozirnost pinga na zaslonu (%)",
    opt_pings_worldHideOccluded = "Sakrij zaklonjene pingove",
    opt_pings_mapIcon = "Prikaži ikonu pinga",
    opt_pings_mapName = "Prikaži ime pošiljatelja",
    opt_pings_mapOpacity = "Prozirnost pinga na karti (%)",
    opt_pings_detailedWheelSize = "Veličina detaljnog kotača",
    opt_pings_simplifiedWheelSize = "Veličina pojednostavljenog kotača",
    opt_pings_wheelStyle = "Stil kotača iz prvog lica/kao zapovjednik",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Prekoračenje odabira (%)",
    opt_pings_wheelInverseOvershoot = "Obrnuto prekoračenje (%)",
    opt_pings_openDelay = "Kašnjenje otvaranja kotača (sekunde)",
    opt_pings_wheelDebugZones = "Debug: prikaži zone kotača",
    opt_pings_soundVolume = "Glasnoća pingova (%)",

    -- Dynamic ping actions.
    attack = "Napadni",
    defend = "Brani",
    pickup = "Pokupi",
    weld = "Zavari",
    retreat = "Povlačenje",
    build_resource_tower = "Izgradi toranj resursa",
    build_harvester = "Izgradi harvester",
    build = "Izgradi",
    heal = "Izliječi",
    target_unknown = "Nepoznat cilj",
    chat_attack = "Napadni %{target}s| (%{location}s)",
    chat_attack_health = "Napadni %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Brani %{target}s| (%{location}s)",
    chat_defend_health = "Brani %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Zavari %{target}s| (%{location}s)",
    chat_weld_health = "Zavari %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Povuci se s %{target}s| (%{location}s)",
    chat_retreat_health = "Povuci se s %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Izgradi toranj resursa| (%{location}s)",
    chat_build_harvester = "Izgradi harvester| (%{location}s)",
    chat_pickup = "Pokupi %{target}s| (%{location}s)",
    chat_pickup_health = "Pokupi %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Izgradi %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Izliječi %{target}s| (%{location}s)",
    chat_heal_health = "Izliječi %{target}s| (%{health}d%%) (%{location}s)",
})
