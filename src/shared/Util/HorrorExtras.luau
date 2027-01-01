--!strict
-- More solid things of the horror planet: the anchor of the ghost ship, bony hands, a cobweb, old
-- coffins, the ghost train, a giant jack-in-the-box and the hut of the witch. HorrorMap lists them as solids, HorrorWonders builds them.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind = "anchor" | "hand" | "web" | "coffins" | "ghosttrain" | "jackbox" | "witchhut"
-- `turn` as in HorrorMap: 0 looks away from the landing zone.
export type Extra = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }

local EXTRAS: { Extra } = {
	{ kind = "anchor", at = v(-192, -147), radius = 5, height = 12, turn = 20 },
	{ kind = "hand", at = v(-60, 84), radius = 7, height = 24, turn = 200 },
	{ kind = "hand", at = v(168, 6), radius = 7, height = 28, turn = 150 },
	{ kind = "web", at = v(-88, -32), radius = 12, height = 26, turn = 200 },
	{ kind = "coffins", at = v(-164, -212), radius = 8, height = 8, turn = 215 },
	{ kind = "ghosttrain", at = v(162, 54), radius = 20, height = 40, turn = 125 },
	{ kind = "jackbox", at = v(102, 54), radius = 11, height = 42, turn = 135 },
	{ kind = "witchhut", at = v(-138, 198), radius = 9, height = 48, turn = -120 },
}

return EXTRAS
