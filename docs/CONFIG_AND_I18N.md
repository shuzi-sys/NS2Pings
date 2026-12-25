# Configuración, colorblind e i18n

> Lectura obligatoria antes de modificar `PingConfigDefs.lua`, `PingConfig.lua`, `ModsMenuData_Post.lua`, `PingLabels.lua` (colores) o `Localization/*`.

## 1. Esquema de opciones (`PingConfigDefs.lua`)

- Se carga tanto en el VM del menú principal (para construir la categoría PINGS) como en el VM de juego (para leer valores); no debe depender de globals exclusivos de partida. Carga `PingLabels.lua` y, si falta, `Localization/PingLocale.lua`.
- Cada entrada tiene `key` (nombre interno), `path` (clave persistida en `options.xml`), `type` (`bool`, `int`, `float`, `string`), `widget` (`checkbox`, `slider`, `dropdown`, `keybind`), `default`, `label` (resuelto con `PingLocale.Get("opt_<key>")` o plantilla) y parámetros propios (`min`, `max`, `decimals`, `choices`, `bindGroup`, `action`).
- Secciones: General, Accessibility, World ping (3D), Map ping (2D), Wheel, Wheel contents (8 slots + center), Audio, Controls.
- `typeChoices`: valor 0 = None, 1..8 = tipos de ping, 9 = marker. `MakeSlots()` genera `wheel_slot1..8` (default `i`) y `wheel_center` (default `9`); `SlotValueToType` mapea 0→nil, 9→0 (marker), resto→valor.
- Controles: `OpenWheel` (`input/NS2Pings_OpenWheel`, default `MouseButton2`), `MapCursor` (`input/NS2Pings_MapCursor`, default `MouseButton2`) y quick pings `Quick_<key>` (`input/NS2Pings_Quick_<key>`, default `None`) para los 9 tipos (0..8).
- Al final arma `allEntries`, `optionByKey` y `keybindByAction`. No renombrar `path` de opciones existentes: perdería la configuración guardada de jugadores.

## 2. Menú de opciones (`ModsMenuData_Post.lua`)

- Post-hook de `ModsMenuData.lua`: verifica que `gModsCategories` exista y que `ns2pingsMods` no esté ya; construye **sólo tablas** (sin GUI, sin `GUIScale`).
- `CreateEntry(definition)` usa `kWidgetClasses` para mapear widget → `OP_TT_*`; checkbox/slider/dropdown usan `useResetButton=true`; dropdown pasa `choices`; slider pasa `minValue/maxValue/decimalPlaces`; keybind pasa `bindGroup` y `optionType="string"`.
- Recorre `PingConfigDefs.sections`: inserta un `GUIMenuDividerWidget` por sección y luego sus entries; agrega el botón `reset_options` (`ResetPingOptions`) que aplica defaults con `Client.SetOptionBoolean/Float/Integer/String`, actualiza widgets (`GetOptionsMenu():GetOptionWidget(key):SetValue`) y llama `Input_SyncInputOptions()` si existe.
- La persistencia la hace el engine en `options.xml` (claves con `/` anidadas); el guardado está throttled (~5 s) en `OptionSavingManager`. Los getters devuelven el default si la clave no existe.

## 3. Lectura en juego (`PingConfig.lua`)

- `GetOptionValue(definition)` elige `Client.GetOptionBoolean/Float/Integer/GetOptionInt/String` según `definition.type`; si la API no existe devuelve `definition.default`. `PingConfig.Get(key)` busca en `optionByKey`.
- Helpers `GetBool/GetFloat/GetInt/GetString`; getters con clamp: duración 1..20 s, colorblind 0..3, escala de mundo 0.2..2.0, opacidades 0..1, volumen 0..1, overshoot 0..300%, inverse overshoot 0..200%, delay 0..2 s.
- `GetPingColor(key)` delega en `PingLabels.GetColor(key, PingConfig.GetColorblindMode())` (modo leído en vivo).
- Helpers de keybinds: `GetKeyName(action)` (nil si vacío/`None`), `GetKey(action)` → `InputKey[name]`, `GetPrettyKeyName(action)` (clave `key_<name>` traducida si existe; si no devuelve el nombre crudo), `GetMapFooterText()`, `GetQuickPingKeyName/GetQuickPingKey/GetQuickPingTypeForKey`.
- Helpers de slots: `GetWheelSlotValue/Type/Key`, `GetWheelCenterValue/Type/Key`.

## 4. Colorblind (`PingLabels.lua`)

