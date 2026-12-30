--!strict
-- The body of one creature in motion. The server (or PenLife) only says where its hitbox is; here it
-- gets weight: it glides between those places, steps as far as it really moves, leans into curves,
-- tail and wings swing after it, and it looks around and does little things while it rests.

local CreatureModel = require(script.Parent.CreatureModel)
local Gait = require(script.Parent.Gait)
local Idle = require(script.Parent.Idle)

export type Senses = {
	state: string?,
	roar: number,
	wakeIn: number, -- seconds until it stands up again
	near: boolean, -- worth all the details
	heightAt: ((position: Vector3) -> number)?, -- of the ground; nil where it is flat
	-- Something interesting close to it, asked now and then.
	interest: () -> BasePart?,
}

type Spring = { at: number, speed: number }

export type Motion = {
	kind: string, -- "Walk" | "Hop" | "Stomp" | "Float"
	form: Idle.Form,
	wings: boolean,
	staysUp: boolean, -- too wide to fall over
	half: number, -- half of the height
	halfWidth: number,
	length: number,
	leg: number, -- length, 0 without legs
	lead: number, -- side of the first leg: -1 left
	weight: number, -- 0 small to 1 giant
	tempo: number, -- small ones do everything quicker
	temper: Idle.Temper,
	seed: number,
	-- Moving:
	placed: boolean,
	position: Vector3,
	velocity: Vector3,
	yaw: Spring,
	speed: number,
	pace: number, -- smooth speed, to feel the acceleration
	push: number, -- smooth acceleration
	moving: number,
	run: number,
	phase: number,
	stride: number,
	duty: number,
	along: number, -- share of the steps that goes forward, the rest only turns the body
	twist: number, -- radians that the body turns during half of a step on the ground
	hop: number, -- -1 on the ground
	flap: number,
	rise: number, -- height of the last update
	slopeX: number,
	slopeZ: number,
	nextSlope: number,
	lagYaw: Spring,
	lagPitch: Spring,
	-- Looking and resting:
	turn: Spring,
	nod: Spring,
	focus: BasePart?,
	glance: number,
	nextLook: number,
	show: Idle.Show?,
	lastShow: Idle.Show?,
	showTime: number,
	hold: number, -- how much of the act is visible
	nextShow: number,
	act: Gait.Act,
	-- States:
	state: string?,
	since: number, -- seconds in this state
	tip: Spring, -- 0 upright, 1 knocked over
	fall: number, -- side to which it falls
	slope: CFrame, -- how far the ground below it is tilted, smooth
}

local Motion = {}

local TURN = math.pi * 2
local SNAP = 25 -- farther than this it is somewhere else, not walking
local FOLLOW, FOLLOW_CHASE = 20, 28 -- stiffness; the lag is 2 / FOLLOW seconds
local FURY = 0.8 -- seconds of roaring before the chase
local STARTLE = 0.3
local MAX_STEPS = 4.6 -- cycles per second, more only flickers

local Angles = CFrame.Angles
local clamp, sin, cos, rad = math.clamp, math.sin, math.cos, math.rad

local function spring(at: number?): Spring
	return { at = at or 0, speed = 0 }
end

-- Moves without overshooting, whatever the step of time is.
local function glide(s: Spring, goal: number, stiff: number, dt: number)
	local gap = s.at - goal
	local change = (s.speed + stiff * gap) * dt
	local fade = math.exp(-stiff * dt)
	s.at = goal + (gap + change) * fade
	s.speed = (s.speed - stiff * change) * fade
end

-- Swings past its goal and back.
local function swing(s: Spring, goal: number, stiff: number, damping: number, dt: number)
	local steps = clamp(math.ceil(dt / 0.02), 1, 8)
	local part = math.min(dt, 0.16) / steps
	for _ = 1, steps do
		s.speed += ((goal - s.at) * stiff * stiff - s.speed * 2 * damping * stiff) * part
		s.at += s.speed * part
	end
end

local function blend(from: number, to: number, rate: number, dt: number): number
	return from + (to - from) * (1 - math.exp(-rate * dt))
end

