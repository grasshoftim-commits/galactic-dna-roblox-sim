--!strict
-- Map of the dinosaur planet for server and clients, see MapKit; the things are in DinoThings.

local DinoThings = require(script.Parent.DinoThings)
local MapKit = require(script.Parent.MapKit)
local WorldSize = require(script.Parent.WorldSize)

local v = MapKit.v
local RADIUS = WorldSize.radius("dino")

local solids: { MapKit.Circle } = {}
for _, thing in DinoThings.OBSTACLES do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, rib in DinoThings.RIBS do
	for _, side in { -1, 1 } do
		table.insert(solids, { at = rib.at + v(side * rib.span / 2, 0), radius = rib.radius })
	end
end
for _, foot in DinoThings.TAIL_FEET do
	table.insert(solids, foot)
end

local DinoMap = MapKit.new({
	origin = Vector3.new(-6000, 0, 12000),
	radius = RADIUS,
	landmark = { at = v(0, -(RADIUS + 58)), radius = 136 }, -- the volcano and the skull
	solids = solids,
	hills = {
		{ at = v(-182, 190), radius = 22, layers = 5 },
		{ at = v(201, 208), radius = 22, layers = 5 },
		{ at = v(-281, 151), radius = 20, layers = 4 },
		{ at = v(177, 80), radius = 24, layers = 5 },
		{ at = v(-150, 13), radius = 18, layers = 4 },
		{ at = v(97, -25), radius = 20, layers = 4 },
		{ at = v(310, -12), radius = 20, layers = 4 },
		{ at = v(-282, -59), radius = 24, layers = 5 },
		{ at = v(-100, -155), radius = 22, layers = 5 },
		{ at = v(156, -177), radius = 24, layers = 5 },
		{ at = v(248, -243), radius = 22, layers = 5 },
		{ at = v(-184, -276), radius = 22, layers = 5 },
		{ at = v(-293, -167), radius = 18, layers = 4 },
		{ at = v(96, 276), radius = 20, layers = 4 },
		{ at = v(-96, 197), radius = 22, layers = 5 },
		{ at = v(-315, -24), radius = 20, layers = 4 },
		{ at = v(312, 227), radius = 20, layers = 4 },
		{ at = v(-120, 340), radius = 18, layers = 4 },
		{ at = v(36, -270), radius = 20, layers = 4 },
		{ at = v(-370, -40), radius = 20, layers = 4 },
		{ at = v(60, 84), radius = 18, layers = 4 },
		{ at = v(-203, -234), radius = 20, layers = 4 },
	},
	-- Tar pits and the lagoons under the waterfalls, they are only decoration.
	soft = {
		{ at = v(-33, -17), radius = 26 },
		{ at = v(251, 271), radius = 20 },
		{ at = v(-249, 287), radius = 18 },
		{ at = v(25, -190), radius = 22 },
		{ at = v(272, -59), radius = 18 },
		{ at = v(-298, 192), radius = 20 },
		{ at = v(333, -95), radius = 18 },
		{ at = v(160, 10), radius = 20 },
		{ at = v(-122, -298), radius = 20 },
		{ at = v(-352, -166), radius = 24 },
		{ at = v(352, -166), radius = 24 },
	},
})

return DinoMap
