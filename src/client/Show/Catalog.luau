--!strict
-- How rare a result counts in the show, and which story of its home world the core flies into. Every
-- planet has two or three of them (see Show.Stories), and a creature always gets the same one.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Hybrids = require(Shared.Hybrids)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local Director = require(script.Parent.Director)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Timing = require(script.Parent.Timing)
local Stories = script.Parent.Stories
local Desert = require(Stories.Desert)
local Dino = require(Stories.Dino)
local Electro = require(Stories.Electro)
local Horror = require(Stories.Horror)
local Ice = require(Stories.Ice)
local Jungle = require(Stories.Jungle)
local Magma = require(Stories.Magma)
local Medieval = require(Stories.Medieval)
local Olympus = require(Stories.Olympus)
local Shadow = require(Stories.Shadow)

type Make = (stage: Kit.Stage, realm: Realm.Realm, seconds: number) -> Director.Story
type Heart = (share: number, stage: Kit.Stage) -> Vector3
-- Where the core flies in a story. Shares are those of the whole story, of which only the end is told.
export type Scene = {
	make: Make,
	strike: number, -- share at which the core hits and everything breaks
	heart: Heart, -- its goal, and where it is afterwards
	size: number, -- radius once it has taken up the light there
	rides: boolean?, -- the heart has its whole way; otherwise it flies there from the camera
}

local V = Vector3.new
local smooth = Kit.smooth
local BEST_OF_PLANET = 8 -- least rank

local function still(x: number, y: number, z: number): Heart
	local at = V(x, y, z)
	return function()
		return at
	end
end
local MIDDLE = still(0, 0, 0)

-- Up with the light of the pyramid into the galaxy.
local function alongBeam(share: number): Vector3
	return V(0, 50, 0):Lerp(V(0, 520, 0), smooth(0.52, 0.69, share) ^ 1.6)
end
-- Through the gate, always ahead of the camera, to the hole at the other end.
local function throughGate(share: number, stage: Kit.Stage): Vector3
	if share < 0.62 then
		return V(0, 0, smooth(0.56, 0.62, share) * 60)
	end
	return V(0, 0, math.min(stage.look.Z + 40, 640))
end
-- The snake catches it and shoots towards the camera with it.
local function withSnake(share: number): Vector3
	return V(0, 0, -150 * smooth(0.68, 0.86, share))
end
-- Out of the sack and over the roofs.
local function outOfSack(share: number): Vector3
	local t = math.clamp((share - 0.775) / 0.075, 0, 1)
	local up = 1 - (1 - t) ^ 2
	return V(0, 19, 40):Lerp(V(0, 80, 14), t) + V(0, (up - t) * 90, 0)
end
local function outOfPumpkin(share: number): Vector3
	return V(0, 20, 30):Lerp(V(0, 34, 30), smooth(0.775, 0.85, share))
end
-- From a catapult in the dark into the castle.
local function boulder(share: number): Vector3
	local at = V(-190, 190, -330):Lerp(V(0, 46, 0), math.clamp((share - 0.51) / 0.19, 0, 1) ^ 1.4)
	return at:Lerp(Vector3.zero, smooth(0.7, 0.82, share))
end
-- An asteroid, and from the crater down into the planet, which then splits around it.
local function asteroid(share: number): Vector3
	local crater = V(-20, 44, -52)
	local at = V(-300, 260, -520):Lerp(crater, math.clamp(share / 0.56, 0, 1) ^ 1.7)
	return at:Lerp(Vector3.zero, smooth(0.58, 0.78, share))
end
-- Across space onto the planet, and into its middle.
local function comet(share: number): Vector3
	local start, goal = V(-120, 90, -560), V(0, 0, 330)
	local surface = goal - (goal - start).Unit * 58
	local at = start:Lerp(surface, math.clamp((share - 0.1) / 0.5, 0, 1) ^ 1.9)
	return at:Lerp(goal, smooth(0.6, 0.68, share))
end
-- Down onto the world together with the golden bolt.
local function withSpear(share: number): Vector3
	local fall = math.clamp((share - 0.52) / 0.16, 0, 1) ^ 2
	return V(0, 330, 0):Lerp(V(0, 20, 0), fall):Lerp(Vector3.zero, smooth(0.68, 0.74, share))
end

