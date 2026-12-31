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
	-- Only below an open sky, the station has stars instead:
	sky: "Blue" | "Plain" | nil, -- blue above, or everywhere in the colours of the haze
	clouds: { color: Color3, cover: number, density: number }?,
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
	ambient = rgb(140, 148, 204),
	outdoor = rgb(152, 160, 216),
	brightness = 3.7,
	shift = Color3.fromRGB(10, 25, 80),
	fogColor = Color3.fromRGB(26, 32, 84),
	fogEnd = 2200,
	tint = Color3.fromRGB(226, 236, 255),
	contrast = 0.04,
	saturation = 0.16,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(112, 150, 255),
		far = rgb(120, 80, 255),
		density = 0.2,
		haze = 4,
		mote = rgb(120, 220, 255),
		sky = "Plain",
		clouds = { color = rgb(190, 200, 255), cover = 0.62, density = 0.4 },
	},
}

local MAGMA_MOOD: Mood = {
	ambient = rgb(162, 118, 106),
	outdoor = rgb(176, 128, 112),
	brightness = 3.6,
	shift = Color3.fromRGB(70, 25, 5),
	fogColor = Color3.fromRGB(120, 38, 18),
	fogEnd = 2000,
	tint = Color3.fromRGB(255, 232, 218),
	contrast = 0.04,
	saturation = 0.14,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 160, 100),
		far = rgb(235, 80, 50),
		density = 0.2,
		haze = 4,
		mote = rgb(255, 170, 70),
		sky = "Plain",
		clouds = { color = rgb(255, 190, 150), cover = 0.6, density = 0.4 },
	},
}

local ICE_MOOD: Mood = {
	ambient = rgb(142, 160, 196),
	outdoor = rgb(156, 174, 210),
	brightness = 2,
	shift = Color3.fromRGB(10, 35, 70),
	fogColor = Color3.fromRGB(70, 110, 175),
	fogEnd = 2400,
	tint = Color3.fromRGB(232, 244, 255),
	contrast = 0.04,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(220, 240, 255),
		far = rgb(150, 195, 255),
		density = 0.24,
		haze = 1.6,
		mote = rgb(225, 245, 255),
		sky = "Blue",
		clouds = { color = rgb(255, 255, 255), cover = 0.6, density = 0.4 },
	},
}

local DESERT_MOOD: Mood = {
	ambient = rgb(162, 136, 114),
	outdoor = rgb(178, 150, 122),
	brightness = 2.7,
	shift = Color3.fromRGB(70, 40, 5),
	fogColor = Color3.fromRGB(205, 130, 70),
	fogEnd = 2800,
	tint = Color3.fromRGB(255, 244, 224),
	contrast = 0.04,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(255, 212, 150),
		far = rgb(255, 140, 100),
		density = 0.2,
		haze = 4,
		mote = rgb(255, 225, 140),
		sky = "Plain",
		clouds = { color = rgb(255, 240, 220), cover = 0.52, density = 0.35 },
	},
}

local JUNGLE_MOOD: Mood = {
	ambient = rgb(152, 156, 142),
	outdoor = rgb(168, 172, 156),
	brightness = 4.2,
	shift = rgb(55, 45, 18),
	fogColor = rgb(120, 180, 180),
	fogEnd = 3400,
	tint = rgb(255, 252, 240),
	contrast = 0.04,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(200, 245, 235),
		far = rgb(120, 215, 225),
		density = 0.24,
		haze = 1.6,
		mote = rgb(210, 255, 120),
		sky = "Blue",
		clouds = { color = rgb(255, 255, 250), cover = 0.6, density = 0.4 },
	},
}

local HORROR_MOOD: Mood = {
	ambient = rgb(150, 150, 172),
	outdoor = rgb(162, 162, 186),
	brightness = 3.4,
	shift = rgb(70, 40, 10),
	fogColor = rgb(58, 116, 96),
	fogEnd = 2200,
	tint = rgb(250, 255, 248),
	contrast = 0.04,
	saturation = 0.16,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(112, 176, 128),
		far = rgb(60, 100, 120),
		density = 0.2,
		haze = 4,
		mote = rgb(170, 255, 90),
		sky = "Plain",
		clouds = { color = rgb(130, 170, 140), cover = 0.72, density = 0.6 },
	},
}

local OLYMPUS_MOOD: Mood = {
	ambient = rgb(148, 150, 176),
	outdoor = rgb(162, 164, 190),
	brightness = 1.4,
	shift = rgb(60, 45, 10),
	fogColor = rgb(190, 205, 250),
	fogEnd = 2800,
	tint = rgb(255, 250, 236),
	contrast = 0.04,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(240, 240, 255),
		far = rgb(180, 200, 255),
		density = 0.22,
		haze = 1.4,
		mote = rgb(255, 230, 140),
		sky = "Blue",
		clouds = { color = rgb(255, 250, 240), cover = 0.66, density = 0.5 },
	},
}

local MEDIEVAL_MOOD: Mood = {
	ambient = rgb(146, 146, 150),
	outdoor = rgb(164, 162, 162),
	brightness = 3.9,
	shift = rgb(60, 40, 5),
	fogColor = rgb(170, 175, 175),
	fogEnd = 2500,
	tint = rgb(255, 246, 230),
	contrast = 0.04,
	saturation = 0.16,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(205, 232, 255),
		far = rgb(130, 185, 255),
		density = 0.24,
		haze = 1.6,
		mote = rgb(255, 215, 120),
		sky = "Blue",
		clouds = { color = rgb(255, 250, 242), cover = 0.6, density = 0.4 },
	},
}

local SHADOW_MOOD: Mood = {
	ambient = rgb(160, 136, 200),
	outdoor = rgb(172, 148, 212),
	brightness = 3.6,
	shift = rgb(60, 30, 90),
	fogColor = rgb(84, 48, 130),
	fogEnd = 1900,
	tint = rgb(248, 240, 255),
	contrast = 0.04,
	saturation = 0.09,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(176, 104, 246),
		far = rgb(90, 60, 215),
		density = 0.2,
		haze = 4,
		mote = rgb(200, 110, 255),
		sky = "Plain",
		clouds = { color = rgb(226, 170, 255), cover = 0.64, density = 0.45 },
	},
}

local DINO_MOOD: Mood = {
	ambient = rgb(158, 150, 138),
	outdoor = rgb(174, 164, 150),
	brightness = 4,
	shift = rgb(50, 36, 10),
	fogColor = rgb(210, 160, 120),
	fogEnd = 3600,
	tint = rgb(255, 250, 240),
	contrast = 0.04,
	saturation = 0.18,
	clock = 11,
	bounce = 0.2,
	air = {
		near = rgb(228, 240, 250),
		far = rgb(170, 205, 250),
		density = 0.23,
		haze = 1.5,
		mote = rgb(255, 210, 130),
		sky = "Blue",
		clouds = { color = rgb(255, 236, 220), cover = 0.58, density = 0.4 },
	},
}

-- By planet id.
local PLANETS: { [string]: Mood } = {
	magma = MAGMA_MOOD,
	electro = ELECTRO_MOOD,
	ice = ICE_MOOD,
	desert = DESERT_MOOD,
	jungle = JUNGLE_MOOD,
	horror = HORROR_MOOD,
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
	horror = rgb(255, 176, 90),
	olympus = rgb(255, 250, 225),
	medieval = rgb(255, 230, 190),
	shadow = rgb(120, 50, 190),
	dino = rgb(255, 190, 120),
}

return table.freeze({ SPACE = SPACE_MOOD, LAB = LAB_MOOD, PLANETS = PLANETS, FLASHES = FLASHES })
