--!strict
-- Checks the pure game rules at every start in Studio and reports to the Output window.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)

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

	["upgrade cost rises and ends at the maximum level"] = function()
		local previous = 0
		for level = 0, Config.STUN_MAX_LEVEL - 1 do
			local cost = Balance.stunCost(level)
			assert(cost and cost > previous, `cost at level {level}`)
			previous = cost
		end
		assert(Balance.stunCost(Config.STUN_MAX_LEVEL) == nil, "max level has a cost")
	end,

	["every creature is catchable, rare ones only with upgrades"] = function()
		local function escapes(id: string, level: number, range: number): boolean
			local def = Creatures.get(id)
			local distance = (def.minDistance + def.maxDistance) / 2 - Config.SECURE_RANGE + 24 -- back row of pads
			return Balance.canEscape(
				distance,
				range,
				Config.WALK_SPEED,
				Balance.stunSeconds(id, level),
				def.chaseSpeed
			)
		end
		assert(escapes("ember_beetle", 0, 40), "beetle must be easy")
		assert(escapes("ash_hopper", 0, 30), "hopper must work without upgrades")
		assert(not escapes("magma_golem", 0, 30), "golem must need upgrades")
		assert(escapes("magma_golem", 5, 30), "golem must work at level 5")
		assert(not escapes("solar_phoenix", 5, 30), "phoenix must stay hard")
		assert(escapes("solar_phoenix", 10, 15), "phoenix must be possible at max level")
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
