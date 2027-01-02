--!strict
-- Professor Mutano as an actor: joints, a face and feet that really stand on the floor. Whoever
-- directs him only says where he is and what he wants to do; springs make the way there, so that
-- head, arms, hair and coat come later and swing on. His parts come from tools/worlds/intro.py.

local Client = script.Parent.Parent
local Curve = require(script.Parent.Curve)
local Props = require(Client.Show.Props)

type Spring = Curve.Spring

-- Radians, if nothing else is said. Everything is 0 while he stands still.
export type Pose = {
	lean: number, -- of the body; more than 0 is backwards
	twist: number, -- of the body; more than 0 is to his left
	tip: number, -- of the body to the side
	sink: number, -- studs that the hips are lower
	back: number, -- studs that the hips are behind the feet
	nod: number, -- of the head; more than 0 looks up
	turn: number, -- of the head; more than 0 is to his left
	tilt: number, -- of the head to the side
	armL: number, -- 0 hangs, pi / 2 points forwards, pi up
	armR: number,
	outL: number, -- of the arm to the side
	outR: number,
	elbowL: number,
	elbowR: number,
	grabL: number, -- 1: the hand is exactly at `holdL`
	grabR: number,
	wide: number, -- studs between the feet, on top
	brow: number, -- more than 0 is worried, less is angry or sly
	browUp: number, -- studs
	lookX: number, -- of the pupils, -1 to 1; 1 is to his left
	lookY: number,
	laugh: number, -- 0 to 1: shoulders and head bounce
	shiver: number, -- 0 to 1
	flail: number, -- 0 to 1: arms row through the air
	shock: number, -- 0 to 1: his hair stands on end
	wind: number, -- 0 to 1: blows into his face
}
export type Mouth = "grin" | "talk" | "oh" | "scream" | "clench" | "hm"
export type Professor = {
	goal: Pose, -- what he wants to do
	place: CFrame, -- between his feet on the floor; or his middle while he flies
	flies: boolean,
	mouth: Mouth,
	talks: boolean, -- the mouth moves
	lids: number, -- 0: wide open, 1: half closed, 2: closed
	dots: boolean, -- tiny pupils
	fists: boolean,
	holdL: Vector3, -- see grabL
	holdR: Vector3,
	watch: Vector3?, -- eyes and head follow it
	blinks: boolean,
	hands: { Vector3 }, -- where they are now: left, right
	heart: Vector3, -- middle of his body
	hop: (speed: number) -> (), -- studs per second
	cut: () -> (), -- he is somewhere else now, nothing swings on
	step: (time: number, dt: number) -> (), -- in every frame
	hide: () -> (),
}

type Foot = {
	side: number,
	at: Vector3, -- of the sole
	from: Vector3,
	way: number, -- through its step, 1: it stands
	lift: number,
}

local AWAY = CFrame.new(0, -3000, 0)
local Angles = CFrame.Angles
local HIPS = 2.95 -- studs above the floor
local HIP = Vector3.new(0.52, -0.1, 0)
local SHOULDER = Vector3.new(1.5, 2.1, 0)
local NECK = Vector3.new(0, 2.6, 0)
local LEG, ANKLE = 1.35, 0.3 -- length of thigh and shin; height of the joint of the foot
local ARM, FOREARM = 1.45, 1.3
local PALM = Vector3.new(0, -0.55, 0)
local EYE = Vector3.new(0.55, 1.8, -1.42)
local MOUTH = Vector3.new(0, 0.58, -0.92)
local BROW = Vector3.new(0.6, 2.52, -1.12)
local HAIR = Vector3.new(0.8, 1.7, 0.1)
local STEP_SECONDS = 0.17
local STRAY = 0.45 -- studs that a foot may be wrong before it takes a step
local TELEPORT = 2.5 -- studs in one frame

local MOUTHS: { Mouth } = { "grin", "talk", "oh", "scream", "clench", "hm" }
local SIZES: { [string]: number } = { grin = 1.2, scream = 1.1, clench = 1.1 }
local SPEECH: { Mouth } = { "talk", "oh", "talk", "clench", "scream", "oh", "talk", "hm" }

