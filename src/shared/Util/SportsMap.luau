--!strict
-- Map of the sports planet: where goals, hoops, courts, floodlights and hills are, see MapKit. The
-- server builds the planet from it. Between two solid things there is always room for a rolling ball.

local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

export type Kind =
	"hoop"
	| "mast"
	| "podium"
	| "ring"
	| "diving"
	| "halfpipe"
	| "racket"
	| "pins"
	| "barbell"
	| "football"
	| "basketball"
	| "kart"
	| "sneaker"
	| "umpire"
-- `turn` is the direction something looks to, in degrees; 0 is away from the landing zone.
export type Thing = { kind: Kind, at: Vector3, radius: number, height: number, turn: number }
-- Painted on the ground: middle, width along X and length along Z.
export type Court = { at: Vector3, width: number, length: number }

local ORIGIN = Vector3.new(-12000, 0, 0)
local RADIUS = 330

local THINGS: { Thing } = {
	{ kind = "hoop", at = v(-165, 121), radius = 4, height = 38, turn = 0 },
	{ kind = "hoop", at = v(-165, -1), radius = 4, height = 38, turn = 180 },
	{ kind = "hoop", at = v(-56, -200), radius = 4, height = 34, turn = -90 },
	{ kind = "hoop", at = v(56, -200), radius = 4, height = 34, turn = 90 },
	{ kind = "mast", at = v(-116, 200), radius = 5, height = 92, turn = -40 },
	{ kind = "mast", at = v(116, 200), radius = 5, height = 92, turn = 40 },
	{ kind = "mast", at = v(-218, -18), radius = 5, height = 92, turn = -95 },
	{ kind = "mast", at = v(218, -18), radius = 5, height = 92, turn = 95 },
	{ kind = "mast", at = v(-112, -82), radius = 5, height = 92, turn = -130 },
	{ kind = "mast", at = v(112, -82), radius = 5, height = 92, turn = 130 },
	{ kind = "podium", at = v(0, -128), radius = 21, height = 15, turn = 180 },
	{ kind = "ring", at = v(166, -96), radius = 27, height = 15, turn = 0 },
	{ kind = "diving", at = v(-165, -162), radius = 10, height = 44, turn = 180 },
	{ kind = "halfpipe", at = v(-232, 158), radius = 25, height = 18, turn = 55 },
	{ kind = "racket", at = v(244, 126), radius = 10, height = 58, turn = 120 },
	{ kind = "pins", at = v(-256, -66), radius = 14, height = 26, turn = 0 },
	{ kind = "barbell", at = v(252, -84), radius = 18, height = 26, turn = 30 },
	{ kind = "football", at = v(200, 192), radius = 17, height = 38, turn = 0 },
	{ kind = "basketball", at = v(-184, 220), radius = 16, height = 36, turn = 0 },
	{ kind = "kart", at = v(262, 58), radius = 9, height = 8, turn = 10 },
	{ kind = "kart", at = v(274, 22), radius = 9, height = 8, turn = -8 },
	{ kind = "sneaker", at = v(-268, 10), radius = 15, height = 20, turn = -70 },
	{ kind = "umpire", at = v(208, 60), radius = 4, height = 18, turn = 90 },
}

-- Goals of the football pitch; a player walks through the net, only the posts are solid.
local PITCH: Court = { at = v(0, 90), width = 100, length = 150 }
local GOAL = { width = 54, height = 23, depth = 13, post = 1.4 }
-- The running track around the pitch: two half circles and what lies between them.
local TRACK = { at = v(0, 90), half = 50, inner = 66, outer = 90 }
local COURTS: { Court } = {
	{ at = v(-165, 60), width = 64, length = 112 },
	{ at = v(0, -200), width = 104, length = 58 },
}
local TENNIS: Court = { at = v(166, 60), width = 62, length = 112 }
local POOL: Court = { at = v(-165, -98), width = 62, length = 100 }
local ARCH = { at = v(0, 236), half = 46, height = 46, radius = 5 } -- the first thing one sees
local STADIUM: MapKit.Circle = { at = v(0, -388), radius = 136 }

local solids: { MapKit.Circle } = {}
local function solid(at: Vector3, radius: number)
	table.insert(solids, { at = at, radius = radius })
end
for _, thing in THINGS do
	solid(thing.at, thing.radius)
end
for _, side in { -1, 1 } do
	solid(ARCH.at + v(side * ARCH.half, 0), ARCH.radius)
	for _, front in { -1, 1 } do
		solid(PITCH.at + v(side * GOAL.width / 2, front * PITCH.length / 2), 2.5)
	end
end
for i = -3, 3 do -- the net
	solid(TENNIS.at + v(i * 10, 0), 5)
end

-- Courts as rows of circles, so that nothing small lies around on them.
local soft: { MapKit.Circle } = {}
local function cover(court: Court)
	local radius = math.min(court.width, court.length) / 2 + 6
	local reach = math.max(court.width, court.length) / 2 - radius + 8
	local along = if court.length > court.width then v(0, 1) else v(1, 0)
	for i = -1, 1 do
		table.insert(soft, { at = court.at + along * reach * i, radius = radius })
	end
end
cover(COURTS[1])
cover(COURTS[2])
cover(TENNIS)
cover(POOL)
for i = -1, 1 do
	table.insert(soft, { at = TRACK.at + v(0, i * TRACK.half), radius = TRACK.outer + 3 })
end

local base = MapKit.new({
	origin = ORIGIN,
	radius = RADIUS,
	landmark = STADIUM,
	solids = solids,
	soft = soft,
	-- Golf greens with a flag on top.
	hills = {
		{ at = v(-248, 78), radius = 22, layers = 5 },
		{ at = v(-72, -84), radius = 21, layers = 5 },
		{ at = v(72, -84), radius = 21, layers = 5 },
		{ at = v(-116, -212), radius = 25, layers = 6 },
		{ at = v(116, -212), radius = 25, layers = 6 },
		{ at = v(222, -150), radius = 25, layers = 6 },
		{ at = v(-234, -140), radius = 23, layers = 5 },
		{ at = v(132, 240), radius = 20, layers = 4 },
		{ at = v(-122, 248), radius = 18, layers = 4 },
	},
})

return table.freeze({
	ORIGIN = base.ORIGIN,
	RADIUS = base.RADIUS,
	LANDING = base.LANDING,
	HILLS = base.HILLS,
	isBlocked = base.isBlocked,
	heightAt = base.heightAt,
	isSafe = base.isSafe,
	isFree = base.isFree,
	STADIUM = STADIUM,
	THINGS = THINGS,
	PITCH = PITCH,
	GOAL = GOAL,
	TRACK = TRACK,
	COURTS = COURTS,
	TENNIS = TENNIS,
	POOL = POOL,
	ARCH = ARCH,
})
