--!strict
-- What only one kind of creature does: lions roar, horses rear up, cats arch their back, gorillas
-- drum on their chest. Motion plays one of them now and then between the little things of Idle.
-- Mutants have the gestures of the parent that gave them the body.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Gait = require(script.Parent.Gait)
local Hybrids = require(Shared.Hybrids)
local Idle = require(script.Parent.Idle)

type Act = Gait.Act
type Show = Idle.Show

local Gestures = {}

local sin, cos, abs, pi = math.sin, math.cos, math.abs, math.pi

-- 0 before `from`, 1 after `to`.
local function ease(share: number, from: number, to: number): number
	local x = math.clamp((share - from) / (to - from), 0, 1)
	return x * x * (3 - 2 * x)
end

-- Goes up between the first two moments and down between the others.
local function hold(share: number, up: number, high: number, down: number, gone: number): number
	return ease(share, up, high) * (1 - ease(share, down, gone))
end

-- Up slowly, down in a moment: a foot or a fist that hits the ground at `to`.
local function blow(share: number, from: number, to: number): number
	local x = (share - from) / (to - from)
	return if x > 0 and x < 1 then ease(x, 0, 0.6) * (1 - ease(x, 0.8, 1)) else 0
end

-- The body gives way right after a blow.
local function shock(share: number, at: number): number
	local since = share - at
	return if since > 0 then math.exp(-since * 14) * math.min(since * 40, 1) else 0
end

-- Takes a breath, then roars until the end.
local function roar(act: Act, t: number, share: number, from: number)
	local deep = hold(share, 0, from * 0.8, from, from + 0.1)
	local loud = hold(share, from, from + 0.1, 0.84, 1)
	act.nod = -0.8 * deep + (0.85 + sin(t * 31) * 0.06) * loud
	act.crouch = 0.45 * deep - 0.12 * loud
	act.arch = 0.4 * deep - 0.8 * loud
	act.roar = loud
	act.turn = sin(t * 1.9) * 0.35 * loud
	act.tilt = sin(t * 2.7) * 0.18 * loud
end

local LIST: { [string]: Show } = {}

local function add(
	name: string,
	seconds: number,
	sound: string?,
	soundAt: number?,
	play: (act: Act, t: number, share: number) -> ()
)
	LIST[name] = {
		name = name,
		seconds = seconds,
		forms = {},
		play = play,
		sound = sound,
		soundAt = soundAt,
	}
end

-- Cats, bears and monsters -------------------------------------------------

add("Roar", 3, "lionRoar", 0.22, function(act, t, share)
	roar(act, t, share, 0.24)
	act.sweep = sin(t * 5) * 0.4
end)

-- Stamps twice before it.
add("StompRoar", 4.2, "longRoar", 0.42, function(act, t, share)
	roar(act, t, math.max((share - 0.3) / 0.7, 0), 0.18)
	act.stamp = blow(share, 0, 0.15) + blow(share, 0.16, 0.31)
	act.crouch = (act.crouch or 0) + 0.45 * (shock(share, 0.145) + shock(share, 0.3))
	act.spread = (act.roar or 0) * 0.8
	act.sweep = sin(t * 3) * 0.35
end)

-- Dragons: up with the chest, wings wide open.
add("WingRoar", 3.8, "longRoar", 0.26, function(act, t, share)
	roar(act, t, share, 0.26)
	local open = hold(share, 0.15, 0.34, 0.82, 1)
	act.spread = 1.25 * open + sin(t * 9) * 0.1 * open
	act.rear = 0.5 * open
	act.arms = 0.5 * open
	act.sweep = sin(t * 2.4) * 0.4 * open
end)

add("ArchHiss", 3, "catHiss", 0.3, function(act, t, share)
	local high = hold(share, 0.05, 0.3, 0.78, 1)
	act.arch = 1.7 * high
	act.crouch = -0.45 * high
	act.nod = -0.45 * high
	act.tilt = 0.25 * high + sin(t * 37) * 0.04 * high
	act.turn = 0.35 * high
	act.roar = 0.5 * hold(share, 0.28, 0.34, 0.6, 0.75)
	act.thrust = 0.5 * hold(share, 0.28, 0.33, 0.4, 0.6)
	act.sweep = sin(t * 11) * 0.5 * high
end)

add("Howl", 4.2, "wolfHowl", 0.2, function(act, t, share)
	local high = hold(share, 0.05, 0.24, 0.82, 1)
	act.sit = 0.85 * high
	act.nod = (1.75 + sin(t * 5) * 0.08) * high
	act.arch = -0.8 * high
	act.turn = sin(t * 0.9) * 0.25 * high
	act.wag = 0.3
end)

