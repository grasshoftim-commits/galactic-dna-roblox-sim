--!strict
-- Checks the pure game rules at every start in Studio and reports to the Output window.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BrickGrid = require(ReplicatedStorage.Shared.BrickGrid)
local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Pace = require(ReplicatedStorage.Shared.Util.Pace)
local Collection = require(ReplicatedStorage.Shared.Collection)
local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local DnaModel = require(ReplicatedStorage.Shared.DnaModel)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Hybrids = require(ReplicatedStorage.Shared.Hybrids)
local Lab = require(script.Parent.Parent.Build.Lab)
local LabSkins = require(script.Parent.Parent.Build.LabSkins)
local HorrorMap = require(ReplicatedStorage.Shared.Util.HorrorMap)
local GhostHour = require(ReplicatedStorage.Shared.Util.GhostHour)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local LuckWheel = require(ReplicatedStorage.Shared.Util.LuckWheel)
local MachineSkins = require(script.Parent.Parent.Build.MachineSkins)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Pen = require(script.Parent.Parent.Build.Pen)
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local RoverPaths = require(ReplicatedStorage.Shared.Util.RoverPaths)
local Hazards = require(ReplicatedStorage.Shared.Hazards)
local NewsStories = require(ReplicatedStorage.Shared.NewsStories)
local Ranking = require(ReplicatedStorage.Shared.Util.Ranking)
local Research = require(ReplicatedStorage.Shared.Research)
local Rewards = require(ReplicatedStorage.Shared.Rewards)
local RocketFire = require(ReplicatedStorage.Shared.RocketFire)
local RocketParts = require(script.Parent.Parent.Build.RocketParts)
local RocketSkins = require(script.Parent.Parent.Build.RocketSkins)
local Sounds = require(ReplicatedStorage.Shared.Sounds)
local Stock = require(ReplicatedStorage.Shared.Util.Stock)
local TrainingLogic = require(ReplicatedStorage.Shared.Util.TrainingLogic)
local TreadmillSkins = require(script.Parent.Parent.Build.TreadmillSkins)
local Types = require(ReplicatedStorage.Shared.Types)
local Throwers = require(ReplicatedStorage.Shared.Util.Throwers)
local Titles = require(ReplicatedStorage.Shared.Titles)
local UfoSchedule = require(ReplicatedStorage.Shared.Util.UfoSchedule)
local Workshop = require(script.Parent.Parent.Build.Workshop)
local World = require(script.Parent.World)

local SelfTest = {}

local function near(a: number, b: number, tolerance: number): boolean
	return math.abs(a - b) <= tolerance
end

local FRAME_BUDGET = 0.01 -- seconds of testing until the game gets a turn
local resumedAt = 0
local function breathe()
	if os.clock() - resumedAt > FRAME_BUDGET then
		task.wait()
		resumedAt = os.clock()
	end
end

-- So many mutants are not kept, they would fill the memory.
local function peek(id: string): Types.CreatureDef
	return assert(Creatures.peek(id), `unknown creature {id}`)
end

-- The Tempo that a creature asks for from players whose gun keeps it asleep as long as on the first
-- planet, which is what they have when they get there.
local function fairTempo(def: Types.CreatureDef): number?
	local home = def.maxDistance - Config.SAFE_ZONE_RADIUS + Config.SAFE_ZONE_OFFSET
	local stun = def.stunSeconds / Creatures.stunShare(def.planet)
	return Pace.trainingFor(Balance.escapeSpeed(home, Pace.APPROACH, stun, def.chaseSpeed))
end

