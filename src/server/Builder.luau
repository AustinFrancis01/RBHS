--!strict
-- Part helpers for the site. Plan positions are survey px and heights are feet (see MapConfig);
-- sizes and offsets passed as "studs" are already in studs.

local MapConfig = require(script.Parent.MapConfig)

local SPP = MapConfig.STUDS_PER_PX
local SPF = MapConfig.STUDS_PER_FOOT
local ORIGIN = MapConfig.ORIGIN_PX
local UP = Vector3.yAxis

local Builder = {}

export type Opts = {
	className: string?,
	shape: Enum.PartType?,
	transparency: number?,
	reflectance: number?,
	collide: boolean?,
	shadow: boolean?,
}

-- A vertical wall line: origin and direction along the wall, and the outward normal.
export type Frame = { origin: Vector3, dir: Vector3, out: Vector3, length: number }

-- An opening cut into a wall: center `at` feet from the frame origin, `w` feet wide, y0 to y1 feet.
export type Opening = { at: number, w: number, y0: number, y1: number }

function Builder.p(x: number, y: number): Vector3
	return Vector3.new((x - ORIGIN.X) * SPP, 0, (y - ORIGIN.Y) * SPP)
end

function Builder.ft(feet: number): number
	return feet * SPF
end

function Builder.px(px: number): number
	return px * SPP
end

function Builder.folder(name: string, parent: Instance): Folder
	local folder = Instance.new("Folder")
	folder.Name = name
	folder.Parent = parent
	return folder
end