- Modos: `0` Default, `1` Protanopia, `2` Deuteranopia, `3` Tritanopia (`PingConfigDefs` → `pings_colorblindMode`, `NS2Pings/colorblind_mode`).
- `PingLabels.colors` define color base por clave: `spotted, caution, enemy_missing, help, lets_fight, on_my_way, push, scan_vision, pickup`.
- `PingLabels.colorblindPalettes` define las 3 paletas; `PingLabels.GetColor(key, mode)` usa la paleta del modo y cae a `PingLabels.colors[key]` si falta la clave (fallback; si no existe en ningún lado, blanco).
- Cobertura actual: las 3 paletas incluyen los 8 tipos de ping y `pickup` (con el mismo RGB que `help`, coherente con el chat de pickup). `marker` y `team` no usan paleta: usan color de equipo por diseño. Iconos `native` (marino/alien) van sin tint.
- Resolución de color de acciones: `PingLabels.ResolveActionColorKey` (local) es la única fuente; la usan `PingLabels.GetActionVisual` (chat/etiqueta) y `PingLabels.GetPingIconSpec` (icono). `PingLabels.GetPingIconColor` enruta `pickup` por `PingConfig.GetPingColor`, por lo que también respeta colorblind.
- Auditoría de la convención (Machado 2009 al 100%, CIELAB/ΔE2000): las paletas específicas son marcadamente mejores que el default para sus condiciones objetivo; Protanopia y Deuteranopia comparten paleta a propósito (no hace falta diferenciarlas); los pares más cercanos son `push/on_my_way` en deuteranopia (~7.0 ΔE00) y `on_my_way/enemy_missing` en tritanopia (~8.7), aceptables por la redundancia de icono/etiqueta/posición. Si se agregan claves de color nuevas, agregarlas a `colors` y a las 3 paletas.

## 5. Localización (`Localization/`)

- `Localization/PingLocale.lua` es el loader/accesor; los 20 archivos `<code>.lua` se registran con `PingLocale.Register("NS2Pings", "<code>", { ... })`.
- Al cargarse, `PingLocale` resuelve el idioma activo con `Client.GetOptionString("locale", "enUS")` (o `Locale.GetLocale`), normaliza aliases (`kAliases`: FourCC y dos letras; `zhTW`/`ptPT` caen a `enUS`/`ptBR`) y carga con `Script.Load` **sólo `enUS` + idioma activo**.
- `PingLocale.Get(key, params)` / `GetFor(namespace, key, params)`: si la clave falta o está vacía, cae a `enUS` y luego devuelve la key; valida placeholders (`%{name}` + especificador `d/s/f`) contra `enUS` y usa `enUS` si no coinciden; `StringReformat` formatea y si falla cae a `enUS`; loguea faltantes una sola vez por sesión (`missingLogged`).
- Cambiar el idioma en `Options → General → Language` reinicia el cliente, por lo que el menú se reconstruye con las etiquetas nuevas. No hay recarga en vivo.
- 20 idiomas soportados: `enUS, bgBG, hrHR, zhCN, csCS, daDK, nlNL, fiFI, frFR, deDE, itIT, jaJA, koKR, noNO, plPL, ptBR, roRO, ruRU, rsRS, esES`. Todos tienen las mismas 115 claves que `enUS`.
- Estado conocido de traducciones: `opt_pings_wheelCursor` traducido en los 19 idiomas no ingleses; `marker`/`chat_ping_marker` traducidos en `hrHR`/`rsRS`; `key_MouseButton3/4` traducidos en `itIT`/`ptBR`/`roRO`. Los textos `spotted`/`spotted_desc`/`chat_ping_spotted` que contienen `?` en varios locales se dejaron **intactos por decisión del proyecto** (no son una tarea pendiente de esta limpieza; la revisión lingüística queda para el end-user).
- Validador: `python tools/validate_localization.py` (requiere el `lua51.dll` del juego o `NS2_LUA_DLL`). Verifica paridad de claves contra `enUS`, placeholders y tipos, valores vacíos, `%` sueltos, separador `|` de chat con `%{location}` en el sufijo, labels de opciones `opt_*` y plantillas dinámicas, UTF-8 sin BOM. `--allow-missing` sólo para agregar un idioma. Warnings de longitud (>1.3× inglés) y de valores idénticos al inglés que no estén en `ALLOWED_IDENTICAL`.
- Guía de traducción y estilo: `docs/TRANSLATORS.md`.

## 6. Reglas al agregar una opción o texto

1. Definir la opción en `PingConfigDefs` (key/path/tipo/widget/default/label) y el getter en `PingConfig` si necesita clamp o valor derivado.
2. Agregar `opt_<key>` en `enUS.lua` y en los 19 locales; ejecutar el validador.
3. Si es texto visible, usar `PingLocale.Get`/`PingLabels.Get`, nunca literales; si es plantilla, mantener `%{...}` y `|` según corresponda.
4. Si es un color nuevo, agregarlo a `PingLabels.colors` y a las 3 paletas colorblind.
5. No renombrar claves de localización existentes ni paths `NS2Pings/...` sin migración explícita; registrar la decisión al pie de `RETOQUEFINAL.MD`.
