--!strict
-- Colors and materials for the site, matched to the Google Maps, Google Earth and Street View imagery.

local rgb = Color3.fromRGB

return table.freeze({
	-- Church
	BRICK = rgb(146, 80, 64),
	BRICK_DARK = rgb(128, 68, 54),
	CREAM = rgb(226, 216, 192), -- EIFS bands and gables
	CREAM_LIGHT = rgb(236, 229, 210), -- sign panel and frosted window panels
	CREAM_TRIM = rgb(214, 204, 180), -- ledges, sills, arch edge
	WHITE_TRIM = rgb(240, 238, 232),
	STEEPLE_WHITE = rgb(244, 243, 238),
	MAROON = rgb(112, 36, 42),
	ROOF = rgb(176, 66, 74), -- red standing-seam metal
	ROOF_MATERIAL = Enum.Material.Metal,
	GLASS = rgb(38, 46, 54),
	GLASS_DOOR = rgb(52, 64, 72),
	DOOR_FRAME = rgb(52, 50, 48), -- dark bronze storefront frames
	DOOR_DARK = rgb(58, 46, 40),
	METAL = rgb(170, 172, 175),
	DARK_FIXTURE = rgb(40, 40, 42),
	LAMP = rgb(255, 244, 214),
	MEMBRANE = rgb(40, 40, 42), -- flat roofs
	HVAC = rgb(196, 198, 196),
	HALL_BEIGE = rgb(232, 229, 218), -- fellowship hall metal siding (off-white)
	WAINSCOT = rgb(222, 218, 206),
	SIDING_MATERIAL = Enum.Material.Metal,
	HALL_DOOR = rgb(222, 214, 196),
	FLOOR = rgb(150, 150, 148), -- grey concrete

	-- Church interior
	INTERIOR_WALL = rgb(234, 230, 220), -- painted block and drywall
	CEILING = rgb(242, 241, 236), -- acoustic tile
	STAGE_WOOD = rgb(150, 104, 64),
	STAGE_FRONT = rgb(92, 60, 38),
	PEW_WOOD = rgb(104, 66, 40),
	GYM_CARPET = rgb(58, 104, 64), -- green outdoor carpet
	COURT_LINE = rgb(240, 240, 236),
	HOOP_PAD = rgb(30, 60, 140),
	HOOP_STEEL = rgb(60, 62, 66),
	HOOP_RIM = rgb(230, 92, 30),
	RUBBER_MULCH = rgb(120, 60, 44),
	PLAY_POST = rgb(40, 116, 64),
	PLAY_DECK = rgb(236, 190, 40),
	PLAY_ROOF = rgb(196, 52, 48),
	SWING_FRAME = rgb(40, 84, 170),

	-- Outbuilding
	OUTBUILDING_WALL = rgb(234, 232, 224),
	OUTBUILDING_TRIM = rgb(170, 52, 56),

	-- Site
	GRASS = rgb(108, 128, 66),
	LAWN = rgb(96, 124, 58),
	ASPHALT_NEW = rgb(50, 52, 55), -- west lot, resurfaced
	ASPHALT_OLD = rgb(104, 106, 106), -- south and east lots, weathered
	ROAD = rgb(84, 86, 88),
	CONCRETE = rgb(198, 194, 182),
	CONCRETE_DRIVE = rgb(170, 169, 162),
	STRIPE = rgb(236, 236, 230),
	ADA_BLUE = rgb(30, 86, 170),
	SIGN_POST = rgb(120, 122, 124),
	TRUNK = rgb(92, 70, 52),
	LEAVES = table.freeze({ rgb(70, 100, 46), rgb(84, 114, 54), rgb(60, 88, 40), rgb(98, 122, 60), rgb(112, 118, 56) }),
	PINE = rgb(46, 74, 46),
	SHRUB = rgb(64, 96, 48),
	MULCH = rgb(88, 64, 46),
})
