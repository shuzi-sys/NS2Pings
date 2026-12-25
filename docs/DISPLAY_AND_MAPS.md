# Display de pings, mapa, chat y sonido

> Lectura obligatoria antes de modificar `GUIPingDisplay.lua`, `PingMinimapMarkers.lua`, `PingChat.lua`, `PingChatStrings.lua`, `PingSounds.lua` o `PingMute.lua`.

## 1. `GUIPingDisplay.lua`

- Script cliente creado por `ClientEntry` (`GUIScriptSingle`). Mantiene `self.pings` (máximo `kMaxActivePings = 8`; al exceder, destruye el más viejo con `reason="capacity"`).
- Un solo hook de red por VM (`PING_DISPLAY_SHOW_HOOKED`): `OnPingShowMessage` filtra mute y delega en `gPingDisplay:OnPingShow(message)`. `Initialize` registra la instancia activa y precarga texturas/iconos; `Uninitialize` destruye pings y apaga `PingMinimapMarkers`.
- `OnPingShow` valida tipos básicos y duplicados por `pingId`; resuelve una sola vez:
  - `locationName` con `GetLocationForPoint(point):GetName()` (si existe),
  - `sourceName` con `ResolvePingerName` (entidad `sourcePlayerId`, recorta a 24 code points UTF-8),
  - `targetName` desde el mensaje o `GetDisplayNameForTechId(targetTechId)` o `PingLocale.Get("target_unknown")`.
- Crea los items (`CreatePingItems`), agrega el ping a `self.pings`, adjunta marcadores de mapa (`PingMinimapMarkers.Attach`), imprime chat si `chat_messages` está activo (`PingChat.Print`) y loguea `PING_RECEIVE`.

### Render 3D / pantalla (`CreatePingItems` + `Update`)

- Root en `kGUILayerPlayerHUD`, escala `PingConfig.GetWorldPingScale()`. Color de forma = color de equipo (`PingLabels.GetTeamColor`).
- Elementos configurables por opciones: forma (`world_showShape`), icono (`world_showIcon`), nombre (`world_showName`), tipo (`world_showType`), distancia (`world_showDistance`), ubicación (`world_showLocation`), opacidad (`world_opacity`), ocultar ocluidos (`world_hide_occluded`).
- Formas: `ui/ping_triangle.dds` (visible/despejado) y `ui/ping_square.dds` (ocluido); si falta textura usa el cuadrado plano de fallback. El icono y color salen de `PingLabels.GetPingIconSpec(ping)` / `PingLabels.GetPingIconColor(ping)`; el color de icono se recalcula cuando cambia el modo colorblind.
- Textos: `CreateText` con `Fonts.kAgencyFB_Small`, `GUIMakeFontScale`, layer `kGUILayerPlayerHUDForeground1`, alpha heredado; el layout apila icono/nombre arriba y tipo/distancia/ubicación abajo del punto de ping.
- `Update`:
  - expira a `PingConfig.GetPingDuration()` (`DestroyPing(ping,"expired")`, que deja el marcador de mapa desvaneciéndose);
  - si el estado de `GameInfo` es `Team1Won`/`Team2Won`/`Draw`, destruye todos los pings (`game_end`);
  - LOS cada `kPingLOSInterval = 0.2 s` si hay forma o `hide_occluded`: `Shared.TraceRay(origin, endPoint, CollisionRep.LOS, PhysicsMask.Bullets, filter)` con el jugador local excluido; necesita 2 lecturas consecutivas iguales para cambiar `ping.los`/`shape` (`triangle` despejado, `square` ocluido);
  - visibilidad del root: `not hideOccluded or ping.los`;
  - texto de distancia (`distance_units`), escala y opacidad en vivo;
  - posición de pantalla con `GetClampedScreenPosition(point, kPingScreenMargin)` y clamp por bloque completo (para que el texto no salga de pantalla);
  - al final llama `PingMinimapMarkers.Update(self.pings, now, duration)`.

## 2. `PingMinimapMarkers.lua`

- Dibuja en todas las instancias de mapa disponibles: `GUIMinimapFrame` (minimapa normal, mapa grande y modo zoom comparten instancia) y `Hud/Marine/GUIMarineHUD.minimapScript` (minimapa zoom de marine/exo).
- `gEntries[pingId]` es una lista de entradas, una por instancia de minimapa. `Attach(ping)` crea las entradas actuales; `Detach(ping, keepFading)` conserva la lista si el ping expiró (`reason == "expired"`) para que termine el fade; `Shutdown()` destruye todo.
- Cada entrada tiene `root` gráfico hijo de `minimap.minimap`, anchor `GUIItem.Middle, GUIItem.Center`, layer `5` (`kPingLayer` de `GUIMinimap.lua`: encima de blips, debajo del icono del jugador), con icono y texto de nombre (opcionales según `map_showIcon`/`map_showName`).
- `ApplyStencil` copia `minimap.stencilFunc` a root/icono/nombre; `ApplySize` usa `minimap:GetBlipScale()` clamp 0.75..1.5 por `GUIScale(16)` y `PingLabels.FitIconSize`.
- `UpdateEntry` recalcula `minimap:PlotToMap(ping.point.x, ping.point.z)` cada frame (no cachear píxeles), oculta si `minimap.visible == false`, `background` no visible o el punto cae fuera de `GetMinimapSize() * 0.5`, y aplica alpha:
  - `alpha = 1` hasta `age >= duration`;
  - fade lineal de `kFadeTime = 1 s` entre `duration` y `duration + 1`;
  - alpha final multiplicado por `PingConfig.GetMapPingOpacity()`;
  - nombre blanco con el mismo alpha; icono con color `PingLabels.GetPingIconColor(ping)`.
