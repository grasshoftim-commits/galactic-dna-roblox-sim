--!strict
-- Every creature in the game. The rarity decides how big, fast, valuable and far away it is; the
-- shapes are in the modules called ...Bodies, their bricks in Bricks. From the ice planet on they have
-- no smooth meshes, only bricks. The later planets keep their lists in Species.
-- Several creatures share a rarity: the later one in the list is the better one.

local Config = require(script.Parent.Config)
local DesertBodies = require(script.Parent.DesertBodies)
local ElectroBodies = require(script.Parent.ElectroBodies)
local Hybrids = require(script.Parent.Hybrids)
local IceBodies = require(script.Parent.IceBodies)
local LavaBodies = require(script.Parent.LavaBodies)
local Planets = require(script.Parent.Planets)
local Types = require(script.Parent.Types)
local WildBodies = require(script.Parent.WildBodies)
local JungleBodies = require(script.Parent.JungleBodies)
local HorrorBodies = require(script.Parent.HorrorBodies)
local OlympusBodies = require(script.Parent.OlympusBodies)
local MedievalBodies = require(script.Parent.MedievalBodies)
local ShadowBodies = require(script.Parent.ShadowBodies)
local DinoBodies = require(script.Parent.DinoBodies)

type CreatureDef = Types.CreatureDef

type Rarity = {
	name: string,
	color: Color3,
	weight: number, -- share of all wild creatures
	length: number, -- longest side in studs
	stunSeconds: number,
	chaseSpeed: number,
	near: number, -- where they live: shares of the way from the rockets to the far end
	far: number,
}

type Species = Types.Species
type Sculpted = { body: { Types.BodyPart }, size: Vector3 }

local Kinds = script.Parent.Species
local Creatures = {}

-- The best rarity of a later planet: `step` 1 is the first of them.
local function signature(name: string, color: Color3, step: number): Rarity
	return {
		name = name,
		color = color,
		weight = 0.002,
		length = 78 + step * 2,
		stunSeconds = 3.7,
		chaseSpeed = 94,
		near = 0.82,
		far = 0.985,
	}
end

local RARITIES: { Rarity } = {
	{
		name = "Common",
		color = Color3.fromRGB(200, 205, 215),
		weight = 30,
		length = 6,
		stunSeconds = 8,
		chaseSpeed = 20,
		near = 0.12,
		far = 0.55,
	},
	{
		name = "Uncommon",
		color = Color3.fromRGB(95, 220, 110),
		weight = 24,
		length = 8,
		stunSeconds = 6.5,
		chaseSpeed = 25,
		near = 0.2,
		far = 0.66,
	},
	{
		name = "Rare",
		color = Color3.fromRGB(70, 150, 255),
		weight = 16,
		length = 10.5,
		stunSeconds = 6,
		chaseSpeed = 32,
		near = 0.3,
		far = 0.78,
	},
	{
		name = "Epic",
		color = Color3.fromRGB(185, 90, 255),
		weight = 9,
		length = 14,
		stunSeconds = 5.5,
		chaseSpeed = 40,
		near = 0.42,
		far = 0.88,
	},
	{
		name = "Legendary",
		color = Color3.fromRGB(255, 200, 45),
		weight = 3,
		length = 19,
		stunSeconds = 5,
		chaseSpeed = 49,
		near = 0.53,
		far = 0.93,
	},
	{
		name = "Mythical",
		color = Color3.fromRGB(255, 60, 80),
		weight = 0.4,
		length = 26,
		stunSeconds = 4.6,
		chaseSpeed = 58,
		near = 0.62,
		far = 0.95,
	},
	{
		name = "Divine",
		color = Color3.fromRGB(120, 235, 255),
		weight = 0.08,
		length = 36,
		stunSeconds = 4.3,
		chaseSpeed = 68,
		near = 0.7,
		far = 0.96,
	},
	{
		name = "Cosmic",
		color = Color3.fromRGB(150, 85, 255),
		weight = 0.02,
		length = 52,
		stunSeconds = 4,
		chaseSpeed = 78,
		near = 0.76,
		far = 0.97,
	},
	{
		name = "Eternal",
		color = Color3.fromRGB(255, 255, 235),
		weight = 0.005,
		length = 70,
		stunSeconds = 3.8,
		chaseSpeed = 88,
		near = 0.8,
		far = 0.98,
	},
	-- One of its own for each of the later planets; nobody else there or elsewhere has it.
	signature("Primal", Color3.fromRGB(175, 255, 45), 1),
	signature("Nightmare", Color3.fromRGB(255, 95, 20), 2),
	signature("Godlike", Color3.fromRGB(255, 226, 130), 3),
	signature("Royal", Color3.fromRGB(225, 35, 105), 4),
	signature("Abyssal", Color3.fromRGB(20, 215, 185), 5),
	signature("Primordial", Color3.fromRGB(235, 155, 70), 6),
	{
		-- Only from secret recipes; never spawns.
		name = "Secret",
		color = Color3.fromRGB(90, 255, 190),
		weight = 0,
		length = 18,
		stunSeconds = 4,
		chaseSpeed = 60,
		near = 0.7,
		far = 0.9,
	},
	{
		-- Only mutants; the income depends on the better parent, see ULTRA_FACTOR.
		name = "Ultra",
		color = Color3.fromRGB(255, 75, 225),
		weight = 0,
		length = 22,
		stunSeconds = 4,
		chaseSpeed = 60,
		near = 0.7,
		far = 0.9,
	},
}

