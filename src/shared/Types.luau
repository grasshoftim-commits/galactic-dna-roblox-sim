--!strict
-- Shared type definitions, including everything that crosses the client/server boundary.

-- { shape, size, offset from hitbox centre, colour slot, optional roll in degrees or rotation CFrame,
--   optional motion: "legA" | "legB" | "crawlA" | "crawlB" | "wingL" | "wingR" | "tail" | "head" |
--   "ear" | "orbit",
--   optional joint that the motion turns around, relative to the hitbox centre }
export type BodyPart = {
	[number]: any,
}

export type CreatureDef = {
	id: string,
	name: string,
	planet: string,
	tier: number,
	spawnWeight: number,
	income: number,
	stunSeconds: number,
	chaseSpeed: number,
	minDistance: number, -- studs from the landing zone
	maxDistance: number,
	size: Vector3,
	motion: string, -- "Walk" | "Hop" | "Stomp" | "Float"
	main: Color3,
	accent: Color3,
	material: Enum.Material?, -- of the main, light and dark parts
	gloss: number?, -- how much they reflect
	body: { BodyPart },
	-- Mixed creatures only:
	second: { main: Color3, accent: Color3, material: Enum.Material?, gloss: number? }?, -- of the other parent
	ultra: boolean?,
	strongBody: boolean?, -- the body comes from the rarer parent
}

export type GunDef = {
	id: string,
	name: string,
	cost: number,
	power: number, -- multiplies how long creatures stay stunned
	range: number,
	cooldown: number,
	-- Look:
	body: Color3,
	glow: Color3,
	length: number, -- of the barrel; the rest of the look is in GunSkins
}

export type Trait = {
	id: string,
	name: string,
	chance: number,
	multiplier: number,
	scale: number,
	color: Color3?,
	look: string?, -- "Gold" | "Rainbow" | "Shiny": repaints the whole creature
}

export type Recipe = { a: string, b: string, result: string, chance: number }

export type DnaSample = { uid: string, creatureId: string }

export type OwnedCreature = {
	uid: string,
	creatureId: string,
	quality: number,
	trait: string, -- trait id or "None"
	income: number, -- per second
}

export type Location = "Lab" | "Flying" | "Planet"

-- Remote "State": full snapshot for the owning player.
export type Snapshot = {
	money: number,
	income: number,
	speed: number, -- training value; Balance.walkSpeed turns it into studs per second
	treadmillLevel: number,
	labLevel: number,
	rocketLevel: number,
	trainingSince: number?, -- server time, while on the treadmill
	gun: string,
	guns: { string }, -- owned
	location: Location,
	planet: string?, -- id in Planets, while there or on the way there or back
	carrying: string?, -- creature id of the unsecured sample
	mutatingUntil: number?, -- workspace:GetServerTimeNow() based
	dna: { DnaSample },
	creatures: { OwnedCreature },
}

return {}
