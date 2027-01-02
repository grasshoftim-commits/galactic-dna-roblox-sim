--!strict
-- More solid things of the horror planet: the anchor of the ghost ship, old coffins and the hut of the
-- witch. HorrorMap lists them as solids, HorrorWonders builds them.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind = "anchor" | "coffins" | "witchhut"
-- `turn` as in HorrorMap: 0 looks away from the landing zone.
export type Extra = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }

local EXTRAS: { Extra } = {
	{ kind = "anchor", at = v(-201, -154), radius = 5, height = 12, turn = 20 },
	{ kind = "coffins", at = v(-171, -222), radius = 8, height = 8, turn = 215 },
	{ kind = "witchhut", at = v(-144, 207), radius = 9, height = 48, turn = -120 },
	{ kind = "coffins", at = v(163, -206), radius = 8, height = 8, turn = 160 },
}

return EXTRAS
