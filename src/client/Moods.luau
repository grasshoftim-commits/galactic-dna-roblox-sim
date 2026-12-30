--!strict
-- Light and air of the station and of every planet, and the flash in which a flight ends.
-- Flight switches between them.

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
}

local rgb = Color3.fromRGB

local LAB_MOOD: Mood = {
	ambient = Color3.fromRGB(104, 102, 146),
	outdoor = Color3.fromRGB(116, 112, 160),
	brightness = 3,
	shift = Color3.fromRGB(30, 20, 60),
	fogColor = Color3.fromRGB(10, 12, 30),
	fogEnd = 100000,
	tint = Color3.new(1, 1, 1),
	contrast = 0,
	saturation = 0,
}

local ELECTRO_MOOD: Mood = {
	ambient = Color3.fromRGB(112, 120, 168),
	outdoor = Color3.fromRGB(122, 130, 182),
	brightness = 2.6,
	shift = Color3.fromRGB(10, 25, 80),
	fogColor = Color3.fromRGB(26, 32, 84),
	fogEnd = 2200,
	tint = Color3.fromRGB(226, 236, 255),
	contrast = 0.08,
	saturation = 0.1,
}

local MAGMA_MOOD: Mood = {
	ambient = Color3.fromRGB(118, 78, 68),
	outdoor = Color3.fromRGB(132, 86, 72),
	brightness = 2.4,
	shift = Color3.fromRGB(70, 25, 5),
	fogColor = Color3.fromRGB(120, 38, 18),
	fogEnd = 2000,
	tint = Color3.fromRGB(255, 232, 218),
	contrast = 0.06,
	saturation = 0.08,
}

local ICE_MOOD: Mood = {
	ambient = Color3.fromRGB(116, 136, 176),
	outdoor = Color3.fromRGB(128, 150, 192),
	brightness = 2.4,
	shift = Color3.fromRGB(10, 35, 70),
	fogColor = Color3.fromRGB(70, 110, 175),
	fogEnd = 2400,
	tint = Color3.fromRGB(232, 244, 255),
	contrast = 0.08,
	saturation = 0.12,
}

local DESERT_MOOD: Mood = {
	ambient = Color3.fromRGB(134, 108, 92),
	outdoor = Color3.fromRGB(150, 122, 98),
	brightness = 2.9,
	shift = Color3.fromRGB(70, 40, 5),
	fogColor = Color3.fromRGB(205, 130, 70),
	fogEnd = 2800,
	tint = Color3.fromRGB(255, 244, 224),
	contrast = 0.08,
	saturation = 0.12,
}

local JUNGLE_MOOD: Mood = {
	ambient = rgb(140, 142, 128),
	outdoor = rgb(158, 160, 142),
	brightness = 3,
	shift = rgb(55, 45, 18),
	fogColor = rgb(120, 180, 180),
	fogEnd = 3400,
	tint = rgb(255, 252, 240),
	contrast = 0.06,
	saturation = 0.12,
}

local SPORTS_MOOD: Mood = {
	ambient = rgb(118, 124, 146),
	outdoor = rgb(134, 142, 164),
	brightness = 3,
	shift = rgb(30, 25, 15),
	fogColor = rgb(80, 130, 210),
	fogEnd = 3200,
	tint = rgb(255, 252, 244),
	contrast = 0.08,
	saturation = 0.16,
}

local OLYMPUS_MOOD: Mood = {
	ambient = rgb(140, 142, 172),
	outdoor = rgb(158, 160, 188),
	brightness = 2.9,
	shift = rgb(60, 45, 10),
	fogColor = rgb(190, 205, 250),
	fogEnd = 2800,
	tint = rgb(255, 250, 236),
	contrast = 0.06,
	saturation = 0.12,
}

local MEDIEVAL_MOOD: Mood = {
	ambient = rgb(112, 114, 116),
	outdoor = rgb(130, 130, 128),
	brightness = 2.8,
	shift = rgb(60, 40, 5),
	fogColor = rgb(170, 175, 175),
	fogEnd = 2500,
	tint = rgb(255, 246, 230),
	contrast = 0.08,
	saturation = 0.1,
}

local SHADOW_MOOD: Mood = {
	ambient = rgb(154, 130, 192),
	outdoor = rgb(166, 142, 204),
	brightness = 2.4,
	shift = rgb(60, 30, 90),
	fogColor = rgb(84, 48, 130),
	fogEnd = 1900,
	tint = rgb(248, 240, 255),
	contrast = 0.05,
	saturation = 0.03,
}

local DINO_MOOD: Mood = {
	ambient = rgb(150, 142, 130),
	outdoor = rgb(165, 156, 140),
	brightness = 3,
	shift = rgb(50, 36, 10),
	fogColor = rgb(210, 160, 120),
	fogEnd = 3600,
	tint = rgb(255, 250, 240),
	contrast = 0.06,
	saturation = 0.12,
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

return table.freeze({ LAB = LAB_MOOD, PLANETS = PLANETS, FLASHES = FLASHES })
