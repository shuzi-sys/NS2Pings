# Carga, hooks, input y red

> Lectura obligatoria antes de modificar `entry/NS2Pings.entry`, `FileHooks.lua`, `*_Post.lua`, `SharedEntry.lua`, `ServerEntry.lua`, `ClientEntry.lua` o `PingVanillaPing.lua`.

## 1. Entry y orden de carga en NS2

`source/lua/entry/NS2Pings.entry` declara:

```lua
modEntry = {
    Shared = "lua/NS2Pings/SharedEntry.lua",
    Client = "lua/NS2Pings/ClientEntry.lua",
    Server = "lua/NS2Pings/ServerEntry.lua",
    FileHooks = "lua/NS2Pings/FileHooks.lua",
    Priority = 10
}
```

- `FileHooks` se carga antes que los archivos del juego; sólo registra hooks, no crea GUI ni ejecuta lógica de juego.
- `Shared` se ejecuta en ambos VMs (cliente y servidor). Carga `PingActionDefs.lua` y registra los mensajes de red; si `NS2PINGS_DEBUG` es `nil`, lo deja en `false`.
- `Server` corre en el VM servidor y registra `Server.HookNetworkMessage("NS2PingsPing", ...)`.
- `Client` corre cuando el VM cliente ya cargó; fija `NS2PINGS_DEBUG = true` (único switch de logs del mod) y crea los GUIScripts.
- `ClientEntry` crea `GUIPingWheel` y `GUIPingDisplay` con `GUIManager:CreateGUIScriptSingle`, primero en `LocalPlayerChanged` y con fallback en `UpdateClient` si la API de pantalla todavía no está disponible. Ambos scripts existen durante toda la sesión del cliente.

## 2. Hooks registrados (`FileHooks.lua`)

Todos son `post` (el archivo original corre completo y después el script del mod):

| Archivo vanilla hookeado | Script del mod | Motivo |
|---|---|---|
| `lua/menu2/NavBar/Screens/Options/Mods/ModsMenuData.lua` | `ModsMenuData_Post.lua` | Agrega la categoría `PINGS` a `gModsCategories` sin reemplazar el menú. Sólo construye tablas. |
| `lua/GUIRequestMenu.lua` | `GUIRequestMenu_Post.lua` | Evita el ping vanilla a pie (`PingLocation` → `kVoiceId.Ping`) cuando el mod ya reclamó esa tecla. |
| `lua/Commander_Ping.lua` | `Commander_Ping_Post.lua` | Evita el `CommanderPing` vanilla cuando el mod ya reclamó esa tecla. |
| `lua/GUIScoreboard.lua` | `GUIScoreboard_Post.lua` | Agrega el botón `Mute pings` al hover menu existente sin destruir los botones vanilla. |

Reglas:
- No usar `replace` ni `halt`; no copiar archivos vanilla al mod.
- Guardar las funciones originales y llamarlas siempre (salvo la supresión puntual descrita abajo).
- Usar flags de idempotencia (`PING_*_INSTALLED`, `PING_DISPLAY_SHOW_HOOKED`, `GUIScoreboard._pingMuteHookInstalled`).
- El post-hook de `ModsMenuData` no debe crear GUI ni llamar `GUIScale`; sólo datos.

## 3. Supresión del ping vanilla (`PingVanillaPing.lua`)

Cuando el jugador pulsa una tecla que el mod usa para el ping y que además está bindeada a `PingLocation`, `GUIPingWheel` llama `PingVanillaPing.SuppressNext(key, down)`. El token:

- guarda `key`, `down`, `pendingTime` y `firstMatchTime`;
- vence a los `0.25 s` y admite consumidores dentro de una ventana de `0.05 s` para el mismo evento;
- lo consultan los dos post-hooks (`GUIRequestMenu_Post` y `Commander_Ping_Post`), por lo que el mismo token se consume en ambos caminos sin afectar una pulsación posterior.

`GUIRequestMenu_Post` sombrea `GetIsBinding` sólo durante la llamada al `oldSendKeyEvent` y sólo para `(key, "PingLocation")`, restaurándolo con `pcall`. `Commander_Ping_Post` devuelve `false` desde `CheckKeyEventForCommanderPing` y conserva el efecto vanilla de desarmar el modo ping (`SetCommanderPingEnabled(false)`) en `down`.

