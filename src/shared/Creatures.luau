--!strict
-- Every creature in the game: gameplay values plus colours; the shapes are in Bodies.
-- Tiers: 1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Legendary, 6 Mythic, 7 Secret, 8 Ultra.

local Bodies = require(script.Parent.Bodies)
local Config = require(script.Parent.Config)
local Hybrids = require(script.Parent.Hybrids)
local Types = require(script.Parent.Types)

type CreatureDef = Types.CreatureDef

local Creatures = {}

Creatures.RARITY_NAMES =
	table.freeze({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Ultra" })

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

-- The shapes are in Bodies.
local LIST: { CreatureDef } = {
	{
		id = "ember_beetle",
		name = "Glutkäfer",
		planet = "magma",
		tier = 1,
		spawnWeight = 50,
		income = 2,
		stunSeconds = 8,
		chaseSpeed = 20,
		minDistance = 55,
		maxDistance = 200,
		size = Vector3.new(5, 3, 6),
		motion = "Walk",
		main = Color3.fromRGB(175, 50, 38),
		accent = Color3.fromRGB(255, 120, 40),
		material = Material.SmoothPlastic,
		gloss = 0.12,
		body = Bodies.ember_beetle,
	},
	{
		id = "ash_hopper",
		name = "Aschehopser",
		planet = "magma",
		tier = 2,
		spawnWeight = 27,
		income = 6,
		stunSeconds = 6,
		chaseSpeed = 24,
		minDistance = 100,
		maxDistance = 260,
		size = Vector3.new(4, 5, 4),
		motion = "Hop",
		main = Color3.fromRGB(165, 155, 172),
		accent = Color3.fromRGB(255, 175, 70),
		material = Material.Carpet,
		body = Bodies.ash_hopper,
	},
	{
		id = "lava_wolf",
		name = "Lavawolf",
		planet = "magma",
		tier = 3,
		spawnWeight = 14,
		income = 20,
		stunSeconds = 5.5,
		chaseSpeed = 28,
		minDistance = 165,
		maxDistance = 320,
		size = Vector3.new(4, 5, 8),
		motion = "Walk",
		main = Color3.fromRGB(165, 112, 115),
		accent = Color3.fromRGB(255, 80, 25),
		material = Material.Slate,
		body = Bodies.lava_wolf,
	},
	{
		id = "magma_golem",
		name = "Magmagolem",
		planet = "magma",
		tier = 4,
		spawnWeight = 7,
		income = 75,
		stunSeconds = 4.5,
		chaseSpeed = 27,
		minDistance = 230,
		maxDistance = 340,
		size = Vector3.new(8, 10, 6),
		motion = "Stomp",
		main = Color3.fromRGB(145, 118, 118),
		accent = Color3.fromRGB(255, 60, 15),
		material = Material.Basalt,
		body = Bodies.magma_golem,
	},
	{
		id = "solar_phoenix",
		name = "Sonnenphönix",
		planet = "magma",
		tier = 5,
		spawnWeight = 2,
		income = 300,
		stunSeconds = 4.2,
		chaseSpeed = 30,
		minDistance = 290,
		maxDistance = 350,
		size = Vector3.new(10, 7, 8),
		motion = "Float",
		main = Color3.fromRGB(255, 140, 30),
		accent = Color3.fromRGB(255, 230, 110),
		material = Material.SmoothPlastic,
		body = Bodies.solar_phoenix,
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
		main = Color3.fromRGB(105, 78, 125),
		accent = Color3.fromRGB(90, 255, 235),
		material = Material.Basalt,
		body = Bodies.ember_cerberus,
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
		main = Color3.fromRGB(250, 205, 70),
		accent = Color3.fromRGB(70, 200, 255),
		material = Material.SmoothPlastic,
		body = Bodies.spark_mouse,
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
		main = Color3.fromRGB(52, 92, 190),
		accent = Color3.fromRGB(120, 255, 235),
		material = Material.SmoothPlastic,
		gloss = 0.15,
		body = Bodies.shock_eel,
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
		main = Color3.fromRGB(112, 118, 160),
		accent = Color3.fromRGB(255, 225, 70),
		material = Material.Carpet,
		body = Bodies.thunder_ram,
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
		main = Color3.fromRGB(196, 120, 72),
		accent = Color3.fromRGB(80, 215, 255),
		material = Material.Metal,
		gloss = 0.1,
		body = Bodies.tesla_colossus,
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
		main = Color3.fromRGB(96, 62, 178),
		accent = Color3.fromRGB(110, 225, 255),
		material = Material.SmoothPlastic,
		gloss = 0.1,
		body = Bodies.storm_dragon,
	},
}

Creatures.LIST = LIST -- without the mixed ones

local byId: { [string]: CreatureDef } = {}
for _, def in LIST do
	byId[def.id] = def
end

-- Income of a mutated creature by its tier.
local TIER_INCOME = { 2, 6, 20, 75, 300, 400, 500, 2500 }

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
