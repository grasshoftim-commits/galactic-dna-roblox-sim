--!strict
-- How a creature moves its body while it runs after a thief: it gathers itself and bursts off, leans
-- into every curve, skids when the thief dodges and snaps at them as soon as they are close. The
-- server alone decides where it is and whom it catches; Motion adds this on top.

local Gait = require(script.Parent.Gait)
local Idle = require(script.Parent.Idle)

export type Body = {
	form: Idle.Form,
	weight: number, -- 0 small to 1 giant
	tempo: number,
	length: number,
}

export type Hunt = {
	amount: number, -- 0 calm, 1 hunts
	patience: number, -- how much time it takes for the start: 0 when the thief stands next to it
	coil: number, -- crouches before the start
	burst: number, -- shoots off
	skid: number,
	since: number, -- seconds of the running snap, less than 0 is the break before the next one
	windup: number, -- draws back before it snaps
	lunge: number, -- 1 is stretched towards the thief
	act: Gait.Act,
}

local Hunt = {}

local COIL = 0.42 -- seconds before it shoots off
local CATCH_UP = 0.75 -- by then it is where the server has it
local SNAP = 0.62 -- seconds
local SNAP_REST = 0.45
local FAR = 1000

function Hunt.new(): Hunt
	return {
		amount = 0,
		patience = 0,
		coil = 0,
		burst = 0,
		skid = 0,
		since = 0,
		windup = 0,
		lunge = 0,
		act = {},
	}
end

local function blend(from: number, to: number, rate: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-rate * dt))
end

local function smooth(x: number, from: number, to: number): number
	local share = math.clamp((x - from) / (to - from), 0, 1)
	return share * share * (3 - 2 * share)
end

-- How tightly the body follows its hitbox, from 0 to 1: it stays behind while it gathers itself.
function Hunt.grip(h: Hunt, since: number): number
	if since > CATCH_UP then
		return 1
	end
	return 1 - h.patience * (1 - smooth(since, COIL * 0.6, CATCH_UP)) * 0.8
end

-- `since`: seconds since it began, `gap`: studs from its front to the thief, nil if nobody is there.
function Hunt.update(
	h: Hunt,
	body: Body,
	hunting: boolean,
	since: number,
	gap: number?,
	spin: number, -- radians per second
	pace: number,
	dt: number
)
	h.amount = blend(h.amount, if hunting then 1 else 0, if hunting then 7 else 5, dt)
	if not hunting then
		h.coil, h.burst, h.windup, h.lunge, h.since = 0, 0, 0, 0, 0
		h.skid = blend(h.skid, 0, 6, dt)
		return
	end
	if since <= dt then
		h.patience = math.clamp(((gap or FAR) - 20) / 40, 0, 1)
	end
	local start = since / COIL
	h.coil = if start < 1 then math.sin(math.pi * start ^ 0.75) * (0.35 + 0.65 * h.patience) else 0
	h.burst = if start < 0.8
		then 0
		else math.min((start - 0.8) * 6, 1) * math.exp(-(start - 0.8) * 1.1)

	-- The thief dodged: the legs brace while the body comes round.
	local sharp = if since > CATCH_UP
		then math.clamp((math.abs(spin) - 2.2) / 2.6, 0, 1) * math.clamp(pace / 14, 0, 1)
		else 0
	h.skid = blend(h.skid, sharp, if sharp > h.skid then 18 else 5, dt)

	local reach = 7 + body.length * 0.45
	local close = gap ~= nil and gap < reach
	if h.since > 0 or close then
		h.since += dt * (0.7 + 0.3 * body.tempo)
	else
		h.since = math.min(h.since + dt, 0)
	end
	local share = h.since / SNAP
	if share > 1 then
		h.since, share = -SNAP_REST * (0.7 + math.random() * 0.8), 0
	end
	h.windup = smooth(share, 0, 0.26) * (1 - smooth(share, 0.28, 0.42))
	h.lunge = smooth(share, 0.3, 0.46) * (1 - smooth(share, 0.6, 1))
end

-- What the limbs do. Fills and returns always the same table.
function Hunt.pose(h: Hunt, body: Body): Gait.Act
	local act = h.act
	table.clear(act :: any)
	local form = body.form
	local light = 1 - body.weight * 0.5
	local coil, burst, windup, lunge = h.coil, h.burst, h.windup, h.lunge
	act.crouch = coil * 0.95 + h.skid * 0.4 + windup * 0.25
	act.thrust = lunge * 1.3 - windup * 0.5
	act.arch = coil * 0.9 - burst * 0.6
	act.spread = windup * 0.9 + burst * 0.4 + lunge * 0.3
	act.sweep = 0
	if form == "quad" then
		act.bow = coil * 0.6
		act.rear = burst * 0.32 * light + windup * 0.2
	elseif form == "biped" or form == "float" then
		-- Hands stretched out for the DNA; a weapon goes up before it comes down.
		act.reach = (0.4 + 0.75 * lunge) * h.amount * (1 - windup)
		act.raise = windup * 0.8
	elseif form == "snake" then
		act.lift = (0.55 + 0.6 * windup - 0.5 * lunge) * h.amount
	elseif form == "crawl" then
		act.sting = 1.2 * lunge - 0.4 * windup
		act.rear = windup * 0.35
	end
	return act
end

return Hunt
