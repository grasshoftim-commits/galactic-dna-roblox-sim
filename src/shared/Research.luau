--!strict
-- The upgrade tree on the lab computer. Three branches grow out of one core in all directions;
-- every upgrade needs the one before it, costs money and survives every rebirth.

local Shared = script.Parent
local Config = require(Shared.Config)

export type Branch = "Luck" | "Speed" | "Cargo"
export type Owned = { [string]: boolean }
export type Node = {
	id: string,
	branch: Branch,
	needs: string?, -- id of the upgrade before it, nil at the core
	value: number, -- share for Luck and Speed, samples for Cargo
	cost: number,
	-- Cell on the screen, seen from the core: x to the right, y upwards.
	x: number,
	y: number,
	last: boolean, -- the strongest one of its branch
}
export type State = "Owned" | "Open" | "Locked"

local Research = {}

Research.BRANCHES = table.freeze({ "Speed", "Luck", "Cargo" }) :: { Branch } -- left to right

type Spot = { key: string, needs: string?, x: number, y: number }

-- Luck grows upwards, Speed to the left and Cargo to the right; both also grow downwards.
-- Neighbours in the tree are neighbours on the grid, so that every line is straight.
local LUCK: { Spot } = {
	{ key = "1", needs = nil, x = 0, y = 1 },
	{ key = "2", needs = "1", x = 0, y = 2 },
	{ key = "3a", needs = "2", x = -1, y = 2 },
	{ key = "3b", needs = "2", x = 1, y = 2 },
	{ key = "4", needs = "3a", x = -2, y = 2 },
	{ key = "5", needs = "3b", x = 2, y = 2 },
	{ key = "6", needs = "4", x = -3, y = 2 },
}
local CARGO: { Spot } = {
	{ key = "1", needs = nil, x = 1, y = 0 },
	{ key = "2", needs = "1", x = 2, y = 0 },
	{ key = "3a", needs = "2", x = 3, y = 0 },
	{ key = "3b", needs = "1", x = 1, y = -1 },
	{ key = "4", needs = "3a", x = 4, y = 0 },
	{ key = "5", needs = "3b", x = 1, y = -2 },
	{ key = "6", needs = "4", x = 4, y = -1 },
}
local SPEED: { Spot } = {}
for index, spot in CARGO do
	SPEED[index] = { key = spot.key, needs = spot.needs, x = -spot.x, y = spot.y }
end
local SPOTS: { [Branch]: { Spot } } = { Luck = LUCK, Speed = SPEED, Cargo = CARGO }

local VALUES: { [Branch]: { number } } = {
	Luck = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Speed = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Cargo = { 1, 1, 2, 2, 3, 3, 4 },
}
local COSTS: { [Branch]: { number } } = {
	Luck = { 1500, 8000, 40000, 200000, 1200000, 30000000, 3000000000 },
	Speed = { 600, 4000, 20000, 100000, 600000, 15000000, 1500000000 },
	Cargo = { 1000, 6000, 30000, 150000, 900000, 20000000, 2000000000 },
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
Research.REACH = Vector2.new(4, 2)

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
