--!strict
-- The white metal storage building south of the lot, with a red gable roof and red corner trim.

local Builder = require(script.Parent.Parent.Builder)
local Palette = require(script.Parent.Parent.Palette)

local ft = Builder.ft
local M = Enum.Material

local WALL_FT = 0.6
local FACE = ft(WALL_FT) / 2

local Outbuilding = {}

function Outbuilding.build(parent: Folder)
	local cx, cy = 489, 588
	local north = Builder.frame(460, 572, 518, 572, cx, cy)
	local south = Builder.frame(460, 605, 518, 605, cx, cy)
	local east = Builder.frame(518, 572, 518, 605, cx, cy)
	local west = Builder.frame(460, 572, 460, 605, cx, cy)

	Builder.slab(parent, "Slab", 459, 571, 519, 606, 0, 0.5, Palette.CONCRETE, M.Concrete)
	Builder.slab(parent, "Apron", 470, 562, 508, 571, 0, 0.3, Palette.CONCRETE, M.Concrete)

	for _, f in { north, south } do
		Builder.wall(parent, "Wall", f, 0, 13, WALL_FT, Palette.OUTBUILDING_WALL, M.Metal, nil, 0.3)
	end
	for _, f in { east, west } do
		Builder.wall(parent, "Wall", f, 0, 13, WALL_FT, Palette.OUTBUILDING_WALL, M.Metal)
	end

	-- Red trim at the corners, and dividing the long walls into thirds (as seen from the south).
	for _, f in { north, south, east, west } do
		local length = Builder.frameLengthFt(f)
		local marks = { 0, length }
		if f == north or f == south then
			table.insert(marks, length / 3)
			table.insert(marks, length * 2 / 3)
		end
		for _, along in marks do
			Builder.onWall(parent, "Trim", f, along, 0.8, 0, 13, FACE + 0.1, 0.2, Palette.OUTBUILDING_TRIM, M.SmoothPlastic, { collide = false })
		end
		Builder.onWall(parent, "BaseTrim", f, length / 2, length + 0.6, 0, 0.5, FACE + 0.1, 0.2, Palette.OUTBUILDING_TRIM, M.SmoothPlastic, { collide = false })
	end

	-- Overhead door facing the lot, with panel seams, and a walk door beside it.
	local doorAt = Builder.frameLengthFt(north) / 2
	Builder.onWall(parent, "OverheadDoor", north, doorAt, 10, 0, 10, FACE + 0.08, 0.16, Palette.WHITE_TRIM, M.Metal)
	for y = 2, 8, 2 do
		Builder.onWall(parent, "DoorSeam", north, doorAt, 10, y - 0.06, y + 0.06, FACE + 0.18, 0.05, Palette.CREAM_TRIM, M.SmoothPlastic, { collide = false })
	end
	Builder.onWall(parent, "DoorTrim", north, doorAt, 10.8, 10, 10.5, FACE + 0.12, 0.2, Palette.OUTBUILDING_TRIM, M.SmoothPlastic, { collide = false })
	Builder.onWall(parent, "WalkDoor", north, doorAt + 14, 3.2, 0, 7, FACE + 0.08, 0.16, Palette.WHITE_TRIM, M.Metal)
	Builder.onWall(parent, "Knob", north, doorAt + 15.1, 0.25, 3.3, 3.55, FACE + 0.25, 0.25, Palette.METAL, M.Metal, { collide = false })

	Builder.gableRoof(parent, "Roof", 460, 572, 518, 605, 1, 13, 18, "X", Palette.ROOF, Palette.ROOF_MATERIAL, Palette.OUTBUILDING_WALL, M.Metal, Palette.WHITE_TRIM)
end

return Outbuilding
