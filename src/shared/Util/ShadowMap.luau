--!strict
-- Map of the shadow planet: where its large things are, see MapKit. The server builds the planet
-- from it and lets creatures walk around the obstacles.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind =
	"obelisk"
	| "tree"
	| "eye"
	| "hand"
	| "ruin"
	| "floater"
	| "heart"
	| "mirror"
	| "crystals"
	| "clock"
	| "lantern"
	| "brazier"
	| "tentacle"
	| "stairs"
	| "books"
	| "chess"
	| "mask"
	| "cage"
	| "cube"
	| "whale"
	| "hourglass"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- `span` lies between the middles of its two feet, `radius` is the size of a foot.
export type Portal = { at: Vector3, span: number, height: number, radius: number, turn: number }

-- Dark violet fog on the ground: shadow energy that eats life.
local FOGS: { MapKit.Circle } = {
	{ at = v(-34, 146), radius = 9 },
	{ at = v(48, 132), radius = 10 },
	{ at = v(-92, 60), radius = 12 },
	{ at = v(44, 66), radius = 9 },
	{ at = v(164, 116), radius = 11 },
	{ at = v(-168, 146), radius = 10 },
	{ at = v(-226, 46), radius = 11 },
	{ at = v(236, 66), radius = 10 },
	{ at = v(118, 14), radius = 12 },
	{ at = v(-42, -28), radius = 11 },
	{ at = v(-196, -14), radius = 11 },
	{ at = v(56, -26), radius = 9 },
	{ at = v(0, -116), radius = 11 },
	{ at = v(-138, -150), radius = 11 },
	{ at = v(226, -62), radius = 12 },
	{ at = v(136, -168), radius = 10 },
	{ at = v(-50, -186), radius = 12 },
	{ at = v(62, -196), radius = 11 },
	{ at = v(-268, -96), radius = 9 },
	{ at = v(150, 224), radius = 7 },
}

local THINGS: { Thing } = {
	{ kind = "obelisk", at = v(-38, 206), radius = 6, height = 40, turn = 160 },
	{ kind = "obelisk", at = v(38, 206), radius = 6, height = 36, turn = 200 },
	{ kind = "obelisk", at = v(-120, 6), radius = 6, height = 48, turn = 130 },
	{ kind = "obelisk", at = v(262, -26), radius = 6, height = 50, turn = 230 },
	{ kind = "eye", at = v(-124, 158), radius = 16, height = 30, turn = 160 },
	{ kind = "eye", at = v(-172, -206), radius = 17, height = 38, turn = 145 },
	{ kind = "eye", at = v(170, 58), radius = 14, height = 28, turn = 220 },
	{ kind = "hand", at = v(114, 170), radius = 13, height = 40, turn = 200 },
	{ kind = "hand", at = v(-222, -136), radius = 13, height = 44, turn = 130 },
	{ kind = "ruin", at = v(-212, 104), radius = 17, height = 42, turn = 125 },
	{ kind = "ruin", at = v(176, -206), radius = 17, height = 48, turn = 215 },
	{ kind = "floater", at = v(218, 122), radius = 12, height = 66, turn = 30 },
	{ kind = "floater", at = v(-264, -34), radius = 13, height = 80, turn = 80 },
	{ kind = "floater", at = v(264, -108), radius = 13, height = 86, turn = 150 },
	{ kind = "heart", at = v(0, 28), radius = 18, height = 52, turn = 0 },
	{ kind = "mirror", at = v(96, -44), radius = 9, height = 36, turn = 215 },
	{ kind = "mirror", at = v(-88, 108), radius = 8, height = 28, turn = 150 },
	{ kind = "crystals", at = v(-96, -132), radius = 13, height = 48, turn = 20 },
	{ kind = "crystals", at = v(98, -132), radius = 13, height = 52, turn = 50 },
	{ kind = "crystals", at = v(290, 26), radius = 14, height = 54, turn = 80 },
	{ kind = "crystals", at = v(-290, 26), radius = 13, height = 46, turn = 130 },
	{ kind = "crystals", at = v(-190, 214), radius = 11, height = 30, turn = 70 },
	{ kind = "clock", at = v(-146, 76), radius = 10, height = 52, turn = 150 },
	{ kind = "tree", at = v(-74, 184), radius = 6, height = 32, turn = 0 },
	{ kind = "tree", at = v(80, 100), radius = 6, height = 36, turn = 70 },
	{ kind = "tree", at = v(196, 196), radius = 7, height = 34, turn = 140 },
	{ kind = "tree", at = v(-252, 156), radius = 7, height = 38, turn = 200 },
	{ kind = "tree", at = v(-168, 34), radius = 6, height = 36, turn = 260 },
	{ kind = "tree", at = v(146, -20), radius = 6, height = 38, turn = 320 },
	{ kind = "tree", at = v(-64, -100), radius = 6, height = 34, turn = 30 },
	{ kind = "tree", at = v(60, -92), radius = 6, height = 38, turn = 110 },
	{ kind = "tree", at = v(226, -160), radius = 7, height = 44, turn = 190 },
	{ kind = "tree", at = v(-222, -78), radius = 6, height = 40, turn = 280 },
	{ kind = "tree", at = v(272, 82), radius = 6, height = 34, turn = 10 },
	{ kind = "brazier", at = v(-46, -226), radius = 4, height = 17, turn = 0 },
	{ kind = "brazier", at = v(46, -226), radius = 4, height = 17, turn = 0 },
	{ kind = "tentacle", at = v(-50, 104), radius = 8, height = 46, turn = 160 },
	{ kind = "tentacle", at = v(142, -62), radius = 9, height = 58, turn = 320 },
	{ kind = "stairs", at = v(120, 128), radius = 10, height = 34, turn = 160 },
	{ kind = "books", at = v(76, 150), radius = 8, height = 16, turn = 155 },
	{ kind = "books", at = v(-90, -18), radius = 8, height = 16, turn = 200 },
	{ kind = "chess", at = v(64, 230), radius = 12, height = 18, turn = 160 },
	{ kind = "mask", at = v(-64, 236), radius = 8, height = 17, turn = 200 },
	{ kind = "cage", at = v(-30, 6), radius = 4, height = 20, turn = 270 },
	{ kind = "cage", at = v(168, 164), radius = 4, height = 20, turn = 140 },
	{ kind = "cube", at = v(-102, -240), radius = 12, height = 40, turn = 150 },
	{ kind = "whale", at = v(-210, 162), radius = 14, height = 41, turn = 200 },
	{ kind = "hourglass", at = v(240, 24), radius = 10, height = 48, turn = 250 },
}
-- Crooked lanterns along the way to the citadel.
for index, z in { 124, 74, -30, -78, -146, -192 } do
	for _, side in { -1, 1 } do
		table.insert(THINGS, {
			kind = "lantern" :: Kind,
			at = v(side * 23, z),
			radius = 2.4,
			height = 18,
			turn = index * 50 + side * 20,
		})
	end