-- Werewolves stand while they do it.
add("StandHowl", 4.2, "wolfHowl", 0.2, function(act, t, share)
	local high = hold(share, 0.05, 0.24, 0.82, 1)
	act.crouch = 0.5 * hold(share, 0, 0.08, 0.12, 0.24) - 0.1 * high
	act.nod = (1.7 + sin(t * 5) * 0.08) * high
	act.arch = -1.8 * high
	act.arms = 0.3 * high
	act.wag = 0.3
end)

add("ShakeFur", 1.8, nil, nil, function(act, t, share)
	local wild = hold(share, 0, 0.12, 0.7, 1)
	act.shake = 1.15 * wild
	act.crouch = 0.2 * wild
	act.tilt = sin(t * 26) * 0.6 * wild
	act.wag = 1.4
	act.nod = -0.3 * wild
end)

-- Horses, deer and cattle --------------------------------------------------

-- Down for a moment, up on the hind legs, paddling, and back with a blow.
local function rearUp(act: Act, t: number, share: number)
	local up = hold(share, 0.12, 0.34, 0.68, 0.84)
	act.crouch = 0.4 * hold(share, 0, 0.1, 0.12, 0.24) + 0.7 * shock(share, 0.82)
	act.rear = 1.45 * up
	act.nod = -0.7 * up - 0.5 * hold(share, 0, 0.1, 0.12, 0.2)
	act.tilt = sin(t * 9) * 0.25 * up
	act.spread = 1.1 * up
	act.raise = 0.9 * up
	act.wag = 0.8 * up
end
add("RearUp", 3.4, "horseWhinny", 0.16, rearUp)
add("Prance", 3.2, nil, nil, rearUp)

-- Scrapes with a hoof, lowers the horns and tosses them up.
add("LowerHorns", 3.4, nil, nil, function(act, t, share)
	local low = hold(share, 0, 0.16, 0.7, 0.8)
	local toss = hold(share, 0.72, 0.8, 0.86, 1)
	act.paw = hold(share, 0.05, 0.12, 0.55, 0.65)
	act.stamp = 0.6 * abs(sin(t * 5)) * hold(share, 0.05, 0.12, 0.55, 0.65)
	act.nod = -1.45 * low + 0.9 * toss
	act.bow = 0.55 * low
	act.thrust = 0.8 * hold(share, 0.66, 0.74, 0.78, 0.9)
	act.tilt = sin(t * 4) * 0.2 * low
	act.sweep = sin(t * 8) * 0.4
end)

add("Headbutt", 2.8, nil, nil, function(act, _, share)
	local first, second = share % 0.5 * 2, if share < 0.5 then 1 else 1.3
	local back, hit = hold(first, 0, 0.35, 0.42, 0.52), hold(first, 0.42, 0.54, 0.6, 0.95)
	act.nod = 0.4 * back - 1.1 * hit
	act.bow = 0.35 * hit
	act.thrust = (-0.7 * back + 1.5 * hit) * second
	act.crouch = 0.25 * back
end)

-- Elephants and the like: the head far up, one foot stamps.
add("Trumpet", 3.6, nil, nil, function(act, t, share)
	local high = hold(share, 0.12, 0.3, 0.75, 0.95)
	act.nod = -0.6 * hold(share, 0, 0.1, 0.14, 0.26) + (1.5 + sin(t * 17) * 0.06) * high
	act.lift = 0.45 * high
	act.rear = 0.12 * high
	act.wag = 0.8
	act.stamp = blow(share, 0.5, 0.72)
	act.crouch = 0.4 * shock(share, 0.71)
end)

-- Swings a heavy tail, or a club at its end, to both sides.
add("TailSlam", 3, nil, nil, function(act, t, share)
	local swing = hold(share, 0.05, 0.2, 0.8, 1)
	local side = sin(share * pi * 5)
	act.sweep = math.clamp(side * 1.8, -1.5, 1.5) * swing
	act.turn = side * 0.6 * swing
	act.crouch = 0.25 * swing + 0.12 * abs(cos(share * pi * 5)) * swing
	act.nod = -0.35 * swing + sin(t * 13) * 0.05
end)

-- Small ones ---------------------------------------------------------------

-- Sits up like a meerkat and looks around.
add("Lookout", 3.4, nil, nil, function(act, t, share)
	local up = hold(share, 0.03, 0.16, 0.86, 1)
	act.rear = 1.05 * up
	act.nod = (-0.75 + sin(t * 19) * 0.08) * up
	act.turn = math.clamp(sin(share * pi * 4) * 1.6, -0.9, 0.9) * up
	act.wag = 0.4
end)

