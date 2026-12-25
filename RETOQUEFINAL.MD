# RETOQUEFINAL

> Documento vivo de la limpieza 1.0 de **NS2Pings** (`NewMod`).
>
> - **a** describe el estado del mod (diagnóstico previo y arquitectura).
> - **b** registra las decisiones tomadas, el orden de implementación y las convenciones de nombres.
> - **c** registra el estado actual de la limpieza (se actualiza al completar cada etapa).
> - Toda modificación de código o de decisión debe registrarse al pie, en `Registro de cambios`, indicando el motivo.
> - El orden de las etapas es obligatorio: no se actualizan archivos que se eliminan en una etapa anterior y nada se renombra antes de tiempo.

## a - Estado actual del mod

### Inventario y carga

- `NewMod/source/lua`: 46 archivos (45 `.lua` + `entry/NS2Pings.entry`), 9.290 líneas Lua. De ellas, 6.363 son lógica no-locale y 2.927 son datos de localización.
- `NewMod/output`: espejo publicable de `source` (45 `.lua` + `entry` + assets UI). Los Lua estaban sincronizados; los assets UI divergían en `testexample.*` y `ping_icon_caution - 副本.dds`.
- `NewMod/tools/validate_localization.py`: validador de locales (314 líneas) que usa el `lua51.dll` del juego.
- Documentación existente: `NewMod/README.md`, `TRANSLATORS.md`, `Drawings/README.md`, `ANALISIS_ANCLAJE_PINGS_MAPA.md`, `HALLAZGOS.md`, `HALLAZGOS_DIBUJO_MAPA_GRANDE.md`, `NS2_ModsTab_Custom_Options_Integration.md`, `NS2_Scoreboard_HoverMenu_Nicknames_Implementation.md`.
- `GUIPingWheel.lua` concentra 2.719 líneas (43% de la lógica no-locale).

### Flujo de ejecución

```text
.entry
  ├─ FileHooks (antes de cargar los archivos del juego)
  │    ├─ ModsMenuData_Post   -> registra categoría PINGS (sólo datos)
  │    ├─ GUIRequestMenu_Post -> suprime ping vanilla a pie (token de 1 evento)
  │    ├─ Commander_Ping_Post -> suprime ping vanilla de comandante (mismo token)
  │    └─ GUIScoreboard_Post  -> agrega botón "Mute pings" al hover menu
  ├─ Shared (cliente y servidor)
  │    ├─ PingActionDefs (clasificación y acciones, compartida)
  │    └─ SharedEntry    (mensajes NS2PingsPing / NS2PingsPingShow)
  ├─ Server
  │    └─ ServerEntry    (valida, rate-limit 3 tokens/6s, resuelve acción, emite a equipo+espectadores)
  └─ Client
       └─ ClientEntry    (crea GUIScriptSingle: GUIPingWheel + GUIPingDisplay cuando hay local player)
            ├─ GUIPingWheel   (rueda 3D / comandante / mapa, input, cursor, selección, quick pings)
            └─ GUIPingDisplay (recibe Show -> mundo 3D + minimapa + chat + sonido)
```

### Quién es dueño de qué (estado inicial)

| Archivo | Responsabilidad | Cómo lo implementa (simplificado) |
|---|---|---|
| `PingActionDefs.lua` | Clasificar entidad objetivo y resolver acción (`attack`, `defend`, `pickup`, `weld`, `build`, etc.) | `NS2PingsGetTargetInfo` arma categoría/health/build; `NS2PingsResolvePingAction` cruza tipo de ping + categoría; `NS2PingsActionVisuals` define label/icon/color. |
| `PingLabels.lua` | Nombres, tipos, colores, paletas colorblind, iconos | Tablas `colors/icons/colorblindPalettes`; `GetPingIconSpec`, `GetPingIconColor`, `GetActionVisual`, `GetColor`; `FitIconSize`. |
| `PingConfigDefs.lua` | Esquema de opciones para menú y defaults | `sections`, `MakeSlots()`, `controls`; `allEntries`, `optionByKey`, `keybindByAction`; `SlotValueToType`. |
| `PingConfig.lua` | Lectura de opciones en juego | `GetOptionValue` despacha a `Client.GetOption*`; getters con clamp (`GetPingDuration`, `GetColorblindMode`, `GetWheelCursorMode`, etc.); `GetPingColor` delega a `PingLabels`. |
| `ModsMenuData_Post.lua` | Registrar categoría PINGS en Options→Mods | Post-hook de `ModsMenuData.lua`; crea widgets `OP_TT_*` y botón reset; todo es datos, sin GUI. |
| `ClientEntry.lua` | Crear scripts de UI | Hooks `LocalPlayerChanged` + fallback `UpdateClient`; `CreateGUIScriptSingle` para wheel y display. |
| `GUIPingWheel.lua` | Toda la interacción de ping | Captura contexto y target → proyecta/layout → `SendKeyEvent` decide abrir/cerrar/seleccionar/cancelar → `Update` mantiene latch, poll, selección y hover sound. |
| `PingUISounds.lua` | Sonidos de hover/open de la UI | `hoverEvents/openEvents` por equipo; cachea con `PrecacheAsset`; `PlayHover/PlayOpen` con throttle 30 ms. |
| `NS2PingsVanillaPing.lua` | Evitar el ping oficial cuando el wheel usa la misma tecla | Token de un solo evento (`SuppressNext`/`ShouldSuppress`) consumido por los dos post-hooks. |
| `GUIPingDisplay.lua` | Recibir `NS2PingsPingShow` y dibujar el ping | Hook único en VM; `CreatePingItems` arma items; `Update` calcula distancia, opacidad, escala, LOS y clamped screen pos; dispara chat, sonido y minimapa. |
| `PingMinimapMarkers.lua` | Marcadores anclados al mapa | Hijo de `minimap.minimap`, layer 5; `PlotToMap` cada frame; stencil/escala; reconcilia instancias (minimap, big map, zoom marine). |
| `PingSounds.lua` | Sonido posicional al recibir ping | `Precache` resuelve índice; `Play` crea `Client.CreateSoundEffect`, setea coords/posicional/distancias/volumen. |
| `NS2PingsChat.lua` + `PingChatStrings.lua` | Chat de pings | `BuildMessage` arma texto y separa con `|` el sufijo blanco; `AppendSuffix` crea text item aparte; `PingChatStrings` mapea claves viejas a `NS2PingsLocale`. |
| `NS2PingsMute.lua` + `GUIScoreboard_Post.lua` | Mute local de pings de un jugador | Tres sets locales (clientIndex/steamId/entityId); `IsMessageMuted` filtra en `OnPingShowMessage`; botón agregado al hover menu vanilla. |
| `Localization.lua` + 20 locales | i18n | `NS2PingsLocale.Get` con fallback a `enUS` y luego a la key; valida placeholders; carga sólo enUS + idioma activo. |
| `tools/validate_localization.py` | Validación de locales | Usa el `lua51.dll` del juego; verifica paridad de claves, placeholders, `|` en chat, labels de opciones, UTF-8 sin BOM. |
| `PingProbe.lua`, `PingProjectionProbe.lua` | Diagnóstico histórico | Sin uso en producción (eliminados en Etapa A). |

