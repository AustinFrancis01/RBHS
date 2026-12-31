--!strict
-- ZoneB: from the divider to MAX_X. Buildings and hiding spots will be added here.

local MapConfig = require(script.Parent.Parent.MapConfig)

local MIN_X = MapConfig.DIVIDER_X
local MAX_X = MapConfig.MAX_X
local FLOOR_COLOR = Color3.fromRGB(86, 125, 176)

local ZoneB = {}

function ZoneB.build(parent: Folder)
	local thickness = MapConfig.ZONE_FLOOR_THICKNESS

	local floor = Instance.new("Part")
	floor.Name = "Floor"
	floor.Anchored = true
	floor.Size = Vector3.new(MAX_X - MIN_X, thickness, MapConfig.MAX_Z - MapConfig.MIN_Z)
	floor.Position = Vector3.new(
		(MIN_X + MAX_X) / 2,
		MapConfig.FLOOR_Y - thickness / 2,
		(MapConfig.MIN_Z + MapConfig.MAX_Z) / 2
	)
	floor.Color = FLOOR_COLOR
	floor.Material = Enum.Material.SmoothPlastic
	floor.TopSurface = Enum.SurfaceType.Smooth
	floor.BottomSurface = Enum.SurfaceType.Smooth
	floor.Parent = parent
end

return ZoneB
