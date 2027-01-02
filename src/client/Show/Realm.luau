--!strict
-- What the fusion show looks and sounds like on each planet: colours and sounds.

export type Realm = {
	hot: Color3, -- strong and dark, for floods of light
	glow: Color3, -- bright, for lines and sparks
	pale: Color3, -- almost white, the hottest place
	sky: Color3,
	voice: string, -- cues of Sounds.SHOW
	rise: string,
	sting: string,
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local MAGMA: Realm = {
	hot = rgb(255, 45, 10),
	glow = rgb(255, 165, 35),
	pale = rgb(255, 236, 170),
	sky = rgb(62, 8, 6),
	voice = "lava",
	rise = "riseMagma",
	sting = "stingMagma",
}

local ELECTRO: Realm = {
	hot = rgb(35, 70, 255),
	glow = rgb(90, 220, 255),
	pale = rgb(225, 250, 255),
	sky = rgb(12, 14, 74),
	voice = "thunder",
	rise = "riseElectro",
	sting = "stingElectro",
}

local FROST: Realm = {
	hot = rgb(40, 130, 255),
	glow = rgb(140, 235, 255),
	pale = rgb(240, 252, 255),
	sky = rgb(8, 40, 82),
	voice = "ice",
	rise = "riseIce",
	sting = "stingIce",
}

local DESERT: Realm = {
	hot = rgb(255, 125, 10),
	glow = rgb(255, 215, 85),
	pale = rgb(255, 246, 205),
	sky = rgb(74, 34, 6),
	voice = "sand",
	rise = "riseDesert",
	sting = "stingDesert",
}

local JUNGLE: Realm = {
	hot = rgb(20, 170, 50),
	glow = rgb(140, 255, 70),
	pale = rgb(240, 255, 190),
	sky = rgb(8, 46, 22),
	voice = "roar",
	rise = "riseWild",
	sting = "stingMagma",
}

local HORROR: Realm = {
	hot = rgb(255, 104, 16),
	glow = rgb(166, 255, 58),
	pale = rgb(246, 255, 196),
	sky = rgb(14, 40, 38),
	voice = "roar",
	rise = "riseHuge",
	sting = "stingElectro",
}

local OLYMPUS: Realm = {
	hot = rgb(255, 170, 30),
	glow = rgb(255, 225, 110),
	pale = rgb(255, 252, 230),
	sky = rgb(40, 62, 128),
	voice = "thunder",
	rise = "riseElectro",
	sting = "stingElectro",
}

local MEDIEVAL: Realm = {
	hot = rgb(215, 30, 40),
	glow = rgb(255, 175, 65),
	pale = rgb(255, 240, 200),
	sky = rgb(34, 24, 60),
	voice = "clank",
	rise = "riseHuge",
	sting = "stingDesert",
}

local SHADOW: Realm = {
	hot = rgb(110, 20, 220),
	glow = rgb(200, 100, 255),
	pale = rgb(244, 220, 255),
	sky = rgb(30, 6, 62),
	voice = "suck",
	rise = "riseHuge",
	sting = "stingIce",
}

local DINO: Realm = {
	hot = rgb(255, 80, 15),
	glow = rgb(255, 190, 70),
	pale = rgb(255, 244, 200),
	sky = rgb(66, 26, 14),
	voice = "roar",
	rise = "riseMagma",
	sting = "stingMagma",
}

-- By planet id.
local REALMS: { [string]: Realm } = {
	magma = MAGMA,
	electro = ELECTRO,
	ice = FROST,
	desert = DESERT,
	jungle = JUNGLE,
	horror = HORROR,
	olympus = OLYMPUS,
	medieval = MEDIEVAL,
	shadow = SHADOW,
	dino = DINO,
}

local Realm = {}

-- Some rarities are almost white; then the planet lends its colour, or nothing would stand out.
function Realm.vivid(color: Color3, realm: Realm): Color3
	local _, saturation = color:ToHSV()
	return if saturation < 0.3 then color:Lerp(realm.glow, 0.7) else color
end

-- A planet without its own look looks like the electric one.
function Realm.of(planet: string): Realm
	return REALMS[planet] or ELECTRO
end

return Realm