### Diagnóstico inicial (a)

#### a) Lógica duplicada y extensiones innecesarias

**Código muerto o de diagnóstico**

| Elemento | Evidencia |
|---|---|
| `PingProbe.lua` (141 líneas) | No lo referencia nadie; el propio comentario dice “Unreferenced since Step 2”. |
| `PingProjectionProbe.lua` (262 líneas) + `kUseProjectionProbe` en `ClientEntry.lua` | Sólo se activa editando el código; es el probe de la fase 0. |
| `Player_Client.Lua` (0 bytes) | Archivo vacío, todavía trackeado en git. |
| `GUIPingWheel.kMapFooterText` | Constante definida y nunca leída (el texto real sale de `PingConfig.GetMapFooterText`). |
| `GUIPingDisplay.kPingKindAir` | Definida y nunca usada (`world` y `entity` sí). |
| `PingConfigDefs.typeKeys` / `typeByKey` | Re-exportadas desde `PingLabels`; no las lee nadie. |
| `ping.colorKey` (en `GUIPingDisplay.CreatePingItems`) | Se asigna y nunca se lee. |
| `NS2Pings_MapCursorActive` | Global que se escribe en 4 lugares y no se lee en ningún lado. |
| `PingSounds.GetDefaultFile` | Inalcanzable: las 9 definiciones tienen `file`. |

**Duplicación entre archivos**

- Helpers repetidos: `DebugPrint` (8 archivos), `FormatTime` (3), `FormatVector` (4), `CheckPingIcon` (2, ambos usan el mismo `NS2PingsIconStatus` global), `GetScaledTextHeight/Width` (2), `GetPlayerClassLabel` (2), `GetTeamColor` (2).
- `ClientEntry.lua`: `TryCreateScript` y `TryCreateDisplayScript` son casi idénticos (~70 líneas duplicadas); `CleanupFallback` sólo envuelve `RemoveUpdateFallbackHook`.
- `ModsMenuData_Post.lua`: `CreateCheckboxEntry`, `CreateSliderEntry`, `CreateDropdownEntry`, `CreateKeybindEntry` repiten la misma estructura; `SetOptionToDefault` vuelve a mapear tipos que `PingConfig` ya mapea.
- `PingActionDefs.lua`: el `colorKey` efectivo se recalcula en tres lugares distintos (`NS2PingsActionVisuals`, `PingLabels.GetActionVisual`, `PingLabels.GetPingIconSpec`), con casos especiales para `defend`, `pickup` y resource points. Es la fuente más probable de que icono y chat se desincronicen.
- `NS2PingsChat.GetPingColor` y `GUIPingDisplay.GetPingIconColor` son wrappers de una línea sobre `PingConfig.GetPingColor`.

**Duplicación dentro de un mismo archivo**

- `GUIPingWheel.lua` (2.719 líneas): las 4 adquisiciones de target (`AcquirePingTarget`, `AcquireCommanderPingTarget`, `AcquireCommanderMinimapPingTarget`, `AcquireMapPingTarget`) repiten el armado de `self.pingTarget` y el bloque de log `PINGTARGET`; `Show/HideMapCursor` y `Show/HideWheelCursor` duplican ownership del cursor; `UpdateMapPingMarker` y `UpdatePingTargetMarker` repiten posicionar/ocultar; logs inline extensos (`PINGTARGET_TRACES`, `WHEEL`, `PINGTARGET_DEBUG`).
- `PingSounds.lua`: las 9 entradas de `definitions` repiten exactamente los mismos `file/volume/minDistance/maxDistance`; se generan desde una tabla base y las claves de tipo.
- `PingLabels.lua` y `PingActionDefs.lua` definen los mismos tipos de ping dos veces (`NS2PingsPingType` y `PingLabels.typeByKey/keyByType/sectorKeys`); `ServerEntry.lua` vuelve a hardcodear `kPingTypeMin/Max=0/8` y los `kKind*` en lugar de usar las tablas compartidas.

**Datos desactualizados**

- `ServerEntry.lua` línea 4 decía “token bucket (max 5, one token every 2 seconds)”, pero las constantes reales son `kPingBucketMax = 3` y `kPingBucketRegenInterval = 6`.
- `PingConfig.lua` tiene ~30 getters de una línea; no es un problema funcional, se mantienen por legibilidad.

#### b) Propuesta de reorganización y compactación

