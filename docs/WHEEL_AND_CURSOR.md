# Rueda de pings, modos y cursor

> Lectura obligatoria antes de modificar `GUIPingWheel.lua`, `PingWheelTargeting.lua`, `PingWheelView.lua`, `PingUISounds.lua` o `PingConfig.lua` (opciones de rueda).

## 1. Archivos y responsabilidades

| Archivo | Responsabilidad |
|---|---|
| `GUIPingWheel.lua` | Clase `GUIPingWheel` (GUIScript): estado, `Initialize`/`Uninitialize`, `OpenWheel`/`CloseWheel`, `GetOpenGate`, `CaptureOpenContext`, `SendKeyEvent`, `Update` (latch/poll/selección/hover), cursor, quick pings(entrada) y proyección. |
| `PingWheelTargeting.lua` | Módulo `PingWheelTargeting`: detección de mapa grande/minimapa, raycasts de objetivo (mundo/comandante/mapa) y quick pings. Adjunta métodos a `GUIPingWheel` después de declarada la clase. |
| `PingWheelView.lua` | Módulo `PingWheelView`: creación de items GUI, `UpdateWheelLayout`, `SetWheelVisible`, `ResetSectorHighlight`, `SetSelectionHighlight`, debug zones, marcador de objetivo y marcador de mapa. |
| `PingUISounds.lua` | Sonidos de hover/open de la UI por equipo; `PingUISounds.Precache()`, `PlayHover(teamType)`, `PlayOpen(teamType)`. |
| `PingVanillaPing.lua` | Token de un evento para suprimir el ping oficial en teclas compartidas. |

Los módulos auxiliares se cargan desde `GUIPingWheel.lua` **después** de `class 'GUIPingWheel' (GUIScript)` y extienden la clase; no crear otra clase ni mover esa carga antes de la declaración.

## 2. Modos de la rueda

- **A pie (`commanderMode=false, mapMode=false`)**: la rueda se ancla al mundo. `CaptureOpenContext` adquiere el target y guarda `anchorDir = coords.zAxis`; `UpdateWheelProjection` proyecta el punto ancla (`WorldToScreen`) y calcula el radio según FOV/tamaño. Se puede abrir con click/tecla configurable, con delay opcional (`open_delay`) y quick pings.
- **Comandante (`commanderMode=true`)**: centrada en el cursor (`GetCursorPosScreen`), radio fijo (`kCommanderWheelRadius`/`kCommanderMinimapWheelRadius`). Si el cursor está sobre el minimapa (`GetMinimapCursorInfo`), usa el modo compacto/minimapa y `AcquireCommanderMinimapPingTarget`; si no, `AcquireCommanderPingTarget` (raycast `CommanderSelect`).
- **Mapa grande de jugador a pie (`mapMode=true`)**: requiere mapa abierto (`GUIMinimapFrame` en `kModeBig`), contexto de equipo vivo/muerto permitido y cursor visible (`MouseTracker_GetIsVisible`). El centro es la posición del cursor dentro del mapa (`GetBigMapCursorInfo`); el target se adquiere con `AcquireMapPingTarget` (`MinimapToWorld` + trace al piso, fallback desde altura del heightmap).
- **Cursor en primera persona (`cursorMode`)**: opción `pings_wheelCursor` (`NS2Pings/wheel_cursor`, default `false`). Sólo aplica a pie (no comandante/mapa). Al abrir con rueda válida muestra el cursor con `ShowWheelCursor`; `GetSelectedSlot` usa `Client.GetCursorPosScreen()` como origen de selección; el click izquierdo confirma (`ConfirmSelection("select_click")`) y se consume; derecho/medio cancelan y se consumen; soltar la tecla de apertura sigue confirmando.

## 3. Captura de contexto y target

- `CaptureOpenContext()` se ejecuta al abrir (o al press si hay delay) y fija `pingTarget`; el punto del ping es el capturado al abrir, no el cursor al final. Si hay delay y la tecla se suelta antes, se envía un ping de marcador central (`type 0`) al target capturado (`OPEN_TAP`).
- `PingWheelTargeting` expone `GetMinimapCursorInfo`, `IsBigMapOpenForNonCommander`, `IsBigMapPingContext`, `GetBigMapCursorInfo` y métodos de adquisición. La rueda principal los llama calificados (`PingWheelTargeting.*`).
- `AcquirePingTarget(coords)` corre tres traces sobre el mismo rayo (`select_visible`, `default_visible`, `bullets`) con `kPingTargetMask` (excluye triggers, pathing, colisión invisible, ragdolls, props de comandante, armas sostenidas, proyectiles, telas, controllers). Prefiere entidad `Player`/`ScriptActor` si no hay pared más cercana dentro de `kPingTraceTieTolerance`; si no hay hit y `kAllowAirPing`, crea target `air` a `kAirPingDistance`.
- El target se guarda con `SetPingTarget` (campos `hit, kind, point, normal, entity, distance, traceSource`) y se loguea con `LogPingTarget`; no duplicar ese armado en nuevas adquisiciones.

