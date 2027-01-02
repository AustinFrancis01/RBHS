--!strict
-- Pavement, sidewalks, stall stripes, curbed tree islands and accessible parking.
-- The west lot is freshly resurfaced (dark); the south and east lots are older and lighter.
-- Each pavement layer has its own top height so overlapping layers never z-fight.

local Builder = require(script.Parent.Parent.Builder)
local MapConfig = require(script.Parent.Parent.MapConfig)
local Palette = require(script.Parent.Parent.Palette)
local Plants = require(script.Parent.Parent.Plants)

local M = Enum.Material
local STALL = MapConfig.STALL_PX
local STRIPE_PX = 0.45 / MapConfig.FEET_PER_PX -- 4.5 in stripes, in px
local NO_COLLIDE: Builder.Opts = { collide = false, shadow = false }

-- Top heights (ft).
local ROAD_TOP = 0.14
local OLD_TOP = 0.15
local DRIVE_TOP = 0.16
local NEW_TOP = 0.18
local WALK_TOP = 0.5

local ParkingLot = {}

type Rect = { number }

local function inAny(value: number, ranges: { { number } }): boolean
	for _, range in ranges do
		if value >= range[1] and value <= range[2] then
			return true
		end
	end
	return false
end

-- Stripes running north-south (stalls side by side along X).
local function stripesAlongX(parent: Instance, fromX: number, toX: number, y0: number, y1: number, baseTop: number, skip: { { number } })
	local x = fromX
	while x <= toX + 0.01 do
		if not inAny(x, skip) then
			Builder.slab(parent, "Stripe", x - STRIPE_PX / 2, y0, x + STRIPE_PX / 2, y1, baseTop, baseTop + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
		end
		x += STALL
	end
end

-- Stripes running east-west (stalls side by side along Z).
local function stripesAlongZ(parent: Instance, x0: number, x1: number, fromY: number, toY: number, baseTop: number, skip: { { number } })
	local y = fromY
	while y <= toY + 0.01 do
		if not inAny(y, skip) then
			Builder.slab(parent, "Stripe", x0, y - STRIPE_PX / 2, x1, y + STRIPE_PX / 2, baseTop, baseTop + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
		end
		y += STALL
	end
end

-- Hatched accessible aisle one stall wide (y0 to y1) in a row of stalls x0 to x1 deep:
-- the two stall lines plus 45-degree lines between them.
local function hatch(parent: Instance, x0: number, y0: number, x1: number, y1: number, baseTop: number)
	local top = baseTop + 0.02
	local o = STRIPE_PX / 2
	for _, y in { y0, y1 } do
		Builder.slab(parent, "HatchEdge", x0, y - o, x1, y + o, baseTop, top, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
	end
	local depth = y1 - y0
	local free = (x1 - x0) - depth
	local lines = math.max(2, math.floor((x1 - x0) / 4))
	for k = 0, lines - 1 do
		local x = x0 + depth / 2 + (k + 0.5) * free / lines
		Builder.strip(parent, "Hatch", x - depth / 2 + 0.5, y1 - 0.5, x + depth / 2 - 0.5, y0 + 0.5, STRIPE_PX, baseTop, top, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
	end
end

-- Curbed island with grass and a tree: rect {x0, y0, x1, y1} or round (cx, cy, r).
local function island(parent: Instance, rect: Rect, rng: Random)
	Builder.slab(parent, "Curb", rect[1], rect[2], rect[3], rect[4], 0, WALK_TOP, Palette.CONCRETE, M.Concrete)
	Builder.slab(parent, "IslandGrass", rect[1] + 0.6, rect[2] + 0.6, rect[3] - 0.6, rect[4] - 0.6, 0, WALK_TOP + 0.05, Palette.LAWN, M.Grass)
	Plants.tree(parent, (rect[1] + rect[3]) / 2, (rect[2] + rect[4]) / 2, rng:NextNumber(18, 26), rng)
end

local function roundIsland(parent: Instance, cx: number, cy: number, r: number, rng: Random)
	Builder.disk(parent, "Curb", cx, cy, r, 0, WALK_TOP, Palette.CONCRETE, M.Concrete)
	Builder.disk(parent, "IslandGrass", cx, cy, r - 0.6, 0, WALK_TOP + 0.05, Palette.LAWN, M.Grass)
	Plants.tree(parent, cx, cy, rng:NextNumber(18, 26), rng)
end

local function adaSign(parent: Instance, x: number, y: number)
	local base = Builder.p(x, y)
	Builder.column(parent, "SignPost", base, Builder.ft(0.2), Builder.ft(7), Palette.SIGN_POST, M.Metal)
	Builder.part(parent, "AccessibleSign", Vector3.new(Builder.ft(1), Builder.ft(1.5), 0.1), CFrame.new(base + Vector3.new(0, Builder.ft(6.2), 0)), Palette.ADA_BLUE, M.SmoothPlastic)
end

local function pavement(parent: Instance)
	-- Lowell Dr and the lot entrance.
	Builder.strip(parent, "LowellDr", 150, 214, 204, 192, 24, 0, ROAD_TOP, Palette.ROAD, M.Asphalt)
	Builder.strip(parent, "LowellDrCenterLine", 150, 214, 190, 198, 0.5, ROAD_TOP, ROAD_TOP + 0.02, Color3.fromRGB(214, 180, 60), M.SmoothPlastic, NO_COLLIDE)

	-- West lot (dark) and the diagonal drive along its west edge.
	Builder.slab(parent, "WestLot", 212, 165, 468, 215, 0, NEW_TOP, Palette.ASPHALT_NEW, M.Asphalt)
	Builder.slab(parent, "WestLot", 240, 215, 468, 448, 0, NEW_TOP, Palette.ASPHALT_NEW, M.Asphalt)
	Builder.strip(parent, "WestDrive", 195, 192, 310, 452, 26, 0, NEW_TOP - 0.01, Palette.ASPHALT_NEW, M.Asphalt)
	Builder.strip(parent, "WestDrive", 222, 190, 330, 440, 30, 0, NEW_TOP - 0.01, Palette.ASPHALT_NEW, M.Asphalt)

	-- South and east lots (older, lighter) with rounded corners.
	Builder.slab(parent, "SouthLot", 300, 445, 860, 572, 0, OLD_TOP, Palette.ASPHALT_OLD, M.Asphalt)
	Builder.disk(parent, "SouthEastCorner", 842, 502, 70, 0, OLD_TOP + 0.002, Palette.ASPHALT_OLD, M.Asphalt)
	Builder.slab(parent, "EastLot", 815, 190, 912, 520, 0, OLD_TOP + 0.004, Palette.ASPHALT_OLD, M.Asphalt)
	Builder.disk(parent, "NorthEastCorner", 880, 212, 32, 0, OLD_TOP + 0.006, Palette.ASPHALT_OLD, M.Asphalt)

	-- Concrete drive across the north side of the building.
	Builder.slab(parent, "NorthDrive", 468, 178, 884, 218, 0, DRIVE_TOP, Palette.CONCRETE_DRIVE, M.Concrete)
	for x = 480, 870, 30 do
		Builder.slab(parent, "ControlJoint", x - 0.2, 178, x + 0.2, 218, DRIVE_TOP, DRIVE_TOP + 0.01, Palette.CONCRETE_DRIVE:Lerp(Color3.new(0, 0, 0), 0.2), M.SmoothPlastic, NO_COLLIDE)
	end
end

local function sidewalks(parent: Instance)
	local walks: { Rect } = {
		{ 446, 232, 460, 432 }, -- west side of the sanctuary
		{ 428, 257, 460, 285 }, -- under the porte-cochere
		{ 440, 432, 622, 446 }, -- along the south front
		{ 600, 446, 712, 468 }, -- entrance plaza
		{ 622, 447, 812, 458 }, -- along the entry wing
		{ 805, 222, 814, 458 }, -- east walk, around the lawns
		{ 614, 218, 814, 224 }, -- north walk
		{ 637, 244, 760, 252 }, -- north of the hall
		{ 622, 224, 629, 247 }, -- from the connector door to the north walk
		{ 638, 224, 645, 244 },
		{ 759, 258, 805, 263 }, -- across the lawn to the hall's east doors
		{ 759, 406, 805, 411 },
		{ 500, 218, 578, 222 }, -- in front of the sign tower
	}
	for _, r in walks do
		Builder.slab(parent, "Sidewalk", r[1], r[2], r[3], r[4], 0, WALK_TOP, Palette.CONCRETE, M.Concrete)
	end
	-- Expansion joints across the long front walk.
	for x = 446, 618, 5.6 do
		Builder.slab(parent, "WalkJoint", x - 0.1, 432, x + 0.1, 446, WALK_TOP, WALK_TOP + 0.01, Palette.CONCRETE:Lerp(Color3.new(0, 0, 0), 0.18), M.SmoothPlastic, NO_COLLIDE)
	end
	-- Mulch beds along the south front, the north wall, the entry wing and the hall's east wall.
	for _, r in { { 489, 433, 584, 440 }, { 462, 225, 516, 231 }, { 562, 225, 612, 231 }, { 616, 449, 660, 455 }, { 754, 264, 759.5, 405 } } do
		Builder.slab(parent, "MulchBed", r[1], r[2], r[3], r[4], 0, WALK_TOP + 0.08, Palette.MULCH, M.Ground)
	end
end

local function stripes(parent: Instance)
	local southIslandsA = { 350, 430, 513, 598, 773 }
	local southIslandsB = { 350, 430, 513, 598, 640, 773 }
	local function skipsFor(centers: { number }, halfWidth: number): { { number } }
		local list = {}
		for _, c in centers do
			table.insert(list, { c - halfWidth, c + halfWidth })
		end
		return list
	end

	-- South lot: two double rows, stripes run north-south. Row A leaves room for accessible parking.
	local startX = MapConfig.SOUTH_STALL_START_X
	local skipA = skipsFor(southIslandsA, 5)
	table.insert(skipA, { 640, 712 })
	stripesAlongX(parent, startX, 852, 462, 498, OLD_TOP, skipA)
	stripesAlongX(parent, startX, 852, 514, 550, OLD_TOP, skipsFor(southIslandsB, 5))
	Builder.slab(parent, "RowCenterLine", startX, 480 - STRIPE_PX / 2, 852, 480 + STRIPE_PX / 2, OLD_TOP, OLD_TOP + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
	Builder.slab(parent, "RowCenterLine", startX, 532 - STRIPE_PX / 2, 852, 532 + STRIPE_PX / 2, OLD_TOP, OLD_TOP + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)

	-- East lot: a row along the east walk, with hatched accessible aisles where the hall's door
	-- walks meet the curb, and a double row; stripes run east-west.
	local eastIslands = { 230, 312, 395, 478 }
	local eastTop = OLD_TOP + 0.004
	stripesAlongZ(parent, 843, 881, MapConfig.EAST_STALL_START_Y, 500, eastTop, skipsFor(eastIslands, 7))
	local eastHatches = { { 256, 265 }, { 404, 413 } }
	stripesAlongZ(parent, 815, 834, MapConfig.EAST_STALL_START_Y, 500, eastTop, eastHatches)
	for _, h in eastHatches do
		hatch(parent, 815, h[1], 834, h[2], eastTop)
	end

	-- West lot: a top row along the north edge, four double rows running east-west toward the
	-- building (north-south stripes), and a row along the building walk (east-west stripes).
	stripesAlongX(parent, MapConfig.WEST_TOP_STALL_START_X, 466, 165, 184, NEW_TOP, {})
	local rowEnd = MapConfig.WEST_ROW_END_X
	for i, centerY in MapConfig.WEST_ROW_CENTERS_Y do
		local y0, y1 = centerY - 17, centerY + 17
		-- Stalls start clear of the diagonal drive along the lot's west edge.
		local driveX = 195 + (y1 - 192) * (115 / 260)
		local count = math.floor((rowEnd - (driveX + 30)) / STALL)
		local skip = if i % 2 == 1 then { { 324, 336 } } else {}
		stripesAlongX(parent, rowEnd - count * STALL, rowEnd, y0, y1, NEW_TOP, skip)
		Builder.slab(parent, "RowCenterLine", rowEnd - count * STALL, centerY - STRIPE_PX / 2, rowEnd, centerY + STRIPE_PX / 2, NEW_TOP, NEW_TOP + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
	end
	local westHatches = { { 246, 255 }, { 296, 305 }, { 314, 323 }, { 332, 341 } }
	local walkSkip = table.clone(westHatches)
	table.insert(walkSkip, { 255, 287 }) -- the walk under the porte-cochere
	stripesAlongZ(parent, 428, 446, MapConfig.WEST_STALL_START_Y, 436, NEW_TOP, walkSkip)
	for _, h in westHatches do
		hatch(parent, 428, h[1], 446, h[2], NEW_TOP)
	end

	-- Accessible parking by the entrance plaza: blue stall lines, white hatched aisles, signs.
	local adaTop = OLD_TOP
	for _, x in { 648, 660, 672, 684, 696, 708 } do
		Builder.slab(parent, "AccessibleStripe", x - STRIPE_PX / 2, 470, x + STRIPE_PX / 2, 498, adaTop, adaTop + 0.02, Palette.ADA_BLUE, M.SmoothPlastic, NO_COLLIDE)
	end
	for _, aisle in { { 660, 672 }, { 684, 696 } } do
		for k = 0, 5 do
			local y = 473 + k * 4.5
			Builder.strip(parent, "Hatch", aisle[1] + 0.8, y + 3, aisle[2] - 0.8, y, STRIPE_PX, adaTop, adaTop + 0.02, Palette.STRIPE, M.SmoothPlastic, NO_COLLIDE)
		end
	end
	for _, x in { 654, 678, 702 } do
		adaSign(parent, x, 468.5)
	end
end

local function islands(parent: Instance, rng: Random)
	for _, x in { 350, 430, 513, 598, 773 } do
		island(parent, { x - 4, 469, x + 4, 492 }, rng)
	end
	for _, x in { 350, 430, 513, 598, 640, 773 } do
		island(parent, { x - 4, 521, x + 4, 544 }, rng)
	end
	for _, y in { 230, 312, 395, 478 } do
		roundIsland(parent, 862, y, 6.5, rng)
	end
	-- West lot: an island at the building end of each double row, and mid-row islands on
	-- alternate rows.
	local rowEnd = MapConfig.WEST_ROW_END_X
	for i, centerY in MapConfig.WEST_ROW_CENTERS_Y do
		island(parent, { rowEnd + 1, centerY - 16, rowEnd + 9, centerY + 16 }, rng)
		if i % 2 == 1 then
			island(parent, { 326, centerY - 16, 334, centerY + 16 }, rng)
		end
	end
end

function ParkingLot.build(parent: Folder)
	local rng = Random.new(43204)
	pavement(Builder.folder("Pavement", parent))
	sidewalks(Builder.folder("Sidewalks", parent))
	stripes(Builder.folder("Stripes", parent))
	islands(Builder.folder("Islands", parent), rng)
end

return ParkingLot