- Núcleo común `PingUtil.lua` (~60 líneas): `DebugPrint`, `FormatTime`, `FormatVector`, `CheckPingIcon` (con cache global una sola vez), `GetScaledTextHeight/Width`, `GetPlayerClassLabel`.
- Dividir `GUIPingWheel.lua` en 3 archivos manteniendo la clase global `GUIPingWheel` en `GUIPingWheel.lua`: `PingWheelTargeting.lua` (~600 líneas), `PingWheelView.lua` (~550 líneas) y `GUIPingWheel.lua` (~1.300–1.500 líneas).
- Unificar la resolución visual de acciones en `PingLabels`: una función que dado `(action, teamType, targetTechId)` devuelva `{labelKey, iconSpec, colorKey, tintKey}` para icono y chat.
- Simplificar duplicados seguros en `ClientEntry`, `ModsMenuData_Post`, `ServerEntry`, `PingSounds`, tablas de tipos y ownership de cursor.
- No tocar: los 20 locales (datos), el esquema de red de `SharedEntry`, los 4 post-hooks, la separación `PingSounds`/`PingUISounds` y no fusionar archivos sólo para tener menos archivos.
- Ahorro seguro estimado: 900–1.300 líneas (~15–20% de la lógica) sin cambiar comportamiento.

#### c) Comentarios remanentes de desarrollo

No hay comentarios en el Lua del mod que hablen de “el usuario”; las únicas menciones están en 3 documentos genéricos. Sí hay comentarios de fase obsoletos: “Step 2/Step 0/Step 3/Step (d1)/Step (c)/(g)” en `ClientEntry`, `GUIPingDisplay`, `GUIPingWheel`, `SharedEntry`, `ServerEntry`; “Provisional/Provisional tuning” en `GUIPingDisplay`; “Old flat square/historical layout” en `GUIPingDisplay`; “DEBUG: temporary visualization… Remove this block” en `GUIPingWheel`; “for now… added later” en `GUIPingWheel`; “TEMP/Provisional” en `PingSounds`; “placeholder” en `PingUISounds`; “temporarily” en `PingActionDefs`; “testing hook is no longer needed” en `GUIScoreboard_Post`; `NewMod/README.md` con “Configuration: Todo” y roadmap ya implementado; docs raíz con afirmaciones viejas (p. ej. `HALLAZGOS.md` §6 y la fórmula de fade en `ANALISIS...`).

#### d) Plan de `AGENTS.md`

Al finalizar la limpieza, `NewMod/AGENTS.MD` (≤60 líneas, techo duro 70) contiene: propósito, reglas permanentes, cómo carga NS2 (entry/VMs/FileHooks/config/input/red/mapa), mapa corto de ownership y lectura obligatoria de sub-docs en `NewMod/docs/`: `LOADING_HOOKS_NETWORK.md`, `WHEEL_AND_CURSOR.md`, `DISPLAY_AND_MAPS.md`, `CONFIG_AND_I18N.md`, `CODE_MAP.md`, `TRANSLATORS.md`. Mientras dure la limpieza, `AGENTS.MD` sólo muestra el aviso de etapa de limpieza y apunta a este archivo.

### Extra 1 — Colorblind (estado inicial y auditoría)

- Modos: 0 Default, 1 Protanopia, 2 Deuteranopia, 3 Tritanopia (`PingConfigDefs`); clamp 0..3 en `PingConfig.GetColorblindMode`.
- `PingConfig.GetPingColor(key)` → `PingLabels.GetColor(key, mode)` aplica en iconos del mundo, rueda, minimapa y chat. Forma/marker usan color de equipo por diseño.
- Claves base (`PingLabels.colors`): `spotted, caution, enemy_missing, help, lets_fight, on_my_way, push, scan_vision, pickup`.
- Las 3 paletas tienen las 8 claves de tipos de ping; `marker`/`team` quedan fuera por diseño. Acciones mapean a claves existentes (`attack→caution`, `defend→push` pero `GetActionVisual` lo pisa a `help`, `build→help`, `weld/heal→help`, `retreat→push`).
- Fallback: `palette[key] or PingLabels.colors[key]`; clave desconocida → blanco. No crashea.
- Problemas iniciales: `protanopia` y `deuteranopia` eran idénticas; `pickup` faltaba en las 3 paletas y `PingLabels.GetPingIconColor` con `tintKey == "pickup"` llamaba `PingLabels.GetColor("pickup")` sin modo (el chat de pickup usa `help`, que sí es colorblind-aware); `retreat` usa `push`; sin validación automática de cobertura de paletas.
- Auditoría numérica (Machado 2009 al 100%, CIELAB + ΔE2000) — conclusión: **la convención es apropiada**; las paletas específicas mejoran mucho respecto al default en sus condiciones objetivo y la redundancia icono/etiqueta/posición ayuda. Protanopia y deuteranopia pueden compartir paleta; no hace falta forzar colores distintos. El único hueco funcional es `pickup` (se corrige en Etapa B).

| Condición | Default (peor par) | Paleta específica (peor par) |
|---|---|---|
| Protanopia | `push/scan_vision` ΔE00 ≈ 3.3; `enemy_missing/help` ≈ 5.3 | mín ≈ 12.3 (`push/on_my_way`) |
| Deuteranopia | `spotted/pickup` ≈ 9.4; `push/scan_vision` ≈ 10.6 | mín ≈ 7.0 (`push/on_my_way`), luego `scan_vision/spotted` ≈ 9.9 |
| Tritanopia | `help/on_my_way` ≈ 9.0 | mín ≈ 8.7 (`on_my_way/enemy_missing`), luego ≥ 14.9 |

### Extra 2 — Localización (estado inicial)

- 20 idiomas, 115 claves cada uno, paridad total con `enUS`; placeholders y `|` de chat correctos; el validador terminaba con exit 0 y warnings esperados.
- Problemas iniciales: `opt_pings_wheelCursor` sin traducir en 19 idiomas; `spotted`/`spotted_desc`/`chat_ping_spotted` con `?` literales en 14 locales (en `bgBG, jaJA, koKR, ruRU, zhCN` todo son `?`); `marker` y `chat_ping_marker` sin traducir en `hrHR`/`rsRS`; `key_MouseButton3/4` en inglés en `itIT`/`ptBR`/`roRO`; ningún locale con `STATUS: reviewed`.
- El validador no detecta corrupción por `?` ni trata como error una opción `opt_*` sin traducir.

### Extra 3 — Git / release / whitelist (estado inicial)