-- How fast and how springy the parts follow.
type Feel = { rate: number, damping: number }
local BODY: Feel = { rate = 13, damping = 0.55 }
local HEAD: Feel = { rate = 15, damping = 0.6 }
local LIMB: Feel = { rate = 17, damping = 0.5 }
local FACE: Feel = { rate = 30, damping = 0.75 }
local CALM: Feel = { rate = 12, damping = 1 }
local FEELS: { [string]: Feel } = {
	lean = BODY,
	twist = BODY,
	tip = BODY,
	sink = BODY,
	back = BODY,
	nod = HEAD,
	turn = HEAD,
	tilt = HEAD,
	armL = LIMB,
	armR = LIMB,
	outL = LIMB,
	outR = LIMB,
	elbowL = LIMB,
	elbowR = LIMB,
	brow = FACE,
	browUp = FACE,
	lookX = FACE,
	lookY = FACE,
	shock = { rate = 22, damping = 0.3 },
}

local Professor = {}

Professor.NAMES = {
	"intro_prof_body",
	"intro_prof_head",
	"intro_prof_arm",
	"intro_prof_fore",
	"intro_prof_hand",
	"intro_prof_fist",
	"intro_prof_thigh",
	"intro_prof_shin",
	"intro_prof_boot",
	"intro_prof_flap",
	"intro_prof_hairl",
	"intro_prof_hairr",
	"intro_prof_brow",
	"intro_prof_pupil",
	"intro_prof_dot",
	"intro_prof_lid",
	"intro_prof_shut",
	"intro_prof_grin",
	"intro_prof_talk",
	"intro_prof_oh",
	"intro_prof_scream",
	"intro_prof_clench",
	"intro_prof_hm",
}

local function still(): Pose
	return {
		lean = 0,
		twist = 0,
		tip = 0,
		sink = 0,
		back = 0,
		nod = 0,
		turn = 0,
		tilt = 0,
		armL = 0.1,
		armR = 0.1,
		outL = 0.14,
		outR = 0.14,
		elbowL = 0.25,
		elbowR = 0.25,
		grabL = 0,
		grabR = 0,
		wide = 0,
		brow = 0,
		browUp = 0,
		lookX = 0,
		lookY = 0,
		laugh = 0,
		shiver = 0,
		flail = 0,
		shock = 0,
		wind = 0,
	}
end
Professor.still = still

-- Upper and lower half of a limb between two joints; its middle goes towards `bend`, and `right` is
-- the axis around which it bends.
local function limb(
	from: Vector3,
	to: Vector3,
	upper: number,
	lower: number,
	bend: Vector3,
	right: Vector3
): (CFrame, CFrame)
	local way = to - from
	if way.Magnitude < 0.05 then
		way = Vector3.new(0, -0.05, 0)
	end
	local far = math.clamp(way.Magnitude, math.abs(upper - lower) + 0.1, upper + lower - 0.005)
	local along = way.Unit
	local side = bend - along * bend:Dot(along)
	side = if side.Magnitude > 1e-3 then side.Unit else along:Cross(Vector3.xAxis).Unit
	local cos = (upper * upper + far * far - lower * lower) / (2 * upper * far)
	local middle = from + along * upper * cos + side * upper * math.sqrt(math.max(1 - cos * cos, 0))
	local function half(a: Vector3, b: Vector3): CFrame
		local up = (a - b).Unit
		local x = right - up * right:Dot(up)
		x = if x.Magnitude > 1e-3 then x.Unit else up:Cross(Vector3.zAxis).Unit
		return CFrame.fromMatrix(a, x, up, x:Cross(up))
	end
	return half(from, middle), half(middle, from + along * far)
end

