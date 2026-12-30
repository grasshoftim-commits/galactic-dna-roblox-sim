--!strict
-- Map of the jungle planet for server and clients, see MapKit; the things are in JungleThings.

local JungleThings = require(script.Parent.JungleThings)
local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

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

local JungleMap = MapKit.new({
	origin = Vector3.new(-6000, 0, 0),
	radius = 330,
	landmark = { at = v(0, -388), radius = 136 }, -- the temple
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
	-- Ponds.
	soft = {
		{ at = v(0, -226), radius = 26 },
		{ at = v(-10, 52), radius = 26 },
		{ at = v(156, 154), radius = 24 },
		{ at = v(-160, -178), radius = 22 },
		{ at = v(-236, 180), radius = 14 },
	},
	throwers = throwers,
})

return JungleMap