- `NewMod/.git/info/exclude` contenía `lua`: sólo 10 de 45 Lua de `source/lua/NS2Pings` estaban trackeados; faltaban `PingConfigDefs`, `PingConfig`, `PingActionDefs`, `PingSounds`, `PingUISounds`, `NS2PingsChat`, `PingChatStrings`, `PingMinimapMarkers`, `NS2PingsMute`, `NS2PingsVanillaPing`, los 4 `*_Post.lua` y toda `Localization/` (y sus espejos en `output/`).
- `HEAD == origin/main` en `e596b89`; árbol limpio salvo `NS2pings.lnk` sin trackear.
- Assets basura: `source/ui/ping_icon_caution - 副本.dds`, `source/ui/testexample.dds`, `output/ui/testexample.png`; `PingProbe.lua`, `PingProjectionProbe.lua`, `Player_Client.Lua` también se publicaban en `output/`.
- `mod.settings`: ASCII puro, newline final, `image = "images/steamhero.jpg"` (512×512), `publish_id = 3849514189`, `visibility = "public"`. Sin campo `version`.
- Whitelist: trámite externo; no hay cola local en LaunchPad. No se gestiona desde el repo.

## b - Decisiones tomadas

### Aprobado por el usuario

| Tema | Decisión |
|---|---|
| Código muerto y diagnóstico | Aprobado remover todo lo listado en `a`. Las duplicaciones entre archivos que sean código útil se definen una única vez en un solo lugar y se actualizan las referencias; las duplicaciones internas se limpian con la misma premisa. Comentarios del token bucket de `ServerEntry` deben actualizarse. |
| Etapa de borrado | Se realiza en su propia etapa (Etapa A): primero se borra, el usuario compila el plugin y verifica en juego que nada se rompió; recién después se pasa a la siguiente etapa. |
| Núcleo común | `PingUtil.lua` aprobado. |
| División de `GUIPingWheel` | Aprobada (`PingWheelTargeting.lua`, `PingWheelView.lua`, `GUIPingWheel.lua`). |
| Resolución visual de acciones | Aprobada la unificación en `PingLabels`. |
| Duplicados seguros | Aprobada la simplificación (`ClientEntry`, `ModsMenuData_Post`, `PingSounds`, `ServerEntry`, ownership de cursor, tablas de tipos, etc.). |
| Comentarios | Aprobada la modificación/limpieza de comentarios (Etapa B, dentro de cada archivo tocado). |
| `AGENTS.md` y sub-docs | Aprobado el plan de `AGENTS.md` (≤60 líneas, techo 70) y los sub-docs de lectura obligatoria. |
| Convención de nombres | **Todas las convenciones de nombres de archivos y funciones deben unificarse** para que la lectura no tropiece con nombres inconsistentes (ver sección siguiente). |
| Extra 1 (colorblind) | Determinar si la convención elegida es apropiada. No importa que los colores se dupliquen; importa que las personas objetivo puedan distinguirlos. |
| Extra 2 (localización) | Aprobada la corrección de `opt_pings_wheelCursor`. Aprobada la traducción de `marker` y `chat_ping_marker` en `hrHR` y `rsRS`. Aprobada la traducción de `key_MouseButton3/4` en `itIT`, `ptBR` y `roRO`. **No es necesario corregir los `?`** de `spotted`: en el juego los strings se ven bien (probable problema de visualización del Lua). |
| Extra 3 (git) | El primer paso en modo build, aislado y antes de tocar nada, es corregir git para que referencie todos los Lua y backupear el código previo al refactor. **Hecho en Paso 0.** |
| Whitelist | Es externo; no se gestiona desde el repo. |
| Publicación LaunchPad (Etapa E) | No ejecutar LaunchPad ni publicar en Steam Workshop en la Etapa E; la publicación queda pendiente para el usuario. |

### Orden de implementación

| Paso | Contenido | Estado |
|---|---|---|
| **0 — Git aislado** | Quitar `lua` de `NewMod/.git/info/exclude`; agregar todos los `source/lua` y `output/lua` (70 archivos nuevos); verificar 92/92 trackeados; commit `5634638` y tag `backup/pre-cleanup-1.0`; push de `main` y del tag. Sin cambios de contenido. | **Completado** |
| **1 — Documentos** | Crear `RETOQUEFINAL.MD` y `AGENTS.MD` con el aviso de limpieza. | **Completado** |
| **2 — Etapa A** | Borrar código muerto/diagnóstico listado en `a`; actualizar comentarios del token bucket de `ServerEntry`; sincronizar `output`; verificar sintaxis/tests. **Freno:** el usuario compila y prueba en juego antes de seguir. | **Completado y verificado en juego por el usuario** (localization no testeado en juego) |
| **3 — Etapa B** | Refactor aprobado, en suborden: (1) `PingUtil.lua`; (2) tablas canónicas de tipos/acciones + resolución visual única + colorblind `pickup`; (3) split de `GUIPingWheel`; (4) duplicados seguros; (5) renombres y unificación de funciones/archivos; (6) limpieza de comentarios por archivo tocado. | **Completado y verificado en juego por el usuario**; habilitado Etapa C |
| **4 — Etapa C (Extra 2)** | Traducciones de locales aprobadas; no tocar `?`. Validador y sync. | **Completado**; build verificado por el usuario sin errores; corrección de traducciones delegada al end-user |
| **5 — Etapa D (docs)** | Sub-docs definitivos + `AGENTS.MD` final; actualizar docs raíz obsoletos. | **Completado** |
| **6 — Etapa E (release)** | Limpiar assets basura, actualizar README/`mod.settings`, sync final, tests + validador, commit, tag `v1.0`, push y publicación en LaunchPad. | **Completado** (assets, README, `mod.settings`, verificación, tag `v1.0` y push); **publicación LaunchPad NO ejecutada** por instrucción del usuario |

Reglas de orden:
- Nada se renombra antes de la Etapa B; los archivos que se eliminan en A nunca se renombran.
- Los comentarios se limpian dentro de la misma edición del archivo que los contiene (A para `ServerEntry` y `ClientEntry` tocados por borrado; B para el resto).
- Si una etapa falla o el usuario reporta un problema, se corrige antes de avanzar y se registra al pie.

### Convenciones de nombres

