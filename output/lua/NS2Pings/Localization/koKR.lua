-- NS2Pings localization: koKR.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

NS2PingsLocale.Register("NS2Pings", "koKR", {

    -- Ping names.
    caution = "주의",
    push = "진격",
    on_my_way = "가는 중",
    lets_fight = "전투",
    help = "도움",
    scan_vision = "스캔 / 시야 필요",
    enemy_missing = "적 실종",
    spotted = "?? ??",
    marker = "마커",

    -- Ping descriptions.
    caution_desc = "주의 마커를 남깁니다. 아군에게 찍으면 후퇴를 요청합니다",
    push_desc = "진격 의사를 나타냅니다",
    on_my_way_desc = "현재 경로를 나타냅니다",
    lets_fight_desc = "지정 지역에서 전투 의사를 나타냅니다",
    help_desc = "아군에게 지원을 요청합니다",
    scan_vision_desc = "지정 지역의 시야를 요청합니다",
    enemy_missing_desc = "마커 지점에서 적이 사라졌음을 나타냅니다",
    spotted_desc = "??? ?? ??? ??? ? ?????",
    marker_desc = "빈 마커를 남깁니다",

    -- Wheel.
    no_target = "대상 없음",
    distance_units = "%{distance}d 단위",
    help_hold_release = "원하는 핑에서 길게 눌렀다 놓으세요",
    help_click_cancel = "클릭하여 취소",
    wheel_slot = "슬롯 %{number}d",
    wheel_center = "휠 중앙",

    -- Chat.
    chat_ping_marker = "마커| (%{location}s)",
    chat_ping_caution = "주의| (%{location}s)",
    chat_ping_push = "진격| (%{location}s)",
    chat_ping_on_my_way = "가는 중| (%{location}s)",
    chat_ping_lets_fight = "전투| (%{location}s)",
    chat_ping_help = "도움| (%{location}s)",
    chat_ping_scan_vision = "스캔 / 시야 필요| (%{location}s)",
    chat_ping_enemy_missing = "적 실종| (%{location}s)",
    chat_ping_spotted = "?? ??| (%{location}s)",
    chat_unknown_player = "알 수 없음",
    chat_unknown_location = "알 수 없는 위치",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "핑 음소거",
    scoreboard_unmute_pings = "핑 음소거 해제",

    -- Options: sections.
    section_general = "일반",
    section_accessibility = "접근성",
    section_world3d = "월드 핑 (3D)",
    section_map2d = "맵 핑 (2D)",
    section_wheel = "휠",
    section_wheel_contents = "휠 내용",
    section_audio = "오디오",
    section_controls = "조작",

    -- Options: shared choices.
    choice_none = "없음",
    choice_default = "기본",
    choice_protanopia = "프로타노피아",
    choice_deuteranopia = "듀테라노피아",
    choice_tritanopia = "트리타노피아",
    choice_detailed = "상세",
    choice_simplified = "간단",

    -- Options: templates.
    quick_ping = "빠른 핑: %{name}s",
    reset_options = "Pings 옵션 초기화",
    category_pings = "PINGS",
    map_footer_unbound = "Pings 설정에서 맵 커서가 지정되지 않았습니다",
    map_footer_bound = "%{key}s를 눌러 핑 배치 잠금 해제",

    -- Pretty key names.
    key_MouseButton0 = "마우스 왼쪽 버튼",
    key_MouseButton1 = "마우스 오른쪽 버튼",
    key_MouseButton2 = "스크롤 버튼",
    key_MouseButton3 = "마우스 4",
    key_MouseButton4 = "마우스 5",

    -- Option labels.
    opt_pings_openWheel = "핑 휠 열기",
    opt_pings_mapCursor = "맵 커서 잠금 해제",
    opt_pings_suppressVanillaPing = "공유 키의 공식 핑 억제",
    opt_pings_pingDuration = "핑 지속 시간(초)",
    opt_pings_chatMessages = "채팅에 핑 메시지 표시",
    opt_pings_colorblindMode = "핑 색상",
    opt_pings_worldShape = "가림 마커 표시",
    opt_pings_worldIcon = "핑 유형 아이콘 표시",
    opt_pings_worldName = "핑 보낸 사람 이름 표시",
    opt_pings_worldType = "핑 유형 텍스트 표시",
    opt_pings_worldDistance = "거리 표시",
    opt_pings_worldLocation = "위치 이름 표시",
    opt_pings_worldScale = "화면 핑 크기",
    opt_pings_worldOpacity = "화면 핑 불투명도(%)",
    opt_pings_worldHideOccluded = "가려진 핑 숨기기",
    opt_pings_mapIcon = "핑 아이콘 표시",
    opt_pings_mapName = "핑 보낸 사람 이름 표시",
    opt_pings_mapOpacity = "맵 핑 불투명도(%)",
    opt_pings_detailedWheelSize = "상세 휠 크기",
    opt_pings_simplifiedWheelSize = "간단 휠 크기",
    opt_pings_wheelStyle = "1인칭/지휘관 휠 스타일",
    opt_pings_wheelCursor = "Use mouse cursor in ping wheel",
    opt_pings_wheelOvershoot = "선택 오버슈트(%)",
    opt_pings_wheelInverseOvershoot = "역방향 오버슈트(%)",
    opt_pings_openDelay = "휠 열기 지연(초)",
    opt_pings_wheelDebugZones = "디버그: 휠 영역 표시",
    opt_pings_soundVolume = "핑 볼륨(%)",

    -- Dynamic ping actions.
    attack = "공격",
    defend = "방어",
    pickup = "줍기",
    weld = "용접",
    retreat = "후퇴",
    build_resource_tower = "자원 타워 건설",
    build_harvester = "하베스터 건설",
    build = "건설",
    heal = "치유",
    target_unknown = "알 수 없는 대상",
    chat_attack = "공격: %{target}s| (%{location}s)",
    chat_attack_health = "공격: %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "방어: %{target}s| (%{location}s)",
    chat_defend_health = "방어: %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "용접: %{target}s| (%{location}s)",
    chat_weld_health = "용접: %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "%{target}s에서 후퇴| (%{location}s)",
    chat_retreat_health = "%{target}s에서 후퇴| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "자원 타워 건설| (%{location}s)",
    chat_build_harvester = "하베스터 건설| (%{location}s)",
    chat_pickup = "줍기: %{target}s| (%{location}s)",
    chat_pickup_health = "줍기: %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "건설 %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "치유 %{target}s| (%{location}s)",
    chat_heal_health = "치유 %{target}s| (%{health}d%%) (%{location}s)",
})