add("Bristle", 2.4, nil, nil, function(act, t, share)
	local ball = hold(share, 0.03, 0.16, 0.7, 0.92)
	act.arch = 1.5 * ball
	act.nod = -1.3 * ball
	act.tuck = 0.55 * ball
	act.crouch = 0.45 * ball
	act.shake = 0.5 * ball * abs(sin(t * 4))
	act.puff = 0.6 * ball
end)

add("PullIn", 4.4, nil, nil, function(act, t, share)
	local hidden = hold(share, 0.03, 0.12, 0.66, 0.95)
	act.tuck = 1.2 * hidden
	act.crouch = 0.95 * hidden
	act.nod = -0.25 * hidden
	-- Peeks out before it dares.
	act.turn = sin(t * 3) * 0.5 * hold(share, 0.7, 0.8, 0.9, 1)
end)

add("PuffUp", 3.4, nil, nil, function(act, t, share)
	local full = hold(share, 0.05, 0.4, 0.78, 0.86)
	act.puff = (1.5 + sin(t * 7) * 0.25) * full
	act.crouch = -0.35 * full + 0.5 * shock(share, 0.84)
	act.nod = 0.55 * full
	act.spread = 0.5 * full
	act.shake = 0.6 * hold(share, 0.84, 0.88, 0.92, 1)
end)

add("TongueSnap", 3, nil, nil, function(act, t, share)
	local aim = hold(share, 0.05, 0.3, 0.6, 0.66)
	local hit = hold(share, 0.6, 0.65, 0.7, 0.95)
	act.turn = 0.5 * aim + sin(t * 1.5) * 0.15
	act.sway = 0.4 * aim
	act.crouch = 0.45 * aim
	act.thrust = -0.8 * aim + 2 * hit
	act.nod = 0.25 * hit
end)

-- Snakes, worms and everything with many legs ------------------------------

add("SnakeSway", 4.2, "snakeHiss", 0.72, function(act, t, share)
	local up = hold(share, 0.03, 0.2, 0.84, 1)
	local hit = hold(share, 0.72, 0.77, 0.8, 0.92)
	act.lift = 1.35 * up * (1 - hit * 0.7)
	act.sway = 1.1 * up * (1 - hit)
	act.nod = -0.15 * up
	act.thrust = -0.5 * hold(share, 0.6, 0.7, 0.72, 0.76) + 1.8 * hit
	act.tilt = sin(t * 2.6) * 0.15 * up
	act.spread = 0.6 * up
end)

add("StingStrike", 3, nil, nil, function(act, _, share)
	local beat = if share < 0.55 then share / 0.55 else (share - 0.55) / 0.45
	local back, hit = hold(beat, 0.05, 0.4, 0.48, 0.56), hold(beat, 0.5, 0.6, 0.68, 1)
	act.sting = -0.45 * back + 1.25 * hit
	act.spread = 0.9 * back + 0.5 * hit
	act.crouch = 0.45 * back - 0.1 * hit
	act.thrust = 0.6 * hit
	act.sweep = if share < 0.55 then 0.3 else -0.3
end)

add("Clack", 2.8, nil, nil, function(act, t, share)
	local on = hold(share, 0, 0.12, 0.85, 1)
	local beat = sin(t * 13)
	act.spread = (0.5 + 0.9 * math.max(beat, 0)) * on
	act.crouch = (0.15 + 0.3 * math.max(-beat, 0)) * on
	act.rear = 0.25 * on
	act.turn = sin(t * 2.4) * 0.5 * on
	act.tilt = sin(t * 6.5) * 0.35 * on
end)

-- Rises on the hind legs, the front ones up in the air.
add("Threat", 2.8, nil, nil, function(act, t, share)
	local up = hold(share, 0.06, 0.24, 0.76, 1)
	act.rear = 0.8 * up
	act.spread = (1 + sin(t * 24) * 0.25) * up
	act.crouch = 0.2 * up
	act.shake = 0.18 * up
	act.nod = 0.15 * up
end)

-- Bites at something three times: plants, worms, chests, crocodiles.
add("Snap", 2.8, nil, nil, function(act, _, share)
	local bite = share * 3
	local side = if bite < 1 then -1 elseif bite < 2 then 1 else 0
	local beat = bite % 1
	local back, hit = hold(beat, 0, 0.4, 0.45, 0.58), hold(beat, 0.45, 0.58, 0.64, 1)
	act.nod = 0.95 * back - 0.45 * hit
	act.lift = 0.3 * back
	act.thrust = -0.5 * back + 1.6 * hit
	act.turn = side * 0.6 * (back + hit)
	act.sweep = -side * 0.7 * hit
end)

-- Birds and everything that floats -----------------------------------------

