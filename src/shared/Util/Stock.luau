--!strict
-- The creatures of a player: the best ones earn money in the enclosure, the rest waits in the
-- inventory, where it earns nothing and can be sold. Pure rules, shared by server and menus.

local Shared = script.Parent.Parent
local Balance = require(script.Parent.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Types = require(Shared.Types)

type List = { Types.OwnedCreature }

local Stock = {}

-- Is there room for another creature, in the enclosure or in the inventory?
function Stock.hasRoom(inPen: number, inStorage: number, labLevel: number): boolean
	return inPen < Balance.penCapacity(labLevel) or inStorage < Config.STORAGE_CAPACITY
end

-- Position of the creature that earns least, nil in an empty list.
function Stock.weakest(list: List): number?
	local found: number? = nil
	for index, creature in list do
		if not found or creature.income < list[found].income then
			found = index
		end
	end
	return found
end

-- Would another choice for the enclosure earn more?
function Stock.canImprove(pen: List, storage: List, capacity: number): boolean
	if #storage == 0 then
		return false
	elseif #pen < capacity then
		return true
	end
	local weakest = Stock.weakest(pen)
	if not weakest then
		return false
	end
	for _, creature in storage do
		if creature.income > pen[weakest].income then
			return true
		end
	end
	return false
end

-- The best creatures for the enclosure and the rest for the inventory, best ones first. With the
-- same income a creature stays where it is.
function Stock.arrange(pen: List, storage: List, capacity: number): (List, List)
	local all: List = {}
	local rank: { [Types.OwnedCreature]: number } = {}
	for _, list in { pen, storage } do
		for _, creature in list do
			table.insert(all, creature)
			rank[creature] = #all
		end
	end
	table.sort(all, function(a, b)
		if a.income ~= b.income then
			return a.income > b.income
		end
		return rank[a] < rank[b]
	end)
	local best: List, rest: List = {}, {}
	for index, creature in all do
		table.insert(if index <= capacity then best else rest, creature)
	end
	return best, rest
end

-- What the trader pays; `factor` is that of the whole income, see PlayerState.factorOf.
function Stock.price(creature: Types.OwnedCreature, factor: number): number
	return math.max(1, math.floor(creature.income * factor * Config.SELL_SECONDS))
end

-- The same for DNA that nobody has mixed yet.
function Stock.dnaPrice(sample: Types.DnaSample, factor: number): number
	local income = Creatures.get(sample.creatureId).income
		* Balance.traitMultiplier("None", sample.ufo)
	return math.max(1, math.floor(income * factor * Config.SELL_DNA_SECONDS))
end

return Stock
