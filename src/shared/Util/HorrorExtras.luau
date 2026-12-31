--!strict
-- More solid things of the horror planet: the anchor of the ghost ship, bony hands, a cobweb and
-- old coffins. HorrorMap lists them as solids, HorrorWonders builds them.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind = "anchor" | "hand" | "web" | "coffins"
-- `turn` as in HorrorMap: 0 looks away from the landing zone.
export type Extra = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }

local EXTRAS: { Extra } = {
	{ kind = "anchor", at = v(-192, -147), radius = 5, height = 12, turn = 20 },
	{ kind = "hand", at = v(-60, 84), radius = 7, height = 24, turn = 200 },
	{ kind = "hand", at = v(168, 6), radius = 7, height = 28, turn = 150 },
	{ kind = "web", at = v(-88, -32), radius = 12, height = 26, turn = 200 },
	{ kind = "coffins", at = v(-164, -212), radius = 8, height = 8, turn = 215 },
}

return EXTRAS
