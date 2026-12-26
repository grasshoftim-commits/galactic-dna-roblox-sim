--!strict
-- Shared type definitions, including everything that crosses the client/server boundary.

-- { shape, size, offset from hitbox centre, colour slot, optional roll in degrees }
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
	body: { BodyPart },
}

export type Trait = {
	id: string,
	name: string,
	chance: number,
	multiplier: number,
	scale: number,
	color: Color3?,
}

export type Recipe = { a: string, b: string, result: string, chance: number }

export type DnaSample = { uid: string, creatureId: string }

export type OwnedCreature = {
	uid: string,
	creatureId: string,
	quality: number,
	trait: string, -- trait id or "None"
	pen: number,
	income: number, -- per second
}

export type Location = "Lab" | "Flying" | "Planet"

-- Remote "State": full snapshot for the owning player.
export type Snapshot = {
	money: number,
	income: number,
	stunLevel: number,
	location: Location,
	carrying: string?, -- creature id of the unsecured sample
	mutatingUntil: number?, -- workspace:GetServerTimeNow() based
	dna: { DnaSample },
	creatures: { OwnedCreature },
}

return {}