- **Archivos/módulos**: `Ping<Dominio>.lua`; la tabla global del módulo se llama igual que el archivo sin `.lua`: `PingUtil`, `PingActionDefs`, `PingLabels`, `PingConfigDefs`, `PingConfig`, `PingSounds`, `PingUISounds`, `PingMinimapMarkers`, `PingChatStrings`, `PingChat`, `PingMute`, `PingVanillaPing`, `PingWheelTargeting`, `PingWheelView`, `PingLocale` (reemplaza `NS2PingsLocale`; archivo `Localization/PingLocale.lua`).
- **GUIScripts**: sólo `GUIPingWheel.lua` y `GUIPingDisplay.lua` conservan prefijo `GUI` (NS2 exige clase global igual al último segmento del path).
- **Entradas**: `SharedEntry.lua`, `ClientEntry.lua`, `ServerEntry.lua`; `entry/NS2Pings.entry`.
- **Hooks**: `<ArchivoVanilla>_Post.lua` + `FileHooks.lua`.
- **Localización**: `Localization/PingLocale.lua` + `<code>.lua`; los códigos no se tocan.
- **Funciones**: PascalCase, colgadas de su módulo o clase (`PingLabels.GetColor`, `PingActionDefs.ResolvePingAction`, `GUIPingWheel:SendKeyEvent`); helpers locales PascalCase (`GetScaledTextHeight`). Se eliminan los globales sueltos `NS2PingsGetActionKey`, `NS2PingsGetActionVisual`, `NS2PingsGetTargetInfo`, `NS2PingsResolvePingAction`, `NS2PingsAction`, `NS2PingsActionVisuals`, `NS2PingsPingType`, `NS2Pings_MapCursorActive`.
- **Variables/campos**: lowerCamelCase; constantes locales `k` + PascalCase (`kSectorCount`); constantes globales de mod en `UPPER_SNAKE` (`NS2PINGS_DEBUG`). Booleanos nuevos: `is*`, `has*`, `owns*`; los campos existentes se mantienen si el módulo no se refactoriza.
- **Carga**: `Script.Load("lua/NS2Pings/<Module>.lua")` explícito; los módulos no crean globales sueltos salvo la tabla de módulo o la clase GUIScript.

### Excepciones congeladas (no se renombran)

- `NS2PINGS_DEBUG`, `modEntry`, `entry/NS2Pings.entry`.
- Mensajes de red `NS2PingsPing` / `NS2PingsPingShow` y sus campos.
- Paths de opciones `NS2Pings/...` en `options.xml` (renombrarlos resetea configuraciones de jugadores).
- Claves de localización (`opt_pings_*`, `chat_ping_*`, etc.) y la etiqueta exacta `opt_pings_wheelCursor`.
- Callbacks de NS2 (`Initialize`, `Uninitialize`, `Update`, `SendKeyEvent`, `OnResolutionChanged`).

### Decisiones extra derivadas de la auditoría

- Colorblind: se mantiene el esquema de 3 paletas (Protanopia, Deuteranopia, Tritanopia); Protanopia y Deuteranopia pueden seguir compartiendo colores. En Etapa B se agrega cobertura de `pickup` en las paletas (o se rutea por `PingConfig.GetPingColor`) y la resolución visual única garantiza coherencia icono/chat. No se cambian colores por duplicación.
- Localización: `opt_pings_wheelCursor` se traduce en los 19 locales no ingleses; `marker`/`chat_ping_marker` en `hrHR`/`rsRS`; `key_MouseButton3/4` en `itIT`/`ptBR`/`roRO`. Los `?` de `spotted` quedan como están.

## c - Estado actual de la limpieza

