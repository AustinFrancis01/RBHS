--!strict
-- Trees and shrubs around the site: woods to the south, east and southwest, pines along I-70
-- to the north, lawn trees east of the hall, and shrubs along the building.

local Plants = require(script.Parent.Parent.Plants)

local Landscape = {}

-- Left of the diagonal drive on the west edge of the lot.
local function westOfDrive(x: number, y: number): boolean
	local driveX = 195 + (y - 192) * (115 / 260)
	return x < driveX - 20
end

function Landscape.build(parent: Folder)
	local rng = Random.new(3220)

	-- South woods, leaving the lawn around the outbuilding open.
	for _ = 1, 48 do
		local x = rng:NextNumber(160, 985)
		local y = rng:NextNumber(598, 668)
		if x > 380 and x < 720 then
			y = rng:NextNumber(632, 668)
		end
		Plants.tree(parent, x, y, rng:NextNumber(35, 60), rng)
	end
	-- East woods and brush beyond the east lot.
	for _ = 1, 22 do
		Plants.tree(parent, rng:NextNumber(928, 988), rng:NextNumber(150, 600), rng:NextNumber(28, 55), rng)
	end
	-- Southwest woods, west of the drive.
	local placed = 0
	while placed < 22 do
		local x, y = rng:NextNumber(155, 300), rng:NextNumber(300, 600)
		if westOfDrive(x, y) then
			Plants.tree(parent, x, y, rng:NextNumber(35, 60), rng)
			placed += 1
		end
	end
	-- A few lawn trees northwest of the entrance.
	for _, pos in { { 165, 250 }, { 172, 300 }, { 180, 160 } } do
		Plants.tree(parent, pos[1], pos[2], rng:NextNumber(30, 40), rng)
	end
	-- Pines along the I-70 side.
	for _ = 1, 16 do
		Plants.pine(parent, rng:NextNumber(200, 980), rng:NextNumber(136, 162), rng:NextNumber(25, 45))
	end
	-- Lawn trees east of the hall and in the courtyard north of it, and small conifers
	-- beside the hall's east doors.
	for _, pos in { { 792, 300 }, { 792, 370 }, { 792, 442 }, { 700, 236 }, { 770, 236 } } do
		Plants.tree(parent, pos[1], pos[2], rng:NextNumber(18, 28), rng)
	end
	for _, pos in { { 765, 268 }, { 765, 400 } } do
		Plants.pine(parent, pos[1], pos[2], rng:NextNumber(11, 14))
	end
	-- Shrubs along the south front, the north wall and the curved entry wing.
	for x = 492, 582, 5.5 do
		Plants.shrub(parent, x, 436.5, 5, rng)
	end
	for x = 465, 513, 6 do
		Plants.shrub(parent, x, 228, 4, rng)
	end
	for x = 565, 610, 6 do
		Plants.shrub(parent, x, 228, 4, rng)
	end
	for x = 620, 658, 5 do
		Plants.shrub(parent, x, 452, 4, rng)
	end
	for y = 272, 398, 9 do
		Plants.shrub(parent, 757, y, 3.5, rng)
	end
end

return Landscape
