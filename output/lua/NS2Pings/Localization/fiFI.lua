-- NS2Pings localization: fiFI.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "fiFI", {

    -- Ping names.
    caution = "Varoitus",
    push = "Edetä",
    on_my_way = "Matkalla",
    lets_fight = "Taistellaan",
    help = "Apua",
    scan_vision = "Skannaa / tarvitaan näkyvyyttä",
    enemy_missing = "Vihollinen kadonnut",
    spotted = "Aseita t??ll?",
    marker = "Merkki",

    -- Ping descriptions.
    caution_desc = "Jättää varoitusmerkin; liittolaisella pyytää tätä vetäytymään",
    push_desc = "Näyttää aikomuksen edetä",
    on_my_way_desc = "Näyttää nykyisen reitin",
    lets_fight_desc = "Näyttää aikomuksen taistella halutulla alueella",
    help_desc = "Pyytää liittolaisilta apua",
    scan_vision_desc = "Pyytää näkyvyyttä halutulla alueella",
    enemy_missing_desc = "Näyttää, että vihollinen katosi merkiltä",
    spotted_desc = "K?yt? aseita sis?lt?v?n paikan merkitsemiseen",
    marker_desc = "Jättää tyhjän merkin",

    -- Wheel.
    no_target = "Ei kohdetta",
    distance_units = "%{distance}d yksikköä",
    help_hold_release = "Pidä painettuna ja vapauta halutulla pingillä",
    help_click_cancel = "Napsauta peruuttaaksesi",
    wheel_slot = "Paikka %{number}d",
    wheel_center = "Pyörän keskikohta",

    -- Chat.
    chat_ping_marker = "Merkki| (%{location}s)",
    chat_ping_caution = "Varoitus| (%{location}s)",
    chat_ping_push = "Edetä| (%{location}s)",
    chat_ping_on_my_way = "Matkalla| (%{location}s)",
    chat_ping_lets_fight = "Taistellaan| (%{location}s)",
    chat_ping_help = "Apua| (%{location}s)",
    chat_ping_scan_vision = "Skannaa / tarvitaan näkyvyyttä| (%{location}s)",
    chat_ping_enemy_missing = "Vihollinen kadonnut| (%{location}s)",
    chat_ping_spotted = "Aseita t??ll?| (%{location}s)",
    chat_unknown_player = "Tuntematon",
    chat_unknown_location = "Tuntematon sijainti",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Mykistä pingit",
    scoreboard_unmute_pings = "Poista pingien mykistys",

    -- Options: sections.
    section_general = "Yleiset",
    section_accessibility = "Saavutettavuus",
    section_world3d = "Maailman ping (3D)",
    section_map2d = "Kartan ping (2D)",
    section_wheel = "Pyörä",
    section_wheel_contents = "Pyörän sisältö",
    section_audio = "Ääni",
    section_controls = "Ohjaus",

    -- Options: shared choices.
    choice_none = "Ei mitään",
    choice_default = "Oletus",
    choice_protanopia = "Protanopia",
    choice_deuteranopia = "Deuteranopia",
    choice_tritanopia = "Tritanopia",
    choice_detailed = "Yksityiskohtainen",
    choice_simplified = "Yksinkertaistettu",

    -- Options: templates.
    quick_ping = "Pikaping: %{name}s",
    reset_options = "Nollaa Pings-asetukset",
    category_pings = "PINGS",
    map_footer_unbound = "Karttakohdistinta ei ole määritetty Pings-asetuksissa",
    map_footer_bound = "Paina %{key}s avataksesi pingien sijoittamisen",

    -- Pretty key names.
    key_MouseButton0 = "vasen hiiren painike",
    key_MouseButton1 = "oikea hiiren painike",
    key_MouseButton2 = "rulla",
    key_MouseButton3 = "hiiri 4",
    key_MouseButton4 = "hiiri 5",

    -- Option labels.
    opt_pings_openWheel = "Avaa ping-pyörä",
    opt_pings_mapCursor = "Avaa karttakohdistin",
    opt_pings_suppressVanillaPing = "Estä virallinen ping jaetuilla näppäimillä",
    opt_pings_pingDuration = "Pingin kesto (sekuntia)",
    opt_pings_chatMessages = "Näytä ping-viestit chatissa",
    opt_pings_colorblindMode = "Pingien värit",
    opt_pings_worldShape = "Näytä peittomarkkeri",
    opt_pings_worldIcon = "Näytä ping-tyypin kuvake",
    opt_pings_worldName = "Näytä pingaajan nimi",
    opt_pings_worldType = "Näytä ping-tyypin teksti",
    opt_pings_worldDistance = "Näytä etäisyys",
    opt_pings_worldLocation = "Näytä sijainnin nimi",
    opt_pings_worldScale = "Pingin koko näytöllä",
    opt_pings_worldOpacity = "Pingin peittävyys näytöllä (%)",
    opt_pings_worldHideOccluded = "Piilota peitetyt pingit",
    opt_pings_mapIcon = "Näytä ping-kuvake",
    opt_pings_mapName = "Näytä pingaajan nimi",
    opt_pings_mapOpacity = "Pingin peittävyys kartalla (%)",
    opt_pings_detailedWheelSize = "Yksityiskohtaisen pyörän koko",
    opt_pings_simplifiedWheelSize = "Yksinkertaistetun pyörän koko",
    opt_pings_wheelStyle = "Pyörän tyyli ensimmäisessä persoonassa/komentajana",
    opt_pings_wheelCursor = "Käytä hiiren kohdistinta ping-pyörässä",
    opt_pings_wheelOvershoot = "Valinnan ylitys (%)",
    opt_pings_wheelInverseOvershoot = "Käänteinen ylitys (%)",
    opt_pings_openDelay = "Pyörän avaamisen viive (sekuntia)",
    opt_pings_wheelDebugZones = "Virheenkorjaus: näytä pyörän vyöhykkeet",
    opt_pings_soundVolume = "Pingien äänenvoimakkuus (%)",

    -- Dynamic ping actions.
    attack = "Hyökkää",
    defend = "Puolusta",
    pickup = "Poimi",
    weld = "Hitsaa",
    retreat = "Peräänny",
    build_resource_tower = "Rakenna resurssitorni",
    build_harvester = "Rakenna harvesteri",
    build = "Rakenna",
    heal = "Paranna",
    target_unknown = "Tuntematon kohde",
    chat_attack = "Hyökkää %{target}s| (%{location}s)",
    chat_attack_health = "Hyökkää %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Puolusta %{target}s| (%{location}s)",
    chat_defend_health = "Puolusta %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Hitsaa %{target}s| (%{location}s)",
    chat_weld_health = "Hitsaa %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Peräänny kohteesta %{target}s| (%{location}s)",
    chat_retreat_health = "Peräänny kohteesta %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Rakenna resurssitorni| (%{location}s)",
    chat_build_harvester = "Rakenna harvesteri| (%{location}s)",
    chat_pickup = "Poimi %{target}s| (%{location}s)",
    chat_pickup_health = "Poimi %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Rakenna %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Paranna %{target}s| (%{location}s)",
    chat_heal_health = "Paranna %{target}s| (%{health}d%%) (%{location}s)",
})