function Professor.new(props: Props.Props): Professor
	local function pair(name: string): { Props.Prop }
		return { props.move(name, 1), props.move(name, 1) }
	end
	local body, head = props.move("intro_prof_body", 1), props.move("intro_prof_head", 1)
	local hair = { props.move("intro_prof_hairl", 1), props.move("intro_prof_hairr", 1) }
	local arms, fores = pair("intro_prof_arm"), pair("intro_prof_fore")
	local open, closed = pair("intro_prof_hand"), pair("intro_prof_fist")
	local thighs, shins, boots =
		pair("intro_prof_thigh"), pair("intro_prof_shin"), pair("intro_prof_boot")
	local front, back = pair("intro_prof_flap"), pair("intro_prof_flap")
	local brows, pupils, dots =
		pair("intro_prof_brow"), pair("intro_prof_pupil"), pair("intro_prof_dot")
	local lids, shut = pair("intro_prof_lid"), pair("intro_prof_shut")
	local mouths: { [string]: Props.Prop } = {}
	for _, name in MOUTHS do
		mouths[name] = props.move(`intro_prof_{name}`, SIZES[name] or 1)
	end

	local springs: { [string]: Spring } = {}
	for name, value in (still() :: any) :: { [string]: number } do
		springs[name] = Curve.spring(value)
	end
	local now = still() -- after the springs
	local feet: { Foot } = {}
	for _, side in { -1, 1 } do
		table.insert(
			feet,
			{ side = side, at = Vector3.zero, from = Vector3.zero, way = 1, lift = 0 }
		)
	end
	local nextFoot = 1
	local hips = Curve.spring(HIPS)
	local sway = Curve.spring() -- over the foot that carries him
	local coatBack, coatSide = Curve.spring(), Curve.spring()
	local hairBounce, hairSide = Curve.spring(), Curve.spring()
	local headTurn, headNod = Curve.spring(), Curve.spring()
	local high, fall = 0, 0 -- of a hop
	local lastPlace: CFrame? = nil
	local lastHead = Vector3.zero
	local lastSpeed = Vector3.zero
	local blinkAt = 1.5
	local fresh = true
	local random = Random.new(3)

	local self: Professor
	self = {
		goal = still(),
		place = AWAY,
		flies = false,
		mouth = "grin",
		talks = false,
		lids = 0,
		dots = false,
		fists = false,
		holdL = Vector3.zero,
		holdR = Vector3.zero,
		watch = nil,
		blinks = true,
		hands = { Vector3.zero, Vector3.zero },
		heart = Vector3.zero,
		hop = function(speed)
			fall = speed
		end,
		cut = function()
			fresh = true
		end,
		hide = function()
			self.place = AWAY
			fresh = true
		end,
		step = function(time, dt)
			local place = self.place
			dt = math.max(dt, 1e-4)
			local last = lastPlace or place
			local moved = place.Position - last.Position
			if moved.Magnitude > TELEPORT and not self.flies then
				fresh = true
			end
			if fresh then
				moved = Vector3.zero
			end
			lastPlace = place
			local speed = moved / dt

			for name, spring in springs do
				local goal = (self.goal :: any)[name]
				if fresh then
					spring.at, spring.speed = goal, 0
				else
					local feel = FEELS[name] or CALM
					Curve.follow(spring, goal, feel.rate, feel.damping, dt)
				end
				(now :: any)[name] = spring.at
			end

			-- The feet: each one stays where it is until the body has gone too far.
			local flies = self.flies
			local stance = 0.58 + now.wide / 2
			for _, foot in feet do
				local ideal = place * Vector3.new(foot.side * stance, 0, 0)
				if fresh or flies then
					foot.at, foot.way, foot.lift = ideal, 1, 0
				end
			end
			if not flies and not fresh then
				local pace = Vector3.new(speed.X, 0, speed.Z)
				local seconds =
					math.clamp(STEP_SECONDS - pace.Magnitude * 0.003, 0.11, STEP_SECONDS)
				for _, foot in feet do
					if foot.way < 1 then
						foot.way = math.min(foot.way + dt / seconds, 1)
						local landing = place * Vector3.new(foot.side * stance, 0, 0)
							+ pace * ((1 - foot.way) * seconds + seconds * 0.55)
						local t = foot.way
						foot.at = foot.from:Lerp(landing, t * t * (3 - 2 * t))
						foot.lift = math.sin(t * math.pi) * (0.28 + pace.Magnitude * 0.05)
					end
				end
				local one, other = feet[nextFoot], feet[3 - nextFoot]
				if other.way >= 1 and one.way >= 1 then
					-- The one that is farther behind goes first.
					local function stray(foot: Foot): number
						return (place * Vector3.new(foot.side * stance, 0, 0) - foot.at).Magnitude
					end
					if stray(other) > stray(one) + 0.3 then
						one = other
						nextFoot = 3 - nextFoot
					end
					if stray(one) > STRAY then
						one.from, one.way = one.at, 0
						nextFoot = 3 - nextFoot
					end
				end
			end

			-- A hop pulls the feet along.
			if fresh or flies then
				high, fall = 0, 0
			elseif fall ~= 0 or high > 0 then
				high += fall * dt
				fall -= 60 * dt
				if high <= 0 then
					hips.speed = math.min(hips.speed, fall * 0.3)
					high, fall = 0, 0
				end
			end

			-- The hips sink when the legs are far apart, and go over the foot that stands.
			local reach = 0
			local lifted = 0
			for _, foot in feet do
				local flat = (foot.at - place.Position) * Vector3.new(1, 0, 1)
				reach = math.max(reach, if foot.way >= 1 then flat.Magnitude - 0.55 else 0)
				lifted += foot.side * (if foot.way < 1 then math.sin(foot.way * math.pi) else 0)
			end
			local goal = math.min(HIPS, math.sqrt(math.max(6.9 - reach * reach, 1)) + 0.33)
				- now.sink
			if fresh then
				hips.at, hips.speed, sway.at, sway.speed = goal, 0, 0, 0
			else
				Curve.follow(hips, goal, 22, 0.55, dt)
				Curve.follow(sway, lifted, 14, 0.7, dt)
			end
			local laugh = math.abs(math.sin(time * 15)) * now.laugh
			local breath = math.sin(time * 2.1) * 0.035
			local fear = math.sin(time * 43) * 0.035 * now.shiver
			local root = place
				* CFrame.new(
					-sway.at * 0.14 + fear,
					(if flies then 0 else hips.at + high) + laugh * 0.14 + breath,
					now.back
				)
				* Angles(0, now.twist + sway.at * 0.06, 0)
				* Angles(now.lean + laugh * 0.1, 0, now.tip + sway.at * 0.05 + fear)
			body.put(root)
			self.heart = root * Vector3.new(0, 1.2, 0)

			-- The head; the eyes find what he watches first, then the head turns after them.
			local lookX, lookY = now.lookX, now.lookY
			local turn, nod = now.turn, now.nod
			local watch = self.watch
			if watch then
				local seen = root:PointToObjectSpace(watch) - (NECK + Vector3.new(0, 1.8, 0))
				local yaw = math.atan2(-seen.X, -seen.Z)
				local pitch = math.atan2(seen.Y, math.sqrt(seen.X * seen.X + seen.Z * seen.Z))
				turn += math.clamp(yaw, -1.35, 1.35) * 0.85
				nod += math.clamp(pitch, -0.8, 0.9) * 0.7
				lookX += math.clamp((yaw - headTurn.at) * 1.6, -1, 1)
				lookY += math.clamp((pitch - headNod.at) * 1.6, -1, 1)
			end
			if fresh then
				headTurn.at, headTurn.speed, headNod.at, headNod.speed = turn, 0, nod, 0
			else
				Curve.follow(headTurn, turn, 11, 0.65, dt)
				Curve.follow(headNod, nod, 12, 0.6, dt)
			end
			local skull = root
				* CFrame.new(NECK)
				* Angles(0, headTurn.at, 0)
				* Angles(
					headNod.at + laugh * 0.16 - math.clamp(hips.speed * 0.012, -0.2, 0.2),
					0,
					now.tilt + fear * 1.5
				)
			head.put(skull)

			-- What hangs on him follows his speed.
			local crown = skull * Vector3.new(0, 2, 0)
			local headSpeed = if fresh then Vector3.zero else (crown - lastHead) / dt
			lastHead = crown
			local push = root:VectorToObjectSpace((headSpeed - lastSpeed) / dt)
			lastSpeed = headSpeed
			local drift = root:VectorToObjectSpace(headSpeed)
			if fresh then
				for _, spring in { coatBack, coatSide, hairBounce, hairSide } do
					spring.at, spring.speed = 0, 0
				end
			else
				local pull = math.clamp(-push.Y * 0.002, -0.5, 0.5)
					- math.clamp(drift.Y * 0.02, -0.6, 0.6)
				Curve.follow(hairBounce, pull, 19, 0.22, dt)
				Curve.follow(hairSide, math.clamp(-drift.X * 0.05, -0.5, 0.5), 15, 0.25, dt)
				Curve.follow(
					coatBack,
					math.clamp(-drift.Z * 0.06 + now.wind * 1.1, -0.9, 1.3),
					11,
					0.3,
					dt
				)
				Curve.follow(coatSide, math.clamp(-drift.X * 0.06, -0.6, 0.6), 11, 0.3, dt)
			end
			local gust = now.wind * (1 + math.sin(time * 31) * 0.12)
			for index, side in { -1, 1 } do
				local up = now.shock * 0.75 + hairBounce.at * 0.7
				hair[index].put(
					skull
						* CFrame.new(HAIR * Vector3.new(side, 1, 1))
						* Angles(0, -side * gust * 0.95, 0)
						* Angles(
							0,
							0,
							side * up + hairSide.at * 0.5 + math.sin(time * 37) * 0.1 * now.wind
						)
				)
			end

			-- Legs
			local ahead = root.LookVector
			local thighLift = { 0, 0 }
			for index, foot in feet do
				local hip = root * (HIP * Vector3.new(foot.side, 1, 1))
				local ankle: Vector3
				local level: CFrame
				if flies then
					local kick = math.sin(time * 19 + index * math.pi)
					ankle = root
						* Vector3.new(foot.side * 0.8, -2.2 + math.abs(kick) * 0.5, kick * 1.3)
					level = root
				else
					ankle = foot.at + Vector3.new(0, ANKLE + foot.lift + high, 0)
					level = place.Rotation + ankle
					-- The heel leaves the floor first.
					local roll = if foot.way < 1 then -math.cos(foot.way * math.pi) * 0.45 else 0
					level *= Angles(roll * math.min(reach, 1), -foot.side * 0.16, 0)
				end
				local knee = ahead + root.RightVector * foot.side * 0.25 + Vector3.yAxis * 0.2
				local upper, lower = limb(hip, ankle, LEG, LEG, knee, root.RightVector)
				local heel = lower * Vector3.new(0, -LEG, 0)
				thighs[index].put(upper)
				shins[index].put(lower)
				boots[index].put(level.Rotation + heel)
				local down = root:VectorToObjectSpace(-upper.UpVector)
				thighLift[index] = math.atan2(-down.Z, -down.Y)
				-- The coat lies on the thighs and streams behind him.
				local hem = coatBack.at + math.sin(time * 23 + index) * 0.12 * now.wind
				local onLeg = math.clamp(thighLift[index], -0.5, 1.5)
				front[index].put(
					root
						* CFrame.new(foot.side * 0.56, 0, -0.74)
						* Angles(
							math.max(0.1, onLeg + 0.12, -hem),
							0,
							coatSide.at + foot.side * 0.06
						)
				)
				back[index].put(
					root
						* CFrame.new(foot.side * 0.56, 0, 0.74)
						* Angles(
							math.min(-0.1, onLeg - 0.12, -hem),
							0,
							coatSide.at + foot.side * 0.06
						)
				)
			end

			-- Arms: they swing against the legs, unless they have something to do.
			local stride = root:VectorToObjectSpace(feet[1].at - feet[2].at).Z * 0.3
			local hold = { self.holdL, self.holdR }
			for index, side in { -1, 1 } do
				local left = index == 1
				local lift = if left then now.armL else now.armR
				local out = if left then now.outL else now.outR
				local elbow = if left then now.elbowL else now.elbowR
				local grab = math.clamp(if left then now.grabL else now.grabR, 0, 1)
				local free = math.clamp(1 - math.abs(lift) / 1.2, 0, 1) * (1 - now.flail)
				if not flies then
					lift += math.clamp(stride, -0.9, 0.9) * side * free
				end
				local row = time * 21 + index * 2.1
				lift += math.sin(row) * 0.75 * now.flail
				out += (0.35 + math.cos(row) * 0.45) * now.flail
				elbow += laugh * 0.2
				local shoulder = root * (SHOULDER * Vector3.new(side, 1, 1))
				local upper = root.Rotation + shoulder
				upper *= Angles(0, 0, side * out) * Angles(lift + fear * 2, 0, 0)
				local lower = upper * CFrame.new(0, -ARM, 0) * Angles(math.max(elbow, 0.02), 0, 0)
				if grab > 0.01 then
					local palm = lower * (Vector3.new(0, -FOREARM, 0) + PALM)
					local goalPalm = palm:Lerp(hold[index], grab)
					local to = goalPalm - (goalPalm - shoulder).Unit * 0.5
					local bend = -ahead * 0.5 - Vector3.yAxis + root.RightVector * side * 0.5
					upper, lower = limb(shoulder, to, ARM, FOREARM, bend, root.RightVector)
				end
				arms[index].put(upper)
				fores[index].put(lower)
				local wrist = lower * CFrame.new(0, -FOREARM, 0)
				open[index].put(if self.fists then AWAY else wrist)
				closed[index].put(if self.fists then wrist else AWAY)
				self.hands[index] = wrist * PALM
			end

			-- The face
			local closing = self.lids
			if self.blinks then
				if time > blinkAt + 0.16 then
					blinkAt = time + random:NextNumber(1.1, 3.2)
				elseif time > blinkAt then
					local way = (time - blinkAt) / 0.16
					closing = math.max(closing, if way > 0.25 and way < 0.7 then 2 else 1)
				end
			end
			for index, side in { -1, 1 } do
				local eye = skull * CFrame.new(EYE * Vector3.new(side, 1, 1))
				local pupil = eye
					* CFrame.new(
						math.clamp(-lookX, -1, 1) * 0.2 + fear,
						math.clamp(lookY, -1, 1) * 0.17,
						-0.02
					)
				local hidden = closing >= 2
				pupils[index].put(if hidden or self.dots then AWAY else pupil)
				dots[index].put(if hidden or not self.dots then AWAY else pupil)
				lids[index].put(
					if closing == 1
						then eye * CFrame.new(0, 0.06, -0.12) * Angles(0, 0, side * now.brow * 0.5)
						else AWAY
				)
				shut[index].put(if hidden then eye * CFrame.new(0, 0, -0.1) else AWAY)
				brows[index].put(
					skull
						* CFrame.new(BROW * Vector3.new(side, 1, 1))
						* CFrame.new(0, now.browUp + laugh * 0.08, 0)
						-- Worried brows go up in the middle.
						* Angles(0, 0, -side * now.brow)
				)
			end
			local shown = self.mouth
			if self.talks then
				shown = SPEECH[math.floor(time * 9) * 5 % #SPEECH + 1]
			end
			for _, name in MOUTHS do
				if name == shown then
					local low = if name == "scream" then -0.1 else 0
					local wide = if name == "scream" then math.sin(time * 34) * 0.03 else 0
					mouths[name].put(skull * CFrame.new(MOUTH + Vector3.new(0, low + wide, 0)))
				else
					mouths[name].put(AWAY)
				end
			end
			fresh = false
		end,
	}
	return self
end

return Professor