- `Update` reconcilia instancias: si no hay minimapas disponibles conserva las entradas; destruye entradas cuyo minimapa/parent desapareció o ya no está en la lista actual; crea entradas para instancias nuevas. Los marcadores removidos de `pings` siguen actualizándose hasta `duration + kFadeTime`.
- `OnResolutionChanged` reescala los textos de nombre (`GetScaledVector`, `GUIMakeFontScale`).

## 3. Chat (`PingChat.lua`, `PingChatStrings.lua`)

- `PingChatStrings.Get/Format` mantiene las claves históricas (`ping_*`, `unknown_*`, `mute_pings`, `unmute_pings`) y las mapea a claves de `PingLocale`.
- `PingChat.BuildMessage(ping)`:
  - acción default → `PingChatStrings.Format("ping_" .. typeKey, locationName)`;
  - acción dinámica → `PingLabels.GetActionVisual(action, team, targetTechId).labelKey`; clave `chat_<actionKey>` o `chat_<actionKey>_health` (excepto `build`, que usa `chat_build` con `%{build}`), formateada con `PingLocale.Get(chatKey, {target, health, build, location})`.
- Las plantillas usan `|` para separar el núcleo coloreado del sufijo blanco. `SplitChatText` separa en `core, suffix`.
- `PingChat.Print(ping)` imprime una sola vez por ping (`ping.chatPrinted`) si `PingConfig.GetChatMessages()` está activo:
  - usa `GUIChat:AddMessage(playerColor, playerName .. separator, messageColor, coreText, false, false)` con `messageColor` oscurecido ×0.8;
  - `AppendSuffix` agrega un text item separado (`message.ns2pingsSuffixItem`) al `Background` del último mensaje, después del texto de la última línea, y ensancha el fondo;
  - `EnsureChatHooks` envuelve `chat:Update` para sincronizar alpha del sufijo (`UpdateMessageColors`) y `chat:AddMessage` para ocultar el sufijo de la línea reutilizada (`HideSuffix`).
- Color del mensaje: acción con `colorKey == "team"` → `ColorIntToColor(GetColorForTeamNumber(team))`; `marker` → color de equipo; resto → `PingConfig.GetPingColor(key)` (respeta colorblind).

## 4. Sonido posicional (`PingSounds.lua`)

- `PingSounds.definitions` se genera para todas las claves de `PingLabels.typeKeys`; hoy todas usan `sound/NS2.fev/common/ping` (`kDefaultPingSound`), volumen 1, `minDistance = 100000`, `maxDistance = 100001` (direccional/panning pero sin atenuación por distancia; el listener siempre queda dentro de `minDistance`).
- `Precache()` (se ejecuta al cargar el módulo) resuelve el índice de sonido con `Shared.GetSoundIndex` probando ruta, sin `.wav`, nombre base y `/base`, además de `PrecacheAsset` y `Client.PrecacheLocalSound`. `def.applySoundVolume = not isFev`: los `.fev` ya usan el bus del engine; los `.wav` aplican `soundVolume` manualmente.
- `Play(pingType, origin)`: volumen final = `def.volume * volumeScale * optionFactor * PingConfig.GetSoundVolume()`; crea `Client.CreateSoundEffect(def.index)`, `Start()`, `SetCoords(Coords.GetTranslation(origin))`, `SetPositional(true)`, `SetMinDistance/MaxDistance`, `SetRolloff(SoundSystem.Rolloff_Logarithmic)` y `SetVolume(finalVolume)`.
- `GUIPingDisplay.DestroyPing` llama `Client.DestroySoundEffect(ping.soundInstance)` al expirar/destruir el ping.

## 5. Mute local (`PingMute.lua` + `GUIScoreboard_Post.lua`)

- `PingMute` mantiene tres sets locales por cliente (`mutedClientIndices`, `mutedSteamIds`, `mutedEntityIds`); no se envía al servidor.
- `IsMessageMuted(message)` resuelve `Shared.GetEntity(sourcePlayerId)` → clientIndex → steamId y consulta los tres sets; se usa en `OnPingShowMessage` (el ping muteado no aparece en mundo, mapa, chat ni sonido).
- `GUIScoreboard_Post` agrega el botón `Mute pings`/`Unmute pings` al hover menu vanilla cuando el menú se abre sobre otro jugador; no lo agrega para el jugador local. Reutiliza colores del último botón del menú, inserta antes del separador `muteOptions` si existe y vuelve a llamar `menu:Show()`.

## 6. Pruebas al tocar esta área

- Ping en mundo, minimapa, mapa grande y minimapa zoom; cambios de resolución/modo; ping fuera del mapa; expiración con fade.
- Chat en idioma activo, con salud/build/ubicación, reutilización de líneas de chat y fade del sufijo blanco.
- Sonido con volumen 0/100%, cambio de sonido por tipo y limpieza del sound effect al expirar.
- Mute desde scoreboard para otro jugador y verificación de que el ping no se renderiza ni suena.
