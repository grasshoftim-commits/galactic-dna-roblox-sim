--!strict
-- Light and air of the station and of every planet, and the flash in which a flight ends.
-- Flight switches between them.

-- Haze in the distance, which also colours the sky.
export type Air = {
	near: Color3, -- towards the sun
	far: Color3, -- away from it
	density: number,
	haze: number,
	mote: Color3, -- of the lights that float around the player
}

export type Mood = {
	ambient: Color3,
	outdoor: Color3,
	brightness: number,
	shift: Color3, -- tint of everything the sun shines on
	fogColor: Color3,
	fogEnd: number,
	tint: Color3,
	contrast: number,
	saturation: number,
	clock: number, -- height of the sun
	bounce: number, -- share of the sky in the ambient light
	air: Air?, -- nil in space
}

local rgb = Color3.fromRGB

-- While flying and during the fusion shows.
local SPACE_MOOD: Mood = {
	ambient = Color3.fromRGB(104, 102, 146),
	outdoor = Color3.fromRGB(116, 112, 160),
	brightness = 3,
	shift = Color3.fromRGB(30, 20, 60),
	fogColor = Color3.fromRGB(10, 12, 30),
	fogEnd = 100000,
	tint = Color3.new(1, 1, 1),
	contrast = 0,
	saturation = 0,
	clock = 9.5,
	bounce = 0.4,
	air = nil,
}

local LAB_MOOD: Mood = {
	ambient = rgb(138, 130, 190),
	outdoor = rgb(162, 154, 214),
	brightness = 4.4,
	shift = rgb(70, 45, 25),
	fogColor = rgb(10, 12, 30),
	fogEnd = 100000,
	tint = Color3.new(1, 1, 1),
	contrast = 0.05,
	saturation = 0.1,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(150, 120, 255),
		far = rgb(110, 70, 220),
		density = 0.26,
		haze = 2.1,
		mote = rgb(170, 140, 255),
	},
}

local ELECTRO_MOOD: Mood = {
	ambient = Color3.fromRGB(112, 120, 168),
	outdoor = Color3.fromRGB(122, 130, 182),
	brightness = 3.9,
	shift = Color3.fromRGB(10, 25, 80),
	fogColor = Color3.fromRGB(26, 32, 84),
	fogEnd = 2200,
	tint = Color3.fromRGB(226, 236, 255),
	contrast = 0.06,
	saturation = 0.16,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(120, 190, 255),
		far = rgb(95, 130, 255),
		density = 0.29,
		haze = 2.2,
		mote = rgb(120, 220, 255),
	},
}

local MAGMA_MOOD: Mood = {
	ambient = Color3.fromRGB(118, 78, 68),
	outdoor = Color3.fromRGB(132, 86, 72),
	brightness = 3.8,
	shift = Color3.fromRGB(70, 25, 5),
	fogColor = Color3.fromRGB(120, 38, 18),
	fogEnd = 2000,
	tint = Color3.fromRGB(255, 232, 218),
	contrast = 0.06,
	saturation = 0.14,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 175, 120),
		far = rgb(245, 135, 105),
		density = 0.3,
		haze = 2.2,
		mote = rgb(255, 170, 70),
	},
}

local ICE_MOOD: Mood = {
	ambient = Color3.fromRGB(116, 136, 176),
	outdoor = Color3.fromRGB(128, 150, 192),
	brightness = 1.9,
	shift = Color3.fromRGB(10, 35, 70),
	fogColor = Color3.fromRGB(70, 110, 175),
	fogEnd = 2400,
	tint = Color3.fromRGB(232, 244, 255),
	contrast = 0.06,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(205, 235, 255),
		far = rgb(135, 185, 255),
		density = 0.3,
		haze = 2.4,
		mote = rgb(225, 245, 255),
	},
}

local DESERT_MOOD: Mood = {
	ambient = Color3.fromRGB(134, 108, 92),
	outdoor = Color3.fromRGB(150, 122, 98),
	brightness = 2.7,
	shift = Color3.fromRGB(70, 40, 5),
	fogColor = Color3.fromRGB(205, 130, 70),
	fogEnd = 2800,
	tint = Color3.fromRGB(255, 244, 224),
	contrast = 0.06,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 215, 165),
		far = rgb(248, 170, 145),
		density = 0.28,
		haze = 2.2,
		mote = rgb(255, 225, 140),
	},
}

