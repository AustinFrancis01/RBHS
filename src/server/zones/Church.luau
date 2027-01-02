--!strict
-- The church building: brick sanctuary with a red metal hipped roof, a raised cross-gabled
-- clerestory, a north sign tower with a brick arch and steeple, a south entry gable, a west
-- porte-cochere, a flat-roofed connector, a beige metal fellowship hall, and a brick entry wing
-- with four doors and a cross. The main doors can be walked through; the inside is built by
-- Interior.luau. The middle of the connector is an open-air courtyard, so its roof stops short.
-- Plan positions are survey px and heights are feet (see MapConfig).

local Builder = require(script.Parent.Parent.Builder)
local Palette = require(script.Parent.Parent.Palette)

local p, ft = Builder.p, Builder.ft
local M = Enum.Material

local WALL_FT = 1.2 -- exterior wall thickness
local FACE = ft(WALL_FT) / 2 -- studs from a wall's center line to its outside face
local PORTE_HEIGHT_FT = 20 -- clearance under the porte-cochere, tall enough for vans and buses

local Church = {}

-- Brick lower band and cream EIFS upper band, with a cream ledge between them.
local function brickAndCream(
	parent: Instance,
	f: Builder.Frame,
	splitFt: number,
	topFt: number,
	openings: { Builder.Opening }?,
	extendFt: number?
)
	Builder.wall(parent, "Brick", f, 0, splitFt, WALL_FT, Palette.BRICK, M.Brick, openings, extendFt)
	Builder.wall(parent, "EIFS", f, splitFt, topFt, WALL_FT, Palette.CREAM, M.Plaster, openings, extendFt)
	local lengthFt = Builder.frameLengthFt(f)
	Builder.onWall(parent, "Ledge", f, lengthFt / 2, lengthFt + (extendFt or 0) * 2, splitFt - 0.4, splitFt + 0.2, FACE + 0.15, 0.3, Palette.CREAM_TRIM, M.Concrete, { collide = false })
end

local function archWindow(parent: Instance, f: Builder.Frame, along: number, y0: number, y1: number)
	Builder.window(parent, f, along, 3, y0, y1, WALL_FT, Palette.GLASS, Palette.CREAM_TRIM, { archTop = true })
end

local function pilaster(parent: Instance, f: Builder.Frame, along: number, topFt: number)
	Builder.onWall(parent, "Pilaster", f, along, 2, 0, topFt, FACE + 0.25, 0.5, Palette.BRICK_DARK, M.Brick, { collide = false })
	Builder.onWall(parent, "PilasterCap", f, along, 2.4, topFt, topFt + 0.5, FACE + 0.3, 0.6, Palette.CREAM_TRIM, M.Concrete, { collide = false })
end

-- Glass double door that players can walk through, set in an opening in the wall.
local function glassDoor(parent: Instance, f: Builder.Frame, along: number, width: number, height: number, thickFt: number?)
	Builder.window(parent, f, along, width, 0.15, height, thickFt or WALL_FT, Palette.GLASS_DOOR, Palette.DOOR_FRAME, {
		sill = false,
		mullion = true,
		collide = false,
		transparency = 0.45,
	})
	-- Push bars.
	for _, side in { -1, 1 } do
		Builder.onWall(parent, "PushBar", f, along + side * width / 4, width / 2 - 0.6, 3.3, 3.55, ft(thickFt or WALL_FT) / 2 + 0.3, 0.15, Palette.METAL, M.Metal, { collide = false })
	end
end

