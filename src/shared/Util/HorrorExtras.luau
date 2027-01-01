--!strict
-- More solid things of the horror planet: the anchor of the ghost ship, bony hands, a cobweb, old
-- coffins, the ghost train, a giant jack-in-the-box and the hut of the witch. HorrorMap lists them as solids, HorrorWonders builds them.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind = "anchor" | "hand" | "web" | "coffins" | "ghosttrain" | "jackbox" | "witchhut"
-- `turn` as in HorrorMap: 0 looks away from the landing zone.
export type Extra = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }

local EXTRAS: { Extra } = {
	{ kind = "anchor", at = v(-201, -154), radius = 5, height = 12, turn = 20 },
	{ kind = "hand", at = v(-63, 88), radius = 7, height = 24, turn = 200 },
	{ kind = "hand", at = v(176, 6), radius = 7, height = 28, turn = 150 },
	{ kind = "web", at = v(-92, -33), radius = 12, height = 26, turn = 200 },
	{ kind = "coffins", at = v(-171, -222), radius = 8, height = 8, turn = 215 },
	{ kind = "ghosttrain", at = v(169, 56), radius = 20, height = 40, turn = 125 },
	{ kind = "jackbox", at = v(107, 56), radius = 11, height = 42, turn = 135 },
	{ kind = "witchhut", at = v(-144, 207), radius = 9, height = 48, turn = -120 },
	{ kind = "web", at = v(58, -152), radius = 12, height = 26, turn = 190 },
	{ kind = "coffins", at = v(163, -206), radius = 8, height = 8, turn = 160 },
	{ kind = "hand", at = v(-258, -12), radius = 7, height = 26, turn = -110 },
}

return EXTRAS
