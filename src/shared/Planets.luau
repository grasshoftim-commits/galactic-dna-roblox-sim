--!strict
-- The planets a rocket can fly to. All have their landing zone at +Z and a landmark
-- at the far end; the later ones are larger.

local Config = require(script.Parent.Config)
local DesertMap = require(script.Parent.Util.DesertMap)
local ElectroMap = require(script.Parent.Util.ElectroMap)
local IceMap = require(script.Parent.Util.IceMap)
local PlanetMap = require(script.Parent.Util.PlanetMap)
local JungleMap = require(script.Parent.Util.JungleMap)
local HorrorMap = require(script.Parent.Util.HorrorMap)
local OlympusMap = require(script.Parent.Util.OlympusMap)
local MedievalMap = require(script.Parent.Util.MedievalMap)
local ShadowMap = require(script.Parent.Util.ShadowMap)
local DinoMap = require(script.Parent.Util.DinoMap)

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
	throwers: { Vector3 }?, -- where things are thrown from, see Hazards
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
		danger = "Gefahr: Eiskalte Flüsse kosten Leben",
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
		danger = "Gefahr: Sand-Tornados wirbeln dich weg",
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
	{
		id = "jungle",
		name = "Dschungel-Planet",
		short = "DSCHUNGEL",
		description = "Riesenbäume, Lianen und wilde Urwald-Wesen",
		danger = "Gefahr: Affen mit Kokosnüssen, Tümpel mit Piranhas",
		color = Color3.fromRGB(45, 135, 55),
		accent = Color3.fromRGB(170, 255, 70),
		rocketLevel = 5,
		bestTier = 10, -- Primal
		tripSeconds = 10,
		origin = JungleMap.ORIGIN,
		landing = JungleMap.LANDING,
		radius = JungleMap.RADIUS,
		isBlocked = JungleMap.isBlocked,
		heightAt = JungleMap.heightAt,
		throwers = JungleMap.THROWERS,
	},
	{
		id = "horror",
		name = "Horror-Planet",
		short = "HORROR",
		description = "Ein Spukdorf voller Gruselgestalten",
		danger = "Gefahr: Bei der Geisterstunde schnell ins Licht!",
		color = Color3.fromRGB(40, 104, 92),
		accent = Color3.fromRGB(255, 128, 36),
		rocketLevel = 6,
		bestTier = 11, -- Nightmare
		tripSeconds = 10,
		origin = HorrorMap.ORIGIN,
		landing = HorrorMap.LANDING,
		radius = HorrorMap.RADIUS,
		isBlocked = HorrorMap.isBlocked,
		heightAt = HorrorMap.heightAt,
	},
	{
		id = "olympus",
		name = "Götter-Planet",
		short = "OLYMP",
		description = "Wolken, Tempel und griechische Götter",
		danger = "Gefahr: Zeus schleudert Blitze vom Olymp",
		color = Color3.fromRGB(150, 185, 240),
		accent = Color3.fromRGB(255, 220, 110),
		rocketLevel = 7,
		bestTier = 12, -- Godlike
		tripSeconds = 10,
		origin = OlympusMap.ORIGIN,
		landing = OlympusMap.LANDING,
		radius = OlympusMap.RADIUS,
		isBlocked = OlympusMap.isBlocked,
		heightAt = OlympusMap.heightAt,
		throwers = OlympusMap.THROWERS,
	},
	{
		id = "medieval",
		name = "Mittelalter-Planet",
		short = "RITTER",
		description = "Burgen, Ritter und Drachen",
		danger = "Gefahr: Bogenschützen schießen von den Holztürmen",
		color = Color3.fromRGB(105, 125, 90),
		accent = Color3.fromRGB(255, 190, 80),
		rocketLevel = 8,
		bestTier = 13, -- Royal
		tripSeconds = 10,
		origin = MedievalMap.ORIGIN,
		landing = MedievalMap.LANDING,
		radius = MedievalMap.RADIUS,
		isBlocked = MedievalMap.isBlocked,
		heightAt = MedievalMap.heightAt,
		throwers = MedievalMap.THROWERS,
	},
	{
		id = "shadow",
		name = "Schattenwelt",
		short = "SCHATTEN",
		description = "Dunkle Ruinen und Wesen aus der Finsternis",
		danger = "Gefahr: Lila Nebel frisst dein Leben",
		color = Color3.fromRGB(48, 26, 84),
		accent = Color3.fromRGB(190, 90, 255),
		rocketLevel = 9,
		bestTier = 14, -- Abyssal
		tripSeconds = 10,
		origin = ShadowMap.map.ORIGIN,
		landing = ShadowMap.map.LANDING,
		radius = ShadowMap.map.RADIUS,
		isBlocked = ShadowMap.map.isBlocked,
		heightAt = ShadowMap.map.heightAt,
	},
	{
		id = "dino",
		name = "Dino-Planet",
		short = "DINO",
		description = "Urzeit-Wälder, Farne und gewaltige Saurier",
		danger = "Gefahr: Meteoriten schlagen ein",
		color = Color3.fromRGB(120, 100, 55),
		accent = Color3.fromRGB(255, 120, 50),
		rocketLevel = 10,
		bestTier = 15, -- Primordial
		tripSeconds = 10,
		origin = DinoMap.ORIGIN,
		landing = DinoMap.LANDING,
		radius = DinoMap.RADIUS,
		isBlocked = DinoMap.isBlocked,
		heightAt = DinoMap.heightAt,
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
