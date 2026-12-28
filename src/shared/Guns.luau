--!strict
-- Every stun gun the trader sells, cheapest first. The first one is free and always owned.

local Types = require(script.Parent.Types)

type GunDef = Types.GunDef

local Guns = {}

local LIST: { GunDef } = {
	{
		id = "spark",
		name = "Funkenblaster",
		cost = 0,
		power = 1,
		range = 70,
		body = Color3.fromRGB(95, 105, 125),
		glow = Color3.fromRGB(255, 205, 80),
		length = 1.5,
	},
	{
		id = "volt",
		name = "Voltpistole",
		cost = 250,
		power = 1.2,
		range = 75,
		body = Color3.fromRGB(235, 190, 50),
		glow = Color3.fromRGB(90, 200, 255),
		length = 1.7,
	},
	{
		id = "frost",
		name = "Frostgewehr",
		cost = 1200,
		power = 1.4,
		range = 80,
		body = Color3.fromRGB(225, 240, 255),
		glow = Color3.fromRGB(120, 230, 255),
		length = 2.5,
	},
	{
		id = "plasma",
		name = "Plasmawerfer",
		cost = 5000,
		power = 1.6,
		range = 90,
		body = Color3.fromRGB(45, 60, 55),
		glow = Color3.fromRGB(100, 255, 120),
		length = 2.4,
	},
	{
		id = "photon",
		name = "Photonenkanone",
		cost = 18000,
		power = 1.8,
		range = 100,
		body = Color3.fromRGB(150, 35, 50),
		glow = Color3.fromRGB(255, 110, 70),
		length = 2.9,
	},
	{
		id = "quantum",
		name = "Quantenbrecher",
		cost = 60000,
		power = 2,
		range = 120,
		body = Color3.fromRGB(35, 25, 60),
		glow = Color3.fromRGB(205, 100, 255),
		length = 3.2,
	},
	{
		id = "sonic",
		name = "Schallbrecher",
		cost = 200000,
		power = 2.2,
		range = 125,
		body = Color3.fromRGB(25, 95, 105),
		glow = Color3.fromRGB(40, 240, 200),
		length = 3.25,
	},
	{
		id = "crystal",
		name = "Kristalllanze",
		cost = 600000,
		power = 2.4,
		range = 130,
		body = Color3.fromRGB(75, 45, 110),
		glow = Color3.fromRGB(255, 110, 215),
		length = 3.3,
	},
	{
		id = "twin",
		name = "Zwillingsdonner",
		cost = 1.8e6,
		power = 2.6,
		range = 136,
		body = Color3.fromRGB(35, 50, 105),
		glow = Color3.fromRGB(255, 235, 80),
		length = 3.4,
	},
	{
		id = "phoenix",
		name = "Phönixschwinge",
		cost = 5e6,
		power = 2.85,
		range = 142,
		body = Color3.fromRGB(165, 30, 25),
		glow = Color3.fromRGB(255, 115, 30),
		length = 3.5,
	},
	{
		id = "gravity",
		name = "Schwerkraftwerfer",
		cost = 2.5e7,
		power = 3.1,
		range = 148,
		body = Color3.fromRGB(35, 45, 95),
		glow = Color3.fromRGB(90, 145, 255),
		length = 3.6,
	},
	{
		id = "dragon",
		name = "Drachenmaul",
		cost = 1.2e8,
		power = 3.35,
		range = 154,
		body = Color3.fromRGB(25, 95, 55),
		glow = Color3.fromRGB(130, 255, 60),
		length = 3.7,
	},
	{
		id = "sun",
		name = "Sonnenschmiede",
		cost = 8e8,
		power = 3.6,
		range = 160,
		body = Color3.fromRGB(120, 45, 20),
		glow = Color3.fromRGB(255, 200, 50),
		length = 3.8,
	},
	{
		id = "hole",
		name = "Schwarzlochwerfer",
		cost = 6e9,
		power = 3.9,
		range = 165,
		body = Color3.fromRGB(28, 22, 38),
		glow = Color3.fromRGB(255, 60, 120),
		length = 3.9,
	},
	{
		id = "galaxy",
		name = "Galaxiensturm",
		cost = 5e10,
		power = 4.2,
		range = 170,
		body = Color3.fromRGB(40, 30, 110),
		glow = Color3.fromRGB(150, 125, 255),
		length = 4.05,
	},
	{
		id = "bang",
		name = "Urknall",
		cost = 4e11,
		power = 4.5,
		range = 175,
		body = Color3.fromRGB(240, 240, 250),
		glow = Color3.fromRGB(255, 240, 190),
		length = 4.2,
	},
}

Guns.LIST = LIST
Guns.STARTER = LIST[1].id

local byId: { [string]: GunDef } = {}
local places: { [string]: number } = {}
for index, def in LIST do
	byId[def.id] = def
	places[def.id] = index
end

function Guns.indexOf(id: string): number
	return places[id] or 0
end

-- Guns have to be bought one after the other: the trader shows all up to the best one the player
-- ever had, even before a rebirth, and the next one. `known` is the index of that best one.
function Guns.isOpen(id: string, known: number): boolean
	return Guns.indexOf(id) <= known + 1
end

function Guns.find(id: string): GunDef?
	return byId[id]
end

function Guns.get(id: string): GunDef
	local def = byId[id]
	if not def then
		error(`Unknown gun id: {id}`)
	end
	return def
end

return Guns
