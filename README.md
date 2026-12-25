 <div align="center">

# Advanced Ping System

### NATURAL SELECTION 2 · COMMUNICATION ENHANCEMENT

An enhanced communication system for Natural Selection 2.

[![Language](https://img.shields.io/badge/Language-Lua-blue)]()
[![Game](https://img.shields.io/badge/Game-Natural%20Selection%202-orange)]()
[![Status](https://img.shields.io/badge/Version-1.0-success)]()

<br>

<img src="images/hero.jpg" width="45%" height="45%" alt="Advanced Ping System demonstration">

<br>

[Features](#features) · [Demonstrations](#demonstrations) · [Installation](#installation) · [Configuration](#configuration)

</div>

---

## Overview

Advanced Ping System introduces a new communication system for Natural Selection 2, allowing players to communicate tactical information through contextual visual indicators, chat messages and directional audio cues.

Pings can be triggered from four perspectives:

- First-person gameplay, using raycasts and a world-anchored radial wheel.
- Tactical map (big map), with cursor-driven ping placement.
- Commander interface.
- Commander minimap.

## Features

- **Ping wheel:** 8 directional sectors plus a center marker, each with its own label, description, color and icon. Supports hold-and-release, open delay, quick-ping keys, detailed/simplified style, overshoot/inverse-overshoot tuning, optional mouse-cursor selection and configurable slot contents.
- **Multiple placement paths:** first-person, commander, commander minimap and big-map ping wheels.
- **Target-aware actions:** marker pings resolve on the server to contextual actions such as Attack, Defend, Pick Up, Weld/Heal, Retreat, Build, build resource tower or build harvester, depending on the entity under the ping.
- **3D world indicators:** owner name, ping type, distance, location name and an occlusion indicator that switches between triangle and square. Visibility, scale, opacity and individual elements are configurable.
- **Map/minimap replication:** pings are anchored to the real map coordinates on the minimap, big map and marine zoom minimap, with separate icon/name/opacity options.
- **Chat integration:** colored ping messages with white health/build/location suffixes.
- **Audio:** directional ping sound, plus team-specific hover/open sounds in the ping wheel.
- **Local mute:** mute pings from another player through the scoreboard hover menu.
- **Accessibility:** built-in colorblind palettes (Protanopia, Deuteranopia, Tritanopia) and 20 game languages with English fallback.
- **Settings menu:** full configuration under `Options → Mods → PINGS`, with a reset-to-defaults button.
- **Debug option:** optional wheel-zone visualization for development and tuning.

## Demonstrations

Ping Wheel

Ping wheel featuring 9 pings (including center for blank markers).

<img src="images/wheel.gif" width="45%" height ="45%" alt="First person pingwheel demonstration">

<br><br>

Map Pinging

Ping through your map too!

<img src="images/mapfeature.gif" width="45%" height ="45%" alt="Map pingwheel demonstration">

<br><br>

Commander Pinging

Commanders are also allowed to ping.

<img src="images/pingascommanderfeature.gif" width="45%" height ="45%" alt="Commander pingwheel demonstration">

<br><br>

Commander Minimap

And they can do it as well on their minimap!

<img src="images/pingthrougcommminmapfeature.gif" width="45%" height ="45%" alt="Commander minimap pingwheel demonstration">

<br><br>

Obstruction Indicator

A smart indicator for obstruction.

<img src="images/obstructionindicatorfeature.gif" width="45%" height ="45%" alt="Obstruction indicator demonstration">

<br><br>

HUD Integration

Fully integrated with NS2 HUD elements, so it never leaves your screen!

<img src="images/followfeature.gif" width="45%" height ="45%" alt="Always-in-screen demonstration">

<br><br>

Team Colors

Colors change between teams!

<img src="images/differentcolors.png" width="45%" height ="45%" alt="Color for each team">

## Installation

Subscribe to the mod on Steam Workshop: https://steamcommunity.com/sharedfiles/filedetails/?id=3849514189

**IMPORTANT: the mod must be installed on the server too.**

## Configuration

All options live in the game menu under **Options → Mods → PINGS** and persist in `options.xml`:

- **General:** ping duration (1–20 s), print ping messages in chat.
- **Accessibility:** ping color palette (Default, Protanopia, Deuteranopia, Tritanopia).
- **World ping (3D):** occlusion marker, icon, pinger name, ping type text, distance, location, screen size, opacity, hide occluded pings.
- **Map ping (2D):** icon, pinger name, opacity.
- **Wheel:** detailed/simplified wheel size and style, mouse-cursor selection (`wheel_cursor`), selection overshoot, inverse overshoot, open delay, debug zones.
- **Wheel contents:** assignment of the 8 sectors and center slot (None, any ping type or Marker).
- **Audio:** ping sound volume.
- **Controls:** open-wheel key, unlock-map-cursor key and quick-ping keys for all ping types; option to suppress the official ping when sharing a key.

### Languages

Bulgarian, Chinese (Simplified), Croatian, Czech, Danish, Dutch, English, Finnish, French, German, Italian, Japanese, Korean, Norwegian, Polish, Portuguese (Brazil), Romanian, Russian, Serbian (Latin) and Spanish. English is the fallback for missing keys.

## Development

- `source/` is the authoring tree; `output/` is the publishable mirror used by LaunchPad.
- `AGENTS.MD` summarizes permanent rules, NS2 loading, ownership and mandatory reading.
- `docs/` contains detailed references: loading/hooks/network, wheel/cursor, display/maps, config/i18n, code map and translator guide.
- `RETOQUEFINAL.MD` records the 1.0 cleanup decisions and change log.
- Run `python tools/validate_localization.py` (from `NewMod`) after touching localization files.

## Roadmap

1. Custom per-ping sounds and dedicated wheel open sound.
2. Server settings for ping cooldown policy.
3. Team-themed wheel decorators (arteries/veins for aliens, bluish static for marines).
4. Optional in-world painted ping asset on the ground.