local function wrap(angle: number): number
	return (angle + math.pi) % TURN - math.pi
end

-- `size`: of the body in studs, `halfWidth`: with everything that sticks out.
function Motion.new(
	limbs: { CreatureModel.Limb },
	kind: string,
	size: Vector3,
	halfWidth: number
): Motion
	local legs, long, lead = 0, 0, -1
	local quad, wings, orbit, crawls = false, false, false, false
	for _, limb in limbs do
		if limb.foot then
			legs += 1
			long += -limb.foot.Y
			quad = quad or limb.quad == true
			if (limb.motion == "legA" or limb.motion == "strideA") and not limb.rear then
				lead = if limb.pivot.X > 0 then 1 else -1
			end
		end
		wings = wings or limb.motion == "wingL"
		orbit = orbit or limb.motion == "orbit"
		crawls = crawls
			or limb.motion:match("^skitter") ~= nil
			or limb.motion:match("^crawl") ~= nil
	end
	local form: Idle.Form = if kind == "Float"
		then "float"
		elseif kind == "Hop" then "hop"
		elseif quad then "quad"
		elseif legs > 0 then "biped"
		elseif crawls then "crawl"
		else "snake"
	local bulk = (size.X * size.Y * size.Z) ^ (1 / 3)
	local lively = math.random()
	return {
		kind = kind,
		form = form,
		wings = wings,
		staysUp = kind == "Float" or wings or orbit,
		half = size.Y / 2,
		halfWidth = halfWidth,
		length = size.Z,
		leg = if legs > 0 then long / legs else 0,
		lead = lead,
		weight = clamp((bulk - 5) / 17, if kind == "Stomp" then 0.35 else 0, 1),
		tempo = clamp((7 / math.max(bulk, 1)) ^ 0.45, 0.38, 1.35) * (0.9 + lively * 0.2),
		temper = { lively = lively, lazy = math.random(), curious = math.random() },
		seed = math.random() * 40,
		placed = false,
		position = Vector3.zero,
		velocity = Vector3.zero,
		yaw = spring(),
		speed = 0,
		pace = 0,
		push = 0,
		moving = 0,
		run = 0,
		phase = math.random() * TURN,
		stride = 0,
		duty = 0.6,
		along = 1,
		twist = 0,
		hop = -1,
		flap = math.random() * TURN,
		rise = 0,
		slopeX = 0,
		slopeZ = 0,
		nextSlope = 0,
		lagYaw = spring(),
		lagPitch = spring(),
		turn = spring(),
		nod = spring(),
		focus = nil,
		glance = 0,
		nextLook = 0,
		show = nil,
		lastShow = nil,
		showTime = 0,
		hold = 0,
		nextShow = 0,
		act = {},
		state = nil,
		since = 100,
		tip = spring(),
		fall = if math.random() < 0.5 then -1 else 1,
		slope = CFrame.identity,
	}
end

-- Follows the hitbox smoothly. Returns how far it went.
local function travel(m: Motion, target: CFrame, dt: number, chasing: boolean): number
	local goal = target.Position
	local look = target.LookVector
	local heading = math.atan2(-look.X, -look.Z)
	if not m.placed or (goal - m.position).Magnitude > SNAP + m.length * 0.5 then
		m.placed = true
		m.position, m.velocity = goal, Vector3.zero
		m.yaw = spring(heading)
		m.speed, m.pace, m.push = 0, 0, 0
		return 0
	end
	local last = m.position
	local stiff = if chasing then FOLLOW_CHASE else FOLLOW
	local gap = last - goal
	local change = (m.velocity + gap * stiff) * dt
	local fade = math.exp(-stiff * dt)
	m.position = goal + (gap + change) * fade
	m.velocity = (m.velocity - change * stiff) * fade
	glide(m.yaw, m.yaw.at + wrap(heading - m.yaw.at), 13, dt)
	local way = ((m.position - last) * Vector3.new(1, 0, 1)).Magnitude
	m.speed = way / dt
	local pace = blend(m.pace, m.speed, 9, dt)
	m.push = blend(m.push, (pace - m.pace) / dt, 7, dt)
	m.pace = pace
	return way