end

-- The first one is two huge thorns that frame the view from the rockets to the citadel, the others
-- are broken rings.
local PORTALS: { Portal } = {
	{ at = v(0, 172), span = 96, height = 66, radius = 8, turn = 0 },
	{ at = v(-168, -84), span = 40, height = 42, radius = 6, turn = 30 },
	{ at = v(192, -8), span = 40, height = 42, radius = 6, turn = -45 },
}

-- Middles of the two feet of a portal.
local function portalFeet(portal: Portal): (Vector3, Vector3)
	local side = CFrame.Angles(0, math.rad(portal.turn), 0).RightVector * portal.span / 2
	return portal.at - side, portal.at + side
end

local solids: { MapKit.Circle } = {}
for _, thing in THINGS do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, portal in PORTALS do
	local left, right = portalFeet(portal)
	table.insert(solids, { at = left, radius = portal.radius })
	table.insert(solids, { at = right, radius = portal.radius })
end

local map = MapKit.new({
	origin = Vector3.new(12000, 0, 12000),
	radius = 330,
	landmark = { at = v(0, -388), radius = 136 }, -- the citadel grows out of the rim
	solids = solids,
	hills = {
		{ at = v(-64, 20), radius = 20, layers = 5 },
		{ at = v(82, 34), radius = 18, layers = 4 },
		{ at = v(118, 74), radius = 19, layers = 5 },
		{ at = v(-262, 74), radius = 20, layers = 5 },
		{ at = v(-122, -56), radius = 24, layers = 5 },
		{ at = v(176, -110), radius = 26, layers = 6 },
		{ at = v(-96, -182), radius = 20, layers = 5 },
		{ at = v(98, -186), radius = 21, layers = 5 },
		{ at = v(-116, 222), radius = 19, layers = 4 },
		{ at = v(108, 232), radius = 19, layers = 4 },
		{ at = v(262, 158), radius = 18, layers = 4 },
	},
	soft = FOGS,
})

-- Do these feet, as an offset from the planet, stand in the fog?
local function touchesFog(feet: Vector3): boolean
	if feet.Y > 4 then
		return false
	end
	local point = Vector3.new(feet.X, 0, feet.Z)
	for _, fog in FOGS do
		if (point - fog.at).Magnitude <= fog.radius then
			return true
		end
	end
	return false
end

return table.freeze({
	map = map,
	FOGS = FOGS,
	touchesFog = touchesFog,
	THINGS = THINGS,
	PORTALS = PORTALS,
	portalFeet = portalFeet,
})
