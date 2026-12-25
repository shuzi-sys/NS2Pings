-- NS2Pings localization: csCS.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "csCS", {

    -- Ping names.
    caution = "Pozor",
    push = "Postupovat",
    on_my_way = "Jdu tam",
    lets_fight = "Bojovat",
    help = "Pomoc",
    scan_vision = "Sken / potřeba viditelnosti",
    enemy_missing = "Nepřítel zmizel",
    spotted = "Zbran? zde",
    marker = "Značka",

    -- Ping descriptions.
    caution_desc = "Zanechá značku pozornosti; na spojenci požádá o ústup",
    push_desc = "Ukazuje záměr postupovat",
    on_my_way_desc = "Ukazuje aktuální trasu",
    lets_fight_desc = "Ukazuje záměr bojovat v požadované zóně",
    help_desc = "Žádá spojence o pomoc",
    scan_vision_desc = "Žádá o viditelnost v požadované zóně",
    enemy_missing_desc = "Ukazuje, že nepřítel u značky zmizel",
    spotted_desc = "Pou?ijte k ozna?en? m?sta se zbran?mi",
    marker_desc = "Zanechá prázdnou značku",

    -- Wheel.
    no_target = "Žádný cíl",
    distance_units = "%{distance}d jednotek",
    help_hold_release = "Podržte a pusťte na požadovaném pingu",
    help_click_cancel = "Kliknutím zrušíte",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Střed kola",

    -- Chat.
    chat_ping_marker = "Značka| (%{location}s)",
    chat_ping_caution = "Pozor| (%{location}s)",
    chat_ping_push = "Postupovat| (%{location}s)",
    chat_ping_on_my_way = "Jdu tam| (%{location}s)",
    chat_ping_lets_fight = "Bojovat| (%{location}s)",
    chat_ping_help = "Pomoc| (%{location}s)",
    chat_ping_scan_vision = "Sken / potřeba viditelnosti| (%{location}s)",
    chat_ping_enemy_missing = "Nepřítel zmizel| (%{location}s)",
    chat_ping_spotted = "Zbran? zde| (%{location}s)",
    chat_unknown_player = "Neznámý",
    chat_unknown_location = "Neznámé místo",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Ztlumit pingy",
    scoreboard_unmute_pings = "Zapnout pingy",

    -- Options: sections.
    section_general = "Obecné",
    section_accessibility = "Přístupnost",
    section_world3d = "Ping světa (3D)",
    section_map2d = "Ping mapy (2D)",
    section_wheel = "Kolo",
    section_wheel_contents = "Obsah kola",
    section_audio = "Zvuk",
    section_controls = "Ovládání",

    -- Options: shared choices.
    choice_none = "Žádné",
    choice_default = "Výchozí",
    choice_protanopia = "Protanopie",
    choice_deuteranopia = "Deuteranopie",
    choice_tritanopia = "Tritanopie",
    choice_detailed = "Podrobné",
    choice_simplified = "Zjednodušené",

    -- Options: templates.
    quick_ping = "Rychlý ping: %{name}s",
    reset_options = "Obnovit nastavení Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Kurzor mapy není v nastavení Pings přiřazen",
    map_footer_bound = "Stiskněte %{key}s pro odemknutí umístění pingů",

    -- Pretty key names.
    key_MouseButton0 = "levé tlačítko",
    key_MouseButton1 = "pravé tlačítko",
    key_MouseButton2 = "prostřední tlačítko",
    key_MouseButton3 = "myš 4",
    key_MouseButton4 = "myš 5",

    -- Option labels.
    opt_pings_openWheel = "Otevřít kolo pingů",
    opt_pings_mapCursor = "Odemknout kurzor mapy",
    opt_pings_suppressVanillaPing = "Potlačit oficiální ping na společných klávesách",
    opt_pings_pingDuration = "Trvání pingu (sekundy)",
    opt_pings_chatMessages = "Zobrazovat zprávy pingů v chatu",
    opt_pings_colorblindMode = "Barvy pingů",
    opt_pings_worldShape = "Zobrazovat značku zakrytí",
    opt_pings_worldIcon = "Zobrazovat ikonu typu pingu",
    opt_pings_worldName = "Zobrazovat jméno odesílatele",
    opt_pings_worldType = "Zobrazovat text typu pingu",
    opt_pings_worldDistance = "Zobrazovat vzdálenost",
    opt_pings_worldLocation = "Zobrazovat název místa",
    opt_pings_worldScale = "Velikost pingu na obrazovce",
    opt_pings_worldOpacity = "Průhlednost pingu na obrazovce (%)",
    opt_pings_worldHideOccluded = "Skrýt zakryté pingy",
    opt_pings_mapIcon = "Zobrazovat ikonu pingu",
    opt_pings_mapName = "Zobrazovat jméno odesílatele",
    opt_pings_mapOpacity = "Průhlednost pingu na mapě (%)",
    opt_pings_detailedWheelSize = "Velikost podrobného kola",
    opt_pings_simplifiedWheelSize = "Velikost zjednodušeného kola",
    opt_pings_wheelStyle = "Styl kola první osoby/velitele",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Překročení výběru (%)",
    opt_pings_wheelInverseOvershoot = "Obrácené překročení (%)",
    opt_pings_openDelay = "Zpoždění otevření kola (sekundy)",
    opt_pings_wheelDebugZones = "Ladění: zobrazit zóny kola",
    opt_pings_soundVolume = "Hlasitost pingů (%)",

    -- Dynamic ping actions.
    attack = "Zaútočit",
    defend = "Bránit",
    pickup = "Sebrat",
    weld = "Svařit",
    retreat = "Ústup",
    build_resource_tower = "Postavit věž zdrojů",
    build_harvester = "Postavit harvestor",
    build = "Postavit",
    heal = "Léčit",
    target_unknown = "Neznámý cíl",
    chat_attack = "Zaútočit %{target}s| (%{location}s)",
    chat_attack_health = "Zaútočit %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Bránit %{target}s| (%{location}s)",
    chat_defend_health = "Bránit %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Svařit %{target}s| (%{location}s)",
    chat_weld_health = "Svařit %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Ustoupit od %{target}s| (%{location}s)",
    chat_retreat_health = "Ustoupit od %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Postavit věž zdrojů| (%{location}s)",
    chat_build_harvester = "Postavit harvestor| (%{location}s)",
    chat_pickup = "Sebrat %{target}s| (%{location}s)",
    chat_pickup_health = "Sebrat %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Postavit %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Léčit %{target}s| (%{location}s)",
    chat_heal_health = "Léčit %{target}s| (%{health}d%%) (%{location}s)",
})
