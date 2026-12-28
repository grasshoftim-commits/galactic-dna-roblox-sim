--!strict
-- The planets a rocket can fly to. All have their landing zone at +Z and a landmark
-- at the far end; the later ones are larger.

local Config = require(script.Parent.Config)
local DesertMap = require(script.Parent.Util.DesertMap)
local ElectroMap = require(script.Parent.Util.ElectroMap)
local IceMap = require(script.Parent.Util.IceMap)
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
		description = "Vulkane, Lavaflüsse und feurige Kreaturen",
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
		description = "Teslaspulen, Gewitter und geladene Kreaturen",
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
	{
		id = "ice",
		name = "Eiszeit-Planet",
		short = "EISZEIT",
		description = "Gletscher, Eishöhlen und Urzeit-Wesen",
		danger = "Gefahr: Hier sind alle schneller",
		color = Color3.fromRGB(120, 190, 235),
		accent = Color3.fromRGB(190, 245, 255),
		rocketLevel = 3,
		bestTier = 8, -- Cosmic
		tripSeconds = 10,
		origin = IceMap.ORIGIN,
		landing = IceMap.LANDING,
		radius = IceMap.RADIUS,
		isBlocked = IceMap.isBlocked,
		heightAt = IceMap.heightAt,
	},
	{
		id = "desert",
		name = "Pyramiden-Planet",
		short = "WÜSTE",
		description = "Dünen, Pyramiden und uralte Wächter",
		danger = "Gefahr: Die schnellsten Wesen von allen",
		color = Color3.fromRGB(222, 170, 85),
		accent = Color3.fromRGB(70, 235, 215),
		rocketLevel = 4,
		bestTier = 9, -- Eternal
		tripSeconds = 10,
		origin = DesertMap.ORIGIN,
		landing = DesertMap.LANDING,
		radius = DesertMap.RADIUS,
		isBlocked = DesertMap.isBlocked,
		heightAt = DesertMap.heightAt,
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
