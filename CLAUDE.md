# RBHS

Roblox hide-and-seek game. Luau, synced to Studio with Rojo.

## Rules

- Build the map in code. Don't hand-edit it in Studio.
- Map dimensions live in `src/server/MapConfig.luau`. If they change, update this file and `README.md`.
- `MapBuilder.server.luau` owns the base floor and walls. Zone contents go in `src/server/zones/`.
- Each zone module returns a table with `build(parent: Folder)` and parents everything it creates to `parent`.

## Map dimensions (studs)

- Playing area: X -200 to 200 (about 112 m), Z -110 to 110 (about 62 m). Floor surface at Y 0.
- ZoneA: X -200 to 0. ZoneB: X 0 to 200.
- Divider wall: centered on X 0, 2 thick, 30 tall, so it takes 1 stud from each zone.
- Divider doorways: two, each 12 wide and open to the top, centered at Z -55 (Z -61 to -49) and Z 55 (Z 49 to 61). Calculated in `MapConfig`: each center is a quarter of the map's depth from the nearest boundary wall.
- Spawn: invisible, 12 x 12, at the center of ZoneB (X 100, Z 0), calculated in `MapConfig`. Keep at least one spawn, or players land on top of the divider.
- Boundary wall: 30 tall, 2 thick, just outside the playing area.
- Zone floors are 1 thick (top at Y 0) and sit on a 4-thick base floor.

## Commands

- `rojo serve`: sync to Studio through the Rojo plugin
- `rojo build -o <file>.rbxlx`: build a place file, which also checks the project structure
