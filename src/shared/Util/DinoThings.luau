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
	| "trike"
	| "raptor"
	| "lookout"
	| "arch"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- Pair of giant ribs; `span` lies between their feet.
export type Rib = { at: Vector3, span: number, height: number, radius: number }

DinoThings.OBSTACLES = {
	{ kind = "grove", at = v(-147, 262), radius = 15, height = 30, turn = 10 },
	{ kind = "grove", at = v(155, 267), radius = 15, height = 34, turn = 60 },
	{ kind = "grove", at = v(-336, 103), radius = 16, height = 36, turn = 110 },
	{ kind = "grove", at = v(342, 80), radius = 16, height = 36, turn = 30 },
	{ kind = "grove", at = v(-160, -142), radius = 15, height = 34, turn = 80 },
	{ kind = "grove", at = v(231, -122), radius = 15, height = 36, turn = 140 },
	{ kind = "grove", at = v(-287, -239), radius = 15, height = 34, turn = 0 },
	{ kind = "monkeytail", at = v(-249, 218), radius = 5, height = 62, turn = 0 },
	{ kind = "monkeytail", at = v(259, 208), radius = 5, height = 70, turn = 40 },
	{ kind = "monkeytail", at = v(-363, -10), radius = 5, height = 74, turn = 80 },
	{ kind = "monkeytail", at = v(284, -181), radius = 5, height = 72, turn = 20 },
	{ kind = "monkeytail", at = v(-117, -270), radius = 5, height = 60, turn = 50 },
	{ kind = "longneck", at = v(-214, 99), radius = 24, height = 30, turn = 125 },
	{ kind = "longneck", at = v(175, -43), radius = 24, height = 30, turn = 235 },
	{ kind = "skull", at = v(112, 124), radius = 13, height = 22, turn = 205 },
	{ kind = "skull", at = v(-249, -99), radius = 13, height = 24, turn = 150 },
	{ kind = "nest", at = v(-86, 61), radius = 11, height = 9, turn = 0 },
	{ kind = "nest", at = v(259, 18), radius = 11, height = 9, turn = 90 },
	{ kind = "nest", at = v(-76, -216), radius = 11, height = 9, turn = 40 },
	{ kind = "geyser", at = v(-111, 167), radius = 8, height = 8, turn = 0 },
	{ kind = "geyser", at = v(198, 142), radius = 8, height = 9, turn = 0 },
	{ kind = "geyser", at = v(-287, 36), radius = 8, height = 9, turn = 0 },
	{ kind = "geyser", at = v(84, -241), radius = 8, height = 8, turn = 0 },
	{ kind = "hoodoo", at = v(-330, 209), radius = 13, height = 54, turn = 20 },
	{ kind = "hoodoo", at = v(372, -49), radius = 14, height = 60, turn = 70 },
	{ kind = "hoodoo", at = v(-356, -140), radius = 14, height = 62, turn = 140 },
	{ kind = "hoodoo", at = v(178, -249), radius = 14, height = 60, turn = 200 },
	{ kind = "hoodoo", at = v(300, 150), radius = 12, height = 46, turn = 260 },
	{ kind = "crater", at = v(28, 34), radius = 13, height = 4, turn = 30 },
	{ kind = "crater", at = v(-163, -38), radius = 14, height = 5, turn = 80 },
	{ kind = "crater", at = v(97, -142), radius = 14, height = 5, turn = 200 },
	{ kind = "crater", at = v(316, -124), radius = 12, height = 4, turn = 0 },
	{ kind = "amber", at = v(-36, -107), radius = 8, height = 19, turn = 180 },
	{ kind = "amber", at = v(122, 218), radius = 7, height = 16, turn = 200 },
	{ kind = "amber", at = v(-216, -193), radius = 8, height = 20, turn = 160 },
	{ kind = "horsetail", at = v(-99, 315), radius = 6, height = 30, turn = 0 },
	{ kind = "horsetail", at = v(269, 86), radius = 6, height = 34, turn = 60 },
	{ kind = "horsetail", at = v(-193, -91), radius = 6, height = 36, turn = 120 },
	{ kind = "horsetail", at = v(-338, 36), radius = 6, height = 38, turn = 200 },
	{ kind = "ammonite", at = v(99, 312), radius = 9, height = 18, turn = 160 },
	{ kind = "ammonite", at = v(-36, -272), radius = 9, height = 22, turn = 180 },
	{ kind = "dig", at = v(117, 46), radius = 16, height = 12, turn = 200 },
	{ kind = "mudspring", at = v(-135, 112), radius = 9, height = 4, turn = 0 },
	{ kind = "mudspring", at = v(211, 15), radius = 9, height = 4, turn = 70 },
	{ kind = "log", at = v(-229, 8), radius = 9, height = 12, turn = 160 },
	{ kind = "log", at = v(142, -104), radius = 9, height = 12, turn = 250 },
	{ kind = "hatchling", at = v(41, -86), radius = 14, height = 29, turn = 170 },
	{ kind = "camp", at = v(-94, -71), radius = 17, height = 15, turn = 217 },
	{ kind = "stego", at = v(124, -297), radius = 26, height = 23, turn = 131 },
	-- The herd of the horned giants drinks at a spring.
	{ kind = "mudspring", at = v(246, 303), radius = 9, height = 4, turn = 20 },
	{ kind = "trike", at = v(210, 300), radius = 16, height = 16, turn = 289 },
	{ kind = "trike", at = v(270, 238), radius = 15, height = 15, turn = 156 },
	{ kind = "trike", at = v(221, 260), radius = 9, height = 8, turn = 286 },
	-- Packs of raptors: one hunts a calf, one steals eggs.
	{ kind = "trike", at = v(-175, 312), radius = 9, height = 8, turn = 280 },
	{ kind = "raptor", at = v(-204, 300), radius = 6, height = 10, turn = 247 },
	{ kind = "raptor", at = v(-197, 327), radius = 6, height = 11, turn = 305 },
	{ kind = "raptor", at = v(-222, 318), radius = 6, height = 9, turn = 277 },
	{ kind = "raptor", at = v(288, 36), radius = 6, height = 10, turn = 58 },
	{ kind = "raptor", at = v(276, -14), radius = 6, height = 9, turn = 152 },
	-- Hunters keep watch.
	{ kind = "lookout", at = v(-59, -43), radius = 8, height = 27, turn = 209 },
	{ kind = "lookout", at = v(176, 232), radius = 8, height = 27, turn = 231 },
	{ kind = "lookout", at = v(-255, -250), radius = 8, height = 27, turn = 150 },
	{ kind = "raptor", at = v(-138, -84), radius = 6, height = 8, turn = 254 },
	-- Valley of bones.
	{ kind = "longneck", at = v(-329, -194), radius = 24, height = 32, turn = 60 },
	{ kind = "skull", at = v(-282, -199), radius = 13, height = 26, turn = 190 },
	{ kind = "skull", at = v(340, 130), radius = 13, height = 22, turn = 240 },
	{ kind = "skull", at = v(56, -226), radius = 12, height = 21, turn = 170 },
	-- More hot springs.
	{ kind = "geyser", at = v(-318, 66), radius = 8, height = 11, turn = 0 },
	{ kind = "geyser", at = v(-286, 84), radius = 8, height = 7, turn = 0 },
	{ kind = "mudspring", at = v(-256, 52), radius = 9, height = 4, turn = 40 },
	{ kind = "geyser", at = v(-326, -66), radius = 8, height = 9, turn = 0 },
	-- Where a whole swarm of meteorites came down.
	{ kind = "crater", at = v(352, -150), radius = 13, height = 5, turn = 10 },
	{ kind = "crater", at = v(292, -236), radius = 16, height = 6, turn = 60 },
	{ kind = "crater", at = v(251, -277), radius = 9, height = 3, turn = 120 },
	{ kind = "hoodoo", at = v(305, -200), radius = 12, height = 50, turn = 10 },
	-- Woods.
	{ kind = "monkeytail", at = v(-276, 236), radius = 5, height = 70, turn = 50 },
	{ kind = "monkeytail", at = v(-226, 246), radius = 5, height = 58, turn = 20 },
	{ kind = "monkeytail", at = v(-299, 267), radius = 5, height = 62, turn = 58 },
	{ kind = "monkeytail", at = v(352, 50), radius = 5, height = 68, turn = 50 },
	{ kind = "monkeytail", at = v(372, 22), radius = 5, height = 60, turn = 34 },
	{ kind = "monkeytail", at = v(-132, -236), radius = 5, height = 66, turn = 82 },
	{ kind = "monkeytail", at = v(-366, 90), radius = 5, height = 64, turn = 84 },
	{ kind = "grove", at = v(-327, 144), radius = 15, height = 34, turn = 40 },
	{ kind = "grove", at = v(-88, 236), radius = 15, height = 32, turn = 38 },
	{ kind = "grove", at = v(322, 190), radius = 15, height = 36, turn = 76 },
	{ kind = "grove", at = v(372, -96), radius = 15, height = 34, turn = 120 },
	{ kind = "grove", at = v(-102, -330), radius = 15, height = 34, turn = 82 },
	{ kind = "grove", at = v(152, 172), radius = 15, height = 32, turn = 88 },
	{ kind = "grove", at = v(-40, -191), radius = 15, height = 32, turn = 50 },
	{ kind = "grove", at = v(236, -70), radius = 15, height = 32, turn = 98 },
	{ kind = "horsetail", at = v(-60, 120), radius = 6, height = 32, turn = 30 },
	{ kind = "horsetail", at = v(110, -60), radius = 6, height = 34, turn = 20 },
	{ kind = "horsetail", at = v(337, -23), radius = 6, height = 38, turn = 60 },
	{ kind = "horsetail", at = v(-180, 221), radius = 6, height = 30, turn = 0 },
	{ kind = "horsetail", at = v(199, 56), radius = 6, height = 32, turn = 6 },
	{ kind = "horsetail", at = v(-62, -304), radius = 6, height = 36, turn = 0 },
	{ kind = "nest", at = v(-152, -196), radius = 11, height = 9, turn = 200 },
	{ kind = "ammonite", at = v(-232, -142), radius = 9, height = 21, turn = 150 },
	{ kind = "log", at = v(54, -26), radius = 9, height = 12, turn = 100 },
	{ kind = "horsetail", at = v(-140, 48), radius = 6, height = 33, turn = 30 },
	{ kind = "mudspring", at = v(295, -78), radius = 9, height = 4, turn = 0 },
	{ kind = "log", at = v(108, -200), radius = 9, height = 12, turn = 300 },
	{ kind = "horsetail", at = v(200, -304), radius = 6, height = 36, turn = 60 },
	{ kind = "amber", at = v(-234, -46), radius = 8, height = 18, turn = 220 },
	{ kind = "raptor", at = v(-150, -318), radius = 6, height = 10, turn = 250 },
	{ kind = "raptor", at = v(-161, -297), radius = 6, height = 9, turn = 250 },
	-- Nursery around the hatchling.
	{ kind = "nest", at = v(84, -74), radius = 11, height = 9, turn = 20 },
	{ kind = "nest", at = v(60, -122), radius = 11, height = 9, turn = 70 },
	-- Gates of stone.
	{ kind = "arch", at = v(-145, 213), radius = 19, height = 30, turn = 35 },
	{ kind = "arch", at = v(214, 107), radius = 19, height = 30, turn = 70 },
	{ kind = "arch", at = v(-56, -149), radius = 19, height = 30, turn = 100 },
	{ kind = "arch", at = v(202, -181), radius = 19, height = 30, turn = 140 },
	{ kind = "amber", at = v(343, -64), radius = 8, height = 20, turn = 110 },
	{ kind = "amber", at = v(-90, 20), radius = 8, height = 17, turn = 200 },
	{ kind = "ammonite", at = v(262, 120), radius = 9, height = 20, turn = 200 },
	{ kind = "log", at = v(-196, 59), radius = 9, height = 12, turn = 60 },
	{ kind = "log", at = v(84, 170), radius = 9, height = 12, turn = 20 },
	{ kind = "hoodoo", at = v(-380, 50), radius = 13, height = 56, turn = 100 },
} :: { Thing }

-- What is left of a titan: the way from the rockets leads right through its chest.
DinoThings.RIBS = {
	{ at = v(0, 293), span = 98, height = 52, radius = 6 },
	{ at = v(0, 265), span = 108, height = 62, radius = 6 },
	{ at = v(0, 237), span = 112, height = 66, radius = 6 },
	{ at = v(0, 209), span = 108, height = 62, radius = 6 },
	{ at = v(0, 181), span = 98, height = 55, radius = 6 },
	{ at = v(0, 153), span = 84, height = 47, radius = 5 },
	{ at = v(0, 125), span = 66, height = 38, radius = 5 },
} :: { Rib }

-- Its tail bends down from the last rib to the ground.
DinoThings.TAIL = {
	{ at = v(12, 100), height = 28 },
	{ at = v(24, 80), height = 15 },
	{ at = v(37, 62), height = 5 },
	{ at = v(52, 48), height = 1.5 },
}
DinoThings.TAIL_FEET = {
	{ at = v(37, 62), radius = 5 },
	{ at = v(52, 48), radius = 4 },
}

return table.freeze(DinoThings)
