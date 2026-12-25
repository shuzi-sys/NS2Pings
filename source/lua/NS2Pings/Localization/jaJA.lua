-- NS2Pings localization: jaJA.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "jaJA", {

    -- Ping names.
    caution = "注意",
    push = "進軍",
    on_my_way = "向かっています",
    lets_fight = "戦闘",
    help = "助け",
    scan_vision = "スキャン / 視界が必要",
    enemy_missing = "敵が消えた",
    spotted = "?????",
    marker = "マーカー",

    -- Ping descriptions.
    caution_desc = "注意マーカーを残します。味方に付けると撤退を促します",
    push_desc = "進軍の意思を示します",
    on_my_way_desc = "現在の進路を示します",
    lets_fight_desc = "指定地点で戦う意思を示します",
    help_desc = "味方に援護を求めます",
    scan_vision_desc = "指定地点の視界を求めます",
    enemy_missing_desc = "マーカー地点で敵が消えたことを示します",
    spotted_desc = "?????????????????????",
    marker_desc = "空のマーカーを残します",

    -- Wheel.
    no_target = "ターゲットなし",
    distance_units = "%{distance}d 単位",
    help_hold_release = "希望するピン上で押し続けて離す",
    help_click_cancel = "クリックでキャンセル",
    wheel_slot = "スロット %{number}d",
    wheel_center = "ホイール中央",

    -- Chat.
    chat_ping_marker = "マーカー| (%{location}s)",
    chat_ping_caution = "注意| (%{location}s)",
    chat_ping_push = "進軍| (%{location}s)",
    chat_ping_on_my_way = "向かっています| (%{location}s)",
    chat_ping_lets_fight = "戦闘| (%{location}s)",
    chat_ping_help = "助け| (%{location}s)",
    chat_ping_scan_vision = "スキャン / 視界が必要| (%{location}s)",
    chat_ping_enemy_missing = "敵が消えた| (%{location}s)",
    chat_ping_spotted = "?????| (%{location}s)",
    chat_unknown_player = "不明",
    chat_unknown_location = "不明な場所",
    chat_player_separator = "：",

    -- Scoreboard.
    scoreboard_mute_pings = "ピンをミュート",
    scoreboard_unmute_pings = "ピンのミュートを解除",

    -- Options: sections.
    section_general = "一般",
    section_accessibility = "アクセシビリティ",
    section_world3d = "ワールドピン（3D）",
    section_map2d = "マップピン（2D）",
    section_wheel = "ホイール",
    section_wheel_contents = "ホイール内容",
    section_audio = "オーディオ",
    section_controls = "操作",

    -- Options: shared choices.
    choice_none = "なし",
    choice_default = "デフォルト",
    choice_protanopia = "プロタノピア",
    choice_deuteranopia = "デューテラノピア",
    choice_tritanopia = "トリタノピア",
    choice_detailed = "詳細",
    choice_simplified = "簡易",

    -- Options: templates.
    quick_ping = "クイックピン: %{name}s",
    reset_options = "Pings オプションをリセット",
    category_pings = "PINGS",
    map_footer_unbound = "マップカーソルが Pings 設定で割り当てられていません",
    map_footer_bound = "%{key}s を押してピン配置を解除",

    -- Pretty key names.
    key_MouseButton0 = "左マウスボタン",
    key_MouseButton1 = "右マウスボタン",
    key_MouseButton2 = "スクロールボタン",
    key_MouseButton3 = "マウス 4",
    key_MouseButton4 = "マウス 5",

    -- Option labels.
    opt_pings_openWheel = "ピンホイールを開く",
    opt_pings_mapCursor = "マップカーソルを解除",
    opt_pings_suppressVanillaPing = "共通キーの公式ピンを抑止",
    opt_pings_pingDuration = "ピンの持続時間（秒）",
    opt_pings_chatMessages = "チャットにピンメッセージを表示",
    opt_pings_colorblindMode = "ピンの色",
    opt_pings_worldShape = "遮蔽マーカーを表示",
    opt_pings_worldIcon = "ピンタイプのアイコンを表示",
    opt_pings_worldName = "ピン送信者名を表示",
    opt_pings_worldType = "ピンタイプのテキストを表示",
    opt_pings_worldDistance = "距離を表示",
    opt_pings_worldLocation = "場所名を表示",
    opt_pings_worldScale = "画面ピンのサイズ",
    opt_pings_worldOpacity = "画面ピンの不透明度（%）",
    opt_pings_worldHideOccluded = "遮蔽されたピンを隠す",
    opt_pings_mapIcon = "ピンアイコンを表示",
    opt_pings_mapName = "ピン送信者名を表示",
    opt_pings_mapOpacity = "マップピンの不透明度（%）",
    opt_pings_detailedWheelSize = "詳細ホイールのサイズ",
    opt_pings_simplifiedWheelSize = "簡易ホイールのサイズ",
    opt_pings_wheelStyle = "一人称/指揮官ホイールのスタイル",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "選択のオーバーシュート（%）",
    opt_pings_wheelInverseOvershoot = "逆オーバーシュート（%）",
    opt_pings_openDelay = "ホイールを開く遅延（秒）",
    opt_pings_wheelDebugZones = "デバッグ: ホイールゾーンを表示",
    opt_pings_soundVolume = "ピン音量（%）",

    -- Dynamic ping actions.
    attack = "攻撃",
    defend = "防御",
    pickup = "拾う",
    weld = "溶接",
    retreat = "撤退",
    build_resource_tower = "資源タワーを建設",
    build_harvester = "ハーベスターを建設",
    build = "建設",
    heal = "回復",
    target_unknown = "不明なターゲット",
    chat_attack = "攻撃：%{target}s| (%{location}s)",
    chat_attack_health = "攻撃：%{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "防御：%{target}s| (%{location}s)",
    chat_defend_health = "防御：%{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "溶接：%{target}s| (%{location}s)",
    chat_weld_health = "溶接：%{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "%{target}sから撤退| (%{location}s)",
    chat_retreat_health = "%{target}sから撤退| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "資源タワーを建設| (%{location}s)",
    chat_build_harvester = "ハーベスターを建設| (%{location}s)",
    chat_pickup = "拾う：%{target}s| (%{location}s)",
    chat_pickup_health = "拾う：%{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "建設 %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "回復 %{target}s| (%{location}s)",
    chat_heal_health = "回復 %{target}s| (%{health}d%%) (%{location}s)",
})