## 4. Pipeline de input relevante

En el VM cliente, `InputHandler.OnSendKeyEvent` reparte en este orden aproximado:

```text
MouseTracker -> GUIManager (GUIScripts) -> ConsoleBindings -> keyEventBlocker
-> GUIInteractionManager -> WindowManager -> (mouse look si cursor oculto)
-> _keyState/_keyPressed -> Player:SendKeyEvent
```

- El `GUIScript` de la rueda recibe `SendKeyEvent(key, down)` en la etapa de `GUIManager`. Devolver `true` corta el evento antes de que `InputHandler` actualice `_keyState` y antes de que llegue al `Player`, por eso el click/selección de la rueda se consume ahí y no en `Player:SendKeyEvent`.
- En un `up`, `InputHandler` limpia `_keyState` aunque el evento haya sido consumido (`if not stop or not down`).
- `InputHandler` ignora mouse look cuando `Client.GetMouseVisible()` es true; con el cursor visible (comandante, mapa o modo cursor de la rueda) la cámara no gira.
- Las repeticiones de teclado llegan como `down == true`; la rueda filtra repeticiones con su estado (`openKeyDown`, `latchKey`, `quickKeyDown`, `openKeyDown`/`pendingOpen`).
- Un up puede perderse (alt-tab, overlay, menú modal); por eso la rueda también hace polling (`Update`) y usa un latch (`waitForPUp`) hasta ver la tecla liberada.

## 5. Flujo de red

### Cliente → servidor: `NS2PingsPing`

Campos (`SharedEntry.lua`): `pingType` (0..8), `kind` (0..2: world/entity/air), `point` (vector), `normal` (vector), `targetEntityId` (entityid, 0 si no hay entidad).

`GUIPingWheel:SendPingRequest` arma el mensaje con `BuildNS2PingsPingMessage` y lo envía con `Client.SendNetworkMessage("NS2PingsPing", message, true)`.

### Servidor (`ServerEntry.lua`)

1. Resuelve el jugador desde el cliente y rechaza si no hay jugador/mensaje.
2. Valida `pingType`, `kind`, vectores finitos y que el jugador pertenezca a un equipo marine/alien. No valida la posición.
3. Aplica el token bucket por jugador: **máximo 3 tokens, 1 regenerado cada 6 segundos**; los pedidos inválidos no consumen token.
4. Resuelve el objetivo en el servidor con `Shared.GetEntity(targetEntityId)` y `PingActionDefs.ResolvePingAction(pingType, target, player)`. El cliente sólo previsualiza; el servidor decide la acción final (`attack`, `defend`, `pickup`, `weld`, `build`, etc.).
5. Completa nombre/tech id/health/build según la acción y emite el Show al equipo del jugador y al equipo espectador global (deduplicado por id de entidad). El `targetEntityId` no se transmite en el Show: la posición es estática y alcanza con los datos resueltos.

### Servidor → clientes: `NS2PingsPingShow`

Campos: `pingId`, `pingType` (0..8), `kind` (0..2), `point`, `normal`, `team` (1..2), `sourcePlayerId`, `action` (0..8), `targetName`, `targetTechId`, `healthPercent`, `showHealth`, `buildPercent`, `showBuild`.

`GUIPingDisplay` registra un único hook de mensaje por VM (`PING_DISPLAY_SHOW_HOOKED`) y delega en la instancia activa (`gPingDisplay:OnPingShow`). El filtro de mute (`PingMute.IsMessageMuted`) se aplica antes de mostrar el ping.

## 6. Reglas al modificar esta área

- Cambiar un campo de mensaje exige tocar `SharedEntry.lua`, `ServerEntry.lua`, `PingWheelTargeting.lua` (request) y `GUIPingDisplay.lua`/`PingChat.lua` (show), además de probar cliente y servidor.
- No mover la supresión del ping vanilla fuera de los post-hooks; no reemplazar archivos completos del juego.
- No consumir teclas de chat/menú: la rueda ya verifica `ChatUI_EnteringChatMessage()` y `MainMenu_GetIsOpened()` en `GetOpenGate`.
- Cualquier cambio de contrato de red o de orden de entrada se registra al pie de `RETOQUEFINAL.MD`.
