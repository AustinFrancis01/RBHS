--!strict
-- Shared map dimensions, in studs. The floor surface is at Y 0.

-- Change these to resize the map. The doorways and spawn move to match.
local MIN_X = -200
local MAX_X = 200
local MIN_Z = -110
local MAX_Z = 110
local DIVIDER_X = 0

local DEPTH = MAX_Z - MIN_Z

return table.freeze({
	MIN_X = MIN_X,
	MAX_X = MAX_X,
	MIN_Z = MIN_Z,
	MAX_Z = MAX_Z,
	DIVIDER_X = DIVIDER_X,

	FLOOR_Y = 0,
	ZONE_FLOOR_THICKNESS = 1,
	BASE_FLOOR_THICKNESS = 4,

	-- A default character jumps about 7 studs.
	WALL_HEIGHT = 30,
	WALL_THICKNESS = 2,

	-- Doorways in the divider, listed from MIN_Z to MAX_Z. Each center is a
	-- quarter of the map's depth from the nearest boundary wall.
	OPENING_WIDTH = 12,
	OPENING_CENTERS_Z = table.freeze({ MIN_Z + DEPTH / 4, MAX_Z - DEPTH / 4 }),

	-- Center of ZoneB.
	SPAWN_X = (DIVIDER_X + MAX_X) / 2,
	SPAWN_Z = (MIN_Z + MAX_Z) / 2,
	SPAWN_SIZE = 12,
})
