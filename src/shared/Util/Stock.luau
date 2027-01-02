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

-- What both a profile on the server and a snapshot on the client have.
export type Owner = { creatures: List, storage: List }

-- The creature with this uid and the list it is in.
function Stock.find(owner: Owner, uid: string): (Types.OwnedCreature?, List?)
	for _, list in { owner.creatures, owner.storage } do
		for _, creature in list do
			if creature.uid == uid then
				return creature, list
			end
		end
	end
	return nil, nil
end

-- Moves a creature to another player, into the enclosure or, if that is full, the inventory. It gets a
-- new uid, so that nothing that still knows the old one can touch it. Returns nil if it is not
-- there or does not fit.
function Stock.give(
	from: Owner & { storageChanged: boolean },
	to: Owner & { storageChanged: boolean, labLevel: number },
	uid: string,
	newUid: string
): Types.OwnedCreature?
	local creature, list = Stock.find(from, uid)
	if not creature or not list then
		return nil
	end
	if not Stock.hasRoom(#to.creatures, #to.storage, to.labLevel) then
		return nil
	end
	table.remove(list, table.find(list, creature))
	creature.uid = newUid
	local full = #to.creatures >= Balance.penCapacity(to.labLevel)
	table.insert(if full then to.storage else to.creatures, creature)
	from.storageChanged, to.storageChanged = true, true
	return creature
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
