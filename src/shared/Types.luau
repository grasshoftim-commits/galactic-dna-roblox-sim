--!strict
-- Shared type definitions, including everything that crosses the client/server boundary.

-- "Mesh:<name>" is a shape from CreatureMeshes; its slot "skin" keeps the texture.
-- { shape, size, offset from hitbox centre, colour slot, optional roll in degrees or rotation CFrame,
--   optional motion: "legA" | "legB" | "crawlA" | "crawlB" | "wingL" | "wingR" | "tail" | "head" |
--   "ear" | "orbit" | "strideA" | "strideB" | "hind" | "skitterA" | "skitterB" | "clawL" |
--   "clawR" | "sting",
--   optional joint that the motion turns around, relative to the hitbox centre }
export type BodyPart = {
	[number]: any,
}

-- Glow, particles and smoke of a creature. Decoration only: it never changes any value of the game.
export type Aura = {
	light: number, -- range, 0 for none
	embers: number, -- rising sparks per second
	flames: number, -- flames around the body per second
	smoke: { Vector3 }?, -- craters, relative to the hitbox centre
	drips: { Vector3 }?, -- where lava drips down
	breath: Vector3?, -- mouth that breathes plasma
	roars: boolean?, -- rears up now and then, breathes and lets its craters erupt
}

-- What a creature is made from, see Species and Creatures.
export type Species = {
	id: string,
	name: string,
	tier: number,
	motion: string,
	main: Color3,
	accent: Color3,
	aura: Aura?, -- special one, otherwise it comes from the rarity
	secret: boolean?,
}

export type CreatureDef = {
	id: string,
	name: string,
	planet: string,
	tier: number,
	grade: number, -- compared with the others of the same rarity, 1 is average
	spawnWeight: number,
	income: number,
	stunSeconds: number,
	chaseSpeed: number,
	minDistance: number, -- studs from the landing zone
	maxDistance: number,
	size: Vector3, -- of the body as it was made; `scale` turns it into studs
	scale: number,
	motion: string, -- "Walk" | "Hop" | "Stomp" | "Float"
	main: Color3,
	accent: Color3,
	material: Enum.Material?, -- of the main, light and dark parts
	gloss: number?, -- how much they reflect
	body: { BodyPart },
	aura: Aura?,
	-- Mixed creatures only:
	second: {
		main: Color3,
		accent: Color3,
		material: Enum.Material?,
		gloss: number?,
		tint: Color3?,
	}?, -- of the other parent
	ultra: boolean?,
	strongBody: boolean?, -- the body comes from the rarer parent
}

export type GunDef = {
	id: string,
	name: string,
	cost: number,
	power: number, -- multiplies how long creatures stay stunned
	range: number,
	-- Look:
	body: Color3,
	glow: Color3,
	length: number, -- of the barrel; the rest of the look is in GunSkins
}

export type Trait = {
	id: string,
	name: string,
	chance: number,
	hype: number, -- factor of the show number in the reveal
	multiplier: number,
	scale: number,
	color: Color3,
	look: string, -- "Gold" | "Diamond" | "Rainbow": repaints the whole creature
}

-- How large a mutant comes out of the machine.
export type Size = {
	id: string,
	name: string,
	chance: number, -- all of them together are 1
	scale: number,
	multiplier: number, -- of the income
	color: Color3,
}

-- A field of the wheel of fortune.
export type WheelField = { factor: number, chance: number, slices: number, color: Color3 }

export type Recipe = { a: string, b: string, result: string, chance: number }

export type DnaSample = { uid: string, creatureId: string, ufo: boolean? }

export type OwnedCreature = {
	uid: string,
	creatureId: string,
	quality: number,
	trait: string, -- trait id or "None"
	ufo: boolean?, -- has the UFO trait on top of it
	size: string?, -- id in Config.SIZES, nil is Normal
	income: number, -- per second
}

export type Location = "Lab" | "Flying" | "Planet"

export type Wheel = { factor: number, super: boolean }
-- What is remembered from visit to visit, see server Visits.
export type Visit = {
	newcomer: boolean, -- has not seen the story yet
	daysTaken: number, -- daily gifts ever taken
	dayOpen: boolean, -- the gift of today is still there
}

-- Remote "State": full snapshot for the owning player.
export type Snapshot = {
	money: number,
	income: number,
	speed: number, -- training value; Balance.walkSpeed turns it into studs per second
	rebirths: number,
	treadmillLevel: number,
	labLevel: number,
	rocketLevel: number,
	fusionLevel: number,
	trainingSince: number?, -- server time, while on the treadmill
	atComputer: boolean, -- sits at the computer in the lab
	research: { [string]: boolean }, -- bought upgrades, ids in Research
	gun: string,
	guns: { string }, -- owned
	knownGun: number, -- index of the best gun ever owned, see Guns.isOpen
	location: Location,
	planet: string?, -- id in Planets, while there or on the way there or back
	carrying: string?, -- creature id of the unsecured sample
	carryingUfo: boolean?,
	pace: number, -- share of the own speed that the player has chosen
	mutatingUntil: number?, -- workspace:GetServerTimeNow() based
	dna: { DnaSample },
	creatures: { OwnedCreature }, -- in the enclosure
	storage: { OwnedCreature }, -- in the inventory; always empty in the remote, ClientState fills it
	discovered: { [string]: boolean }, -- ids of all creatures ever had, see Collection
	skin: string?, -- of the lab: id of a complete planet
	starter: number, -- how much beginner luck is left, 1 to 0
	wheel: Wheel?, -- while the wheel of fortune turns before a fusion
	superLuck: number, -- fusions for which the wheel surely brings the best
	visitSince: number, -- server time at which this visit began, for the gifts
	playTaken: { boolean }, -- by index in Rewards.PLAY
	visit: Visit?, -- nil until it is known
	knownRocket: number, -- the best level of the rocket ever reached
	holding: string?, -- uid of the creature in the hand
}

return {}