## 4. Selección y geometría

- 8 sectores (`PingActionDefs.sectorKeys`) + centro (marcador). `GetSelectedSlot` calcula distancia/ángulo desde el centro de la rueda; el centro usa `kBaseCenterMarkerRadiusScale` ajustado por `inverse_overshoot`; el anillo exterior usa `wheel_overshoot` (`GetWheelZoneScales`, `GetSelectionOuterScale`).
- `GetSlotKey(0)` devuelve la tecla del centro (`wheel_center`); `GetSelection` traduce slot → `{pingType, key}`. Si el slot está vacío (`slotEnabled=false`) no hay selección.
- `UpdateWheelLayout` (View) posiciona wedges/iconos y textos; `SetSelectionHighlight` muestra nombre/descripción en el centro y resuelve la etiqueta de acción con `PingActionDefs.ResolvePingAction` + `PingLabels.GetActionVisual` (sin descripción para acciones dinámicas).
- `wheel_style` (`detailed`/`simplified`) y tamaños `detailed_wheel_size`/`simplified_wheel_size` afectan layout y modo compacto; el minimapa/comandante minimapa siempre usan modo compacto.

## 5. Input, latch y quick pings

`GUIPingWheel:SendKeyEvent(key, down)`:

1. Registra `heldKeys[key] = down` (estado físico visto por el script; sirve aunque otro GUI consuma el down y `Input_GetIsKeyDown` no lo vea).
2. Si hay `pendingOpen` (delay): ignora repeticiones, en up suelta un marcador central si el target capturado es válido; `Escape` cancela.
3. Si la rueda está abierta: la tecla de apertura en down ignora repetición; en up confirma con `ConfirmSelection("up")`; `Escape` cierra; en modo cursor `MouseButton0` confirma y consume; `MouseButton0/1/2` sin cursor (o derecho/medio siempre) cancelan y consumen; un quick ping se consume mientras está abierto.
4. Si está cerrada: en mapa grande maneja desbloqueo/bloqueo de cursor con `MapCursor` (primer press desbloquea, segundo abre la rueda; no reabre por repetición); en juego normal: quick ping en down (one-shot por `quickKeyDown`) u open key con `StartWheelOpen`.

`Update` mantiene:
- `pendingOpen` (delay → abre cuando vence; si la tecla se soltó antes, tap).
- latch `waitForPUp`: tras cerrar por click/escape/poll se bloquean reaperturas hasta ver la tecla liberada (`kPollFalseReadingsToClose = 2`); se resetea también por polling.
- gate de apertura cada frame (`GetOpenGate`): si falla (chat, menú, muerte, equipo inválido, mapa cerrado, etc.) cierra la rueda inmediatamente.
- proyección, selección, highlight y sonido de hover (`UpdateHoverSound`: primer sector silencioso tras abrir; cambios posteriores reproducen sonido de equipo con throttle 0.03 s).

## 6. Cursor y ownership

- `MouseTracker_SetIsVisible` / `MouseTracker_GetIsVisible` son una pila. `ShowMapCursor`/`ShowWheelCursor` sólo muestran si el cursor estaba oculto y marcan `mapCursorOwned`/`wheelCursorOwned`; `HideMapCursor`/`HideWheelCursor` sólo ocultan si el mod es dueño.
- Helpers internos `ShowOwnedCursor()`/`HideOwnedCursor()` en `GUIPingWheel.lua`; no duplicar llamadas directas a `MouseTracker_SetIsVisible` en otros módulos.
- Si otro sistema oculta el cursor, `UpdateMapPlacement` descarta el ownership del mapa sin intentar ocultar el cursor ajeno.
- `UpdateMapFooter` muestra el footer de ayuda (`PingConfig.GetMapFooterText()`) sólo con mapa grande abierto, contexto válido, cursor oculto y rueda cerrada.
- Al desinicializar se ocultan ambos ownerships y se destruyen footer/debug zones.

## 7. Sonidos de UI

`PingUISounds` usa por equipo los eventos de `lua/Commander_Buttons.lua`: marine `sound/NS2.fev/common/hovar`, alien `sound/NS2.fev/alien/common/alien_menu/hover`. `hoverEvents` y `openEvents` son slots separados; hoy `openEvents` apunta al mismo evento de hover hasta elegir un sonido dedicado. `Precache` se llama en `GUIPingWheel:Initialize`.

## 8. Pruebas al tocar esta área

- Abrir/cerrar con hold y con delay; tap → marcador; quick pings; selección centro/sectores; overshoot e inverse overshoot.
- A pie, comandante (minimapa y fuera), mapa grande con cursor desbloqueado/bloqueado, muerte y mapa cerrado.
- Modo cursor: hover, click izquierdo confirma y no ataca, click derecho cancela, soltar tecla confirma, no ocultar cursor de otro menú.
- Que el ping vanilla no salga cuando la tecla compartida se usa para la rueda.