end

-- Tilts with the hill below it.
local function feelGround(m: Motion, heightAt: ((Vector3) -> number)?, time: number)
	if heightAt and time >= m.nextSlope then
		m.nextSlope = time + 0.15
		local yaw = CFrame.new(m.position) * Angles(0, m.yaw.at, 0)
		local long, wide = math.max(m.length * 0.32, 1), math.max(m.halfWidth * 0.5, 1)
		local front = heightAt(yaw * Vector3.new(0, 0, -long))
		local back = heightAt(yaw * Vector3.new(0, 0, long))
		local right = heightAt(yaw * Vector3.new(wide, 0, 0))
		local left = heightAt(yaw * Vector3.new(-wide, 0, 0))
		m.slopeX = clamp(math.atan2(front - back, long * 2), -0.5, 0.5)
		m.slopeZ = clamp(math.atan2(right - left, wide * 2), -0.4, 0.4)
	end
end

-- Advances the steps by the way, so that no foot slides.
local function walk(m: Motion, way: number, dt: number)
	-- Turning on the spot takes steps, too.
	local reach = if m.leg > 0
		then m.leg * 0.96
		elseif m.form == "crawl" then m.halfWidth * 0.34
		else m.length * 0.3
	local spin = math.abs(m.yaw.speed) * math.max(m.halfWidth * 0.45, reach * 0.9)
	local pace = math.sqrt(m.pace * m.pace + spin * spin)
	way = math.sqrt(way * way + (spin * dt) ^ 2)
	local stroll = reach / 0.62 * 1.35 * m.tempo
	m.run = blend(m.run, clamp((pace - stroll * 1.25) / (stroll * 1.8), 0, 1), 5, dt)
	m.stride = reach * (0.6 + 0.4 * math.min(pace / stroll, 1)) * (1 + 0.45 * m.run)
	m.duty = 0.62 - 0.3 * m.run
	local moves = clamp((pace - 0.12) / (stroll * 0.2), 0, 1)
	m.moving = blend(m.moving, moves, if moves > m.moving then 14 else 6, dt)
	local cycles = math.min(way * m.duty / m.stride, MAX_STEPS * dt)
	m.phase = (m.phase + cycles * TURN) % (TURN * 20)
	-- The body turns above a planted foot, so the foot has to turn back below it.
	local rate = math.max(cycles / dt, 0.3)
	m.along = blend(m.along, if pace > 0.1 then m.pace / pace else 1, 14, dt)
	m.twist = blend(m.twist, clamp(m.yaw.speed * m.duty / (2 * rate), -0.5, 0.5), 14, dt)
end

local LAND = 0.42 -- share of a hop that is spent on the ground

-- Leaps instead of steps. Returns height, pitch and how far it is ahead of the hitbox.
local function hopAlong(m: Motion, way: number, dt: number): (number, number, number)
	local far = math.max(m.length * 0.75, m.leg * 1.6, m.pace / 2.8)
	local share = (m.phase / TURN) % 1
	if m.pace > 0.35 then
		share += way / far
	elseif share > LAND then
		share += dt / 0.4 -- finishes the leap
		if share >= 1 then
			share = 0
		end
	else
		share = 0
	end
	-- Hops on the spot while it turns.
	share += math.abs(m.yaw.speed) * dt * 0.22
	share %= 1
	m.phase = share * TURN
	m.moving = blend(m.moving, if m.pace > 0.35 then 1 else 0, 10, dt)
	local ahead = LAND * 0.5
	if share < LAND then
		m.hop = -1
		local press = sin(share / LAND * math.pi)
		return -press * 0.34 * math.max(m.leg, m.half * 0.4),
			-0.08 * press,
			far * (ahead - share) * m.moving
	end
	local air = (share - LAND) / (1 - LAND)
	m.hop = air
	local high = math.min(far * 0.3, m.half * 1.3 + 1)
	return 4 * air * (1 - air) * high,
		cos(air * math.pi) * 0.34,
		far * (ahead + air - share) * m.moving
end

