-- NS2Pings localization: Spanish (esES).
--
-- Terminology follows the game's esES strings where an equivalent exists
-- ("Scan" stays "Scan", "Marcador", "Silenciar/Reactivar").
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here have no exact
-- vanilla equivalent; confirm them with a native reviewer.

PingLocale.Register("NS2Pings", "esES", {

    -- Ping names.
    caution = "Precaución",
    push = "Avanzar",
    on_my_way = "Voy en camino",
    lets_fight = "Peleemos",
    help = "Ayuda",
    scan_vision = "Scan / necesito visión",
    enemy_missing = "Enemigo desaparecido",
    spotted = "Armas aqu?",
    marker = "Marcador",

    -- Ping descriptions.
    caution_desc = "Deja una marca de precaución; úsala sobre un aliado para pedirle que se retire",
    push_desc = "Indica intención de avanzar",
    on_my_way_desc = "Indica el trayecto actual",
    lets_fight_desc = "Indica intención de pelear en la zona deseada",
    help_desc = "Pide ayuda a los aliados",
    scan_vision_desc = "Pide visión en la zona deseada",
    enemy_missing_desc = "Indica que un enemigo desapareció en la marca",
    spotted_desc = "?salo para marcar un punto con armas",
    marker_desc = "Deja un marcador en blanco",

    -- Wheel.
    no_target = "Sin objetivo",
    distance_units = "%{distance}d unidades",
    help_hold_release = "Mantén y suelta sobre el ping deseado",
    help_click_cancel = "Haz clic para cancelar",
    wheel_slot = "Ranura %{number}d",
    wheel_center = "Centro de la rueda",

    -- Chat.
    chat_ping_marker = "Marcador| (%{location}s)",
    chat_ping_caution = "Precaución| (%{location}s)",
    chat_ping_push = "Avanzar| (%{location}s)",
    chat_ping_on_my_way = "Voy en camino| (%{location}s)",
    chat_ping_lets_fight = "Peleemos| (%{location}s)",
    chat_ping_help = "Ayuda| (%{location}s)",
    chat_ping_scan_vision = "Scan / necesito visión| (%{location}s)",
    chat_ping_enemy_missing = "Enemigo desaparecido| (%{location}s)",
    chat_ping_spotted = "Armas aqu?| (%{location}s)",
    chat_unknown_player = "Desconocido",
    chat_unknown_location = "Ubicación desconocida",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Silenciar pings",
    scoreboard_unmute_pings = "Reactivar pings",

    -- Options: sections.
    section_general = "General",
    section_accessibility = "Accesibilidad",
    section_world3d = "Ping del mundo (3D)",
    section_map2d = "Ping del mapa (2D)",
    section_wheel = "Rueda",
    section_wheel_contents = "Contenido de la rueda",
    section_audio = "Audio",
    section_controls = "Controles",

    -- Options: shared choices.
    choice_none = "Ninguno",
    choice_default = "Predeterminado",
    choice_protanopia = "Protanopia",
    choice_deuteranopia = "Deuteranopia",
    choice_tritanopia = "Tritanopia",
    choice_detailed = "Detallada",
    choice_simplified = "Simplificada",

    -- Options: templates.
    quick_ping = "Ping rápido: %{name}s",
    reset_options = "Restablecer opciones de Pings",
    category_pings = "PINGS",
    map_footer_unbound = "El cursor del mapa no está asignado en las opciones de Pings",
    map_footer_bound = "Pulsa %{key}s para desbloquear la colocación de pings",

    -- Pretty key names.
    key_MouseButton0 = "botón izquierdo",
    key_MouseButton1 = "botón derecho",
    key_MouseButton2 = "botón central",
    key_MouseButton3 = "ratón 4",
    key_MouseButton4 = "ratón 5",

    -- Option labels.
    opt_pings_openWheel = "Abrir rueda de pings",
    opt_pings_mapCursor = "Desbloquear cursor del mapa",
    opt_pings_suppressVanillaPing = "Suprimir el ping oficial en teclas compartidas",
    opt_pings_pingDuration = "Duración del ping (segundos)",
    opt_pings_chatMessages = "Mostrar mensajes de ping en el chat",
    opt_pings_colorblindMode = "Colores de los pings",
    opt_pings_worldShape = "Mostrar marca de oclusión",
    opt_pings_worldIcon = "Mostrar icono del tipo de ping",
    opt_pings_worldName = "Mostrar nombre del jugador",
    opt_pings_worldType = "Mostrar texto del tipo de ping",
    opt_pings_worldDistance = "Mostrar distancia",
    opt_pings_worldLocation = "Mostrar nombre de la ubicación",
    opt_pings_worldScale = "Tamaño del ping en pantalla",
    opt_pings_worldOpacity = "Opacidad del ping en pantalla (%)",
    opt_pings_worldHideOccluded = "Ocultar pings ocluidos",
    opt_pings_mapIcon = "Mostrar icono del ping",
    opt_pings_mapName = "Mostrar nombre del jugador",
    opt_pings_mapOpacity = "Opacidad del ping en el mapa (%)",
    opt_pings_detailedWheelSize = "Tamaño de la rueda detallada",
    opt_pings_simplifiedWheelSize = "Tamaño de la rueda simplificada",
    opt_pings_wheelStyle = "Estilo de rueda en primera persona/comandante",
    opt_pings_wheelCursor = "Usar el cursor del ratón en la rueda de pings",
    opt_pings_wheelOvershoot = "Exceso de selección (%)",
    opt_pings_wheelInverseOvershoot = "Exceso inverso (%)",
    opt_pings_openDelay = "Retardo de apertura de la rueda (segundos)",
    opt_pings_wheelDebugZones = "Depuración: mostrar zonas de la rueda",
    opt_pings_soundVolume = "Volumen de los pings (%)",

    -- Dynamic ping actions.
    attack = "Atacar",
    defend = "Defender",
    pickup = "Recoger",
    weld = "Soldar",
    retreat = "Retirada",
    build_resource_tower = "Construir extractor de recursos",
    build_harvester = "Construir harvester",
    build = "Armar",
    heal = "Curar",
    target_unknown = "Objetivo desconocido",
    chat_attack = "Atacar %{target}s| (%{location}s)",
    chat_attack_health = "Atacar %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Defender %{target}s| (%{location}s)",
    chat_defend_health = "Defender %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Soldar %{target}s| (%{location}s)",
    chat_weld_health = "Soldar %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Retroceder de %{target}s| (%{location}s)",
    chat_retreat_health = "Retroceder de %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Construir extractor de recursos| (%{location}s)",
    chat_build_harvester = "Construir harvester| (%{location}s)",
    chat_pickup = "Recoger %{target}s| (%{location}s)",
    chat_pickup_health = "Recoger %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Armar %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Curar %{target}s| (%{location}s)",
    chat_heal_health = "Curar %{target}s| (%{health}d%%) (%{location}s)",
})
