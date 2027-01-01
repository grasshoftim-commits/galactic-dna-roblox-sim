--!strict
-- Map of the shadow planet: where its large things are, see MapKit. The server builds the planet
-- from it and lets creatures walk around the obstacles.

local MapKit = require(script.Parent.MapKit)
local WorldSize = require(script.Parent.WorldSize)

local v = MapKit.v

local RADIUS = WorldSize.radius("shadow")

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
	| "throne"
	| "orrery"
	| "moth"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- `span` lies between the middles of its two feet, `radius` is the size of a foot.
export type Portal = { at: Vector3, span: number, height: number, radius: number, turn: number }

-- Dark violet fog on the ground: shadow energy that eats life.
local FOGS: { MapKit.Circle } = {
	{ at = v(-41, 177), radius = 9 },
	{ at = v(58, 160), radius = 10 },
	{ at = v(-111, 73), radius = 12 },
	{ at = v(53, 80), radius = 9 },
	{ at = v(198, 140), radius = 11 },
	{ at = v(-203, 177), radius = 10 },
	{ at = v(-273, 56), radius = 11 },
	{ at = v(285, 80), radius = 10 },
	{ at = v(143, 17), radius = 12 },
	{ at = v(-51, -34), radius = 11 },
	{ at = v(-237, -17), radius = 11 },
	{ at = v(68, -31), radius = 9 },
	{ at = v(0, -140), radius = 11 },
	{ at = v(-167, -181), radius = 11 },
	{ at = v(273, -75), radius = 12 },
	{ at = v(164, -203), radius = 10 },
	{ at = v(-60, -225), radius = 12 },
	{ at = v(75, -237), radius = 11 },
	{ at = v(-324, -116), radius = 9 },
	{ at = v(181, 271), radius = 7 },
	{ at = v(-215, -152), radius = 9 },
	{ at = v(-300, -76), radius = 9 },
	{ at = v(232, 34), radius = 10 },
	{ at = v(-150, 148), radius = 10 },
	{ at = v(252, -166), radius = 10 },
}

