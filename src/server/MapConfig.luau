--!strict
-- Site constants for the replica of 3220 Lowell Dr, Columbus, OH (church and parking lot).
--
-- Plan positions are "survey px": pixels in the reference Google Maps satellite capture
-- the site was traced from, where 94 px = 100 ft. +X is east, +Z is south.
-- Heights are in feet (from Street View and Google Earth 3D). Builder converts both to studs.
-- Scale: 1.5 times real size (1 stud = 0.28 m / 1.5), so the building feels right next to a
-- Roblox avatar, which is larger than a real person at true 0.28 m scale.

local SCALE = 1.5
local STUDS_PER_FOOT = SCALE * 0.3048 / 0.28
local FEET_PER_PX = 100 / 94
local STUDS_PER_PX = FEET_PER_PX * STUDS_PER_FOOT

-- Center of the south parking lot (the main lot in front of the entrances). World origin.
local ORIGIN_PX = Vector2.new(590, 505)

-- One 9 ft parking stall, in survey px.
local STALL_PX = 9 / FEET_PER_PX

return table.freeze({
	STUDS_PER_FOOT = STUDS_PER_FOOT,
	FEET_PER_PX = FEET_PER_PX,
	STUDS_PER_PX = STUDS_PER_PX,
	ORIGIN_PX = ORIGIN_PX,

	-- Grass ground, and the invisible walls that keep players on the site (survey px).
	GROUND_PX = table.freeze({ minX = 100, minY = 80, maxX = 1040, maxY = 720 }),
	BOUNDARY_PX = table.freeze({ minX = 150, minY = 130, maxX = 990, maxY = 670 }),
	BOUNDARY_HEIGHT_FT = 120,

	-- In the west lot aisle just outside the porte-cochere, the drive-under entrance.
	SPAWN_PX = Vector2.new(420, 263),
	SPAWN_SIZE = 12, -- studs

	-- Stall grid, shared by the stripes and the parked cars (survey px).
	STALL_PX = STALL_PX,
	SOUTH_STALL_START_X = 306,
	EAST_STALL_START_Y = 222,
	WEST_STALL_START_Y = 222,
	WEST_TOP_STALL_START_X = 215,
	-- West lot double rows run east-west and end at the building-end islands.
	WEST_ROW_CENTERS_Y = table.freeze({ 235, 290, 345, 400 }),
	WEST_ROW_END_X = 418,
})
