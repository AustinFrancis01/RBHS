--!strict
-- A handful of parked cars, placed where cars sit in the satellite imagery and snapped to stalls.

local Builder = require(script.Parent.Parent.Builder)
local MapConfig = require(script.Parent.Parent.MapConfig)

local ft = Builder.ft
local M = Enum.Material
local rgb = Color3.fromRGB

local GLASS = rgb(28, 32, 38)
local TIRE = rgb(26, 26, 28)
local TRIM = rgb(40, 40, 42)
local CHROME = rgb(185, 188, 192)

type Kind = "sedan" | "suv" | "pickup"

type Spec = {
	length: number,
	width: number,
	bodyTop: number,
	roofTop: number,
	cabinFront: number, -- feet from the car's center toward the nose
	cabinBack: number,
	wheelBase: number,
	wheelDia: number,
}

local SPECS: { [Kind]: Spec } = {
	sedan = { length = 15.8, width = 6.1, bodyTop = 3.2, roofTop = 4.7, cabinFront = 2.2, cabinBack = -4.8, wheelBase = 9.2, wheelDia = 2.2 },
	suv = { length = 16.2, width = 6.5, bodyTop = 3.6, roofTop = 5.9, cabinFront = 3.0, cabinBack = -7.2, wheelBase = 9.6, wheelDia = 2.5 },
	pickup = { length = 19, width = 6.6, bodyTop = 3.8, roofTop = 6.3, cabinFront = 3.4, cabinBack = -2.2, wheelBase = 12, wheelDia = 2.6 },
}

local Cars = {}

-- Builds a car centered at the px point; heading is degrees clockwise from north (0 = nose north).
local function car(parent: Instance, name: string, x: number, y: number, heading: number, kind: Kind, color: Color3)
	local spec = SPECS[kind]
	local model = Instance.new("Model")
	model.Name = name
	local origin = CFrame.new(Builder.p(x, y)) * CFrame.Angles(0, -math.rad(heading), 0)
	-- Local frame: -Z is the nose, +X is the right side, Y is up. Values in feet.
	local function add(partName: string, sx: number, sy: number, sz: number, px: number, py: number, pz: number, c: Color3, mat: Enum.Material, opts: Builder.Opts?, turn: CFrame?): BasePart
		local cf = origin * CFrame.new(ft(px), ft(py), ft(pz)) * (turn or CFrame.identity)
		return Builder.part(model, partName, Vector3.new(ft(sx), ft(sy), ft(sz)), cf, c, mat, opts)
	end

	local L, W = spec.length, spec.width
	local ground = 0.9
	local body = add("Body", W, spec.bodyTop - ground, L, 0, (ground + spec.bodyTop) / 2, 0, color, M.SmoothPlastic, { reflectance = 0.08 })
	model.PrimaryPart = body
	-- Bumpers.
	add("Bumper", W + 0.1, 0.7, 0.5, 0, ground + 0.35, -L / 2 - 0.1, TRIM, M.Plastic)
	add("Bumper", W + 0.1, 0.7, 0.5, 0, ground + 0.35, L / 2 + 0.1, TRIM, M.Plastic)

	-- Cabin: dark glass box with a body-colored roof, and sloped windshield and rear glass.
	local cabinLength = spec.cabinFront - spec.cabinBack
	local cabinMid = -(spec.cabinFront + spec.cabinBack) / 2
	local cabinH = spec.roofTop - spec.bodyTop
	add("Cabin", W - 0.5, cabinH - 0.2, cabinLength, 0, spec.bodyTop + (cabinH - 0.2) / 2, cabinMid, GLASS, M.Glass, { reflectance = 0.2 })
	add("Roof", W - 0.6, 0.25, cabinLength - 0.4, 0, spec.roofTop - 0.12, cabinMid, color, M.SmoothPlastic, { reflectance = 0.08 })
	local windshield = 1.8
	add("Windshield", W - 0.5, cabinH - 0.2, windshield, 0, spec.bodyTop + (cabinH - 0.2) / 2, -spec.cabinFront - windshield / 2, GLASS, M.Glass, { className = "WedgePart", reflectance = 0.2 })
	if kind ~= "suv" then
		add("RearGlass", W - 0.5, cabinH - 0.2, 1.4, 0, spec.bodyTop + (cabinH - 0.2) / 2, -spec.cabinBack + 0.7, GLASS, M.Glass, { className = "WedgePart", reflectance = 0.2 }, CFrame.Angles(0, math.pi, 0))
	end
	-- Door pillars.
	for _, side in { -1, 1 } do
		add("Pillar", 0.2, cabinH - 0.2, 0.4, side * (W / 2 - 0.2), spec.bodyTop + (cabinH - 0.2) / 2, cabinMid, color, M.SmoothPlastic, { collide = false })
		add("Mirror", 0.6, 0.4, 0.3, side * (W / 2 + 0.2), spec.bodyTop + 0.3, -spec.cabinFront + 0.3, color, M.SmoothPlastic, { collide = false })
		add("DoorSeam", 0.05, spec.bodyTop - ground - 0.4, 0.05, side * (W / 2 + 0.01), (ground + spec.bodyTop) / 2, cabinMid, TRIM, M.SmoothPlastic, { collide = false })
	end

	-- Pickup bed.
	if kind == "pickup" then
		local bedFront, bedBack = -spec.cabinBack + 0.3, L / 2
		local bedLen = bedBack - bedFront
		add("BedFloor", W - 0.6, 0.2, bedLen, 0, spec.bodyTop - 1.2, (bedFront + bedBack) / 2, TRIM, M.DiamondPlate, { collide = false })
		body.Size = Vector3.new(ft(W), ft(spec.bodyTop - ground - 1.3), ft(L))
		body.CFrame = origin * CFrame.new(0, ft(ground + (spec.bodyTop - ground - 1.3) / 2), 0)
		for _, side in { -1, 1 } do
			add("BedWall", 0.3, 1.3, bedLen, side * (W / 2 - 0.15), spec.bodyTop - 0.65, (bedFront + bedBack) / 2, color, M.SmoothPlastic)
		end
		add("Tailgate", W, 1.3, 0.3, 0, spec.bodyTop - 0.65, L / 2 - 0.15, color, M.SmoothPlastic)
		add("Hood", W, 1.3, -spec.cabinFront + L / 2 - 0.0, 0, spec.bodyTop - 0.65, (-L / 2 - spec.cabinFront) / 2, color, M.SmoothPlastic)
	end

	-- Wheels with hubcaps.
	for _, side in { -1, 1 } do
		for _, axle in { -1, 1 } do
			local wx, wz = side * (W / 2 - 0.35), axle * spec.wheelBase / 2
			add("Tire", 0.8, spec.wheelDia, spec.wheelDia, wx, spec.wheelDia / 2, wz, TIRE, M.Rubber, { shape = Enum.PartType.Cylinder })
			add("Hubcap", 0.1, spec.wheelDia * 0.55, spec.wheelDia * 0.55, wx + side * 0.42, spec.wheelDia / 2, wz, CHROME, M.Metal, { shape = Enum.PartType.Cylinder, collide = false })
		end
	end

	-- Lights and grille.
	for _, side in { -1, 1 } do
		add("Headlight", 1.2, 0.45, 0.1, side * (W / 2 - 0.9), spec.bodyTop - 0.5, -L / 2 - 0.02, rgb(240, 240, 228), M.Neon, { collide = false })
		add("Taillight", 1.1, 0.45, 0.1, side * (W / 2 - 0.8), spec.bodyTop - 0.5, L / 2 + 0.02, rgb(150, 20, 24), M.Neon, { collide = false })
	end
	add("Grille", W * 0.45, 0.6, 0.1, 0, spec.bodyTop - 0.9, -L / 2 - 0.03, TRIM, M.Metal, { collide = false })
	add("Plate", 1, 0.5, 0.05, 0, ground + 0.9, L / 2 + 0.38, rgb(230, 230, 222), M.SmoothPlastic, { collide = false })

	model.Parent = parent
