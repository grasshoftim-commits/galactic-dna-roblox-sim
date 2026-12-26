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

-- Other half of a mirrored pair: opposite legs and wings move in turn.
local OPPOSITE: { [string]: string } = {
	legA = "legB",
	legB = "legA",
	crawlA = "crawlB",
	crawlB = "crawlA",
	wingL = "wingR",
	wingR = "wingL",
}

local function mirrorX(v: Vector3): Vector3
	return Vector3.new(-v.X, v.Y, v.Z)
end

-- Adds the right half to every part of `pairs`, which only describes the left one (-X).
local function build(single: { Types.BodyPart }, pairs: { Types.BodyPart }): { Types.BodyPart }
	local body = table.clone(single)
	for _, left in pairs do
		local motion, joint = left[6], left[7]
		table.insert(body, left)
		table.insert(body, {
			left[1],
			left[2],
			mirrorX(left[3]),
			left[4],
			-(left[5] or 0),
			if motion then OPPOSITE[motion] or motion else nil,
			if joint then mirrorX(joint) else nil,
		})
	end
	return body
end

local V = Vector3.new
local Material = Enum.Material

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
		minDistance = 55,
		maxDistance = 200,
		size = Vector3.new(5, 3, 6),
		motion = "Walk",
		main = Color3.fromRGB(175, 50, 38),
		accent = Color3.fromRGB(255, 120, 40),
		material = Material.SmoothPlastic,
		body = build({
			{ "Sphere", V(5, 3, 5.5), V(0, 0.1, 0.5), "dark" },
			{ "Block", V(0.22, 0.4, 4.4), V(0, 1.6, 0.7), "accent" },
			{ "Sphere", V(3.6, 2.3, 2.2), V(0, 0.1, -1.9), "main" },
			{ "Sphere", V(2.3, 1.8, 2), V(0, -0.1, -3), "dark", 0, "head" },
			{ "Wedge", V(0.45, 2, 1.3), V(0, 1.3, -3.5), "accent", 0, "head" },
			{ "Sphere", V(1.6, 1, 1), V(0, -0.2, 3), "accent" },
		}, {
			{ "Sphere", V(2.6, 2.7, 5.2), V(-1.15, 0.45, 0.8), "main", 10 },
			{ "Sphere", V(0.9, 0.5, 0.9), V(-1.4, 1.6, -0.2), "accent", 25 },
			{ "Sphere", V(0.7, 0.5, 0.7), V(-1.7, 1.4, 1.2), "accent", 30 },
			{ "Sphere", V(0.6, 0.4, 0.6), V(-1.2, 1.45, 2.3), "accent", 20 },
			{ "Sphere", V(0.55, 0.55, 0.4), V(-0.65, 0.25, -3.8), "accent", 0, "head" },
			{ "Block", V(0.25, 0.3, 1.2), V(-0.5, -0.6, -4.2), "main", 0, "head" },
			{ "Block", V(0.1, 0.1, 1.6), V(-0.8, 1, -4), "dark", 0, "head" },
			{ "Block", V(2, 0.35, 0.45), V(-2.6, -0.75, -1.3), "main", 28, "crawlA" },
			{ "Block", V(2.2, 0.35, 0.45), V(-2.8, -0.75, 0.5), "main", 28, "crawlB" },
			{ "Block", V(2, 0.35, 0.45), V(-2.6, -0.75, 2.2), "main", 28, "crawlA" },
		}),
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
		material = Material.SmoothPlastic,
		body = build({
			{ "Sphere", V(4, 3.7, 4), V(0, -0.5, 0.1), "main" },
			{ "Sphere", V(2.8, 2.6, 1.6), V(0, -0.9, -1.35), "dark" },
			{ "Sphere", V(0.5, 0.35, 0.4), V(0, -0.1, -2), "dark" },
			{ "Sphere", V(1.3, 1.3, 1.3), V(0, -0.9, 2.1), "accent", 0, "tail" },
			{ "Block", V(0.4, 0.35, 0.15), V(0, -0.45, -2.05), "accent" },
			{ "Sphere", V(1.2, 0.6, 1.6), V(0, 1.2, -0.2), "accent" },
		}, {
			{
				"Sphere",
				V(0.95, 3.6, 0.6),
				V(-0.95, 2.3, 0.3),
				"main",
				10,
				"ear",
				V(-0.7, 0.8, 0.2),
			},
			{
				"Sphere",
				V(0.5, 2.7, 0.3),
				V(-0.97, 2.35, 0.05),
				"accent",
				10,
				"ear",
				V(-0.7, 0.8, 0.2),
			},
			{ "Sphere", V(1, 1.1, 0.6), V(-0.9, 0.35, -1.65), "dark" },
			{ "Sphere", V(0.65, 0.75, 0.4), V(-0.88, 0.38, -1.95), "accent" },
			{ "Sphere", V(0.9, 0.6, 0.5), V(-1.35, -0.35, -1.55), "main" },
			{ "Sphere", V(1.2, 1.9, 2.4), V(-1.65, -1.2, 0.6), "main" },
			{ "Sphere", V(1.3, 0.8, 2.8), V(-1.2, -2.15, -0.4), "dark" },
			{ "Sphere", V(0.7, 1.1, 0.8), V(-0.9, -1.2, -1.9), "main" },
		}),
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
		body = build({
			{ "Sphere", V(3, 3, 4.4), V(0, 0.5, -0.8), "main" },
			{ "Sphere", V(2.5, 2.4, 4.4), V(0, 0.4, 1.7), "main" },
			{ "Sphere", V(2.2, 2.4, 2.4), V(0, 1.2, -2.3), "dark" },
			{ "Sphere", V(2.3, 2.1, 2.3), V(0, 1.8, -3.4), "main", 0, "head" },
			{ "Block", V(1.2, 0.8, 1.7), V(0, 1.6, -4.7), "main", 0, "head" },
			{ "Block", V(1, 0.3, 1.4), V(0, 1, -4.5), "accent", 0, "head" },
			{ "Block", V(1.1, 0.35, 1.5), V(0, 0.75, -4.5), "dark", 0, "head" },
			{ "Sphere", V(0.5, 0.4, 0.4), V(0, 1.95, -5.5), "dark", 0, "head" },
			{ "Wedge", V(0.5, 1.5, 1.4), V(0, 2.6, -1.6), "accent" },
			{ "Wedge", V(0.5, 1.4, 1.4), V(0, 2.3, -0.3), "accent" },
			{ "Wedge", V(0.45, 1.1, 1.3), V(0, 1.95, 1), "accent" },
			{ "Wedge", V(0.4, 0.8, 1.2), V(0, 1.7, 2.2), "accent" },
			{ "Sphere", V(1, 1, 2.4), V(0, 1.2, 4.4), "main", 0, "tail", V(0, 0.9, 3.5) },
			{ "Sphere", V(0.8, 0.8, 2.2), V(0, 1.6, 5.8), "accent", 0, "tail", V(0, 0.9, 3.5) },
		}, {
			{ "Wedge", V(0.6, 1.2, 0.7), V(-0.75, 3.1, -3.2), "main", 8, "head" },
			{ "Sphere", V(0.45, 0.35, 0.3), V(-0.6, 2.15, -4.35), "accent", 0, "head" },
			{ "Block", V(0.16, 0.5, 0.16), V(-0.4, 1, -5.3), "accent", 0, "head" },
			{ "Block", V(0.15, 1.2, 0.3), V(-1.45, 0.5, -0.9), "accent", 20 },
			{ "Block", V(0.15, 1, 0.3), V(-1.2, 0.5, 1.4), "accent", -20 },
			{ "Sphere", V(1.1, 2.2, 1.4), V(-1, -0.6, -1.8), "main", 0, "legA", V(-1, 0.2, -1.8) },
			{ "Block", V(0.7, 1.4, 0.7), V(-1, -1.6, -1.8), "dark", 0, "legA", V(-1, 0.2, -1.8) },
			{ "Block", V(0.9, 0.35, 1.2), V(-1, -2.3, -2), "accent", 0, "legA", V(-1, 0.2, -1.8) },
			{
				"Sphere",
				V(1.2, 2.2, 1.7),
				V(-0.95, -0.6, 2.8),
				"main",
				0,
				"legB",
				V(-0.95, 0.2, 2.8),
			},
			{
				"Block",
				V(0.7, 1.4, 0.7),
				V(-0.95, -1.6, 2.9),
				"dark",
				0,
				"legB",
				V(-0.95, 0.2, 2.8),
			},
			{
				"Block",
				V(0.9, 0.35, 1.2),
				V(-0.95, -2.3, 2.7),
				"accent",
				0,
				"legB",
				V(-0.95, 0.2, 2.8),
			},
		}),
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
		body = build({
			{ "Block", V(5.4, 3.4, 3.8), V(0, 2, 0), "main", 4 },
			{ "Block", V(4.2, 2.4, 3.2), V(0, -0.6, 0), "dark", -5 },
			{ "Sphere", V(2.6, 2.6, 1.2), V(0, 1.7, -1.8), "accent" },
			{ "Block", V(3.6, 0.3, 0.3), V(0, 0.4, -1.75), "accent", 12 },
			{ "Block", V(0.3, 2.2, 0.3), V(1.6, 2.2, -1.95), "accent", -35 },
			{ "Block", V(0.3, 1.8, 0.3), V(-1.8, 2.4, -1.95), "accent", 30 },
			{ "Block", V(2.7, 2, 2.4), V(0, 4.5, -0.5), "main", 0, "head" },
			{ "Block", V(2.9, 0.6, 1), V(0, 5.1, -1.5), "dark", 0, "head" },
			{ "Block", V(2, 0.35, 0.3), V(0, 3.9, -1.75), "accent", 0, "head" },
			{ "Wedge", V(1, 1.8, 1.4), V(0, 4, 1.7), "accent" },
		}, {
			{ "Sphere", V(0.6, 0.45, 0.3), V(-0.65, 4.65, -1.75), "accent", -15, "head" },
			{ "Block", V(0.7, 1.4, 0.7), V(-1.1, 5.9, -0.2), "accent", 20, "head" },
			{ "Block", V(2.8, 2.2, 3), V(-3.6, 3.2, 0), "dark", 18, "legB", V(-3.4, 3, 0) },
			{ "Wedge", V(0.9, 1.4, 1.4), V(-3.9, 4.8, 0.2), "accent", 12, "legB", V(-3.4, 3, 0) },
			{ "Block", V(1.8, 2.8, 2), V(-4.2, 1, -0.2), "main", 5, "legB", V(-3.4, 3, 0) },
			{ "Block", V(2, 0.5, 2.2), V(-4.3, -0.6, -0.3), "accent", 5, "legB", V(-3.4, 3, 0) },
			{ "Block", V(2.6, 2.6, 2.8), V(-4.4, -2, -0.5), "main", -8, "legB", V(-3.4, 3, 0) },
			{ "Block", V(2, 2, 2.2), V(-1.5, -2.2, 0), "main", 4, "legA", V(-1.5, -1.2, 0) },
			{ "Block", V(1.8, 0.35, 2), V(-1.5, -3.3, 0), "accent", 0, "legA", V(-1.5, -1.2, 0) },
			{ "Block", V(2.4, 1.6, 3.2), V(-1.6, -4.2, -0.3), "dark", 0, "legA", V(-1.5, -1.2, 0) },
		}),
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
		body = build({
			{ "Sphere", V(2.8, 3.2, 5.2), V(0, 0, 0), "main" },
			{ "Sphere", V(2, 2.4, 2), V(0, -0.1, -1.7), "accent" },
			{ "Sphere", V(1.5, 2.4, 1.6), V(0, 1.4, -2), "main" },
			{ "Sphere", V(1.8, 1.7, 1.9), V(0, 2.4, -2.6), "main", 0, "head" },
			{ "Wedge", V(0.6, 0.7, 1.4), V(0, 2.2, -4), "dark", 0, "head" },
			{ "Wedge", V(0.25, 2, 1.2), V(0, 3.9, -2.2), "accent", 0, "head" },
			{ "Wedge", V(0.22, 1.5, 1.2), V(0, 3.5, -1.3), "main", 0, "head" },
			{ "Sphere", V(0.9, 0.25, 7), V(0, 0, 5.3), "main", 0, "tail", V(0, 0, 2.2) },
			{ "Sphere", V(1.2, 0.35, 1.8), V(0, 0, 8.4), "accent", 0, "tail", V(0, 0, 2.2) },
		}, {
			{ "Sphere", V(0.35, 0.4, 0.4), V(-0.7, 2.7, -3.2), "dark", 0, "head" },
			{ "Block", V(3.4, 0.5, 2.2), V(-2.7, 0.9, -0.5), "main", -8, "wingL", V(-1.1, 0.7, 0) },
			{
				"Block",
				V(2.8, 0.4, 1.8),
				V(-5.4, 1.4, -0.6),
				"main",
				-14,
				"wingL",
				V(-1.1, 0.7, 0),
			},
			{
				"Block",
				V(1.4, 0.2, 3.2),
				V(-2.4, 0.75, 1.6),
				"accent",
				-8,
				"wingL",
				V(-1.1, 0.7, 0),
			},
			{ "Block", V(1.3, 0.2, 3.4), V(-3.9, 0.95, 1.5), "main", -8, "wingL", V(-1.1, 0.7, 0) },
			{
				"Block",
				V(1.2, 0.2, 3.2),
				V(-5.3, 1.25, 1.2),
				"accent",
				-14,
				"wingL",
				V(-1.1, 0.7, 0),
			},
			{ "Block", V(1.1, 0.2, 3), V(-6.6, 1.6, 0.8), "main", -14, "wingL", V(-1.1, 0.7, 0) },
			{ "Sphere", V(0.7, 0.2, 5.6), V(-0.9, -0.1, 4.6), "accent", 0, "tail", V(0, 0, 2.2) },
			{ "Sphere", V(0.6, 0.2, 4.4), V(-1.6, -0.2, 3.9), "main", 0, "tail", V(0, 0, 2.2) },
			{ "Block", V(0.25, 1.2, 0.25), V(-0.6, -2, 0.4), "dark" },
			{ "Block", V(0.6, 0.2, 1), V(-0.6, -2.6, 0.1), "accent" },
		}),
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
		body = build({
			{ "Sphere", V(5, 4.2, 5.6), V(0, 0.7, -0.6), "main" },
			{ "Sphere", V(4, 3.4, 5), V(0, 0.4, 2.4), "main" },
			{ "Sphere", V(2.4, 2.4, 2.8), V(0, 3, -3.6), "main", 0, "head" },
			{ "Block", V(1.4, 0.9, 1.6), V(0, 2.6, -5.2), "dark", 0, "head" },
			{ "Block", V(1.2, 0.3, 1.4), V(0, 2, -5), "accent", 0, "head" },
			{ "Wedge", V(0.6, 1.6, 1.6), V(0, 3.4, -1.2), "accent" },
			{ "Wedge", V(0.6, 1.5, 1.5), V(0, 3, 0.5), "accent" },
			{ "Wedge", V(0.5, 1.2, 1.4), V(0, 2.5, 2.2), "accent" },
			{ "Sphere", V(1, 1, 3.4), V(0, 1.4, 5.6), "main", 0, "tail", V(0, 1, 4.4) },
			{ "Sphere", V(1.1, 1.1, 1.8), V(0, 1.6, 7.4), "accent", 0, "tail", V(0, 1, 4.4) },
		}, {
			{ "Sphere", V(0.5, 0.4, 0.3), V(-0.6, 3.4, -4.8), "accent", -12, "head" },
			{ "Wedge", V(0.6, 1.3, 0.8), V(-0.8, 4.4, -3.4), "accent", 10, "head" },
			{ "Sphere", V(2.2, 2.2, 2.6), V(-2.7, 2, -3.2), "main", 0, "head" },
			{ "Block", V(1.2, 0.8, 1.5), V(-2.8, 1.6, -4.7), "dark", 0, "head" },
			{ "Block", V(1, 0.3, 1.3), V(-2.8, 1.1, -4.5), "accent", 0, "head" },
			{ "Sphere", V(0.45, 0.4, 0.3), V(-3.25, 2.4, -4.3), "accent", 0, "head" },
			{ "Sphere", V(0.45, 0.4, 0.3), V(-2.25, 2.4, -4.35), "accent", 0, "head" },
			{ "Wedge", V(0.5, 1.2, 0.7), V(-3.2, 3.3, -3), "accent", 14, "head" },
			{ "Block", V(0.2, 1.8, 0.4), V(-2.3, 0.8, -0.4), "accent", 25 },
			{ "Block", V(0.2, 1.5, 0.4), V(-1.9, 0.6, 2.2), "accent", -20 },
			{ "Sphere", V(1.7, 3, 2), V(-1.7, -1.1, -1.8), "main", 0, "legA", V(-1.7, 0, -1.8) },
			{ "Block", V(1.4, 1, 2), V(-1.7, -3, -2), "dark", 0, "legA", V(-1.7, 0, -1.8) },
			{ "Sphere", V(1.7, 3, 2.2), V(-1.7, -1.1, 3.6), "main", 0, "legB", V(-1.7, 0, 3.6) },
			{ "Block", V(1.4, 1, 2), V(-1.7, -3, 3.4), "dark", 0, "legB", V(-1.7, 0, 3.6) },
		}),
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