local function wingCall(act: Act, t: number, share: number)
	local open = hold(share, 0.04, 0.2, 0.8, 1)
	local call = math.max(sin(share * pi * 5), 0) * open
	act.spread = 1.15 * open
	act.flap = 0.35 * call
	act.nod = 0.35 * open + 0.55 * call
	act.thrust = 0.5 * call
	act.crouch = 0.25 * (open - call)
	act.arch = -0.6 * open
	act.wag = 0.3 * open
	act.turn = sin(t * 1.3) * 0.3 * open
end
add("WingCall", 3, nil, nil, wingCall)
add("Caw", 3, "ravenCaw", 0.16, wingCall)

-- Turns the head almost all the way round.
add("HeadTurn", 3.6, nil, nil, function(act, _, share)
	local on = hold(share, 0.03, 0.1, 0.9, 1)
	act.turn = math.clamp(sin(share * pi * 2) * 2.4, -1.9, 1.9) * on
	act.tilt = math.clamp(sin(share * pi * 4) * 1.6, -0.9, 0.9) * on
	act.nod = 0.1 * on
end)

-- A peacock shows its fan and lets it rattle.
add("ShowFan", 4, nil, nil, function(act, t, share)
	local open = hold(share, 0.05, 0.2, 0.85, 1)
	act.wag = 1.2 * open * abs(sin(t * 2))
	act.sting = 0.35 * open
	act.spread = 0.5 * open
	act.nod = 0.45 * open
	act.arch = -0.7 * open
	act.sway = 0.7 * open
	act.turn = sin(t * 1.3) * 0.6 * open
end)

add("Flap", 2.6, nil, nil, function(act, t, share)
	local on = hold(share, 0.02, 0.15, 0.82, 1)
	act.flap = 0.8 * on
	act.spread = 0.6 * on
	act.nod = 0.7 * on
	act.crouch = -0.15 * on + sin(t * 15) * 0.1 * on
	act.sway = 0.5 * on
end)

-- Winds itself through the air or the water.
add("Coil", 3.8, nil, nil, function(act, t, share)
	local on = hold(share, 0.05, 0.25, 0.75, 1)
	act.sway = 1.5 * on
	act.lift = 0.5 * sin(share * pi * 2) * on
	act.tilt = sin(t * 2.6) * 0.8 * on
	act.sweep = sin(t * 2.6 - 1.4) * 1.1 * on
	act.spread = 0.6 * on
	act.nod = 0.3 * on
end)

-- Draws all tentacles together and lets go.
add("Pulse", 3, nil, nil, function(act, t, share)
	local on = hold(share, 0, 0.1, 0.9, 1)
	local beat = sin(share * pi * 6)
	act.spread = beat * 1.6 * on
	act.puff = (0.6 + 0.6 * beat) * on
	act.crouch = 0.35 * beat * on
	act.nod = 0.35 * on
	act.tilt = sin(t * 2) * 0.3 * on
end)

-- With two arms ------------------------------------------------------------

add("ChestDrum", 3.4, "chimpCall", 0.2, function(act, t, share)
	local on = hold(share, 0.06, 0.2, 0.84, 1)
	act.drum = on
	act.nod = 0.75 * on
	act.arch = -1.2 * on
	act.roar = 0.6 * on
	act.tilt = sin(t * 3) * 0.2 * on
	act.crouch = 0.4 * hold(share, 0, 0.06, 0.08, 0.2) - 0.1 * on
	act.stamp = 0.35 * abs(sin(t * 4.5)) * on
end)

add("RaiseWeapon", 3, nil, nil, function(act, t, share)
	local up = hold(share, 0.12, 0.3, 0.8, 1)
	act.crouch = 0.35 * hold(share, 0, 0.1, 0.12, 0.28) + 0.35 * shock(share, 0.34)
	act.raise = up * (1 + sin(t * 8) * 0.05)
	act.nod = 0.55 * up
	act.arch = -0.8 * up
	act.stamp = blow(share, 0.12, 0.34)
	act.roar = 0.35 * up
	act.turn = -0.25 * up
end)

-- Both fists up and down on the ground.
add("GroundSlam", 3.2, nil, nil, function(act, t, share)
	local up = hold(share, 0.05, 0.38, 0.46, 0.54)
	local down = hold(share, 0.47, 0.55, 0.68, 0.95)
	act.arms = 1.1 * up
	act.reach = 0.7 * down
	act.nod = 0.6 * up - 0.7 * down
	act.arch = -1.2 * up + 1.6 * down
	act.bow = 0.9 * down
	act.crouch = -0.12 * up + 0.8 * shock(share, 0.54) + 0.25 * down
	act.shake = 0.35 * shock(share, 0.55)
	act.tilt = sin(t * 2) * 0.1 * up
end)

