# NS2Pings localization

The mod follows the game's language. Changing the language in
`Options -> General -> Language` restarts the client, so there is no live
reload.

## Files

One Lua file per language:

```text
source/lua/NS2Pings/Localization/
    PingLocale.lua    -- loader and accessor, do not translate
    enUS.lua          -- base language, every key must exist here
    esES.lua
    zhCN.lua
    ...
```

The active language plus `enUS` are loaded. A missing key falls back to
English and then to the key itself; each missing key is logged once. Locale
files register their dictionary with `PingLocale.Register`.

## Adding a language

1. Copy `enUS.lua` to `<code>.lua`.
2. Keep every key and every `%{...}` placeholder exactly as in `enUS.lua`.
3. Change the `Register` line to the new code:
   ```lua
   PingLocale.Register("NS2Pings", "esES", { ... })
   ```
4. Save as UTF-8 **without BOM**.
5. Add the code to `LANGUAGES` in `tools/validate_localization.py` if it is not
   already there.
6. Run:
   ```text
   python tools/validate_localization.py
   ```
   All 20 files are required by default. Use `--allow-missing` only while a
   new language is being added.
7. Test in game with that language selected.

## Codes used by this build

| Language | Code | Notes |
|---|---|---|
| English | `enUS` | Base |
| Bulgarian | `bgBG` | Cyrillic |
| Croatian | `hrHR` | Latin |
| Chinese (Simplified) | `zhCN` | `zhTW` is forced to `enUS` by the game |
| Czech | `csCS` | Latin |
| Danish | `daDK` | Latin |
| Dutch | `nlNL` | Latin |
| Finnish | `fiFI` | Latin |
| French | `frFR` | Latin |
| German | `deDE` | Latin |
| Italian | `itIT` | Latin |
| Japanese | `jaJA` | Not `jaJP` |
| Korean | `koKR` | Not `koKO` |
| Norwegian | `noNO` | Bokmål |
| Polish | `plPL` | Latin |
| Portuguese | `ptBR` | Brazilian Portuguese; `ptPT` is not selectable |
| Romanian | `roRO` | Latin |
| Russian | `ruRU` | Cyrillic |
| Serbian | `rsRS` | Latin script in the game |
| Spanish | `esES` | Spain |

## Placeholders

Use the game's `StringReformat` syntax:

```lua
distance_units = "%{distance}d units"
chat_ping_caution = "Caution| (%{location}s)"
quick_ping = "Quick ping: %{name}s"
wheel_slot = "Wheel slot %{number}d"
map_footer_bound = "Press %{key}s to unlock for ping placement"
```

Rules:

- Do not rename or remove a placeholder.
- Keep the type specifier (`d`, `s`, `f`) the same as English.
- A literal `%` inside a string that also has placeholders must be written as
  `%%`.
- `StringReformat` returns the raw template if a value is missing; the mod also
  falls back to English if formatting fails.

## Dynamic ping actions

Marker and Help can resolve to a target-aware action. Caution on an enemy
becomes Retreat. Weld/Heal are the same action: marines see `Weld`, aliens see
`Heal`.

| Key | Meaning |
|---|---|
| `attack` | Attack an enemy structure, unit or player |
| `defend` | Defend a friendly structure/unit or an enemy pickup |
| `pickup` | Pick up a friendly weapon or pickup |
| `weld` | Marine: weld a friendly damaged structure, MAC, ARC or Exosuit |
| `heal` | Alien: heal a friendly damaged structure or unit |
| `retreat` | Retreat from an enemy target |
| `build` | Build/arm a friendly structure that is still under construction |
| `build_resource_tower` | Marine: build a resource tower on a free resource point |
| `build_harvester` | Alien: build a harvester on a free resource point |
| `target_unknown` | Fallback name when the target cannot be resolved |

Chat templates:

