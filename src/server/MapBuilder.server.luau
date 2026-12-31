--!strict
-- Builds the base floor and walls, then has each zone build its own contents.

local Workspace = game:GetService("Workspace")

local MapConfig = require(script.Parent.MapConfig)
local ZoneA = require(script.Parent.zones.ZoneA)
local ZoneB = require(script.Parent.zones.ZoneB)

local WALL_COLOR = Color3.fromRGB(99, 95, 98)
local BASE_COLOR = Color3.fromRGB(70, 70, 70)

local function createFolder(name: string, parent: Instance): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

local function createBlock(name: string, min: Vector3, max: Vector3, color: Color3, parent: Instance)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.Size = max - min
	part.Position = (min + max) / 2
	part.Color = color
	part.Material = Enum.Material.Concrete
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
end

local function buildBaseFloor(parent: Instance)
	-- Sits under the zone floors, whose top surfaces are at FLOOR_Y.
	local top = MapConfig.FLOOR_Y - MapConfig.ZONE_FLOOR_THICKNESS
	createBlock(
		"BaseFloor",
		Vector3.new(MapConfig.MIN_X, top - MapConfig.BASE_FLOOR_THICKNESS, MapConfig.MIN_Z),
		Vector3.new(MapConfig.MAX_X, top, MapConfig.MAX_Z),
		BASE_COLOR,
		parent
	)
end

local function buildWalls(parent: Instance)
	local minX, maxX = MapConfig.MIN_X, MapConfig.MAX_X
	local minZ, maxZ = MapConfig.MIN_Z, MapConfig.MAX_Z
	local thickness = MapConfig.WALL_THICKNESS
	local bottom = MapConfig.FLOOR_Y
	local top = bottom + MapConfig.WALL_HEIGHT

	local function wall(name: string, x0: number, x1: number, z0: number, z1: number)
		createBlock(name, Vector3.new(x0, bottom, z0), Vector3.new(x1, top, z1), WALL_COLOR, parent)
	end

	-- Boundary walls stand just outside the rectangle, so the full area is playable.
	wall("BoundaryWest", minX - thickness, minX, minZ - thickness, maxZ + thickness)
	wall("BoundaryEast", maxX, maxX + thickness, minZ - thickness, maxZ + thickness)
	wall("BoundaryNorth", minX, maxX, minZ - thickness, minZ)
	wall("BoundarySouth", minX, maxX, maxZ, maxZ + thickness)

	-- The divider is centered on DIVIDER_X, with a gap at each doorway.
	local dividerMin = MapConfig.DIVIDER_X - thickness / 2
	local dividerMax = MapConfig.DIVIDER_X + thickness / 2
	local halfOpening = MapConfig.OPENING_WIDTH / 2
	local segmentStart = minZ
	for index, centerZ in MapConfig.OPENING_CENTERS_Z do
		wall(`Divider{index}`, dividerMin, dividerMax, segmentStart, centerZ - halfOpening)
		segmentStart = centerZ + halfOpening
	end
	wall(`Divider{#MapConfig.OPENING_CENTERS_Z + 1}`, dividerMin, dividerMax, segmentStart, maxZ)
end

-- Without a SpawnLocation, Roblox drops players at the origin, on top of the divider.
local function buildSpawn(parent: Instance)
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "Spawn"
	spawnLocation.Anchored = true
	spawnLocation.CanCollide = false
	spawnLocation.Transparency = 1
	spawnLocation.Size = Vector3.new(MapConfig.SPAWN_SIZE, 1, MapConfig.SPAWN_SIZE)
	spawnLocation.Position = Vector3.new(MapConfig.SPAWN_X, MapConfig.FLOOR_Y + 0.5, MapConfig.SPAWN_Z)
	spawnLocation.Parent = parent
end

local map = createFolder("Map", Workspace)
buildBaseFloor(map)
buildWalls(createFolder("Walls", map))
ZoneA.build(createFolder("ZoneA", map))
ZoneB.build(createFolder("ZoneB", map))
buildSpawn(map)