-- Magic: gathers it with both arms, then sends it forward.
add("Cast", 3.6, nil, nil, function(act, t, share)
	local gather = hold(share, 0.05, 0.4, 0.58, 0.66)
	local send = hold(share, 0.6, 0.68, 0.8, 1)
	act.arms = gather * (0.9 + sin(t * 10) * 0.05)
	act.reach = 1.1 * send
	act.nod = 0.7 * gather - 0.1 * send
	act.arch = -1.1 * gather + 0.6 * send
	act.sway = 0.5 * gather
	act.thrust = 1.1 * send
	act.roar = 0.5 * gather
	act.spread = 0.8 * gather
end)

add("Laugh", 2.6, nil, nil, function(act, t, share)
	local on = hold(share, 0.03, 0.15, 0.82, 1)
	local beat = abs(sin(t * 11))
	act.nod = (0.55 + 0.3 * beat) * on
	act.crouch = 0.35 * beat * on
	act.arch = -0.7 * on
	act.tilt = sin(t * 2.4) * 0.5 * on
	act.reach = 0.35 * beat * on
	act.spread = 0.5 * beat * on
end)

-- Aims with the bow, then the string snaps back.
add("Aim", 3.2, nil, nil, function(act, t, share)
	local aim = hold(share, 0.05, 0.25, 0.68, 0.74)
	local shot = hold(share, 0.68, 0.72, 0.76, 1)
	act.reach = aim + 0.5 * shot
	act.turn = -0.35 * aim + sin(t * 1.2) * 0.1 * aim
	act.tilt = 0.3 * aim
	act.nod = 0.12 * aim
	act.thrust = -0.3 * aim - 0.9 * shot
	act.crouch = 0.15 * aim
end)

add("Twitch", 2.8, nil, nil, function(act, t, share)
	local on = hold(share, 0, 0.05, 0.92, 1)
	act.twitch = 1.1 * on
	act.nod = -0.35 * on
	act.tilt = 0.4 * on
	act.crouch = 0.15 * on
	act.shake = 0.25 * on * (if sin(t * 6) > 0.6 then 1 else 0)
end)

-- Ghosts: reach out, shiver and lean over.
add("Haunt", 3.6, nil, nil, function(act, t, share)
	local out = hold(share, 0.08, 0.35, 0.75, 1)
	act.reach = 1.05 * out
	act.arms = 0.25 * out
	act.sway = 1.2 * out
	act.nod = 0.35 * out
	act.tilt = sin(t * 1.7) * 0.7 * out
	act.twitch = 0.45 * hold(share, 0.4, 0.45, 0.6, 0.66)
	act.thrust = 0.6 * out
	act.spread = 0.4 * out
end)

add("Weep", 4, nil, nil, function(act, t, share)
	local on = hold(share, 0.05, 0.22, 0.8, 1)
	act.nod = (-0.95 + abs(sin(t * 6)) * 0.12) * on
	act.reach = 0.8 * on
	act.arch = 1.3 * on
	act.crouch = 0.12 * abs(sin(t * 6)) * on
	act.sway = 0.4 * on
end)

-- Bows deep and comes up with open arms.
add("Bow", 3.4, nil, nil, function(act, _, share)
	local low = hold(share, 0.04, 0.28, 0.46, 0.64)
	local open = hold(share, 0.55, 0.7, 0.86, 1)
	act.arch = 2.4 * low - 0.9 * open
	act.nod = -0.7 * low + 0.45 * open
	act.bow = 0.7 * low
	act.reach = 0.4 * low
	act.arms = 0.55 * open
	act.spread = 0.8 * open
end)

-- Slowly waves with one arm, as if the air were honey.
add("SlowWave", 5.4, nil, nil, function(act, t, share)
	local on = hold(share, 0.08, 0.35, 0.72, 1)
	act.raise = on * (0.85 + sin(t * 2.4) * 0.2)
	act.tilt = 0.35 * on
	act.nod = 0.2 * on
	act.sway = 0.5 * on
end)

-- Trees creak and stretch into the light.
add("Creak", 4.6, nil, nil, function(act, t, share)
	local on = hold(share, 0.05, 0.35, 0.7, 1)
	act.arms = 0.75 * on
	act.sway = 1.4 * on
	act.nod = 0.4 * on
	act.puff = 0.4 * on
	act.shake = 0.12 * on * abs(sin(t * 2))
end)

