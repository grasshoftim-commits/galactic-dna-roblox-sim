--!strict
-- Every creature in the game: gameplay values plus the placeholder body.
-- Tiers: 1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Legendary, 6 Mythic, 7 Secret.

local Types = require(script.Parent.Types)

type CreatureDef = Types.CreatureDef

local Creatures = {}

Creatures.RARITY_NAMES =
	table.freeze({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret" })

Creatures.RARITY_COLORS = table.freeze({
	Color3.fromRGB(200, 205, 215),
	Color3.fromRGB(95, 220, 110),
	Color3.fromRGB(70, 150, 255),
	Color3.fromRGB(185, 90, 255),
	Color3.fromRGB(255, 185, 45),
	Color3.fromRGB(255, 70, 90),
	Color3.fromRGB(120, 255, 240),
})

-- Body offsets are relative to the middle of the hitbox; creatures face -Z.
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
		minDistance = 60,
		maxDistance = 90,
		size = Vector3.new(5, 3, 6),
		motion = "Walk",
		main = Color3.fromRGB(120, 45, 35),
		accent = Color3.fromRGB(255, 120, 40),
		body = {
			{ "Sphere", Vector3.new(5, 3, 5.5), Vector3.new(0, 0.2, 0.4), "main" },
			{ "Block", Vector3.new(0.3, 0.4, 4.6), Vector3.new(0, 1.6, 0.5), "accent" },
			{ "Sphere", Vector3.new(2.4, 2, 2.2), Vector3.new(0, -0.1, -2.7), "dark" },
			{ "Wedge", Vector3.new(0.5, 2, 1.6), Vector3.new(0, 1.3, -3.3), "accent" },
			{ "Block", Vector3.new(6, 0.4, 0.5), Vector3.new(0, -1, -1.2), "dark" },
			{ "Block", Vector3.new(6.4, 0.4, 0.5), Vector3.new(0, -1, 0.4), "dark" },
			{ "Block", Vector3.new(6, 0.4, 0.5), Vector3.new(0, -1, 2), "dark" },
		},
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
		minDistance = 85,
		maxDistance = 115,
		size = Vector3.new(4, 5, 4),
		motion = "Hop",
		main = Color3.fromRGB(95, 90, 100),
		accent = Color3.fromRGB(255, 175, 70),
		body = {
			{ "Sphere", Vector3.new(4, 3.6, 4), Vector3.new(0, -0.6, 0), "main" },
			{ "Block", Vector3.new(0.7, 3.4, 0.5), Vector3.new(-0.9, 2.4, 0.2), "main" },
			{ "Block", Vector3.new(0.7, 3.4, 0.5), Vector3.new(0.9, 2.4, 0.2), "main" },
			{ "Sphere", Vector3.new(0.8, 0.8, 0.5), Vector3.new(-0.8, 0, -1.8), "accent" },
			{ "Sphere", Vector3.new(0.8, 0.8, 0.5), Vector3.new(0.8, 0, -1.8), "accent" },
			{ "Sphere", Vector3.new(1.5, 0.8, 3), Vector3.new(-1.2, -2.2, -0.4), "dark" },
			{ "Sphere", Vector3.new(1.5, 0.8, 3), Vector3.new(1.2, -2.2, -0.4), "dark" },
		},
	},
	{
		id = "lava_wolf",
		name = "Lavawolf",
		planet = "magma",
		tier = 3,
		spawnWeight = 14,
		income = 20,
		stunSeconds = 4.5,
		chaseSpeed = 28,
		minDistance = 115,
		maxDistance = 140,
		size = Vector3.new(4, 5, 8),
		motion = "Walk",
		main = Color3.fromRGB(55, 40, 45),
		accent = Color3.fromRGB(255, 80, 25),
		body = {
			{ "Block", Vector3.new(2.8, 2.6, 6), Vector3.new(0, 0.3, 0.6), "main" },
			{ "Block", Vector3.new(0.5, 0.6, 6), Vector3.new(0, 1.8, 0.6), "accent" },
			{ "Block", Vector3.new(2.4, 2.2, 2.2), Vector3.new(0, 1.5, -3.2), "main" },
			{ "Block", Vector3.new(1.4, 1, 1.4), Vector3.new(0, 1.1, -4.8), "dark" },
			{ "Wedge", Vector3.new(0.6, 1.2, 0.8), Vector3.new(-0.8, 3.1, -3), "accent" },
			{ "Wedge", Vector3.new(0.6, 1.2, 0.8), Vector3.new(0.8, 3.1, -3), "accent" },
			{ "Block", Vector3.new(0.8, 2, 0.8), Vector3.new(-1, -1.5, -1.6), "dark" },
			{ "Block", Vector3.new(0.8, 2, 0.8), Vector3.new(1, -1.5, -1.6), "dark" },
			{ "Block", Vector3.new(0.8, 2, 0.8), Vector3.new(-1, -1.5, 2.8), "dark" },
			{ "Block", Vector3.new(0.8, 2, 0.8), Vector3.new(1, -1.5, 2.8), "dark" },
			{ "Block", Vector3.new(0.7, 0.7, 3), Vector3.new(0, 1.2, 4.8), "accent" },
		},
	},
	{
		id = "magma_golem",
		name = "Magmagolem",
		planet = "magma",
		tier = 4,
		spawnWeight = 7,
		income = 75,
		stunSeconds = 3.5,
		chaseSpeed = 27,
		minDistance = 150,
		maxDistance = 170,
		size = Vector3.new(8, 10, 6),
		motion = "Stomp",
		main = Color3.fromRGB(70, 58, 62),
		accent = Color3.fromRGB(255, 60, 15),
		body = {
			{ "Block", Vector3.new(6, 5, 4), Vector3.new(0, 1, 0), "main" },
			{ "Sphere", Vector3.new(2.6, 2.6, 1), Vector3.new(0, 1.2, -2), "accent" },
			{ "Block", Vector3.new(2.6, 2, 2.4), Vector3.new(0, 4.4, -0.4), "dark" },
			{ "Block", Vector3.new(1.8, 0.4, 0.3), Vector3.new(0, 4.5, -1.7), "accent" },
			{ "Block", Vector3.new(2.2, 6, 2.4), Vector3.new(-4.2, 0, -0.4), "main" },
			{ "Block", Vector3.new(2.2, 6, 2.4), Vector3.new(4.2, 0, -0.4), "main" },
			{ "Block", Vector3.new(2.6, 1, 2.8), Vector3.new(-4.2, -2.6, -0.4), "accent" },
			{ "Block", Vector3.new(2.6, 1, 2.8), Vector3.new(4.2, -2.6, -0.4), "accent" },
			{ "Block", Vector3.new(2.2, 3.4, 2.6), Vector3.new(-1.6, -3.3, 0), "dark" },
			{ "Block", Vector3.new(2.2, 3.4, 2.6), Vector3.new(1.6, -3.3, 0), "dark" },
		},
	},
	{
		id = "solar_phoenix",
		name = "Sonnenphönix",
		planet = "magma",
		tier = 5,
		spawnWeight = 2,
		income = 300,
		stunSeconds = 2.8,
		chaseSpeed = 30,
		minDistance = 180,
		maxDistance = 200,
		size = Vector3.new(10, 7, 8),
		motion = "Float",
		main = Color3.fromRGB(255, 140, 30),
		accent = Color3.fromRGB(255, 230, 110),
		body = {
			{ "Sphere", Vector3.new(3, 3.4, 5), Vector3.new(0, 0, 0), "main" },
			{ "Sphere", Vector3.new(2, 2, 2), Vector3.new(0, 2, -2.4), "main" },
			{ "Wedge", Vector3.new(0.6, 0.6, 1.4), Vector3.new(0, 1.9, -3.8), "dark" },
			{ "Wedge", Vector3.new(0.4, 2, 1.6), Vector3.new(0, 3.6, -2), "accent" },
			{ "Block", Vector3.new(4.5, 0.4, 3), Vector3.new(-3.4, 0.9, 0), "main", 20 },
			{ "Block", Vector3.new(4.5, 0.4, 3), Vector3.new(3.4, 0.9, 0), "main", -20 },
			{ "Block", Vector3.new(3, 0.3, 2), Vector3.new(-6.4, 2.2, 0.4), "accent", 30 },
			{ "Block", Vector3.new(3, 0.3, 2), Vector3.new(6.4, 2.2, 0.4), "accent", -30 },
			{ "Block", Vector3.new(0.6, 0.3, 5), Vector3.new(-1, -0.4, 4.4), "accent" },
			{ "Block", Vector3.new(0.6, 0.3, 6.5), Vector3.new(0, -0.4, 5), "main" },
			{ "Block", Vector3.new(0.6, 0.3, 5), Vector3.new(1, -0.4, 4.4), "accent" },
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
		minDistance = 180,
		maxDistance = 200,
		size = Vector3.new(8, 7, 9),
		motion = "Stomp",
		main = Color3.fromRGB(30, 22, 34),
		accent = Color3.fromRGB(90, 255, 235),
		body = {
			{ "Block", Vector3.new(4.6, 3.6, 7), Vector3.new(0, 0.4, 1), "main" },
			{ "Block", Vector3.new(0.7, 0.8, 7), Vector3.new(0, 2.5, 1), "accent" },
			{ "Block", Vector3.new(2.2, 2.2, 2.6), Vector3.new(0, 2.8, -3.6), "main" },
			{ "Block", Vector3.new(2, 2, 2.4), Vector3.new(-2.7, 1.8, -3.2), "main" },
			{ "Block", Vector3.new(2, 2, 2.4), Vector3.new(2.7, 1.8, -3.2), "main" },
			{ "Block", Vector3.new(1.5, 0.4, 0.3), Vector3.new(0, 3.1, -5), "accent" },
			{ "Block", Vector3.new(1.4, 0.4, 0.3), Vector3.new(-2.7, 2.1, -4.5), "accent" },
			{ "Block", Vector3.new(1.4, 0.4, 0.3), Vector3.new(2.7, 2.1, -4.5), "accent" },
			{ "Block", Vector3.new(1.3, 2.6, 1.3), Vector3.new(-1.7, -2.2, -1.6), "dark" },
			{ "Block", Vector3.new(1.3, 2.6, 1.3), Vector3.new(1.7, -2.2, -1.6), "dark" },
			{ "Block", Vector3.new(1.3, 2.6, 1.3), Vector3.new(-1.7, -2.2, 3.6), "dark" },
			{ "Block", Vector3.new(1.3, 2.6, 1.3), Vector3.new(1.7, -2.2, 3.6), "dark" },
		},
	},
}

Creatures.LIST = LIST

local byId: { [string]: CreatureDef } = {}
for _, def in LIST do
	byId[def.id] = def
end

function Creatures.find(id: string): CreatureDef?
	return byId[id]
end

function Creatures.get(id: string): CreatureDef
	local def = byId[id]
	if not def then
		error(`Unknown creature id: {id}`)
	end
	return def
end

return Creatures
