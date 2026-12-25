-- NS2Pings localization: itIT.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "itIT", {

    -- Ping names.
    caution = "Attenzione",
    push = "Avanzare",
    on_my_way = "Sto arrivando",
    lets_fight = "Combattiamo",
    help = "Aiuto",
    scan_vision = "Scan / serve visione",
    enemy_missing = "Nemico scomparso",
    spotted = "Armi qui",
    marker = "Marcatore",

    -- Ping descriptions.
    caution_desc = "Lascia un segno di attenzione; usalo su un alleato per chiedergli di ritirarsi",
    push_desc = "Indica l'intenzione di avanzare",
    on_my_way_desc = "Indica il percorso attuale",
    lets_fight_desc = "Indica l'intenzione di combattere nella zona desiderata",
    help_desc = "Chiede aiuto agli alleati",
    scan_vision_desc = "Chiede visione nella zona desiderata",
    enemy_missing_desc = "Indica che un nemico è scomparso nel punto segnato",
    spotted_desc = "Usa per segnare un punto con delle armi",
    marker_desc = "Lascia un marcatore vuoto",

    -- Wheel.
    no_target = "Nessun bersaglio",
    distance_units = "%{distance}d unità",
    help_hold_release = "Tieni premuto e rilascia sul ping desiderato",
    help_click_cancel = "Clicca per annullare",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Centro della ruota",

    -- Chat.
    chat_ping_marker = "Marcatore| (%{location}s)",
    chat_ping_caution = "Attenzione| (%{location}s)",
    chat_ping_push = "Avanzare| (%{location}s)",
    chat_ping_on_my_way = "Sto arrivando| (%{location}s)",
    chat_ping_lets_fight = "Combattiamo| (%{location}s)",
    chat_ping_help = "Aiuto| (%{location}s)",
    chat_ping_scan_vision = "Scan / serve visione| (%{location}s)",
    chat_ping_enemy_missing = "Nemico scomparso| (%{location}s)",
    chat_ping_spotted = "Armi qui| (%{location}s)",
    chat_unknown_player = "Sconosciuto",
    chat_unknown_location = "Posizione sconosciuta",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Silenzia i ping",
    scoreboard_unmute_pings = "Riattiva i ping",

    -- Options: sections.
    section_general = "Generale",
    section_accessibility = "Accessibilità",
    section_world3d = "Ping del mondo (3D)",
    section_map2d = "Ping della mappa (2D)",
    section_wheel = "Ruota",
    section_wheel_contents = "Contenuto della ruota",
    section_audio = "Audio",
    section_controls = "Controlli",

    -- Options: shared choices.
    choice_none = "Nessuno",
    choice_default = "Predefinito",
    choice_protanopia = "Protanopia",
    choice_deuteranopia = "Deuteranopia",
    choice_tritanopia = "Tritanopia",
    choice_detailed = "Dettagliata",
    choice_simplified = "Semplificata",

    -- Options: templates.
    quick_ping = "Ping rapido: %{name}s",
    reset_options = "Reimposta opzioni Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Il cursore della mappa non è assegnato nelle opzioni Pings",
    map_footer_bound = "Premi %{key}s per sbloccare il posizionamento dei ping",

    -- Pretty key names.
    key_MouseButton0 = "tasto sinistro",
    key_MouseButton1 = "tasto destro",
    key_MouseButton2 = "tasto centrale",
    key_MouseButton3 = "tasto 4",
    key_MouseButton4 = "tasto 5",

    -- Option labels.
    opt_pings_openWheel = "Apri ruota ping",
    opt_pings_mapCursor = "Sblocca cursore mappa",
    opt_pings_suppressVanillaPing = "Sopprimi il ping ufficiale sui tasti condivisi",
    opt_pings_pingDuration = "Durata del ping (secondi)",
    opt_pings_chatMessages = "Mostra i messaggi ping in chat",
    opt_pings_colorblindMode = "Colori dei ping",
    opt_pings_worldShape = "Mostra marcatore di occlusione",
    opt_pings_worldIcon = "Mostra icona del tipo di ping",
    opt_pings_worldName = "Mostra nome di chi pinga",
    opt_pings_worldType = "Mostra testo del tipo di ping",
    opt_pings_worldDistance = "Mostra distanza",
    opt_pings_worldLocation = "Mostra nome della posizione",
    opt_pings_worldScale = "Dimensione ping su schermo",
    opt_pings_worldOpacity = "Opacità ping su schermo (%)",
    opt_pings_worldHideOccluded = "Nascondi ping occlusi",
    opt_pings_mapIcon = "Mostra icona ping",
    opt_pings_mapName = "Mostra nome di chi pinga",
    opt_pings_mapOpacity = "Opacità ping sulla mappa (%)",
    opt_pings_detailedWheelSize = "Dimensione ruota dettagliata",
    opt_pings_simplifiedWheelSize = "Dimensione ruota semplificata",
    opt_pings_wheelStyle = "Stile ruota prima persona/comandante",
    opt_pings_wheelCursor = "Usa il cursore del mouse nella ruota ping",
    opt_pings_wheelOvershoot = "Superamento selezione (%)",
    opt_pings_wheelInverseOvershoot = "Superamento inverso (%)",
    opt_pings_openDelay = "Ritardo apertura ruota (secondi)",
    opt_pings_wheelDebugZones = "Debug: mostra zone della ruota",
    opt_pings_soundVolume = "Volume dei ping (%)",

    -- Dynamic ping actions.
    attack = "Attaccare",
    defend = "Difendere",
    pickup = "Raccogliere",
    weld = "Saldare",
    retreat = "Ritirata",
    build_resource_tower = "Costruisci torre delle risorse",
    build_harvester = "Costruisci harvester",
    build = "Costruisci",
    heal = "Curare",
    target_unknown = "Bersaglio sconosciuto",
    chat_attack = "Attaccare %{target}s| (%{location}s)",
    chat_attack_health = "Attaccare %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Difendere %{target}s| (%{location}s)",
    chat_defend_health = "Difendere %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Saldare %{target}s| (%{location}s)",
    chat_weld_health = "Saldare %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Ritirati da %{target}s| (%{location}s)",
    chat_retreat_health = "Ritirati da %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Costruisci torre delle risorse| (%{location}s)",
    chat_build_harvester = "Costruisci harvester| (%{location}s)",
    chat_pickup = "Raccogliere %{target}s| (%{location}s)",
    chat_pickup_health = "Raccogliere %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Costruisci %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Curare %{target}s| (%{location}s)",
    chat_heal_health = "Curare %{target}s| (%{health}d%%) (%{location}s)",
})