function Builder.part(
	parent: Instance,
	name: string,
	size: Vector3,
	cf: CFrame,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local o: Opts = opts or {}
	local part = Instance.new((o.className or "Part") :: any) :: BasePart
	if o.shape then
		(part :: Part).Shape = o.shape
	end
	part.Name = name
	part.Anchored = true
	part.Size = size
	part.CFrame = cf
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	if o.transparency then
		part.Transparency = o.transparency
	end
	if o.reflectance then
		part.Reflectance = o.reflectance
	end
	if o.collide == false then
		part.CanCollide = false
		part.CanTouch = false
	end
	if o.shadow == false then
		part.CastShadow = false
	end
	part.Parent = parent
	return part
end

-- Axis-aligned box over a px rectangle, from bottomFt to topFt.
function Builder.slab(
	parent: Instance,
	name: string,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	bottomFt: number,
	topFt: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local a, b = Builder.p(x0, y0), Builder.p(x1, y1)
	local lo, hi = bottomFt * SPF, topFt * SPF
	local size = Vector3.new(math.abs(b.X - a.X), hi - lo, math.abs(b.Z - a.Z))
	local center = Vector3.new((a.X + b.X) / 2, (lo + hi) / 2, (a.Z + b.Z) / 2)
	return Builder.part(parent, name, size, CFrame.new(center), color, material, opts)
end

-- Box along the line a to b (px), widthPx wide.
function Builder.strip(
	parent: Instance,
	name: string,
	ax: number,
	ay: number,
	bx: number,
	by: number,
	widthPx: number,
	bottomFt: number,
	topFt: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local a, b = Builder.p(ax, ay), Builder.p(bx, by)
	local lo, hi = bottomFt * SPF, topFt * SPF
	local dir = (b - a).Unit
	local mid = (a + b) / 2 + Vector3.new(0, (lo + hi) / 2, 0)
	local size = Vector3.new((b - a).Magnitude, hi - lo, widthPx * SPP)
	return Builder.part(parent, name, size, CFrame.fromMatrix(mid, dir, UP), color, material, opts)
end

-- Flat vertical cylinder centered on a px point.
function Builder.disk(
	parent: Instance,
	name: string,
	cx: number,
	cy: number,
	radiusPx: number,
	bottomFt: number,
	topFt: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local c = Builder.p(cx, cy)
	local lo, hi = bottomFt * SPF, topFt * SPF
	local o: Opts = table.clone(opts or {})
	o.shape = Enum.PartType.Cylinder
	local d = radiusPx * 2 * SPP
	local cf = CFrame.new(c.X, (lo + hi) / 2, c.Z) * CFrame.Angles(0, 0, math.pi / 2)
	return Builder.part(parent, name, Vector3.new(hi - lo, d, d), cf, color, material, o)
end

-- Vertical cylinder at a world position (studs), used for posts, trunks and the steeple.
function Builder.column(
	parent: Instance,
	name: string,
	base: Vector3,
	diameter: number,
	height: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local o: Opts = table.clone(opts or {})
	o.shape = Enum.PartType.Cylinder
	local cf = CFrame.new(base + Vector3.new(0, height / 2, 0)) * CFrame.Angles(0, 0, math.pi / 2)
	return Builder.part(parent, name, Vector3.new(height, diameter, diameter), cf, color, material, o)
end

-- Wall line from a to b (px); `inside` (px) is any point inside the building.
function Builder.frame(ax: number, ay: number, bx: number, by: number, insideX: number, insideY: number): Frame
	local a, b = Builder.p(ax, ay), Builder.p(bx, by)
	local inside = Builder.p(insideX, insideY)
	local dir = (b - a).Unit
	local out = dir:Cross(UP)
	local mid = (a + b) / 2
	if out:Dot(inside - mid) > 0 then
		out = -out
	end
	return { origin = a, dir = dir, out = out, length = (b - a).Magnitude }
end

function Builder.frameLengthFt(f: Frame): number
	return f.length / SPF
end

-- Box on a wall: centered `alongFt` from the frame origin, widthFt wide, from y0Ft to y1Ft,
-- with its center `outStuds` out from the wall's center line and `depthStuds` deep.
function Builder.onWall(
	parent: Instance,
	name: string,
	f: Frame,
	alongFt: number,
	widthFt: number,
	y0Ft: number,
	y1Ft: number,
	outStuds: number,
	depthStuds: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local center = f.origin + f.dir * (alongFt * SPF) + UP * ((y0Ft + y1Ft) / 2 * SPF) + f.out * outStuds
	local size = Vector3.new(widthFt * SPF, (y1Ft - y0Ft) * SPF, depthStuds)
	return Builder.part(parent, name, size, CFrame.fromMatrix(center, f.dir, UP), color, material, opts)
end

-- Disk facing out of a wall (round windows, vents, arch tops).
function Builder.wallDisk(
	parent: Instance,
	name: string,
	f: Frame,
	alongFt: number,
	centerYFt: number,
	diameterFt: number,
	outStuds: number,
	depthStuds: number,
	color: Color3,
	material: Enum.Material,
	opts: Opts?
): BasePart
	local o: Opts = table.clone(opts or {})
	o.shape = Enum.PartType.Cylinder
	local center = f.origin + f.dir * (alongFt * SPF) + UP * (centerYFt * SPF) + f.out * outStuds
	local d = diameterFt * SPF
	return Builder.part(parent, name, Vector3.new(depthStuds, d, d), CFrame.fromMatrix(center, f.out, UP), color, material, o)
end

-- Solid wall band on a frame from y0Ft to y1Ft, thickFt thick, with openings cut out.
-- extendFt lengthens the wall past both ends, to close the corners.
function Builder.wall(
	parent: Instance,
	name: string,
	f: Frame,
	y0Ft: number,
	y1Ft: number,
	thickFt: number,
	color: Color3,
	material: Enum.Material,
	openings: { Opening }?,
	extendFt: number?
)
	local ext = extendFt or 0
	local lengthFt = f.length / SPF
	local depth = thickFt * SPF
	local function segment(s0: number, s1: number, h0: number, h1: number)
		if s1 - s0 > 0.05 and h1 - h0 > 0.05 then
			Builder.onWall(parent, name, f, (s0 + s1) / 2, s1 - s0, h0, h1, 0, depth, color, material)
		end
	end

	local list: { Opening } = {}
	for _, opening in openings or {} do
		if opening.y0 < y1Ft and opening.y1 > y0Ft then
			table.insert(list, opening)
		end
	end
	table.sort(list, function(a, b)
		return a.at < b.at
	end)

	local cursor = -ext
	for _, opening in list do
		local s0, s1 = opening.at - opening.w / 2, opening.at + opening.w / 2
		segment(cursor, s0, y0Ft, y1Ft)
		segment(s0, s1, y0Ft, math.max(y0Ft, opening.y0))
		segment(s0, s1, math.min(y1Ft, opening.y1), y1Ft)
		cursor = s1
	end
	segment(cursor, lengthFt + ext, y0Ft, y1Ft)
end

-- Framed window (or door) on the outside face of a wall that is wallThickFt thick.
function Builder.window(
	parent: Instance,
	f: Frame,
	alongFt: number,
	widthFt: number,
	y0Ft: number,
	y1Ft: number,
	wallThickFt: number,
	glassColor: Color3,
	frameColor: Color3,
	opts: { archTop: boolean?, sill: boolean?, mullion: boolean?, material: Enum.Material?, transparency: number?, collide: boolean? }?
)
	local o = opts or {}
	local face = wallThickFt * SPF / 2
	local bar = 0.35
	local glassOpts: Opts = {
		transparency = if o.transparency ~= nil then o.transparency else 0.25,
		reflectance = 0.12,
		collide = o.collide,
	}
	local glassMaterial = o.material or Enum.Material.Glass
	Builder.onWall(parent, "Glass", f, alongFt, widthFt, y0Ft, y1Ft, face + 0.05, 0.1, glassColor, glassMaterial, glassOpts)
	local frameOpts: Opts = { collide = false }
	local fd = 0.25
	local fo = face + 0.15
	Builder.onWall(parent, "Frame", f, alongFt - widthFt / 2, bar, y0Ft, y1Ft, fo, fd, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	Builder.onWall(parent, "Frame", f, alongFt + widthFt / 2, bar, y0Ft, y1Ft, fo, fd, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	Builder.onWall(parent, "Frame", f, alongFt, widthFt + bar, y0Ft - bar / 2, y0Ft + bar / 2, fo, fd, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	if o.archTop then
		Builder.wallDisk(parent, "ArchGlass", f, alongFt, y1Ft, widthFt, face + 0.05, 0.1, glassColor, glassMaterial, glassOpts)
		Builder.wallDisk(parent, "ArchFrame", f, alongFt, y1Ft, widthFt + bar * 2, face + 0.02, 0.12, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	else
		Builder.onWall(parent, "Frame", f, alongFt, widthFt + bar, y1Ft - bar / 2, y1Ft + bar / 2, fo, fd, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	end
	if o.mullion then
		Builder.onWall(parent, "Mullion", f, alongFt, bar * 0.7, y0Ft, y1Ft, fo, fd, frameColor, Enum.Material.SmoothPlastic, frameOpts)
	end
	if o.sill ~= false then
		Builder.onWall(parent, "Sill", f, alongFt, widthFt + 1, y0Ft - 0.5, y0Ft, face + 0.3, 0.6, frameColor, Enum.Material.Concrete, frameOpts)
	end
end

local function wedge(parent: Instance, name: string, size: Vector3, cf: CFrame, color: Color3, material: Enum.Material, opts: Opts?)
	local o: Opts = table.clone(opts or {})
	o.className = "WedgePart"
	return Builder.part(parent, name, size, cf, color, material, o)
end

-- Vertical triangle in the plane of a wall: base from -halfStuds to +halfStuds along `across`,
-- from baseY (studs) up to apexY. WedgeParts slope toward their local -Z.
local function triangle(parent: Instance, name: string, center: Vector3, across: Vector3, halfStuds: number, baseY: number, apexY: number, thick: number, color: Color3, material: Enum.Material)
	local rise = apexY - baseY
	local y = baseY + rise / 2
	for _, side in { -1, 1 } do
		local pos = Vector3.new(center.X, y, center.Z) + across * (side * halfStuds / 2)
		local facing = across * side
		wedge(parent, name, Vector3.new(thick, rise, halfStuds), CFrame.lookAt(pos, pos + facing), color, material)
	end
end

-- Gable roof over a px wall rectangle. The ridge runs along "X" (east-west) or "Z" (north-south).
-- The roof planes start at wallTopFt on the wall lines and overhang by overhangPx.
-- Gable-end triangles are filled at both ends in endColor unless `noEnds` lists "min"/"max".
function Builder.gableRoof(
	parent: Instance,
	name: string,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	overhangPx: number,
	wallTopFt: number,
	ridgeFt: number,
	axis: string,
	roofColor: Color3,
	roofMaterial: Enum.Material,
	endColor: Color3,
	endMaterial: Enum.Material,
	trimColor: Color3?,
	noEnds: { [string]: boolean }?
)
	local a, b = Builder.p(x0, y0), Builder.p(x1, y1)
	local center = (a + b) / 2
	local spanX, spanZ = b.X - a.X, b.Z - a.Z
	local overhang = overhangPx * SPP
	local wallTop, ridge = wallTopFt * SPF, ridgeFt * SPF
	local rise = ridge - wallTop
	local alongAxis = if axis == "X" then Vector3.xAxis else Vector3.zAxis
	local across = if axis == "X" then Vector3.zAxis else Vector3.xAxis
	local length = if axis == "X" then spanX else spanZ
	local halfRun = (if axis == "X" then spanZ else spanX) / 2
	local slope = rise / halfRun
	local thickness = 0.6

	local run = halfRun + overhang
	local slopeLength = run * math.sqrt(1 + slope * slope)
	for _, side in { -1, 1 } do
		-- Center of the plane: halfway between the ridge and the overhanging eave.
		local horizontal = across * (side * run / 2)
		local y = ridge - (run / 2) * slope + thickness / 2
		local pos = Vector3.new(center.X, y, center.Z) + horizontal
		-- Local X runs along the ridge and local Z points down the slope (Z x X = Y).
		local down = (across * (side * run) - Vector3.new(0, run * slope, 0)).Unit
		local cf = CFrame.fromMatrix(pos, alongAxis, down:Cross(alongAxis))
		Builder.part(parent, name, Vector3.new(length + overhang * 2, thickness, slopeLength), cf, roofColor, roofMaterial)
		if trimColor then
			-- Fascia board along the eave.
			local eavePos = Vector3.new(center.X, ridge - run * slope, center.Z) + across * (side * run)
			local fasciaSize = if axis == "X"
				then Vector3.new(length + overhang * 2, 1, 0.4)
				else Vector3.new(0.4, 1, length + overhang * 2)
			Builder.part(parent, name .. "Fascia", fasciaSize, CFrame.new(eavePos), trimColor, Enum.Material.SmoothPlastic)
		end
	end
	-- Ridge cap.
	Builder.part(
		parent,
		name .. "Ridge",
		if axis == "X" then Vector3.new(length + overhang * 2, 0.5, 1.6) else Vector3.new(1.6, 0.5, length + overhang * 2),
		CFrame.new(center.X, ridge + thickness + 0.1, center.Z),
		roofColor:Lerp(Color3.new(0, 0, 0), 0.15),
		roofMaterial
	)
	-- Gable ends, in the wall planes.
	local skip = noEnds or {}
	for key, side in { min = -1, max = 1 } do
		if not skip[key] then
			local endCenter = center + alongAxis * (side * (length / 2))
			triangle(parent, name .. "Gable", endCenter, across, halfRun, wallTop, ridge, 0.8, endColor, endMaterial)
		end
	end
end

-- Hipped "skirt" roof: four solid slopes from eaveFt at the px rectangle's edge up to topFt,
-- insetPx deep. The middle is left open for a clerestory or upper roof.
function Builder.hipSkirt(
	parent: Instance,
	name: string,
	x0: number,
	y0: number,
	x1: number,
	y1: number,
	insetPx: number,
	eaveFt: number,
	topFt: number,
	color: Color3,
	material: Enum.Material
)
	local a, b = Builder.p(x0, y0), Builder.p(x1, y1)
	local run = insetPx * SPP
	local lo, hi = eaveFt * SPF, topFt * SPF
	local rise = hi - lo
	local y = lo + rise / 2
	local innerX, innerZ = (b.X - a.X) - run * 2, (b.Z - a.Z) - run * 2
	local cx, cz = (a.X + b.X) / 2, (a.Z + b.Z) / 2

	local sides = {
		{ pos = Vector3.new(cx, y, a.Z + run / 2), face = Vector3.new(0, 0, -1), len = innerX },
		{ pos = Vector3.new(cx, y, b.Z - run / 2), face = Vector3.new(0, 0, 1), len = innerX },
		{ pos = Vector3.new(a.X + run / 2, y, cz), face = Vector3.new(-1, 0, 0), len = innerZ },
		{ pos = Vector3.new(b.X - run / 2, y, cz), face = Vector3.new(1, 0, 0), len = innerZ },
	}
	for _, s in sides do
		wedge(parent, name, Vector3.new(s.len, rise, run), CFrame.lookAt(s.pos, s.pos + s.face), color, material)
	end

	-- CornerWedgeParts peak at local (+X, -Z); turn each so the peak points inward.
	for _, corner in { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } } do
		local ox, oz = corner[1], corner[2]
		local pos = Vector3.new(
			if ox < 0 then a.X + run / 2 else b.X - run / 2,
			y,
			if oz < 0 then a.Z + run / 2 else b.Z - run / 2
		)
		for turn = 0, 3 do
			local cf = CFrame.new(pos) * CFrame.Angles(0, turn * math.pi / 2, 0)
			local peak = cf:VectorToWorldSpace(Vector3.new(1, 0, -1))
			if math.abs(peak.X + ox) < 0.1 and math.abs(peak.Z + oz) < 0.1 then
				Builder.part(parent, name .. "Hip", Vector3.new(run, rise, run), cf, color, material, { className = "CornerWedgePart" })
				break
			end
		end
	end
end

return Builder