-- A machine that starts up again, a piano that plays itself.
add("Rattle", 2.8, nil, nil, function(act, t, share)
	local on = hold(share, 0.02, 0.12, 0.85, 1)
	local beat = sin(t * 14)
	act.nod = math.max(beat, 0) * 0.9 * on
	act.crouch = math.max(-beat, 0) * 0.3 * on
	act.shake = 0.3 * on
	act.tilt = sin(t * 7) * 0.25 * on
	act.spread = math.max(beat, 0) * 0.6 * on
	act.stamp = math.max(sin(t * 7), 0) * 0.4 * on
end)

-- Barks with the chest up, like a seal at the zoo.
add("SealBark", 3, nil, nil, function(act, t, share)
	local up = hold(share, 0.04, 0.2, 0.82, 1)
	local beat = math.max(sin(t * 9), 0)
	act.lift = 0.9 * up
	act.nod = (0.4 + 0.5 * beat) * up
	act.spread = 1.6 * beat * up
	act.thrust = 0.4 * beat * up
	act.sweep = sin(t * 4.5) * 0.5 * up
end)

Gestures.LIST = LIST

---------------------------------------------------------------------------
-- Who does what; the first one is the most typical.

local OF: { [string]: { string } } = {
	-- Magma
	spark_hedgehog = { "Bristle", "Lookout" },
	ash_rat = { "Lookout", "ShakeFur" },
	cinder_bat = { "WingCall" },
	lava_toad = { "PuffUp" },
	volcano_turtle = { "PullIn" },
	magma_crab = { "Clack" },
	smoke_vulture = { "Caw" },
	ember_scorpion = { "StingStrike", "Clack" },
	coal_wolf = { "Howl", "ShakeFur" },
	slag_golem = { "GroundSlam" },
	obsidian_spider = { "Threat" },
	ember_cobra = { "SnakeSway" },
	inferno_shark = { "Snap", "Coil" },
	magma_bull = { "LowerHorns" },
	comet_lion = { "Roar" },
	lava_mantis = { "Threat", "Snap" },
	hell_horse = { "RearUp" },
	fire_phoenix = { "WingCall" },
	volcano_dragon = { "WingRoar" },
	magma_titan = { "GroundSlam", "ChestDrum" },
	lava_hydra = { "StompRoar", "Snap" },
	inferno_demon = { "WingRoar", "Laugh" },
	ember_leviathan = { "Coil", "WingRoar" },
	sun_devourer = { "StompRoar", "GroundSlam" },
	ember_cerberus = { "Howl", "ShakeFur" },
	-- Electro
	spark_mouse = { "Lookout" },
	volt_beetle = { "Clack", "Flap" },
	shock_eel = { "Coil" },
	spark_gecko = { "TongueSnap" },
	plasma_jelly = { "Pulse" },
	chrome_fox = { "Howl", "ShakeFur" },
	storm_raven = { "Caw" },
	thunder_ram = { "LowerHorns", "Headbutt" },
	neon_viper = { "SnakeSway" },
	thunder_panther = { "ArchHiss", "Roar" },
	tesla_spider = { "Threat" },
	cyber_rhino = { "LowerHorns" },
	tesla_colossus = { "GroundSlam", "Rattle" },
	robo_rex = { "StompRoar" },
	storm_mammoth = { "Trumpet" },
	volt_griffin = { "WingCall", "Roar" },
	storm_dragon = { "WingRoar" },
	storm_kraken = { "Pulse" },
	mecha_gorilla = { "ChestDrum" },
	volt_wyvern = { "WingRoar" },
	thunder_reaper = { "Cast", "Haunt" },
	omega_guard = { "GroundSlam", "Rattle" },
	galaxy_serpent = { "Coil" },
	storm_god = { "Cast" },
	-- Ice
	snow_hare = { "Lookout", "ShakeFur" },
	ice_penguin = { "Flap", "Bow" },
	polar_fox = { "ShakeFur", "Howl" },
	ice_seal = { "SealBark" },
	snow_owl = { "HeadTurn", "WingCall" },
	frost_wolf = { "Howl", "ShakeFur" },
	saber_tiger = { "Roar", "ArchHiss" },
	polar_bear = { "StompRoar", "ShakeFur" },
	woolly_rhino = { "LowerHorns", "ShakeFur" },
	yeti = { "ChestDrum", "GroundSlam" },
	giant_mammoth = { "Trumpet" },
	crystal_stag = { "Prance", "LowerHorns" },
	ice_dragon = { "WingRoar" },
	glacier_kraken = { "Pulse" },
	ice_king = { "RaiseWeapon", "Cast" },
	aurora_leviathan = { "Coil" },
	-- Desert
	scarab = { "Clack" },
	jerboa = { "Lookout" },
	sand_cobra = { "SnakeSway" },
	desert_camel = { "ShakeFur", "Trumpet" },
	tomb_scorpion = { "StingStrike", "Clack" },
	desert_jackal = { "Howl", "ShakeFur" },
	mummy_warrior = { "Twitch", "RaiseWeapon" },
	sand_worm = { "Snap", "SnakeSway" },
	nile_crocodile = { "Snap", "TailSlam" },
	temple_lion = { "Roar" },
	sandstone_golem = { "GroundSlam" },
	sphinx = { "ArchHiss", "WingRoar" },
	anubis_guard = { "RaiseWeapon" },
	horus_falcon = { "WingCall" },
	storm_djinn = { "Cast", "Laugh" },
	pharaoh_titan = { "RaiseWeapon", "Cast" },
	sun_god_ra = { "RaiseWeapon", "Cast" },
	-- Jungle
	poison_frog = { "PuffUp" },
	rainbow_toucan = { "WingCall" },
	jungle_chameleon = { "TongueSnap" },
	moss_sloth = { "SlowWave" },
	thorn_boar = { "LowerHorns", "ShakeFur" },
	snap_plant = { "Snap" },
	jungle_jaguar = { "Roar", "ArchHiss" },
	orchid_spider = { "Threat" },
	swamp_lurker = { "Snap", "TailSlam" },
	silverback = { "ChestDrum" },
	giant_anaconda = { "SnakeSway" },
	paradise_peacock = { "ShowFan" },
	ancient_treant = { "Creak" },
	temple_golem = { "GroundSlam" },
	feathered_serpent = { "Coil" },
	monkey_god = { "ChestDrum", "RaiseWeapon" },
	jungle_titan = { "Trumpet", "LowerHorns" },
	jungle_god = { "RaiseWeapon", "GroundSlam" },
	-- Horror
	crawling_hand = { "Twitch", "Threat" },
	pumpkin_imp = { "Laugh" },
	creepy_doll = { "Twitch", "HeadTurn" },
	mimic_chest = { "Snap" },
	scarecrow = { "Twitch", "Creak" },
	zombie = { "Twitch", "Haunt" },
	horror_clown = { "Laugh", "Bow" },
	weeping_lady = { "Weep", "Haunt" },
	mothman = { "WingCall", "Haunt" },
	haunted_piano = { "Rattle" },
	werewolf = { "StandHowl" },
	witch_hut = { "Rattle" },
	pumpkin_rider = { "RearUp" },
	lighthouse_beast = { "HeadTurn", "GroundSlam" },
	bogeyman = { "Haunt" },
	el_silbon = { "Haunt", "Twitch" },
	krampus = { "Laugh", "RaiseWeapon" },
	teke_teke = { "Twitch", "Threat" },
	skinwalker = { "Twitch", "Prance" },
	tall_stranger = { "Haunt", "HeadTurn" },
	nachtmahr = { "RearUp", "Haunt" },
	-- Olympus
	winged_sandal = { "Flap" },
	amphora_crab = { "Clack" },
	wisdom_owl = { "HeadTurn", "WingCall" },
	satyr = { "Bow", "Laugh" },
	golden_ram = { "LowerHorns", "Headbutt" },
	harpy = { "WingCall" },
	centaur = { "Prance", "Aim" },
	minotaur = { "LowerHorns", "RaiseWeapon" },
	medusa = { "SnakeSway" },
	pegasus = { "RearUp", "Flap" },
	chimera = { "Roar" },
	cyclops = { "GroundSlam", "RaiseWeapon" },
	hippocampus = { "Coil" },
	bronze_talos = { "RaiseWeapon" },
	ares_warlord = { "RaiseWeapon" },
	poseidon = { "RaiseWeapon", "Cast" },
	kronos_titan = { "RaiseWeapon", "Cast" },
	hermes = { "Bow", "RaiseWeapon" },
	athena = { "RaiseWeapon" },
	artemis = { "Aim" },
	hades = { "Cast", "RaiseWeapon" },
	zeus = { "RaiseWeapon", "Cast" },
	-- Medieval
	battle_rooster = { "WingCall", "Flap" },
	squire_pig = { "ShakeFur", "LowerHorns" },
	dungeon_rat = { "Twitch", "Laugh" },
	jester_frog = { "PuffUp", "Laugh" },
	armored_warhorse = { "RearUp" },
	goblin_archer = { "Aim", "Laugh" },
	silver_knight = { "RaiseWeapon", "Bow" },
	club_ogre = { "GroundSlam", "RaiseWeapon" },
	stone_gargoyle = { "WingRoar" },
	rune_wizard = { "Cast" },
	royal_unicorn = { "RearUp" },
	black_knight = { "RaiseWeapon" },
	moss_wyvern = { "WingRoar" },
	siege_bear = { "StompRoar", "ShakeFur" },
	castle_golem = { "GroundSlam" },
	crown_dragon = { "WingRoar" },
	dragon_king = { "WingRoar", "RaiseWeapon" },
	high_king = { "RaiseWeapon", "Cast" },
	-- Shadow
	shadow_imp = { "Laugh", "Flap" },
	eye_bat = { "WingCall" },
	night_cat = { "ArchHiss" },
	lantern_ghost = { "Haunt" },
	plague_crow = { "Caw" },
	bone_hound = { "Howl", "ShakeFur" },
	shade_weaver = { "Threat" },
	wraith = { "Haunt" },
	shadow_stag = { "Prance", "LowerHorns" },
	mirror_knight = { "RaiseWeapon", "Bow" },
	void_worm = { "Snap" },
	nightmare = { "RearUp" },
	shadow_demon = { "WingRoar" },
	rune_gargoyle = { "WingRoar" },
	soul_reaper = { "RaiseWeapon", "Haunt" },
	void_dragon = { "WingRoar" },
	shadow_king = { "Cast", "RaiseWeapon" },
	abyss_lord = { "Cast", "RaiseWeapon" },
	-- Dino
	compy = { "Lookout", "Snap" },
	egg_hatchling = { "Laugh", "ShakeFur" },
	pachycephalosaurus = { "Headbutt" },
	dilophosaurus = { "SnakeSway" },
	parasaur = { "Trumpet" },
	pterodactyl = { "WingCall" },
	ankylosaurus = { "TailSlam" },
	stegosaurus = { "TailSlam" },
	raptor = { "Snap", "Lookout" },
	triceratops = { "LowerHorns" },
	brachiosaurus = { "Trumpet", "SnakeSway" },
	spinosaurus = { "StompRoar", "Snap" },
	mosasaurus = { "Snap", "Coil" },
	t_rex = { "StompRoar" },
	bone_rex = { "StompRoar" },
	meteor_dragon = { "WingRoar" },
	primeval_god = { "GroundSlam", "StompRoar" },
	pangaea_titan = { "StompRoar", "TailSlam" },
}
Gestures.OF = OF

