-- NS2Pings localization: plPL.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "plPL", {

    -- Ping names.
    caution = "Ostrożnie",
    push = "Napierać",
    on_my_way = "W drodze",
    lets_fight = "Walczymy",
    help = "Pomoc",
    scan_vision = "Skan / potrzebna widoczność",
    enemy_missing = "Wróg zniknął",
    spotted = "Bro? tutaj",
    marker = "Znacznik",

    -- Ping descriptions.
    caution_desc = "Zostawia znacznik ostrożności; na sojuszniku prosi go o wycofanie",
    push_desc = "Wskazuje zamiar napierania",
    on_my_way_desc = "Wskazuje obecną trasę",
    lets_fight_desc = "Wskazuje zamiar walki w wybranym obszarze",
    help_desc = "Prosi sojuszników o pomoc",
    scan_vision_desc = "Prosi o widoczność w wybranym obszarze",
    enemy_missing_desc = "Wskazuje, że wróg zniknął przy znaczniku",
    spotted_desc = "U?yj, aby oznaczy? miejsce z broni?",
    marker_desc = "Zostawia pusty znacznik",

    -- Wheel.
    no_target = "Brak celu",
    distance_units = "%{distance}d jednostek",
    help_hold_release = "Przytrzymaj i puść na wybranym pingu",
    help_click_cancel = "Kliknij, aby anulować",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Środek koła",

    -- Chat.
    chat_ping_marker = "Znacznik| (%{location}s)",
    chat_ping_caution = "Ostrożnie| (%{location}s)",
    chat_ping_push = "Napierać| (%{location}s)",
    chat_ping_on_my_way = "W drodze| (%{location}s)",
    chat_ping_lets_fight = "Walczymy| (%{location}s)",
    chat_ping_help = "Pomoc| (%{location}s)",
    chat_ping_scan_vision = "Skan / potrzebna widoczność| (%{location}s)",
    chat_ping_enemy_missing = "Wróg zniknął| (%{location}s)",
    chat_ping_spotted = "Bro? tutaj| (%{location}s)",
    chat_unknown_player = "Nieznany",
    chat_unknown_location = "Nieznana lokalizacja",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Wycisz pingi",
    scoreboard_unmute_pings = "Włącz pingi",

    -- Options: sections.
    section_general = "Ogólne",
    section_accessibility = "Dostępność",
    section_world3d = "Ping świata (3D)",
    section_map2d = "Ping mapy (2D)",
    section_wheel = "Koło",
    section_wheel_contents = "Zawartość koła",
    section_audio = "Dźwięk",
    section_controls = "Sterowanie",

    -- Options: shared choices.
    choice_none = "Brak",
    choice_default = "Domyślne",
    choice_protanopia = "Protanopia",
    choice_deuteranopia = "Deuteranopia",
    choice_tritanopia = "Tritanopia",
    choice_detailed = "Szczegółowe",
    choice_simplified = "Uproszczone",

    -- Options: templates.
    quick_ping = "Szybki ping: %{name}s",
    reset_options = "Resetuj opcje Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Kursor mapy nie jest przypisany w opcjach Pings",
    map_footer_bound = "Naciśnij %{key}s, aby odblokować umieszczanie pingów",

    -- Pretty key names.
    key_MouseButton0 = "lewy przycisk",
    key_MouseButton1 = "prawy przycisk",
    key_MouseButton2 = "środkowy przycisk",
    key_MouseButton3 = "mysz 4",
    key_MouseButton4 = "mysz 5",

    -- Option labels.
    opt_pings_openWheel = "Otwórz koło pingów",
    opt_pings_mapCursor = "Odblokuj kursor mapy",
    opt_pings_suppressVanillaPing = "Wyłącz oficjalny ping na wspólnych klawiszach",
    opt_pings_pingDuration = "Czas trwania pingu (sekundy)",
    opt_pings_chatMessages = "Pokazuj wiadomości pingów na czacie",
    opt_pings_colorblindMode = "Kolory pingów",
    opt_pings_worldShape = "Pokazuj znacznik zasłonięcia",
    opt_pings_worldIcon = "Pokazuj ikonę typu pingu",
    opt_pings_worldName = "Pokazuj nazwę wysyłającego",
    opt_pings_worldType = "Pokazuj tekst typu pingu",
    opt_pings_worldDistance = "Pokazuj odległość",
    opt_pings_worldLocation = "Pokazuj nazwę lokalizacji",
    opt_pings_worldScale = "Rozmiar pingu na ekranie",
    opt_pings_worldOpacity = "Krycie pingu na ekranie (%)",
    opt_pings_worldHideOccluded = "Ukryj zasłonięte pingi",
    opt_pings_mapIcon = "Pokazuj ikonę pingu",
    opt_pings_mapName = "Pokazuj nazwę wysyłającego",
    opt_pings_mapOpacity = "Krycie pingu na mapie (%)",
    opt_pings_detailedWheelSize = "Rozmiar szczegółowego koła",
    opt_pings_simplifiedWheelSize = "Rozmiar uproszczonego koła",
    opt_pings_wheelStyle = "Styl koła pierwszoosobowego/dowódcy",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Przekroczenie zaznaczenia (%)",
    opt_pings_wheelInverseOvershoot = "Odwrotne przekroczenie (%)",
    opt_pings_openDelay = "Opóźnienie otwarcia koła (sekundy)",
    opt_pings_wheelDebugZones = "Debug: pokazuj strefy koła",
    opt_pings_soundVolume = "Głośność pingów (%)",

    -- Dynamic ping actions.
    attack = "Atakować",
    defend = "Bronić",
    pickup = "Podnieść",
    weld = "Spawać",
    retreat = "Odwrót",
    build_resource_tower = "Zbuduj wieżę zasobów",
    build_harvester = "Zbuduj harwester",
    build = "Zbuduj",
    heal = "Leczyć",
    target_unknown = "Nieznany cel",
    chat_attack = "Atakować %{target}s| (%{location}s)",
    chat_attack_health = "Atakować %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Bronić %{target}s| (%{location}s)",
    chat_defend_health = "Bronić %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Spawać %{target}s| (%{location}s)",
    chat_weld_health = "Spawać %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Wycofać się z %{target}s| (%{location}s)",
    chat_retreat_health = "Wycofać się z %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Zbuduj wieżę zasobów| (%{location}s)",
    chat_build_harvester = "Zbuduj harwester| (%{location}s)",
    chat_pickup = "Podnieść %{target}s| (%{location}s)",
    chat_pickup_health = "Podnieść %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Zbuduj %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Leczyć %{target}s| (%{location}s)",
    chat_heal_health = "Leczyć %{target}s| (%{health}d%%) (%{location}s)",
})
