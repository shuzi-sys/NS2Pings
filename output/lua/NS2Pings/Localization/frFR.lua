-- NS2Pings localization: frFR.
-- Generated from the English base; keep keys and %{...} placeholders in sync.
-- STATUS: draft
-- REVIEW: Push, Caution, Let's fight, Enemy missing and Weapons here may need native review.

PingLocale.Register("NS2Pings", "frFR", {

    -- Ping names.
    caution = "Prudence",
    push = "Avancer",
    on_my_way = "J'arrive",
    lets_fight = "Combat",
    help = "Aide",
    scan_vision = "Scan / besoin de vision",
    enemy_missing = "Ennemi disparu",
    spotted = "Armes ici",
    marker = "Marqueur",

    -- Ping descriptions.
    caution_desc = "Laisse une marque de prudence ; utilisez-la sur un allié pour lui demander de partir",
    push_desc = "Indique une intention d'avancer",
    on_my_way_desc = "Indique le trajet actuel",
    lets_fight_desc = "Indique l'intention de combattre dans la zone voulue",
    help_desc = "Demande l'aide des alliés",
    scan_vision_desc = "Demande de la vision dans la zone voulue",
    enemy_missing_desc = "Indique qu'un ennemi a disparu à la marque",
    spotted_desc = "Utilisez pour marquer un emplacement avec des armes",
    marker_desc = "Laisse un marqueur vide",

    -- Wheel.
    no_target = "Pas de cible",
    distance_units = "%{distance}d unités",
    help_hold_release = "Maintenez et relâchez sur le ping voulu",
    help_click_cancel = "Cliquez pour annuler",
    wheel_slot = "Emplacement %{number}d",
    wheel_center = "Centre de la roue",

    -- Chat.
    chat_ping_marker = "Marqueur| (%{location}s)",
    chat_ping_caution = "Prudence| (%{location}s)",
    chat_ping_push = "Avancer| (%{location}s)",
    chat_ping_on_my_way = "J'arrive| (%{location}s)",
    chat_ping_lets_fight = "Combat| (%{location}s)",
    chat_ping_help = "Aide| (%{location}s)",
    chat_ping_scan_vision = "Scan / besoin de vision| (%{location}s)",
    chat_ping_enemy_missing = "Ennemi disparu| (%{location}s)",
    chat_ping_spotted = "Armes ici| (%{location}s)",
    chat_unknown_player = "Inconnu",
    chat_unknown_location = "Lieu inconnu",
    chat_player_separator = ":",

    -- Scoreboard.
    scoreboard_mute_pings = "Désactiver les pings",
    scoreboard_unmute_pings = "Réactiver les pings",

    -- Options: sections.
    section_general = "Général",
    section_accessibility = "Accessibilité",
    section_world3d = "Ping monde (3D)",
    section_map2d = "Ping carte (2D)",
    section_wheel = "Roue",
    section_wheel_contents = "Contenu de la roue",
    section_audio = "Audio",
    section_controls = "Commandes",

    -- Options: shared choices.
    choice_none = "Aucun",
    choice_default = "Par défaut",
    choice_protanopia = "Protanopie",
    choice_deuteranopia = "Deutéranopie",
    choice_tritanopia = "Tritanopie",
    choice_detailed = "Détaillée",
    choice_simplified = "Simplifiée",

    -- Options: templates.
    quick_ping = "Ping rapide : %{name}s",
    reset_options = "Réinitialiser les options de Pings",
    category_pings = "PINGS",
    map_footer_unbound = "Le curseur de carte n'est pas assigné dans les options de Pings",
    map_footer_bound = "Appuyez sur %{key}s pour déverrouiller le placement des pings",

    -- Pretty key names.
    key_MouseButton0 = "bouton gauche",
    key_MouseButton1 = "bouton droit",
    key_MouseButton2 = "bouton central",
    key_MouseButton3 = "souris 4",
    key_MouseButton4 = "souris 5",

    -- Option labels.
    opt_pings_openWheel = "Ouvrir la roue de pings",
    opt_pings_mapCursor = "Déverrouiller le curseur de carte",
    opt_pings_suppressVanillaPing = "Supprimer le ping officiel sur les touches partagées",
    opt_pings_pingDuration = "Durée du ping (secondes)",
    opt_pings_chatMessages = "Afficher les messages de ping dans le chat",
    opt_pings_colorblindMode = "Couleurs des pings",
    opt_pings_worldShape = "Afficher le marqueur d'occlusion",
    opt_pings_worldIcon = "Afficher l'icône du type de ping",
    opt_pings_worldName = "Afficher le nom de l'émetteur",
    opt_pings_worldType = "Afficher le texte du type de ping",
    opt_pings_worldDistance = "Afficher la distance",
    opt_pings_worldLocation = "Afficher le nom du lieu",
    opt_pings_worldScale = "Taille du ping à l'écran",
    opt_pings_worldOpacity = "Opacité du ping à l'écran (%)",
    opt_pings_worldHideOccluded = "Masquer les pings occlus",
    opt_pings_mapIcon = "Afficher l'icône du ping",
    opt_pings_mapName = "Afficher le nom de l'émetteur",
    opt_pings_mapOpacity = "Opacité du ping sur la carte (%)",
    opt_pings_detailedWheelSize = "Taille de la roue détaillée",
    opt_pings_simplifiedWheelSize = "Taille de la roue simplifiée",
    opt_pings_wheelStyle = "Style de roue première personne/commandant",
    opt_pings_wheelCursor = "Utiliser le curseur dans la roue de pings",
    opt_pings_wheelOvershoot = "Dépassement de sélection (%)",
    opt_pings_wheelInverseOvershoot = "Dépassement inversé (%)",
    opt_pings_openDelay = "Délai d'ouverture de la roue (secondes)",
    opt_pings_wheelDebugZones = "Débogage : afficher les zones de la roue",
    opt_pings_soundVolume = "Volume des pings (%)",

    -- Dynamic ping actions.
    attack = "Attaquer",
    defend = "Défendre",
    pickup = "Ramasser",
    weld = "Souder",
    retreat = "Repli",
    build_resource_tower = "Construire une tour de ressources",
    build_harvester = "Construire un harvester",
    build = "Construire",
    heal = "Soigner",
    target_unknown = "Cible inconnue",
    chat_attack = "Attaquer %{target}s| (%{location}s)",
    chat_attack_health = "Attaquer %{target}s| (%{health}d%%) (%{location}s)",
    chat_defend = "Défendre %{target}s| (%{location}s)",
    chat_defend_health = "Défendre %{target}s| (%{health}d%%) (%{location}s)",
    chat_weld = "Souder %{target}s| (%{location}s)",
    chat_weld_health = "Souder %{target}s| (%{health}d%%) (%{location}s)",
    chat_retreat = "Se replier de %{target}s| (%{location}s)",
    chat_retreat_health = "Se replier de %{target}s| (%{health}d%%) (%{location}s)",
    chat_build_resource_tower = "Construire une tour de ressources| (%{location}s)",
    chat_build_harvester = "Construire un harvester| (%{location}s)",
    chat_pickup = "Ramasser %{target}s| (%{location}s)",
    chat_pickup_health = "Ramasser %{target}s| (%{health}d%%) (%{location}s)",
    chat_build = "Construire %{target}s| (%{build}d%%) (%{location}s)",
    chat_heal = "Soigner %{target}s| (%{location}s)",
    chat_heal_health = "Soigner %{target}s| (%{health}d%%) (%{location}s)",
})
