# Mapa de código, convenciones y validación

> Lectura obligatoria antes de agregar, mover o renombrar archivos/funciones, o antes de tocar `PingUtil.lua`, `PingActionDefs.lua`, `PingLabel`/`PingConfig` y los módulos de la rueda.

## 1. Archivos actuales (`source/lua/NS2Pings`, ~6.150 líneas no-locale)

| Archivo | Líneas | Responsabilidad |
|---|---:|---|
| `entry/NS2Pings.entry` | 7 | Entry de mod: Shared/Client/Server/FileHooks/Priority. |
| `SharedEntry.lua` | 83 | Carga `PingActionDefs`; registra y (de)serializa `NS2PingsPing` y `NS2PingsPingShow`. |
| `ServerEntry.lua` | 213 | Valida requests, token bucket 3/6 s, resuelve acción server-side y emite Shows a equipo + espectadores. |
| `ClientEntry.lua` | 108 | Crea `GUIPingWheel` y `GUIPingDisplay`; hook `LocalPlayerChanged` + fallback `UpdateClient`. |
| `FileHooks.lua` | 21 | Registra los 4 post-hooks (`ModsMenuData`, `Commander_Ping`, `GUIRequestMenu`, `GUIScoreboard`). |
| `Commander_Ping_Post.lua` | 22 | Suprime CommanderPing vanilla con el token de `PingVanillaPing`. |
| `GUIRequestMenu_Post.lua` | 46 | Suprime `PingLocation` del request menu sombreando `GetIsBinding` durante la llamada. |
| `GUIScoreboard_Post.lua` | 88 | Botón `Mute pings` en el hover menu; usa `PingMute` y `PingChatStrings`. |
| `ModsMenuData_Post.lua` | 132 | Categoría PINGS en Options→Mods; widgets desde `PingConfigDefs`; botón reset. |
| `PingActionDefs.lua` | 389 | Fuente única de tipos/kinds/acciones/visuales; `GetTargetInfo`, `GetActionVisual`, `ResolvePingAction`, `GetActionKey`. |
| `PingLabels.lua` | 314 | Tablas de tipos/colores/iconos, paletas colorblind, resolución visual de acciones, `GetPingIconSpec/Color`, `GetTeamColor`. |
| `PingConfigDefs.lua` | 390 | Esquema de opciones, secciones, slots, controles y choices. |
| `PingConfig.lua` | 229 | Lectura en vivo de `Client.GetOption*`, getters con clamp, keybinds y slots. |
| `PingUtil.lua` | 85 | `IsDebugEnabled`, `DebugPrint`, `FormatTime`, `FormatVector`, métricas de texto, `GetPlayerClassLabel`, `CheckIcon`. |
| `PingWheel` (3 archivos) | 2.140 | Ver `WHEEL_AND_CURSOR.md`: `GUIPingWheel.lua` (1.063) + `PingWheelTargeting.lua` (487) + `PingWheelView.lua` (590). |
| `PingUISounds.lua` | 97 | Sonidos hover/open de la UI por equipo; precache y playback con throttle. |
| `PingVanillaPing.lua` | 49 | Token de supresión de ping vanilla por un evento. |
| `GUIPingDisplay.lua` | 637 | Render 3D/screen-space, LOS, expiración, chat/minimapa/sonido por Show. |
| `PingMinimapMarkers.lua` | 337 | Marcadores anclados a todas las instancias de minimapa/mapa. |
| `PingChat.lua` | 216 | Construcción e impresión de chat con sufijo blanco separado. |
| `PingChatStrings.lua` | 36 | Adaptador de claves históricas de chat a `PingLocale`. |
| `PingSounds.lua` | 188 | Sonido posicional al recibir un ping (definiciones por tipo, precache, volumen). |
| `PingMute.lua` | 51 | Sets locales de mute por clientIndex/steamId/entityId. |
| `Localization/PingLocale.lua` | 286 | Loader/accesor i18n con fallback a `enUS`, validación de placeholders y aliases. |
| `Localization/<code>.lua` ×20 | ~132 c/u | Diccionarios por idioma (115 claves), registro con `PingLocale.Register`. |

`output/lua` es el espejo publicable de `source/lua` (incluye `entry` y `Localization`). `tools/validate_localization.py` es la única herramienta versionada en `tools/`.

## 2. Convenciones de nombres

