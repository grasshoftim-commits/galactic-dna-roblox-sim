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
		cooldown = 1,
		body = Color3.fromRGB(95, 105, 125),
		glow = Color3.fromRGB(255, 205, 80),
		length = 1.5,
		barrels = 1,
		coils = 1,
	},
	{
		id = "volt",
		name = "Voltpistole",
		cost = 150,
		power = 1.2,
		range = 75,
		cooldown = 0.9,
		body = Color3.fromRGB(235, 190, 50),
		glow = Color3.fromRGB(90, 200, 255),
		length = 1.7,
		barrels = 2,
		coils = 2,
	},
	{
		id = "frost",
		name = "Frostgewehr",
		cost = 900,
		power = 1.4,
		range = 80,
		cooldown = 0.9,
		body = Color3.fromRGB(225, 240, 255),
		glow = Color3.fromRGB(120, 230, 255),
		length = 2.5,
		barrels = 1,
		coils = 3,
	},
	{
		id = "plasma",
		name = "Plasmawerfer",
		cost = 5000,
		power = 1.6,
		range = 90,
		cooldown = 0.8,
		body = Color3.fromRGB(45, 60, 55),
		glow = Color3.fromRGB(100, 255, 120),
		length = 2.4,
		barrels = 3,
		coils = 3,
	},
	{
		id = "photon",
		name = "Photonenkanone",
		cost = 25000,
		power = 1.8,
		range = 100,
		cooldown = 0.7,
		body = Color3.fromRGB(150, 35, 50),
		glow = Color3.fromRGB(255, 110, 70),
		length = 2.9,
		barrels = 2,
		coils = 4,
	},
	{
		id = "quantum",
		name = "Quantenbrecher",
		cost = 120000,
		power = 2,
		range = 120,
		cooldown = 0.6,
		body = Color3.fromRGB(35, 25, 60),
		glow = Color3.fromRGB(205, 100, 255),
		length = 3.2,
		barrels = 4,
		coils = 5,
	},
}

Guns.LIST = LIST
Guns.STARTER = LIST[1].id

local byId: { [string]: GunDef } = {}
for _, def in LIST do
	byId[def.id] = def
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
