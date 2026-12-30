--!strict
-- Map of the dinosaur planet for server and clients, see MapKit; the things are in DinoThings.

local DinoThings = require(script.Parent.DinoThings)
local MapKit = require(script.Parent.MapKit)

local v = MapKit.v

local solids: { MapKit.Circle } = {}
for _, thing in DinoThings.OBSTACLES do
	table.insert(solids, { at = thing.at, radius = thing.radius })
end
for _, rib in DinoThings.RIBS do
	for _, side in { -1, 1 } do
		table.insert(solids, { at = rib.at + v(side * rib.span / 2, 0), radius = rib.radius })
	end
end

local DinoMap = MapKit.new({
	origin = Vector3.new(-6000, 0, 12000),
	radius = 330,
	landmark = { at = v(0, -388), radius = 136 }, -- the volcano and the skull
	solids = solids,
	hills = {
		{ at = v(-140, 156), radius = 22, layers = 5 },
		{ at = v(158, 164), radius = 22, layers = 5 },
		{ at = v(-226, 130), radius = 20, layers = 4 },
		{ at = v(144, 62), radius = 24, layers = 5 },
		{ at = v(-118, 10), radius = 18, layers = 4 },
		{ at = v(76, -20), radius = 20, layers = 4 },
		{ at = v(246, -10), radius = 20, layers = 4 },
		{ at = v(-232, -36), radius = 24, layers = 5 },
		{ at = v(-76, -122), radius = 22, layers = 5 },
		{ at = v(130, -140), radius = 24, layers = 5 },
		{ at = v(196, -196), radius = 22, layers = 5 },
		{ at = v(-150, -206), radius = 22, layers = 5 },
		{ at = v(-228, -140), radius = 18, layers = 4 },
	},
	-- Tar pits, they are only decoration.
	soft = {
		{ at = v(-14, -14), radius = 26 },
		{ at = v(200, 210), radius = 20 },
		{ at = v(-196, 226), radius = 18 },
		{ at = v(20, -160), radius = 22 },
		{ at = v(216, -48), radius = 18 },
	},
})

return DinoMap
