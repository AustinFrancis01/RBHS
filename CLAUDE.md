# RBHS

Roblox hide-and-seek game. Luau, synced to Studio with Rojo.

## Rules

- Build the map in code. Don't hand-edit it in Studio.
- Map dimensions live in `src/server/MapConfig.luau`. If they change, update this file and `README.md`.
- `MapBuilder.server.luau` owns the base floor and walls. Zone contents go in `src/server/zones/`.
- Each zone module returns a table with `build(parent: Folder)` and parents everything it creates to `parent`.

## Map dimensions (studs)

- Playing area: X -125 to 125 (about 70 m), Z -90 to 90 (about 50 m). Floor surface at Y 0.
- ZoneA: X -125 to 0. ZoneB: X 0 to 125.
- Divider wall: centered on X 0, 2 thick, 30 tall, so it takes 1 stud from each zone.
- Divider doorways: two, each 12 wide and open to the top, centered at Z -45 (Z -51 to -39) and Z 45 (Z 39 to 51). Each center is 45 from the nearest boundary wall.
- Spawn: invisible, 12 x 12, centered at X 62.5, Z 0 in ZoneB. Keep at least one spawn, or players land on top of the divider.
- Boundary wall: 30 tall, 2 thick, just outside the playing area.
- Zone floors are 1 thick (top at Y 0) and sit on a 4-thick base floor.

## Commands

- `rojo serve`: sync to Studio through the Rojo plugin
- `rojo build -o <file>.rbxlx`: build a place file, which also checks the project structure