- [x] **Paso 0 — Git backup aislado** (2026-12-25): `.git/info/exclude` sin la línea `lua`; 70 archivos Lua agregados; 92/92 archivos bajo `source/lua` + `output/lua` trackeados (0 faltantes, 0 sobrantes); commit `5634638` “Backup: track all Lua files before 1.0 cleanup”; tag `backup/pre-cleanup-1.0`; push de `main` y del tag a `origin` OK. Sin cambios de contenido.
- [x] **Paso 1 — Documentos** (2026-12-25): `NewMod/RETOQUEFINAL.MD` y `NewMod/AGENTS.MD` (aviso de limpieza) creados.
- [x] **Etapa A — Borrado de código muerto/diagnóstico** (2026-12-25): eliminados `PingProbe.lua`, `PingProjectionProbe.lua` y `Player_Client.Lua` de `source` y `output`; quitado `kUseProjectionProbe` de `ClientEntry`; eliminados `kMapFooterText` y `NS2Pings_MapCursorActive` (`GUIPingWheel`), `kPingKindAir` y `ping.colorKey` (`GUIPingDisplay`), `PingConfigDefs.typeKeys`/`typeByKey` y `PingSounds.GetDefaultFile`; actualizados comentarios de `ServerEntry` (token bucket 3/6 s y comentarios de flujo sin “Step”); `source`↔`output` sincronizados (42 Lua en `output/lua/NS2Pings`); sintaxis OK; suite completa (23 grupos) OK; validador exit 0 con warnings esperados. **Verificado por el usuario:** plugin recompilado y testeado en juego; ningún comportamiento se rompió, funciona idéntico a antes (localization no testeado en juego). Commit `e0986e1` pusheado a `origin/main`.
- [x] **Etapa B — Refactor, nombres y comentarios** (2026-12-25): creado `PingUtil.lua` (debug, formato, métricas de texto, `CheckIcon`, `GetPlayerClassLabel`); `PingActionDefs` es la fuente única de tipos/kinds/acciones y `PingLabels` deriva sus tablas; resolución de color de acciones unificada (`ResolveActionColorKey`) y cobertura colorblind de `pickup` agregada en las 3 paletas (mismo RGB que `help`; `GetPingIconColor` rutea `pickup` por `PingConfig.GetPingColor`); `GUIPingWheel.lua` dividido en `GUIPingWheel.lua` (1.310 líneas), `PingWheelTargeting.lua` (665) y `PingWheelView.lua` (705), con dedupe de logs/armado de target y ownership de cursor; renombres `NS2PingsChat→PingChat`, `NS2PingsMute→PingMute`, `NS2PingsVanillaPing→PingVanillaPing`, `Localization/Localization.lua→Localization/PingLocale.lua` y `NS2PingsLocale→PingLocale`; duplicados seguros simplificados (`ClientEntry`, `ModsMenuData_Post`, `PingSounds`, `ServerEntry`, `GUIPingDisplay`, `PingChat`); comentarios obsoletos limpiados. `source`↔`output` sincronizados (45 Lua en `output/lua/NS2Pings`, archivos viejos eliminados); sintaxis OK en 45 Lua; suite completa 23 grupos OK; validador exit 0 con warnings esperados. **Verificado por el usuario:** plugin recompilado y testeado en juego; el comportamiento se mantiene idéntico al previo a la actualización. Commit `8fd4460` pusheado a `origin/main`. Aprobado comenzar Etapa C.
- [x] **Etapa C — Localización** (2026-12-25): traducida `opt_pings_wheelCursor` en los 19 locales no ingleses; traducidos `marker` y `chat_ping_marker` en `hrHR` y `rsRS` (`Oznaka`); traducidos `key_MouseButton3`/`key_MouseButton4` en `itIT` (`tasto 4/5`), `ptBR` (`botão 4/5`) y `roRO` (`buton 4/5`). No se tocaron los `?` de `spotted`/`spotted_desc`/`chat_ping_spotted` ni otras claves. UTF-8 verificado en las cadenas nuevas; `source`↔`output` sincronizados; sintaxis de locales OK; tests de localización OK; validador exit 0 (sólo warnings de longitud). **Verificado por el usuario:** el build no provocó errores. La comprobación individual de las traducciones queda como tarea para el end-user. Commit `b851f81` pusheado a `origin/main`; habilitado Etapa D.
- [x] **Etapa D — Sub-docs y `AGENTS.MD` final** (2026-12-25): creados `NewMod/docs/LOADING_HOOKS_NETWORK.md`, `WHEEL_AND_CURSOR.md`, `DISPLAY_AND_MAPS.md`, `CONFIG_AND_I18N.md`, `CODE_MAP.md` y `TRANSLATORS.md` (lectura obligatoria declarada en cada cabecera); `AGENTS.MD` reemplazado por la versión final de 47 líneas (≤60) con reglas permanentes, carga de NS2, ownership y mapa de lectura obligatoria; sincronizado `TRANSLATORS.md` de la raíz y agregados banners de “documento histórico” en los `.md` raíz obsoletos (`HALLAZGOS.md`, `ANALISIS_ANCLAJE_PINGS_MAPA.md`, `HALLAZGOS_DIBUJO_MAPA_GRANDE.md`, `NS2_ModsTab_Custom_Options_Integration.md`, `NS2_Scoreboard_HoverMenu_Nicknames_Implementation.md`). Sin cambios de código Lua en esta etapa; `source`↔`output` siguen sincronizados.
- [x] **Etapa E — Release 1.0 (sin publicación en LaunchPad)** (2026-12-25): eliminados los assets basura (`source/ui/ping_icon_caution - 副本.dds`, `source/ui/testexample.dds`, `output/ui/testexample.png`); `source/ui` y `output/ui` quedaron con 15 archivos idénticos; `README.md` reescrito para 1.0 (features, configuración real, idiomas, desarrollo, roadmap); `mod.settings` actualizado con descripción de features 1.0, ASCII puro, sin backslashes, newline final, mantiene `image = "images/steamhero.jpg"`, `publish_id = 3849514189`, `tag_modtype`, `tag_support` y `visibility = "public"`; se corrigió el typo final `!m` de la descripción. Verificación final: 45 Lua de salida con sintaxis OK, suite completa 23 grupos OK, validador exit 0 con warnings esperados, `source`↔`output` Lua sin diferencias. Commit de release, tag anotado `v1.0` y push de `main` + tag. **LaunchPad no fue ejecutado/publicado por instrucción explícita del usuario; la publicación queda pendiente para el usuario.**

## Registro de cambios (al pie)