-- The head turns to what is interesting, and into every curve before the body.
local function look(m: Motion, senses: Senses, time: number, dt: number)
	local busy = m.moving > 0.5
	if time >= m.nextLook then
		local curious = m.temper.curious
		m.focus = if math.random() < 0.35 + curious * 0.5 then senses.interest() else nil
		m.glance = if math.random() < 0.6 then (math.random() - 0.5) * 1.3 else 0
		m.nextLook = time + (1.2 + math.random() * 3.5) / m.tempo
	end
	local turn, nod = m.glance * (if busy then 0.4 else 1), 0
	local focus = m.focus
	if focus and focus.Parent then
		local eye = CFrame.new(m.position + Vector3.new(0, m.half * 1.4, 0))
			* Angles(0, m.yaw.at, 0)
		local at = eye:PointToObjectSpace(focus.Position)
		local yaw = math.atan2(-at.X, -at.Z)
		if math.abs(yaw) < 2.1 then
			turn = clamp(yaw / 0.95, -1, 1)
			nod = clamp(math.atan2(at.Y, Vector2.new(at.X, at.Z).Magnitude) / 0.6, -0.9, 0.9)
		end
	end
	turn = clamp(turn + m.yaw.speed * 0.4, -1, 1)
	glide(m.turn, turn, 7 * m.tempo, dt)
	glide(m.nod, nod, 6 * m.tempo, dt)
end

-- Starts, plays and ends the little acts.
local function rest(m: Motion, calm: boolean, time: number, dt: number)
	local still = calm and m.pace < 0.3 and math.abs(m.yaw.speed) < 0.25
	if not still then
		m.nextShow = math.max(m.nextShow, time + 0.25 + math.random() * 0.5)
	end
	local show = m.show
	if still and not show and time >= m.nextShow then
		show = Idle.pick(m.form, m.wings, m.temper, m.lastShow)
		m.show, m.lastShow, m.showTime = show, show, 0
	end
	if not show then
		table.clear(m.act :: any)
		return
	end
	m.showTime += dt * (0.55 + 0.45 * m.tempo)
	local share = m.showTime / show.seconds
	local wanted = if still then clamp(math.min(share / 0.14, (1 - share) / 0.16), 0, 1) else 0
	m.hold = blend(m.hold, wanted, if still then 12 else 7, dt)
	if share >= 1 or (not still and m.hold < 0.03) then
		m.show, m.hold = nil, 0
		m.nextShow = time + (0.4 + math.random() * 3 * (1.2 - m.temper.lively)) / m.tempo
		table.clear(m.act :: any)
		return
	end
	local act = show.play(m.showTime, math.min(share, 1)) :: any
	local eased = m.hold * m.hold * (3 - 2 * m.hold)
	for key, value in act do
		act[key] = value * eased
	end
	m.act = act
end

