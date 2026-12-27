--!strict
-- Checks the pure game rules at every start in Studio and reports to the Output window.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Hybrids = require(ReplicatedStorage.Shared.Hybrids)
local Lab = require(script.Parent.Parent.Build.Lab)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local MachineSkins = require(script.Parent.Parent.Build.MachineSkins)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Pen = require(script.Parent.Parent.Build.Pen)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local Planets = require(ReplicatedStorage.Shared.Planets)
local Ranking = require(ReplicatedStorage.Shared.Util.Ranking)
local Research = require(ReplicatedStorage.Shared.Research)
local Sounds = require(ReplicatedStorage.Shared.Sounds)
local TrainingLogic = require(ReplicatedStorage.Shared.Util.TrainingLogic)
local TreadmillSkins = require(script.Parent.Parent.Build.TreadmillSkins)
local Types = require(ReplicatedStorage.Shared.Types)
local World = require(script.Parent.World)

local SelfTest = {}

local function near(a: number, b: number, tolerance: number): boolean
	return math.abs(a - b) <= tolerance
end

local tests: { [string]: () -> () } = {
	["mutation odds always add up to 100 %"] = function()
		for a = 1, 6 do
			for b = 1, 6 do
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
		for a = 1, 6 do
			for b = 1, 6 do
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

	["the upgrade tree grows in all directions"] = function()
		local owned: Research.Owned = {}
		local cells: { [string]: string } = { ["0,0"] = "core" }
		local left, right, up, down = 0, 0, 0, 0
		for _, branch in Research.BRANCHES do
			local value, cost = 0, 0
			for _, node in Research.NODES do
				if node.branch == branch then
					assert(node.value >= value and node.cost > cost, `{node.id} is no step up`)
					value, cost = node.value, node.cost
					local before = if node.needs then Research.find(node.needs) else nil
					assert(node.needs == nil or before, `{node.id} needs something unknown`)
					local fromX = if before then before.x else 0
					local fromY = if before then before.y else 0
					local steps = math.abs(node.x - fromX) + math.abs(node.y - fromY)
					assert(steps == 1, `{node.id} is not next to the one before it`)
					local cell = `{node.x},{node.y}`
					assert(not cells[cell], `{node.id} covers {cells[cell]}`)
					cells[cell] = node.id
					left, right = math.min(left, node.x), math.max(right, node.x)
					down, up = math.min(down, node.y), math.max(up, node.y)
					assert(Research.state(node, owned) == "Open", `{node.id} cannot be reached`)
					owned[node.id] = true
				end
			end
		end
		local reach = Research.REACH
		assert(left == -reach.X and right == reach.X, "width of the tree")
		assert(down == -reach.Y and up == reach.Y, "height of the tree")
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
		for a = 1, 6 do
			for b = 1, 6 do
				local chance = MutationLogic.ultraChance(a, b)
				assert(near(chance, MutationLogic.ultraChance(b, a), 1e-9), "order must not matter")
				assert(
					a == 6 or MutationLogic.ultraChance(a + 1, b) > chance,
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
				if not Hybrids.canMix(base.id) or not Hybrids.canMix(other.id) then
					continue
				end
				mixed += 1
				local all = Hybrids.ALL_PARTS
				local name = Creatures.get(Hybrids.id(base.id, other.id, 3, all)).name
				assert(not names[name], `{name} exists twice`)
				names[name] = true
				for parts = 1, all do
					local id = Hybrids.id(base.id, other.id, 3, parts)
					local def = Creatures.get(id)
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
				local def = Creatures.get(Hybrids.id(base.id, other.id, 3, all))
				local ultra = Creatures.get(Hybrids.id(base.id, other.id, Hybrids.ULTRA_TIER, all))
				assert(ultra.ultra and #ultra.body > #def.body, `{ultra.name} looks ordinary`)
				assert(ultra.income > def.income, `{ultra.name} earns too little`)
			end
		end
		assert(mixed == 121, `{mixed} pairs`)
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
		assert(same.income == weak.income and not same.strongBody, "bonus for equal parents")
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
		assert(looks == 3, "Gold, Rainbow and Shiny")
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

	["five fusion upgrades improve quality and events"] = function()
		local costs = Config.FUSION_COSTS
		assert(#costs == 5, `{#costs} upgrades`)
		local gold = assert(MutationLogic.traitInfo("Gold"), "no Gold")
		local event = assert(MutationLogic.eventInfo("gold"), "no event")
		for level = 1, #costs do
			assert(Balance.fusionCost(level) == costs[level], `cost of level {level}`)
			assert(level == 1 or costs[level] > costs[level - 1], `level {level} is too cheap`)
			local worst, best = MutationLogic.qualityRange(level)
			local betterWorst, betterBest = MutationLogic.qualityRange(level + 1)
			assert(betterWorst > worst and betterBest > best, `quality of level {level + 1}`)
			assert(
				MutationLogic.traitChance(gold, level + 1, event)
					> MutationLogic.traitChance(gold, level, event),
				`event at level {level + 1}`
			)
			assert(MutationLogic.traitChance(gold, level, nil) == gold.chance, "no event, no bonus")
		end
		assert(Balance.fusionCost(#costs + 1) == nil, "there must be a maximum")
	end,

	["fusion events take turns and never push the chances over 100 %"] = function()
		local seen: { [string]: boolean } = {}
		local period = Config.FUSION_EVENT_PERIOD
		for slot = 0, #Config.FUSION_EVENTS - 1 do
			local start = slot * period
			local event, ends = MutationLogic.eventAt(start + 1)
			assert(event and ends == start + Config.FUSION_EVENT_SECONDS, `event {slot}`)
			seen[event.id] = true
			local pause, starts = MutationLogic.eventAt(start + period - 1)
			assert(not pause and starts == start + period, `pause after event {slot}`)
			local sum = 0
			for _, trait in Config.TRAITS do
				sum += MutationLogic.traitChance(trait, #Config.FUSION_COSTS + 1, event)
			end
			assert(MutationLogic.traitInfo(event.trait), `{event.id} has no mutation`)
			assert(sum < 1, `chances add up to {sum}`)
		end
		for _, event in Config.FUSION_EVENTS do
			assert(seen[event.id], `{event.id} never happens`)
		end
	end,

	["the show number grows with the rarity"] = function()
		for tier = 2, #Creatures.RARITY_NAMES do
			assert(
				MutationLogic.showOdds(tier, "None") > MutationLogic.showOdds(tier - 1, "None"),
				`tier {tier}`
			)
		end
		for index = 2, #Config.TRAITS do
			assert(Config.TRAITS[index - 1].hype > Config.TRAITS[index].hype, `trait {index}`)
		end
		for tier, odds in Config.SHOW_ODDS do
			local after = Config.SHOW_STAGES[tier + 1] or math.huge
			assert(odds >= Config.SHOW_STAGES[tier] and odds < after, `tier {tier} has no own show`)
		end
	end,

	["every fusion machine is mightier than the one before and fits"] = function()
		assert(#MachineSkins.LIST == #Config.FUSION_COSTS + 1, "every level needs its own look")
		local height, parts = 0, 0
		for level = 1, #MachineSkins.LIST do
			local skin = MachineSkins.build(level, CFrame.identity)
			local top, count, reach = 0, 0, 0
			for _, piece in skin:GetDescendants() do
				if piece:IsA("BasePart") then
					local at = piece.Position
					top = math.max(top, at.Y)
					reach = math.max(reach, Vector2.new(at.X, at.Z).Magnitude)
					count += 1
				end
			end
			skin:Destroy()
			assert(top > height, `level {level} is not taller: {top}`)
			assert(count > parts, `level {level} has only {count} parts`)
			assert(reach <= MachineSkins.RADIUS, `level {level} reaches {reach}`)
			assert(top < 21, `level {level} touches the roof`)
			height, parts = top, count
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
			assert(better.cooldown <= worse.cooldown, `{better.id} is slower`)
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
				Balance.treadmillMultiplier(level + 1) > Balance.treadmillMultiplier(level),
				`level {level + 1} does not help`
			)
		end
		assert(Balance.treadmillMultiplier(1) == 1, "level 1 must be the basic gain")
		assert(Balance.treadmillCost(#costs + 1) == nil, "there must be a maximum")
	end,

	["five upgrades take the enclosure from 10 to 20 creatures"] = function()
		local costs = Config.LAB_COSTS
		assert(#costs == 5, `{#costs} upgrades`)
		assert(Balance.penCapacity(1) == 10, "a new enclosure holds 10")
		for level = 1, #costs do
			assert(level == 1 or costs[level] > costs[level - 1], `level {level} is too cheap`)
			assert(
				Balance.penCapacity(level + 1) == Balance.penCapacity(level) + 2,
				`level {level + 1} must add 2 places`
			)
		end
		assert(Balance.labCost(#costs + 1) == nil, "there must be a maximum")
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
					assert(height < 1, `rock in lab {lab.index} at {x}, {z}: {height}`)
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
		local things: { { at: Vector3, radius: number } } = { ElectroMap.TOWER }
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
		local levels = #Config.TREADMILL_COSTS + 1
		assert(#TreadmillSkins.LIST == levels, "every level needs its own look")
		local height, parts = 0, 0
		for level = 1, levels do
			local skin = TreadmillSkins.build(level, CFrame.identity)
			local top, count = 0, 0
			for _, piece in skin:GetDescendants() do
				if piece:IsA("BasePart") then
					top = math.max(top, piece.Position.Y)
					count += 1
				end
			end
			skin:Destroy()
			assert(top > height, `level {level} is not taller`)
			assert(count > parts, `level {level} has fewer parts`)
			height, parts = top, count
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

	["every creature is catchable, rare ones only with better guns"] = function()
		local function escapes(id: string, gun: string, range: number, speed: number): boolean
			local def = Creatures.get(id)
			local distance = (def.minDistance + def.maxDistance) / 2 - Config.SECURE_RANGE + 24 -- back row of pads
			return Balance.canEscape(
				distance,
				range,
				Balance.walkSpeed(speed),
				Balance.stunSeconds(id, gun),
				def.chaseSpeed
			)
		end
		assert(escapes("spark_hedgehog", "spark", 40, 0), "hedgehog must be easy")
		assert(escapes("volcano_turtle", "spark", 30, 0), "turtle must work with the first gun")
		assert(not escapes("inferno_shark", "spark", 30, 0), "shark must need more")
		assert(escapes("inferno_shark", "plasma", 30, 0), "shark must work with the plasma gun")
		assert(escapes("inferno_shark", "spark", 30, 3000), "shark must work with training")
		assert(escapes("spark_mouse", "spark", 30, 0), "mouse must be easy")
		assert(escapes("storm_dragon", "quantum", 15, 0), "dragon must be possible")
		assert(not escapes("comet_lion", "frost", 30, 0), "lion must stay hard")
		assert(escapes("comet_lion", "quantum", 15, 0), "lion must be possible")
		assert(not escapes("volcano_dragon", "plasma", 30, 0), "volcano dragon must be the hardest")
		assert(escapes("volcano_dragon", "quantum", 15, 3000), "volcano dragon must be possible")
	end,

	["six lava creatures, one per rarity up to Mythical, look mightier and mightier"] = function()
		local tier, glow = 0, -1
		for _, def in Creatures.LIST do
			if def.planet == "magma" and def.spawnWeight > 0 then
				tier += 1
				assert(def.tier == tier, `{def.id} has tier {def.tier}`)
				local aura = def.aura
				assert(aura, `{def.id} has no aura`)
				local power = aura.light + aura.embers + aura.flames
				assert(power > glow, `{def.id} looks too plain`)
				glow = power
			end
		end
		assert(tier == 6 and Creatures.RARITY_NAMES[tier] == "Mythical", `{tier} creatures`)
	end,

	["creatures and mutants are blocky toys without balls"] = function()
		local meshes = ReplicatedStorage.Shared.CreatureMeshes
		local function check(def: Types.CreatureDef)
			for _, part in def.body do
				local shape = part[1] :: string
				local mesh = shape:match("^Mesh:(.+)$")
				assert(
					shape == "Block" or (mesh and meshes:FindFirstChild(mesh)),
					`{def.id} has a wrong part {shape}`
				)
			end
		end
		for _, body in Creatures.LIST do
			check(body)
			for _, other in Creatures.LIST do
				if Hybrids.canMix(body.id) and Hybrids.canMix(other.id) then
					check(Creatures.get(Hybrids.id(body.id, other.id, 1, Hybrids.ALL_PARTS)))
				end
			end
		end
	end,

	["every gun has its own shot sound"] = function()
		local seen: { [string]: string } = {}
		for _, gun in Guns.LIST do
			local layers = Sounds.SHOTS[gun.id]
			assert(layers and #layers > 0, `{gun.id} is silent`)
			for _, layer in layers do
				assert(not seen[layer.asset], `{gun.id} sounds like {seen[layer.asset]}`)
				seen[layer.asset] = gun.id
			end
		end
	end,

	["rarer creatures live farther back, up to the far end"] = function()
		for _, planet in Planets.LIST do
			local farthest = planet.landing.Z + planet.radius
			local last: Types.CreatureDef? = nil
			for _, def in Creatures.LIST do
				if def.planet == planet.id and def.spawnWeight > 0 then
					if last then
						assert(def.minDistance > last.minDistance, `{def.id} starts too close`)
						assert(def.maxDistance > last.maxDistance, `{def.id} ends too close`)
						assert(def.minDistance < last.maxDistance, `gap in front of {def.id}`)
					end
					last = def
				end
			end
			assert(last and farthest - last.maxDistance < 40, `far end of {planet.id} is empty`)
		end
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
				for index = 3, #PlanetMap.BRIDGES do -- the ones across the two arms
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

	["money is formatted"] = function()
		assert(Balance.formatMoney(0) == "0", "0")
		assert(Balance.formatMoney(999.9) == "999", "999.9")
		assert(Balance.formatMoney(1500) == "1.5K", "1500")
		assert(Balance.formatMoney(2500000) == "2.5M", "2500000")
	end,
}

function SelfTest.init()
	if not RunService:IsStudio() then
		return
	end
	local passed, failed = 0, 0
	for name, test in tests do
		local ok, message = pcall(test)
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