local THINGS: { Thing } = {
	{ kind = "obelisk", at = v(-46, 249), radius = 6, height = 40, turn = 160 },
	{ kind = "obelisk", at = v(46, 249), radius = 6, height = 36, turn = 200 },
	{ kind = "obelisk", at = v(-145, 7), radius = 6, height = 48, turn = 130 },
	{ kind = "obelisk", at = v(317, -31), radius = 6, height = 50, turn = 230 },
	{ kind = "eye", at = v(-150, 191), radius = 16, height = 30, turn = 160 },
	{ kind = "eye", at = v(-208, -249), radius = 17, height = 38, turn = 145 },
	{ kind = "eye", at = v(206, 70), radius = 14, height = 28, turn = 220 },
	{ kind = "hand", at = v(138, 206), radius = 13, height = 40, turn = 200 },
	{ kind = "hand", at = v(-268, -164), radius = 13, height = 44, turn = 130 },
	{ kind = "ruin", at = v(-256, 126), radius = 17, height = 42, turn = 125 },
	{ kind = "ruin", at = v(213, -249), radius = 17, height = 48, turn = 215 },
	{ kind = "floater", at = v(264, 148), radius = 12, height = 66, turn = 30 },
	{ kind = "floater", at = v(-319, -41), radius = 13, height = 80, turn = 80 },
	{ kind = "floater", at = v(319, -131), radius = 13, height = 86, turn = 150 },
	{ kind = "heart", at = v(0, 34), radius = 18, height = 52, turn = 0 },
	{ kind = "mirror", at = v(116, -53), radius = 9, height = 36, turn = 215 },
	{ kind = "mirror", at = v(-106, 131), radius = 8, height = 28, turn = 150 },
	{ kind = "crystals", at = v(-116, -160), radius = 13, height = 48, turn = 20 },
	{ kind = "crystals", at = v(118, -160), radius = 13, height = 52, turn = 50 },
	{ kind = "crystals", at = v(351, 31), radius = 14, height = 54, turn = 80 },
	{ kind = "crystals", at = v(-351, 31), radius = 13, height = 46, turn = 130 },
	{ kind = "crystals", at = v(-230, 259), radius = 11, height = 30, turn = 70 },
	{ kind = "clock", at = v(-177, 92), radius = 10, height = 52, turn = 150 },
	{ kind = "tree", at = v(-89, 222), radius = 6, height = 32, turn = 0 },
	{ kind = "tree", at = v(97, 121), radius = 6, height = 36, turn = 70 },
	{ kind = "tree", at = v(237, 237), radius = 7, height = 34, turn = 140 },
	{ kind = "tree", at = v(-305, 189), radius = 7, height = 38, turn = 200 },
	{ kind = "tree", at = v(-203, 41), radius = 6, height = 36, turn = 260 },
	{ kind = "tree", at = v(177, -24), radius = 6, height = 38, turn = 320 },
	{ kind = "tree", at = v(-77, -121), radius = 6, height = 34, turn = 30 },
	{ kind = "tree", at = v(73, -111), radius = 6, height = 38, turn = 110 },
	{ kind = "tree", at = v(273, -193), radius = 7, height = 44, turn = 190 },
	{ kind = "tree", at = v(-268, -94), radius = 6, height = 40, turn = 280 },
	{ kind = "tree", at = v(329, 99), radius = 6, height = 34, turn = 10 },
	{ kind = "brazier", at = v(-46, 104 - RADIUS), radius = 4, height = 17, turn = 0 },
	{ kind = "brazier", at = v(46, 104 - RADIUS), radius = 4, height = 17, turn = 0 },
	{ kind = "tentacle", at = v(-60, 126), radius = 8, height = 46, turn = 160 },
	{ kind = "tentacle", at = v(172, -75), radius = 9, height = 58, turn = 320 },
	{ kind = "stairs", at = v(145, 155), radius = 10, height = 34, turn = 160 },
	{ kind = "books", at = v(92, 181), radius = 8, height = 16, turn = 155 },
	{ kind = "books", at = v(-109, -22), radius = 8, height = 16, turn = 200 },
	{ kind = "chess", at = v(77, 278), radius = 12, height = 18, turn = 160 },
	{ kind = "mask", at = v(-77, 285), radius = 8, height = 17, turn = 200 },
	{ kind = "cage", at = v(-36, 7), radius = 4, height = 20, turn = 270 },
	{ kind = "cage", at = v(203, 198), radius = 4, height = 20, turn = 140 },
	{ kind = "cube", at = v(-123, -290), radius = 12, height = 40, turn = 150 },
	{ kind = "whale", at = v(-254, 196), radius = 14, height = 41, turn = 200 },
	{ kind = "hourglass", at = v(290, 29), radius = 10, height = 48, turn = 250 },
	-- The court of the empty throne, right of the citadel.
	{ kind = "throne", at = v(125, -292), radius = 13, height = 46, turn = 180 },
	{ kind = "obelisk", at = v(90, -272), radius = 6, height = 38, turn = 170 },
	{ kind = "obelisk", at = v(163, -280), radius = 6, height = 44, turn = 200 },
	{ kind = "mask", at = v(66, -182), radius = 8, height = 17, turn = 190 },
	{ kind = "tree", at = v(50, -212), radius = 6, height = 34, turn = 40 },
	-- The observatory in the west: somebody has watched the sky of a lost world from here.
	{ kind = "orrery", at = v(-262, 18), radius = 12, height = 44, turn = 120 },
	{ kind = "stairs", at = v(-205, -14), radius = 10, height = 34, turn = 110 },
	{ kind = "books", at = v(-232, 52), radius = 8, height = 16, turn = 130 },
	{ kind = "tree", at = v(-85, -66), radius = 6, height = 36, turn = 210 },
	-- Where the moth drinks, and the grove around it.
	{ kind = "moth", at = v(-205, -194), radius = 11, height = 38, turn = 150 },
	{ kind = "tree", at = v(-188, -150), radius = 6, height = 38, turn = 60 },
	{ kind = "tree", at = v(-165, -222), radius = 7, height = 42, turn = 300 },
	{ kind = "books", at = v(-166, -254), radius = 8, height = 16, turn = 160 },
	{ kind = "obelisk", at = v(-300, -112), radius = 6, height = 46, turn = 120 },
	{ kind = "tentacle", at = v(-66, -188), radius = 8, height = 50, turn = 150 },
	{ kind = "cage", at = v(-118, -112), radius = 4, height = 20, turn = 150 },
	-- The eastern ruins: time, hands and crystals around the third portal.
	{ kind = "clock", at = v(247, -62), radius = 10, height = 48, turn = 230 },
	{ kind = "hand", at = v(288, -103), radius = 13, height = 42, turn = 235 },
	{ kind = "stairs", at = v(163, -170), radius = 10, height = 36, turn = 215 },
	{ kind = "tree", at = v(194, -188), radius = 6, height = 40, turn = 170 },
	{ kind = "cube", at = v(88, -6), radius = 12, height = 38, turn = 220 },
	{ kind = "tree", at = v(172, 38), radius = 6, height = 34, turn = 250 },
	{ kind = "mask", at = v(224, 114), radius = 8, height = 17, turn = 230 },
	{ kind = "crystals", at = v(256, 98), radius = 11, height = 38, turn = 15 },
	-- The garden in the south-west, where the lost things end up.
	{ kind = "mirror", at = v(-194, 148), radius = 9, height = 34, turn = 145 },
	{ kind = "books", at = v(-188, 206), radius = 8, height = 16, turn = 150 },
	{ kind = "tree", at = v(-178, 236), radius = 6, height = 34, turn = 90 },
	{ kind = "hourglass", at = v(-137, 50), radius = 10, height = 44, turn = 140 },
	{ kind = "cage", at = v(-76, 78), radius = 4, height = 20, turn = 160 },
	{ kind = "tree", at = v(-84, 172), radius = 6, height = 32, turn = 120 },
	-- Near the rockets.
	{ kind = "moth", at = v(203, 292), radius = 11, height = 34, turn = 210 },
	{ kind = "obelisk", at = v(158, 243), radius = 6, height = 36, turn = 205 },
	{ kind = "cage", at = v(107, 241), radius = 4, height = 20, turn = 200 },
	{ kind = "tree", at = v(262, 203), radius = 6, height = 36, turn = 20 },
	{ kind = "tree", at = v(-110, 311), radius = 6, height = 30, turn = 240 },
	{ kind = "tree", at = v(100, 322), radius = 6, height = 32, turn = 330 },
	{ kind = "tree", at = v(78, 84), radius = 6, height = 34, turn = 190 },
	{ kind = "obelisk", at = v(56, 125), radius = 6, height = 38, turn = 200 },
}
-- Crooked lanterns along the way to the citadel.
for index, z in { 262, 156, 96, -28, -78, -132, -186, -240 } do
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
	{ at = v(0, 208), span = 96, height = 66, radius = 8, turn = 0 },
	{ at = v(-203, -102), span = 40, height = 42, radius = 6, turn = 30 },
	{ at = v(232, -10), span = 40, height = 42, radius = 6, turn = -45 },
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
	radius = RADIUS,
	landmark = { at = v(0, -(RADIUS + 58)), radius = 136 }, -- the citadel grows out of the rim
	solids = solids,
	hills = {
		{ at = v(-77, 24), radius = 20, layers = 5 },
		{ at = v(99, 41), radius = 18, layers = 4 },
		{ at = v(143, 89), radius = 19, layers = 5 },
		{ at = v(-317, 89), radius = 20, layers = 5 },
		{ at = v(-148, -68), radius = 24, layers = 5 },
		{ at = v(213, -133), radius = 26, layers = 6 },
		{ at = v(-116, -220), radius = 20, layers = 5 },
		{ at = v(118, -225), radius = 21, layers = 5 },
		{ at = v(-140, 268), radius = 19, layers = 4 },
		{ at = v(131, 281), radius = 19, layers = 4 },
		{ at = v(312, 189), radius = 17, layers = 4 },
		{ at = v(-302, -4), radius = 17, layers = 4 },
		{ at = v(265, -234), radius = 15, layers = 4 },
		{ at = v(-276, 233), radius = 15, layers = 3 },
		{ at = v(-317, -190), radius = 12, layers = 3 },
		{ at = v(75, -66), radius = 14, layers = 4 },
		{ at = v(330, -70), radius = 15, layers = 4 },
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
