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
	ring: number, -- 1 is the closest one around the core
	-- Place on the screen, seen from the core: x to the right, y upwards. About 1 apart.
	x: number,
	y: number,
	last: boolean, -- the strongest one of its branch
}
export type State = "Owned" | "Open" | "Locked"

local Research = {}

Research.BRANCHES =
	table.freeze({ "Speed", "Luck", "Cargo", "Gold", "Diamond", "Rainbow" }) :: { Branch }

-- `turn` is in degrees from the middle of the branch, clockwise.
type Spot = { key: string, needs: string?, ring: number, turn: number }

-- Every branch owns a sixth of the circle and opens like a fan on its way out.
local LONG: { Spot } = {
	{ key = "1", needs = nil, ring = 1, turn = 0 },
	{ key = "2", needs = "1", ring = 2, turn = 0 },
	{ key = "3a", needs = "2", ring = 3, turn = -13 },
	{ key = "3b", needs = "2", ring = 3, turn = 13 },
	{ key = "4", needs = "3a", ring = 4, turn = -20 },
	{ key = "5", needs = "3b", ring = 4, turn = 20 },
	{ key = "6", needs = "4", ring = 4, turn = 0 },
}
local SHORT: { Spot } = {
	{ key = "1", needs = nil, ring = 1, turn = 0 },
	{ key = "2", needs = "1", ring = 2, turn = 0 },
	{ key = "3", needs = "2", ring = 3, turn = 0 },
	{ key = "4", needs = "3", ring = 4, turn = -10 },
	{ key = "5", needs = "4", ring = 4, turn = 10 },
}
-- Distance of the rings from the core.
local RINGS = table.freeze({ 1.2, 2.06, 2.92, 3.78 })
local SWIRL = 11 -- degrees from ring to ring, so that the tree winds like a galaxy
local SPOTS: { [Branch]: { Spot } } = {
	Luck = LONG,
	Speed = LONG,
	Cargo = LONG,
	Gold = SHORT,
	Diamond = SHORT,
	Rainbow = SHORT,
}
-- Direction of a branch in degrees, clockwise from the top. Long and short ones take turns.
local DIRECTIONS: { [Branch]: number } = {
	Luck = 0,
	Rainbow = 60,
	Cargo = 120,
	Gold = 180,
	Speed = 240,
	Diamond = 300,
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
		local angle = math.rad(DIRECTIONS[branch] + spot.turn + (spot.ring - 1) * SWIRL)
		local node: Node = {
			id = branch .. spot.key,
			branch = branch,
			needs = if spot.needs then branch .. spot.needs else nil,
			value = VALUES[branch][index],
			cost = COSTS[branch][index],
			ring = spot.ring,
			x = math.sin(angle) * RINGS[spot.ring],
			y = math.cos(angle) * RINGS[spot.ring],
			last = index == #SPOTS[branch],
		}
		table.insert(nodes, node)
		byId[node.id] = node
	end
end

Research.NODES = nodes
Research.RINGS = RINGS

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

-- Everything a branch can bring at most.
function Research.most(branch: Branch): number
	local sum = 0
	for _, node in nodes do
		sum += if node.branch == branch then node.value else 0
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
