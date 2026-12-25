# AGENTS.MD — NS2Pings

NS2Pings ("Advanced Ping System") es un mod cliente/servidor para Natural Selection 2. El servidor valida y resuelve los pings; el cliente muestra la rueda/overlay y consume el input. Historial de limpieza y decisiones 1.0: `RETOQUEFINAL.MD`.

## Reglas permanentes
- No editar archivos del juego: usar `.entry`, `FileHooks` en modo `post` y scripts propios en `source/lua/NS2Pings`.
- `source` es la verdad; `output` es el espejo publicable. Tras cada cambio en `source` (Lua, entry, locales y assets) sincronizar `output` completo y sin archivos sobrantes.
- No romper el orden de carga ni la lógica de gameplay. Cada cambio de código o decisión se registra al pie de `RETOQUEFINAL.MD` con su motivo.
- `SharedEntry`/`ServerEntry`/`PingWheelTargeting`/`GUIPingDisplay`/`PingChat` comparten el contrato de red `NS2PingsPing`/`NS2PingsPingShow`: cambiar campos exige tocar ambos lados y probar.
- `PingActionDefs` es la autoridad única de tipos, kinds, acciones y reglas de objetivo; cliente y servidor usan la misma.
- Input: la rueda consume clicks/teclas en `GUIScript:SendKeyEvent` (etapa GUIManager), antes de que `InputHandler` actualice `_keyState` y antes de `Player:SendKeyEvent`.
- Cursor: `MouseTracker` es una pila; ocultar sólo si el mod lo mostró (`mapCursorOwned`, `wheelCursorOwned`).
- Opciones nuevas: `PingConfigDefs` + getter en `PingConfig` + label `opt_*` en `enUS` y en los 19 locales. No renombrar paths `NS2Pings/...` ni claves de localización existentes.
- Localización: `enUS` es la base; mantener 115+ claves y placeholders idénticos en los 20 locales; ejecutar `python tools/validate_localization.py` desde `NewMod`.
- Sonidos: `PingSounds` = mundo posicional; `PingUISounds` = hover/open de UI; `NS2PINGS_DEBUG` es el único switch de debug.
- Nombres: módulos/tablas `Ping*` igual que el archivo; GUIScripts sólo `GUIPingWheel`/`GUIPingDisplay`; hooks `<Vanilla>_Post.lua`; funciones PascalCase (`Modulo.Funcion`), variables lowerCamel, constantes locales `kPascalCase`, flags globales `UPPER_SNAKE`.
- Identificadores externos congelados: mensajes de red y campos, paths de opciones, claves de localización, valores numéricos de `PingType`/`PingKind`/`Action`, callbacks de NS2 y `entry/NS2Pings.entry`.

## Cómo carga NS2 (resumen)
- `entry/NS2Pings.entry`: `FileHooks` se carga antes que los archivos del juego; `Shared` corre en ambos VMs; `Client` cuando el VM cliente terminó de cargar; `Server` en el servidor.
- `ModsMenuData` post-hook sólo arma tablas en `gModsCategories`; los widgets persisten `options.xml` con `Client.GetOption*/SetOption*`; `PingConfig` lee en vivo con defaults de `PingConfigDefs`.
- `ClientEntry` crea `GUIPingWheel` y `GUIPingDisplay` con `CreateGUIScriptSingle` cuando hay local player.
- Ping vanilla: `PingVanillaPing.SuppressNext` crea un token de un evento que consumen los post-hooks de `GUIRequestMenu` (a pie) y `Commander_Ping` (comandante).
- Servidor: valida request, aplica token bucket (3 tokens, 1 cada 6 s), resuelve acción con `PingActionDefs` y emite `NS2PingsPingShow` al equipo + espectadores.
- `GUIPingDisplay` recibe el Show y reparte mundo 3D, minimapa (`PingMinimapMarkers`), chat (`PingChat`), sonido (`PingSounds`) y mute (`PingMute`).
- Marcadores de mapa: hijos de `minimap.minimap`, `PlotToMap` cada frame, stencil copiado, layer 5; nunca cachear píxeles.

## Mapa de ownership
| Archivo(s) | Dueño de |
|---|---|
| `PingActionDefs` | tipos, kinds, acciones, visuales y reglas de objetivo |
| `PingLabels` | colores, paletas colorblind, iconos y resolución visual de acciones |
| `PingConfigDefs`, `PingConfig` | esquema de opciones, defaults/clamps y lectura en vivo |
| `ModsMenuData_Post` | categoría PINGS en Options→Mods |
| `GUIPingWheel`, `PingWheelTargeting`, `PingWheelView` | rueda: input/estado, adquisición de target, layout/highlight/debug/markers |
| `GUIPingDisplay`, `PingMinimapMarkers`, `PingChat`, `PingChatStrings`, `PingSounds` | render 3D, mapa, chat y sonido posicional |
| `PingUISounds`, `PingMute`, `PingVanillaPing` | sonidos UI, mute local y supresión del ping vanilla |
| `Localization/PingLocale.lua` + `<code>.lua` | i18n y fallback a enUS |
| `FileHooks.lua`, `*_Post.lua`, `PingUtil.lua`, `tools/validate_localization.py` | hooks, helpers y validación |

## Lectura obligatoria antes de tocar...
- Carga, hooks, input y red: `docs/LOADING_HOOKS_NETWORK.md`.
- Rueda, cursor, modos y sonidos UI: `docs/WHEEL_AND_CURSOR.md`.
- Display, mapa, chat y sonido: `docs/DISPLAY_AND_MAPS.md`.
- Opciones, colorblind e i18n: `docs/CONFIG_AND_I18N.md`; traducciones: `docs/TRANSLATORS.md`.
- Mapa extendido de archivos, convenciones y validación: `docs/CODE_MAP.md`.
- Historial de limpieza, decisiones y registro de cambios: `RETOQUEFINAL.MD` (obligatorio registrar cada cambio al pie).
