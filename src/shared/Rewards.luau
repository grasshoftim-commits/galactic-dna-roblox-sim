--!strict
-- The gifts: for the time in the game, and one for every day. Amounts grow with the player, so that a
-- gift is worth something at every stage; `least` is for those who have almost nothing yet.

local Collection = require(script.Parent.Collection)
local Config = require(script.Parent.Config)
local Hybrids = require(script.Parent.Hybrids)
local Planets = require(script.Parent.Planets)
local Types = require(script.Parent.Types)

export type Money = { kind: "Money", least: number, seconds: number } -- of the own income
export type Speed = { kind: "Speed", least: number, share: number } -- of the own Tempo
export type Luck = { kind: "Luck", count: number } -- fusions with super luck
-- rank: 1 is the best one of its rarity, 2 the one below.
export type Creature = { kind: "Creature", tier: number, trait: string, size: string, rank: number }
export type Reward = Money | Speed | Luck | Creature
export type PlayReward = { minutes: number, reward: Reward }

local Rewards = {}

local function money(least: number, seconds: number): Money
	return { kind = "Money", least = least, seconds = seconds }
end
local function speed(least: number, share: number): Speed
	return { kind = "Speed", least = least, share = share }
end
local function luck(count: number): Luck
	return { kind = "Luck", count = count }
end
local function creature(tier: number, trait: string, size: string, rank: number?): Creature
	return { kind = "Creature", tier = tier, trait = trait, size = size, rank = rank or 1 }
end

-- All of them start again with every visit.
local PLAY: { PlayReward } = {
	{ minutes = 1, reward = money(100, 30) },
	{ minutes = 2, reward = creature(3, "None", "Big") },
	{ minutes = 4, reward = money(500, 60) },
	{ minutes = 8, reward = luck(1) },
	{ minutes = 12, reward = money(5000, 90) },
	{ minutes = 15, reward = speed(500, 0.5) },
	{ minutes = 17, reward = money(20000, 120) },
	{ minutes = 20, reward = luck(3) },
	{ minutes = 25, reward = money(100000, 180) },
	{ minutes = 30, reward = creature(5, "Gold", "Huge", 2) },
	{ minutes = 45, reward = money(1000000, 300) },
	{ minutes = 60, reward = luck(9) },
}

-- After the last one it begins again. A day without a visit loses nothing.
local DAYS: { Reward } = {
	money(1000, 300),
	creature(4, "None", "Big", 2),
	speed(300, 1),
	creature(4, "Gold", "Huge"),
	money(25000, 1200),
	creature(5, "Diamond", "Huge"),
	creature(Hybrids.ULTRA_TIER, "Rainbow", "Mega"),
}
Rewards.PLAY = PLAY
Rewards.DAYS = DAYS

-- Two digits and zeros, never more than the exact one: 12345 becomes 12000.
local function round(amount: number): number
	if amount < 100 then
		return math.floor(amount)
	end
	local unit = 10 ^ (math.floor(math.log10(amount)) - 1)
	return math.floor(amount / unit + 1e-6) * unit
end

function Rewards.moneyOf(reward: Money, income: number): number
	return math.max(reward.least, round(income * reward.seconds))
end

function Rewards.speedOf(reward: Speed, owned: number): number
	return math.max(reward.least, round(owned * reward.share))
end

-- The creature comes from the farthest planet that the rocket of the player ever reached: one of the
-- best of its rarity there. An Ultra is a mutant of the two best ones that can be mixed.
function Rewards.creatureOf(reward: Creature, rocketLevel: number): string
	local home = Planets.LIST[1]
	for _, planet in Planets.LIST do
		if planet.rocketLevel <= rocketLevel and planet.rocketLevel >= home.rocketLevel then
			home = planet
		end
	end
	local natives = Collection.of(home.id) -- the best ones last
	if reward.tier == Hybrids.ULTRA_TIER then
		local parents: { Types.CreatureDef } = {}
		for index = #natives, 1, -1 do
			local def = natives[index]
			if #parents < 2 and def.tier <= Config.REWARD_ULTRA_PARENT and Hybrids.canMix(def) then
				table.insert(parents, def)
			end
		end
		return Hybrids.id(parents[1].id, parents[2].id, Hybrids.ULTRA_TIER, Hybrids.ALL_PARTS)
	end
	local fitting: { Types.CreatureDef } = {}
	for _, def in natives do
		if def.tier <= reward.tier then
			table.insert(fitting, def)
		end
	end
	local best = fitting[#fitting] or natives[1]
	local below = fitting[#fitting - reward.rank + 1]
	return if below and below.tier == best.tier then below.id else best.id
end

-- Number of the day since 1970, the same everywhere in the world.
function Rewards.dayOf(time: number): number
	return math.floor(time / 86400)
end

-- Which gift is next after so many were taken.
function Rewards.nextDay(taken: number): number
	return taken % #DAYS + 1
end

return Rewards
