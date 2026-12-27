--!strict
-- Every creature in the game: gameplay values plus colours; the shapes are in LavaBodies and ElectroBodies.
-- Tiers: 1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Legendary, 6 Mythical, 7 Secret, 8 Ultra.

local Config = require(script.Parent.Config)
local ElectroBodies = require(script.Parent.ElectroBodies)
local Hybrids = require(script.Parent.Hybrids)
local LavaBodies = require(script.Parent.LavaBodies)
local Types = require(script.Parent.Types)

type CreatureDef = Types.CreatureDef

local Creatures = {}

Creatures.RARITY_NAMES = table.freeze({
	"Common",
	"Uncommon",
	"Rare",
	"Epic",
	"Legendary",
	"Mythical",
	"Secret",
	"Ultra",
})

Creatures.RARITY_COLORS = table.freeze({
	Color3.fromRGB(200, 205, 215),
	Color3.fromRGB(95, 220, 110),
	Color3.fromRGB(70, 150, 255),
	Color3.fromRGB(185, 90, 255),
	Color3.fromRGB(255, 185, 45),
	Color3.fromRGB(255, 70, 90),
	Color3.fromRGB(120, 255, 240),
	Color3.fromRGB(255, 75, 225),
})

local Material = Enum.Material

-- Auras are only for the looks.
local LIST: { CreatureDef } = {
	{
		id = "spark_hedgehog",
		name = "Funkenigel",
		planet = "magma",
		tier = 1,
		spawnWeight = 50,
		income = 2,
		stunSeconds = 8,
		chaseSpeed = 20,
		minDistance = 55,
		maxDistance = 200,
		size = Vector3.new(4.5, 4, 5),
		motion = "Walk",
		main = Color3.fromRGB(98, 62, 50),
		accent = Color3.fromRGB(255, 130, 30),
		material = Material.SmoothPlastic,
		body = LavaBodies.spark_hedgehog,
		aura = { light = 0, embers = 2, flames = 0 },
	},
	{
		id = "volcano_turtle",
		name = "Vulkanschildkröte",
		planet = "magma",
		tier = 2,
		spawnWeight = 27,
		income = 6,
		stunSeconds = 6,
		chaseSpeed = 24,
		minDistance = 100,
		maxDistance = 260,
		size = Vector3.new(7, 6, 8),
		motion = "Stomp",
		main = Color3.fromRGB(112, 142, 72),
		accent = Color3.fromRGB(255, 130, 30),
		material = Material.SmoothPlastic,
		body = LavaBodies.volcano_turtle,
		aura = { light = 0, embers = 4, flames = 0, smoke = { Vector3.new(0, 3.2, 1.1) } },
	},
	{
		id = "ember_scorpion",
		name = "Glutskorpion",
		planet = "magma",
		tier = 3,
		spawnWeight = 14,
		income = 20,
		stunSeconds = 5.5,
		chaseSpeed = 28,
		minDistance = 165,
		maxDistance = 320,
		size = Vector3.new(7, 4, 8),
		motion = "Walk",
		main = Color3.fromRGB(190, 32, 36),
		accent = Color3.fromRGB(255, 115, 30),
		material = Material.SmoothPlastic,
		gloss = 0.05,
		body = LavaBodies.ember_scorpion,
		aura = {
			light = 12,
			embers = 8,
			flames = 0,
			drips = {
				Vector3.new(0, 2.6, -1),
				Vector3.new(-2.6, -1, -3.8),
				Vector3.new(2.6, -1, -3.8),
			},
		},
	},
	{
		id = "inferno_shark",
		name = "Infernohai",
		planet = "magma",
		tier = 4,
		spawnWeight = 7,
		income = 75,
		stunSeconds = 4.5,
		chaseSpeed = 27,
		minDistance = 230,
		maxDistance = 335,
		size = Vector3.new(6, 6, 11),
		motion = "Float",
		main = Color3.fromRGB(58, 84, 128),
		accent = Color3.fromRGB(255, 125, 40),
		material = Material.SmoothPlastic,
		body = LavaBodies.inferno_shark,
		aura = {
			light = 16,
			embers = 12,
			flames = 8,
			drips = {
				Vector3.new(-4.4, -1.4, -1.6),
				Vector3.new(4.4, -1.4, -1.6),
				Vector3.new(0, 4.6, 0.8),
			},
		},
	},
	{
		id = "comet_lion",
		name = "Kometenlöwe",
		planet = "magma",
		tier = 5,
		spawnWeight = 2,
		income = 300,
		stunSeconds = 4.2,
		chaseSpeed = 30,
		minDistance = 275,
		maxDistance = 345,
		size = Vector3.new(7, 8, 9),
		motion = "Walk",
		main = Color3.fromRGB(255, 185, 45),
		accent = Color3.fromRGB(255, 75, 40),
		material = Material.SmoothPlastic,
		body = LavaBodies.comet_lion,
		aura = { light = 20, embers = 22, flames = 14 },
	},
	{
		id = "volcano_dragon",
		name = "Vulkandrache",
		planet = "magma",
		tier = 6,
		spawnWeight = 0.7,
		income = 1000,
		stunSeconds = 4,
		chaseSpeed = 31,
		minDistance = 300,
		maxDistance = 352,
		size = Vector3.new(9, 9, 12),
		motion = "Stomp",
		main = Color3.fromRGB(62, 58, 68),
		accent = Color3.fromRGB(255, 130, 30),
		material = Material.SmoothPlastic,
		body = LavaBodies.volcano_dragon,
		aura = {
			light = 26,
			embers = 34,
			flames = 22,
			smoke = { Vector3.new(0, 2.6, 1) },
			drips = {
				Vector3.new(-7, 4, 0.5),
				Vector3.new(7, 4, 0.5),
				Vector3.new(0, 0, -4.6),
			},
			breath = Vector3.new(0, 2, -7.6),
			roars = true,
		},
	},
	{
		-- Only obtainable through a secret recipe; never spawns, never listed in the index.
		id = "ember_cerberus",
		name = "Glutzerberus",
		planet = "magma",
		tier = 7,
		spawnWeight = 0,
		income = 500,
		stunSeconds = 2,
		chaseSpeed = 32,
		minDistance = 290,
		maxDistance = 350,
		size = Vector3.new(8, 7, 9),
		motion = "Stomp",
		main = Color3.fromRGB(58, 58, 66),
		accent = Color3.fromRGB(60, 235, 230),
		material = Material.SmoothPlastic,
		body = LavaBodies.ember_cerberus,
		aura = { light = 18, embers = 14, flames = 8 },
	},
	-- The electric planet costs a better rocket, so rare creatures are more common there.
	{
		id = "spark_mouse",
		name = "Funkenmaus",
		planet = "electro",
		tier = 1,
		spawnWeight = 30,
		income = 2,
		stunSeconds = 8,
		chaseSpeed = 21,
		minDistance = 55,
		maxDistance = 200,
		size = Vector3.new(4, 3.2, 6),
		motion = "Walk",
		main = Color3.fromRGB(255, 216, 45),
		accent = Color3.fromRGB(60, 95, 225),
		material = Material.SmoothPlastic,
		body = ElectroBodies.spark_mouse,
		aura = { light = 0, embers = 2, flames = 0 },
	},
	{
		id = "shock_eel",
		name = "Zitteraal",
		planet = "electro",
		tier = 2,
		spawnWeight = 28,
		income = 6,
		stunSeconds = 6,
		chaseSpeed = 24,
		minDistance = 100,
		maxDistance = 260,
		size = Vector3.new(4, 3.5, 9),
		motion = "Float",
		main = Color3.fromRGB(132, 62, 222),
		accent = Color3.fromRGB(70, 230, 240),
		material = Material.SmoothPlastic,
		gloss = 0.15,
		body = ElectroBodies.shock_eel,
		aura = { light = 8, embers = 4, flames = 0 },
	},
	{
		id = "thunder_ram",
		name = "Donnerwidder",
		planet = "electro",
		tier = 3,
		spawnWeight = 24,
		income = 20,
		stunSeconds = 5.5,
		chaseSpeed = 28,
		minDistance = 165,
		maxDistance = 320,
		size = Vector3.new(5, 5.5, 8),
		motion = "Walk",
		main = Color3.fromRGB(40, 62, 130),
		accent = Color3.fromRGB(255, 216, 45),
		material = Material.SmoothPlastic,
		body = ElectroBodies.thunder_ram,
		aura = { light = 12, embers = 8, flames = 0 },
	},
	{
		id = "tesla_colossus",
		name = "Teslakoloss",
		planet = "electro",
		tier = 4,
		spawnWeight = 13,
		income = 75,
		stunSeconds = 4.5,
		chaseSpeed = 27,
		minDistance = 230,
		maxDistance = 340,
		size = Vector3.new(8, 10, 6),
		motion = "Stomp",
		main = Color3.fromRGB(255, 132, 36),
		accent = Color3.fromRGB(70, 195, 255),
		material = Material.SmoothPlastic,
		gloss = 0.1,
		body = ElectroBodies.tesla_colossus,
		aura = { light = 16, embers = 12, flames = 0 },
	},
	{
		id = "storm_dragon",
		name = "Gewitterdrache",
		planet = "electro",
		tier = 5,
		spawnWeight = 5,
		income = 300,
		stunSeconds = 4.2,
		chaseSpeed = 30,
		minDistance = 290,
		maxDistance = 350,
		size = Vector3.new(10, 6, 10),
		motion = "Float",
		main = Color3.fromRGB(104, 44, 195),
		accent = Color3.fromRGB(140, 225, 255),
		material = Material.SmoothPlastic,
		gloss = 0.1,
		body = ElectroBodies.storm_dragon,
		aura = { light = 20, embers = 22, flames = 0 },
	},
}

Creatures.LIST = LIST -- without the mixed ones

local byId: { [string]: CreatureDef } = {}
for _, def in LIST do
	byId[def.id] = def
end

-- Income of a mutated creature by its tier.
local TIER_INCOME = { 2, 6, 20, 75, 300, 1000, 500, 2500 }

-- Mixed creatures are put together when somebody asks for them the first time.
function Creatures.find(id: string): CreatureDef?
	local known = byId[id]
	if known then
		return known
	end
	local bodyId, otherId, tier, parts = Hybrids.parse(id)
	if not bodyId or not otherId or not tier or not parts or not TIER_INCOME[tier] then
		return nil
	end
	if not Hybrids.canMix(bodyId) or not Hybrids.canMix(otherId) then
		return nil
	end
	local def = Hybrids.build(byId[bodyId], byId[otherId], tier, TIER_INCOME[tier], parts)
	if def.strongBody then
		def.income *= Config.MUTATION_BODY_BONUS
	end
	byId[id] = def
	return def
end

function Creatures.get(id: string): CreatureDef
	local def = Creatures.find(id)
	if not def then
		error(`Unknown creature id: {id}`)
	end
	return def
end

return Creatures
