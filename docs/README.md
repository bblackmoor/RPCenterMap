# Developer documentation

RP Center Map deliberately has three account-wide settings and two runtime files. Keep the implementation small and avoid dependencies, polling, and unrelated map features.

## Runtime and saved data

- `RPCenterMap/RPCenterMap.toc` declares compatibility, version, and account-wide SavedVariables.
- `RPCenterMap/RPCenterMap.lua` registers native settings, the slash command, and event handlers.
- `RPCenterMapDB.enabled` is a boolean, defaulting to true when absent. Explicit false survives reloads.
- MoveAny synchronization writes CENTER to AN and RE and zero to PX and PY in the active profile's FRAMES.POINTS.WorldMapFrame on load and when centering. The existing RPCenterMapDB.clearMoveAnyPosition key preserves prior opt-outs. OptionalDeps loads MoveAny first when available.
- A child frame tracks WorldMapFrame visibility independently of the map's own scripts. Opening the map centers it immediately and queues the same next-frame update used when enabling the addon. The usual 0.5-second check runs after 0.75 seconds with MapNotes UI active. Hiding the map cancels that check.
- RPCenterMapDB.mapNotesUI defaults to true. Centering updates only worldMapLayout.x and .y in the active Retail MapNotes profile. Map, quest panel and size changes restart the delayed check. MapNotes toolbar drags cancel it.
- DISPLAY_SIZE_CHANGED and UI_SCALE_CHANGED request centering only when the map is shown.
- A zero-delay timer coalesces pending requests and rechecks activation and visibility before clearing anchors and setting CENTER relative to UIParent.
- If the map is protected during combat, PLAYER_REGEN_ENABLED requests a retry.
- Disabling centering leaves the current position unchanged. Enabling it requests centering if the map is open.

## Live verification

The following acceptance checks are pending in the Retail client. Record client build and results when testing.

| Check | Expected result |
| --- | --- |
| Fresh login and first map opening | Map centered; no Lua errors |
| Move map, close and reopen | Map centered again |
| Change resolution with map open | Map centered in new viewport |
| Change UI scale with map open | Map centered |
| Change resolution with map closed | Map stays closed; centers on next opening |
| Disable setting and repeat | Addon does not reposition map |
| Reload and switch characters | Disabled setting persists |
| Enable while map open | Map centers |
| Combat and protected frame | No forbidden action; retry after combat if applicable |
| Map zoom and size | Unchanged by centering |
| Other map addons | Check for competing anchors or errors |

No automated Lua runtime suite is currently present. Metadata validation does not establish native rendering or secure frame behavior.

## Local checks

Run from the repository root:

```sh
python scripts/validate_release.py
git diff --check
```

See [versioning and releases](releasing.md) for commit preparation and [CHANGELOG.md](../CHANGELOG.md) for history.
