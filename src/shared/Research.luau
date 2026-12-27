--!strict
-- The upgrade tree on the lab computer. Three branches grow out of one core; every upgrade needs
-- the one below it, costs money and lasts until the player leaves.

local Shared = script.Parent
local Config = require(Shared.Config)

export type Branch = "Luck" | "Speed" | "Cargo"
export type Owned = { [string]: boolean }
export type Node = {
	id: string,
	branch: Branch,
	needs: string?, -- id of the upgrade below, nil at the core
	value: number, -- share for Luck and Speed, samples for Cargo
	cost: number,
	row: number, -- 1 = just above the core
	side: number, -- -1, 0 or 1: where it hangs on the branch
}
export type State = "Owned" | "Open" | "Locked"

local Research = {}

Research.BRANCHES = table.freeze({ "Speed", "Luck", "Cargo" }) :: { Branch } -- left to right

-- The branches have the same shape: a trunk that forks twice.
local SHAPE = {
	{ key = "1", needs = nil :: string?, row = 1, side = 0 },
	{ key = "2", needs = "1" :: string?, row = 2, side = 0 },
	{ key = "3a", needs = "2" :: string?, row = 3, side = -1 },
	{ key = "3b", needs = "2" :: string?, row = 3, side = 1 },
	{ key = "4", needs = "3a" :: string?, row = 4, side = -1 },
	{ key = "5", needs = "3b" :: string?, row = 4, side = 1 },
	{ key = "6", needs = "4" :: string?, row = 5, side = -1 },
}

local VALUES: { [Branch]: { number } } = {
	Luck = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Speed = { 0.05, 0.05, 0.08, 0.1, 0.12, 0.15, 0.2 },
	Cargo = { 1, 1, 2, 2, 3, 3, 4 },
}
local COSTS: { [Branch]: { number } } = {
	Luck = { 500, 2000, 6000, 15000, 40000, 100000, 300000 },
	Speed = { 300, 1200, 4000, 10000, 30000, 80000, 200000 },
	Cargo = { 400, 1500, 5000, 12000, 35000, 90000, 250000 },
}

local nodes: { Node } = {}
local byId: { [string]: Node } = {}
for _, branch in Research.BRANCHES do
	for index, spot in SHAPE do
		local node: Node = {
			id = branch .. spot.key,
			branch = branch,
			needs = if spot.needs then branch .. spot.needs else nil,
			value = VALUES[branch][index],
			cost = COSTS[branch][index],
			row = spot.row,
			side = spot.side,
		}
		table.insert(nodes, node)
		byId[node.id] = node
	end
end

Research.NODES = nodes
Research.ROWS = 5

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
