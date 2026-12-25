-- NS2Pings localization: bgBG.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "bgBG", {

    -- Ping names.
    caution = "Внимание",
    push = "Настъпление",
    on_my_way = "На път съм",
    lets_fight = "Да се бием",
    help = "Помощ",
    scan_vision = "Сканиране / нужна видимост",
    enemy_missing = "Изчезнал враг",
    spotted = "?????? ???",
    marker = "Маркер",

    -- Ping descriptions.
    caution_desc = "Оставя маркер за внимание; върху съюзник иска оттегляне",
    push_desc = "Показва намерение за настъпление",
    on_my_way_desc = "Показва текущия маршрут",
    lets_fight_desc = "Показва намерение за битка в желаната зона",
    help_desc = "Иска помощ от съюзниците",
    scan_vision_desc = "Иска видимост в желаната зона",
    enemy_missing_desc = "Показва, че враг е изчезнал при маркера",
    spotted_desc = "???????????, ?? ?? ????????? ????? ? ??????",
    marker_desc = "Оставя празен маркер",

    -- Wheel.
    no_target = "Няма цел",
    distance_units = "%{distance}d единици",
    help_hold_release = "Задръжте и отпуснете върху желания пинг",
    help_click_cancel = "Кликнете за отказ",
    wheel_slot = "Слот %{number}d",
    wheel_center = "Център на колелото",

    -- Chat.
    chat_ping_marker = "Маркер| (%{location}s)",
    chat_ping_caution = "Внимание| (%{location}s)",
    chat_ping_push = "Настъпление| (%{location}s)",
    chat_ping_on_my_way = "На път съм| (%{location}s)",
    chat_ping_lets_fight = "Да се бием| (%{location}s)",
    chat_ping_help = "Помощ| (%{location}s)",
    chat_ping_scan_vision = "Сканиране / нужна видимост| (%{location}s)",
    chat_ping_enemy_missing = "Изчезнал враг| (%{location}s)",
    chat_ping_spotted = "?????? ???| (%{location}s)",
    chat_unknown_player = "Неизвестен",
    chat_unknown_location = "Неизвестно място",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Заглуши пинговете",
    scoreboard_unmute_pings = "Включи пинговете",

    -- Options: sections.
    section_general = "Общи",
    section_accessibility = "Достъпност",
    section_world3d = "Пинг на света (3D)",
    section_map2d = "Пинг на картата (2D)",
    section_wheel = "Колело",
    section_wheel_contents = "Съдържание на колелото",
    section_audio = "Звук",
    section_controls = "Управление",

    -- Options: shared choices.
    choice_none = "Няма",
    choice_default = "По подразбиране",
    choice_protanopia = "Протанопия",
    choice_deuteranopia = "Деутеранопия",
    choice_tritanopia = "Тританопия",
    choice_detailed = "Подробно",
    choice_simplified = "Опростено",

    -- Options: templates.
    quick_ping = "Бърз пинг: %{name}s",
    reset_options = "Нулиране на опциите на Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Курсорът на картата не е зададен в настройките на Pings",
    map_footer_bound = "Натиснете %{key}s, за да отключите поставянето на пингове",

    -- Pretty key names.
    key_MouseButton0 = "ляв бутон",
    key_MouseButton1 = "десен бутон",
    key_MouseButton2 = "среден бутон",
    key_MouseButton3 = "мишка 4",
    key_MouseButton4 = "мишка 5",

    -- Option labels.
    opt_pings_openWheel = "Отвори пинг колелото",
    opt_pings_mapCursor = "Отключи курсора на картата",
    opt_pings_suppressVanillaPing = "Потисни официалния пинг на споделените клавиши",
    opt_pings_pingDuration = "Продължителност на пинг (секунди)",
    opt_pings_chatMessages = "Показвай пинг съобщенията в чата",
    opt_pings_colorblindMode = "Цветове на пинговете",
    opt_pings_worldShape = "Показвай маркера за закриване",
    opt_pings_worldIcon = "Показвай иконата на типа пинг",
    opt_pings_worldName = "Показвай името на подателя",
    opt_pings_worldType = "Показвай текста на типа пинг",
    opt_pings_worldDistance = "Показвай разстоянието",
    opt_pings_worldLocation = "Показвай името на мястото",
    opt_pings_worldScale = "Размер на пинг на екрана",
    opt_pings_worldOpacity = "Непрозрачност на пинг на екрана (%)",
    opt_pings_worldHideOccluded = "Скрий закритите пингове",
    opt_pings_mapIcon = "Показвай иконата на пинг",
    opt_pings_mapName = "Показвай името на подателя",
    opt_pings_mapOpacity = "Непрозрачност на пинг на картата (%)",
    opt_pings_detailedWheelSize = "Размер на подробното колело",
    opt_pings_simplifiedWheelSize = "Размер на опростеното колело",
    opt_pings_wheelStyle = "Стил на колелото от първо лице/командир",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "Превишаване на избора (%)",
    opt_pings_wheelInverseOvershoot = "Обратно превишаване (%)",
    opt_pings_openDelay = "Забавяне при отваряне на колелото (секунди)",
    opt_pings_wheelDebugZones = "Дебъг: показвай зоните на колелото",
    opt_pings_soundVolume = "Сила на звука на пинговете (%)",

    -- Dynamic ping actions.
    attack = "Атакувай",
    defend = "Защитавай",
    pickup = "Вземи",
    weld = "Завари",
    retreat = "Отстъпи",
    build_resource_tower = "Построй ресурсна кула",
    build_harvester = "Построй харвестър",
    build = "Построй",
    heal = "Излекувай",
    target_unknown = "Неизвестна цел",
    chat_attack = "Атакувай %{target}s| (%{location}s)",
    chat_attack_health = "Атакувай %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Защитавай %{target}s| (%{location}s)",
    chat_defend_health = "Защитавай %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Завари %{target}s| (%{location}s)",
    chat_weld_health = "Завари %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Отстъпи от %{target}s| (%{location}s)",
    chat_retreat_health = "Отстъпи от %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Построй ресурсна кула| (%{location}s)",
    chat_build_harvester = "Построй харвестър| (%{location}s)",
    chat_pickup = "Вземи %{target}s| (%{location}s)",
    chat_pickup_health = "Вземи %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Построй %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Излекувай %{target}s| (%{location}s)",
    chat_heal_health = "Излекувай %{target}s| (%{health}d%%) (%{location}s)",
})