```lua
chat_attack = "Attack %{target}s| (%{location}s)"
chat_attack_health = "Attack %{target}s| (%{health}d%%) (%{location}s)"
chat_defend = "Defend %{target}s| (%{location}s)"
chat_defend_health = "Defend %{target}s| (%{health}d%%) (%{location}s)"
chat_pickup = "Pick up %{target}s| (%{location}s)"
chat_pickup_health = "Pick up %{target}s| (%{health}d%%) (%{location}s)"
chat_weld = "Weld %{target}s| (%{location}s)"
chat_weld_health = "Weld %{target}s| (%{health}d%%) (%{location}s)"
chat_heal = "Heal %{target}s| (%{location}s)"
chat_heal_health = "Heal %{target}s| (%{health}d%%) (%{location}s)"
chat_retreat = "Retreat from %{target}s| (%{location}s)"
chat_retreat_health = "Retreat from %{target}s| (%{health}d%%) (%{location}s)"
chat_build = "Build %{target}s| (%{build}d%%) (%{location}s)"
chat_build_resource_tower = "Build resource tower| (%{location}s)"
chat_build_harvester = "Build harvester| (%{location}s)"
```

Rules for these keys:

- The `|` separates the ping text (left, shown in the ping color) from the
  health/location suffix (right, shown in white). It is not displayed. Do not
  remove or translate it.
- `%{target}s` is the target name (a structure or player name). Do not translate
  it or add quotes.
- `%{health}d` is an integer percentage of health + armor, inside parentheses
  after the target. Keep the literal percent sign as `%%`.
- `%{build}d` is construction progress, used by `chat_build` for structures that
  are not armed yet.
- `%{location}s` is always last and must stay inside its parentheses (or the
  equivalent punctuation used by the language).
- `chat_build_resource_tower` and `chat_build_harvester` have no target name; do
  not add `%{target}s`.
- Keep the same placeholder types as English (`s`, `d`, `f`).
- Action labels are imperatives or short nouns, no final period. Match the
  game's existing terms where possible (`Attack`, `Defend`, `Weld`, `Heal`,
  `Build`, ...).

## Style

- Do not translate `{...}`, player names, map names or location names.
- Keep strings short. The validator reports values longer than 1.3x English.
- Ping names: noun or short imperative, no final period.
- Descriptions: one short sentence, no final period.
- Options: sentence case in the target language, no final period.
- Follow the game's terminology. Examples:
  - Spanish: `Marcador`, `Scan`, `Silenciar/Reactivar`.
  - Portuguese: `Marcador`, `Scan`, `Desativar/Ativar`.
  - Norwegian: `Markering`, `Scan`, `Demp/Opphev demping`.
  - Serbian: `Marker`, `Scan`, `Isključi/Uključi` (Latin script).
  - Chinese: `标记`, `扫描`, `屏蔽/解除屏蔽`.
- Do not confuse the mod's ping (a communication marker) with network latency.
  The game uses “延迟” for latency in Chinese, for example; the mod uses “标记”.

## Marking doubts and review

At the top of each file:

```lua
-- NS2Pings localization: Spanish (esES).
-- STATUS: draft
-- REVIEWED BY:
```

Above an uncertain key:

```lua
-- REVIEW: confirm "Push" with a native speaker.
push = "Avanzar",
```

A reviewed file must have `STATUS: reviewed` and a reviewer name/date. Check the
options menu, the wheel, a world ping, chat and the scoreboard mute button at
1280x720 and 1920x1080.

## Known state

- `opt_pings_wheelCursor` is translated in all 19 non-English locales.
- `marker` and `chat_ping_marker` are translated in `hrHR` and `rsRS`.
- `key_MouseButton3` / `key_MouseButton4` are translated in `itIT`, `ptBR` and
  `roRO`.
- Some existing `spotted`, `spotted_desc` and `chat_ping_spotted` values contain
  literal `?` in the source files. They are intentionally left untouched for
  now by project decision; do not mass-edit them without approval. Language
  accuracy review is delegated to end users.

## Do not edit

- `PingLocale.lua` unless you are changing the loader itself.
- `enUS.lua` keys; add new keys there first, then to every language.
- `PingConfigDefs.lua` labels directly; they are built from `opt_*` keys.