-- For those that are not in the list: a word in the id tells what it is.
local WORDS: { { string } } = {
	{ "dragon", "WingRoar" },
	{ "wyvern", "WingRoar" },
	{ "wolf", "Howl" },
	{ "hound", "Howl" },
	{ "lion", "Roar" },
	{ "tiger", "Roar" },
	{ "bear", "StompRoar" },
	{ "rex", "StompRoar" },
	{ "saur", "StompRoar" },
	{ "horse", "RearUp" },
	{ "unicorn", "RearUp" },
	{ "gorilla", "ChestDrum" },
	{ "ape", "ChestDrum" },
	{ "monkey", "ChestDrum" },
	{ "golem", "GroundSlam" },
	{ "titan", "GroundSlam" },
	{ "knight", "RaiseWeapon" },
	{ "king", "RaiseWeapon" },
	{ "god", "RaiseWeapon" },
	{ "spider", "Threat" },
	{ "scorpion", "StingStrike" },
	{ "crab", "Clack" },
	{ "turtle", "PullIn" },
	{ "frog", "PuffUp" },
	{ "toad", "PuffUp" },
	{ "ghost", "Haunt" },
	{ "raven", "Caw" },
	{ "crow", "Caw" },
}

local BY_FORM: { [string]: { string } } = {
	quad = { "ShakeFur", "LowerHorns" },
	biped = { "GroundSlam", "Bow" },
	crawl = { "Threat", "Clack" },
	snake = { "SnakeSway", "Snap" },
	float = { "Haunt", "Coil" },
	hop = { "Lookout", "ShakeFur" },
}
local WINGED = { "WingCall", "Flap" }

local known: { [string]: { Show } } = {}

-- The gestures of a creature; `form` and `wings` help with those that nobody described.
function Gestures.of(id: string, form: Idle.Form, wings: boolean): { Show }
	local body = Hybrids.parse(id) or id
	local key = `{body} {form} {wings}`
	local shows = known[key]
	if shows then
		return shows
	end
	local names = OF[body]
	if not names then
		for _, entry in WORDS do
			-- Short words only count alone: there is an "ape" in every "cape".
			local word = entry[1]
			local ends = #word > 3 and body:sub(-#word) == word
			if ends or table.find(body:split("_"), word) then
				names = { entry[2] }
				break
			end
		end
	end
	local list: { Show } = {}
	for _, name in names or (if wings then WINGED else BY_FORM[form]) do
		table.insert(list, LIST[name])
	end
	known[key] = list
	return list
end

return Gestures