| Fecha | Etapa | Tipo | Cambio | Motivo |
|---|---|---|---|---|
| 2026-12-25 | Paso 0 | Git | Se quitó `lua` de `NewMod/.git/info/exclude` y se agregaron los 70 Lua de `source/lua` y `output/lua` que estaban ignorados; commit `5634638`, tag `backup/pre-cleanup-1.0`, push a `origin`. | Backup íntegro del código previo al refactor; sin este paso el repo remoto no contenía 35 de los 45 Lua (config, locales, hooks, etc.). |
| 2026-12-25 | Paso 1 | Documentación | Se crearon `RETOQUEFINAL.MD` (estado, decisiones, estado de limpieza y registro) y `AGENTS.MD` con el aviso de etapa de limpieza. | Contrato operativo de la limpieza; toda modificación debe registrarse al pie y el estado `c` actualizarse al cerrar cada etapa. |
| 2026-12-25 | Etapa A | Código | Eliminados `PingProbe.lua`, `PingProjectionProbe.lua` y `Player_Client.Lua` de `source` y `output`; quitado `kUseProjectionProbe` de `ClientEntry.lua`. | Código muerto/diagnóstico aprobado; no tenía referencias en `source` ni en `output`. |
| 2026-12-25 | Etapa A | Código | Eliminados `kMapFooterText` y las 4 escrituras de `NS2Pings_MapCursorActive` (`GUIPingWheel.lua`), `kPingKindAir` y la asignación `ping.colorKey` (`GUIPingDisplay.lua`), `PingConfigDefs.typeKeys`/`typeByKey` y `PingSounds.GetDefaultFile` (con su fallback inalcanzable). | Símbolos definidos y nunca leídos o inalcanzables; se conservó `PingConfigDefs.keyByType` porque sí se usa. |
| 2026-12-25 | Etapa A | Código | `ServerEntry.lua`: comentarios actualizados a token bucket de 3 tokens con 1 regenerado cada 6 s y descripción de flujo sin prefijos “Step (c)/(d1)/(g)”. | El comentario decía “max 5, one token every 2 seconds” y no coincidía con `kPingBucketMax = 3` ni `kPingBucketRegenInterval = 6`. |
| 2026-12-25 | Etapa A | Verificación | `source`→`output` sincronizados (se quitaron también los 3 archivos muertos de `output/lua/NS2Pings`); sintaxis OK en 42 Lua; suite completa (23 grupos) OK; validador de localización exit 0 con warnings esperados. En el harness temporal (fuera del repo) se quitaron las 2 aserciones sobre `NS2Pings_MapCursorActive` y se cambió `ping.colorKey` por `ping.iconSpec.colorKey` en 7 aserciones. | Validar que el borrado no rompió comportamiento; los ajustes del harness reflejan símbolos eliminados por ser código muerto. |
| 2026-12-25 | Etapa A | Verificación | Usuario recompiló el plugin y lo testeó en juego: la rueda, el cursor, el display, los sonidos y los pings funcionan idénticos a antes; ningún comportamiento se rompió. Localization no fue testeado en juego. Commit `e0986e1` y push a `origin/main` confirmados (sólo queda `NS2pings.lnk` sin trackear). | Cierre del freno obligatorio de Etapa A; habilita pasar a Etapa B. |
| 2026-12-25 | Etapa B | Código | Creado `PingUtil.lua` con `DebugPrint`, `FormatTime`, `FormatVector`, `GetScaledTextHeight/Width`, `GetPlayerClassLabel` y `CheckIcon`; `GUIPingDisplay`, `GUIPingWheel`, `PingWheelTargeting`, `PingWheelView`, `PingMinimapMarkers`, `PingSounds` y `PingUISounds` lo usan y ya no repiten helpers. | Duplicación aprobada: cada helper útil queda definido una sola vez y las referencias apuntan al módulo común. |
| 2026-12-25 | Etapa B | Código | `PingActionDefs.lua` pasa a ser módulo (`PingActionDefs.*`) y fuente única de `typeKeys`, `sectorKeys`, `PingType`, `typeByKey`, `keyByType`, `PingTypeMin/Max`, `PingKind`, `Action`, `ActionVisuals`; `PingLabels` aliasa las tablas; `ServerEntry` y `GUIPingWheel` usan `PingActionDefs.PingKind`; se eliminaron los globales `NS2PingsPingType`, `NS2PingsAction*`, `NS2PingsGetAction*`, `NS2PingsResolvePingAction`, `NS2PingsGetTargetInfo` y `NS2PingsPingKind`. | Unificar tipos/acciones entre cliente y servidor y eliminar tablas duplicadas que podían desincronizarse; cumple la convención de módulos `Ping*`. |
| 2026-12-25 | Etapa B | Colorblind | `PingLabels` resuelve el color de acciones con una única `ResolveActionColorKey` usada por icono y chat; `pickup` se agregó a las paletas de protanopia, deuteranopia y tritanopia con el mismo RGB que `help`; `GetPingIconColor` rutea `pickup` por `PingConfig.GetPingColor`; `GetTeamColor` es pública y la reutiliza `GUIPingDisplay`. | Auditoría Machado 2009 + ΔE2000: la convención de 3 paletas es apropiada y duplicar Protanopia/Deuteranopia es aceptable; `pickup` era la única clave sin cobertura y el icono ignoraba el modo colorblind. |
| 2026-12-25 | Etapa B | Código | `GUIPingWheel.lua` dividido en `GUIPingWheel.lua` (estado, input, ciclo de vida, cursor, proyección, sonido), `PingWheelTargeting.lua` (contexto de mapa grande/minimapa, raycasts, quick pings) y `PingWheelView.lua` (items GUI, layout, highlight, debug zones, marcador); los módulos adjuntan métodos a `GUIPingWheel` después de la declaración de clase. Se deduplicaron el armado/log de `pingTarget` (`SetPingTarget`/`LogPingTarget`) y el ownership de cursor (`ShowOwnedCursor`/`HideOwnedCursor`). | Bajar la concentración de 2.719 líneas en un archivo y limpiar duplicación interna sin cambiar el flujo ni las firmas públicas de la rueda. |
| 2026-12-25 | Etapa B | Nombres | Renombres de archivos/módulos: `NS2PingsChat.lua→PingChat.lua` (`PingChat`), `NS2PingsMute.lua→PingMute.lua` (`PingMute`), `NS2PingsVanillaPing.lua→PingVanillaPing.lua` (`PingVanillaPing`), `Localization/Localization.lua→Localization/PingLocale.lua` (`PingLocale`); los 20 locales registran con `PingLocale.Register`; `NS2PingsCommanderPingWrapped`, `NS2PingsGUIRequestMenuWrapped`, `NS2PingsPingShowHooked` y `_ns2pingsMuteHookInstalled` pasan a flags internos consistentes (`PING_*_INSTALLED`, `PING_DISPLAY_SHOW_HOOKED`, `_pingMuteHookInstalled`); `tools/validate_localization.py` actualizado al nuevo registro. | Cumplir la convención de nombres aprobada (módulos `Ping*`, archivos = módulo, excepciones externas congeladas) sin depender de nombres históricos. |
| 2026-12-25 | Etapa B | Código | Duplicados seguros: `ClientEntry` usa un único `TryCreateGUIScript`; `ModsMenuData_Post` usa una única `CreateEntry` con tabla de clases por widget; `PingSounds.definitions` se genera desde `PingLabels.typeKeys`; `ServerEntry` usa `PingActionDefs.PingTypeMin/Max` y `PingKind`; `GUIPingDisplay` pierde wrappers locales (`GetPingIconColor`, `GetTeamColor`); `PingChat` usa `PingConfig.GetPingColor` directo. | Eliminar repetición de lógica útil sin alterar defaults, orden de carga ni comportamiento observable. |
| 2026-12-25 | Etapa B | Comentarios | Limpiados comentarios de fases y borradores en `ClientEntry`, `GUIPingDisplay`, `GUIPingWheel`/`PingWheelTargeting`/`PingWheelView`, `SharedEntry`, `ServerEntry`, `PingSounds`, `PingUISounds`, `PingActionDefs`, `GUIScoreboard_Post`; se conservaron los `REVIEW:` de locales. | Los comentarios describen ahora decisiones y comportamiento actual, no etapas de desarrollo ya cerradas. |
| 2026-12-25 | Etapa B | Verificación | `source`→`output` sincronizados (45 Lua en `output/lua/NS2Pings`, se eliminaron `NS2PingsChat`, `NS2PingsMute`, `NS2PingsVanillaPing` y `Localization/Localization.lua` de `output`); sintaxis OK en 45 Lua de salida; suite completa (23 grupos) OK; validador exit 0 con warnings esperados. Harness temporal actualizado fuera del repo: nombres nuevos, carga de `PingUtil`/helpers de rueda, `PingKind` canónico y rutas renombradas. | Confirmar que el refactor no rompió la lógica; todas las pruebas y el validador pasan. |
| 2026-12-25 | Etapa B | Verificación | Usuario recompiló y probó el update en juego: el comportamiento del mod se mantiene idéntico al previo a la actualización; ningún comportamiento roto. Commit `8fd4460` y push a `origin/main` confirmados. | Cierre del gate de Etapa B y autorización para comenzar la Etapa C. |
| 2026-12-25 | Etapa C | Localización | Traducida `opt_pings_wheelCursor` en los 19 locales no ingleses (bgBG, csCS, daDK, deDE, esES, fiFI, frFR, hrHR, itIT, jaJA, koKR, nlNL, noNO, plPL, ptBR, roRO, rsRS, ruRU, zhCN); `marker` y `chat_ping_marker` en `hrHR`/`rsRS` pasan a `Oznaka`; `key_MouseButton3/4` en `itIT` (`tasto 4/5`), `ptBR` (`botão 4/5`) y `roRO` (`buton 4/5`). | Aprobado en Extra 2: elimina las claves sin traducir restantes y los warnings `untranslated value`; los textos `spotted` con `?` quedan intactos por decisión explícita. |
| 2026-12-25 | Etapa C | Verificación | UTF-8 real verificado en todas las cadenas nuevas (sin `?` de reemplazo); diff acotado a las líneas indicadas; `source`↔`output` sincronizados; sintaxis de los 20 locales OK; tests de localización (4 grupos) OK; validador exit 0 sin warnings `untranslated value` (sólo warnings de longitud esperados). | Confirmar que la corrección de locales no rompió claves/placeholders y que el validador queda limpio de claves sin traducir. |
| 2026-12-25 | Etapa C | Verificación | Usuario compiló el build sin errores; no puede comprobar localization idioma por idioma, por lo que la corrección de las traducciones queda delegada al end-user. Commit `b851f81` y push a `origin/main` confirmados. | Cierre del gate de Etapa C; no hay fallas de build y la revisión lingüística queda documentada como tarea externa. Habilita iniciar Etapa D. |
| 2026-12-25 | Etapa D | Documentación | Creados `docs/LOADING_HOOKS_NETWORK.md`, `docs/WHEEL_AND_CURSOR.md`, `docs/DISPLAY_AND_MAPS.md`, `docs/CONFIG_AND_I18N.md`, `docs/CODE_MAP.md` y `docs/TRANSLATORS.md`; `AGENTS.MD` reemplazado por la versión final (47 líneas) con reglas permanentes, carga de NS2, ownership y lectura obligatoria; se retiró el aviso temporal de “etapa de limpieza”. | El código de las etapas A–C ya está estable; la documentación debe reflejar el estado real y el plan aprobado `d`. |
| 2026-12-25 | Etapa D | Documentación | Sincronizado `TRANSLATORS.md` de la raíz con `NewMod/docs/TRANSLATORS.md`; agregados banners de “documento histórico” en `HALLAZGOS.md`, `ANALISIS_ANCLAJE_PINGS_MAPA.md`, `HALLAZGOS_DIBUJO_MAPA_GRANDE.md`, `NS2_ModsTab_Custom_Options_Integration.md` y `NS2_Scoreboard_HoverMenu_Nicknames_Implementation.md`. `Drawings/README.md` no se tocó (pertenece a otro mod). | Evitar que documentación vieja compita con los sub-docs vigentes y aclarar qué lecturas son históricas. |
| 2026-12-25 | Etapa D | Verificación | `AGENTS.MD` tiene 47 líneas (límite ≤60); todos los sub-docs referenciados existen; `source`↔`output` sin cambios; no se modificó Lua en esta etapa. | Verificar el límite de tamaño y que la documentación obligatoria esté completa antes de pasar a release. |
| 2026-12-25 | Etapa E | Assets | Eliminados `source/ui/ping_icon_caution - 副本.dds`, `source/ui/testexample.dds` y `output/ui/testexample.png`; `source/ui` y `output/ui` quedaron con los mismos 15 archivos y contenido idéntico. | Assets de prueba/duplicados no referenciados por el código; limpiar el espejo publicable antes del release 1.0. |
| 2026-12-25 | Etapa E | Documentación | `README.md` reescrito para 1.0 (overview, features, settings reales, idiomas, desarrollo, roadmap vigente); `mod.settings` actualizado con descripción de features 1.0 y roadmap depurado, manteniendo `publish_id = 3849514189`, `image = "images/steamhero.jpg"` y visibilidad `public`; se corrigió el typo final `!m`. | Alinear la ficha de Workshop y el README con el mod real; mantener ASCII puro, sin backslashes y con newline final para evitar errores de parseo de LaunchPad. |
| 2026-12-25 | Etapa E | Verificación y release | Sintaxis OK en 45 Lua de salida; suite completa 23 grupos OK; validador exit 0 con warnings esperados; `source`↔`output` Lua sin diferencias y UI 15/15; commit de release, tag anotado `v1.0` y push de `main` + tag a `origin`. LaunchPad NO se ejecutó ni publicó por instrucción del usuario. | Cerrar la limpieza 1.0 con el árbol verificable y versionado; la publicación en Steam Workshop queda bajo control del usuario. |
