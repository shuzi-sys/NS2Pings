-- NS2Pings localization: nlNL.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "nlNL", {

    -- Ping names.
    caution = "Voorzichtig",
    push = "Oprukken",
    on_my_way = "Onderweg",
    lets_fight = "Vechten",
    help = "Hulp",
    scan_vision = "Scan / zicht nodig",
    enemy_missing = "Vijand vermist",
    spotted = "Wapens hier",
    marker = "Markering",

    -- Ping descriptions.
    caution_desc = "Laat een voorzichtigheidsmarkering achter; op een bondgenoot vraagt die om terug te trekken",
    push_desc = "Geeft de wens aan om op te rukken",
    on_my_way_desc = "Geeft de huidige route aan",
    lets_fight_desc = "Geeft de wens aan om in het gekozen gebied te vechten",
    help_desc = "Vraagt bondgenoten om hulp",
    scan_vision_desc = "Vraagt om zicht in het gekozen gebied",
    enemy_missing_desc = "Geeft aan dat een vijand bij de markering is verdwenen",
    spotted_desc = "Gebruik om een plek met wapens te markeren",
    marker_desc = "Laat een lege markering achter",

    -- Wheel.
    no_target = "Geen doelwit",
    distance_units = "%{distance}d eenheden",
    help_hold_release = "Houd vast en laat los op de gewenste ping",
    help_click_cancel = "Klik om te annuleren",
    wheel_slot = "Slot %{number}d",
    wheel_center = "Midden van het wiel",

    -- Chat.
    chat_ping_marker = "Markering| (%{location}s)",
    chat_ping_caution = "Voorzichtig| (%{location}s)",
    chat_ping_push = "Oprukken| (%{location}s)",
    chat_ping_on_my_way = "Onderweg| (%{location}s)",
    chat_ping_lets_fight = "Vechten| (%{location}s)",
    chat_ping_help = "Hulp| (%{location}s)",
    chat_ping_scan_vision = "Scan / zicht nodig| (%{location}s)",
    chat_ping_enemy_missing = "Vijand vermist| (%{location}s)",
    chat_ping_spotted = "Wapens hier| (%{location}s)",
    chat_unknown_player = "Onbekend",
    chat_unknown_location = "Onbekende locatie",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Pings dempen",
    scoreboard_unmute_pings = "Pings dempen opheffen",

    -- Options: sections.
    section_general = "Algemeen",
    section_accessibility = "Toegankelijkheid",
    section_world3d = "Wereld-ping (3D)",
    section_map2d = "Kaart-ping (2D)",
    section_wheel = "Wiel",
    section_wheel_contents = "Wielinhoud",
    section_audio = "Audio",
    section_controls = "Besturing",

    -- Options: shared choices.
    choice_none = "Geen",
    choice_default = "Standaard",
    choice_protanopia = "Protanopie",
    choice_deuteranopia = "Deuteranopie",
    choice_tritanopia = "Tritanopie",
    choice_detailed = "Gedetailleerd",
    choice_simplified = "Vereenvoudigd",

    -- Options: templates.
    quick_ping = "Snelle ping: %{name}s",
    reset_options = "Pings-instellingen resetten",
    category_pings = "PINGS",
    map_footer_unbound = "De kaartcursor is niet toegewezen in de Pings-instellingen",
    map_footer_bound = "Druk op %{key}s om pingplaatsing te ontgrendelen",

    -- Pretty key names.
    key_MouseButton0 = "linkermuisknop",
    key_MouseButton1 = "rechtermuisknop",
    key_MouseButton2 = "scrollwiel",
    key_MouseButton3 = "muis 4",
    key_MouseButton4 = "muis 5",

    -- Option labels.
    opt_pings_openWheel = "Pingwiel openen",
    opt_pings_mapCursor = "Kaartcursor ontgrendelen",
    opt_pings_suppressVanillaPing = "Officiële ping op gedeelde toetsen onderdrukken",
    opt_pings_pingDuration = "Pingduur (seconden)",
    opt_pings_chatMessages = "Pingberichten in chat tonen",
    opt_pings_colorblindMode = "Pingkleuren",
    opt_pings_worldShape = "Occlusiemarkering tonen",
    opt_pings_worldIcon = "Pingtype-pictogram tonen",
    opt_pings_worldName = "Naam van pinger tonen",
    opt_pings_worldType = "Pingtype-tekst tonen",
    opt_pings_worldDistance = "Afstand tonen",
    opt_pings_worldLocation = "Locatienaam tonen",
    opt_pings_worldScale = "Pinggrootte op scherm",
    opt_pings_worldOpacity = "Pingdoorzichtigheid op scherm (%)",
    opt_pings_worldHideOccluded = "Verborgen pings verbergen",
    opt_pings_mapIcon = "Pingpictogram tonen",
    opt_pings_mapName = "Naam van pinger tonen",
    opt_pings_mapOpacity = "Pingdoorzichtigheid op kaart (%)",
    opt_pings_detailedWheelSize = "Grootte gedetailleerd wiel",
    opt_pings_simplifiedWheelSize = "Grootte vereenvoudigd wiel",
    opt_pings_wheelStyle = "Wielstijl eerste persoon/commandant",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Selectie-overschrijding (%)",
    opt_pings_wheelInverseOvershoot = "Omgekeerde overschrijding (%)",
    opt_pings_openDelay = "Vertraging bij openen wiel (seconden)",
    opt_pings_wheelDebugZones = "Debug: wielzones tonen",
    opt_pings_soundVolume = "Pingvolume (%)",

    -- Dynamic ping actions.
    attack = "Aanvallen",
    defend = "Verdedigen",
    pickup = "Oppakken",
    weld = "Lassen",
    retreat = "Terugtrekken",
    build_resource_tower = "Bouw resourcetoren",
    build_harvester = "Bouw harvester",
    build = "Bouwen",
    heal = "Genezen",
    target_unknown = "Onbekend doelwit",
    chat_attack = "Aanvallen %{target}s| (%{location}s)",
    chat_attack_health = "Aanvallen %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Verdedigen %{target}s| (%{location}s)",
    chat_defend_health = "Verdedigen %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Lassen %{target}s| (%{location}s)",
    chat_weld_health = "Lassen %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Trek je terug van %{target}s| (%{location}s)",
    chat_retreat_health = "Trek je terug van %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Bouw resourcetoren| (%{location}s)",
    chat_build_harvester = "Bouw harvester| (%{location}s)",
    chat_pickup = "Oppakken %{target}s| (%{location}s)",
    chat_pickup_health = "Oppakken %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Bouwen %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Genezen %{target}s| (%{location}s)",
    chat_heal_health = "Genezen %{target}s| (%{health}d%%) (%{location}s)",
})
