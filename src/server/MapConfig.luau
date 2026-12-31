--!strict
-- Shared map dimensions, in studs. The floor surface is at Y 0.

return table.freeze({
	MIN_X = -125,
	MAX_X = 125,
	MIN_Z = -90,
	MAX_Z = 90,
	DIVIDER_X = 0,

	FLOOR_Y = 0,
	ZONE_FLOOR_THICKNESS = 1,
	BASE_FLOOR_THICKNESS = 4,

	-- A default character jumps about 7 studs.
	WALL_HEIGHT = 30,
	WALL_THICKNESS = 2,

	-- Doorways in the divider, listed from MIN_Z to MAX_Z. Each center is 45 studs
	-- from the nearest boundary wall.
	OPENING_WIDTH = 12,
	OPENING_CENTERS_Z = table.freeze({ -45, 45 }),

	-- Center of ZoneB.
	SPAWN_X = 62.5,
	SPAWN_Z = 0,
	SPAWN_SIZE = 12,
})