- **Archivos/módulos**: `Ping<Dominio>.lua` y la tabla global del módulo tiene el mismo nombre sin `.lua` (`PingUtil`, `PingActionDefs`, `PingLabels`, `PingConfigDefs`, `PingConfig`, `PingSounds`, `PingUISounds`, `PingMinimapMarkers`, `PingChatStrings`, `PingChat`, `PingMute`, `PingVanillaPing`, `PingWheelTargeting`, `PingWheelView`, `PingLocale`).
- **GUIScripts**: sólo `GUIPingWheel.lua` y `GUIPingDisplay.lua` usan prefijo `GUI` (NS2 exige que la clase global sea el último segmento del path).
- **Entradas**: `SharedEntry.lua`, `ClientEntry.lua`, `ServerEntry.lua`, `entry/NS2Pings.entry`.
- **Hooks**: `<ArchivoVanilla>_Post.lua` + `FileHooks.lua`.
- **Funciones/métodos**: PascalCase colgados de su módulo o clase (`PingLabels.GetPingIconSpec`, `GUIPingWheel:SendKeyEvent`, `PingActionDefs.ResolvePingAction`). Helpers locales PascalCase (`GetMinimapCursorInfo`, `LogPingTarget`). No crear funciones globales sueltas; usar `Modulo.Funcion`.
- **Variables/campos**: lowerCamelCase (`radiusPixels`, `wheelOpen`); constantes locales `k` + PascalCase (`kSectorCount`, `kBehindDot`); flags/constantes globales de mod en `UPPER_SNAKE` (`NS2PINGS_DEBUG`, `PING_*_INSTALLED`, `PING_DISPLAY_SHOW_HOOKED`).
- **Carga explícita**: cada archivo hace `Script.Load("lua/NS2Pings/<Modulo>.lua")` de lo que necesita; los módulos que adjuntan métodos a `GUIPingWheel` se cargan desde `GUIPingWheel.lua` **después** de `class 'GUIPingWheel' (GUIScript)`.

### Identificadores externos congelados (no renombrar)

- `entry/NS2Pings.entry`, `modEntry`, `NS2PINGS_DEBUG`.
- Mensajes de red `NS2PingsPing` / `NS2PingsPingShow` y todos sus campos y rangos (contrato cliente-servidor).
- Paths de opciones en `options.xml` (`NS2Pings/...`) y controles (`input/NS2Pings_*`); renombrarlos resetea configuración de jugadores.
- Claves de localización (`opt_pings_*`, `chat_ping_*`, etc.) y la etiqueta exacta `opt_pings_wheelCursor`.
- Valores numéricos de `PingActionDefs.PingType` (0..8), `PingActionDefs.PingKind` (world=0, entity=1, air=2) y `PingActionDefs.Action` (0..8): viajan en los mensajes de red.
- Callbacks de NS2 (`Initialize`, `Uninitialize`, `Update`, `SendKeyEvent`, `OnResolutionChanged`) y nombres de clase GUIScript.

## 3. Flujo de dependencias de carga

```text
SharedEntry -> PingActionDefs
ServerEntry -> PingActionDefs (+ SharedEntry ya cargado en Shared)
ClientEntry -> crea GUIPingWheel y GUIPingDisplay (GUIScriptSingle)
GUIPingWheel -> PingUtil, PingLabels (-> PingActionDefs + PingLocale), PingConfig (-> PingConfigDefs),
                PingUISounds, PingVanillaPing; luego de class: PingWheelTargeting, PingWheelView
GUIPingDisplay -> PingUtil, PingLabels, PingConfig, PingSounds, PingMinimapMarkers, PingChatStrings,
                  PingChat, PingMute
ModsMenuData_Post -> PingConfigDefs (-> PingLabels -> PingActionDefs/PingLocale)
GUIRequestMenu_Post / Commander_Ping_Post -> PingVanillaPing
GUIScoreboard_Post -> PingMute, PingChatStrings
```

No hay un registro central de módulos más allá de estos `Script.Load`; si se agrega un módulo nuevo, hay que cargarlo explícitamente desde el/los archivos que lo usan y agregarlo a esta tabla y a la de `AGENTS.MD` si cambia el ownership.

## 4. Checks y flujo de trabajo

- **Localización**: `python tools/validate_localization.py` desde `NewMod` (usa `lua51.dll` del juego; opcional `NS2_LUA_DLL`). Debe terminar exit 0; los warnings de longitud >1.3× inglés son aceptables pero conviene revisarlos en claves nuevas. Paridad de claves: 115/115 en los 20 locales.
- **Sintaxis**: los archivos Lua se validan cargándolos con el `lua51.dll` del juego (`luaL_loadfile`) antes de publicar; no hay compilador propio del mod.
- **`source` → `output`**: todo cambio en `source/lua` (y assets) debe replicarse en `output/` antes de que el usuario compile con LaunchPad. `output` no debe contener archivos que no existan en `source`.
- **Tests**: durante la limpieza 1.0 se usó un harness Lua externo en `%TEMP%/opencode` (no versionado en el repo) que cubre configuración, wheel/cursor, target/mapa, display/minimapa, chat, mute, sonidos, red/emisión, colorblind y localización. Si se versiona una suite en el futuro, actualizar esta sección y `AGENTS.MD`.
- **Registro**: toda modificación de código o decisión debe anotarse al pie de `RETOQUEFINAL.MD` (`Registro de cambios`) con el motivo, y actualizar `c - Estado actual de la limpieza` si corresponde.
- **Publicación**: `mod.settings` define `source_dir`/`output_dir`, `publish_id` de Steam Workshop y `image`; LaunchPad publica `output/`. No tocar `publish_id` ni assets de preview al hacer refactors de código.
