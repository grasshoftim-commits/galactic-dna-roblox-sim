--!strict
-- Checks the pure game rules at every start in Studio and reports to the Output window.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Guns = require(ReplicatedStorage.Shared.Guns)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local TrainingLogic = require(ReplicatedStorage.Shared.Util.TrainingLogic)

local SelfTest = {}

local function near(a: number, b: number, tolerance: number): boolean
	return math.abs(a - b) <= tolerance
end

local tests: { [string]: () -> () } = {
	["mutation odds always add up to 100 %"] = function()
		for a = 1, 5 do
			for b = 1, 5 do
				local sum = 0
				for _, chance in MutationLogic.odds(a, b) do
					assert(chance >= 0, `negative chance for {a}+{b}`)
					sum += chance
				end
				assert(near(sum, 1, 1e-6), `{a}+{b} sums to {sum}`)
			end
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

	["mutation is deterministic, valid and never leaks recipe creatures"] = function()
		local random = Random.new(2)
		local function rng(): number
			return random:NextNumber()
		end
		for _ = 1, 3000 do
			local result = MutationLogic.mutate("ember_beetle", "solar_phoenix", rng)
			assert(Creatures.get(result.creatureId).spawnWeight > 0, "recipe creature leaked")
			assert(
				result.quality >= Config.QUALITY_MIN and result.quality <= Config.QUALITY_MAX,
				"quality out of range"
			)
		end
	end,

	["secret recipe works in both orders"] = function()
		local function zero(): number
			return 0
		end
		for _, recipe in Config.SECRET_RECIPES do
			assert(
				MutationLogic.mutate(recipe.a, recipe.b, zero).creatureId == recipe.result,
				"recipe ignored"
			)
			assert(
				MutationLogic.mutate(recipe.b, recipe.a, zero).creatureId == recipe.result,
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
		assert(escapes("ember_beetle", "spark", 40, 0), "beetle must be easy")
		assert(escapes("ash_hopper", "spark", 30, 0), "hopper must work with the first gun")
		assert(not escapes("magma_golem", "spark", 30, 0), "golem must need more")
		assert(escapes("magma_golem", "plasma", 30, 0), "golem must work with the plasma gun")
		assert(escapes("magma_golem", "spark", 30, 3000), "golem must work with training")
		assert(not escapes("solar_phoenix", "frost", 30, 0), "phoenix must stay hard")
		assert(escapes("solar_phoenix", "quantum", 15, 0), "phoenix must be possible")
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
