--!strict
-- How fast a trained player walks, and how hard the creatures of a planet are to outrun. Every
-- planet and every rarity asks for its own training value, called Tempo in the game; the speed of a
-- creature follows from it.

local Config = require(script.Parent.Parent.Config)

local Pace = {}

local BOOST_SHARE = 0.2 -- of the upgrade tree that also helps without any training
local RESERVE = 1.15 -- the chase leaves a player with the wanted Tempo this much air
local APPROACH = 20 -- studs from the shot to the creature

-- Studs per second. The first training helps a lot, later steps need more and more.
function Pace.walkSpeed(training: number, boost: number?): number
	local start = Config.WALK_SPEED * (1 + (boost or 0) * BOOST_SHARE)
	local doublings = math.log(1 + training / Config.SPEED_UNIT, 2)
	return math.min(
		start + Config.SPEED_STEP * doublings ^ Config.SPEED_CURVE,
		Config.WALK_SPEED_MAX
	)
end

-- The opposite; nil if nobody can be so fast.
function Pace.trainingFor(walkSpeed: number, boost: number?): number?
	local start = Config.WALK_SPEED * (1 + (boost or 0) * BOOST_SHARE)
	if walkSpeed <= start then
		return 0
	elseif walkSpeed >= Config.WALK_SPEED_MAX then
		return nil
	end
	local doublings = ((walkSpeed - start) / Config.SPEED_STEP) ^ (1 / Config.SPEED_CURVE)
	return Config.SPEED_UNIT * (2 ^ doublings - 1)
end

-- Tempo that the creatures of a planet ask for: `planet` 1 is the first one, `step` 1 its most
-- common rarity.
function Pace.wantedTempo(planet: number, step: number): number
	return Config.TEMPO_FIRST
		* Config.TEMPO_PER_PLANET ^ (planet - 1)
		* Config.TEMPO_PER_RARITY ^ (step - 1)
end

-- How fast a creature may run so that a player with this Tempo just gets home with its DNA.
function Pace.chaseSpeed(tempo: number, stunSeconds: number, homeDistance: number): number
	local run = Pace.walkSpeed(tempo) / RESERVE
	local headStart = math.max(run * stunSeconds - APPROACH, 1)
	local rest = math.max(homeDistance - headStart, homeDistance * 0.3)
	return run + run * headStart / rest
end

Pace.APPROACH = APPROACH

return table.freeze(Pace)
