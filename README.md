# RBHS

A Roblox hide-and-seek game, written in Luau and synced to Studio with [Rojo](https://rojo.space/).

## Setup

1. Install Rojo 7.8.1 or later: `brew install rojo`
2. Install the Studio plugin: `rojo plugin install`, then restart Studio.
3. From the repo root, run `rojo serve`.
4. In Studio, open the Rojo plugin and click **Connect**.

The map is built by a server script, so it appears when you press Play, not in edit mode.

## Map

All dimensions are in studs.

| Item | Dimensions |
| --- | --- |
| Playing area | X -125 to 125 (about 70 m), Z -90 to 90 (about 50 m) |
| Floor surface | Y 0 |
| ZoneA | X -125 to 0 |
| ZoneB | X 0 to 125 |
| Divider wall | On X 0, 2 thick, 30 tall |
| Divider doorways | Two, each 12 wide and open to the top, centered at Z -45 and Z 45 (45 from the nearest boundary wall) |
| Spawn | Invisible, 12 x 12, centered at X 62.5, Z 0 in ZoneB |
| Boundary wall | 30 tall, 2 thick, just outside the playing area |

The dimensions are set in `src/server/MapConfig.luau`.

## Layout

- `default.project.json`: Rojo project; `src/server` syncs to `ServerScriptService.Server`
- `src/server/MapBuilder.server.luau`: builds the base floor and walls, then calls each zone
- `src/server/zones/ZoneA.luau`, `ZoneB.luau`: build each zone's contents
