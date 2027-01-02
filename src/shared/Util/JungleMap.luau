--!strict
-- Map of the jungle planet for server and clients, see MapKit; the things are in JungleThings.

local JungleThings = require(script.Parent.JungleThings)
local MapKit = require(script.Parent.MapKit)
local WorldSize = require(script.Parent.WorldSize)

local v = MapKit.v
local RADIUS = WorldSize.radius("jungle")

local solids: { MapKit.Circle } = {}
local throwers: { Vector3 } = {}
for _, tree in JungleThings.TREES do
	table.insert(solids, { at = tree.at, radius = tree.radius })
	table.insert(throwers, JungleThings.perch(tree) * JungleThings.HAND)
end
for _, thing in JungleThings.OBSTACLES do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, log in JungleThings.LOGS do
	local left, right = JungleThings.logFeet(log)
	table.insert(solids, { at = left, radius = log.radius })
	table.insert(solids, { at = right, radius = log.radius })
end

for _, tree in JungleThings.RIM_TREES do
	table.insert(solids, { at = tree.at, radius = 4 })
end
-- Creatures know better than to walk into them, players do not.
local PONDS: { MapKit.Circle } = JungleThings.PONDS
for _, pond in PONDS do
	table.insert(solids, { at = pond.at, radius = pond.radius + 2 })
end

local base = MapKit.new({
	origin = Vector3.new(-6000, 0, 0),
	radius = RADIUS,
	landmark = { at = v(0, -(RADIUS + 58)), radius = 136 }, -- the temple
	solids = solids,
	hills = {
		{ at = v(-104, 142), radius = 22, layers = 5 },
		{ at = v(96, 118), radius = 22, layers = 5 },
		{ at = v(-172, 54), radius = 18, layers = 4 },
		{ at = v(236, 116), radius = 18, layers = 4 },
		{ at = v(84, 6), radius = 24, layers = 5 },
		{ at = v(-154, 6), radius = 22, layers = 5 },
		{ at = v(248, -20), radius = 20, layers = 4 },
		{ at = v(-88, -86), radius = 24, layers = 5 },
		{ at = v(-204, -132), radius = 22, layers = 5 },
		{ at = v(226, -124), radius = 22, layers = 5 },
		{ at = v(122, -146), radius = 20, layers = 4 },
		{ at = v(-262, -86), radius = 16, layers = 4 },
		{ at = v(158, 250), radius = 18, layers = 4 },
	},
	-- Harmless ponds.
	soft = {
		{ at = v(0, -224), radius = 26 },
		{ at = v(-10, 52), radius = 26 },
		{ at = v(156, 154), radius = 24 },
	},
	throwers = throwers,
})

local SAFE_FEET = 1 -- feet above this height are in the air

-- Do these feet, as an offset from the planet, stand in the water of the piranhas?
local function touchesPond(feet: Vector3): boolean
	if feet.Y >= SAFE_FEET then
		return false
	end
	local point = v(feet.X, feet.Z)
	for _, pond in PONDS do
		if (point - pond.at).Magnitude <= pond.radius then
			return true
		end
	end
	return false
end

return table.freeze({
	ORIGIN = base.ORIGIN,
	RADIUS = base.RADIUS,
	LANDING = base.LANDING,
	SAFE_CENTRE = base.SAFE_CENTRE,
	SAFE_RADIUS = base.SAFE_RADIUS,
	LANDMARK = base.LANDMARK,
	SOLIDS = base.SOLIDS,
	HILLS = base.HILLS,
	SOFT = base.SOFT,
	THROWERS = base.THROWERS,
	isBlocked = base.isBlocked,
	heightAt = base.heightAt,
	isSafe = base.isSafe,
	isFree = base.isFree,
	PONDS = PONDS,
	touchesPond = touchesPond,
})
