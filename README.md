# RP Center Map

**RP Center Map** keeps the world map centered in Retail World of Warcraft, even when you change your screen resolution. It is for players who want the map in a predictable place without installing a larger map replacement.

## Features

- Center the world map whenever it opens.
- Recenter the open map when display resolution or UI scale changes.
- Optionally clear MoveAny's saved world map position at login or UI reload.
- No external libraries or continuous polling.

The addon changes the map's position, not its size, zoom level, or contents.

## Installation

Download the source from [GitHub](https://github.com/bblackmoor/RPCenterMap) and copy the inner `RPCenterMap` folder to:

```text
World of Warcraft/_retail_/Interface/AddOns/RPCenterMap/
```

Start World of Warcraft and enable the addon at character selection. No separate library installation is needed. The TOC declares Retail 12.1.0, 12.1.5, and 12.1.7 compatibility; live-client verification is pending.

## Using RP Center Map

Type `/rpcm` to open settings, or find **RP Center Map** under **Options → AddOns**.

**Enable RP Center Map** is on by default. Turn it off to stop automatic repositioning. Changes are saved across characters. Turning it off does not restore the map's previous position.

**Clear MoveAny's saved world map position on load** is on by default. When centering and MoveAny cleanup are enabled, RP Center Map removes the normal map position from the active MoveAny profile at login or UI reload. This affects all characters sharing that profile. Map scale, maximized position, and other windows are preserved. Turning this off prevents future cleanup and cannot restore a cleared position.

**Keep MapNotes UI centered** is on by default. When centering is enabled, this updates the active HandyNotes MapNotes profile's saved map coordinates and checks the position again after layout changes. Characters sharing that profile share its saved position. The toolbar and scale settings stay intact. Turn this off to leave MapNotes coordinates alone.

## Known limitations

Other addons that manage the world map's position may conflict. If the map is protected during combat, centering is deferred until combat ends. The addon does not modify the minimap.

## Commands

| Command | Action |
| --- | --- |
| `/rpcm` | Open settings |

## Development

See the [developer documentation](docs/README.md), [versioning guide](docs/releasing.md), and [changelog](CHANGELOG.md).

---

**AI disclaimer:** AI-assisted tools were used in development. The author reviewed and approved the code and documentation and remains responsible for the project.

Copyright © 2026 Brandon Blackmoor (<bblackmoor@blackgate.net>)

Licensed under [GPL-3.0](https://www.gnu.org/licenses/gpl-3.0.en.html)

Source: [bblackmoor/RPCenterMap](https://github.com/bblackmoor/RPCenterMap)
