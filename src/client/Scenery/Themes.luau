--!strict
-- What the scenery of every planet looks like: always the same kinds of things, in the colours and
-- with the plants, animals and water that belong there.

export type Prop =
	"Tuft"
	| "Flower"
	| "Bush"
	| "Mushroom"
	| "Crystal"
	| "Pebbles"
	| "Cactus"
	| "Fern"
export type Theme = {
	rock: { Color3 }, -- blocks of the cliffs, from the usual ones to the rare ones
	lip: { Color3 }, -- what grows over their edge
	drape: number, -- how long it hangs down
	plate: number, -- how much the plates on the ground stand out from its colour
	patches: number,
	props: { { kind: Prop, count: number, size: number, colors: { Color3 } } }, -- stem, then the rest
	leaf: { Color3 }, -- of the plants on the ledges
	bloom: { Color3 },
	post: Color3, -- of the lamps
	lamp: Color3,
	water: { Color3 }, -- dark, normal and bright
	shines: boolean, -- does the water glow?
	flyer: { body: Color3, wing: Color3, tip: Color3, size: number, beat: number, glows: boolean },
}

local rgb = Color3.fromRGB

local Themes: { [string]: Theme } = {
	magma = {
		rock = { rgb(104, 74, 72), rgb(84, 60, 64), rgb(128, 88, 76), rgb(150, 70, 48) },
		lip = { rgb(74, 48, 50), rgb(226, 92, 30), rgb(255, 148, 44) },
		drape = 0.7,
		plate = 0.16,
		patches = 120,
		props = {
			{
				kind = "Crystal",
				count = 60,
				size = 1,
				colors = { rgb(255, 128, 40), rgb(255, 82, 50), rgb(255, 190, 80) },
			},
			{
				kind = "Pebbles",
				count = 110,
				size = 1,
				colors = { rgb(96, 70, 70), rgb(126, 88, 80), rgb(74, 54, 58) },
			},
			{
				kind = "Tuft",
				count = 90,
				size = 0.9,
				colors = { rgb(196, 70, 34), rgb(240, 120, 44), rgb(255, 176, 70) },
			},
			{
				kind = "Mushroom",
				count = 40,
				size = 1,
				colors = { rgb(120, 82, 74), rgb(240, 96, 36), rgb(255, 210, 110) },
			},
		},
		leaf = { rgb(214, 86, 34), rgb(170, 56, 36) },
		bloom = { rgb(255, 190, 70), rgb(255, 110, 60) },
		post = rgb(70, 52, 54),
		lamp = rgb(255, 160, 70),
		water = { rgb(226, 62, 14), rgb(255, 112, 26), rgb(255, 196, 80) },
		shines = true,
		flyer = {
			body = rgb(120, 40, 24),
			wing = rgb(255, 130, 40),
			tip = rgb(255, 214, 90),
			size = 1,
			beat = 13,
			glows = true,
		},
	},
	electro = {
		rock = { rgb(70, 80, 142), rgb(56, 64, 120), rgb(92, 106, 176), rgb(96, 70, 168) },
		lip = { rgb(48, 148, 226), rgb(90, 214, 255), rgb(168, 110, 255) },
		drape = 0.8,
		plate = 0.16,
		patches = 110,
		props = {
			{
				kind = "Crystal",
				count = 90,
				size = 1.1,
				colors = { rgb(90, 220, 255), rgb(180, 110, 255), rgb(255, 110, 220) },
			},
			{
				kind = "Pebbles",
				count = 80,
				size = 1,
				colors = { rgb(76, 86, 146), rgb(104, 116, 184), rgb(60, 66, 118) },
			},
			{
				kind = "Tuft",
				count = 90,
				size = 0.9,
				colors = { rgb(40, 130, 210), rgb(80, 200, 250), rgb(170, 240, 255) },
			},
			{
				kind = "Mushroom",
				count = 50,
				size = 1.1,
				colors = { rgb(150, 160, 220), rgb(240, 90, 210), rgb(255, 220, 90) },
			},
		},
		leaf = { rgb(60, 170, 235), rgb(120, 100, 240) },
		bloom = { rgb(255, 110, 220), rgb(255, 226, 90) },
		post = rgb(44, 50, 92),
		lamp = rgb(120, 220, 255),
		water = { rgb(40, 90, 235), rgb(60, 190, 255), rgb(200, 250, 255) },
		shines = true,
		flyer = {
			body = rgb(60, 70, 130),
			wing = rgb(110, 225, 255),
			tip = rgb(255, 130, 230),
			size = 0.9,
			beat = 17,
			glows = true,
		},
	},
	ice = {
		rock = { rgb(150, 196, 246), rgb(120, 170, 236), rgb(196, 226, 252), rgb(160, 150, 240) },
		lip = { rgb(244, 250, 255), rgb(218, 238, 255), rgb(150, 220, 255) },
		drape = 0.85,
		plate = 0.07,
		patches = 110,
		props = {
			{
				kind = "Crystal",
				count = 90,
				size = 1.1,
				colors = { rgb(140, 226, 255), rgb(176, 150, 255), rgb(224, 248, 255) },
			},
			{
				kind = "Bush",
				count = 60,
				size = 0.9,
				colors = { rgb(236, 246, 255), rgb(206, 228, 250), rgb(96, 170, 170) },
			},
			{
				kind = "Pebbles",
				count = 80,
				size = 1,
				colors = { rgb(150, 180, 224), rgb(210, 230, 250), rgb(120, 146, 200) },
			},
			{
				kind = "Tuft",
				count = 90,
				size = 0.8,
				colors = { rgb(96, 176, 190), rgb(150, 216, 226), rgb(236, 250, 255) },
			},
		},
		leaf = { rgb(232, 244, 255), rgb(120, 190, 200) },
		bloom = { rgb(150, 220, 255), rgb(255, 150, 200) },
		post = rgb(96, 66, 58),
		lamp = rgb(255, 196, 110),
		water = { rgb(70, 150, 236), rgb(124, 206, 255), rgb(236, 250, 255) },
		shines = false,
		flyer = {
			body = rgb(250, 252, 255),
			wing = rgb(224, 240, 255),
			tip = rgb(110, 170, 230),
			size = 1.5,
			beat = 8,
			glows = false,
		},
	},
	desert = {
		rock = { rgb(222, 168, 104), rgb(200, 142, 84), rgb(238, 194, 130), rgb(206, 112, 78) },
		lip = { rgb(246, 212, 140), rgb(232, 184, 96), rgb(120, 170, 80) },
		drape = 0.55,
		plate = 0.1,
		patches = 110,
		props = {
			{
				kind = "Cactus",
				count = 50,
				size = 1.1,
				colors = { rgb(84, 164, 84), rgb(112, 192, 96), rgb(255, 110, 170) },
			},
			{
				kind = "Tuft",
				count = 130,
				size = 0.9,
				colors = { rgb(176, 150, 70), rgb(214, 186, 92), rgb(140, 170, 80) },
			},
			{
				kind = "Pebbles",
				count = 100,
				size = 1,
				colors = { rgb(206, 150, 94), rgb(236, 196, 138), rgb(178, 118, 74) },
			},
			{
				kind = "Flower",
				count = 60,
				size = 0.9,
				colors = { rgb(110, 160, 76), rgb(255, 120, 160), rgb(255, 214, 90) },
			},
		},
		leaf = { rgb(120, 176, 84), rgb(158, 196, 92) },
		bloom = { rgb(255, 110, 160), rgb(255, 196, 70) },
		post = rgb(140, 92, 58),
		lamp = rgb(255, 190, 90),
		water = { rgb(36, 160, 190), rgb(70, 208, 220), rgb(220, 252, 246) },
		shines = false,
		flyer = {
			body = rgb(200, 140, 40),
			wing = rgb(70, 215, 205),
			tip = rgb(255, 220, 110),
			size = 0.9,
			beat = 16,
			glows = false,
		},
	},
	jungle = {
		rock = { rgb(84, 126, 122), rgb(68, 106, 108), rgb(112, 146, 128), rgb(128, 110, 86) },
		lip = { rgb(88, 186, 62), rgb(58, 156, 62), rgb(142, 214, 74) },
		drape = 1.2,
		plate = 0.14,
		patches = 90,
		props = {
			{
				kind = "Flower",
				count = 110,
				size = 1.2,
				colors = { rgb(60, 150, 66), rgb(255, 96, 170), rgb(255, 214, 90) },
			},
			{
				kind = "Mushroom",
				count = 60,
				size = 1.2,
				colors = { rgb(240, 226, 196), rgb(240, 84, 84), rgb(255, 246, 226) },
			},
			{
				kind = "Fern",
				count = 50,
				size = 1.1,
				colors = { rgb(56, 150, 70), rgb(94, 190, 80), rgb(140, 214, 84) },
			},
			{
				kind = "Pebbles",
				count = 60,
				size = 1,
				colors = { rgb(104, 126, 118), rgb(136, 154, 140), rgb(84, 104, 100) },
			},
		},
		leaf = { rgb(84, 184, 66), rgb(46, 148, 84) },
		bloom = { rgb(255, 96, 176), rgb(255, 170, 60) },
		post = rgb(112, 76, 48),
		lamp = rgb(255, 206, 110),
		water = { rgb(34, 138, 210), rgb(84, 194, 244), rgb(230, 250, 255) },
		shines = false,
		flyer = {
			body = rgb(50, 44, 60),
			wing = rgb(70, 170, 255),
			tip = rgb(255, 240, 120),
			size = 1.1,
			beat = 9,
			glows = false,
		},
	},
	horror = {
		rock = { rgb(74, 98, 104), rgb(60, 78, 92), rgb(98, 122, 116), rgb(92, 70, 118) },
		lip = { rgb(84, 122, 62), rgb(116, 78, 148), rgb(150, 190, 60) },
		drape = 1.1,
		plate = 0.14,
		patches = 110,
		props = {
			{
				kind = "Mushroom",
				count = 90,
				size = 1.2,
				colors = { rgb(216, 226, 200), rgb(130, 230, 70), rgb(230, 255, 170) },
			},
			{
				kind = "Tuft",
				count = 130,
				size = 1,
				colors = { rgb(70, 104, 76), rgb(98, 140, 84), rgb(140, 96, 160) },
			},
			{
				kind = "Pebbles",
				count = 70,
				size = 1,
				colors = { rgb(84, 104, 108), rgb(120, 138, 134), rgb(62, 78, 88) },
			},
			{
				kind = "Flower",
				count = 50,
				size = 1,
				colors = { rgb(70, 100, 66), rgb(255, 128, 40), rgb(255, 214, 90) },
			},
		},
		leaf = { rgb(96, 130, 64), rgb(112, 80, 146) },
		bloom = { rgb(255, 128, 40), rgb(150, 235, 80) },
		post = rgb(44, 40, 52),
		lamp = rgb(255, 146, 56),
		water = { rgb(48, 150, 50), rgb(110, 224, 60), rgb(214, 255, 140) },
		shines = true,
		flyer = {
			body = rgb(38, 30, 48),
			wing = rgb(84, 56, 112),
			tip = rgb(56, 38, 78),
			size = 1.5,
			beat = 12,
			glows = false,
		},
	},
	olympus = {
		rock = { rgb(214, 212, 230), rgb(190, 190, 218), rgb(236, 232, 240), rgb(226, 200, 150) },
		lip = { rgb(118, 192, 92), rgb(250, 250, 255), rgb(255, 214, 110) },
		drape = 0.9,
		plate = 0.07,
		patches = 100,
		props = {
			{
				kind = "Flower",
				count = 130,
				size = 1,
				colors = { rgb(104, 176, 92), rgb(190, 140, 255), rgb(255, 224, 120) },
			},
			{
				kind = "Bush",
				count = 60,
				size = 1,
				colors = { rgb(112, 186, 96), rgb(82, 158, 88), rgb(255, 170, 200) },
			},
			{
				kind = "Tuft",
				count = 90,
				size = 0.9,
				colors = { rgb(120, 188, 96), rgb(160, 214, 110), rgb(220, 236, 150) },
			},
			{
				kind = "Pebbles",
				count = 60,
				size = 1,
				colors = { rgb(212, 210, 228), rgb(240, 238, 246), rgb(180, 182, 210) },
			},
		},
		leaf = { rgb(110, 186, 90), rgb(150, 206, 104) },
		bloom = { rgb(190, 130, 255), rgb(255, 160, 200) },
		post = rgb(232, 226, 236),
		lamp = rgb(255, 214, 120),
		water = { rgb(80, 160, 240), rgb(144, 212, 255), rgb(246, 252, 255) },
		shines = false,
		flyer = {
			body = rgb(252, 252, 255),
			wing = rgb(244, 246, 255),
			tip = rgb(255, 220, 130),
			size = 1.5,
			beat = 9,
			glows = false,
		},
	},
	medieval = {
		rock = { rgb(150, 134, 114), rgb(126, 112, 98), rgb(180, 160, 130), rgb(96, 122, 122) },
		lip = { rgb(104, 184, 60), rgb(80, 160, 56), rgb(150, 208, 72) },
		drape = 0.9,
		plate = 0.12,
		patches = 130,
		props = {
			{
				kind = "Flower",
				count = 150,
				size = 1,
				colors = { rgb(84, 160, 62), rgb(255, 110, 130), rgb(255, 220, 90) },
			},
			{
				kind = "Tuft",
				count = 170,
				size = 1,
				colors = { rgb(84, 164, 60), rgb(116, 192, 70), rgb(164, 214, 84) },
			},
			{
				kind = "Bush",
				count = 60,
				size = 1,
				colors = { rgb(84, 162, 66), rgb(62, 136, 62), rgb(255, 150, 190) },
			},
			{
				kind = "Pebbles",
				count = 60,
				size = 1,
				colors = { rgb(146, 140, 132), rgb(178, 170, 158), rgb(116, 112, 110) },
			},
		},
		leaf = { rgb(94, 176, 62), rgb(68, 144, 62) },
		bloom = { rgb(255, 120, 170), rgb(255, 206, 80) },
		post = rgb(104, 70, 46),
		lamp = rgb(255, 196, 96),
		water = { rgb(48, 132, 220), rgb(100, 190, 246), rgb(236, 250, 255) },
		shines = false,
		flyer = {
			body = rgb(64, 48, 40),
			wing = rgb(255, 156, 60),
			tip = rgb(255, 236, 150),
			size = 0.9,
			beat = 10,
			glows = false,
		},
	},
	shadow = {
		rock = { rgb(92, 66, 146), rgb(72, 52, 122), rgb(120, 86, 178), rgb(70, 80, 170) },
		lip = { rgb(190, 84, 226), rgb(120, 70, 210), rgb(240, 130, 230) },
		drape = 1,
		plate = 0.16,
		patches = 110,
		props = {
			{
				kind = "Crystal",
				count = 110,
				size = 1.2,
				colors = { rgb(196, 100, 255), rgb(90, 200, 255), rgb(255, 120, 220) },
			},
			{
				kind = "Mushroom",
				count = 60,
				size = 1.2,
				colors = { rgb(190, 170, 226), rgb(200, 80, 240), rgb(150, 230, 255) },
			},
			{
				kind = "Tuft",
				count = 110,
				size = 1,
				colors = { rgb(110, 66, 190), rgb(158, 90, 226), rgb(226, 140, 255) },
			},
			{
				kind = "Pebbles",
				count = 60,
				size = 1,
				colors = { rgb(98, 76, 150), rgb(130, 102, 184), rgb(72, 56, 118) },
			},
		},
		leaf = { rgb(150, 80, 220), rgb(96, 70, 200) },
		bloom = { rgb(255, 120, 220), rgb(120, 220, 255) },
		post = rgb(52, 38, 84),
		lamp = rgb(210, 130, 255),
		water = { rgb(120, 40, 220), rgb(180, 90, 255), rgb(240, 200, 255) },
		shines = true,
		flyer = {
			body = rgb(60, 40, 100),
			wing = rgb(200, 110, 255),
			tip = rgb(120, 230, 255),
			size = 1.1,
			beat = 9,
			glows = true,
		},
	},
	dino = {
		rock = { rgb(190, 112, 74), rgb(160, 90, 66), rgb(214, 144, 92), rgb(104, 122, 112) },
		lip = { rgb(112, 178, 62), rgb(82, 150, 62), rgb(168, 204, 76) },
		drape = 1.1,
		plate = 0.12,
		patches = 120,
		props = {
			{
				kind = "Fern",
				count = 130,
				size = 1.2,
				colors = { rgb(76, 150, 66), rgb(110, 182, 72), rgb(166, 208, 84) },
			},
			{
				kind = "Tuft",
				count = 110,
				size = 1,
				colors = { rgb(110, 160, 62), rgb(150, 192, 74), rgb(206, 208, 96) },
			},
			{
				kind = "Mushroom",
				count = 50,
				size = 1.2,
				colors = { rgb(238, 220, 188), rgb(236, 122, 60), rgb(255, 236, 190) },
			},
			{
				kind = "Pebbles",
				count = 80,
				size = 1.1,
				colors = { rgb(166, 116, 86), rgb(204, 158, 118), rgb(130, 92, 76) },
			},
		},
		leaf = { rgb(100, 170, 62), rgb(68, 138, 66) },
		bloom = { rgb(255, 140, 70), rgb(255, 214, 90) },
		post = rgb(112, 78, 52),
		lamp = rgb(255, 180, 86),
		water = { rgb(40, 144, 200), rgb(92, 204, 232), rgb(230, 252, 250) },
		shines = false,
		flyer = {
			body = rgb(60, 110, 90),
			wing = rgb(190, 240, 230),
			tip = rgb(255, 150, 90),
			size = 1.1,
			beat = 19,
			glows = false,
		},
	},
}

return table.freeze(Themes)
