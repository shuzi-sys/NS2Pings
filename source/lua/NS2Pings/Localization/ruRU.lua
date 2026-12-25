-- NS2Pings localization: ruRU.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "ruRU", {

    -- Ping names.
    caution = "Осторожно",
    push = "Вперёд",
    on_my_way = "Иду",
    lets_fight = "В бой",
    help = "Помощь",
    scan_vision = "Скан / нужна видимость",
    enemy_missing = "Враг пропал",
    spotted = "?????? ?????",
    marker = "Метка",

    -- Ping descriptions.
    caution_desc = "Оставляет метку осторожности; на союзнике просит его отойти",
    push_desc = "Показывает намерение наступать",
    on_my_way_desc = "Показывает текущий маршрут",
    lets_fight_desc = "Показывает намерение сражаться в нужной зоне",
    help_desc = "Просит помощи у союзников",
    scan_vision_desc = "Просит обзор в нужной зоне",
    enemy_missing_desc = "Показывает, что враг исчез у метки",
    spotted_desc = "???????????, ????? ???????? ????? ? ???????",
    marker_desc = "Оставляет пустую метку",

    -- Wheel.
    no_target = "Нет цели",
    distance_units = "%{distance}d ед.",
    help_hold_release = "Удерживайте и отпустите на нужном пинге",
    help_click_cancel = "Нажмите для отмены",
    wheel_slot = "Слот %{number}d",
    wheel_center = "Центр колеса",

    -- Chat.
    chat_ping_marker = "Метка| (%{location}s)",
    chat_ping_caution = "Осторожно| (%{location}s)",
    chat_ping_push = "Вперёд| (%{location}s)",
    chat_ping_on_my_way = "Иду| (%{location}s)",
    chat_ping_lets_fight = "В бой| (%{location}s)",
    chat_ping_help = "Помощь| (%{location}s)",
    chat_ping_scan_vision = "Скан / нужна видимость| (%{location}s)",
    chat_ping_enemy_missing = "Враг пропал| (%{location}s)",
    chat_ping_spotted = "?????? ?????| (%{location}s)",
    chat_unknown_player = "Неизвестно",
    chat_unknown_location = "Неизвестное место",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Отключить пинги",
    scoreboard_unmute_pings = "Включить пинги",

    -- Options: sections.
    section_general = "Общие",
    section_accessibility = "Доступность",
    section_world3d = "Пинг мира (3D)",
    section_map2d = "Пинг карты (2D)",
    section_wheel = "Колесо",
    section_wheel_contents = "Содержимое колеса",
    section_audio = "Звук",
    section_controls = "Управление",

    -- Options: shared choices.
    choice_none = "Нет",
    choice_default = "По умолчанию",
    choice_protanopia = "Протанопия",
    choice_deuteranopia = "Дейтеранопия",
    choice_tritanopia = "Тританопия",
    choice_detailed = "Подробное",
    choice_simplified = "Упрощённое",

    -- Options: templates.
    quick_ping = "Быстрый пинг: %{name}s",
    reset_options = "Сбросить настройки Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Курсор карты не назначен в настройках Pings",
    map_footer_bound = "Нажмите %{key}s, чтобы разблокировать размещение пингов",

    -- Pretty key names.
    key_MouseButton0 = "левая кнопка",
    key_MouseButton1 = "правая кнопка",
    key_MouseButton2 = "средняя кнопка",
    key_MouseButton3 = "мышь 4",
    key_MouseButton4 = "мышь 5",

    -- Option labels.
    opt_pings_openWheel = "Открыть колесо пингов",
    opt_pings_mapCursor = "Разблокировать курсор карты",
    opt_pings_suppressVanillaPing = "Подавлять официальный пинг на общих клавишах",
    opt_pings_pingDuration = "Длительность пинга (секунды)",
    opt_pings_chatMessages = "Показывать сообщения пингов в чате",
    opt_pings_colorblindMode = "Цвета пингов",
    opt_pings_worldShape = "Показывать маркер перекрытия",
    opt_pings_worldIcon = "Показывать значок типа пинга",
    opt_pings_worldName = "Показывать имя отправителя",
    opt_pings_worldType = "Показывать текст типа пинга",
    opt_pings_worldDistance = "Показывать расстояние",
    opt_pings_worldLocation = "Показывать название места",
    opt_pings_worldScale = "Размер пинга на экране",
    opt_pings_worldOpacity = "Непрозрачность пинга на экране (%)",
    opt_pings_worldHideOccluded = "Скрывать перекрытые пинги",
    opt_pings_mapIcon = "Показывать значок пинга",
    opt_pings_mapName = "Показывать имя отправителя",
    opt_pings_mapOpacity = "Непрозрачность пинга на карте (%)",
    opt_pings_detailedWheelSize = "Размер подробного колеса",
    opt_pings_simplifiedWheelSize = "Размер упрощённого колеса",
    opt_pings_wheelStyle = "Стиль колеса от первого лица/командира",
    opt_pings_wheelCursor = "Использовать курсор мыши в колесе пингов",
    opt_pings_wheelOvershoot = "Превышение выделения (%)",
    opt_pings_wheelInverseOvershoot = "Обратное превышение (%)",
    opt_pings_openDelay = "Задержка открытия колеса (секунды)",
    opt_pings_wheelDebugZones = "Отладка: показывать зоны колеса",
    opt_pings_soundVolume = "Громкость пингов (%)",

    -- Dynamic ping actions.
    attack = "Атаковать",
    defend = "Защищать",
    pickup = "Подобрать",
    weld = "Заварить",
    retreat = "Отступить",
    build_resource_tower = "Построить ресурсную башню",
    build_harvester = "Построить харвестер",
    build = "Построить",
    heal = "Лечить",
    target_unknown = "Неизвестная цель",
    chat_attack = "Атаковать %{target}s| (%{location}s)",
    chat_attack_health = "Атаковать %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Защищать %{target}s| (%{location}s)",
    chat_defend_health = "Защищать %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Заварить %{target}s| (%{location}s)",
    chat_weld_health = "Заварить %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Отступить от %{target}s| (%{location}s)",
    chat_retreat_health = "Отступить от %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Построить ресурсную башню| (%{location}s)",
    chat_build_harvester = "Построить харвестер| (%{location}s)",
    chat_pickup = "Подобрать %{target}s| (%{location}s)",
    chat_pickup_health = "Подобрать %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Построить %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Лечить %{target}s| (%{location}s)",
    chat_heal_health = "Лечить %{target}s| (%{health}d%%) (%{location}s)",
})
