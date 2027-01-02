--!strict
-- What hurts on the planets. Three kinds: something falls onto a marked spot (Strikes, drawn by
-- StrikeFx), something moves over the ground (Rovers and RoverFx), and ground that hurts (Harm and
-- HarmFx). Lightning on the electric planet is older and stands alone.

export type Strike = {
	radius: number, -- of the marked circle
	warning: number, -- seconds from the mark to the strike
	damage: number, -- share of the full health
	interval: number, -- between two strikes on the planet
	reach: number, -- how far from its thrower a spot may be
	slant: Vector3?, -- comes out of the sky instead, from this offset to the spot
	alarm: string, -- for whoever stands in the circle
	hit: string,
	color: Color3,
}
export type Rover = {
	kinds: { string }, -- how they look, by turns
	count: number,
	speed: number, -- studs per second
	radius: number,
	damage: number,
	push: number, -- speed of the player afterwards, along the ground
	lift: number, -- and upwards
	hit: string,
}
export type Zone = { damage: number, alarm: string, color: Color3 }

local rgb = Color3.fromRGB

-- By planet id.
local STRIKES: { [string]: Strike } = {
	jungle = {
		radius = 6,
		warning = 1.8,
		damage = 0.2,
		interval = 0.6,
		reach = 85,
		alarm = "KOKOSNUSS! Weg hier!",
		hit = "Eine Kokosnuss hat dich getroffen! Du verlierst 20 % Leben.",
		color = rgb(255, 190, 60),
	},
	olympus = {
		radius = 8,
		warning = 2,
		damage = 0.3,
		interval = 0.6,
		reach = 900,
		alarm = "ZEUS zielt auf dich! Lauf!",
		hit = "Zeus hat dich getroffen! Du verlierst 30 % Leben.",
		color = rgb(255, 225, 90),
	},
	medieval = {
		radius = 5.5,
		warning = 1.8,
		damage = 0.2,
		interval = 0.5,
		reach = 700,
		alarm = "PFEILE! Weg hier!",
		hit = "Ein Pfeil hat dich getroffen! Du verlierst 20 % Leben.",
		color = rgb(255, 80, 60),
	},
	dino = {
		radius = 8,
		warning = 2,
		damage = 0.3,
		interval = 0.55,
		reach = 0,
		slant = Vector3.new(150, 210, -90),
		alarm = "METEORIT! Lauf weg!",
		hit = "Ein Meteorit hat dich getroffen! Du verlierst 30 % Leben.",
		color = rgb(255, 120, 40),
	},
}

local ROVERS: { [string]: Rover } = {
	desert = {
		kinds = { "tornado" },
		count = 9,
		speed = 15,
		radius = 6,
		damage = 0.2,
		push = 45,
		lift = 55,
		hit = "Ein Sand-Tornado hat dich erwischt! Du verlierst 20 % Leben.",
	},
	horror = {
		kinds = { "pumpkin", "cursed" },
		count = 7,
		speed = 30,
		radius = 5,
		damage = 0.2,
		push = 48,
		lift = 30,
		hit = "Ein Riesen-Kürbis hat dich überrollt! Du verlierst 20 % Leben.",
	},
}

-- `damage` is the share of the full health for every second on that ground.
local ZONES: { [string]: Zone } = {
	magma = { damage = 0.2, alarm = "LAVA! Lauf schnell heraus!", color = rgb(255, 60, 10) },
	ice = { damage = 0.15, alarm = "EISKALT! Raus aus dem Fluss!", color = rgb(90, 200, 255) },
	-- In the ghost hour outside of the light, see GhostHour.
	horror = {
		damage = 0.13,
		alarm = "SCHATTENHÄNDE! Lauf ins Licht!",
		color = rgb(90, 30, 160),
	},
	jungle = {
		damage = 0.2,
		alarm = "PIRANHAS! Raus aus dem Teich!",
		color = rgb(255, 70, 40),
	},
	shadow = {
		damage = 0.18,
		alarm = "SCHATTEN-ENERGIE! Raus aus dem Nebel!",
		color = rgb(140, 40, 230),
	},
}

return table.freeze({ STRIKES = STRIKES, ROVERS = ROVERS, ZONES = ZONES })
