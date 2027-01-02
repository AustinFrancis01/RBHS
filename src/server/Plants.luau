--!strict
-- Trees and shrubs. Positions are survey px, sizes in feet.

local Builder = require(script.Parent.Builder)
local Palette = require(script.Parent.Palette)

local ft = Builder.ft

local Plants = {}

local function leafColor(rng: Random): Color3
	return Palette.LEAVES[rng:NextInteger(1, #Palette.LEAVES)]
end

-- Deciduous tree: trunk and a cluster of three leaf balls. Leaves don't collide.
function Plants.tree(parent: Instance, x: number, y: number, heightFt: number, rng: Random)
	local model = Instance.new("Model")
	model.Name = "Tree"
	local base = Builder.p(x, y)
	local h = ft(heightFt)
	Builder.column(model, "Trunk", base, ft(math.max(0.8, heightFt / 30)), h * 0.55, Palette.TRUNK, Enum.Material.Wood)
	local color = leafColor(rng)
	local crown = h * 0.62
	local main = h * 0.55
	local noCollide: Builder.Opts = { shape = Enum.PartType.Ball, collide = false }
	Builder.part(model, "Leaves", Vector3.new(main, main, main), CFrame.new(base + Vector3.new(0, crown + main * 0.1, 0)), color, Enum.Material.LeafyGrass, noCollide)
	for i = 1, 2 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local offset = Vector3.new(math.cos(angle), 0, math.sin(angle)) * main * 0.32
		local size = main * rng:NextNumber(0.6, 0.75)
		local shade = color:Lerp(Color3.new(0, 0, 0), 0.08 * i)
		Builder.part(model, "Leaves", Vector3.new(size, size, size), CFrame.new(base + offset + Vector3.new(0, crown - main * 0.1 + i * main * 0.05, 0)), shade, Enum.Material.LeafyGrass, noCollide)
	end
	model.Parent = parent
end

-- Conifer: trunk and a cone of thin tiers that narrow toward the top.
function Plants.pine(parent: Instance, x: number, y: number, heightFt: number)
	local model = Instance.new("Model")
	model.Name = "Pine"
	local base = Builder.p(x, y)
	local h = ft(heightFt)
	Builder.column(model, "Trunk", base, ft(1), h * 0.3, Palette.TRUNK, Enum.Material.Wood)
	local tiers = 12
	local bottom, top = 0.12, 1
	local step = (top - bottom) / tiers
	for i = 0, tiers - 1 do
		local t = i / tiers
		local dia = h * (0.42 * (1 - t) + 0.03)
		Builder.column(model, "Needles", base + Vector3.new(0, h * (bottom + step * i), 0), dia, h * step * 1.05, Palette.PINE, Enum.Material.LeafyGrass, { collide = false })
	end
	model.Parent = parent
end

function Plants.shrub(parent: Instance, x: number, y: number, diameterFt: number, rng: Random)
	local base = Builder.p(x, y)
	local d = ft(diameterFt) * rng:NextNumber(0.85, 1.15)
	local color = Palette.SHRUB:Lerp(leafColor(rng), 0.35)
	Builder.part(parent, "Shrub", Vector3.new(d, d * 0.8, d), CFrame.new(base + Vector3.new(0, d * 0.35, 0)), color, Enum.Material.LeafyGrass, { shape = Enum.PartType.Ball, collide = false })
end

return Plants
