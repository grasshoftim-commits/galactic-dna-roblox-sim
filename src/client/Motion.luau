--!strict
-- The body of one creature in motion. The server (or PenLife) only says where its hitbox is; here it
-- gets weight: it glides between those places, steps as far as it really moves, leans into curves,
-- tail and wings swing after it, and it looks around and does little things while it rests.

local CreatureModel = require(script.Parent.CreatureModel)
local Gait = require(script.Parent.Gait)
local Gestures = require(script.Parent.Gestures)
local Hunt = require(script.Parent.Hunt)
local Idle = require(script.Parent.Idle)

export type Senses = {
	state: string?,
	roar: number,
	wakeIn: number, -- seconds until it stands up again
	near: boolean, -- worth all the details
	heightAt: ((position: Vector3) -> number)?, -- of the ground; nil where it is flat
	-- Something interesting close to it, asked now and then.
	interest: () -> BasePart?,
	prey: BasePart?, -- whom it hunts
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
	act: Gait.Act, -- always the same table, like `pose`
	gestures: { Idle.Show }, -- what only its kind does
	nextGesture: number,
	cry: string?, -- sound that starts now; whoever plays it sets it back to nil
	-- Hunting:
	hunt: Hunt.Hunt,
	small: number, -- 1 is tiny and scurries
	lean: Spring, -- into the curve
	pitch: number, -- of the body right now, the head makes up for it
	after: number, -- phase since the last foot came down
	landing: number, -- how hard feet hit the ground just now, or 0; set back by whoever shows it
	landedAt: Vector3,
	nextSkid: number,
	pose: Gait.Pose,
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
local SCURRY_STEPS = 6.8 -- of small ones that hunt
local WAVE = 0.53 -- of the length of a snake, from one bend to the next one on the same side
local START_SNAP = 70 -- like SNAP, while it gathers itself and stays behind
local SKID_DUST = 0.07 -- seconds
local GESTURE_PAUSE, GESTURE_SPREAD = 13, 24 -- seconds between two signature gestures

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

-- `size`: of the body in studs, `halfWidth`: with everything that sticks out, `id`: of the creature.
function Motion.new(
	limbs: { CreatureModel.Limb },
	kind: string,
	size: Vector3,
	halfWidth: number,
	id: string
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
		gestures = Gestures.of(id, form, wings),
		nextGesture = os.clock() + 2 + math.random() * GESTURE_SPREAD,
		cry = nil,
		hunt = Hunt.new(),
		small = clamp((7.5 - bulk) / 3.5, 0, 1),
		lean = spring(),
		pitch = 0,
		after = 0,
		landing = 0,
		landedAt = Vector3.zero,
		nextSkid = 0,
		pose = { phase = 0, time = 0, moving = 0, awake = 1, roar = 0, floats = kind == "Float" },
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
	local limit = if chasing and m.since < 1.5 then START_SNAP else SNAP
	if not m.placed or (goal - m.position).Magnitude > limit + m.length * 0.5 then
		m.placed = true
		m.position, m.velocity = goal, Vector3.zero
		m.yaw = spring(heading)
		m.speed, m.pace, m.push = 0, 0, 0
		return 0
	end
	local last = m.position
	local stiff = if chasing then FOLLOW_CHASE * Hunt.grip(m.hunt, m.since) else FOLLOW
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
	-- Hunters throw their legs far out, the heavy ones less.
	local hunt = m.hunt.amount * m.run
	local longer = (if m.form == "quad" then 0.5 else 0.22) * (1 - m.weight * 0.6) * hunt
	m.stride = reach * (0.6 + 0.4 * math.min(pace / stroll, 1)) * (1 + 0.45 * m.run + longer)
	m.duty = 0.62 - 0.3 * m.run - 0.06 * hunt * (1 - m.weight)
	local moves = clamp((pace - 0.12) / (stroll * 0.2), 0, 1)
	m.moving = blend(m.moving, moves, if moves > m.moving then 14 else 6, dt)
	local most = MAX_STEPS + (SCURRY_STEPS - MAX_STEPS) * m.small * hunt - 1.4 * m.weight * hunt
	local cycles = math.min(way * m.duty / m.stride, most * dt) * (1 - 0.8 * m.hunt.skid)
	if m.form == "snake" then
		-- One wave of the body for the way that it covers, see `wind` in Gait.
		cycles = math.min(way / (m.length * WAVE), most * dt)
	end
	m.phase = (m.phase + cycles * TURN) % (TURN * 20)
	-- The body turns above a planted foot, so the foot has to turn back below it.
	local rate = math.max(cycles / dt, 0.3)
	m.along = blend(m.along, if pace > 0.1 then m.pace / pace else 1, 14, dt)
	m.twist = blend(m.twist, clamp(m.yaw.speed * m.duty / (2 * rate), -0.5, 0.5), 14, dt)
end

local LAND = 0.42 -- share of a hop that is spent on the ground

-- Leaps instead of steps. Returns height, pitch and how far it is ahead of the hitbox.
local function hopAlong(m: Motion, way: number, dt: number): (number, number, number)
	local hunt = m.hunt.amount
	local far = math.max(m.length * 0.75, m.leg * 1.6, m.pace / (2.8 - 0.3 * hunt))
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
	if share >= 1 then
		m.landing, m.landedAt = 0.5 + 0.5 * hunt, m.position
	end
	share %= 1
	m.phase = share * TURN
	m.moving = blend(m.moving, if m.pace > 0.35 then 1 else 0, 10, dt)
	local ahead = LAND * 0.5
	if share < LAND then
		m.hop = -1
		local press = sin(share / LAND * math.pi)
		return -press * (0.34 + 0.12 * hunt) * math.max(m.leg, m.half * 0.4),
			-0.08 * press,
			far * (ahead - share) * m.moving
	end
	local air = (share - LAND) / (1 - LAND)
	m.hop = air
	local high = math.min(far * (0.3 + 0.08 * hunt), (m.half * 1.3 + 1) * (1 + 0.5 * hunt))
	return 4 * air * (1 - air) * high,
		cos(air * math.pi) * (0.34 + 0.14 * hunt),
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
	-- A hunter never lets its prey out of its eyes.
	local prey = senses.prey
	local fixed = m.state == "Chase" and prey ~= nil
	local focus = if fixed then prey else m.focus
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
	if not fixed then
		turn = clamp(turn + m.yaw.speed * 0.4, -1, 1)
	end
	glide(m.turn, turn, if fixed then 16 else 7 * m.tempo, dt)
	glide(m.nod, nod, if fixed then 14 else 6 * m.tempo, dt)
end

-- Starts, plays and ends the little acts.
local function rest(m: Motion, calm: boolean, time: number, dt: number)
	local still = calm and m.pace < 0.3 and math.abs(m.yaw.speed) < 0.25
	if not still then
		m.nextShow = math.max(m.nextShow, time + 0.25 + math.random() * 0.5)
	end
	local show = m.show
	if still and not show and time >= m.nextShow then
		if time >= m.nextGesture and #m.gestures > 0 then
			-- The first one is the most typical.
			local index = if math.random() < 0.65 then 1 else math.random(#m.gestures)
			show = m.gestures[index]
			m.nextGesture = time + GESTURE_PAUSE + math.random() * GESTURE_SPREAD
		else
			show = Idle.pick(m.form, m.wings, m.temper, m.lastShow)
		end
		m.show, m.lastShow, m.showTime = show, show, 0
	end
	if not show then
		table.clear(m.act :: any)
		return
	end
	local before = m.showTime / show.seconds
	m.showTime += dt * (0.55 + 0.45 * m.tempo)
	local share = m.showTime / show.seconds
	local soundAt = show.soundAt
	if show.sound and soundAt and before < soundAt and share >= soundAt and still then
		m.cry = show.sound
	end
	local wanted = if still then clamp(math.min(share / 0.14, (1 - share) / 0.16), 0, 1) else 0
	m.hold = blend(m.hold, wanted, if still then 12 else 7, dt)
	if share >= 1 or (not still and m.hold < 0.03) then
		m.show, m.hold = nil, 0
		m.nextShow = time + (0.4 + math.random() * 3 * (1.2 - m.temper.lively)) / m.tempo
		table.clear(m.act :: any)
		return
	end
	local act = m.act :: any
	table.clear(act)
	show.play(m.act, m.showTime, math.min(share, 1))
	local eased = m.hold * m.hold * (3 - 2 * m.hold)
	for key, value in act do
		act[key] = value * eased
	end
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
	local gap: number? = nil
	local prey = senses.prey
	if chasing and prey then
		local apart = (prey.Position - m.position) * Vector3.new(1, 0, 1)
		gap = math.max(apart.Magnitude - m.length / 2, 0)
	end
	local hunt = m.hunt
	Hunt.update(hunt, m, chasing, m.since, gap, m.yaw.speed, m.pace, dt)
	local hunting, small = hunt.amount, m.small
	local lift, side, ahead = 0, 0, 0
	local pitch, yaw, roll = 0, 0, 0
	m.hop = -1

	if m.kind == "Float" then
		m.moving = blend(m.moving, clamp(m.pace / 4, 0, 1), 6, dt)
		m.phase += dt * 2 * tempo
		-- Strokes get stronger when it speeds up or rises, and it glides while it slows down.
		local effort = clamp(0.75 + m.push * 0.07 + m.moving * 0.35, 0.35, 1.7)
		local dive = sin(t * 2.1)
		if chasing then
			-- Beats hard while it climbs and shoots down with stiff wings.
			effort = 1.2 + 0.5 * cos(t * 2.1) + 0.6 * hunt.windup
		end
		m.flap = (m.flap + dt * (3.4 + effort * 3.6) * tempo) % (TURN * 20)
		lift = 1.4
			+ sin(t * 1.1) * 0.45
			+ cos(m.flap) * (if m.wings then 0.22 else 0.08) * effort * (1 + weight)
		side = sin(t * 0.7) * 0.35
		local most = 0.55 + 0.4 * hunting * (1 - weight * 0.5)
		swing(m.lean, clamp(m.yaw.speed * (0.28 + m.pace * 0.03), -most, most), 9, 0.7, dt)
		roll = m.lean.at + sin(t * 0.8) * 0.05
		pitch = -0.13 * m.moving - clamp(m.push * 0.035, -0.3, 0.3)
		-- Swoops, and comes down to the thief when it snaps.
		local swoop = (1 + math.min(m.half * 0.25, 2.5)) * hunting
		lift += swoop * (dive * 0.55 + 0.35 + hunt.windup * 0.7 - hunt.lunge * 0.9)
		lift = math.max(lift, 0.3)
		pitch += cos(t * 2.1) * 0.16 * hunting + (hunt.windup - hunt.lunge) * 0.22
	elseif m.kind == "Hop" then
		lift, pitch, ahead = hopAlong(m, way, dt)
		local most = 0.15 + 0.2 * hunting
		swing(m.lean, clamp(m.yaw.speed * (0.06 + 0.06 * hunting), -most, most), 11, 0.6, dt)
		roll = m.lean.at
	else
		walk(m, way, dt)
		local moving, run = m.moving, m.run
		local phase = m.phase
		local heavy = (if m.kind == "Stomp" then 0.4 + weight * 0.6 else weight * 0.6)
			* (1 + 0.5 * hunting)
		if leg > 0 then
			-- Legs that are spread wide do not reach as far down.
			local spread = math.min(m.stride * moving / 2 / leg, 0.8)
			local drop = leg * (1 - math.sqrt(1 - spread * spread))
			lift = -drop * (0.5 - 0.5 * cos(phase * 2)) - leg * (0.02 + 0.05 * run * moving)
			-- Every foot that comes down shakes the whole body.
			local after = (phase - math.pi * (1 - m.duty)) % math.pi
			if after < m.after - 1 and moving > 0.5 then
				m.landing, m.landedAt = 0.35 + 0.65 * math.max(weight, run * hunting), m.position
			end
			m.after = after
			-- Behind the blow of a giant the whole mountain of flesh trembles.
			roll += sin(time * 47) * math.exp(-after * 3.5) * 0.028 * weight * hunting * moving
			lift -= sin(math.min(after * 2.2, math.pi)) * math.exp(-after * 1.5) * leg * 0.13 * heavy * moving
			local gallop = clamp((run - 0.35) / 0.4, 0, 1)
			if m.form == "quad" then
				local wild = hunting * (1 - weight * 0.6)
				lift += math.max(sin(phase + 0.4), 0) * leg * (0.22 + 0.14 * wild) * gallop
				pitch = cos(phase - 0.3) * (0.1 + 0.07 * wild) * gallop * moving
			else
				lift += math.abs(sin(phase)) * leg * 0.12 * run
				pitch = -0.1 * run
			end
			-- The weight goes over the leg that carries it.
			local sway = m.lead * cos(phase) * moving
			roll += sway * (0.03 + 0.085 * heavy) * (if m.form == "quad" then 0.6 else 1)
			side = -sway * m.halfWidth * (0.03 + 0.06 * heavy)
			yaw = sin(phase) * 0.05 * (1 + heavy) * moving
		elseif m.form == "crawl" then
			lift = math.abs(sin(phase)) * m.half * 0.05 * moving
			roll = sin(phase) * 0.035 * moving
			yaw = cos(phase) * 0.04 * moving
		else
			-- Snakes and worms: the wave through the body is all they need.
			roll = sin(phase) * 0.03 * moving
		end
		if small > 0 and hunting > 0.01 and m.form ~= "snake" then
			-- Little ones scurry in a zigzag.
			local dart = small * hunting * moving
			side += sin(time * 8.5 + m.seed) * m.halfWidth * 0.4 * dart
			yaw -= cos(time * 8.5 + m.seed) * 0.16 * dart
			lift -= leg * 0.08 * dart
		end
		local most = 0.2 + 0.24 * hunting * (1 - weight * 0.5)
		local curve = clamp(m.yaw.speed * m.pace * 0.012, -most, most)
		swing(m.lean, curve, 11 - 4 * weight, 0.55, dt)
		roll += m.lean.at
		-- Skids with the hindquarters outwards.
		yaw += clamp(m.yaw.speed * 0.1, -0.45, 0.45) * hunt.skid
		pitch += (0.1 * hunt.skid + 0.13 * hunt.burst - 0.06 * hunt.coil) * (1 - weight * 0.4)
		lift -= leg * 0.1 * hunt.skid
		if hunt.skid > 0.35 and time >= m.nextSkid then
			m.nextSkid = time + SKID_DUST
			m.landing, m.landedAt = 0.5 + 0.5 * hunt.skid, m.position
		end
		-- Squats when it starts and dips its head when it brakes.
		pitch += clamp(m.push * 0.006, -0.1, 0.1) * (1 - weight * 0.5)
	end

	ahead += (hunt.lunge * math.min(m.length * 0.16, 3) - hunt.coil * m.length * 0.05) * hunting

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
		yaw += sin(time * 25) * 0.025 * math.max(1 - m.since / 2, 0)
	end
	pitch += senses.roar * 0.12
	m.pitch = pitch * upright

	if senses.near then
		feelGround(m, senses.heightAt, time)
		look(m, senses, time, dt)
		rest(m, not stunned and not chasing, time, dt)
		-- Whatever hangs on the body comes later and swings on.
		local climb = clamp((lift - m.rise) / dt, -20, 20)
		local whip = 0.9 + 0.4 * hunting
		swing(m.lagYaw, clamp(-m.yaw.speed * 0.42, -whip, whip), 7 * tempo, 0.32, dt)
		local pull = clamp(climb * 0.035 + m.push * 0.012, -0.5, 0.5)
		swing(m.lagPitch, pull, 9 * tempo, 0.4, dt)
	else
		table.clear(m.act :: any)
		m.show, m.hold = nil, 0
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
	local hunt = m.hunt
	if fright > 0 then
		act.spread, act.nod, act.arch = fright, fright * 0.8, -fright
	elseif m.state == "Stunned" and senses.wakeIn < 1.2 then
		act.shake = 1 - senses.wakeIn / 1.2
	elseif chasing then
		act = Hunt.pose(hunt, m)
	end
	local ahead = 0
	if m.kind == "Hop" and m.hop < 0 then
		-- The feet stay where they landed, like the body above them.
		ahead = (m.position - core.Position):Dot(Angles(0, m.yaw.at, 0).LookVector)
	end
	local ground = CFrame.new(m.position) * Angles(0, m.yaw.at, 0) * m.slope
	local gallop = clamp((m.run - 0.35) / 0.4, 0, 1) * (1 - m.weight * 0.4)
	local pose = m.pose
	local hunting = hunt.amount
	pose.phase = m.phase
	pose.time = (time + m.seed) * m.tempo
	pose.moving = if m.kind == "Hop" then 0 else m.moving
	pose.awake = 1 - clamp(m.tip.at, 0, 1)
	pose.roar = math.max(senses.roar, math.min(fury * 1.5, 1))
	pose.thrust = if chasing then 0.35 * (1 - fury) else nil
	pose.turn = m.turn.at
	pose.nod = m.nod.at
	pose.act = act
	pose.floor = core:Inverse() * ground * CFrame.new(0, m.half, ahead)
	pose.stride = m.stride
	pose.duty = m.duty
	pose.along = m.along
	pose.twist = m.twist * m.moving
	pose.gallop = gallop
	pose.walk = clamp(1 - m.run * 4, 0, 1)
	pose.hop = if m.kind == "Hop" then m.hop else nil
	pose.flap = m.flap
	pose.stroke = clamp(0.8 + m.push * 0.06 + (if chasing then 0.4 else 0), 0.35, 1.5)
	pose.lagYaw = m.lagYaw.at
	pose.lagPitch = m.lagPitch.at

	pose.fast = hunting * clamp(m.pace / 12, 0, 1)
	pose.bound = if m.form == "quad" then hunting * m.run * (1 - m.weight * 0.65) else nil
	pose.level = -m.pitch * 0.85 * hunting
	pose.brace = hunt.skid
	return pose
end

return Motion
