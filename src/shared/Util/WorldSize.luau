--!strict
-- How large the planets are: every one is five percent larger than the one before it.

local WorldSize = {}

WorldSize.FIRST = 270 -- studs from the middle of the magma planet to its edge
WorldSize.GROWTH = 1.05
WorldSize.ORDER = {
	"magma",
	"electro",
	"ice",
	"desert",
	"jungle",
	"horror",
	"olympus",
	"medieval",
	"shadow",
	"dino",
}

function WorldSize.radius(id: string): number
	local index = table.find(WorldSize.ORDER, id)
	assert(index, `no planet {id}`)
	return math.round(WorldSize.FIRST * WorldSize.GROWTH ^ (index - 1))
end

return table.freeze(WorldSize)