-- Moves the creature on. Returns the place of its core and how high its middle is above the ground.
function Motion.update(
	m: Motion,
	target: CFrame,
	time: number,
	dt: number,
	senses: Senses
): (CFrame, number)
	local state = senses.state
	if state ~= m.state then
		m.state = state
		m.since = 0
		m.nextLook = 0
	else
		m.since += dt
	end
	local chasing, stunned = state == "Chase", state == "Stunned"
	local tempo, weight, leg = m.tempo, m.weight, m.leg
	local t = (time + m.seed) * tempo
	local way = travel(m, target, dt, chasing)
	local lift, side, ahead = 0, 0, 0
	local pitch, yaw, roll = 0, 0, 0
	m.hop = -1

	if m.kind == "Float" then
		m.moving = blend(m.moving, clamp(m.pace / 4, 0, 1), 6, dt)
		m.phase += dt * 2 * tempo
		-- Strokes get stronger when it speeds up or rises, and it glides while it slows down.
		local effort = clamp(0.75 + m.push * 0.07 + m.moving * 0.35, 0.35, 1.7)
		if chasing then
			effort = 1.6
		end
		m.flap = (m.flap + dt * (3.4 + effort * 3.6) * tempo) % (TURN * 20)
		lift = 1.4
			+ sin(t * 1.1) * 0.45
			+ cos(m.flap) * (if m.wings then 0.22 else 0.08) * effort * (1 + weight)
		side = sin(t * 0.7) * 0.35
		roll = clamp(m.yaw.speed * (0.28 + m.pace * 0.03), -0.55, 0.55) + sin(t * 0.8) * 0.05
		pitch = -0.13 * m.moving - clamp(m.push * 0.035, -0.3, 0.3)
	elseif m.kind == "Hop" then
		lift, pitch, ahead = hopAlong(m, way, dt)
		roll = clamp(m.yaw.speed * 0.06, -0.15, 0.15)
	else
		walk(m, way, dt)
		local moving, run = m.moving, m.run
		local phase = m.phase
		local heavy = if m.kind == "Stomp" then 0.4 + weight * 0.6 else weight * 0.6
		if leg > 0 then
			-- Legs that are spread wide do not reach as far down.
			local spread = math.min(m.stride * moving / 2 / leg, 0.8)
			local drop = leg * (1 - math.sqrt(1 - spread * spread))
			lift = -drop * (0.5 - 0.5 * cos(phase * 2)) - leg * (0.02 + 0.05 * run * moving)
			-- Every foot that comes down shakes the whole body.
			local after = (phase - math.pi * (1 - m.duty)) % math.pi
			lift -= sin(math.min(after * 2.2, math.pi)) * math.exp(-after * 1.5) * leg * 0.13 * heavy * moving
			local gallop = clamp((run - 0.35) / 0.4, 0, 1)
			if m.form == "quad" then
				lift += math.max(sin(phase + 0.4), 0) * leg * 0.22 * gallop
				pitch = cos(phase - 0.3) * 0.1 * gallop * moving
			else
				lift += math.abs(sin(phase)) * leg * 0.12 * run
				pitch = -0.1 * run
			end
			-- The weight goes over the leg that carries it.
			local sway = m.lead * cos(phase) * moving
			roll = sway * (0.03 + 0.085 * heavy) * (if m.form == "quad" then 0.6 else 1)
			side = -sway * m.halfWidth * (0.03 + 0.06 * heavy)
			yaw = sin(phase) * 0.05 * (1 + heavy) * moving
		elseif m.form == "crawl" then
			lift = math.abs(sin(phase)) * m.half * 0.05 * moving
			roll = sin(phase) * 0.035 * moving
			yaw = cos(phase) * 0.04 * moving
		else
			yaw = sin(phase) * 0.1 * moving
		end
		roll += clamp(m.yaw.speed * m.pace * 0.012, -0.2, 0.2)
		-- Squats when it starts and dips its head when it brakes.
		pitch += clamp(m.push * 0.006, -0.1, 0.1) * (1 - weight * 0.5)
	end

	-- Shot: a jump of fright, then it staggers and tips over with a bounce.
	local tip = m.tip
	if stunned then
		local fright = m.since / STARTLE
		if fright < 1 then
			local jump = 4 * fright * (1 - fright)
			lift += jump * (0.6 + math.min(m.half * 0.35, 2.5)) * (1 - weight * 0.6)
			pitch += jump * 0.25
		end
		if m.since > STARTLE * 0.7 then
			swing(tip, 1, 7.5 * math.sqrt(tempo), 0.45, dt)
			if tip.at > 1 then
				tip.at, tip.speed = 1, -math.abs(tip.speed) * 0.3
			end
		end
		local drunk = math.exp(-m.since * 0.9)
		roll += sin(m.since * 9 * tempo) * 0.16 * drunk + sin(t * 2.6) * 0.035
		yaw += sin(m.since * 6 * tempo) * 0.2 * drunk
		if senses.wakeIn < 1.2 then
			roll += sin(time * 38) * 0.03 * (1.2 - senses.wakeIn)
		end
	else
		glide(tip, 0, 9, dt)
	end
	local over = clamp(tip.at, 0, 1)
	local upright = 1 - over
	if chasing then
		pitch -= if m.kind == "Float" then 0.12 else 0.07
		yaw += sin(time * 25) * 0.025
	end
	pitch += senses.roar * 0.12

	if senses.near then
		feelGround(m, senses.heightAt, time)
		look(m, senses, time, dt)
		rest(m, not stunned and not chasing, time, dt)
		-- Whatever hangs on the body comes later and swings on.
		local climb = clamp((lift - m.rise) / dt, -20, 20)
		swing(m.lagYaw, clamp(-m.yaw.speed * 0.42, -0.9, 0.9), 7 * tempo, 0.32, dt)
		local pull = clamp(climb * 0.035 + m.push * 0.012, -0.5, 0.5)
		swing(m.lagPitch, pull, 9 * tempo, 0.4, dt)
	else
		m.act, m.show, m.hold = {}, nil, 0
	end
	m.rise = lift

	-- Wings would dig into the ground, so everything with wings only sinks down and leans.
	local angle = rad(if m.staysUp then 15 else 82) * over
	local height = m.half
	if not m.staysUp then
		height = height * cos(angle) + m.halfWidth * sin(angle)
	end
	local base = CFrame.new(m.position) * Angles(0, m.yaw.at, 0)
	-- Whoever stands upright does so on a hill, too; only the feet follow the ground.
	local follow = if m.form == "biped" then 0.3 elseif m.kind == "Float" then 0.4 else 1
	local ease = 1 - math.exp(-6 * dt)
	local slope = m.slope:Lerp(Angles(m.slopeX, 0, m.slopeZ), ease)
	m.slope = slope
	local tilted = CFrame.new():Lerp(slope, follow)
	local core = base
		* tilted
		* CFrame.new(side * upright, height + lift * upright, -ahead * upright)
		* Angles(
			pitch * upright,
			yaw * upright,
			roll * upright + roll * 0.4 * over + angle * m.fall
		)
	return core, height