local ULTRA_FACTOR, ULTRA_LEAST = 12, 300 -- times the income of the better parent
local GRADE_STEP = 0.18 -- between two creatures of the same rarity
-- Creatures of farther planets are faster.
local PLANET_SPEED: { [string]: { base: number, factor: number } } = {
	magma = { base = 0, factor = 1.1 },
	electro = { base = 32, factor = 0.82 },
	ice = { base = 44, factor = 0.66 },
	desert = { base = 52, factor = 0.58 },
	jungle = { base = 56, factor = 0.54 },
	horror = { base = 60, factor = 0.5 },
	olympus = { base = 63, factor = 0.47 },
	medieval = { base = 66, factor = 0.44 },
	shadow = { base = 69, factor = 0.41 },
	dino = { base = 72, factor = 0.38 },
}
-- And they wake up sooner.
local PLANET_STUN: { [string]: number } = {
	magma = 1,
	electro = 0.75,
	ice = 0.64,
	desert = 0.56,
	jungle = 0.5,
	horror = 0.46,
	olympus = 0.42,
	medieval = 0.39,
	shadow = 0.36,
	dino = 0.33,
}
-- The later planets all have the same steps up to Eternal; `epic` is what the fourth rarity earns.
local function later(epic: number): { number }
	local steps = { 0.04, 0.1, 0.28, 1, 6, 40, 200, 900, 3500 }
	for tier, step in steps do
		steps[tier] = step * epic
	end
	return steps
end

-- Money per second of an average creature, for every rarity. The best rarity of a planet earns about
-- as much as an Epic of the next one, so that a lucky find stays worth something there.
local PLANET_INCOME: { [string]: { number } } = {
	magma = { 2, 6, 16, 50, 250, 1500, 9000, 50000, 280000 },
	electro = { 60, 150, 400, 1500, 10000, 90000, 900000, 6e6, 4e7 },
	ice = { 3.5e4, 9e4, 2.5e5, 9e5, 6e6, 5e7, 5e8, 6e9, 5e10 },
	desert = { 2.5e8, 6e8, 1.7e9, 6e9, 4e10, 3.5e11, 3.5e12, 4e13, 5e14 },
	jungle = later(5e14),
	horror = later(5e18),
	olympus = later(5e22),
	medieval = later(5e26),
	shadow = later(5e30),
	dino = later(5e34),
}
local SECRET_INCOME: { [string]: number } =
	{ magma = 5000, electro = 3e5, ice = 3e8, desert = 3e12 }
local SIGNATURE_FACTOR = 10000 -- times the Epic: the best one of a later planet
local SIGNATURE_GROWTH = 1.25 -- for mutants with the signature rarity of another planet