end

-- Center of the stall containing a px coordinate, on the stall grid starting at `start`.
local function stall(value: number, start: number): number
	local step = MapConfig.STALL_PX
	return start + (math.floor((value - start) / step) + 0.5) * step
end

function Cars.build(parent: Folder)
	local south = MapConfig.SOUTH_STALL_START_X
	local east = MapConfig.EAST_STALL_START_Y
	local westTop = MapConfig.WEST_TOP_STALL_START_X

	-- South lot, row A (north half faces the building, south half faces away), then row B.
	car(parent, "NavySedan", stall(530, south), 471.5, 0, "sedan", rgb(34, 44, 74))
	car(parent, "WhiteSedan", stall(547, south), 489, 180, "sedan", rgb(236, 236, 232))
	car(parent, "SilverSedan", stall(760, south), 471.5, 0, "sedan", rgb(172, 174, 178))
	car(parent, "WhiteSUV", stall(588, south), 541, 180, "suv", rgb(228, 228, 224))
	car(parent, "BlackSUV", stall(714, south), 541, 180, "suv", rgb(22, 22, 24))
	-- East lot, west half of the double row, nose east.
	car(parent, "GraySUV", 852.5, stall(405, east), 90, "suv", rgb(88, 92, 96))
	-- West lot, top row, nose north.
	car(parent, "RedSedan", stall(380, westTop), 174.5, 0, "sedan", rgb(150, 28, 32))
	-- White pickup on the grass beside the outbuilding.
	car(parent, "WhitePickup", 449, 590, 0, "pickup", rgb(240, 240, 236))
end

return Cars
