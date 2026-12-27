--!strict
-- Pure economy and chase math shared by server (authoritative) and UI (display).

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Guns = require(Shared.Guns)
local MutationLogic = require(script.Parent.MutationLogic)

local Balance = {}

function Balance.income(creatureId: string, quality: number, trait: string): number
	local info = MutationLogic.traitInfo(trait)
	local multiplier = if info then info.multiplier else 1
	return math.floor(Creatures.get(creatureId).income * quality * multiplier * 10 + 0.5) / 10
end

function Balance.stunSeconds(creatureId: string, gunId: string): number
	return Creatures.get(creatureId).stunSeconds * Guns.get(gunId).power
end

-- Quick gains at first, then flatter and flatter, so the character always stays controllable.
-- `boost` from the upgrade tree makes the first step faster; the maximum stays the same.
function Balance.walkSpeed(speed: number, boost: number?): number
	local start = Config.WALK_SPEED * (1 + (boost or 0))
	return start + (Config.WALK_SPEED_MAX - start) * speed / (speed + Config.SPEED_HALFWAY)
end

-- How much more a treadmill of this level trains than a new one.
function Balance.treadmillMultiplier(level: number): number
	return 1 + Config.TREADMILL_BONUS * (level - 1)
end

-- Price of the next level, or nil at the maximum.
function Balance.treadmillCost(level: number): number?
	return Config.TREADMILL_COSTS[level]
end

-- How many creatures fit into the enclosure of a lab of this level.
function Balance.penCapacity(labLevel: number): number
	return Config.PEN_CAPACITY + (labLevel - 1) * Config.PEN_CAPACITY_STEP
end

-- Price of the next rocket level, or nil at the maximum.
function Balance.rocketCost(rocketLevel: number): number?
	return Config.ROCKET_COSTS[rocketLevel]
end

-- Price of the next level of the fusion machine, or nil at the maximum.
function Balance.fusionCost(fusionLevel: number): number?
	return Config.FUSION_COSTS[fusionLevel]
end

-- Price of the next lab level, or nil at the maximum.
function Balance.labCost(labLevel: number): number?
	return Config.LAB_COSTS[labLevel]
end

-- Can a player who shoots from `range`, grabs the DNA and runs straight home make it?
function Balance.canEscape(
	homeDistance: number,
	range: number,
	runSpeed: number,
	stunSeconds: number,
	chaseSpeed: number
): boolean
	local headStart = runSpeed * stunSeconds - range
	if headStart < 0 then
		return false
	end
	if headStart >= homeDistance or chaseSpeed <= runSpeed then
		return true
	end
	local secondsHome = (homeDistance - headStart) / runSpeed
	local secondsToCatch = headStart / (chaseSpeed - runSpeed)
	return secondsToCatch >= secondsHome
end

-- Income per second, with one decimal while it is small.
function Balance.formatIncome(income: number): string
	if income >= 1000 then
		return Balance.formatMoney(income)
	end
	local text = string.format("%.1f", income):gsub("%.0$", ""):gsub("%.", ",")
	return text
end

function Balance.formatMoney(amount: number): string
	local suffixes = { "", "K", "M", "B", "T" }
	local index = 1
	while amount >= 1000 and index < #suffixes do
		amount /= 1000
		index += 1
	end
	if index == 1 then
		return tostring(math.floor(amount))
	end
	return string.format("%.1f%s", math.floor(amount * 10) / 10, suffixes[index])
end

return Balance
