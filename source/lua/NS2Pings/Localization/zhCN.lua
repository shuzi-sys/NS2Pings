-- NS2Pings localization: Simplified Chinese (zhCN).
--
-- Uses the game's zhCN terminology where possible: "标记" for marker,
-- "扫描" for scan, "屏蔽/解除屏蔽" for mute/unmute.
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here have no exact
-- vanilla equivalent; confirm them with a native reviewer.

NS2PingsLocale.Register("NS2Pings", "zhCN", {

    -- Ping names.
    caution = "小心",
    push = "推进",
    on_my_way = "正在前往",
    lets_fight = "开战",
    help = "求助",
    scan_vision = "扫描 / 需要视野",
    enemy_missing = "敌人失踪",
    spotted = "?????",
    marker = "标记",

    -- Ping descriptions.
    caution_desc = "留下小心标记；对准队友表示请其离开",
    push_desc = "表示推进意图",
    on_my_way_desc = "表示当前行进路线",
    lets_fight_desc = "表示在目标区域开战的意图",
    help_desc = "请求队友支援",
    scan_vision_desc = "请求在目标区域提供视野",
    enemy_missing_desc = "表示标记处的敌人已消失",
    spotted_desc = "??????????",
    marker_desc = "留下一个空白标记",

    -- Wheel.
    no_target = "无目标",
    distance_units = "%{distance}d 单位",
    help_hold_release = "按住并在目标位置松开",
    help_click_cancel = "点击取消",
    wheel_slot = "轮盘槽位 %{number}d",
    wheel_center = "轮盘中心",

    -- Chat.
    chat_ping_marker = "标记| (%{location}s)",
    chat_ping_caution = "小心| (%{location}s)",
    chat_ping_push = "推进| (%{location}s)",
    chat_ping_on_my_way = "正在前往| (%{location}s)",
    chat_ping_lets_fight = "开战| (%{location}s)",
    chat_ping_help = "求助| (%{location}s)",
    chat_ping_scan_vision = "扫描 / 需要视野| (%{location}s)",
    chat_ping_enemy_missing = "敌人失踪| (%{location}s)",
    chat_ping_spotted = "?????| (%{location}s)",
    chat_unknown_player = "未知",
    chat_unknown_location = "未知位置",
    chat_player_separator = "：",

    -- Scoreboard.
    scoreboard_mute_pings = "屏蔽 ping",
    scoreboard_unmute_pings = "解除屏蔽 ping",

    -- Options: sections.
    section_general = "常规",
    section_accessibility = "辅助功能",
    section_world3d = "世界 ping（3D）",
    section_map2d = "地图 ping（2D）",
    section_wheel = "轮盘",
    section_wheel_contents = "轮盘内容",
    section_audio = "音频",
    section_controls = "控制",

    -- Options: shared choices.
    choice_none = "无",
    choice_default = "默认",
    choice_protanopia = "红色盲",
    choice_deuteranopia = "绿色盲",
    choice_tritanopia = "蓝色盲",
    choice_detailed = "详细",
    choice_simplified = "简化",

    -- Options: templates.
    quick_ping = "快速 ping：%{name}s",
    reset_options = "重置 Pings 选项",
    category_pings = "PINGS",
    map_footer_unbound = "地图光标未在 Pings 设置中绑定",
    map_footer_bound = "按 %{key}s 解锁以放置 ping",

    -- Pretty key names.
    key_MouseButton0 = "鼠标左键",
    key_MouseButton1 = "鼠标右键",
    key_MouseButton2 = "鼠标中键",
    key_MouseButton3 = "鼠标 4",
    key_MouseButton4 = "鼠标 5",

    -- Option labels.
    opt_pings_openWheel = "打开 ping 轮盘",
    opt_pings_mapCursor = "解锁地图光标",
    opt_pings_suppressVanillaPing = "在共用按键上屏蔽官方 ping",
    opt_pings_pingDuration = "ping 持续时间（秒）",
    opt_pings_chatMessages = "在聊天中显示 ping 消息",
    opt_pings_colorblindMode = "ping 颜色",
    opt_pings_worldShape = "显示遮挡标记",
    opt_pings_worldIcon = "显示 ping 类型图标",
    opt_pings_worldName = "显示发送者名称",
    opt_pings_worldType = "显示 ping 类型文字",
    opt_pings_worldDistance = "显示距离",
    opt_pings_worldLocation = "显示位置名称",
    opt_pings_worldScale = "屏幕 ping 大小",
    opt_pings_worldOpacity = "屏幕 ping 不透明度（%）",
    opt_pings_worldHideOccluded = "隐藏被遮挡的 ping",
    opt_pings_mapIcon = "显示 ping 图标",
    opt_pings_mapName = "显示发送者名称",
    opt_pings_mapOpacity = "地图 ping 不透明度（%）",
    opt_pings_detailedWheelSize = "详细轮盘大小",
    opt_pings_simplifiedWheelSize = "简化轮盘大小",
    opt_pings_wheelStyle = "第一人称/指挥官轮盘样式",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "选择超出范围（%）",
    opt_pings_wheelInverseOvershoot = "反向超出范围（%）",
    opt_pings_openDelay = "轮盘打开延迟（秒）",
    opt_pings_wheelDebugZones = "调试：显示轮盘区域",
    opt_pings_soundVolume = "ping 音量（%）",

    -- Dynamic ping actions.
    attack = "攻击",
    defend = "防守",
    pickup = "拾取",
    weld = "焊接",
    retreat = "撤退",
    build_resource_tower = "建造资源塔",
    build_harvester = "建造采集器",
    build = "建造",
    heal = "治疗",
    target_unknown = "未知目标",
    chat_attack = "攻击%{target}s| (%{location}s)",
    chat_attack_health = "攻击%{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "防守%{target}s| (%{location}s)",
    chat_defend_health = "防守%{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "焊接%{target}s| (%{location}s)",
    chat_weld_health = "焊接%{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "撤离%{target}s| (%{location}s)",
    chat_retreat_health = "撤离%{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "建造资源塔| (%{location}s)",
    chat_build_harvester = "建造采集器| (%{location}s)",
    chat_pickup = "拾取%{target}s| (%{location}s)",
    chat_pickup_health = "拾取%{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "建造 %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "治疗 %{target}s| (%{location}s)",
    chat_heal_health = "治疗 %{target}s| (%{health}d%%) (%{location}s)",
})
