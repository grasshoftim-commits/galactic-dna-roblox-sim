--!strict
-- Pure economy and chase math shared by server (authoritative) and UI (display).

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Guns = require(Shared.Guns)
local MutationLogic = require(script.Parent.MutationLogic)

local Balance = {}

-- Factor of all extra mutations together; the UFO trait multiplies the other one.
function Balance.traitMultiplier(trait: string, ufo: boolean?): number
	local info = MutationLogic.traitInfo(trait)
	return (if info then info.multiplier else 1) * (if ufo then Config.UFO_MULTIPLIER else 1)
end

function Balance.income(
	creatureId: string,
	quality: number,
	trait: string,
	ufo: boolean?,
	size: string? -- nil is the normal one
): number
	local multiplier = Balance.traitMultiplier(trait, ufo) * MutationLogic.sizeInfo(size).multiplier
	return math.floor(Creatures.get(creatureId).income * quality * multiplier * 10 + 0.5) / 10
end

function Balance.stunSeconds(creatureId: string, gunId: string): number
	return Creatures.get(creatureId).stunSeconds * Guns.get(gunId).power
end

-- Every doubling of the training value makes the player faster by the same step, so training is worth
-- it for ever. `boost` from the upgrade tree makes the start faster; the maximum stays the same.
function Balance.walkSpeed(speed: number, boost: number?): number
	local start = Config.WALK_SPEED * (1 + (boost or 0))
	local wanted = Config.SPEED_STEP * math.log(1 + speed / Config.SPEED_UNIT, 2)
	-- Close to the maximum the steps get smaller.
	local room = Config.WALK_SPEED_MAX - start
	return start + room * (1 - math.exp(-wanted / room))
end

-- What is left of the own speed: `pace` is the share chosen at the regulator, and the lobby has a
-- limit for everybody.
function Balance.limitSpeed(walkSpeed: number, pace: number, inLobby: boolean): number
	local wanted = math.max(walkSpeed * pace, math.min(walkSpeed, Config.WALK_SPEED_MIN))
	return if inLobby then math.min(wanted, Config.LOBBY_SPEED_MAX) else wanted
end

-- The training value that gives this walking speed, the opposite of walkSpeed; nil if nobody can be
-- so fast.
function Balance.trainingFor(walkSpeed: number, boost: number?): number?
	local start = Config.WALK_SPEED * (1 + (boost or 0))
	local room = Config.WALK_SPEED_MAX - start
	local share = (walkSpeed - start) / room
	if share <= 0 then
		return 0
	elseif share >= 0.98 then
		return nil
	end
	local wanted = -math.log(1 - share) * room
	return Config.SPEED_UNIT * (2 ^ (wanted / Config.SPEED_STEP) - 1)
end

-- Training value for every gain on a treadmill of this level: 1, 2, 3, 5, 6, 9, ...
function Balance.trainGain(level: number, boost: number?): number
	local gain = level + (level - 1) ^ 2 // 6
	return math.max(1, math.round(gain * (1 + (boost or 0))))
end

-- Price of the next level, or nil at the maximum.
function Balance.treadmillCost(level: number): number?
	return Config.TREADMILL_COSTS[level]
end

-- Income factor of a player with this many rebirths.
function Balance.rebirthMultiplier(rebirths: number): number
	return 1 + Config.REBIRTH_BONUS * rebirths
end

-- German text of a factor: 1,5
function Balance.formatFactor(factor: number): string
	return (string.gsub(string.format("%.4g", factor), "%.", ","))
end

-- Price of the next rebirth, or nil after the last one.
function Balance.rebirthCost(rebirths: number): number?
	return Config.REBIRTH_COSTS[rebirths + 1]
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

-- Slowest walking speed that is enough to steal DNA here and get home, with a little reserve.
function Balance.escapeSpeed(
	homeDistance: number,
	range: number,
	stunSeconds: number,
	chaseSpeed: number
): number
	local low, high = 1, chaseSpeed + homeDistance / stunSeconds
	for _ = 1, 24 do
		local middle = (low + high) / 2
		if Balance.canEscape(homeDistance, range, middle, stunSeconds, chaseSpeed) then
			high = middle
		else
			low = middle
		end
	end
	return high * 1.08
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
	local suffixes =
		{ "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td", "Qd" }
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
