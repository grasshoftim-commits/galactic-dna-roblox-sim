--!strict
-- Where the large things of the dinosaur planet are, see DinoMap and DinoPlanet. All positions are
-- offsets from the middle of the planet, the landing zone lies towards +Z.

local v = function(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local DinoThings = {}

export type Kind =
	"grove"
	| "monkeytail"
	| "longneck"
	| "skull"
	| "nest"
	| "geyser"
	| "hoodoo"
	| "crater"
	| "amber"
	| "horsetail"
	| "ammonite"
	| "dig"
	| "mudspring"
	| "log"
	| "hatchling"
	| "camp"
	| "stego"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- Pair of giant ribs; `span` lies between their feet.
export type Rib = { at: Vector3, span: number, height: number, radius: number }

DinoThings.OBSTACLES = {
	{ kind = "grove", at = v(-116, 206), radius = 15, height = 30, turn = 10 },
	{ kind = "grove", at = v(122, 210), radius = 15, height = 34, turn = 60 },
	{ kind = "grove", at = v(-262, 92), radius = 16, height = 36, turn = 110 },
	{ kind = "grove", at = v(270, 60), radius = 16, height = 36, turn = 30 },
	{ kind = "grove", at = v(-126, -112), radius = 15, height = 34, turn = 80 },
	{ kind = "grove", at = v(182, -96), radius = 15, height = 36, turn = 140 },
	{ kind = "grove", at = v(-226, -188), radius = 15, height = 34, turn = 0 },
	{ kind = "monkeytail", at = v(-196, 172), radius = 5, height = 62, turn = 0 },
	{ kind = "monkeytail", at = v(204, 164), radius = 5, height = 70, turn = 40 },
	{ kind = "monkeytail", at = v(-286, -8), radius = 5, height = 74, turn = 80 },
	{ kind = "monkeytail", at = v(232, -150), radius = 5, height = 72, turn = 20 },
	{ kind = "monkeytail", at = v(-92, -214), radius = 5, height = 60, turn = 50 },
	{ kind = "longneck", at = v(-168, 78), radius = 24, height = 30, turn = 125 },
	{ kind = "longneck", at = v(138, -34), radius = 24, height = 30, turn = 235 },
	{ kind = "skull", at = v(88, 98), radius = 13, height = 22, turn = 205 },
	{ kind = "skull", at = v(-196, -78), radius = 13, height = 24, turn = 150 },
	{ kind = "nest", at = v(-68, 48), radius = 11, height = 9, turn = 0 },
	{ kind = "nest", at = v(204, 14), radius = 11, height = 9, turn = 90 },
	{ kind = "nest", at = v(-60, -170), radius = 11, height = 9, turn = 40 },
	{ kind = "geyser", at = v(-86, 134), radius = 8, height = 8, turn = 0 },
	{ kind = "geyser", at = v(156, 112), radius = 8, height = 9, turn = 0 },
	{ kind = "geyser", at = v(-226, 28), radius = 8, height = 9, turn = 0 },
	{ kind = "geyser", at = v(66, -190), radius = 8, height = 8, turn = 0 },
	{ kind = "hoodoo", at = v(-256, 162), radius = 13, height = 54, turn = 20 },
	{ kind = "hoodoo", at = v(290, -40), radius = 14, height = 60, turn = 70 },
	{ kind = "hoodoo", at = v(-280, -110), radius = 14, height = 62, turn = 140 },
	{ kind = "hoodoo", at = v(140, -196), radius = 14, height = 60, turn = 200 },
	{ kind = "hoodoo", at = v(236, 118), radius = 12, height = 46, turn = 260 },
	{ kind = "crater", at = v(34, 44), radius = 13, height = 4, turn = 30 },
	{ kind = "crater", at = v(-128, -30), radius = 14, height = 5, turn = 80 },
	{ kind = "crater", at = v(76, -112), radius = 14, height = 5, turn = 200 },
	{ kind = "crater", at = v(252, -92), radius = 12, height = 4, turn = 0 },
	{ kind = "amber", at = v(-28, -84), radius = 8, height = 19, turn = 180 },
	{ kind = "amber", at = v(96, 172), radius = 7, height = 16, turn = 200 },
	{ kind = "amber", at = v(-170, -152), radius = 8, height = 20, turn = 160 },
	{ kind = "horsetail", at = v(-78, 248), radius = 6, height = 30, turn = 0 },
	{ kind = "horsetail", at = v(212, 68), radius = 6, height = 34, turn = 60 },
	{ kind = "horsetail", at = v(-152, -72), radius = 6, height = 36, turn = 120 },
	{ kind = "horsetail", at = v(-266, 28), radius = 6, height = 38, turn = 200 },
	{ kind = "ammonite", at = v(78, 246), radius = 9, height = 18, turn = 160 },
	{ kind = "ammonite", at = v(-28, -214), radius = 9, height = 22, turn = 180 },
	{ kind = "dig", at = v(92, 36), radius = 16, height = 12, turn = 200 },
	{ kind = "mudspring", at = v(-106, 88), radius = 9, height = 4, turn = 0 },
	{ kind = "mudspring", at = v(166, 12), radius = 9, height = 4, turn = 70 },
	{ kind = "log", at = v(-180, 6), radius = 9, height = 12, turn = 160 },
	{ kind = "log", at = v(112, -82), radius = 9, height = 12, turn = 250 },
	{ kind = "hatchling", at = v(32, -68), radius = 14, height = 29, turn = 170 },
	{ kind = "camp", at = v(-74, -56), radius = 17, height = 15, turn = 217 },
	{ kind = "stego", at = v(98, -234), radius = 26, height = 23, turn = 131 },
} :: { Thing }

-- What is left of a titan: the way from the rockets leads right through its chest.
DinoThings.RIBS = {
	{ at = v(0, 204), span = 98, height = 52, radius = 6 },
	{ at = v(0, 176), span = 108, height = 62, radius = 6 },
	{ at = v(0, 148), span = 106, height = 62, radius = 6 },
	{ at = v(0, 120), span = 94, height = 54, radius = 6 },
	{ at = v(0, 94), span = 76, height = 44, radius = 5 },
} :: { Rib }

return table.freeze(DinoThings)
