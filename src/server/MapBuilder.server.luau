--!strict
-- Builds the replica of 3220 Lowell Dr: grass ground, then each zone, then the spawn
-- (just outside the porte-cochere) and invisible walls around the site.

local Workspace = game:GetService("Workspace")

local Builder = require(script.Parent.Builder)
local MapConfig = require(script.Parent.MapConfig)
local Palette = require(script.Parent.Palette)
local Cars = require(script.Parent.zones.Cars)
local Church = require(script.Parent.zones.Church)
local Interior = require(script.Parent.zones.Interior)
local Landscape = require(script.Parent.zones.Landscape)
local Outbuilding = require(script.Parent.zones.Outbuilding)
local ParkingLot = require(script.Parent.zones.ParkingLot)

local function buildGround(parent: Instance)
	local g = MapConfig.GROUND_PX
	Builder.slab(parent, "Ground", g.minX, g.minY, g.maxX, g.maxY, -4, 0, Palette.GRASS, Enum.Material.Grass)
end

local function buildBoundary(parent: Instance)
	local b = MapConfig.BOUNDARY_PX
	local top = MapConfig.BOUNDARY_HEIGHT_FT
	local t = 2 -- px
	local invisible: Builder.Opts = { transparency = 1, shadow = false }
	local walls = {
		{ b.minX - t, b.minY - t, b.maxX + t, b.minY },
		{ b.minX - t, b.maxY, b.maxX + t, b.maxY + t },
		{ b.minX - t, b.minY, b.minX, b.maxY },
		{ b.maxX, b.minY, b.maxX + t, b.maxY },
	}
	for _, w in walls do
		Builder.slab(parent, "Boundary", w[1], w[2], w[3], w[4], 0, top, Palette.GRASS, Enum.Material.SmoothPlastic, invisible)
	end
end

-- Without a SpawnLocation, Roblox drops players at the origin.
local function buildSpawn(parent: Instance)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "Spawn"
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Transparency = 1
	spawnLocation.Size = Vector3.new(MapConfig.SPAWN_SIZE, 1, MapConfig.SPAWN_SIZE)
	spawnLocation.Position = Builder.p(MapConfig.SPAWN_PX.X, MapConfig.SPAWN_PX.Y) + Vector3.new(0, 0.7, 0)
	spawnLocation.Parent = parent
end

local existing = Workspace:FindFirstChild("Map")
if existing then
	existing:Destroy()
end

local map = Instance.new("Folder")
map.Name = "Map"
buildGround(map)
ParkingLot.build(Builder.folder("ParkingLot", map))
Church.build(Builder.folder("Church", map))
Interior.build(Builder.folder("Interior", map))
Outbuilding.build(Builder.folder("Outbuilding", map))
Landscape.build(Builder.folder("Landscape", map))
Cars.build(Builder.folder("Cars", map))
buildBoundary(Builder.folder("Boundary", map))
buildSpawn(map)
map.Parent = Workspace