end

-- What Gait needs to move the limbs; `core` is what `update` returned.
function Motion.pose(m: Motion, core: CFrame, time: number, senses: Senses): Gait.Pose
	local chasing = m.state == "Chase"
	local fury = if chasing then math.max(1 - m.since / FURY, 0) else 0
	local fright = if m.state == "Stunned" then math.max(1 - m.since / (STARTLE * 1.6), 0) else 0
	local act = m.act
	if fright > 0 then
		act = { spread = fright, nod = fright * 0.8, arch = -fright, wag = 0 }
	elseif m.state == "Stunned" and senses.wakeIn < 1.2 then
		act = { shake = 1 - senses.wakeIn / 1.2 }
	end
	local ahead = 0
	if m.kind == "Hop" and m.hop < 0 then
		-- The feet stay where they landed, like the body above them.
		ahead = (m.position - core.Position):Dot(Angles(0, m.yaw.at, 0).LookVector)
	end
	local ground = CFrame.new(m.position) * Angles(0, m.yaw.at, 0) * m.slope
	local gallop = clamp((m.run - 0.35) / 0.4, 0, 1) * (1 - m.weight * 0.4)
	return {
		phase = m.phase,
		time = (time + m.seed) * m.tempo,
		moving = if m.kind == "Hop" then 0 else m.moving,
		awake = 1 - clamp(m.tip.at, 0, 1),
		roar = math.max(senses.roar, math.min(fury * 1.5, 1)),
		floats = m.kind == "Float",
		thrust = if chasing then 0.35 * (1 - fury) else nil,
		turn = m.turn.at,
		nod = m.nod.at,
		act = act,
		floor = core:Inverse() * ground * CFrame.new(0, m.half, ahead),
		stride = m.stride,
		duty = m.duty,
		along = m.along,
		twist = m.twist * m.moving,
		gallop = gallop,
		walk = clamp(1 - m.run * 4, 0, 1),
		hop = if m.kind == "Hop" then m.hop else nil,
		flap = m.flap,
		stroke = clamp(0.8 + m.push * 0.06 + (if chasing then 0.4 else 0), 0.35, 1.5),
		lagYaw = m.lagYaw.at,
		lagPitch = m.lagPitch.at,
		slither = if m.form == "snake" then m.moving else 0,
	}
end

return Motion
