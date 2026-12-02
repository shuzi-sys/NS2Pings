 <div align="center">

# Advanced Ping System

### NATURAL SELECTION 2 · COMMUNICATION ENHANCEMENT

An enhanced communication system for Natural Selection 2.

[![Language](https://img.shields.io/badge/Language-Lua-blue)]()
[![Game](https://img.shields.io/badge/Game-Natural%20Selection%202-orange)]()
[![Status](https://img.shields.io/badge/Development-Active-success)]()

<br>

<img src="images/hero.png" width="85%" alt="Advanced Ping System demonstration">

<br>

[Features](#features) · [Demonstrations](#demonstrations) · [Installation](#installation) · [Configuration](#configuration)

</div>

---

## Overview

Advanced Ping System introduces a new communication system for Natural Selection 2, allowing players to communicate tactical information through contextual visual indicators and directional audio cues.

Pings can be triggered from three different perspectives:

- First-person gameplay, using raycasts.
- Tactical map.
- Commander interface.

## Features

- Ping pingwheel featuring 8 sectors with one additional mid sector for custom pings, each one with it's own description, color and icon.
- Commander pingwheel for ping placement as a commander
- Map pingwheel for long distance ping placement which can be used upon enabling your cursor with your map being shown, can be also placed through commander's minimap too.
- Ping replication on 3D world featuring owner's name, ping type, distance from ping, occlusion / obstruction marker (square that transforms into triangle when marker is visible / not obstructed), and location name.
- Ping replication on Map/Minimap
- Debug mode for testing purposes

## Demonstrations
Ping wheel featuring 9 pings (Including center for blank markers)
<img src="images/wheel.gif" width="85%" alt="First person pingwheel demonstration">
Ping through your map too!
<img src="images/mapfeature.gif" width="100%" alt="Map pingwheel demonstration">
Commanders are also allowed to ping
<img src="images/pingascommanderfeature.gif" width="100%" alt="Commander pingwheel demonstration">
And they can do it as well on their minimap!
<img src="images/pingthroughcommanderminmapfeature.gif" width="100%" alt="Commander minimap pingwheel demonstration">
A smart indicator for obstruction
<img src="images/obstructionindicatorfeature.gif" width="100%" alt="Obstruction indicator demonstration">
Fully integrated with NS2 hud elements, so it never leaves your screen!
<img src="images/followfeature.gif" width="100%" alt="Always-in-screen demonstration">
Colors change between teams!
<img src="images/differentcolors.png" width="100%" alt="Color for each team">

## Installation

Just subscribe to the plugin's official steam page https://steamcommunity.com/sharedfiles/filedetails/?id=3849514189 (MUST BE INSTALLED IN SERVER TOO)

## Configuration

Todo

## Todo list:
1 - Add a settings option inside ns2 official settings menu for opacity, Element tweaking (enable or disable), size, volume (sound), style (simplified wheel or detailed wheel), move through offset (allows for a certain offset so you can slide your mouse well after the section and still have it triggered), keybindings, wheel customization (will add a few more pings in the future and allow them to be replaced in the wheel), colorblind support, multilanguage compatibility (with every single language in the game) and ping duration.
2 - Add custom sounds for each ping
3 - Add custom sounds when hovering pings (may use official ns2 sounds though ns1 sounds are tempting for this scenario...)
4 - Cooldowns (server settings for managing cooldowns and different policies for allowing pings without spam)
5 - Muting (So pings of a certain person vanish when you mute them) (I understand it's a communication mod and it wouldnt make much sense, but i try to remain as close as possible to real game rules so the plugin feels as close as possible to the official game)
6 - Probably a 2D asset printed above the ground of the desired ping position so it's more visible, though it's an overkill given the many indicators it already features (but it still could be an option that can be toggled)
