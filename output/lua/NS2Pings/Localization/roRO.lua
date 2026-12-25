-- NS2Pings localization: roRO.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "roRO", {

    -- Ping names.
    caution = "Atenție",
    push = "Înaintare",
    on_my_way = "Sunt pe drum",
    lets_fight = "Să luptăm",
    help = "Ajutor",
    scan_vision = "Scanare / nevoie de vizibilitate",
    enemy_missing = "Inamic dispărut",
    spotted = "Arme aici",
    marker = "Marcaj",

    -- Ping descriptions.
    caution_desc = "Lasă un marcaj de atenție; pe un aliat cere retragerea",
    push_desc = "Indică intenția de a înainta",
    on_my_way_desc = "Indică traseul curent",
    lets_fight_desc = "Indică intenția de a lupta în zona dorită",
    help_desc = "Cere ajutorul aliaților",
    scan_vision_desc = "Cere vizibilitate în zona dorită",
    enemy_missing_desc = "Indică faptul că un inamic a dispărut la marcaj",
    spotted_desc = "Folose?te pentru a marca un loc cu arme",
    marker_desc = "Lasă un marcaj gol",

    -- Wheel.
    no_target = "Fără țintă",
    distance_units = "%{distance}d unități",
    help_hold_release = "Ține apăsat și eliberează pe pingul dorit",
    help_click_cancel = "Clic pentru anulare",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Centrul roții",

    -- Chat.
    chat_ping_marker = "Marcaj| (%{location}s)",
    chat_ping_caution = "Atenție| (%{location}s)",
    chat_ping_push = "Înaintare| (%{location}s)",
    chat_ping_on_my_way = "Sunt pe drum| (%{location}s)",
    chat_ping_lets_fight = "Să luptăm| (%{location}s)",
    chat_ping_help = "Ajutor| (%{location}s)",
    chat_ping_scan_vision = "Scanare / nevoie de vizibilitate| (%{location}s)",
    chat_ping_enemy_missing = "Inamic dispărut| (%{location}s)",
    chat_ping_spotted = "Arme aici| (%{location}s)",
    chat_unknown_player = "Necunoscut",
    chat_unknown_location = "Locație necunoscută",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Oprește pingurile",
    scoreboard_unmute_pings = "Reactivează pingurile",

    -- Options: sections.
    section_general = "General",
    section_accessibility = "Accesibilitate",
    section_world3d = "Ping lume (3D)",
    section_map2d = "Ping hartă (2D)",
    section_wheel = "Roata",
    section_wheel_contents = "Conținutul roții",
    section_audio = "Audio",
    section_controls = "Comenzi",

    -- Options: shared choices.
    choice_none = "Niciunul",
    choice_default = "Implicit",
    choice_protanopia = "Protanopie",
    choice_deuteranopia = "Deuteranopie",
    choice_tritanopia = "Tritanopie",
    choice_detailed = "Detaliată",
    choice_simplified = "Simplificată",

    -- Options: templates.
    quick_ping = "Ping rapid: %{name}s",
    reset_options = "Resetează opțiunile Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Cursorul hărții nu este atribuit în opțiunile Pings",
    map_footer_bound = "Apasă %{key}s pentru a debloca plasarea pingurilor",

    -- Pretty key names.
    key_MouseButton0 = "buton stânga",
    key_MouseButton1 = "buton dreapta",
    key_MouseButton2 = "buton central",
    key_MouseButton3 = "buton 4",
    key_MouseButton4 = "buton 5",

    -- Option labels.
    opt_pings_openWheel = "Deschide roata de pinguri",
    opt_pings_mapCursor = "Deblochează cursorul hărții",
    opt_pings_suppressVanillaPing = "Suprimă pingul oficial pe tastele comune",
    opt_pings_pingDuration = "Durata pingului (secunde)",
    opt_pings_chatMessages = "Afișează mesajele de ping în chat",
    opt_pings_colorblindMode = "Culorile pingurilor",
    opt_pings_worldShape = "Afișează marcajul de ocluzie",
    opt_pings_worldIcon = "Afișează pictograma tipului de ping",
    opt_pings_worldName = "Afișează numele expeditorului",
    opt_pings_worldType = "Afișează textul tipului de ping",
    opt_pings_worldDistance = "Afișează distanța",
    opt_pings_worldLocation = "Afișează numele locației",
    opt_pings_worldScale = "Dimensiunea pingului pe ecran",
    opt_pings_worldOpacity = "Opacitatea pingului pe ecran (%)",
    opt_pings_worldHideOccluded = "Ascunde pingurile ocluzate",
    opt_pings_mapIcon = "Afișează pictograma pingului",
    opt_pings_mapName = "Afișează numele expeditorului",
    opt_pings_mapOpacity = "Opacitatea pingului pe hartă (%)",
    opt_pings_detailedWheelSize = "Dimensiunea roții detaliate",
    opt_pings_simplifiedWheelSize = "Dimensiunea roții simplificate",
    opt_pings_wheelStyle = "Stilul roții la persoana întâi/comandant",
    opt_pings_wheelCursor = "Folosește cursorul mouse-ului în roata de pinguri",
    opt_pings_wheelOvershoot = "Depășirea selecției (%)",
    opt_pings_wheelInverseOvershoot = "Depășire inversă (%)",
    opt_pings_openDelay = "Întârzierea deschiderii roții (secunde)",
    opt_pings_wheelDebugZones = "Depanare: arată zonele roții",
    opt_pings_soundVolume = "Volumul pingurilor (%)",

    -- Dynamic ping actions.
    attack = "Atacă",
    defend = "Apără",
    pickup = "Ridică",
    weld = "Sudează",
    retreat = "Retragere",
    build_resource_tower = "Construiește turn de resurse",
    build_harvester = "Construiește harvester",
    build = "Construiește",
    heal = "Vindecă",
    target_unknown = "Țintă necunoscută",
    chat_attack = "Atacă %{target}s| (%{location}s)",
    chat_attack_health = "Atacă %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Apără %{target}s| (%{location}s)",
    chat_defend_health = "Apără %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Sudează %{target}s| (%{location}s)",
    chat_weld_health = "Sudează %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Retrage-te de la %{target}s| (%{location}s)",
    chat_retreat_health = "Retrage-te de la %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Construiește turn de resurse| (%{location}s)",
    chat_build_harvester = "Construiește harvester| (%{location}s)",
    chat_pickup = "Ridică %{target}s| (%{location}s)",
    chat_pickup_health = "Ridică %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Construiește %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Vindecă %{target}s| (%{location}s)",
    chat_heal_health = "Vindecă %{target}s| (%{health}d%%) (%{location}s)",
})