local function incomeOf(planet: Planets.Planet, tier: number): number
	local steps = PLANET_INCOME[planet.id]
	if steps[tier] then
		return steps[tier]
	elseif tier == Hybrids.SECRET_TIER then
		return SECRET_INCOME[planet.id] or steps[4] * 230
	elseif planet.bestTier > Hybrids.COMMON_TIERS then
		return steps[4] * SIGNATURE_FACTOR * SIGNATURE_GROWTH ^ (tier - planet.bestTier)
	end
	return steps[#steps] * SIGNATURE_GROWTH ^ (tier - #steps)
end

-- Every farther planet has a larger share of the rare ones: factor for every tier.
local PLANET_RARE: { [string]: number } = {
	magma = 1,
	electro = 1.22,
	ice = 1.35,
	desert = 1.5,
	jungle = 1.55,
	horror = 1.6,
	olympus = 1.65,
	medieval = 1.7,
	shadow = 1.75,
	dino = 1.8,
}
-- In the enclosure there is less room. Mutants are up to eight times as large as this.
local PEN_LENGTH, PEN_LENGTH_STEP = 3, 0.15
local PEN_ROOM = 40 -- studs that the largest one may take up there with its wings and tail

local rgb = Color3.fromRGB
local V = Vector3.new

local SPECIES: { [string]: { Species } } = {
	magma = {
		{
			id = "spark_hedgehog",
			name = "Funkenigel",
			tier = 1,
			motion = "Walk",
			main = rgb(112, 66, 44),
			accent = rgb(255, 90, 30),
		},
		{
			id = "ash_rat",
			name = "Ascheratte",
			tier = 1,
			motion = "Walk",
			main = rgb(95, 85, 80),
			accent = rgb(255, 90, 50),
		},
		{
			id = "cinder_bat",
			name = "Glutfledermaus",
			tier = 1,
			motion = "Float",
			main = rgb(120, 30, 25),
			accent = rgb(255, 130, 40),
		},
		{
			id = "lava_toad",
			name = "Lavakröte",
			tier = 2,
			motion = "Hop",
			main = rgb(90, 60, 45),
			accent = rgb(255, 130, 30),
		},
		{
			id = "volcano_turtle",
			name = "Vulkanschildkröte",
			tier = 2,
			motion = "Stomp",
			main = rgb(70, 190, 50),
			accent = rgb(255, 130, 30),
			aura = { light = 0, embers = 6, flames = 0, smoke = { V(0, 4.2, 1.1) } },
		},
		{
			id = "magma_crab",
			name = "Magmakrabbe",
			tier = 2,
			motion = "Walk",
			main = rgb(150, 35, 30),
			accent = rgb(255, 120, 30),
		},
		{
			id = "smoke_vulture",
			name = "Rauchgeier",
			tier = 3,
			motion = "Float",
			main = rgb(80, 78, 84),
			accent = rgb(255, 110, 40),
		},
		{
			id = "ember_scorpion",
			name = "Glutskorpion",
			tier = 3,
			motion = "Walk",
			main = rgb(190, 32, 36),
			accent = rgb(255, 115, 30),
		},
		{
			id = "coal_wolf",
			name = "Kohlenwolf",
			tier = 3,
			motion = "Walk",
			main = rgb(45, 44, 50),
			accent = rgb(255, 85, 30),
		},
		{
			id = "slag_golem",
			name = "Schlackengolem",
			tier = 4,
			motion = "Stomp",
			main = rgb(70, 66, 70),
			accent = rgb(255, 130, 40),
		},
		{
			id = "obsidian_spider",
			name = "Obsidianspinne",
			tier = 4,
			motion = "Walk",
			main = rgb(35, 30, 45),
			accent = rgb(255, 80, 40),
		},
		{
			id = "ember_cobra",
			name = "Glutkobra",
			tier = 4,
			motion = "Walk",
			main = rgb(130, 25, 25),
			accent = rgb(255, 150, 40),
		},
		{
			id = "inferno_shark",
			name = "Infernohai",
			tier = 4,
			motion = "Float",
			main = rgb(42, 50, 92),
			accent = rgb(255, 140, 40),
		},
		{
			id = "magma_bull",
			name = "Magmastier",
			tier = 4,
			motion = "Walk",
			main = rgb(50, 42, 44),
			accent = rgb(255, 90, 25),
		},
		{
			id = "comet_lion",
			name = "Kometenlöwe",
			tier = 5,
			motion = "Walk",
			main = rgb(255, 175, 40),
			accent = rgb(255, 60, 35),
		},
		{
			id = "lava_mantis",
			name = "Lavamantis",
			tier = 5,
			motion = "Walk",
			main = rgb(60, 20, 26),
			accent = rgb(255, 110, 30),
		},
		{
			id = "hell_horse",
			name = "Höllenross",
			tier = 5,
			motion = "Walk",
			main = rgb(34, 32, 40),
			accent = rgb(255, 140, 30),
		},
		{
			id = "fire_phoenix",
			name = "Feuerphönix",
			tier = 5,
			motion = "Float",
			main = rgb(225, 60, 25),
			accent = rgb(255, 200, 50),
		},
		{
			id = "volcano_dragon",
			name = "Vulkandrache",
			tier = 6,
			motion = "Stomp",
			main = rgb(48, 46, 56),
			accent = rgb(255, 130, 30),
			aura = {
				light = 26,
				embers = 34,
				flames = 22,
				smoke = { V(0, 2.6, 1) },
				drips = { V(-7, 4, 0.5), V(7, 4, 0.5), V(0, 0, -4.6) },
				breath = V(0, 2, -7.6),
				roars = true,
			},
		},
		{
			id = "magma_titan",
			name = "Magmatitan",
			tier = 6,
			motion = "Stomp",
			main = rgb(45, 40, 48),
			accent = rgb(255, 120, 30),
		},
		{
			id = "lava_hydra",
			name = "Lavahydra",
			tier = 6,
			motion = "Stomp",
			main = rgb(150, 30, 22),
			accent = rgb(255, 180, 50),
		},
		{
			id = "inferno_demon",
			name = "Infernodämon",
			tier = 7,
			motion = "Stomp",
			main = rgb(40, 34, 38),
			accent = rgb(255, 80, 45),
		},
		{
			id = "ember_leviathan",
			name = "Glutleviathan",
			tier = 7,
			motion = "Float",
			main = rgb(130, 28, 24),
			accent = rgb(255, 140, 40),
		},
		{
			id = "sun_devourer",
			name = "Sonnenfresser",
			tier = 8,
			motion = "Stomp",
			main = rgb(225, 160, 50),
			accent = rgb(255, 235, 140),
		},
		{
			id = "ember_cerberus",
			name = "Glutzerberus",
			tier = Hybrids.SECRET_TIER,
			motion = "Stomp",
			main = rgb(40, 42, 50),
			accent = rgb(60, 225, 240),
			secret = true,
		},
	},
	electro = {
		{
			id = "spark_mouse",
			name = "Funkenmaus",
			tier = 1,
			motion = "Walk",
			main = rgb(35, 165, 215),
			accent = rgb(255, 140, 40),
		},
		{
			id = "volt_beetle",
			name = "Voltkäfer",
			tier = 1,
			motion = "Walk",
			main = rgb(30, 50, 120),
			accent = rgb(255, 220, 60),
		},
		{
			id = "shock_eel",
			name = "Zitteraal",
			tier = 2,
			motion = "Float",
			main = rgb(132, 62, 222),
			accent = rgb(70, 230, 240),
		},
		{
			id = "spark_gecko",
			name = "Funkengecko",
			tier = 2,
			motion = "Walk",
			main = rgb(30, 150, 145),
			accent = rgb(255, 225, 60),
		},
		{
			id = "plasma_jelly",
			name = "Plasmaqualle",
			tier = 2,
			motion = "Float",
			main = rgb(140, 70, 220),
			accent = rgb(90, 235, 255),
		},
		{
			id = "chrome_fox",
			name = "Chromfuchs",
			tier = 3,
			motion = "Walk",
			main = rgb(170, 178, 190),
			accent = rgb(255, 140, 40),
		},
		{
			id = "storm_raven",
			name = "Sturmrabe",
			tier = 3,
			motion = "Float",
			main = rgb(32, 38, 70),
			accent = rgb(90, 220, 255),
		},
		{
			id = "thunder_ram",
			name = "Donnerwidder",
			tier = 3,
			motion = "Walk",
			main = rgb(40, 62, 130),
			accent = rgb(255, 216, 45),
		},
		{
			id = "neon_viper",
			name = "Neonviper",
			tier = 4,
			motion = "Walk",
			main = rgb(25, 85, 55),
			accent = rgb(90, 255, 110),
		},
		{
			id = "thunder_panther",
			name = "Donnerpanther",
			tier = 4,
			motion = "Walk",
			main = rgb(30, 26, 46),
			accent = rgb(165, 110, 255),
		},
		{
			id = "tesla_spider",
			name = "Teslaspinne",
			tier = 4,
			motion = "Walk",
			main = rgb(60, 66, 82),
			accent = rgb(80, 200, 255),
		},
		{
			id = "cyber_rhino",
			name = "Cyber-Nashorn",
			tier = 4,
			motion = "Stomp",
			main = rgb(110, 118, 130),
			accent = rgb(255, 220, 60),
		},
		{
			id = "tesla_colossus",
			name = "Teslakoloss",
			tier = 4,
			motion = "Stomp",
			main = rgb(255, 132, 36),
			accent = rgb(70, 195, 255),
		},
		{
			id = "robo_rex",
			name = "Robo-Rex",
			tier = 5,
			motion = "Stomp",
			main = rgb(40, 85, 200),
			accent = rgb(255, 215, 60),
		},
		{
			id = "storm_mammoth",
			name = "Blitzmammut",
			tier = 5,
			motion = "Stomp",
			main = rgb(45, 60, 110),
			accent = rgb(110, 235, 255),
		},
		{
			id = "volt_griffin",
			name = "Voltgreif",
			tier = 5,
			motion = "Float",
			main = rgb(225, 175, 70),
			accent = rgb(90, 220, 255),
		},
		{
			id = "storm_dragon",
			name = "Gewitterdrache",
			tier = 5,
			motion = "Float",
			main = rgb(90, 45, 200),
			accent = rgb(100, 225, 255),
		},
		{
			id = "storm_kraken",
			name = "Sturmkraken",
			tier = 6,
			motion = "Float",
			main = rgb(80, 50, 170),
			accent = rgb(100, 220, 255),
		},
		{
			id = "mecha_gorilla",
			name = "Mecha-Gorilla",
			tier = 6,
			motion = "Stomp",
			main = rgb(40, 44, 50),
			accent = rgb(110, 255, 110),
		},
		{
			id = "volt_wyvern",
			name = "Voltwyvern",
			tier = 6,
			motion = "Float",
			main = rgb(28, 40, 95),
			accent = rgb(255, 220, 60),
		},
		{
			id = "thunder_reaper",
			name = "Gewitterschnitter",
			tier = 7,
			motion = "Float",
			main = rgb(55, 35, 90),
			accent = rgb(90, 235, 255),
		},
		{
			id = "omega_guard",
			name = "Omega-Wächter",
			tier = 7,
			motion = "Stomp",
			main = rgb(225, 230, 240),
			accent = rgb(80, 230, 255),
		},
		{
			id = "galaxy_serpent",
			name = "Galaxieschlange",
			tier = 8,
			motion = "Float",
			main = rgb(70, 35, 130),
			accent = rgb(255, 120, 220),
		},
		{
			id = "storm_god",
			name = "Sturmgott",
			tier = 9,
			motion = "Stomp",
			main = rgb(80, 60, 190),
			accent = rgb(255, 215, 80),
		},
	},
	ice = {
		{
			id = "snow_hare",
			name = "Schneehase",
			tier = 1,
			motion = "Hop",
			main = rgb(225, 235, 245),
			accent = rgb(110, 215, 255),
		},
		{
			id = "ice_penguin",
			name = "Eispinguin",
			tier = 1,
			motion = "Walk",
			main = rgb(28, 40, 78),
			accent = rgb(255, 170, 40),
		},
		{
			id = "polar_fox",
			name = "Polarfuchs",
			tier = 2,
			motion = "Walk",
			main = rgb(205, 222, 238),
			accent = rgb(110, 215, 255),
		},
		{
			id = "ice_seal",
			name = "Eisrobbe",
			tier = 2,
			motion = "Walk",
			main = rgb(125, 155, 190),
			accent = rgb(110, 215, 255),
		},
		{
			id = "snow_owl",
			name = "Schneeeule",
			tier = 3,
			motion = "Float",
			main = rgb(215, 225, 238),
			accent = rgb(255, 140, 40),
		},
		{
			id = "frost_wolf",
			name = "Frostwolf",
			tier = 3,
			motion = "Walk",
			main = rgb(48, 82, 135),
			accent = rgb(120, 220, 255),
		},
		{
			id = "saber_tiger",
			name = "Säbelzahntiger",
			tier = 4,
			motion = "Walk",
			main = rgb(200, 135, 65),
			accent = rgb(120, 220, 255),
		},
		{
			id = "polar_bear",
			name = "Eisbär",
			tier = 4,
			motion = "Stomp",
			main = rgb(215, 225, 238),
			accent = rgb(90, 200, 255),
		},
		{
			id = "woolly_rhino",
			name = "Wollnashorn",
			tier = 4,
			motion = "Stomp",
			main = rgb(110, 65, 38),
			accent = rgb(110, 215, 255),
		},
		{
			id = "yeti",
			name = "Yeti",
			tier = 4,
			motion = "Stomp",
			main = rgb(205, 218, 235),
			accent = rgb(80, 125, 205),
		},
		{
			id = "giant_mammoth",
			name = "Riesenmammut",
			tier = 5,
			motion = "Stomp",
			main = rgb(90, 48, 30),
			accent = rgb(120, 220, 255),
		},
		{
			id = "crystal_stag",
			name = "Kristallhirsch",
			tier = 5,
			motion = "Walk",
			main = rgb(95, 125, 205),
			accent = rgb(120, 225, 255),
		},
		{
			id = "ice_dragon",
			name = "Eisdrache",
			tier = 6,
			motion = "Float",
			main = rgb(40, 95, 175),
			accent = rgb(130, 225, 255),
		},
		{
			id = "glacier_kraken",
			name = "Gletscherkrake",
			tier = 6,
			motion = "Float",
			main = rgb(52, 58, 150),
			accent = rgb(130, 225, 255),
		},
		{
			id = "ice_king",
			name = "Eiskönig",
			tier = 7,
			motion = "Stomp",
			main = rgb(42, 68, 160),
			accent = rgb(130, 225, 255),
		},
		{
			id = "aurora_leviathan",
			name = "Polarlicht-Leviathan",
			tier = 8,
			motion = "Float",
			main = rgb(24, 32, 82),
			accent = rgb(70, 255, 160),
		},
	},
	desert = {
		{
			id = "scarab",
			name = "Skarabäus",
			tier = 1,
			motion = "Walk",
			main = rgb(32, 72, 165),
			accent = rgb(70, 235, 215),
		},
		{
			id = "jerboa",
			name = "Wüstenspringmaus",
			tier = 1,
			motion = "Hop",
			main = rgb(195, 150, 95),
			accent = rgb(245, 180, 50),
		},
		{
			id = "sand_cobra",
			name = "Sandkobra",
			tier = 2,
			motion = "Walk",
			main = rgb(195, 150, 95),
			accent = rgb(70, 235, 215),
		},
		{
			id = "desert_camel",
			name = "Wüstenkamel",
			tier = 2,
			motion = "Walk",
			main = rgb(190, 145, 90),
			accent = rgb(215, 60, 45),
		},
		{
			id = "tomb_scorpion",
			name = "Grabskorpion",
			tier = 3,
			motion = "Walk",
			main = rgb(62, 50, 72),
			accent = rgb(70, 235, 215),
		},
		{
			id = "desert_jackal",
			name = "Wüstenschakal",
			tier = 3,
			motion = "Walk",
			main = rgb(38, 36, 48),
			accent = rgb(245, 180, 50),
		},
		{
			id = "mummy_warrior",
			name = "Mumienkrieger",
			tier = 4,
			motion = "Stomp",
			main = rgb(205, 195, 165),
			accent = rgb(70, 235, 215),
		},
		{
			id = "sand_worm",
			name = "Sandwurm",
			tier = 4,
			motion = "Walk",
			main = rgb(135, 90, 55),
			accent = rgb(225, 60, 60),
		},
		{
			id = "nile_crocodile",
			name = "Nilkrokodil",
			tier = 4,
			motion = "Walk",
			main = rgb(58, 110, 50),
			accent = rgb(70, 235, 215),
		},
		{
			id = "temple_lion",
			name = "Tempellöwe",
			tier = 4,
			motion = "Walk",
			main = rgb(225, 160, 50),
			accent = rgb(70, 235, 215),
		},
		{
			id = "sandstone_golem",
			name = "Sandsteingolem",
			tier = 5,
			motion = "Stomp",
			main = rgb(185, 135, 80),
			accent = rgb(70, 235, 215),
		},
		{
			id = "sphinx",
			name = "Sphinx",
			tier = 5,
			motion = "Walk",
			main = rgb(205, 155, 90),
			accent = rgb(40, 90, 200),
		},
		{
			id = "anubis_guard",
			name = "Anubiswächter",
			tier = 6,
			motion = "Stomp",
			main = rgb(32, 30, 42),
			accent = rgb(245, 180, 50),
		},
		{
			id = "horus_falcon",
			name = "Horusfalke",
			tier = 6,
			motion = "Float",
			main = rgb(225, 165, 45),
			accent = rgb(40, 90, 200),
		},
		{
			id = "storm_djinn",
			name = "Sturmdschinn",
			tier = 7,
			motion = "Float",
			main = rgb(45, 100, 205),
			accent = rgb(70, 235, 215),
		},
		{
			id = "pharaoh_titan",
			name = "Pharaotitan",
			tier = 8,
			motion = "Stomp",
			main = rgb(225, 160, 45),
			accent = rgb(35, 80, 185),
		},
		{
			id = "sun_god_ra",
			name = "Sonnengott Ra",
			tier = 9,
			motion = "Stomp",
			main = rgb(240, 215, 160),
			accent = rgb(255, 160, 35),
		},
	},
	jungle = require(Kinds.Jungle),
	horror = require(Kinds.Horror),
	olympus = require(Kinds.Olympus),
	medieval = require(Kinds.Medieval),
	shadow = require(Kinds.Shadow),
	dino = require(Kinds.Dino),
}

Creatures.RARITIES = RARITIES
Creatures.RARITY_NAMES = {} :: { string }
Creatures.RARITY_COLORS = {} :: { Color3 }
for tier, rarity in RARITIES do
	Creatures.RARITY_NAMES[tier] = rarity.name
	Creatures.RARITY_COLORS[tier] = rarity.color
end

-- Hitboxes of the older creatures: as large as the body without wings and tail.
local SIZES: { [string]: Vector3 } = {
	spark_hedgehog = V(4.5, 4, 5),
	volcano_turtle = V(7, 6, 8),
	ember_scorpion = V(7, 4, 8),
	inferno_shark = V(6, 6, 11),
	comet_lion = V(7, 8, 9),
	volcano_dragon = V(9, 9, 12),
	ember_cerberus = V(8, 7, 9),
	spark_mouse = V(4, 3.2, 6),
	shock_eel = V(4, 3.5, 9),
	thunder_ram = V(5, 5.5, 8),
	tesla_colossus = V(8, 10, 6),
	storm_dragon = V(10, 6, 10),
}

local function longest(size: Vector3): number
	return math.max(size.X, size.Y, size.Z)
end

-- The rarer, the more light, sparks and flames.
local function auraOf(rarity: number, planet: string): Types.Aura
	local tier = math.min(rarity, Hybrids.COMMON_TIERS + 1)
	return {
		light = if tier >= 3 then 6 + tier * 3 else 0,
		embers = tier * 4,
		flames = if planet == "magma" and tier >= 4 then (tier - 2) * 4 else 0,
		roars = false,
	}
end

-- Those that only exist as bricks.
local SCULPTED: { { [string]: Sculpted } } = {
	WildBodies,
	IceBodies,
	DesertBodies,
	JungleBodies,
	HorrorBodies,
	OlympusBodies,
	MedievalBodies,
	ShadowBodies,
	DinoBodies,
}

local function sculpted(id: string): Sculpted
	for _, bodies in SCULPTED do
		if bodies[id] then
			return bodies[id]
		end
	end
	error(`{id} has no body`)
end

local LIST: { CreatureDef } = {}
local byId: { [string]: CreatureDef } = {}
for _, planet in Planets.LIST do
	local pace = PLANET_SPEED[planet.id]
	local counts: { [number]: number } = {}
	for _, species in SPECIES[planet.id] do
		counts[species.tier] = (counts[species.tier] or 0) + 1
	end
	local seen: { [number]: number } = {}
	local depth = planet.landing.Z + planet.radius
	for _, species in SPECIES[planet.id] do
		local tier = species.tier
		local rarity = RARITIES[tier]
		local index = (seen[tier] or 0) + 1
		seen[tier] = index
		local grade = 1 + (index - (counts[tier] + 1) / 2) * GRADE_STEP
		local body = LavaBodies[species.id] or ElectroBodies[species.id]
		local size = SIZES[species.id]
		if not body then
			local wild = sculpted(species.id)
			body, size = wild.body, wild.size
		end
		local def: CreatureDef = {
			id = species.id,
			name = species.name,
			planet = planet.id,
			tier = tier,
			grade = grade,
			-- Those above the best rarity of their planet wait for farther planets.
			spawnWeight = if tier > planet.bestTier
				then 0
				else rarity.weight * PLANET_RARE[planet.id] ^ (math.min(
					tier,
					Hybrids.COMMON_TIERS
				) - 1) / counts[tier],
			income = incomeOf(planet, tier) * grade,
			stunSeconds = rarity.stunSeconds * PLANET_STUN[planet.id],
			chaseSpeed = (pace.base + rarity.chaseSpeed * pace.factor) * (1 + (grade - 1) * 0.2),
			minDistance = depth * rarity.near,
			maxDistance = depth * rarity.far,
			size = size,
			scale = rarity.length * (1 + (grade - 1) * 0.4) / longest(size),
			motion = species.motion,
			main = species.main,
			accent = species.accent,
			body = body,
			aura = species.aura or auraOf(tier, planet.id),
		}
		table.insert(LIST, def)
		byId[def.id] = def
	end
end

Creatures.LIST = LIST -- without the mixed ones

-- What a mutant of this rarity earns. Better species of the same rarity are better parents, too.
local function mixedIncome(a: CreatureDef, b: CreatureDef, tier: number): number
	if tier == Hybrids.ULTRA_TIER then
		return math.max(math.max(a.income, b.income) * ULTRA_FACTOR, ULTRA_LEAST)
	end
	-- Parents of two planets: between the incomes of both.
	local one, two = Planets.find(a.planet), Planets.find(b.planet)
	if not one or not two then
		return 0
	end
	return math.sqrt(incomeOf(one, tier) * incomeOf(two, tier)) * (a.grade + b.grade) / 2
end

-- Mixed creatures are put together when somebody asks for them the first time.
-- Like find, but a mutant is built anew and not kept. For looking at very many of them.
function Creatures.peek(id: string): CreatureDef?
	local known = byId[id]
	if known then
		return known
	end
	local bodyId, otherId, tier, parts = Hybrids.parse(id)
	if not bodyId or not otherId or not tier or not parts or not RARITIES[tier] then
		return nil
	end
	local base, other = byId[bodyId], byId[otherId]
	if not base or not other or not Hybrids.canMix(base) or not Hybrids.canMix(other) then
		return nil
	end
	local def = Hybrids.build(base, other, tier, mixedIncome(base, other, tier), parts)
	def.scale = RARITIES[tier].length / longest(base.size)
	if def.strongBody then
		def.income *= Config.MUTATION_BODY_BONUS
	end
	return def
end

function Creatures.find(id: string): CreatureDef?
	local def = Creatures.peek(id)
	if def then
		byId[id] = def
	end
	return def
end

function Creatures.get(id: string): CreatureDef
	local def = Creatures.find(id)
	if not def then
		error(`Unknown creature id: {id}`)
	end
	return def
end

-- Width of the square on the floor in which the creature can turn with everything it has, before it
-- is scaled.
local widths: { [string]: number } = {}
local function widthOf(def: CreatureDef): number
	local known = widths[def.id]
	if known then
		return known
	end
	local reach = math.max(def.size.X, def.size.Z) / 2
	for _, part in def.body do
		local size, offset, turn = part[2] :: Vector3, part[3] :: Vector3, part[5]
		local frame = if typeof(turn) == "CFrame"
			then turn
			else CFrame.Angles(0, 0, math.rad(turn or 0))
		local x, y, z = frame.XVector * size.X, frame.YVector * size.Y, frame.ZVector * size.Z
		reach = math.max(
			reach,
			math.abs(offset.X) + (math.abs(x.X) + math.abs(y.X) + math.abs(z.X)) / 2,
			math.abs(offset.Z) + (math.abs(x.Z) + math.abs(y.Z) + math.abs(z.Z)) / 2
		)
	end
	widths[def.id] = reach * 2
	return reach * 2
end

local MOST_GROWTH = 1
for _, size in Config.SIZES do
	MOST_GROWTH = math.max(MOST_GROWTH, size.scale)
end
do
	local trait = 1
	for _, entry in Config.TRAITS do
		trait = math.max(trait, entry.scale)
	end
	MOST_GROWTH *= trait
end

-- Scale of the normal size in the enclosure: rarer ones are still bigger, and the largest size of
-- everyone fits between the glass walls.
function Creatures.penScale(def: CreatureDef): number
	local rank = if def.tier > Hybrids.MAX_REGULAR_TIER then Hybrids.MAX_REGULAR_TIER else def.tier
	return math.min(
		def.scale,
		(PEN_LENGTH + PEN_LENGTH_STEP * rank) / longest(def.size),
		PEN_ROOM / MOST_GROWTH / widthOf(def)
	)
end

-- Room of a creature in the enclosure; `growth` is the scale of its size, see Config.SIZES.
function Creatures.penSize(def: CreatureDef, growth: number): Vector3
	local width = widthOf(def)
	return Vector3.new(width, def.size.Y, width) * Creatures.penScale(def) * growth
end

return Creatures
