--!strict
-- The upgrade tree on the lab computer. Six branches grow out of one core in all directions;
-- every upgrade needs the one before it, costs money and survives every rebirth.

local Shared = script.Parent
local Config = require(Shared.Config)

-- Gold, Diamond and Rainbow are ids in Config.TRAITS: more of these mutations.
export type Branch = "Luck" | "Speed" | "Cargo" | "Gold" | "Diamond" | "Rainbow"
export type Owned = { [string]: boolean }
export type Node = {
	id: string,
	branch: Branch,
	needs: string?, -- id of the upgrade before it, nil at the core
	value: number, -- samples for Cargo, a share for all others
	cost: number,
	-- Cell on the screen, seen from the core: x to the right, y upwards.
	x: number,
	y: number,
	last: boolean, -- the strongest one of its branch
}
export type State = "Owned" | "Open" | "Locked"

local Research = {}

Research.BRANCHES =
	table.freeze({ "Speed", "Luck", "Cargo", "Gold", "Diamond", "Rainbow" }) :: { Branch }

type Spot = { key: string, needs: string?, x: number, y: number }

-- Neighbours in the tree are neighbours on the grid, also diagonal ones, so that no line crosses
-- another upgrade.
local LUCK: { Spot } = { -- up
	{ key = "1", needs = nil, x = 0, y = 1 },
	{ key = "2", needs = "1", x = 0, y = 2 },
	{ key = "3a", needs = "2", x = 0, y = 3 },
	{ key = "3b", needs = "3a", x = 1, y = 3 },
	{ key = "4", needs = "3a", x = -1, y = 3 },
	{ key = "5", needs = "3b", x = 2, y = 3 },
	{ key = "6", needs = "4", x = -2, y = 3 },
}
local CARGO: { Spot } = { -- right
	{ key = "1", needs = nil, x = 1, y = 0 },
	{ key = "2", needs = "1", x = 2, y = 0 },
	{ key = "3a", needs = "2", x = 3, y = 0 },
	{ key = "3b", needs = "2", x = 2, y = -1 },
	{ key = "4", needs = "3a", x = 4, y = 0 },
	{ key = "5", needs = "3b", x = 2, y = -2 },
	{ key = "6", needs = "4", x = 4, y = -1 },
}
local RAINBOW: { Spot } = { -- up right
	{ key = "1", needs = nil, x = 1, y = 1 },
	{ key = "2", needs = "1", x = 2, y = 2 },
	{ key = "3", needs = "2", x = 3, y = 2 },
	{ key = "4", needs = "3", x = 4, y = 2 },
	{ key = "5", needs = "4", x = 4, y = 3 },
}
local GOLD: { Spot } = { -- down
	{ key = "1", needs = nil, x = 0, y = -1 },
	{ key = "2", needs = "1", x = 0, y = -2 },
	{ key = "3", needs = "2", x = 0, y = -3 },
	{ key = "4", needs = "3", x = -1, y = -3 },
	{ key = "5", needs = "3", x = 1, y = -3 },
}
local function mirrored(spots: { Spot }): { Spot }
	local list: { Spot } = {}
	for index, spot in spots do
		list[index] = { key = spot.key, needs = spot.needs, x = -spot.x, y = spot.y }
	end
	return list
end
local SPOTS: { [Branch]: { Spot } } = {
	Luck = LUCK,
	Speed = mirrored(CARGO),
	Cargo = CARGO,
	Gold = GOLD,
	Diamond = mirrored(RAINBOW),
	Rainbow = RAINBOW,
}

local VALUES: { [Branch]: { number } } = {
	Luck = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Speed = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Cargo = { 1, 1, 2, 2, 3, 3, 4 },
	Gold = { 0.2, 0.3, 0.4, 0.5, 0.6 },
	Diamond = { 0.2, 0.3, 0.4, 0.5, 0.6 },
	Rainbow = { 0.2, 0.3, 0.4, 0.5, 0.6 },
}
local COSTS: { [Branch]: { number } } = {
	Luck = { 1500, 8000, 40000, 200000, 1200000, 30000000, 3000000000 },
	Speed = { 600, 4000, 20000, 100000, 600000, 15000000, 1500000000 },
	Cargo = { 1000, 6000, 30000, 150000, 900000, 20000000, 2000000000 },
	Gold = { 5000, 60000, 1000000, 50000000, 4000000000 },
	Diamond = { 25000, 400000, 10000000, 500000000, 30000000000 },
	Rainbow = { 150000, 3000000, 100000000, 5000000000, 200000000000 },
}
local nodes: { Node } = {}
local byId: { [string]: Node } = {}
for _, branch in Research.BRANCHES do
	for index, spot in SPOTS[branch] do
		local node: Node = {
			id = branch .. spot.key,
			branch = branch,
			needs = if spot.needs then branch .. spot.needs else nil,
			value = VALUES[branch][index],
			cost = COSTS[branch][index],
			x = spot.x,
			y = spot.y,
			last = index == #SPOTS[branch],
		}
		table.insert(nodes, node)
		byId[node.id] = node
	end
end

Research.NODES = nodes
-- Farthest cells from the core.
Research.REACH = Vector2.new(4, 3)

function Research.find(id: string): Node?
	return byId[id]
end

function Research.state(node: Node, owned: Owned): State
	if owned[node.id] then
		return "Owned"
	end
	return if node.needs == nil or owned[node.needs] then "Open" else "Locked"
end

-- Everything that a branch has brought so far.
function Research.total(branch: Branch, owned: Owned): number
	local sum = 0
	for _, node in nodes do
		if node.branch == branch and owned[node.id] then
			sum += node.value
		end
	end
	return sum
end

function Research.luck(owned: Owned): number
	return Research.total("Luck", owned)
end

function Research.speed(owned: Owned): number
	return Research.total("Speed", owned)
end

-- How much more often an extra mutation happens, by its id: 0.5 = half as often again.
function Research.traitBonus(owned: Owned): { [string]: number }
	return {
		Gold = Research.total("Gold", owned),
		Diamond = Research.total("Diamond", owned),
		Rainbow = Research.total("Rainbow", owned),
	}
end

-- How many DNA samples fit into the rocket and the shelf.
function Research.capacity(owned: Owned): number
	return Config.DNA_CAPACITY + Research.total("Cargo", owned)
end

-- Cheapest upgrade that could be bought next.
function Research.cheapest(owned: Owned): Node?
	local best: Node? = nil
	for _, node in nodes do
		if Research.state(node, owned) == "Open" and (not best or node.cost < best.cost) then
			best = node
		end
	end
	return best
end

return Research