local JUNGLE_MOOD: Mood = {
	ambient = rgb(140, 142, 128),
	outdoor = rgb(158, 160, 142),
	brightness = 4.4,
	shift = rgb(55, 45, 18),
	fogColor = rgb(120, 180, 180),
	fogEnd = 3400,
	tint = rgb(255, 252, 240),
	contrast = 0.06,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(170, 240, 225),
		far = rgb(80, 180, 200),
		density = 0.28,
		haze = 2.2,
		mote = rgb(210, 255, 120),
	},
}

local SPORTS_MOOD: Mood = {
	ambient = rgb(118, 124, 146),
	outdoor = rgb(134, 142, 164),
	brightness = 4.2,
	shift = rgb(30, 25, 15),
	fogColor = rgb(80, 130, 210),
	fogEnd = 3200,
	tint = rgb(255, 252, 244),
	contrast = 0.06,
	saturation = 0.22,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(170, 215, 255),
		far = rgb(110, 170, 250),
		density = 0.26,
		haze = 2.2,
		mote = rgb(255, 240, 180),
	},
}

local OLYMPUS_MOOD: Mood = {
	ambient = rgb(120, 122, 152),
	outdoor = rgb(134, 136, 166),
	brightness = 1.8,
	shift = rgb(60, 45, 10),
	fogColor = rgb(190, 205, 250),
	fogEnd = 2800,
	tint = rgb(255, 250, 236),
	contrast = 0.06,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 235, 210),
		far = rgb(165, 175, 255),
		density = 0.28,
		haze = 2.3,
		mote = rgb(255, 230, 140),
	},
}

local MEDIEVAL_MOOD: Mood = {
	ambient = rgb(112, 114, 116),
	outdoor = rgb(130, 130, 128),
	brightness = 4.1,
	shift = rgb(60, 40, 5),
	fogColor = rgb(170, 175, 175),
	fogEnd = 2500,
	tint = rgb(255, 246, 230),
	contrast = 0.06,
	saturation = 0.16,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 220, 170),
		far = rgb(130, 160, 220),
		density = 0.27,
		haze = 2.2,
		mote = rgb(255, 215, 120),
	},
}

local SHADOW_MOOD: Mood = {
	ambient = rgb(154, 130, 192),
	outdoor = rgb(166, 142, 204),
	brightness = 3.6,
	shift = rgb(60, 30, 90),
	fogColor = rgb(84, 48, 130),
	fogEnd = 1900,
	tint = rgb(248, 240, 255),
	contrast = 0.06,
	saturation = 0.09,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(200, 130, 255),
		far = rgb(110, 60, 200),
		density = 0.31,
		haze = 2.3,
		mote = rgb(200, 110, 255),
	},
}

local DINO_MOOD: Mood = {
	ambient = rgb(150, 142, 130),
	outdoor = rgb(165, 156, 140),
	brightness = 4.2,
	shift = rgb(50, 36, 10),
	fogColor = rgb(210, 160, 120),
	fogEnd = 3600,
	tint = rgb(255, 250, 240),
	contrast = 0.06,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 210, 160),
		far = rgb(245, 172, 160),
		density = 0.27,
		haze = 2.2,
		mote = rgb(255, 210, 130),
	},
}

-- By planet id.
local PLANETS: { [string]: Mood } = {
	magma = MAGMA_MOOD,
	electro = ELECTRO_MOOD,
	ice = ICE_MOOD,
	desert = DESERT_MOOD,
	jungle = JUNGLE_MOOD,
	sports = SPORTS_MOOD,
	olympus = OLYMPUS_MOOD,
	medieval = MEDIEVAL_MOOD,
	shadow = SHADOW_MOOD,
	dino = DINO_MOOD,
}
local FLASHES: { [string]: Color3 } = {
	magma = rgb(255, 170, 90),
	electro = rgb(205, 235, 255),
	ice = rgb(240, 250, 255),
	desert = rgb(255, 226, 160),
	jungle = rgb(205, 255, 170),
	sports = rgb(225, 240, 255),
	olympus = rgb(255, 250, 225),
	medieval = rgb(255, 230, 190),
	shadow = rgb(120, 50, 190),
	dino = rgb(255, 190, 120),
}

return table.freeze({ SPACE = SPACE_MOOD, LAB = LAB_MOOD, PLANETS = PLANETS, FLASHES = FLASHES })
