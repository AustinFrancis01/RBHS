# RBHS

Roblox hide-and-seek game. Luau, synced to Studio with Rojo.

## Rules

- Build the map in code. Don't hand-edit it in Studio.
- The map is a replica, at 1.5 times real size, of the church and parking lot at 3220 Lowell Dr, Columbus, OH. The outside is detailed; the inside follows the owner's Tinkercad floor plan.
- Site constants (scale, origin, spawn, boundary, stall grid) live in `src/server/MapConfig.luau`. If they change, update this file and `README.md`.
- `MapBuilder.server.luau` owns the ground, the spawn and the boundary walls, and calls each zone in `src/server/zones/`.
- Each zone module returns a table with `build(parent: Folder)` and parents everything it creates to `parent`.
- Use the helpers in `Builder.luau` (slabs, walls with openings, windows, roofs) and the colors in `Palette.luau`.

## Coordinates

- Plan positions are "survey px": pixels in the Google Maps satellite capture the site was traced from, where 94 px = 100 ft. +X is east, +Z is south.
- Heights are in feet. `Builder.p(x, y)` and `Builder.ft(feet)` convert to studs.
- Scale: 1.5 times real size so it fits the Roblox avatar (`SCALE` in `MapConfig`): 1 ft = 1.633 studs and 1 px = 1.737 studs.
- World origin: center of the south parking lot, survey px (590, 505).
- Spawn: invisible, 12 x 12 studs, in the west lot aisle just outside the porte-cochere, survey px (420, 263).
- Boundary: invisible walls at survey px X 150 to 990, Y 130 to 670 (about 1459 x 938 studs), 120 ft tall.

## Zones

- The west building (under the steeple) is really the gym, and the east building is the sanctuary. `Church.luau` still names them `Sanctuary` and `FellowshipHall` after their outsides.
- `Church`: west building, entry gable, sign tower, steeple, porte-cochere (20 ft clearance, taller than the real one), connector (its middle is an open-air courtyard, so the roof covers only the ends), east building, entry wing. The glass doors (south gable, west porte-cochere, connector, entry wing) can be walked through.
- `Interior`: walls from `InteriorPlan.luau`, with headers over the doorways; 8 ft ceilings in the west building outside the gym; the gym (green carpet, court lines, hoops, stage); the sanctuary (stage, cross, pews); the courtyard playground; lights.
- `ParkingLot`: pavement, sidewalks, stripes, tree islands, accessible parking.
- `Outbuilding`: metal storage building south of the lot.
- `Landscape`: woods, pines and shrubs.
- `Cars`: a few parked cars, snapped to the stall grid.

## Interior plan

- `src/server/InteriorPlan.luau` is generated: don't edit it by hand. Run `python3 tools/interior/generate.py` to rebuild it from `tools/interior/plan.txt`.
- `plan.txt` is read out of the "Church Floor plan official" Tinkercad design (1 mm = 1 ft). Wall heights and the 8 ft ceiling zones are set in `generate.py`.

## Commands

- `rojo serve`: sync to Studio through the Rojo plugin
- `rojo build -o <file>.rbxlx`: build a place file, which also checks the project structure