-- Solid painted steel service door.
local function steelDoor(parent: Instance, f: Builder.Frame, along: number, color: Color3, thickFt: number?)
	local face = ft(thickFt or WALL_FT) / 2
	Builder.onWall(parent, "Door", f, along, 3.3, 0, 7, face + 0.08, 0.16, color, M.Metal)
	Builder.onWall(parent, "DoorFrame", f, along, 3.9, 7, 7.3, face + 0.1, 0.2, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	Builder.onWall(parent, "Knob", f, along + 1.2, 0.25, 3.3, 3.55, face + 0.25, 0.25, Palette.METAL, M.Metal, { collide = false })
	Builder.onWall(parent, "WallLight", f, along, 1, 8.2, 9, face + 0.35, 0.7, Palette.DARK_FIXTURE, M.Metal, { collide = false })
end

local function sanctuary(parent: Instance)
	local cx, cy = 537, 323
	local north = Builder.frame(460, 232, 614, 232, cx, cy)
	local west = Builder.frame(460, 232, 460, 415, cx, cy)
	local east = Builder.frame(614, 232, 614, 415, cx, cy)
	local south1 = Builder.frame(460, 415, 487, 415, cx, cy)
	local south2 = Builder.frame(585, 415, 614, 415, cx, cy)

	-- North wall, either side of the sign tower (tower spans about 60 to 107 ft).
	brickAndCream(parent, north, 15, 22, nil, 0.6)
	for _, along in { 12, 27, 42, 121, 136, 151 } do
		archWindow(parent, north, along, 4, 12)
	end
	for _, along in { 4.5, 19.5, 34.5, 49.5, 113.5, 128.5, 143.5, 158.5 } do
		pilaster(parent, north, along, 15)
	end

	-- West wall: plain brick to the eave, no windows (Google Earth), with double doors under
	-- the porte-cochere (28.7 to 54.3 ft).
	local westDoor: Builder.Opening = { at = 41.5, w = 8, y0 = 0, y1 = 9 }
	Builder.wall(parent, "Brick", west, 0, 22, WALL_FT, Palette.BRICK, M.Brick, { westDoor })
	glassDoor(parent, west, 41.5, 8, 9)
	for _, along in { 4, 20, 62, 78, 94, 110, 126, 142, 158, 174, 190 } do
		pilaster(parent, west, along, 15)
	end

	-- East wall: open into the connector below its roof (16 to 195 ft, up to 18 ft).
	brickAndCream(parent, east, 15, 22, { { at = 105.4, w = 178.7, y0 = 0, y1 = 18 } })
	archWindow(parent, east, 8, 4, 12)

	-- South wall, either side of the entry gable.
	brickAndCream(parent, south1, 15, 22, nil, 0.6)
	archWindow(parent, south1, 14.4, 4, 12)
	brickAndCream(parent, south2, 15, 22, nil, 0.6)
	archWindow(parent, south2, 14.4, 4, 12)

	-- Lower hipped roof, 2 px overhang, rising to the clerestory.
	Builder.hipSkirt(parent, "LowerRoof", 458, 230, 616, 417, 20, 21.2, 31, Palette.ROOF, Palette.ROOF_MATERIAL)

	-- Clerestory: cream walls with ribbon windows between the lower and upper roofs.
	local cn = Builder.frame(478, 250, 596, 250, cx, cy)
	local cs = Builder.frame(478, 397, 596, 397, cx, cy)
	local cw = Builder.frame(478, 250, 478, 397, cx, cy)
	local ce = Builder.frame(596, 250, 596, 397, cx, cy)
	for _, f in { cn, cs } do
		Builder.wall(parent, "Clerestory", f, 30.5, 35, WALL_FT, Palette.CREAM, M.Plaster, nil, 0.6)
	end
	for _, f in { cw, ce } do
		Builder.wall(parent, "Clerestory", f, 30.5, 35, WALL_FT, Palette.CREAM, M.Plaster)
	end
	for along = 8, 118, 11 do
		if along < 52 or along > 74 then -- the steeple stands in the middle of the north side
			Builder.window(parent, cn, along, 7, 32, 34.2, WALL_FT, Palette.GLASS, Palette.WHITE_TRIM, { sill = false })
		end
		Builder.window(parent, cs, along, 7, 32, 34.2, WALL_FT, Palette.GLASS, Palette.WHITE_TRIM, { sill = false })
	end
	for along = 10, 150, 11 do
		if along < 46 or along > 94 then -- the cross gable meets these walls in the middle
			Builder.window(parent, cw, along, 7, 32, 34.2, WALL_FT, Palette.GLASS, Palette.WHITE_TRIM, { sill = false })
			Builder.window(parent, ce, along, 7, 32, 34.2, WALL_FT, Palette.GLASS, Palette.WHITE_TRIM, { sill = false })
		end
	end

	-- Upper gable roof, ridge north-south, and the cross gable, ridge east-west.
	Builder.gableRoof(parent, "UpperRoof", 478, 250, 596, 397, 1.5, 35, 52, "Z", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.CREAM, M.Plaster, Palette.WHITE_TRIM)
	Builder.gableRoof(parent, "CrossRoof", 470, 296, 604, 336, 1.5, 35, 48, "X", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.CREAM, M.Plaster, Palette.WHITE_TRIM)
	-- Cross gable walls, standing on the lower roof.
	local crossW = Builder.frame(470, 296, 470, 336, cx, cy)
	local crossE = Builder.frame(604, 296, 604, 336, cx, cy)
	for _, f in { crossW, crossE } do
		Builder.wall(parent, "CrossGableWall", f, 25, 35, WALL_FT, Palette.CREAM, M.Plaster, nil, 0.6)
		local mid = Builder.frameLengthFt(f) / 2
		Builder.wallDisk(parent, "RoseWindowTrim", f, mid, 41, 7.2, FACE + 0.1, 0.3, Palette.CREAM_TRIM, M.Concrete, { collide = false })
		Builder.wallDisk(parent, "RoseWindow", f, mid, 41, 6, FACE + 0.3, 0.2, Palette.GLASS, M.Glass, { reflectance = 0.15 })
		Builder.onWall(parent, "RoseMullion", f, mid, 0.3, 38, 44, FACE + 0.45, 0.15, Palette.CREAM_TRIM, M.SmoothPlastic, { collide = false })
		Builder.onWall(parent, "RoseMullion", f, mid, 6, 40.85, 41.15, FACE + 0.45, 0.15, Palette.CREAM_TRIM, M.SmoothPlastic, { collide = false })
		Builder.window(parent, f, mid, 10, 29, 33.5, WALL_FT, Palette.GLASS, Palette.WHITE_TRIM, { sill = false, mullion = true })
	end
	for _, pts in { { 470, 296, 478, 296 }, { 470, 336, 478, 336 }, { 596, 296, 604, 296 }, { 596, 336, 604, 336 } } do
		local f = Builder.frame(pts[1], pts[2], pts[3], pts[4], cx, 316)
		Builder.wall(parent, "CrossGableCheek", f, 25, 35, WALL_FT, Palette.CREAM, M.Plaster)
	end
end

local function entryGable(parent: Instance)
	local cx, cy = 536, 423
	local pw = Builder.frame(487, 415, 487, 432, cx, cy)
	local ps = Builder.frame(487, 432, 585, 432, cx, cy)
	local pe = Builder.frame(585, 415, 585, 432, cx, cy)
	local doors: { Builder.Opening } = { { at = 12, w = 7, y0 = 0, y1 = 8.5 }, { at = 92.3, w = 7, y0 = 0, y1 = 8.5 } }

	Builder.wall(parent, "BrickBase", ps, 0, 3, WALL_FT, Palette.BRICK, M.Brick, doors, 0.6)
	Builder.wall(parent, "EIFS", ps, 3, 30, WALL_FT, Palette.CREAM, M.Plaster, doors, 0.6)
	for _, f in { pw, pe } do
		Builder.wall(parent, "BrickBase", f, 0, 3, WALL_FT, Palette.BRICK, M.Brick)
		Builder.wall(parent, "EIFS", f, 3, 30, WALL_FT, Palette.CREAM, M.Plaster)
	end
	local length = Builder.frameLengthFt(ps)

	for _, along in { 12, 92.3 } do
		glassDoor(parent, ps, along, 7, 8.5)
		-- Flat canopy on two white posts.
		Builder.onWall(parent, "Canopy", ps, along, 11, 9.6, 10.4, FACE + ft(2.5), ft(5), Palette.CREAM_TRIM, M.Concrete)
		for _, side in { -1, 1 } do
			Builder.onWall(parent, "CanopyPost", ps, along + side * 5, 0.6, 0, 9.6, FACE + ft(4.6), ft(0.6), Palette.WHITE_TRIM, M.SmoothPlastic)
		end
		Builder.onWall(parent, "CanopyLight", ps, along, 1.2, 9.4, 9.6, FACE + ft(2.5), ft(1.2), Palette.LAMP, M.Neon, { collide = false })
	end
	-- Tall arched sanctuary windows.
	for _, along in { 33, 42.6, 52.2, 61.8, 71.4 } do
		Builder.window(parent, ps, along, 4, 5, 20, WALL_FT, Palette.GLASS, Palette.CREAM_TRIM, { archTop = true, mullion = true })
	end
	-- Brick corner piers and a cornice.
	for _, along in { 1.5, length - 1.5 } do
		Builder.onWall(parent, "Pier", ps, along, 3, 0, 30, FACE + 0.35, 0.7, Palette.BRICK_DARK, M.Brick)
		Builder.onWall(parent, "PierCap", ps, along, 3.4, 30, 30.6, FACE + 0.4, 0.8, Palette.CREAM_TRIM, M.Concrete, { collide = false })
	end
	Builder.onWall(parent, "Cornice", ps, length / 2, length + 1.6, 29.2, 30, FACE + 0.3, 0.6, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })

	Builder.gableRoof(parent, "EntryGableRoof", 487, 415, 585, 432, 1.5, 30, 44, "Z", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.CREAM, M.Plaster, Palette.WHITE_TRIM)
	-- Round louvered vent in the gable.
	Builder.wallDisk(parent, "VentTrim", ps, length / 2, 36, 5.6, FACE + 0.15, 0.3, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	Builder.wallDisk(parent, "Vent", ps, length / 2, 36, 4.6, FACE + 0.3, 0.2, Palette.CREAM_TRIM, M.SmoothPlastic, { collide = false })
	for y = 34.5, 37.5, 0.75 do
		Builder.onWall(parent, "Louver", ps, length / 2, 3.6, y - 0.12, y + 0.12, FACE + 0.45, 0.12, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	end
end

local function signTower(parent: Instance)
	local cx, cy = 539, 228
	local front = Builder.frame(517, 220, 561, 220, cx, cy)
	local west = Builder.frame(517, 220, 517, 233, cx, cy)
	local east = Builder.frame(561, 220, 561, 233, cx, cy)
	local back = Builder.frame(517, 233, 561, 233, cx, cy)

	Builder.wall(parent, "Brick", front, 0, 28, WALL_FT, Palette.BRICK, M.Brick, nil, 0.6)
	Builder.wall(parent, "EIFS", front, 28, 45, WALL_FT, Palette.CREAM, M.Plaster, nil, 0.6)
	for _, f in { west, east } do
		Builder.wall(parent, "Brick", f, 0, 28, WALL_FT, Palette.BRICK, M.Brick)
		Builder.wall(parent, "EIFS", f, 28, 45, WALL_FT, Palette.CREAM, M.Plaster)
	end
	Builder.wall(parent, "EIFS", back, 20, 45, WALL_FT, Palette.CREAM, M.Plaster, nil, 0.6)
	Builder.slab(parent, "Coping", 516.5, 219.5, 561.5, 233.5, 45, 45.8, Palette.WHITE_TRIM, M.Concrete)
	-- Pediment over the middle, with white coping on the rakes.
	Builder.gableRoof(parent, "Pediment", 522, 220, 556, 233, 0.5, 45.8, 51.5, "Z", Palette.WHITE_TRIM, M.Concrete, Palette.CREAM, M.Plaster)

	local mid = Builder.frameLengthFt(front) / 2
	-- Sign panel with maroon bands. Left blank: no lettering.
	Builder.onWall(parent, "SignPanel", front, mid, 33, 33.6, 43.4, FACE + 0.15, 0.3, Palette.CREAM_LIGHT, M.Plaster)
	for _, y in { 33.6, 42.9 } do
		Builder.onWall(parent, "SignBand", front, mid, 33.4, y - 0.4, y + 0.4, FACE + 0.35, 0.15, Palette.MAROON, M.SmoothPlastic, { collide = false })
	end

	-- Brick arch, recessed frame in darker brick with a cream stone edge.
	local archTop = 22
	local archFront = FACE + 0.5
	Builder.wallDisk(parent, "ArchTrim", front, mid, archTop, 23.6, FACE + 0.15, 0.3, Palette.CREAM_TRIM, M.Concrete, { collide = false })
	for _, side in { -1, 1 } do
		Builder.onWall(parent, "ArchTrim", front, mid + side * 11.4, 0.8, 0, archTop, FACE + 0.15, 0.3, Palette.CREAM_TRIM, M.Concrete, { collide = false })
	end
	Builder.onWall(parent, "Arch", front, mid, 22, 0, archTop, FACE + 0.25, 0.5, Palette.BRICK_DARK, M.Brick)
	Builder.wallDisk(parent, "Arch", front, mid, archTop, 22, FACE + 0.25, 0.5, Palette.BRICK_DARK, M.Brick)
	-- Two tall windows: dark glass below, frosted cream panels with arched tops above.
	local archThickFt = archFront * 2 / ft(1)
	for _, side in { -1, 1 } do
		local along = mid + side * 4
		Builder.window(parent, front, along, 3.5, 3, 9, archThickFt, Palette.GLASS, Palette.WHITE_TRIM, { mullion = true })
		Builder.window(parent, front, along, 3.5, 9.6, 22, archThickFt, Palette.CREAM_LIGHT, Palette.WHITE_TRIM, {
			archTop = true,
			sill = false,
			material = M.SmoothPlastic,
			transparency = 0,
		})
	end
end

local function steeple(parent: Instance)
	local base = p(537, 262)
	local white, whiteMat = Palette.STEEPLE_WHITE, M.SmoothPlastic
	local function box(name: string, width: number, y0: number, y1: number, color: Color3?)
		Builder.part(parent, name, Vector3.new(ft(width), ft(y1 - y0), ft(width)), CFrame.new(base + Vector3.new(0, ft((y0 + y1) / 2), 0)), color or white, whiteMat)
	end
	box("SteepleBase", 10, 40, 57)
	box("SteepleCornice", 11.2, 57, 57.8)
	box("SteepleCornice", 10.6, 56.2, 57)
	-- Corner trim boards.
	for _, c in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local pos = base + Vector3.new(c[1] * ft(4.9), ft(48.5), c[2] * ft(4.9))
		Builder.part(parent, "SteepleCorner", Vector3.new(ft(0.6), ft(17), ft(0.6)), CFrame.new(pos), Palette.CREAM_TRIM, whiteMat)
	end
	-- Belfry with louvered openings on four sides.
	Builder.column(parent, "Belfry", base + Vector3.new(0, ft(57.8), 0), ft(8), ft(6.4), white, whiteMat)
	for i = 0, 3 do
		local dir = CFrame.Angles(0, i * math.pi / 2, 0).LookVector
		local pos = base + dir * ft(3.85) + Vector3.new(0, ft(61), 0)
		local cf = CFrame.lookAt(pos, pos + dir)
		Builder.part(parent, "BelfryOpening", Vector3.new(ft(2.6), ft(4.6), ft(0.3)), cf, Palette.DARK_FIXTURE, whiteMat, { collide = false })
		for k = 0, 4 do
			local slat = cf * CFrame.new(0, ft(-1.8 + k * 0.9), ft(-0.2))
			Builder.part(parent, "Louver", Vector3.new(ft(2.6), ft(0.18), ft(0.2)), slat, white, whiteMat, { collide = false })
		end
	end
	Builder.column(parent, "BelfryCap", base + Vector3.new(0, ft(64.2), 0), ft(8.8), ft(0.7), white, whiteMat)
	-- Tapered spire.
	local spireBottom, spireTop = 64.9, 82
	local segments = 20
	for i = 0, segments - 1 do
		local t0 = i / segments
		local dia = 6.6 * (1 - t0) + 0.35 * t0
		local y0 = spireBottom + (spireTop - spireBottom) * t0
		local h = (spireTop - spireBottom) / segments
		Builder.column(parent, "Spire", base + Vector3.new(0, ft(y0), 0), ft(dia), ft(h) + 0.02, white, whiteMat)
	end
	Builder.part(parent, "Finial", Vector3.new(ft(0.9), ft(0.9), ft(0.9)), CFrame.new(base + Vector3.new(0, ft(spireTop + 0.3), 0)), Palette.METAL, M.Metal, { shape = Enum.PartType.Ball })
end

local function porteCochere(parent: Instance)
	-- East end stops short so the 1.5 px overhang ends at the sanctuary wall, not inside it.
	local h = PORTE_HEIGHT_FT
	Builder.gableRoof(parent, "PorteRoof", 430, 259, 458.5, 283, 1.5, h, h + 7.5, "X", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.CREAM, M.Plaster, Palette.WHITE_TRIM, { max = true })
	Builder.slab(parent, "Soffit", 430, 259, 460, 283, h - 0.3, h, Palette.WHITE_TRIM, M.SmoothPlastic)
	-- Cream stucco walls with an arched opening on each open side (west front, north, south).
	local sides = {
		{ f = Builder.frame(430, 259, 430, 283, 445, 271), width = 13 },
		{ f = Builder.frame(430, 259, 460, 259, 445, 271), width = 16 },
		{ f = Builder.frame(430, 283, 460, 283, 445, 271), width = 16 },
	}
	for i, side in sides do
		local f, width = side.f, side.width
		local at = Builder.frameLengthFt(f) / 2
		local extend = if i == 1 then 0.6 else 0
		Builder.wall(parent, "Stucco", f, 0, h, WALL_FT, Palette.CREAM, M.Plaster, { { at = at, w = width, y0 = 0, y1 = h } }, extend)
		-- Elliptical arch head: thin slices filling from the arch curve up to the wall top.
		local spring, rise, slices = h - 7, 5, 14
		local sliceW = width / slices
		for k = 0, slices - 1 do
			local s = -width / 2 + (k + 0.5) * sliceW
			local top = spring + rise * math.sqrt(math.max(0, 1 - (s / (width / 2)) ^ 2))
			Builder.onWall(parent, "ArchHead", f, at + s, sliceW + 0.02, top, h, 0, ft(WALL_FT), Palette.CREAM, M.Plaster)
		end
		Builder.onWall(parent, "Cap", f, at, Builder.frameLengthFt(f) + extend * 2, h - 0.4, h + 0.2, FACE + 0.15, 0.3, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	end
	Builder.disk(parent, "PorteLight", 445, 271, 1, h - 0.6, h - 0.3, Palette.LAMP, M.Neon, { collide = false })
end

local function connector(parent: Instance)
	local cx, cy = 625, 330
	local north = Builder.frame(614, 247, 637, 247, cx, cy)
	local west = Builder.frame(614, 415, 614, 429, cx, cy)
	local eastStub = Builder.frame(637, 247, 637, 252, cx, cy)
	local southUpper = Builder.frame(614, 429, 637, 429, cx, cy)
	local door: Builder.Opening = { at = 12.2, w = 7, y0 = 0, y1 = 8.5 }

	Builder.wall(parent, "Brick", north, 0, 18, WALL_FT, Palette.BRICK, M.Brick, { door }, 0.6)
	glassDoor(parent, north, 12.2, 7, 8.5)
	for _, along in { 5, 19.4 } do
		Builder.window(parent, north, along, 3, 1.5, 8.5, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME, { sill = false })
	end
	Builder.window(parent, north, 12.2, 11, 9.2, 11.5, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME, { sill = false })
	Builder.wall(parent, "Brick", west, 0, 18, WALL_FT, Palette.BRICK, M.Brick)
	Builder.wall(parent, "Brick", eastStub, 0, 18, WALL_FT, Palette.BRICK, M.Brick)
	Builder.wall(parent, "Brick", southUpper, 14.5, 18, WALL_FT, Palette.BRICK, M.Brick)
	for _, f in { north, west, eastStub, southUpper } do
		Builder.wall(parent, "Coping", f, 18, 18.8, 1.8, Palette.WHITE_TRIM, M.Concrete, nil, 0.3)
	end
	-- Roof over the two ends only; the courtyard between them (px 283.4 to 406) is open to the sky.
	Builder.slab(parent, "Roof", 614, 247, 637, 283.4, 17.6, 18.3, Palette.MEMBRANE, M.Rubber)
	Builder.slab(parent, "Roof", 614, 406, 637, 429, 17.6, 18.3, Palette.MEMBRANE, M.Rubber)
	-- Rooftop units.
	for _, y in { 256, 409 } do
		Builder.slab(parent, "RooftopUnit", 618.5, y, 633.5, y + 16, 18.3, 22.6, Palette.HVAC, M.Metal)
		Builder.disk(parent, "UnitFan", 626, y + 5, 3.2, 22.6, 22.8, Palette.DARK_FIXTURE, M.Metal)
		Builder.disk(parent, "UnitFan", 626, y + 12, 3.2, 22.6, 22.8, Palette.DARK_FIXTURE, M.Metal)
	end
end

local function hall(parent: Instance)
	local cx, cy = 695, 340
	local north = Builder.frame(637, 252, 754, 252, cx, cy)
	local south = Builder.frame(637, 429, 754, 429, cx, cy)
	local east = Builder.frame(754, 252, 754, 429, cx, cy)
	local west = Builder.frame(637, 252, 637, 429, cx, cy)

	local function siding(f: Builder.Frame, openings: { Builder.Opening }?, extendFt: number?)
		Builder.wall(parent, "Wainscot", f, 0, 3.5, WALL_FT, Palette.WAINSCOT, Palette.SIDING_MATERIAL, openings, extendFt)
		Builder.wall(parent, "Siding", f, 3.5, 24, WALL_FT, Palette.HALL_BEIGE, Palette.SIDING_MATERIAL, openings, extendFt)
		local lengthFt = Builder.frameLengthFt(f)
		Builder.onWall(parent, "BaseTrim", f, lengthFt / 2, lengthFt + (extendFt or 0) * 2, 3.3, 3.7, FACE + 0.1, 0.2, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
		for _, along in { 0, lengthFt } do
			Builder.onWall(parent, "CornerTrim", f, along, 0.9, 0, 24, FACE + 0.15, 0.3, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
		end
	end

	siding(north, nil, 0.6)
	-- The west end of the north wall, next to the connector, is brick (Google Earth).
	Builder.onWall(parent, "BrickEnd", north, 7, 14, 0, 24, FACE + 0.1, 0.2, Palette.BRICK, M.Brick, { collide = false })
	steelDoor(parent, north, 30, Palette.HALL_DOOR)
	steelDoor(parent, north, 95, Palette.HALL_DOOR)
	siding(south, { { at = 62.2, w = 110, y0 = 0, y1 = 12 } }, 0.6)
	-- East gable end: plain wall with a dark door near each corner (Google Earth).
	siding(east)
	steelDoor(parent, east, 9, Palette.DOOR_DARK)
	steelDoor(parent, east, 166.5, Palette.DOOR_DARK)
	siding(west, { { at = 94.2, w = 188.3, y0 = 0, y1 = 18 } })

	-- Downspouts along the two eave walls.
	for _, f in { north, south } do
		for _, along in { 2, 62, 122 } do
			Builder.onWall(parent, "Downspout", f, along, 0.5, 0, 23.6, FACE + 0.35, 0.5, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
		end
	end

	Builder.gableRoof(parent, "HallRoof", 637, 252, 754, 429, 2, 24, 32, "X", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.HALL_BEIGE, Palette.SIDING_MATERIAL, Palette.WHITE_TRIM)
end

local function entryWing(parent: Instance)
	local cx, cy = 690, 438
	local points = { { 614, 429 }, { 614, 434 }, { 622, 442 }, { 640, 446 }, { 662, 447 }, { 754, 447 }, { 754, 429 } }
	local frames: { Builder.Frame } = {}
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		frames[i] = Builder.frame(a[1], a[2], b[1], b[2], cx, cy)
	end
	local front = frames[5] -- (662,447) to (754,447)
	local openingsFor: { [number]: { Builder.Opening } } = {
		[5] = { { at = 29.3, w = 47.9, y0 = 0, y1 = 12 } }, -- behind the door bay
	}
	for i, f in frames do
		Builder.wall(parent, "Brick", f, 0, 15, WALL_FT, Palette.BRICK, M.Brick, openingsFor[i], 0.4)
		Builder.wall(parent, "Coping", f, 15, 15.8, 1.8, Palette.WHITE_TRIM, M.Concrete, nil, 0.5)
	end
	-- Windows around the curved west end, then a window and a service door east of the bay.
	Builder.window(parent, frames[2], 6, 3, 2, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	Builder.window(parent, frames[3], 6.5, 3, 2, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	Builder.window(parent, frames[3], 13.5, 3, 2, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	Builder.window(parent, frames[4], 7.8, 3, 2, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	Builder.window(parent, frames[4], 15.6, 3, 2, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	Builder.window(parent, front, 67, 4, 3, 9, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME)
	steelDoor(parent, front, 85, Palette.DOOR_DARK)

	-- Flat roof, stepped to stay inside the angled walls at the west end.
	Builder.slab(parent, "Roof", 662, 429, 754, 447, 14.4, 15, Palette.MEMBRANE, M.Rubber)
	Builder.slab(parent, "Roof", 640, 429, 662, 446, 14.4, 15, Palette.MEMBRANE, M.Rubber)
	Builder.slab(parent, "Roof", 626, 429, 640, 443, 14.4, 15, Palette.MEMBRANE, M.Rubber)
	Builder.slab(parent, "Roof", 617, 429, 626, 437, 14.4, 15, Palette.MEMBRANE, M.Rubber)
	Builder.slab(parent, "Roof", 614, 429, 617, 434, 14.4, 15, Palette.MEMBRANE, M.Rubber)

	-- Door bay: projects a little and stands taller, with four glass doors and a white cross.
	local bx, by = 689.5, 448.5
	local bay = Builder.frame(667, 450, 712, 450, bx, by)
	local bayW = Builder.frame(667, 447, 667, 450, bx, by)
	local bayE = Builder.frame(712, 447, 712, 450, bx, by)
	local doorAt = { 8, 16, 31.9, 39.9 }
	local openings: { Builder.Opening } = {}
	for _, along in doorAt do
		table.insert(openings, { at = along, w = 6, y0 = 0, y1 = 12 })
	end
	Builder.wall(parent, "Brick", bay, 0, 17, WALL_FT, Palette.BRICK, M.Brick, openings, 0.6)
	Builder.wall(parent, "Brick", bayW, 0, 17, WALL_FT, Palette.BRICK, M.Brick)
	Builder.wall(parent, "Brick", bayE, 0, 17, WALL_FT, Palette.BRICK, M.Brick)
	for _, f in { bay, bayW, bayE } do
		Builder.wall(parent, "Coping", f, 17, 17.8, 1.8, Palette.WHITE_TRIM, M.Concrete, nil, 0.5)
	end
	Builder.slab(parent, "BayRoof", 667, 447, 712, 450, 16.4, 17, Palette.MEMBRANE, M.Rubber)
	for _, along in doorAt do
		glassDoor(parent, bay, along, 6, 9)
		Builder.window(parent, bay, along, 6, 9.6, 12, WALL_FT, Palette.GLASS, Palette.DOOR_FRAME, { sill = false, mullion = true })
	end
	local crossAt = 23.95
	Builder.onWall(parent, "Cross", bay, crossAt, 1.1, 3, 12.5, FACE + 0.15, 0.3, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	Builder.onWall(parent, "Cross", bay, crossAt, 5, 9, 10.1, FACE + 0.15, 0.3, Palette.WHITE_TRIM, M.SmoothPlastic, { collide = false })
	Builder.onWall(parent, "BayLight", bay, crossAt, 30, 13.2, 13.5, FACE + 0.2, 0.4, Palette.LAMP, M.Neon, { collide = false })
end

local function flagpole(parent: Instance)
	local base = p(506, 213)
	Builder.column(parent, "FlagpoleBase", base, ft(2), ft(0.8), Palette.CONCRETE, M.Concrete)
	Builder.column(parent, "Flagpole", base, ft(0.35), ft(30), Palette.METAL, M.Metal)
	Builder.part(parent, "FlagpoleBall", Vector3.new(ft(0.7), ft(0.7), ft(0.7)), CFrame.new(base + Vector3.new(0, ft(30.3), 0)), Palette.METAL, M.Metal, { shape = Enum.PartType.Ball })
end

function Church.build(parent: Folder)
	local floors = Builder.folder("Floors", parent)
	-- Grey concrete floor slabs.
	Builder.slab(floors, "SanctuaryFloor", 460, 232, 614, 415, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "EntryGableFloor", 487, 415, 585, 432, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "TowerFloor", 517, 220, 561, 232, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "ConnectorFloor", 614, 247, 637, 429, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "HallFloor", 637, 252, 754, 429, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "WingFloor", 614, 429, 754, 447, 0, 0.55, Palette.FLOOR, M.Concrete)
	Builder.slab(floors, "BayFloor", 667, 447, 712, 450, 0, 0.55, Palette.FLOOR, M.Concrete)

	sanctuary(Builder.folder("Sanctuary", parent))
	entryGable(Builder.folder("EntryGable", parent))
	signTower(Builder.folder("SignTower", parent))
	steeple(Builder.folder("Steeple", parent))
	porteCochere(Builder.folder("PorteCochere", parent))
	connector(Builder.folder("Connector", parent))
	hall(Builder.folder("FellowshipHall", parent))
	entryWing(Builder.folder("EntryWing", parent))
	flagpole(Builder.folder("Flagpole", parent))
end

return Church