-- By planet id. Other planets borrow the ones of the electric planet.
local STORIES: { [string]: { Scene } } = {
	magma = {
		{ make = Magma.supernova, strike = 0.46, heart = MIDDLE, size = 16 },
		{ make = Magma.dive, strike = 0.84, heart = still(0, 0, 250), size = 17 },
		{ make = Magma.comet, strike = 0.6, heart = comet, size = 27, rides = true },
	},
	electro = {
		{ make = Electro.pulsar, strike = 0.74, heart = MIDDLE, size = 13 },
		{ make = Electro.storm, strike = 0.72, heart = MIDDLE, size = 28 },
	},
	ice = {
		{ make = Ice.zero, strike = 0.82, heart = MIDDLE, size = 15 },
		{ make = Ice.rings, strike = 0.68, heart = MIDDLE, size = 24 },
		{ make = Ice.crystal, strike = 0.7, heart = MIDDLE, size = 20 },
	},
	desert = {
		{ make = Desert.hourglass, strike = 0.62, heart = MIDDLE, size = 16 },
		{ make = Desert.eclipse, strike = 0.52, heart = alongBeam, size = 14 },
		{ make = Desert.gate, strike = 0.52, heart = throughGate, size = 17 },
	},
	jungle = {
		{ make = Jungle.worldTree, strike = 0.7, heart = still(0, 154, 0), size = 14 },
		{ make = Jungle.serpent, strike = 0.66, heart = withSnake, size = 11 },
	},
	horror = {
		{ make = Horror.gate, strike = 0.775, heart = outOfPumpkin, size = 22 },
		{ make = Horror.whistler, strike = 0.775, heart = outOfSack, size = 17 },
	},
	olympus = {
		{ make = Olympus.temple, strike = 0.76, heart = MIDDLE, size = 16 },
		{ make = Olympus.spear, strike = 0.68, heart = withSpear, size = 33, rides = true },
	},
	medieval = {
		{ make = Medieval.sword, strike = 0.64, heart = MIDDLE, size = 34 },
		{ make = Medieval.siege, strike = 0.7, heart = boulder, size = 24, rides = true },
	},
	shadow = {
		{ make = Shadow.hands, strike = 0.76, heart = MIDDLE, size = 32 },
		{ make = Shadow.mirror, strike = 0.76, heart = still(0, 0, 340), size = 18 },
	},
	dino = {
		{ make = Dino.impact, strike = 0.56, heart = asteroid, size = 33, rides = true },
		{ make = Dino.egg, strike = 0.68, heart = still(0, 4, 0), size = 27 },
	},
}
-- By the creature whose body the result has; all others are spread by their name.
local CHOSEN: { [string]: number } = {
	comet_lion = 3,
	fire_phoenix = 1,
	volcano_dragon = 2,
	magma_titan = 2,
	lava_hydra = 3,
	inferno_demon = 2,
	ember_leviathan = 3,
	sun_devourer = 1,
	ember_cerberus = 1,
	volcano_turtle = 2,
	tesla_colossus = 1,
	storm_mammoth = 1,
	volt_griffin = 2,
	storm_dragon = 2,
	storm_kraken = 2,
	volt_wyvern = 1,
	thunder_reaper = 1,
	omega_guard = 2,
	galaxy_serpent = 2,
	storm_god = 1,
	giant_mammoth = 1,
	ice_dragon = 3,
	glacier_kraken = 2,
	ice_king = 3,
	aurora_leviathan = 2,
	anubis_guard = 1,
	horus_falcon = 2,
	storm_djinn = 1,
	pharaoh_titan = 3,
	sun_god_ra = 2,
	pumpkin_imp = 1,
	pumpkin_rider = 1,
	mothman = 1,
	werewolf = 1,
	bogeyman = 2,
	el_silbon = 2, -- the whistler himself
	krampus = 2,
	teke_teke = 1,
	skinwalker = 1,
	tall_stranger = 2,
	nachtmahr = 1,
	jungle_god = 1,
	abyss_lord = 1,
	zeus = 2, -- he throws the golden bolt
	high_king = 1,
	pangaea_titan = 2,
}

local Catalog = {}

Catalog.MAX_RANK = #Timing.HOME
Catalog.CITY_RANK = 5 -- from here on the creature wrecks a city

local function bodyOf(def: Types.CreatureDef): string
	return Hybrids.parse(def.id) or def.id
end

local function number(text: string): number
	local sum = 7
	for i = 1, #text do
		sum = (sum * 31 + text:byte(i)) % 100003
	end
	return sum
end

-- hype: how rare the extra mutation is, see Config.TRAITS. Gold is one rank more, Diamond and
-- Rainbow are two.
function Catalog.rank(def: Types.CreatureDef, trait: Types.Trait?): number
	local rank = def.tier
	local planet = Planets.find(def.planet)
	if planet and def.tier >= planet.bestTier then
		rank = math.max(rank, BEST_OF_PLANET)
	end
	local hype = if trait then trait.hype else 1
	rank += if hype >= 50 then 2 elseif hype >= 25 then 1 else 0
	return math.clamp(rank, 1, Catalog.MAX_RANK)
end

-- The story of its home world.
function Catalog.scene(def: Types.CreatureDef): Scene
	local body = bodyOf(def)
	local list = STORIES[def.planet] or STORIES.electro
	return list[CHOSEN[body] or number(body) % #list + 1]
end

return Catalog
