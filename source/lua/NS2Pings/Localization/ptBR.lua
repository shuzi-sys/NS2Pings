-- NS2Pings localization: ptBR.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "ptBR", {

    -- Ping names.
    caution = "Cuidado",
    push = "Avançar",
    on_my_way = "Estou a caminho",
    lets_fight = "Vamos lutar",
    help = "Ajuda",
    scan_vision = "Scan / preciso de visão",
    enemy_missing = "Inimigo desaparecido",
    spotted = "Armas aqui",
    marker = "Marcador",

    -- Ping descriptions.
    caution_desc = "Deixa uma marca de cuidado; use em um aliado para pedir que ele saia",
    push_desc = "Indica intenção de avançar",
    on_my_way_desc = "Indica o trajeto atual",
    lets_fight_desc = "Indica intenção de lutar na zona desejada",
    help_desc = "Pede ajuda aos aliados",
    scan_vision_desc = "Pede visão na zona desejada",
    enemy_missing_desc = "Indica que um inimigo desapareceu na marca",
    spotted_desc = "Use para marcar um local com armas",
    marker_desc = "Deixa um marcador vazio",

    -- Wheel.
    no_target = "Sem alvo",
    distance_units = "%{distance}d unidades",
    help_hold_release = "Segure e solte sobre o ping desejado",
    help_click_cancel = "Clique para cancelar",
    wheel_slot = "Espaço %{number}d",
    wheel_center = "Centro da roda",

    -- Chat.
    chat_ping_marker = "Marcador| (%{location}s)",
    chat_ping_caution = "Cuidado| (%{location}s)",
    chat_ping_push = "Avançar| (%{location}s)",
    chat_ping_on_my_way = "Estou a caminho| (%{location}s)",
    chat_ping_lets_fight = "Vamos lutar| (%{location}s)",
    chat_ping_help = "Ajuda| (%{location}s)",
    chat_ping_scan_vision = "Scan / preciso de visão| (%{location}s)",
    chat_ping_enemy_missing = "Inimigo desaparecido| (%{location}s)",
    chat_ping_spotted = "Armas aqui| (%{location}s)",
    chat_unknown_player = "Desconhecido",
    chat_unknown_location = "Local desconhecido",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Silenciar pings",
    scoreboard_unmute_pings = "Reativar pings",

    -- Options: sections.
    section_general = "Geral",
    section_accessibility = "Acessibilidade",
    section_world3d = "Ping do mundo (3D)",
    section_map2d = "Ping do mapa (2D)",
    section_wheel = "Roda",
    section_wheel_contents = "Conteúdo da roda",
    section_audio = "Áudio",
    section_controls = "Controles",

    -- Options: shared choices.
    choice_none = "Nenhum",
    choice_default = "Padrão",
    choice_protanopia = "Protanopia",
    choice_deuteranopia = "Deuteranopia",
    choice_tritanopia = "Tritanopia",
    choice_detailed = "Detalhada",
    choice_simplified = "Simplificada",

    -- Options: templates.
    quick_ping = "Ping rápido: %{name}s",
    reset_options = "Redefinir opções de Pings",
    category_pings = "PINGS",
    map_footer_unbound = "O cursor do mapa não está atribuído nas opções de Pings",
    map_footer_bound = "Pressione %{key}s para liberar a colocação de pings",

    -- Pretty key names.
    key_MouseButton0 = "botão esquerdo",
    key_MouseButton1 = "botão direito",
    key_MouseButton2 = "botão central",
    key_MouseButton3 = "botão 4",
    key_MouseButton4 = "botão 5",

    -- Option labels.
    opt_pings_openWheel = "Abrir roda de pings",
    opt_pings_mapCursor = "Liberar cursor do mapa",
    opt_pings_suppressVanillaPing = "Suprimir o ping oficial em teclas compartilhadas",
    opt_pings_pingDuration = "Duração do ping (segundos)",
    opt_pings_chatMessages = "Mostrar mensagens de ping no chat",
    opt_pings_colorblindMode = "Cores dos pings",
    opt_pings_worldShape = "Mostrar marcador de oclusão",
    opt_pings_worldIcon = "Mostrar ícone do tipo de ping",
    opt_pings_worldName = "Mostrar nome de quem pingou",
    opt_pings_worldType = "Mostrar texto do tipo de ping",
    opt_pings_worldDistance = "Mostrar distância",
    opt_pings_worldLocation = "Mostrar nome do local",
    opt_pings_worldScale = "Tamanho do ping na tela",
    opt_pings_worldOpacity = "Opacidade do ping na tela (%)",
    opt_pings_worldHideOccluded = "Ocultar pings ocluídos",
    opt_pings_mapIcon = "Mostrar ícone do ping",
    opt_pings_mapName = "Mostrar nome de quem pingou",
    opt_pings_mapOpacity = "Opacidade do ping no mapa (%)",
    opt_pings_detailedWheelSize = "Tamanho da roda detalhada",
    opt_pings_simplifiedWheelSize = "Tamanho da roda simplificada",
    opt_pings_wheelStyle = "Estilo da roda em primeira pessoa/comandante",
    opt_pings_wheelCursor = "Usar o cursor do mouse na roda de pings",
    opt_pings_wheelOvershoot = "Excesso de seleção (%)",
    opt_pings_wheelInverseOvershoot = "Excesso inverso (%)",
    opt_pings_openDelay = "Atraso para abrir a roda (segundos)",
    opt_pings_wheelDebugZones = "Depuração: mostrar zonas da roda",
    opt_pings_soundVolume = "Volume dos pings (%)",

    -- Dynamic ping actions.
    attack = "Atacar",
    defend = "Defender",
    pickup = "Pegar",
    weld = "Soldar",
    retreat = "Recuar",
    build_resource_tower = "Construir torre de recursos",
    build_harvester = "Construir harvester",
    build = "Construir",
    heal = "Curar",
    target_unknown = "Alvo desconhecido",
    chat_attack = "Atacar %{target}s| (%{location}s)",
    chat_attack_health = "Atacar %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Defender %{target}s| (%{location}s)",
    chat_defend_health = "Defender %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Soldar %{target}s| (%{location}s)",
    chat_weld_health = "Soldar %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Recuar de %{target}s| (%{location}s)",
    chat_retreat_health = "Recuar de %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Construir torre de recursos| (%{location}s)",
    chat_build_harvester = "Construir harvester| (%{location}s)",
    chat_pickup = "Pegar %{target}s| (%{location}s)",
    chat_pickup_health = "Pegar %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Construir %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Curar %{target}s| (%{location}s)",
    chat_heal_health = "Curar %{target}s| (%{health}d%%) (%{location}s)",
})
