--!strict
-- The planets a rocket can fly to. All have their landing zone at +Z and a landmark
-- at the far end; the later ones are larger.

local Config = require(script.Parent.Config)
local ElectroMap = require(script.Parent.Util.ElectroMap)
local PlanetMap = require(script.Parent.Util.PlanetMap)

export type Planet = {
	id: string,
	name: string,
	short: string, -- on small signs
	description: string,
	danger: string,
	color: Color3,
	accent: Color3,
	rocketLevel: number, -- needed to get there
	bestTier: number, -- the rarest creatures that live there, and the best fusion of their DNA
	tripSeconds: number, -- of the flight through space, after the launch
	origin: Vector3,
	landing: Vector3, -- offset from the origin
	radius: number,
	-- Where creatures cannot live, and how high the ground is; offsets from the origin.
	isBlocked: (offset: Vector3, margin: number?) -> boolean,
	heightAt: (offset: Vector3) -> number,
}

local LIST: { Planet } = {
	{
		id = "magma",
		name = "Magma-Planet",
		short = "MAGMA",
		description = "Vulkane, Lavaflüsse und feurige Tiere",
		danger = "Gefahr: Lava verbrennt dich",
		color = Color3.fromRGB(190, 60, 30),
		accent = Color3.fromRGB(255, 150, 50),
		rocketLevel = 1,
		bestTier = 6, -- Mythical
		tripSeconds = 8,
		origin = PlanetMap.ORIGIN,
		landing = PlanetMap.LANDING,
		radius = PlanetMap.RADIUS,
		isBlocked = PlanetMap.isBlocked,
		heightAt = PlanetMap.heightAt,
	},
	{
		id = "electro",
		name = "Elektro-Planet",
		short = "ELEKTRO",
		description = "Teslaspulen, Gewitter und geladene Tiere",
		danger = "Gefahr: Blitze kosten 25 % Leben",
		color = Color3.fromRGB(45, 70, 190),
		accent = Color3.fromRGB(110, 220, 255),
		rocketLevel = 2,
		bestTier = 7, -- Divine
		tripSeconds = 10,
		origin = ElectroMap.ORIGIN,
		landing = ElectroMap.LANDING,
		radius = ElectroMap.RADIUS,
		isBlocked = ElectroMap.isBlocked,
		heightAt = ElectroMap.heightAt,
	},
}

local Planets = {}

Planets.LIST = LIST

local byId: { [string]: Planet } = {}
for _, planet in LIST do
	byId[planet.id] = planet
end

function Planets.find(id: string?): Planet?
	return if id then byId[id] else nil
end

-- The middle of the zone around the rockets where nobody gets caught, on the ground.
function Planets.safeCentre(planet: Planet): Vector3
	return planet.origin + planet.landing + Vector3.new(0, 0, Config.SAFE_ZONE_OFFSET)
end

-- How far a position is outside of that zone; negative inside.
function Planets.outsideSafeZone(planet: Planet, position: Vector3): number
	local offset = (position - Planets.safeCentre(planet)) * Vector3.new(1, 0, 1)
	return offset.Magnitude - Config.SAFE_ZONE_RADIUS
end

return Planets