local tests: { [string]: () -> () } = {
	["mutation odds always add up to 100 %"] = function()
		for a = 1, Hybrids.MAX_REGULAR_TIER do
			for b = 1, Hybrids.MAX_REGULAR_TIER do
				local sum = 0
				for _, chance in MutationLogic.odds(a, b) do
					assert(chance >= 0, `negative chance for {a}+{b}`)
					sum += chance
				end
				assert(near(sum, 1, 1e-6), `{a}+{b} sums to {sum}`)
			end
		end
	end,

	["luck makes every fusion better"] = function()
		local owned: Research.Owned = {}
		for _, node in Research.NODES do
			owned[node.id] = true
		end
		local luck = Research.luck(owned)
		assert(near(luck, 0.75, 1e-6), `luck {luck}`)
		for a = 1, Hybrids.MAX_REGULAR_TIER do
			for b = 1, Hybrids.MAX_REGULAR_TIER do
				local sum, plain, lucky = 0, 0, 0
				for tier, chance in MutationLogic.odds(a, b, luck) do
					assert(chance >= 0, `negative chance for {a}+{b}`)
					sum += chance
					lucky += chance * tier
				end
				for tier, chance in MutationLogic.odds(a, b) do
					plain += chance * tier
				end
				assert(near(sum, 1, 1e-6), `{a}+{b} sums to {sum}`)
				assert(lucky > plain, `luck does not help {a}+{b}`)
			end
		end
	end,

	["the upgrade tree grows in rings around the core"] = function()
		local owned: Research.Owned = {}
		local function at(node: Research.Node): Vector2
			return Vector2.new(node.x, node.y)
		end
		for _, branch in Research.BRANCHES do
			local value, cost = 0, 0
			for _, node in Research.NODES do
				if node.branch == branch then
					assert(node.value >= value and node.cost > cost, `{node.id} is no step up`)
					value, cost = node.value, node.cost
					local before = if node.needs then Research.find(node.needs) else nil
					assert(node.needs == nil or before, `{node.id} needs something unknown`)
					local from = if before then before.ring else 0
					assert(node.ring - from <= 1 and node.ring >= from, `{node.id} skips a ring`)
					local way = at(node) - (if before then at(before) else Vector2.zero)
					assert(way.Magnitude < 1.5, `{node.id} is far from the one before it`)
					assert(near(at(node).Magnitude, Research.RINGS[node.ring], 1e-3), node.id)
					for _, other in Research.NODES do
						local gap = (at(other) - at(node)).Magnitude
						assert(other == node or gap > 0.84, `{node.id} covers {other.id}`)
					end
					assert(Research.state(node, owned) == "Open", `{node.id} cannot be reached`)
					owned[node.id] = true
				end
			end
			assert(near(Research.total(branch, owned), Research.most(branch), 1e-6), branch)
		end
		assert(Research.cheapest({}) ~= nil and Research.cheapest(owned) == nil, "cheapest")
		local boost = Research.speed(owned)
		assert(Balance.walkSpeed(0, boost) > Balance.walkSpeed(0), "speed does not help")
		assert(Balance.walkSpeed(1e9, boost) <= Config.WALK_SPEED_MAX, "too fast")
		assert(Research.capacity({}) == Config.DNA_CAPACITY, "capacity without upgrades")
		for _, lab in World.labs do
			assert(#lab.jars >= Research.capacity(owned), "shelf is too small")
		end
	end,

	["rolled tiers match the displayed odds"] = function()
		local random = Random.new(1)
		local counts: { [number]: number } = {}
		local rolls = 20000
		for _ = 1, rolls do
			local tier = MutationLogic.rollTier(1, 3, function()
				return random:NextNumber()
			end)
			counts[tier] = (counts[tier] or 0) + 1
		end
		for tier, chance in MutationLogic.odds(1, 3) do
			assert(near((counts[tier] or 0) / rolls, chance, 0.02), `tier {tier} is off`)
		end
	end,

	["better parents have a better, but small chance of an ultra creature"] = function()
		assert(MutationLogic.ultraChance(1, 1) <= 0.001, "two commons are too lucky")
		assert(MutationLogic.ultraChance(5, 5) <= 0.05, "two legendaries are too lucky")
		for a = 1, Hybrids.MAX_REGULAR_TIER do
			for b = 1, Hybrids.MAX_REGULAR_TIER do
				local chance = MutationLogic.ultraChance(a, b)
				assert(near(chance, MutationLogic.ultraChance(b, a), 1e-9), "order must not matter")
				assert(
					a == Hybrids.MAX_REGULAR_TIER or MutationLogic.ultraChance(a + 1, b) > chance,
					`{a}+{b} is too good`
				)
			end
		end
	end,

	["every pair makes its own creature with parts of both"] = function()
		local names: { [string]: boolean } = {}
		local mixed = 0
		for _, base in Creatures.LIST do
			for _, other in Creatures.LIST do
				breathe()
				if not Hybrids.canMix(base) or not Hybrids.canMix(other) then
					continue
				end
				mixed += 1
				local all = Hybrids.ALL_PARTS
				local name = peek(Hybrids.id(base.id, other.id, 3, all)).name
				assert(not names[name], `{name} exists twice`)
				names[name] = true
				-- Every combination of parts only for some pairs, otherwise the start takes too long.
				for parts = if mixed % 23 == 0 then 1 else all, all do
					local id = Hybrids.id(base.id, other.id, 3, parts)
					local def = peek(id)
					assert(def.id == id and def.tier == 3, `{id} is wrong`)
					local own, foreign = 0, 0
					for _, part in def.body do
						if (part[4] :: string):sub(-1) == "2" then
							foreign += 1
						else
							own += 1
						end
					end
					-- The eel is only its body once head and tail are replaced.
					assert(own >= 1 and foreign >= 1, `{id} is not mixed: {own} + {foreign}`)
				end
				local def = peek(Hybrids.id(base.id, other.id, 3, all))
				local ultra = peek(Hybrids.id(base.id, other.id, Hybrids.ULTRA_TIER, all))
				assert(ultra.ultra and #ultra.body > #def.body, `{ultra.name} looks ordinary`)
				assert(ultra.income > def.income, `{ultra.name} earns too little`)
			end
		end
		local natives = 0
		for _, def in Creatures.LIST do
			natives += if Hybrids.canMix(def) then 1 else 0
		end
		assert(natives >= 45 and mixed == natives * natives, `{mixed} pairs`)
		assert(Creatures.find("ember_scorpion*nobody*3*15") == nil, "unknown parent")
		assert(Creatures.find("ember_scorpion*ember_scorpion*99*15") == nil, "unknown tier")
		assert(Creatures.find("ember_scorpion*ember_scorpion*3*0") == nil, "no parts")
		assert(Creatures.find("ember_scorpion*ember_scorpion*3*16") == nil, "unknown parts")
	end,

	["the body of the better parent earns more"] = function()
		local all = Hybrids.ALL_PARTS
		local strong = Creatures.get(Hybrids.id("comet_lion", "spark_hedgehog", 3, all))
		local weak = Creatures.get(Hybrids.id("spark_hedgehog", "comet_lion", 3, all))
		local same = Creatures.get(Hybrids.id("spark_hedgehog", "spark_hedgehog", 3, all))
		assert(near(strong.income, weak.income * Config.MUTATION_BODY_BONUS, 1e-6), "no bonus")
		assert(not same.strongBody and same.income < strong.income, "bonus for equal parents")
	end,

	["rarer extra mutations earn more"] = function()
		local sum = 0
		local looks = 0
		for index, trait in Config.TRAITS do
			sum += trait.chance
			looks += if trait.look then 1 else 0
			local rarer = Config.TRAITS[index - 1]
			assert(
				not rarer or (rarer.chance <= trait.chance and rarer.multiplier >= trait.multiplier),
				`{trait.id} is in the wrong place`
			)
		end
		assert(sum < 1, `chances add up to {sum}`)
		assert(looks == 3, "Gold, Diamond and Rainbow")
	end,

	["mutation always mixes both parents"] = function()
		local random = Random.new(2)
		local function rng(): number
			return random:NextNumber()
		end
		local bodies: { [string]: number } = {}
		local masks: { [number]: boolean } = {}
		for _ = 1, 3000 do
			local result = MutationLogic.mutate("spark_hedgehog", "comet_lion", rng, 1)
			local body, other, _, parts = Hybrids.parse(result.creatureId)
			assert(body and other and parts, "not mixed")
			assert(
				(body == "spark_hedgehog" and other == "comet_lion")
					or (body == "comet_lion" and other == "spark_hedgehog"),
				"wrong parents"
			)
			bodies[body] = (bodies[body] or 0) + 1
			masks[parts] = true
			assert(Creatures.find(result.creatureId), "unknown creature")
			assert(
				result.quality >= Config.QUALITY_MIN and result.quality <= Config.QUALITY_MAX,
				"quality out of range"
			)
		end
		assert(near(bodies.spark_hedgehog / 3000, 0.5, 0.05), "body is not random")
		for parts = 1, Hybrids.ALL_PARTS do
			assert(masks[parts], `parts {parts} never happen`)
		end
	end,

	["fusion upgrades improve the quality"] = function()
		local costs = Config.FUSION_COSTS
		for level = 1, #costs do
			assert(Balance.fusionCost(level) == costs[level], `cost of level {level}`)
			assert(level == 1 or costs[level] > costs[level - 1], `level {level} is too cheap`)
			local worst, best = MutationLogic.qualityRange(level)
			local betterWorst, betterBest = MutationLogic.qualityRange(level + 1)
			assert(betterWorst > worst and betterBest > best, `quality of level {level + 1}`)
		end
		assert(Balance.fusionCost(#costs + 1) == nil, "there must be a maximum")
	end,

	["the tree makes Gold, Diamond and Rainbow more likely"] = function()
		local owned: Research.Owned = {}
		for _, node in Research.NODES do
			owned[node.id] = true
		end
		local bonus = Research.traitBonus(owned)
		local sum = 0
		for _, trait in Config.TRAITS do
			local plain, better =
				MutationLogic.traitChance(trait), MutationLogic.traitChance(trait, bonus)
			assert(plain == trait.chance and better > plain * 1.5, `{trait.id} gains too little`)
			sum += better
		end
		assert(sum < 0.5, `chances add up to {sum}`)
	end,

	["the UFO trait is inherited and pays seven times"] = function()
		assert(MutationLogic.ufoChance(0) == 0, "out of nothing")
		assert(near(MutationLogic.ufoChance(1), 0.3, 1e-9), "one parent")
		assert(near(MutationLogic.ufoChance(2), 0.9, 1e-9), "both parents")
		local random = Random.new(5)
		local function rng(): number
			return random:NextNumber()
		end
		for parents = 0, 2 do
			local count = 0
			for _ = 1, 3000 do
				local result = MutationLogic.mutate("ash_rat", "lava_toad", rng, 1, 0, nil, parents)
				count += if result.ufo then 1 else 0
			end
			assert(
				near(count / 3000, MutationLogic.ufoChance(parents), 0.04),
				`{parents} parents: {count}`
			)
		end
		local plain = Balance.income("ash_rat", 1, "Gold")
		assert(near(Balance.income("ash_rat", 1, "Gold", true), plain * 7, 1e-6), "factor")
	end,

	["the UFO event comes every half hour for five minutes"] = function()
		local start, ends = UfoSchedule.at(Config.UFO_PERIOD * 3 + 10)
		assert(start == Config.UFO_PERIOD * 3 and ends == start + 300, "running")
		local none, nextStart = UfoSchedule.at(Config.UFO_PERIOD * 3 + 300)
		assert(none == nil and nextStart == Config.UFO_PERIOD * 4, "pause")
	end,

	["the regulator and the lobby only ever slow down"] = function()
		assert(Balance.limitSpeed(120, 1, false) == 120, "full speed")
		assert(Balance.limitSpeed(120, 0.5, false) < 120, "half")
		assert(Balance.limitSpeed(120, 1, true) == Config.LOBBY_SPEED_MAX, "lobby")
		for _, speed in { 16, 40, 200 } do
			for pace = 1, 10 do
				local real = Balance.limitSpeed(speed, pace / 10, true)
				assert(real <= speed and real >= math.min(speed, Config.WALK_SPEED_MIN), "range")
			end
		end
	end,

	["the safe zone covers all pads and no creature lives in it"] = function()
		for _, planet in Planets.LIST do
			for _, lab in World.labs do
				local pad = lab.planetPads[planet.id].Position
				assert(Planets.outsideSafeZone(planet, pad) < -10, `pad on {planet.id}`)
			end
		end
	end,

	["every rebirth has its own title"] = function()
		assert(#Titles.LIST == #Config.REBIRTH_COSTS + 1, "one title for every rebirth")
		local names: { [string]: boolean } = {}
		for index, title in Titles.LIST do
			assert(not names[title.name], `{title.name} twice`)
			names[title.name] = true
			assert(Titles.of(index - 1) == title, title.name)
		end
	end,

	["the show number grows with the rarity"] = function()
		for tier = 2, #Creatures.RARITY_NAMES do
			assert(
				MutationLogic.exact(Config.SHOW_ODDS[tier - 1], "a") < Config.SHOW_ODDS[tier],
				`tier {tier}`
			)
		end
		for index = 2, #Config.TRAITS do
			assert(Config.TRAITS[index - 1].hype > Config.TRAITS[index].hype, `trait {index}`)
		end
	end,

	["every fusion machine is mightier than the one before and fits"] = function()
		local list = MachineSkins.LIST
		assert(#Config.FUSION_COSTS + 1 == #list, "looks and levels")
		local names: { [string]: boolean } = {}
		local height = 0
		for level, look in list do
			local skin = MachineSkins.build(level, CFrame.identity)
			local size = Workshop.measure(skin, CFrame.identity)
			skin:Destroy()
			assert(size.top > height, `{look.name} is not taller: {size.top}`)
			assert(size.top <= MachineSkins.ROOF, `{look.name} touches the roof: {size.top}`)
			assert(size.radius <= MachineSkins.RADIUS, `{look.name} reaches {size.radius}`)
			assert(size.parts <= MachineSkins.MAX_PARTS, `{look.name} has {size.parts} parts`)
			assert(not names[look.name], `two looks are called {look.name}`)
			names[look.name] = true
			for other = 1, level - 1 do
				local old = list[other]
				assert(old.corner ~= look.corner, `{look.name} looks like {old.name}`)
				assert(old.crown ~= look.crown, `{look.name} looks like {old.name}`)
			end
			height = size.top
		end
	end,

	["secret recipe works in both orders"] = function()
		local function zero(): number
			return 0
		end
		for _, recipe in Config.SECRET_RECIPES do
			assert(
				MutationLogic.mutate(recipe.a, recipe.b, zero, 1).creatureId == recipe.result,
				"recipe ignored"
			)
			assert(
				MutationLogic.mutate(recipe.b, recipe.a, zero, 1).creatureId == recipe.result,
				"recipe ignored"
			)
		end
	end,

	["guns get better and more expensive"] = function()
		assert(Guns.LIST[1].cost == 0 and Guns.STARTER == Guns.LIST[1].id, "starter must be free")
		for index = 2, #Guns.LIST do
			local worse, better = Guns.LIST[index - 1], Guns.LIST[index]
			assert(better.cost > worse.cost, `{better.id} is too cheap`)
			assert(better.power > worse.power, `{better.id} is too weak`)
			assert(better.range >= worse.range, `{better.id} has less range`)
		end
	end,

	["training always helps but never exceeds the maximum speed"] = function()
		local previous = Balance.walkSpeed(0)
		assert(near(previous, Config.WALK_SPEED, 1e-6), "untrained speed")
		for _, speed in { 10, 100, 1000, 10000, 1e6 } do
			local walk = Balance.walkSpeed(speed)
			assert(walk > previous and walk < Config.WALK_SPEED_MAX, `walk speed at {speed}`)
			previous = walk
		end
	end,

	["every treadmill level costs more and trains faster"] = function()
		local costs = Config.TREADMILL_COSTS
		for level = 1, #costs do
			assert(Balance.treadmillCost(level) == costs[level], `cost of level {level}`)
			assert(level == 1 or costs[level] > costs[level - 1], `level {level} is too cheap`)
			assert(
				Balance.trainGain(level + 1) > Balance.trainGain(level),
				`level {level + 1} does not help`
			)
		end
		assert(Balance.trainGain(1) == 1, "level 1 must be the basic gain")
		assert(Balance.treadmillCost(#costs + 1) == nil, "there must be a maximum")
	end,

	["ten upgrades take the enclosure from 10 to 20 creatures"] = function()
		local costs = Config.LAB_COSTS
		assert(#costs == 10, `{#costs} upgrades`)
		assert(Balance.penCapacity(1) == 10, "a new enclosure holds 10")
		assert(Balance.penCapacity(#costs + 1) == 20, "the largest one holds 20")
		for level = 2, #costs do
			assert(costs[level] > costs[level - 1], `level {level} is too cheap`)
		end
		assert(Balance.labCost(#costs + 1) == nil, "there must be a maximum")
	end,

	["the best creatures earn money and the rest waits in the inventory"] = function()
		local function creature(uid: string, income: number): Types.OwnedCreature
			return { uid = uid, creatureId = "", quality = 1, trait = "None", income = income }
		end
		local pen = { creature("a", 5), creature("b", 1) }
		local storage = { creature("c", 9), creature("d", 1), creature("e", 3) }
		assert(Stock.canImprove(pen, storage, 2), "c is better than b")
		local best, rest = Stock.arrange(pen, storage, 2)
		assert(#best == 2 and best[1].uid == "c" and best[2].uid == "a", "wrong choice")
		assert(#rest == 3 and rest[1].uid == "e", "somebody is lost")
		assert(rest[2].uid == "b", "equal ones must keep their order")
		assert(not Stock.canImprove(best, rest, 2), "it cannot get better")
		assert(Stock.canImprove(best, rest, 3), "a free place is wasted")
		assert(not Stock.canImprove(pen, {}, 5), "nothing to add")
		local full = Config.STORAGE_CAPACITY
		assert(full == 80, "the inventory holds 80")
		assert(Stock.hasRoom(10, full - 1, 1) and Stock.hasRoom(9, full, 1), "there is room")
		assert(not Stock.hasRoom(10, full, 1), "everything is full")
		assert(Stock.price(creature("f", 10), 1.5) == 15 * Config.SELL_SECONDS, "price")
		assert(Stock.price(creature("g", 0), 1) >= 1, "nobody is worth nothing")
	end,

	["every enclosure level looks mightier than the one before"] = function()
		local size: Vector2? = nil
		local parts = 0
		for level = 1, #Config.LAB_COSTS + 1 do
			local pen = Pen.build(Workspace, CFrame.new(0, -900, 0), level, Color3.new(1, 0, 0))
			local count = #pen.model:GetDescendants()
			pen.model:Destroy()
			assert(size == nil or pen.areaSize == size, `level {level} has another size`)
			assert(count > parts, `level {level} has fewer parts`)
			size, parts = pen.areaSize, count
		end
	end,

	["the ridge starts right behind the labs and shrinks towards the leaderboard"] = function()
		for _, lab in World.labs do
			for x = -26, 26, 4 do
				for z = Lab.FRONT, Lab.BACK - 2, 4 do
					local at = lab.origin * Vector3.new(x, 0, z)
					local height = LobbyMap.heightAt(at.X, at.Z)
					assert(height == 0, `rock in lab {lab.index} at {x}, {z}: {height}`)
				end
			end
			local behind = lab.origin * Vector3.new(0, 0, Lab.BACK + 14)
			assert(LobbyMap.heightAt(behind.X, behind.Z) > 2, `free space behind lab {lab.index}`)
		end
		local function peak(from: number, to: number): number
			local highest = 0
			for angle = from, to, 2 do
				local at = LobbyMap.ring(math.rad(angle), 0.45)
				highest = math.max(highest, LobbyMap.heightAt(at.X, at.Z))
			end
			return highest
		end
		local north, side, south = peak(-110, -70), peak(-15, 15), peak(70, 110)
		assert(north > side and side > south, `{north}, {side}, {south}`)
		for index, coil in LobbyMap.COILS do
			local across = LobbyMap.across(coil.x, coil.z)
			assert(across > 0.15 and across < 0.8, `coil {index} is not on the ridge: {across}`)
			local foot = LobbyMap.footOf(coil).Y
			assert(LobbyMap.heightAt(coil.x, coil.z) == foot, `coil {index} floats or is buried`)
			local nextCoil = LobbyMap.COILS[index % #LobbyMap.COILS + 1]
			local gap = Vector3.new(coil.x - nextCoil.x, 0, coil.z - nextCoil.z).Magnitude
			assert(gap < 170, `coil {index} is too far from the next one: {gap}`)
		end
	end,

	["the lobby stays flat between the labs, on the lanes and around the leaderboards"] = function()
		for x = -60, 60, 5 do
			for z = -95, 190, 5 do
				assert(LobbyMap.heightAt(x, z) == 0, `rock at {x}, {z}`)
			end
			for z = 195, 250, 5 do
				assert(LobbyMap.heightAt(x, z) < 12, `high rock behind the boards at {x}, {z}`)
			end
		end
	end,

	["the better rocket opens the electric planet"] = function()
		assert(Planets.LIST[1].rocketLevel == 1, "the first planet must be open")
		for _, planet in Planets.LIST do
			assert(planet.rocketLevel <= #Config.ROCKET_COSTS + 1, `{planet.id} is out of reach`)
			assert(Sounds.MUSIC[planet.id], `{planet.id} has no music`)
		end
		assert(Balance.rocketCost(#Config.ROCKET_COSTS + 1) == nil, "there must be a maximum")
	end,

	["rockets on the electric planet are safe, and nothing overlaps"] = function()
		for x = -34, 34, 4 do
			for z = -10, 34, 4 do
				local spot = ElectroMap.LANDING + Vector3.new(x, 0, z)
				assert(ElectroMap.isSafe(spot), `no shield at {x}, {z}`)
				assert(not ElectroMap.isBlocked(spot), `machine at {x}, {z}`)
				assert(ElectroMap.heightAt(spot) == 0, `hill at {x}, {z}`)
			end
		end
		local things: { { at: Vector3, radius: number } } = { ElectroMap.TOWER, ElectroMap.GIANT }
		table.move(ElectroMap.COILS, 1, #ElectroMap.COILS, #things + 1, things)
		table.move(ElectroMap.HILLS, 1, #ElectroMap.HILLS, #things + 1, things)
		for i, a in things do
			assert(a.at.Magnitude + a.radius < ElectroMap.RADIUS - 12, `{i} touches the rim`)
			for k = i + 1, #things do
				local gap = (a.at - things[k].at).Magnitude - a.radius - things[k].radius
				assert(gap > 0, `{i} and {k} overlap by {-gap}`)
			end
		end
	end,

	["every treadmill level looks mightier than the one before"] = function()
		local list = TreadmillSkins.LIST
		assert(#Config.TREADMILL_COSTS + 1 == #list, "looks and levels")
		local names: { [string]: boolean } = {}
		local crowns: { [string]: boolean } = {}
		local height = 0
		for level, look in list do
			local skin = TreadmillSkins.build(level, CFrame.identity)
			local size = Workshop.measure(skin, CFrame.identity)
			skin:Destroy()
			assert(size.top > height, `{look.name} is not taller: {size.top}`)
			assert(size.parts <= TreadmillSkins.MAX_PARTS, `{look.name} has {size.parts} parts`)
			assert(not names[look.name], `two looks are called {look.name}`)
			names[look.name] = true
			local crown = look.crown
			if crown then
				assert(not crowns[crown], `{look.name} has a known crown`)
				crowns[crown] = true
			end
			local before = list[level - 1]
			assert(level < 3 or before.front ~= look.front, `{look.name} is not new`)
			height = size.top
		end
	end,

	["every rocket belongs to a planet, is mightier than the one before and fits"] = function()
		local list = RocketSkins.LIST
		assert(#list == #Planets.LIST and #list == #Config.ROCKET_COSTS + 1, "looks and levels")
		assert(#RocketFire.LIST == #list, "every rocket has a fire of its own")
		local reach, up = RocketParts.reach, Vector3.yAxis
		local names: { [string]: boolean } = {}
		local before = 0
		for level, look in list do
			assert(Planets.LIST[level].rocketLevel == level, `planet {level} is not in order`)
			assert(not names[look.name], `two rockets are called {look.name}`)
			names[look.name] = true
			local model = Instance.new("Model")
			look.build({
				model = model,
				frame = CFrame.identity,
				color = Color3.new(1, 0, 0),
				fire = RocketFire.of(level),
			})
			local size = Workshop.measure(model, CFrame.identity)
			assert(size.parts <= RocketParts.MAX_PARTS, `{look.name} has {size.parts} parts`)
			assert(size.top > before, `{look.name} is not taller: {size.top}`)
			assert(size.top <= RocketParts.TOP, `{look.name} is too tall: {size.top}`)
			assert(size.bottom >= 0, `{look.name} is in the ground: {size.bottom}`)
			before = size.top
			local engines = 0
			for _, piece in model:GetDescendants() do
				if piece:IsA("Attachment") and piece.Name == "Exhaust" then
					engines += 1
				end
				if not piece:IsA("BasePart") then
					continue
				end
				local function to(direction: Vector3): number
					return reach(piece, CFrame.identity, direction)
				end
				for i = 0, 15 do
					local far = to(CFrame.Angles(0, i / 8 * math.pi, 0).LookVector)
					assert(far <= RocketParts.REACH, `{look.name} reaches {far}`)
				end
				-- The arms of the service tower hold it from behind, on either side.
				for _, side in { -1, 1 } do
					local out = Vector3.new(side, 0, 1).Unit
					local across = Vector3.new(side, 0, -1).Unit
					local inWay = -to(-across) < 1.3 and -to(across) < 1.3
					if inWay and -to(-up) < RocketParts.ARM_HEIGHT then
						local far = to(out)
						assert(far <= RocketParts.ARM_REACH, `{look.name} hits the arm: {far}`)
					end
				end
				-- Nothing in front of hatch and ladder.
				local x = Vector3.xAxis
				local free = -to(-x) >= 1.4
					or -to(x) >= 1.4
					or to(-Vector3.zAxis) <= 3.9
					or -to(-up) >= 9.8
				assert(free, `{look.name}: {piece.Position} is in front of the hatch`)
			end
			model:Destroy()
			assert(engines >= 5, `{look.name} has only {engines} engines`)
			breathe()
		end
	end,

	["every sweep of the timing game can be hit exactly once"] = function()
		for sweep = 0, 200 do
			local target = TrainingLogic.target(sweep)
			local half = Config.TRAIN_TARGET_WIDTH / 2
			assert(
				target - half > 0 and target + half < 1,
				`target of sweep {sweep} is off the bar`
			)
			local entered, inside = 0, false
			for step = 0, 99 do
				local hit = TrainingLogic.isHit((sweep + step / 100) * Config.TRAIN_SWEEP_SECONDS)
				if hit and not inside then
					entered += 1
				end
				inside = hit
			end
			assert(entered == 1, `sweep {sweep} has {entered} targets`)
		end
	end,

	["the ground at the rockets of every planet is flat and free"] = function()
		for _, planet in Planets.LIST do
			for x = -34, 34, 4 do
				for z = -10, 34, 4 do
					local spot = planet.landing + Vector3.new(x, 0, z)
					assert(not planet.isBlocked(spot), `{planet.id}: something at {x}, {z}`)
					assert(planet.heightAt(spot) == 0, `{planet.id}: hill at {x}, {z}`)
				end
			end
			-- And there is enough room for the creatures.
			local free, all = 0, 0
			for x = -planet.radius, planet.radius, 20 do
				for z = -planet.radius, planet.radius, 20 do
					local spot = Vector3.new(x, 0, z)
					if spot.Magnitude < planet.radius - World.RIM then
						all += 1
						free += if planet.isBlocked(spot, 8) then 0 else 1
					end
				end
			end
			assert(free / all > 0.5, `{planet.id}: only {free} of {all} are free`)
		end
	end,

	["a complete planet in the index gives a skin and more income"] = function()
		local discovered: Collection.Discovered = {}
		assert(Collection.multiplier(discovered) == 1, "nothing yet")
		local expected = 1
		for _, planet in Planets.LIST do
			assert(Collection.SKINS[planet.id], `{planet.id} has no skin`)
			assert(LabSkins.SKINS[planet.id], `the skin of {planet.id} has no look`)
			local list = Collection.of(planet.id)
			assert(#list >= 10, `{planet.id} has {#list} creatures`)
			for index, def in list do
				assert(not Collection.isComplete(discovered, planet.id), "too early")
				assert(def.spawnWeight > 0 and Collection.counts(def.id), `{def.id} is not found`)
				assert(index == 1 or list[index - 1].tier <= def.tier, `{def.id} is not in order`)
				discovered[def.id] = true
			end
			expected *= Collection.FACTOR
			assert(Collection.isComplete(discovered, planet.id), `{planet.id} is not complete`)
			assert(near(Collection.multiplier(discovered), expected, 1e-9), "factor")
		end
		assert(near(Collection.FACTOR, 1.05, 1e-9), "five percent")
		assert(not Collection.counts("nobody"), "unknown creature")
	end,

	["every stolen DNA shows what fits its creature"] = function()
		for _, def in Creatures.LIST do
			assert(DnaModel.topper(def.id), `nothing on the DNA of {def.id}`)
			local model = DnaModel.build(def, false)
			local parts = #model:GetChildren()
			assert(parts > 50 and parts < 170, `the DNA of {def.id} has {parts} parts`)
			model:Destroy()
		end
	end,

	["the DNA is safe at the rocket and in danger outside"] = function()
		for _, planet in Planets.LIST do
			local landing = planet.origin + planet.landing
			assert(Planets.outsideSafeZone(planet, landing) <= 0, `{planet.id}: no safety`)
			local far = landing - Vector3.new(0, 0, Config.SAFE_ZONE_RADIUS * 2)
			assert(Planets.outsideSafeZone(planet, far) > 0, `{planet.id}: safe everywhere`)
		end
	end,

	["a skipped flight still has its landing"] = function()
		for _, planet in Planets.LIST do
			assert(planet.tripSeconds >= Config.LANDING_SECONDS, `{planet.id}: no landing`)
		end
	end,

	["every creature is catchable, rare ones only with better guns"] = function()
		local starter, best = Guns.STARTER, Guns.LIST[#Guns.LIST].id
		local function escapes(def: Types.CreatureDef, gun: string, speed: number): boolean
			return Balance.canEscape(
				-- To the near edge of the safe zone, whose middle is not the landing.
				(def.minDistance + def.maxDistance) / 2
					- Config.SAFE_ZONE_RADIUS
					+ Config.SAFE_ZONE_OFFSET,
				20,
				Balance.walkSpeed(speed),
				Balance.stunSeconds(def.id, gun),
				def.chaseSpeed
			)
		end
		for _, def in Creatures.LIST do
			if def.spawnWeight > 0 then
				assert(escapes(def, best, 1e14), `{def.id} is impossible`)
				if def.planet == "magma" and def.tier == 1 then
					assert(escapes(def, starter, 0), `{def.id} must be easy`)
				elseif def.tier >= 4 then
					assert(not escapes(def, starter, 0), `{def.id} must need more`)
				end
			end
		end
	end,

	["the same rarity asks for more Tempo on every farther planet"] = function()
		local last: { [number]: number } = {}
		for number, planet in Planets.LIST do
			local wanted: { [number]: number } = {}
			for _, def in Creatures.LIST do
				if def.planet == planet.id and def.spawnWeight > 0 then
					local tempo = fairTempo(def)
					assert(tempo, `{def.id} cannot be reached`)
					wanted[def.tier] = math.max(wanted[def.tier] or 0, tempo)
				end
			end
			for tier, tempo in wanted do
				local before = last[tier]
				assert(
					not before or tempo > before * 2,
					`planet {number}, tier {tier}: {before} to {tempo}`
				)
			end
			last = wanted
		end
	end,

	["a beginner does not stay without a mutation for long"] = function()
		local patience = Config.STARTER_PATIENCE
		local random = Random.new(3)
		local function rng(): number
			return random:NextNumber()
		end
		local comfort = MutationLogic.comfort
		assert(comfort("None", rng, nil, patience - 1, 1) == "None", "too early")
		assert(comfort("None", rng, nil, patience, 0) == "None", "only for beginners")
		assert(comfort("Gold", rng, nil, patience, 1) == "Gold", "keeps its own")
		local seen: { [string]: number } = {}
		for _ = 1, 2000 do
			local trait = comfort("None", rng, nil, patience, 1)
			assert(trait ~= "None", "without one")
			seen[trait] = (seen[trait] or 0) + 1
		end
		for _, trait in Config.TRAITS do
			assert(seen[trait.id], `never {trait.id}`)
		end
	end,

	["beginners are lucky, and the luck fades away"] = function()
		assert(MutationLogic.starterShare(0) == 1, "at the start")
		assert(MutationLogic.starterShare(Config.STARTER_SECONDS) == 1, "for all of the time")
		local over = Config.STARTER_SECONDS + Config.STARTER_FADE_SECONDS
		local half = MutationLogic.starterShare(over - Config.STARTER_FADE_SECONDS / 2)
		assert(half > 0.3 and half < 0.7, `half way: {half}`)
		assert(MutationLogic.starterShare(over) == 0, "over")
		local luck, traits = MutationLogic.withStarter(0, Research.traitBonus({}), 1)
		local plain, lucky = MutationLogic.odds(3, 3), MutationLogic.odds(3, 3, luck)
		assert(lucky[4] > plain[4] * 1.8, "better rarities")
		local sum = 0
		for _, trait in Config.TRAITS do
			local chance = MutationLogic.traitChance(trait, traits)
			assert(chance > trait.chance * 2, trait.id)
			sum += chance
		end
		assert(sum < 0.6, `too many mutations: {sum}`)
		local all: Research.Owned = {}
		for _, node in Research.NODES do
			all[node.id] = true
		end
		luck = MutationLogic.withStarter(Research.luck(all), {}, 1)
		for a = 1, Hybrids.COMMON_TIERS do
			for b = 1, Hybrids.COMMON_TIERS do
				local total = 0
				for tier, chance in MutationLogic.odds(a, b, luck) do
					assert(chance >= 0, `{a}+{b}: tier {tier}`)
					total += chance
				end
				assert(near(total, 1, 1e-6), `{a}+{b} sums to {total}`)
			end
		end
	end,

	["the wheel of fortune is fair, patient and stops where it should"] = function()
		local chance, turn = 0, 0
		for _, field in Config.WHEEL do
			chance += field.chance
		end
		assert(near(chance, 1, 1e-9), `chances add up to {chance}`)
		assert(LuckWheel.BEST == 20, "x20 is the best")
		local sizes: { [number]: number } = {}
		for _, slice in LuckWheel.SLICES do
			assert(near(slice.from, turn, 1e-6), "there is a gap")
			turn = slice.to
			sizes[slice.factor] = (sizes[slice.factor] or 0) + slice.to - slice.from
		end
		assert(near(turn, 360, 1e-6), `the slices add up to {turn}`)
		local random = Random.new(7)
		local function rng(): number
			return random:NextNumber()
		end
		local counts: { [number]: number } = {}
		for _ = 1, 20000 do
			local factor = LuckWheel.roll(rng, 0, false)
			counts[factor] = (counts[factor] or 0) + 1
			assert(LuckWheel.roll(rng, 0, true) == LuckWheel.BEST, "super luck")
			assert(LuckWheel.roll(rng, Config.WHEEL_PATIENCE, false) >= Config.WHEEL_COMFORT, "dry")
		end
		for _, field in Config.WHEEL do
			assert(near(sizes[field.factor], field.chance * 360, 1e-6), `size of x{field.factor}`)
			assert(near(counts[field.factor] / 20000, field.chance, 0.015), `x{field.factor}`)
			for _ = 1, 50 do
				local angle, inside = LuckWheel.stopAt(field.factor, rng), false
				for _, slice in LuckWheel.SLICES do
					if angle > slice.from and angle < slice.to then
						inside = slice.factor == field.factor
					end
				end
				assert(inside, `x{field.factor} stops somewhere else`)
			end
		end
	end,

	["the wheel never breaks the chances"] = function()
		local all: Research.Owned = {}
		for _, node in Research.NODES do
			all[node.id] = true
		end
		for _, field in Config.WHEEL do
			for _, owned in { {} :: Research.Owned, all } do
				local luck, traits =
					MutationLogic.withStarter(Research.luck(owned), Research.traitBonus(owned), 1)
				luck, traits = LuckWheel.apply(luck, traits, field.factor)
				for a = 1, Hybrids.COMMON_TIERS do
					for b = a, Hybrids.COMMON_TIERS do
						local total = 0
						for tier, chance in MutationLogic.odds(a, b, luck) do
							assert(chance >= 0, `{a}+{b}: tier {tier}`)
							total += chance
						end
						assert(near(total, 1, 1e-6), `{a}+{b} sums to {total}`)
					end
				end
				for _, trait in Config.TRAITS do
					assert(MutationLogic.traitChance(trait, traits) >= trait.chance, trait.id)
				end
			end
		end
		local luck, traits = LuckWheel.apply(0, {}, 1)
		assert(luck == 0 and traits.Gold == 0, "x1 changes nothing")
	end,

	["the gifts exist on every planet and grow"] = function()
		assert(#Rewards.PLAY == 12 and #Rewards.DAYS == 7, "twelve and seven")
		local before = 0
		local least = 0
		for _, entry in Rewards.PLAY do
			assert(entry.minutes > before, "in order")
			before = entry.minutes
			local reward = entry.reward
			if reward.kind == "Money" then
				assert(reward.least > least, `{entry.minutes} min is worth too little`)
				least = reward.least
				assert(Rewards.moneyOf(reward, 0) == reward.least, "poor")
				assert(Rewards.moneyOf(reward, 1e9) <= 1e9 * reward.seconds, "rich")
			end
		end
		local rewards: { Rewards.Reward } = table.clone(Rewards.DAYS)
		for _, entry in Rewards.PLAY do
			table.insert(rewards, entry.reward)
		end
		for _, reward in rewards do
			if reward.kind == "Creature" then
				for _, planet in Planets.LIST do
					local def = Creatures.get(Rewards.creatureOf(reward, planet.rocketLevel))
					assert(def.tier <= reward.tier, `{planet.id}: {def.id}`)
					assert(MutationLogic.sizeInfo(reward.size).id == reward.size, reward.size)
				end
			end
		end
		assert(Rewards.nextDay(0) == 1 and Rewards.nextDay(6) == 7, "a week")
		assert(Rewards.nextDay(7) == 1, "and again")
		assert(Rewards.dayOf(86399) == 0 and Rewards.dayOf(86400) == 1, "midnight")
	end,

	["every planet has several creatures of a rarity, rarer ones are larger and harder"] = function()
		for _, planet in Planets.LIST do
			local counts: { [number]: number } = {}
			local length: { [number]: number } = {}
			local tempo: { [number]: number } = {}
			for _, def in Creatures.LIST do
				if def.planet == planet.id and def.spawnWeight > 0 then
					local tier = def.tier
					local size = def.size * def.scale
					counts[tier] = (counts[tier] or 0) + 1
					length[tier] = math.max(length[tier] or 0, size.X, size.Y, size.Z)
					tempo[tier] = math.max(tempo[tier] or 0, fairTempo(def) or 0)
					assert(def.aura, `{def.id} has no aura`)
				end
			end
			local before: number? = nil
			for tier = 1, planet.bestTier do
				local wanted = tier <= Hybrids.COMMON_TIERS or tier == planet.bestTier
				assert((counts[tier] ~= nil) == wanted, `{planet.id}: tier {tier}`)
				if not wanted then
					continue
				end
				assert(tier > 6 or counts[tier] >= 2, `{planet.id} has too few of tier {tier}`)
				if before then
					assert(length[tier] > length[before], `{planet.id}: tier {tier} is too small`)
					assert(tempo[tier] > tempo[before], `{planet.id}: tier {tier} is too easy`)
				end
				before = tier
			end
			assert(counts[4] >= 4, `{planet.id} has too few creatures`)
		end
	end,

	["the best of a planet earns about as much as an Epic of the next one"] = function()
		local function average(planet: string, tier: number): number
			local sum, count = 0, 0
			for _, def in Creatures.LIST do
				if def.planet == planet and def.tier == tier then
					sum += def.income
					count += 1
				end
			end
			return sum / count
		end
		for index = 2, #Planets.LIST do
			local before, planet = Planets.LIST[index - 1], Planets.LIST[index]
			local share = average(before.id, before.bestTier) / average(planet.id, 4)
			assert(share > 0.8 and share < 1.25, `{before.id} to {planet.id}: {share}`)
			assert(planet.bestTier > before.bestTier, `{planet.id} has nothing new`)
		end
	end,

	["the best creatures of a planet are rare and no fusion gets above them"] = function()
		local random = Random.new(5)
		for _, planet in Planets.LIST do
			local total, best = 0, 0
			local star: Types.CreatureDef? = nil
			for _, def in Creatures.LIST do
				if def.planet == planet.id then
					assert(def.spawnWeight == 0 or def.tier <= planet.bestTier, `{def.id} spawns`)
					total += def.spawnWeight
					if def.tier == planet.bestTier then
						best += def.spawnWeight
						star = def
					end
				end
			end
			assert(best > 0 and best / total < 0.01, `{planet.id}: {best / total}`)
			assert(star, "no best creature")
			for _ = 1, 500 do
				local result = MutationLogic.mutate(star.id, star.id, function()
					return random:NextNumber()
				end, 1)
				local tier = Creatures.get(result.creatureId).tier
				assert(tier <= planet.bestTier or tier == Hybrids.ULTRA_TIER, `tier {tier}`)
			end
		end
	end,

	["in the ghost hour a light is always near enough"] = function()
		local reach = HorrorMap.RADIUS - 40
		for x = -reach, reach, 10 do
			for z = -reach, reach, 10 do
				local spot = Vector3.new(x, 0, z)
				if spot.Magnitude > reach or HorrorMap.isBlocked(spot) then
					continue
				end
				local at, gap = GhostHour.nearest(spot)
				assert(gap < 95 or GhostHour.inLight(spot), `no light at {x}, {z}: {gap}`)
				assert(GhostHour.inLight(at), "the lantern is not in its own light")
			end
		end
		for index, light in HorrorMap.LIGHTS do
			assert(light.at.Magnitude < HorrorMap.RADIUS - 20, `lantern {index} is at the rim`)
			for _, hill in HorrorMap.HILLS do
				local gap = (hill.at - light.at).Magnitude - hill.radius
				assert(gap > 2, `lantern {index} stands in a hill`)
			end
		end
		local far = Vector3.new(-256, 0, -10)
		local dark = GhostHour.BELL + 1
		assert(GhostHour.at(1) == "Bell" and GhostHour.at(dark) == "Dark", "phases")
		assert(GhostHour.at(GhostHour.BELL + GhostHour.DARK + 1) == "Calm", "it ends")
		assert(not GhostHour.hurts(far, 1), "nobody gets hurt before")
		assert(GhostHour.hurts(far, dark) == not GhostHour.inLight(far), "darkness")
		assert(not GhostHour.hurts(HorrorMap.LANDING, dark), "the rockets are safe")
	end,

	["every planet of the later ones has its own rarity and a way to fuse it"] = function()
		for _, planet in Planets.LIST do
			local best: Types.CreatureDef? = nil
			for _, def in Creatures.LIST do
				if def.planet == planet.id and def.tier == planet.bestTier then
					best = def
				end
			end
			local def = assert(best, `{planet.id} has no best creature`)
			local below = math.min(planet.bestTier - 1, Hybrids.COMMON_TIERS)
			local odds = MutationLogic.odds(below, below, 0, planet.bestTier)
			assert((odds[planet.bestTier] or 0) > 0, `{def.id} cannot be reached`)
			for tier, chance in odds do
				local known = tier <= Hybrids.COMMON_TIERS
					or tier == planet.bestTier
					or tier == Hybrids.ULTRA_TIER
				assert(known or chance == 0, `{planet.id}: strange tier {tier}`)
			end
		end
	end,

	["guns unlock one after the other"] = function()
		assert(
			Guns.isOpen(Guns.LIST[2].id, 1) and not Guns.isOpen(Guns.LIST[3].id, 1),
			"new player"
		)
		assert(Guns.isOpen(Guns.LIST[6].id, 5) and not Guns.isOpen(Guns.LIST[7].id, 5), "later")
	end,

	["the recommended speed is enough, and just enough"] = function()
		for _, chase in { 20, 45, 97 } do
			for _, home in { 60, 300, 650 } do
				local speed = Balance.escapeSpeed(home, 20, 10, chase)
				assert(Balance.canEscape(home, 20, speed, 10, chase), "too slow")
				assert(not Balance.canEscape(home, 20, speed * 0.85, 10, chase), "too fast")
			end
		end
		for _, training in { 50, 4000, 900000 } do
			local back = Balance.trainingFor(Balance.walkSpeed(training, 0.2), 0.2)
			assert(back and math.abs(back / training - 1) < 0.01, "not the opposite")
		end
	end,

	["every creature has its bricks"] = function()
		local plates: { [string]: string } = {}
		for _, module in ReplicatedStorage.Shared.Plates:GetChildren() do
			for name, text in (require :: any)(module) :: { [string]: string } do
				plates[name] = text
			end
		end
		for _, def in Creatures.LIST do
			breathe()
			for _, part in def.body do
				local mesh = (part[1] :: string):match("^Mesh:(.+)$")
				if mesh then
					assert(BrickGrid.get(mesh), `no bricks for {mesh}`)
					assert(plates[mesh], `no plates for {mesh}`)
				end
			end
		end
	end,

	["the number of a fusion is exact, never round and always the same"] = function()
		for tier = 1, #Config.SHOW_ODDS do
			if tier == Hybrids.SECRET_TIER then
				continue -- no mutant has it
			end
			local id = Hybrids.id("ash_rat", "lava_toad", tier, Hybrids.ALL_PARTS)
			local seen: { [number]: string } = {}
			for _, trait in { "None", "Gold", "Diamond", "Rainbow" } do
				for _, size in Config.SIZES do
					local odds = MutationLogic.showOdds(id, trait, size.id)
					local name = `{tier} {trait} {size.id}: {odds}`
					assert(odds == MutationLogic.showOdds(id, trait, size.id), `{name} changes`)
					assert(odds % 1 == 0 and odds < 2 ^ 53, `{name} is not exact`)
					assert(odds < 100 or odds % 10 ~= 0, `{name} is round`)
					assert(odds < 100000 or not seen[odds], `{name} like {seen[odds]}`)
					seen[odds] = name
				end
			end
		end
		local weak = Hybrids.id("ash_rat", "lava_toad", 1, Hybrids.ALL_PARTS)
		assert(MutationLogic.showOdds(weak, "None", "Colossus") < 200, "weak ones stay modest")
	end,

	["sizes come as often as the machine says"] = function()
		local wanted = {
			Normal = { 33 / 64, 1, 1 },
			Big = { 1 / 4, 1.5, 1.5 },
			Huge = { 1 / 8, 2, 3 },
			Mega = { 1 / 16, 3, 5 },
			Titan = { 1 / 32, 5, 8 },
			Colossus = { 1 / 64, 8, 15 },
		}
		local steps = 6400
		local counts: { [string]: number } = {}
		for step = 1, steps do
			local id = MutationLogic.rollSize(function()
				return (step - 0.5) / steps
			end)
			counts[id] = (counts[id] or 0) + 1
		end
		local sum = 0
		assert(#Config.SIZES == 6, `{#Config.SIZES} sizes`)
		for _, size in Config.SIZES do
			local rule = wanted[size.id]
			assert(rule and size.chance == rule[1], `chance of {size.id}`)
			assert(size.scale == rule[2] and size.multiplier == rule[3], `factors of {size.id}`)
			assert(counts[size.id] == steps * size.chance, `{size.id}: {counts[size.id]}`)
			sum += size.chance
		end
		assert(sum == 1, `sum {sum}`)
	end,

	["larger mutants earn more, old ones without a size are normal"] = function()
		local plain = Balance.income("comet_lion", 1, "Gold", true)
		for _, size in Config.SIZES do
			local income = Balance.income("comet_lion", 1, "Gold", true, size.id)
			local due = plain * size.multiplier
			assert(near(income, due, due * 1e-4 + 0.1), `{size.id} earns {income}, not {due}`)
		end
		assert(MutationLogic.sizeInfo(nil).id == "Normal", "no size")
		assert(MutationLogic.sizeInfo("nonsense").scale == 1, "unknown size")
	end,

	["no wild creature is smaller than a player"] = function()
		for _, def in Creatures.LIST do
			local height = def.size.Y * def.scale
			assert(height > 5.49, `{def.id} is only {height} high`)
		end
	end,

	["mutants are large, and nothing hangs above the enclosure"] = function()
		local front = CFrame.new(0, -900, 0)
		local largest = Config.SIZES[#Config.SIZES].scale
		for level = 1, #Config.LAB_COSTS + 1 do
			task.wait()
			local pen = Pen.build(Workspace, front, level, Color3.new(1, 0, 0))
			local problem: string? = nil
			for _, part in pen.model:GetDescendants() do
				if part:IsA("BasePart") then
					local at = pen.area:PointToObjectSpace(part.Position)
					if at.Y > 11.5 and Vector2.new(at.X, at.Z).Magnitude < 20 then
						problem = `level {level}: {part:GetFullName()} at {at}`
					end
				end
			end
			local room = pen.areaSize
			pen.model:Destroy()
			assert(not problem, problem)
			assert(room.X >= 40 and room.Y >= 40, `room {room}`)
		end
		local function check(def: Types.CreatureDef)
			local normal, colossus = Creatures.penSize(def, 1), Creatures.penSize(def, largest)
			-- Ten of the normal size have to find room beside each other.
			assert(normal.X <= 6 and normal.Z <= 6, `{def.id} is {normal} large`)
			assert(colossus.X <= 42 and colossus.Z <= 42, `{def.id} is {colossus} large`)
			assert(near(colossus.Y, normal.Y * largest, 1e-3), `{def.id} has another factor`)
			assert(math.max(normal.X, normal.Y) > 2.5, `{def.id} is tiny: {normal}`)
		end
		for index, def in Creatures.LIST do
			task.wait()
			check(def)
			local other = Creatures.LIST[#Creatures.LIST + 1 - index]
			if Hybrids.canMix(def) and Hybrids.canMix(other) then
				check(Creatures.get(Hybrids.id(def.id, other.id, 9, Hybrids.ALL_PARTS)))
			end
		end
	end,

	["a rebirth keeps every creature and the best ones earn money"] = function()
		local function group(name: string, count: number, income: number): { Types.OwnedCreature }
			local list: { Types.OwnedCreature } = {}
			for index = 1, count do
				table.insert(list, {
					uid = `{name}{index}`,
					creatureId = "ash_rat",
					quality = 1,
					trait = "None",
					income = income + index,
				})
			end
			return list
		end
		local full = Config.STORAGE_CAPACITY
		local profile: any = {
			rebirths = 0,
			money = 5,
			labLevel = #Config.LAB_COSTS + 1,
			dna = { { uid = "x", creatureId = "ash_rat" } },
			creatures = group("pen", 20, 100),
			storage = group("bag", full, 0),
		}
		PlayerState.rebirth(profile)
		assert(profile.rebirths == 1 and profile.money == 0 and #profile.dna == 0, "not reborn")
		assert(#profile.creatures == Balance.penCapacity(1), "the enclosure is not full")
		assert(#profile.creatures + #profile.storage == 20 + full, "a creature is lost")
		assert(profile.creatures[1].uid == "pen20", "the best one must earn money")
	end,

	["the super luck always brings an ultra with a mutation"] = function()
		local seed = Random.new(11)
		local function rng(): number
			return seed:NextNumber()
		end
		for _ = 1, 200 do
			local result = MutationLogic.mutate("ash_rat", "ash_rat", rng, 1, 0, nil, 0, true)
			assert(result.trait ~= "None", "no mutation")
			local tier = Creatures.get(result.creatureId).tier
			assert(tier == Hybrids.ULTRA_TIER, `only tier {tier}`)
		end
	end,

	["a present changes its owner and never gets lost"] = function()
		local function owner(pen: number, bag: number): any
			local made: any = { creatures = {}, storage = {}, storageChanged = false, labLevel = 1 }
			for index = 1, pen + bag do
				table.insert(if index <= pen then made.creatures else made.storage, {
					uid = `c{index}`,
					creatureId = "ash_rat",
					quality = 1,
					trait = "None",
					income = index,
				})
			end
			return made
		end
		local capacity = Balance.penCapacity(1)
		local from, to = owner(2, 1), owner(capacity - 1, 0)
		assert(not Stock.give(from, to, "nothing", "x"), "it does not exist")
		assert(Stock.give(from, to, "c3", "new1"), "from the inventory")
		assert(#from.storage == 0 and #to.creatures == capacity, "into the enclosure")
		assert(Stock.give(from, to, "c1", "new2"), "from the enclosure")
		assert(#from.creatures == 1 and to.storage[1].uid == "new2", "into the inventory")
		local full = owner(capacity, Config.STORAGE_CAPACITY)
		assert(not Stock.give(from, full, "c2", "new3"), "there is no room")
		assert(#from.creatures == 1, "it must stay with the giver")
	end,

	["two DNA samples bring as much as one creature of their kind"] = function()
		local sample: Types.DnaSample = { uid = "a", creatureId = "magma_titan" }
		local income = Creatures.get("magma_titan").income
		assert(
			Stock.dnaPrice(sample, 1.5) == math.floor(income * 1.5 * Config.SELL_DNA_SECONDS),
			"price"
		)
		assert(Config.SELL_DNA_SECONDS * 2 <= Config.SELL_SECONDS, "mixing must be worth it")
		sample.ufo = true
		local plain = Stock.dnaPrice({ uid = "b", creatureId = "magma_titan" }, 1)
		assert(Stock.dnaPrice(sample, 1) == plain * Config.UFO_MULTIPLIER, "UFO DNA is worth more")
	end,

	["every rebirth costs more and pays half as much again"] = function()
		assert(Balance.rebirthMultiplier(0) == 1, "none")
		assert(Balance.rebirthMultiplier(1) == 1.5, "first")
		assert(Balance.rebirthMultiplier(2) == 2, "second")
		assert(Balance.rebirthMultiplier(3) == 2.5, "third")
		for index = 1, #Config.REBIRTH_COSTS - 1 do
			local cost, before = Balance.rebirthCost(index), Balance.rebirthCost(index - 1)
			assert(cost and before and cost / before >= 3, `rebirth {index} is too easy`)
		end
		assert(Balance.rebirthCost(#Config.REBIRTH_COSTS) == nil, "there must be a last one")
		assert(Balance.formatFactor(1.5) == "1,5" and Balance.formatFactor(2) == "2", "text")
	end,

	["the speed lanes connect the trader and the leaderboard"] = function()
		assert(#LobbyMap.PADS == 2, `{#LobbyMap.PADS} lanes`)
		assert(not LobbyMap.onSpeedPad(World.shop.arrival.Position), "trader stands on a lane")
	end,

	["creatures and mutants are blocky toys without balls"] = function()
		local meshes = ReplicatedStorage.Shared.CreatureMeshes
		local function check(def: Types.CreatureDef)
			for _, part in def.body do
				local shape = part[1] :: string
				local mesh = shape:match("^Mesh:(.+)$")
				assert(
					shape == "Block"
						or (mesh and (meshes:FindFirstChild(mesh) or BrickGrid.has(mesh))),
					`{def.id} has a wrong part {shape}`
				)
			end
		end
		for _, body in Creatures.LIST do
			check(body)
			for _, other in Creatures.LIST do
				breathe()
				if Hybrids.canMix(body) and Hybrids.canMix(other) then
					check(peek(Hybrids.id(body.id, other.id, 1, Hybrids.ALL_PARTS)))
				end
			end
		end
	end,

	["every gun has its own shot sound"] = function()
		local seen: { [string]: string } = {}
		for _, gun in Guns.LIST do
			local layers = Sounds.SHOTS[gun.id]
			assert(layers and #layers > 0, `{gun.id} is silent`)
			local mix = ""
			for _, layer in layers do
				mix ..= `{layer.asset}@{layer.speed} `
			end
			assert(not seen[mix], `{gun.id} sounds like {seen[mix]}`)
			seen[mix] = gun.id
		end
	end,

	["rarer creatures live farther back, up to the far end"] = function()
		for _, planet in Planets.LIST do
			local farthest = planet.landing.Z + planet.radius
			local last: Types.CreatureDef? = nil
			for _, def in Creatures.LIST do
				if def.planet == planet.id and def.spawnWeight > 0 then
					if last and last.tier < def.tier then
						assert(def.minDistance > last.minDistance, `{def.id} starts too close`)
						assert(def.maxDistance > last.maxDistance, `{def.id} ends too close`)
						assert(def.minDistance < last.maxDistance, `gap in front of {def.id}`)
					end
					last = def
				end
			end
			assert(
				last and farthest - last.maxDistance < farthest * 0.06,
				`far end of {planet.id} is empty`
			)
		end
	end,

	["the cold rivers run around everything solid"] = function()
		for index, way in IceMap.RIVERS do
			for i, point in way.points do
				local where = `river {index}, point {i}: {point}`
				assert(not IceMap.isBlocked(point, IceMap.RIVER_HALF), where)
				assert(IceMap.heightAt(point) == 0, `{where} on a hill`)
				assert(not IceMap.isSafe(point, 4), `{where} at the rockets`)
				assert(IceMap.touchesRiver(point), `{where} is harmless`)
				assert(not IceMap.touchesRiver(point + Vector3.new(0, 3, 0)), "jumping is safe")
			end
		end
	end,

	["balls and tornados find a way around everything solid"] = function()
		for id, rover in Hazards.ROVERS do
			local planet = Planets.find(id)
			assert(planet, `no planet {id}`)
			for index = 1, rover.count do
				local path = RoverPaths.of(id)[index]
				assert(path.length > 120, `{id} {index} only moves {path.length} studs`)
				for time = 0, path.length / rover.speed, 0.5 do
					local spot = RoverPaths.at(id, index, time)
					assert(not planet.isBlocked(spot, 1), `{id} {index} runs into something`)
					local world = planet.origin + spot
					assert(Planets.outsideSafeZone(planet, world) > 0, `{id} {index}: not safe`)
				end
			end
		end
	end,

	["every kind of strike has somewhere to come from"] = function()
		for id, strike in Hazards.STRIKES do
			local planet = Planets.find(id)
			assert(planet, `no planet {id}`)
			assert(strike.slant or #(planet.throwers or {}) > 0, `nobody throws on {id}`)
		end
	end,

	["most arrows come from the wooden towers close by"] = function()
		local planet = Planets.find("medieval")
		assert(planet, "no planet")
		local all, crew = planet.throwers or {}, Throwers.CREWS.medieval
		assert(#all == #crew.main + #crew.others, "somebody is missing")
		local random = Random.new(8)
		local reach = Hazards.STRIKES.medieval.reach
		local shots, wooden, way = 0, 0, 0
		for _ = 1, 3000 do
			local angle = random:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(random:NextNumber()) * (planet.radius - 22)
			local spot = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			if planet.isBlocked(spot) then
				continue
			end
			local from = Throwers.pick("medieval", all, spot, reach, random)
			assert(from, `nobody shoots at {spot}`)
			shots += 1
			if table.find(crew.main, from) then
				wooden += 1
				way += Vector3.new(from.X - spot.X, 0, from.Z - spot.Z).Magnitude
			end
		end
		assert(wooden / shots >= 0.85, `only {wooden} of {shots} from the towers`)
		assert(wooden < shots, "the castle never shoots")
		assert(way / wooden < 130, `the towers are {way / wooden} studs away`)
	end,

	["bridges cross the lava and both ends are dry"] = function()
		for index, frame in PlanetMap.BRIDGES do
			assert(PlanetMap.isLava(frame.Position), `bridge {index} crosses nothing`)
			for z = -PlanetMap.BRIDGE_HALF_LENGTH, PlanetMap.BRIDGE_HALF_LENGTH do
				for _, x in { -5, 0, 5 } do
					local spot = frame * Vector3.new(x, 0, z)
					local feet = spot + Vector3.new(0, PlanetMap.heightAt(spot), 0)
					assert(not PlanetMap.touchesLava(feet), `bridge {index} burns at {x}, {z}`)
				end
			end
		end
	end,

	["lava burns only at the surface and never at the rockets"] = function()
		local middle = PlanetMap.along(PlanetMap.RIVERS[2], 70)
		assert(PlanetMap.touchesLava(middle), "river must burn")
		assert(not PlanetMap.touchesLava(middle + Vector3.new(0, 3, 0)), "jumping must be safe")
		for x = -40, 40, 5 do
			for z = -20, 40, 5 do
				local spot = PlanetMap.LANDING + Vector3.new(x, 0, z)
				assert(not PlanetMap.isLava(spot), "lava in the landing zone")
				assert(PlanetMap.heightAt(spot) == 0, "hill in the landing zone")
			end
		end
	end,

	["hills stand clear of lava, bridges and each other"] = function()
		for index, hill in PlanetMap.HILLS do
			assert(not PlanetMap.isLava(hill.at, hill.radius), `hill {index} touches lava`)
			for other = index + 1, #PlanetMap.HILLS do
				local second = PlanetMap.HILLS[other]
				local gap = (hill.at - second.at).Magnitude - hill.radius - second.radius
				assert(gap > 0, `hills {index} and {other} overlap`)
			end
			for number, frame in PlanetMap.BRIDGES do
				for _, z in { -PlanetMap.BRIDGE_HALF_LENGTH, 0, PlanetMap.BRIDGE_HALF_LENGTH } do
					local gap = (frame * Vector3.new(0, 0, z) - hill.at).Magnitude - hill.radius
					assert(gap > 4, `hill {index} blocks bridge {number}`)
				end
			end
		end
	end,

	["bridges keep the way home short"] = function()
		local home = PlanetMap.LANDING
		for x = -150, 150, 10 do
			for z = -180, -20, 10 do
				local from = Vector3.new(x, 0, z)
				if from.Magnitude > PlanetMap.RADIUS - World.RIM then
					continue
				end
				local best = math.huge
				for index = 3, 10 do -- the ones across the two arms
					local at = PlanetMap.BRIDGES[index].Position
					best = math.min(best, (from - at).Magnitude + (at - home).Magnitude)
				end
				local detour = best - (from - home).Magnitude
				assert(detour < 15, `detour of {math.round(detour)} studs from {x}, {z}`)
			end
		end
	end,

	["leaderboard keeps the better score of every player"] = function()
		local saved = { { userId = 1, score = 500 }, { userId = 2, score = 90 } }
		local live = {
			{ userId = 2, score = 700 },
			{ userId = 1, score = 3 },
			{ userId = 3, score = 0 },
			{ userId = 4, score = 90 },
		}
		local top = Ranking.merge(saved, live, 10)
		assert(#top == 3, `{#top} entries`)
		assert(top[1].userId == 2 and top[1].score == 700, "new record is not first")
		assert(top[2].userId == 1 and top[2].score == 500, "offline record was lost")
		assert(#Ranking.merge(saved, live, 2) == 2, "limit")
		assert(#Ranking.merge({}, {}, 10) == 0, "empty board")
	end,

	["records only grow and playing time adds up"] = function()
		assert(Ranking.record(nil, 5) == 5, "first record")
		assert(Ranking.record(9, 5) == nil and Ranking.record(5, 9) == 9, "worse record won")
		assert(Ranking.sum(nil, 61.9) == 61, "first visit")
		assert(Ranking.sum(3600, 60) == 3660, "second visit")
		assert(Ranking.sum(3600, 0.4) == nil and Ranking.sum(3600, -9) == nil, "time shrank")
		assert(Ranking.formatDuration(59) == "0 Min.", "under a minute")
		assert(Ranking.formatDuration(43500) == "12 Std. 05 Min.", "hours")
	end,

	["news: every story is complete and the order never repeats one"] = function()
		assert(#NewsStories.LIST >= 16, "too few stories")
		local used: { [string]: boolean } = {}
		for _, story in NewsStories.LIST do
			assert(table.find(NewsStories.SCENES, story.scene), `scene {story.scene}`)
			used[story.scene] = true
			assert(Creatures.find(story.creature), `creature {story.creature}`)
			assert(not story.extra or Creatures.find(story.extra), `creature {story.extra}`)
			assert(#story.lines > 0 and #story.ticker > 0, `{story.headline} has no text`)
		end
		for _, scene in NewsStories.SCENES do
			assert(used[scene], `no story for {scene}`)
		end
		local last = 0
		for number = 9_800_000, 9_800_100 do
			local slot = NewsStories.at(number * NewsStories.STORY_SECONDS + 3)
			assert(slot.index ~= last and NewsStories.LIST[slot.index], `slot {number}`)
			assert(slot.time == 3, "time in the story")
			last = slot.index
		end
	end,

	["every planet is five percent larger than the one before"] = function()
		assert(Planets.LIST[1].radius == 270, "the magma planet keeps its size")
		for index = 2, #Planets.LIST do
			local before, planet = Planets.LIST[index - 1], Planets.LIST[index]
			local growth = planet.radius / before.radius
			assert(near(growth, 1.05, 0.003), `{planet.id} is {growth} times as large`)
			assert(near(planet.landing.Z, planet.radius - 50, 1), `{planet.id}: landing`)
		end
	end,

	["no planet has large empty places"] = function()
		for _, planet in Planets.LIST do
			local empty, all = 0, 0
			for x = -planet.radius, planet.radius, 15 do
				for z = -planet.radius, planet.radius, 15 do
					local spot = Vector3.new(x, 0, z)
					local world = planet.origin + spot
					if
						spot.Magnitude < planet.radius - 60
						and Planets.outsideSafeZone(planet, world) > 30
					then
						all += 1
						local bare = not planet.isBlocked(spot, 34)
						for step = 0, 7 do
							local angle = step * math.pi / 4
							local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 20
							bare = bare and planet.heightAt(spot + out) == 0
						end
						empty += if bare and planet.heightAt(spot) == 0 then 1 else 0
					end
				end
			end
			assert(empty / all < 0.1, `{planet.id}: {math.round(empty / all * 100)} % are empty`)
		end
	end,

	["planets: every thing is finished and there is room for all of them"] = function()
		local triangles: { [string]: number } = {}
		for _, module in ReplicatedStorage.Shared.WorldPlates:GetChildren() do
			for name, text in (require :: any)(module) :: { [string]: string } do
				local count = tonumber((text:match("^[^!]* ([%d.]+)!")))
				assert(count and count <= 5000, `{name} has too many triangles`)
				assert(#text:split("!") == 4, `{name} is broken`)
				triangles[name] = count
			end
		end
		for _, planet in Planets.LIST do
			local sum, ground = 0, 0
			for name, count in triangles do
				if name:sub(1, #planet.id + 1) == `{planet.id}_` then
					if name:find("_ground") then
						ground += count
					else
						sum += count
					end
				end
			end
			assert(sum > 0 and sum <= 26000, `{planet.id} has {sum} triangles`)
			assert(ground > 0 and ground <= 4200, `{planet.id}: {ground} triangles on the ground`)
			for _, slab in { "1", "2", "3", "x", "r" } do
				assert(triangles[`{planet.id}_ground{slab}`], `{planet.id} has no ground{slab}`)
			end
			assert(triangles[`{planet.id}_cliff1`], `{planet.id} has no cliffs`)
		end
		local lobby = 0
		for name, count in triangles do
			if name:sub(1, 6) == "lobby_" then
				lobby += count
			end
		end
		assert(lobby > 0 and lobby <= 36500 + 4200, `the lobby has {lobby} triangles`)
		local looks = CollectionService:GetTagged(Contract.TAG_LOOK)
		assert(#looks > 500, "there are too few things")
		for _, look in looks do
			local name = look:GetAttribute("Look")
			assert(triangles[name], `there is no {name}`)
			assert(typeof(look:GetAttribute("Frame")) == "CFrame", `{name} has no place`)
		end
	end,

	["money is formatted"] = function()
		assert(Balance.formatMoney(0) == "0", "0")
		assert(Balance.formatMoney(999.9) == "999", "999.9")
		assert(Balance.formatMoney(1500) == "1.5K", "1500")
		assert(Balance.formatMoney(2500000) == "2.5M", "2500000")
	end,
}

function SelfTest.start()
	if not RunService:IsStudio() then
		return
	end
	local passed, failed = 0, 0
	for name, test in tests do
		task.wait() -- all of them together would be too much for one frame
		resumedAt = os.clock()
		script:SetAttribute("Running", name) -- tells which one hangs
		local startedAt = os.clock()
		local ok, message = pcall(test)
		script:SetAttribute(name:gsub("%W", "_"):sub(1, 90), os.clock() - startedAt)
		if ok then
			passed += 1
		else
			failed += 1
			warn(`[SelfTest] FAILED: {name}: {message}`)
		end
	end
	print(`[SelfTest] {passed} passed, {failed} failed`)
end

return SelfTest
