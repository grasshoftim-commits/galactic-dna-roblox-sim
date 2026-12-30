--!strict
-- How a walking body gets to a place: it speeds up and brakes, and it has to turn before it can go
-- somewhere else, so its way is a curve. Used by the wild creatures on the server and by the ones
-- in the enclosure on the clients. X and Y of all vectors are X and Z of the world; a heading of 0
-- looks to -Z, like every creature.

local Config = require(script.Parent.Parent.Config)

export type State = { heading: number, spin: number, pace: number }

export type Gait = {
	cruise: number, -- studs per second
	push: number, -- acceleration
	turn: number, -- radians per second on the spot
}

local Steer = {}

local STUDS = 7 -- a creature of this size walks with Config.WANDER_SPEED
local BRAKE = 1.6 -- times the acceleration

function Steer.new(heading: number): State
	return { heading = heading, spin = 0, pace = 0 }
end

-- What suits a body of this size; `temper` from 0 (slow) to 1 (lively).
function Steer.gait(size: Vector3, temper: number): Gait
	local bulk = math.max((size.X * size.Y * size.Z) ^ (1 / 3), 0.5)
	local cruise = Config.WANDER_SPEED
		* math.clamp((bulk / STUDS) ^ 0.4, 0.75, 1.6)
		* (0.75 + 0.5 * temper)
	return {
		cruise = cruise,
		push = cruise / (0.4 + 0.045 * math.min(bulk, 30)),
		turn = math.clamp(3 * (STUDS / bulk) ^ 0.6, 0.8, 4),
	}
end

function Steer.forward(state: State): Vector2
	return Vector2.new(-math.sin(state.heading), -math.cos(state.heading))
end

-- Turn from the heading to a direction, between -pi and pi.
function Steer.angleTo(state: State, way: Vector2): number
	return (math.atan2(-way.X, -way.Y) - state.heading + math.pi) % (math.pi * 2) - math.pi
end

local function advance(state: State, spin: number, pace: number, push: number, dt: number): Vector2
	state.spin += (spin - state.spin) * (1 - math.exp(-7 * dt))
	state.heading = (state.heading + state.spin * dt) % (math.pi * 2)
	state.pace += math.clamp(pace - state.pace, -push * BRAKE * dt, push * dt)
	return Steer.forward(state) * state.pace * dt
end

-- One step of `dt` seconds along `way`, the vector to the goal. `through`: it goes on from there
-- and does not brake. Returns how far it moves.
function Steer.towards(
	state: State,
	way: Vector2,
	gait: Gait,
	dt: number,
	through: boolean?
): Vector2
	local angle = Steer.angleTo(state, way)
	-- First the turn, then the way.
	local facing = math.clamp((math.cos(angle) - 0.15) / 0.75, 0, 1)
	local pace = gait.cruise * facing
	if not through then
		pace = math.min(pace, math.sqrt(2 * gait.push * way.Magnitude))
	end
	local spin = math.clamp(angle * 3.5, -gait.turn, gait.turn)
	return advance(state, spin, pace, gait.push, dt)
end

-- Comes to a stop.
function Steer.halt(state: State, gait: Gait, dt: number): Vector2
	return advance(state, 0, 0, gait.push, dt)
end

return Steer
