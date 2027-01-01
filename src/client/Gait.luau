--!strict
-- How the creatures move, in the game and in the fusion show. Legs, wings, tails and heads turn in
-- their joints, and wherever a creature is made of bricks the pieces bend as well: the back arches,
-- knees fold, a wave runs through the tail and the tips of the wings follow later.
-- With a `floor` in the pose the feet are planted: they stay where they touched the ground while
-- the body rolls, dips and turns above them. Motion works out such poses for the game.

local CreatureModel = require(script.Parent.CreatureModel)

local Gait = {}

-- Little things that creatures do while they stand around; everything from 0 to 1 or -1 to 1.
export type Act = {
	turn: number?, -- like in the pose, on top of it
	nod: number?,
	tilt: number?, -- of the head: 1 to its right shoulder
	sit: number?, -- hindquarters on the ground
	crouch: number?, -- whole body down
	bow: number?, -- front down, tail up
	shake: number?, -- dries its fur, any speed
	scratch: number?, -- with a hind leg; goes up and down quickly
	paw: number?, -- scrapes the ground with a front leg
	spread: number?, -- of the wings and pincers
	arch: number?, -- of the back: 1 is a hump
	wag: number?, -- of the tail
	roar: number?, -- like in the pose, on top of it
	rear: number?, -- up on the hind legs, the front ones are folded and paddle
	thrust: number?, -- head and chest forward
	raise: number?, -- right arm with the weapon up
	arms: number?, -- both arms up
	reach: number?, -- both arms forward
	drum: number?, -- with the fists on the chest
	stamp: number?, -- lifts the right foot; back to 0 puts it down
	lift: number?, -- raises neck and front of the trunk like a cobra
	sway: number?, -- neck and trunk swing from side to side
	puff: number?, -- full of air
	tuck: number?, -- pulls head, tail and legs in
	twitch: number?, -- sudden jerks
	sting: number?, -- tail strikes over the back, less than 0 winds up
	sweep: number?, -- tail to one side: 1 is its left
	flap: number?, -- beats the wings while it stands
}

export type Pose = {
	phase: number, -- of the steps
	time: number,
	moving: number, -- 0 stands, 1 runs
	awake: number, -- 0 is stunned
	roar: number, -- 1 is the loudest moment
	floats: boolean,
	rear: number?, -- 1 stands on its hind legs or leans far back
	thrust: number?, -- 1 throws head and chest forward, e.g. to breathe fire
	turn: number?, -- where it looks: 1 is far to its left
	-- Only in the game:
	nod: number?, -- 1 looks far up
	act: Act?,
	floor: CFrame?, -- moves a point of the standing creature to where the ground has it now
	stride: number?, -- studs that a foot stays behind during one step
	duty: number?, -- share of the time that a foot is on the ground
	along: number?, -- share of the stride that goes forward; the rest are steps while it turns
	twist: number?, -- radians that a foot turns back below the body until the middle of its step
	gallop: number?, -- 0 trots, 1 throws both front legs forward at once
	walk: number?, -- 1 lifts one leg after the other
	hop: number?, -- way through the leap from 0 to 1, or -1 on the ground
	flap: number?, -- phase of the wings
	stroke: number?, -- how far they swing, 1 is normal
	lagYaw: number?, -- tail and wings follow later: radians
	lagPitch: number?,

	-- Only while it hunts:
	fast: number?, -- ears, wings and tail are laid back
	bound: number?, -- the back gathers and stretches with every leap
	level: number?, -- radians by which the head makes up for the pitch of the body
	brace: number?, -- skids with stiff legs
}

type Limb = CreatureModel.Limb
type Chain = CreatureModel.Chain
type Bend = { CFrame } -- what happens to every bone, seen from the joint of the piece
-- Turn of a whole leg, and of its knee and ankle at joints of the chain.
type Step = { place: CFrame, knee: number, joint: number, ankle: number }

local LEGS = { legA = true, legB = true, strideA = true, strideB = true, hind = true }
local SECOND = { legB = true, strideB = true } -- half a step later
local SIDEWAYS = { crawlA = true, crawlB = true, skitterA = true, skitterB = true }
local STILL = CFrame.identity
local NOTHING: Act = {}
local turns: { [string]: CFrame } = {} -- of every kind of limb, used again for every creature
local TURN = math.pi * 2
local MAX_KNEE = 2.2

local Angles = CFrame.Angles

-- Way of a foot through a step: from 1 far in front to -1 far behind at an even pace while it is on
-- the ground, then quickly forward through the air. The second value is how high it is lifted.
local function step(phase: number, duty: number): (number, number)
	local at = (phase + math.pi) % TURN - math.pi
	local air = math.pi * (1 - duty)
	if math.abs(at) < air then
		local share = at / air * math.pi / 2
		return math.sin(share), math.cos(share)
	end
	return 1 - 2 * ((at - air) % TURN) / (TURN * duty), 0
end

-- When a leg takes its step, compared with the first one.
local function offset(limb: Limb, pose: Pose): number
	local second = SECOND[limb.motion] ~= nil
	local trot = if second then math.pi else 0
	if not limb.quad then
		return trot
	end
	local gallop, walk = pose.gallop or 0, pose.walk or 0
	-- Partners in a trot stand crosswise, so the hind legs have the other letter.
	local lead = if second == (limb.rear == true) then 0 else 0.7
	local leap = lead + (if limb.rear then math.pi else 0)
	return trot + (if limb.rear then walk * math.pi * 0.45 else 0) + (leap - trot) * gallop
end

-- How far the back is bent by the gallop: more than 0 is gathered, less is stretched.
local function gathered(pose: Pose): number
	local leap = 0.03 + 0.1 * (pose.gallop or 0.55) + 0.1 * (pose.bound or 0)
	return math.cos(pose.phase) * leap * pose.moving * pose.awake
end

-- Something that jerks now and then instead of swinging, from -1 to 1.
local function jerk(t: number, seed: number): number
	local beat = math.floor(t * 7 + seed)
	local value = math.sin(beat * 12.9898 + seed * 78.233) * 43758.5453
	local random = value - math.floor(value)
	-- Every second jerk is left out, so that it stops in between.
	return if random > 0.5 then (random - 0.75) * 4 else 0
end

-- Works out `turns`.
local function setTurns(pose: Pose)
	local act = pose.act or NOTHING
	local t, moving, awake = pose.time, pose.moving, pose.awake
	local roar = math.max(pose.roar, act.roar or 0)
	local rear = (pose.rear or 0) + (act.rear or 0) * 0.5
	local thrust = (pose.thrust or 0) + (act.thrust or 0)
	local fast, twitch = pose.fast or 0, act.twitch or 0
	local turn, nod = (pose.turn or 0) + (act.turn or 0), (pose.nod or 0) + (act.nod or 0)
	local swing = math.sin(pose.phase) * moving * awake
	-- Mixed creatures may have wings without flying; they move them slowly.
	local flap = (
		if pose.floats
			then math.sin(pose.flap or pose.phase * 2.5) * (pose.stroke or 1)
			else math.sin(t * 3) * 0.4 * (1 - fast) + math.sin(t * 15) * 1.5 * (act.flap or 0)
	) * awake
	-- Whoever runs lays the wings back; whoever flies needs them.
	local folded = if pose.floats then 0 else fast
	local spread = roar * 0.3 + rear * 0.35 + (act.spread or 0) * 0.7 + folded * 0.25
	local snap = math.sin(t * 2.3) * awake
	local strike = math.max(0, math.sin(t * 1.1)) ^ 8 * awake + (act.sting or 0) * 2
	local shiver = math.sin(t * 41) * 0.035 * math.max(roar, thrust)
	local lagYaw, lagPitch = pose.lagYaw or 0, pose.lagPitch or 0
	local wag, sweep, grip = act.wag or 0, act.sweep or 0, act.spread or 0
	-- The back carries the head along, a hunter keeps its eyes where they are.
	local steady = (pose.level or 0)
		+ (if pose.bound then gathered(pose) * 1.6 else 0)
		- (act.lift or 0) * 0.55
	local free = (1 - math.min(math.abs(turn), 1)) * (if pose.floor then 0.35 else 1)
	turns.legA = Angles(swing * 0.62, 0, 0)
	turns.legB = Angles(-swing * 0.62, 0, 0)
	turns.crawlA = Angles(0, swing * 0.45, math.abs(swing) * 0.15)
	turns.crawlB = Angles(0, -swing * 0.45, math.abs(swing) * 0.15)
	turns.wingL = Angles(
		lagPitch * 0.3,
		spread * 0.3 + folded * 0.6,
		-flap * 0.5 - 0.05 - spread + lagYaw * 0.3
	)
	turns.wingR = Angles(
		lagPitch * 0.3,
		-spread * 0.3 - folded * 0.6,
		flap * 0.5 + 0.05 + spread + lagYaw * 0.3
	)
	turns.tail = Angles(
		math.sin(t * 1.7) * 0.08
			- (roar + rear) * 0.1
			+ lagPitch * 0.4
			- fast * 0.12
			- (act.sting or 0) * 0.5,
		math.sin(t * 2.2 + pose.phase) * 0.16 * awake * (1 - fast * 0.5)
			+ lagYaw * (0.45 + 0.2 * fast)
			+ math.sin(t * 9) * 0.3 * wag
			+ sweep * 0.55,
		0
	)
	turns.ear = Angles(
		(0.12 + 0.45 * moving + 0.35 * fast) * awake + math.sin(t * 3.1) * 0.05 + lagPitch * 0.5,
		0,
		lagYaw * 0.3 + jerk(t, 5) * 0.4 * twitch
	)
	turns.head = Angles(
		math.sin(t * 1.4) * 0.05 * awake
			+ math.sin(pose.phase * 2 + 0.6) * 0.06 * moving * (1 - fast * 0.7)
			+ roar * 0.15
			+ rear * 0.2
			- thrust * 0.16
			+ nod * 0.55
			+ steady
			+ jerk(t, 2) * 0.25 * twitch,
		(math.sin(t * 0.7) * 0.14 * awake) * free
			+ turn * (if pose.floor then 0.62 else 0.4)
			+ shiver
			+ jerk(t, 1) * 0.55 * twitch,
		math.sin(t * 0.9) * 0.04 * awake
			+ shiver
			- (act.tilt or 0) * 0.45
			+ jerk(t, 3) * 0.6 * twitch
	)
	turns.strideA = Angles(swing * 0.48, 0, 0)
	turns.strideB = Angles(-swing * 0.48, 0, 0)
	turns.hind = Angles(swing * 0.24, 0, 0)
	turns.skitterA = Angles(0, swing * 0.25, math.abs(swing) * 0.08 - grip * 0.2)
	turns.skitterB = Angles(0, swing * 0.25, -math.abs(swing) * 0.08 + grip * 0.2)
	-- Pincers that open and close, and a tail that strikes.
	turns.clawL = Angles(0, snap * 0.22 + (roar + rear) * 0.3 + grip * 0.5, 0)
	turns.clawR = Angles(0, -snap * 0.22 - (roar + rear) * 0.3 - grip * 0.5, 0)
	turns.sting = Angles(
		-strike * 0.35 - thrust * 0.3 + math.sin(t * 1.7) * 0.05 + lagPitch * 0.4,
		math.sin(t * 1.3) * 0.12 + lagYaw * 0.4 + sweep * 0.4,
		0
	)
	turns.orbit = Angles(0, t * 1.3 % TURN, 0)
end

-- An arm that does something: raises a weapon, drums on the chest, reaches for the prey.
local function armTurn(limb: Limb, act: Act, t: number): CFrame
	local raise, arms = act.raise or 0, act.arms or 0
	local grab, drum, twitch = act.reach or 0, act.drum or 0, act.twitch or 0
	if raise == 0 and arms == 0 and grab == 0 and drum == 0 and twitch == 0 then
		return STILL
	end
	local side = if limb.pivot.X > 0 then 1 else -1
	-- Where it points already, from 0 for down to pi for up. A staff that stands upright only leans.
	local rest, most = 0.3, 3
	local chain = limb.chain
	if chain then
		local middle = chain.place.Position
		rest = math.clamp(math.atan2(-middle.Z, -middle.Y), 0, 2.6)
		if chain.size.Y > chain.size.Z * 1.6 and middle.Y > -chain.size.Y * 0.2 then
			most = 0.6
		end
	end
	local own = if side > 0 then raise else raise * 0.15
	local up = math.clamp(2.5 - rest, 0, most) * math.max(own, arms * 0.95)
		+ math.clamp(1.35 - rest, 0, most) * grab
		+ (0.35 + math.sin(t * 19 + side * math.pi / 2) * 0.35) * drum
		+ jerk(t, 7 + side) * 0.6 * twitch
	return Angles(up, 0, side * (0.3 * arms + 0.15 * own + 0.35 * drum - 0.12 * grab))
end

---------------------------------------------------------------------------
-- Bending

-- Where the bones are, seen from the joint.
local function spots(chain: Chain, scale: number): { Vector3 }
	local count = chain.rig.bones
	local list = table.create(count) :: { Vector3 }
	for i = 1, count do
		local along = CreatureModel.boneSpot(chain.rig, chain.axis, i) * chain.size
		list[i] = (chain.place * along) * scale
	end
	return list
end

local function around(point: Vector3, turn: CFrame): CFrame
	return CFrame.new(point) * turn * CFrame.new(-point)
end

-- Every bone turns a little more than the one before, `from` stays where it is.
-- `turnOf` gives the turn of the 1st, 2nd ... bone after `from`.
local function curl(
	bend: Bend,
	at: { Vector3 },
	from: number,
	to: number,
	turnOf: (count: number) -> CFrame
)
	local way = if to > from then 1 else -1
	local count = 0
	for i = from + way, to, way do
		count += 1
		bend[i] = bend[i - way] * around((at[i] + at[i - way]) / 2, turnOf(count))
	end
end

local function applyBones(chain: Chain, at: { Vector3 }, bend: Bend)
	local turned = chain.place.Rotation
	for i = 1, #at do
		local home = CFrame.new(at[i]) * turned
		local change = home:Inverse() * bend[i] * home
		for _, bones in chain.sculpt.bones or {} do
			bones[i].Transform = change
		end
	end
end

-- Long bodies with a bone for every block. The wave runs from the head to the tail as fast as the body
-- moves on, so every block goes exactly where the one in front of it has been.
local function wind(chain: Chain, at: { Vector3 }, pose: Pose, body: CFrame, hangs: boolean): Bend
	local count = #at
	local bend: Bend = table.create(count, body)
	local line = at[count] - at[1]
	local part = line.Magnitude / (count - 1)
	local length = part * count
	local act = pose.act or NOTHING
	local t, awake, moving = pose.time, pose.awake, pose.moving * pose.awake
	local style = chain.rig.style
	local lag = (pose.lagYaw or 0) * 1.1
	local hunting = pose.fast or 0
	-- Direction of the body at a share of its length: to the side and up, in radians.
	local headingAt: (share: number) -> (number, number)
	local start = Vector3.zero
	if style == "w" then
		-- Humps run forward over the worm.
		local wave = TURN / 0.62
		-- Fat ones cannot bend as much.
		local slim = math.clamp(length / (chain.size.Y * 6), 0.4, 1)
		local high = (0.5 + 0.25 * moving + 0.3 * hunting) * slim
		headingAt = function(share)
			local ends = math.clamp(math.min(share * 5, (1 - share) * 4), 0, 1)
			local phase = pose.phase + share * wave + math.sin(t * 0.6) * 0.3
			return math.cos(phase * 0.5 + 1) * 0.22 * awake + lag * share,
				math.sin(phase) * high * ends * (0.35 + 0.65 * awake)
		end
	elseif style == "f" then
		-- Fish hold the head still and beat with the tail.
		local wave = TURN / 1.15
		local phase = pose.phase * 1.5 + t * 2
		headingAt = function(share)
			local wide = (0.06 + 0.5 * share) * (0.75 + 0.5 * pose.moving + 0.3 * hunting) * awake
			return math.cos(phase - share * wave) * wide + lag * share, 0
		end
	elseif style == "d" then
		-- Flies like a ribbon in the wind.
		local wave = TURN / 0.75
		local phase = pose.phase * 1.2 + t * 1.2
		headingAt = function(share)
			local wide = (0.25 + 0.75 * math.min(share / 0.3, 1)) * (0.4 + 0.6 * awake)
			return math.cos(phase - share * wave) * 0.55 * wide + lag * share,
				math.sin(phase - share * wave) * 0.34 * wide
		end
	else
		local wave = TURN / 0.72
		local first = if hangs then 0 else 0.35
		local wide = (0.8 + 0.2 * moving) * (0.45 + 0.55 * awake)
		local phase = pose.phase + math.sin(t * 0.5) * 0.35 * (1 - pose.moving)
		start = Vector3.new(-math.sin(phase) * wide * first * length / wave, 0, 0)
		headingAt = function(share)
			local amount = first + (1 - first) * math.min(share / 0.3, 1)
			-- The tip of the tail plays while the snake rests.
			local play = math.sin(t * 2.4) * 0.5 * share ^ 5 * (1 - 0.7 * pose.moving)
			return math.cos(phase - share * wave) * wide * amount + lag * share + play * awake, 0
		end
	end
	local shake, sway = act.shake or 0, (act.sway or 0) + (act.wag or 0) * 0.5
	local place = at[1] + start
	local way = line.Unit
	local lastYaw, lastPitch = headingAt(0)
	local lowest = math.huge
	for i = 1, count do
		local yaw, pitch = headingAt((i - 0.5) / count)
		yaw += math.sin(t * 26 - i) * 0.12 * shake + math.sin(t * 2.6 - i * 0.5) * 0.14 * sway
		if i > 1 then
			-- Half a block in the old direction, half a block in the new one.
			place += (Angles(-lastPitch, lastYaw, 0) * way + Angles(-pitch, yaw, 0) * way) * (part / 2)
		end
		bend[i] = body * CFrame.new(place) * Angles(-pitch, yaw, 0) * CFrame.new(-at[i])
		lastYaw, lastPitch = yaw, pitch
		lowest = math.min(lowest, place.Y - at[i].Y)
	end
	if style == "w" then
		-- The hollows between the humps touch the ground.
		for i = 1, count do
			bend[i] = CFrame.new(0, -lowest, 0) * bend[i]
		end
	end
	return bend
end

-- The trunk as a whole: up and down with the steps, up on the hind legs, forward to attack.
local function posture(chain: Chain, pose: Pose, scale: number): CFrame
	local size = chain.size * scale
	local middle = chain.place.Position * scale
	local t, moving, awake = pose.time, pose.moving, pose.awake
	local act = pose.act or NOTHING
	local rear = (pose.rear or 0) + (act.rear or 0)
	local thrust = (pose.thrust or 0) + (act.thrust or 0)
	local sit, crouch, bow = act.sit or 0, act.crouch or 0, act.bow or 0
	-- In the game the whole model bobs already, see Motion.
	local bob = if pose.floor then 0 else math.cos(pose.phase * 2) * 0.03 * moving
	local high = bob + math.sin(t * 1.8) * 0.008 * awake - crouch * 0.2
	local tilt = if pose.floor
		then Angles(0, 0, math.sin(t * 26) * 0.1 * (act.shake or 0))
		else Angles(
			math.sin(pose.phase * 2) * 0.03 * moving,
			0,
			math.sin(pose.phase) * 0.045 * moving
		)
	local moved = CFrame.new(0, size.Y * high, -size.Z * 0.07 * thrust)
	if chain.axis.Y > 0 then
		moved *= CFrame.new(0, -size.Y * 0.2 * sit, size.Z * 0.12 * sit)
		return moved
			* around(
				middle - Vector3.new(0, size.Y / 2, 0),
				tilt * Angles((act.rear or 0) * 0.25 - bow * 0.2, 0, 0)
			)
	end
	if chain.rig.style ~= "-" then
		rear *= 0.12 -- it is long and lies on the ground
	end
	local hips = middle + Vector3.new(0, -size.Y * 0.2, size.Z * 0.35)
	local chest = middle + Vector3.new(0, -size.Y * 0.2, -size.Z * 0.35)
	return moved
		* around(chest, Angles(sit * 0.5, 0, 0))
		* around(hips, Angles(rear * 0.42 - thrust * 0.06 - bow * 0.3, 0, 0))
		* around(middle, tilt)
end

local function bendTrunk(chain: Chain, at: { Vector3 }, pose: Pose, body: CFrame): Bend
	if chain.rig.style ~= "-" then
		return wind(chain, at, pose, body, false)
	end
	local count = #at
	local bend: Bend = table.create(count, body)
	local act = pose.act or NOTHING
	local t, moving = pose.time, pose.moving * pose.awake
	local roar = math.max(pose.roar, act.roar or 0)
	local rear = (pose.rear or 0) + (act.rear or 0)
	local thrust = (pose.thrust or 0) + (act.thrust or 0)
	local lift, sway, puff = act.lift or 0, act.sway or 0, act.puff or 0
	local jolt = jerk(t, 4) * 0.12 * (act.twitch or 0)
	local turn = (pose.turn or 0) + (act.turn or 0)
	local nod = (pose.nod or 0) + (act.nod or 0)
	local hump, sit = act.arch or 0, act.sit or 0
	local lagYaw = pose.lagYaw or 0
	local breath = math.sin(t * 1.8) * (if pose.floor then 0.02 else 0.012) * pose.awake
	local shiver = math.sin(t * 38) * 0.012 * math.max(roar, thrust)
	local swing = math.sin(pose.phase)
	local function shake(number: number): number
		return math.sin(t * 26 - number * 1.1) * 0.13 * (act.shake or 0)
	end
	-- Moves the bones apart, so that the whole trunk swells or stretches.
	local function swell(share: number)
		if share == 0 then
			return
		end
		local way = (at[count] - at[1]) / (count - 1)
		for i = 1, count do
			bend[i] *= CFrame.new(way * ((i - (count + 1) / 2) * share))
		end
	end
	if chain.axis.Y > 0 then
		-- Stands upright: shoulders turn against the hips.
		curl(bend, at, 1, count, function(number)
			return Angles(
				breath
					- 0.035 * moving
					+ roar * 0.05
					+ rear * 0.08
					- thrust * 0.11
					- hump * 0.1
					+ math.min(nod, 0) * 0.08
					- sit * 0.03,
				-swing * 0.06 * moving + turn * 0.09 + shiver + shake(number) + jolt - lagYaw * 0.05,
				swing * 0.03 * moving
					+ math.sin(t * 0.9) * 0.012
					+ lagYaw * 0.06
					+ math.sin(t * 2.6 - number * 0.5) * 0.09 * sway
			)
		end)
		swell(puff * (0.13 + math.sin(t * 9) * 0.02))
		return bend
	end
	-- On all fours: the back arches and stretches with every leap, and sways like a cat's.
	local arch = gathered(pose)
	local middle = (count + 1) // 2
	curl(bend, at, middle, 1, function(number)
		return Angles(
			breath
				- arch
				+ roar * 0.08
				+ rear * 0.09
				+ lift * 0.32
				- thrust * 0.07
				+ math.min(nod, 0) * 0.13
				- hump * 0.12
				- sit * 0.1,
			swing * 0.06 * moving
				+ math.sin(t * 2.6 - number * 0.9) * 0.24 * sway
				+ turn * 0.14
				+ jolt
				+ shiver,
			swing * 0.035 * moving + shake(number)
		)
	end)
	curl(bend, at, middle, count, function(number)
		return Angles(
			breath + arch + thrust * 0.05 + hump * 0.16,
			math.sin(pose.phase + 1) * 0.07 * moving
				- turn * 0.07 * (if pose.floor then 0 else 1)
				+ lagYaw * 0.2
				+ math.sin(t * 1.1) * 0.015,
			-swing * 0.035 * moving - shake(number)
		)
	end)
	swell(
		puff * (0.13 + math.sin(t * 9) * 0.02)
			- math.cos(pose.phase) * 0.07 * (pose.bound or 0) * moving
	)
	return bend
end

-- What the trunk does to a point on it.
local function follow(chain: Chain, bend: Bend, point: Vector3): CFrame
	local along = (chain.place:PointToObjectSpace(point) / chain.size):Dot(chain.axis) + 0.5
	local bone, share = CreatureModel.boneAt(along, #bend)
	return bend[bone]:Lerp(bend[bone + 1], share)
end

-- Where the sole has to be right now, seen from the core.
local function footAt(limb: Limb, foot: Vector3, pose: Pose, floor: CFrame, size: number): Vector3
	local rest = (limb.pivot.Position + foot) * size
	local length = -foot.Y * size
	local act = pose.act or NOTHING
	local hop = pose.hop
	if hop and hop >= 0 then
		-- Pushed off behind, tucked in, stretched forward for the landing.
		local tuck = math.sin(hop * math.pi)
		return rest
			+ Vector3.new(0, tuck * 0.35, (0.55 - hop * 1.1) * math.min(tuck * 3, 1)) * length
	end
	local duty = pose.duty or 0.5
	local way, lift = step(pose.phase + offset(limb, pose), duty)
	local brace, tuck = pose.brace or 0, act.tuck or 0
	local stride = (pose.stride or 0) * pose.moving * (1 - 0.8 * brace)
	if limb.motion == "hind" then
		stride *= 0.5
	end
	-- In a curve the ground goes past on an arc.
	local turned = way * (pose.twist or 0)
	local back = -way * stride * (pose.along or 1) / 2
	rest = Angles(0, turned, 0) * rest + Angles(0, turned / 2, 0) * Vector3.new(0, 0, back)
	local x, y, z = 0, 0, 0
	y += lift * math.min(stride * 0.32, length * 0.42)
	-- Legs that brake are far in front of the body, legs of a turtle vanish in its shell.
	z -= brace * length * 0.4
	x -= rest.X * 0.3 * tuck
	z -= rest.Z * 0.3 * tuck
	local stamp = act.stamp or 0
	if stamp > 0 and limb.pivot.X > 0 and not limb.rear then
		y += 0.55 * length * stamp
		z -= 0.2 * length * stamp
	end
	local right = SECOND[limb.motion] ~= nil
	local sit, bow = act.sit or 0, act.bow or 0
	if limb.rear or not limb.quad then
		z -= sit * length * 0.3
		if right and limb.rear then
			local scratch = act.scratch or 0
			local quick = math.sin(pose.time * 24) * 0.09
			local amount = math.min(scratch * 1.5, 1)
			y += (0.62 + quick) * length * scratch
			z -= (0.75 + quick) * length * amount
			x += math.sign(limb.pivot.X) * 0.2 * length * amount
		end
	elseif limb.quad then
		z -= bow * length * 0.6
		if right then
			local paw = act.paw or 0
			local scrape = math.sin(pose.time * 7)
			y += math.max(math.cos(pose.time * 7), 0) * 0.35 * length * paw
			z -= scrape * 0.3 * length * paw
		end
	end
	return floor * (rest + Vector3.new(x, y, z))
end

-- Puts a leg between its hip and the place of the foot. Only a leg with bones can fold.
local function reach(limb: Limb, foot: Vector3, target: Vector3, hip: CFrame, size: number): Step
	local chain = limb.chain
	local down = foot * size
	local to = hip.Rotation:Inverse() * (target - hip.Position)
	local aim = math.atan2(-to.Z, -to.Y) - math.atan2(-down.Z, -down.Y)
	aim = math.clamp((aim + math.pi) % TURN - math.pi, -1.5, 1.5)
	local side = math.clamp(math.atan2(to.X, -to.Y) - math.atan2(down.X, -down.Y), -0.5, 0.5)
	local result: Step = { place = STILL, knee = 0, joint = 2, ankle = 0 }
	if chain and limb.parts == 1 and chain.sculpt.bones then
		-- The knee is the joint of the chain that is nearest to the middle of the leg.
		local long = Vector2.new(down.Z, down.Y).Magnitude
		local upper, best = long / 2, math.huge
		for count = 1, chain.rig.bones - 1 do
			local share = 0.5 - count / chain.rig.bones
			local under = -(chain.place.Position.Y + chain.size.Y * share) * size
			if math.abs(under - long / 2) < best then
				best = math.abs(under - long / 2)
				upper, result.joint = under, count
			end
		end
		upper = math.clamp(upper, long * 0.2, long * 0.8)
		local lower = long - upper
		-- The part of the leg that turns in the ankle moves the sole, so the rest makes up for it.
		local bones = chain.rig.bones
		local tip = (1 - math.min(result.joint + 2, bones - 1) / bones) * chain.size.Y * size
		local lean = math.atan2(-down.Z, -down.Y)
		local z, y = to.Z, math.min(to.Y, -0.01)
		for _ = 1, 3 do
			local far = math.min(math.sqrt(z * z + y * y), long)
			local cos = (far * far - upper * upper - lower * lower) / (2 * upper * lower)
			local knee = math.min(math.acos(math.clamp(cos, -1, 1)), MAX_KNEE)
			aim = math.atan2(-z, -y)
				- lean
				+ math.atan2(lower * math.sin(knee), upper + lower * math.cos(knee))
			-- Most of the sole stays flat on the ground.
			local ankle = math.clamp((knee - aim) * 0.6, -0.7, 0.9)
			result.knee, result.ankle = knee, ankle
			local shin = aim - knee
			z = to.Z + tip * (math.sin(shin + ankle) - math.sin(shin))
			y = math.min(to.Y + tip * (math.cos(shin + ankle) - math.cos(shin)), -0.01)
		end
		aim = math.clamp((aim + math.pi) % TURN - math.pi, -1.9, 1.9)
	end
	result.place = Angles(0, 0, side) * Angles(aim, 0, 0)
	return result
end

-- Turns one direction into another one.
local function between(from: Vector3, to: Vector3): CFrame
	return CFrame.fromRotationBetweenVectors(from.Unit, to.Unit)
end

-- A leg of a spider or crab. `place` is its hip. The foot keeps its place on the ground while the body
-- moves on, then it is lifted over to the next place; the knee follows.
local function bendInsect(limb: Limb, chain: Chain, pose: Pose, place: CFrame, size: number): Bend
	local function seen(point: Vector3): Vector3
		return (chain.place * (point * chain.size)) * size
	end
	local knee, foot = seen(chain.rig.points[1]), seen(chain.rig.points[2])
	local upper, lower = knee.Magnitude, (foot - knee).Magnitude
	local act = pose.act or NOTHING
	local moving = pose.moving * pose.awake
	local second = limb.motion == "skitterB" or limb.motion == "crawlB"
	-- Neighbours take turns, and a small wave runs from back to front.
	local phase = pose.phase
		+ (if second then math.pi else 0)
		- limb.pivot.Z * size / math.max(upper, 0.1) * 0.35
	local way, lift = step(phase, pose.duty or 0.6)
	local wide = upper + lower
	local stride = (pose.stride or wide * 0.35) * moving
	local rest = limb.pivot.Position * size + foot
	local turned = way * (pose.twist or 0)
	local target = Angles(0, turned, 0) * rest
		+ Vector3.new(
			0,
			lift * math.min(stride * 0.45, wide * 0.3),
			-way * stride * (pose.along or 1) / 2
		)
	local side = if limb.pivot.X > 0 then 1 else -1
	-- While it stands a foot taps now and then; upset ones raise the front legs.
	local seed = limb.pivot.Z * 1.9 + side
	local tap = math.max(math.sin(pose.time * 1.3 + seed * 2), 0.93) - 0.93
	target += Vector3.new(0, tap * 5 * wide * 0.3 * (1 - pose.moving) * pose.awake, 0)
	local raised = math.max(act.rear or 0, act.spread or 0, pose.rear or 0) * pose.awake
	if raised > 0 and limb.pivot.Z < -0.1 then
		local wave = math.sin(pose.time * 9 + side) * 0.08
		target += Vector3.new(side * 0.1, 0.55 + wave, -0.25) * wide * raised
	end
	local tuck = math.max(act.tuck or 0, 1 - pose.awake)
	target = target:Lerp(
		limb.pivot.Position * size + Vector3.new(foot.X * 0.45, foot.Y * 0.8, foot.Z * 0.45),
		tuck * 0.8
	)
	if pose.floor and not pose.floats then
		target = pose.floor * target
	end

	local to = place:PointToObjectSpace(target)
	local far = math.clamp(to.Magnitude, math.abs(upper - lower) + 0.05, wide * 0.995)
	local way3 = to.Unit
	local out = knee - way3 * knee:Dot(way3)
	out = if out.Magnitude > 1e-3 then out.Unit else Vector3.yAxis
	local cos = math.clamp((upper * upper + far * far - lower * lower) / (2 * upper * far), -1, 1)
	local bent = way3 * upper * cos + out * upper * math.sqrt(1 - cos * cos)
	return {
		between(knee, bent),
		CFrame.new(bent) * between(foot - knee, way3 * far - bent) * CFrame.new(-knee),
	}
end

-- Every block turns a little against the one before it, more and more to the tip.
local function bendTentacle(limb: Limb, at: { Vector3 }, pose: Pose): Bend
	local bend: Bend = table.create(#at, STILL)
	local act = pose.act or NOTHING
	local t, moving, awake = pose.time, pose.moving * pose.awake, pose.awake
	local seed = limb.pivot.X * 1.3 + limb.pivot.Z * 0.9
	local excited = 1 + 0.5 * moving + math.max(pose.roar, act.roar or 0) + (act.spread or 0) * 0.6
	local second = if limb.motion == "skitterB" then math.pi else 0
	for i = 1, #at do
		local wide = math.min(0.05 + 0.03 * i, 0.22) * excited * awake
		local turn = Angles(
			math.sin(t * 1.6 - i * 0.7 + seed) * wide
				+ math.sin(pose.phase + second - i * 0.5) * 0.09 * moving,
			math.cos(t * 1.2 - i * 0.6 + seed) * wide * 0.5 + (pose.lagYaw or 0) * 0.1,
			math.sin(t * 1.3 - i * 0.65 + seed * 1.7) * wide
		)
		bend[i] = (if i > 1 then bend[i - 1] else STILL) * around(at[i], turn)
	end
	return bend
end

local function bendLimb(limb: Limb, chain: Chain, at: { Vector3 }, pose: Pose, leg: Step?): Bend
	local style = chain.rig.style
	if style == "t" then
		return bendTentacle(limb, at, pose)
	elseif style ~= "-" and style ~= "i" then
		return wind(chain, at, pose, STILL, true)
	end
	local bones = #at
	local bend: Bend = table.create(bones, STILL)
	local t, moving, awake = pose.time, pose.moving * pose.awake, pose.awake
	local motion = limb.motion
	local from, to = 1, bones
	if chain.fromEnd then
		from, to = bones, 1
	end
	if leg then
		curl(bend, at, bones, 1, function(count)
			local turn = if count == leg.joint then -leg.knee else 0
			if count == math.min(leg.joint + 2, bones - 1) then
				turn += leg.ankle
			end
			return if turn == 0 then STILL else Angles(turn, 0, 0)
		end)
	elseif LEGS[motion] then
		-- The knee folds while the leg swings forward, the foot stretches afterwards.
		local phase = pose.phase + (if SECOND[motion] then math.pi else 0)
		local lifted = math.max(math.cos(phase), 0) * moving
		local knee = if motion == "hind" then 0.3 else 0.85
		local paw = if limb.pivot.Z < 0 then (pose.rear or 0) * 0.8 else 0
		local act = pose.act or NOTHING
		local drum = if limb.foot then 0 else act.drum or 0
		local side = if limb.pivot.X > 0 then 1 else -1
		if pose.floats then
			paw += 0.22 + math.sin(t * 2.1 + phase) * 0.08
		elseif pose.floor then
			paw += (1 - awake) * 0.4
		end
		curl(bend, at, from, to, function(count)
			if count == 2 then
				-- Elbows bend the other way: the fists come up to the chest.
				return Angles(-lifted * knee - paw + 1.5 * drum, 0, -side * 0.8 * drum)
			elseif count == 4 then
				return Angles(lifted * knee * 0.45 + paw * 0.3, 0, 0)
			end
			return STILL
		end)
	elseif motion == "tail" then
		local lagYaw, lagPitch = pose.lagYaw or 0, pose.lagPitch or 0
		local act = pose.act or NOTHING
		curl(bend, at, from, to, function(count)
			local late = 0.6 + count * 0.2
			local wave = math.sin(t * 2.2 + pose.phase - count * 0.85) * (0.13 + 0.05 * moving)
			-- Behind a hunter it streams, and swings far out in every curve.
			wave += lagYaw * 0.15 * count * (pose.fast or 0) * 0.5
			wave += lagYaw * 0.3 * late + math.sin(t * 9 - count * 0.7) * 0.12 * (act.wag or 0)
			wave += (act.sweep or 0) * 0.16

			local lift = math.sin(t * 1.7 - count * 0.7) * 0.05
				- (pose.roar + (pose.rear or 0)) * 0.05
				+ lagPitch * 0.25 * late
			return if chain.axis.Y > 0
				then Angles(lift, 0, wave * awake)
				else Angles(lift, wave * awake, 0)
		end)
	elseif motion == "wingL" or motion == "wingR" then
		-- The tips are late, so the wing bends against the air.
		local side = if motion == "wingL" then -1 else 1
		local flap = pose.flap or pose.phase * 2.5
		local stroke = pose.stroke or 1
		curl(bend, at, from, to, function(count)
			local late = if pose.floats
				then math.sin(flap - count * 0.65) * 0.2 * stroke
				else math.sin(t * 3 - count * 0.65) * 0.09
					+ math.sin(t * 15 - count * 0.65) * 0.25 * ((pose.act or NOTHING).flap or 0)
			return Angles(0, side * late * 0.35, side * late * awake)
		end)
	elseif motion == "head" then
		-- The neck leads and the muzzle follows; several heads on one body look around on their own.
		local act = pose.act or NOTHING
		local roar = math.max(pose.roar, act.roar or 0)
		local own = (limb.pivot.X + chain.place.X) * 1.7
		local fast = pose.fast or 0
		local turn = math.clamp((pose.turn or 0) + (act.turn or 0), -1.2, 1.2)
		local nod = (pose.nod or 0) + (act.nod or 0)
		curl(bend, at, from, to, function(count)
			-- For a roar the neck goes back and the muzzle up.
			local open = (if count <= 2 then 0.1 else -0.05) * roar
			local pitch = math.sin(t * 1.4 - count * 0.7 + own) * 0.022 * awake
				+ math.sin(pose.phase * 2 - count * 0.8) * 0.035 * moving * (1 - fast * 0.6)
				+ nod * 0.05
				+ open
				- (pose.thrust or 0) * 0.04
			local yaw = turn * 0.075
				+ math.sin(t * 0.8 - count * 0.6 + own) * 0.03 * awake
				+ (pose.lagYaw or 0) * 0.08
				+ math.sin(t * 26 - count) * 0.06 * (act.shake or 0)
			return if chain.axis.Y > 0 then Angles(pitch, yaw * 0.6, 0) else Angles(pitch, yaw, 0)
		end)
	elseif motion == "snout" then
		-- A trunk swings below the head and curls up for a roar.
		local act = pose.act or NOTHING
		local up = math.max(pose.roar, act.roar or 0) * 0.3 + math.max(math.sin(t * 0.6), 0.8) - 0.8
		curl(bend, at, bones, 1, function(count)
			return Angles(
				up * 0.7 * awake + math.sin(t * 1.6 - count * 0.7) * 0.05 * awake,
				0,
				math.sin(t * 1.1 - count * 0.6) * 0.09 * awake
					+ math.sin(pose.phase - count * 0.7) * 0.08 * moving
			)
		end)
	elseif motion == "clawL" or motion == "clawR" then
		-- The arm stretches while the pincer opens, and folds again when it closes.
		local act = pose.act or NOTHING
		local side = if motion == "clawL" then 1 else -1
		local wide = math.max(pose.roar, act.roar or 0) + (pose.rear or 0) + (act.spread or 0)
		curl(bend, at, from, to, function(count)
			local grip = math.sin(t * 2.3 - count * 0.55 + side) * 0.07 * awake
			local lift = math.sin(t * 1.5 - count * 0.5 + side * 0.8) * 0.045 * awake
				+ math.sin(pose.phase + side * 1.2 - count * 0.4) * 0.05 * moving
				+ wide * 0.07
			return Angles(lift, side * (grip + wide * 0.05), 0)
		end)
	elseif motion == "sting" then
		local act = pose.act or NOTHING
		local strike = math.max(0, math.sin(t * 1.1)) ^ 8 * awake + (act.sting or 0) * 1.5
		curl(bend, at, from, to, function(count)
			local wave = math.sin(t * 1.9 - count * 0.7) * 0.07 * awake + (pose.lagYaw or 0) * 0.12
			local lift = math.sin(t * 1.5 - count * 0.5) * 0.04 * awake - strike * 0.1
			return if chain.axis.Y > 0 then Angles(lift, 0, wave) else Angles(lift, wave, 0)
		end)
	end
	return bend
end

-- Legs that stick out to the side, as long as they are stiff.
local function crawl(limb: Limb, pose: Pose): CFrame
	local motion = limb.motion
	local side = if math.abs(limb.pivot.X) > 0.1
		then math.sign(limb.pivot.X)
		elseif motion == "skitterA" or motion == "crawlA" then -1
		else 1
	local second = (motion == "crawlB") ~= (side < 0)
	local way, lift = step(pose.phase + (if second then math.pi else 0), pose.duty or 0.5)
	local wide = (if motion:sub(1, 5) == "crawl" then 0.42 else 0.28) * pose.moving
	local act = pose.act or NOTHING
	local up = (act.spread or 0) * 0.16 + (act.stamp or 0) * 0.2 - (act.tuck or 0) * 0.3
	return Angles(0, side * way * wide, side * (lift * wide * 0.4 + up))
end

-- Ears flick now and then, and are laid back by whoever runs or roars.
local function tipTurn(pose: Pose, seed: number): CFrame
	local act = pose.act or NOTHING
	local flick = math.max(math.sin(pose.time * 0.9 + seed), 0.93) - 0.93
	local back = 0.2 * pose.moving
		+ 0.25 * (pose.fast or 0)
		+ 0.2 * math.max(pose.roar, act.roar or 0)
	return Angles(
		(
			back
			+ math.sin(pose.time * 1.4 + seed) * 0.03
			+ math.sin(pose.phase * 2) * 0.05 * pose.moving
		) * pose.awake,
		0,
		math.sin(pose.time * 24) * flick * 1.8 * pose.awake + (pose.lagYaw or 0) * 0.12
	)
end

-- Puts all limbs and bones where they belong. `scale`: what Model:ScaleTo made of the creature.
function Gait.move(limbs: { Limb }, pose: Pose, scale: number?)
	local size = scale or 1
	local act = pose.act or NOTHING
	setTurns(pose)
	local trunk: Chain? = nil
	local spine: Bend = {}
	for _, limb in limbs do
		local chain = limb.chain
		if limb.motion == "trunk" and chain then
			trunk = chain
			local at = spots(chain, size)
			local body = posture(chain, pose, size)
			local home = chain.place
			local place = CFrame.new(home.Position * size) * home.Rotation
			if chain.sculpt.bones then
				spine = bendTrunk(chain, at, pose, body)
				applyBones(chain, at, spine)
				limb.weld.C0 = place
			else
				spine = table.create(chain.rig.bones, body) -- made of one piece
				limb.weld.C0 = body * place
			end
			break
		end
	end
	local floor = pose.floor
	local rear, tuck = act.rear or 0, act.tuck or 0
	local carriers: { [Limb]: { place: CFrame, last: CFrame? } } = {} -- necks and heads, already in place
	-- The front of a snake swings to and fro, its eyes stay on the way.
	local steady = STILL
	if trunk and trunk.rig.style ~= "-" and #spine > 1 then
		local front = spine[1].LookVector
		steady = Angles(0, math.atan2(front.X, -front.Z) * 0.8, 0)
	end
	for _, limb in limbs do
		local motion = limb.motion
		if motion == "trunk" then
			continue
		end
		local pivot = limb.pivot
		local place = CFrame.new(pivot.Position * size) * pivot.Rotation
		local on = limb.on
		local carrier = if on then carriers[on] else nil
		if on and carrier then
			-- Goes with the far end of what it sits on, which comes before it in the list.
			local seat = CFrame.new(on.pivot:ToObjectSpace(pivot).Position * size)
			place = carrier.place * (carrier.last or STILL) * seat
			if motion == "head" then
				-- The neck has turned already, the head adds the rest.
				place *= STILL:Lerp(turns.head, 0.45)
			elseif motion == "tip" then
				place *= tipTurn(pose, pivot.Y * 3)
			elseif motion == "jaw" then
				-- Wide open for a roar, a little while it runs, and now and then it snaps.
				local snap = math.max(math.sin(pose.time * 1.1 + pivot.Y), 0.9) - 0.9
				local open = math.max(pose.roar, act.roar or 0) * 0.34
					+ 0.05 * pose.moving * (1 + math.sin(pose.phase * 2))
					+ snap * math.abs(math.sin(pose.time * 13)) * 2
				place *= Angles(-open * pose.awake, 0, 0)
			end
			limb.weld.C0 = place
			local row = limb.chain
			local last: CFrame? = nil
			if row and limb.parts == 1 and row.sculpt.bones then
				local at = spots(row, size)
				local bend = bendLimb(limb, row, at, pose, nil)
				applyBones(row, at, bend)
				last = bend[if row.fromEnd then 1 else #bend]
			end
			if motion == "head" then
				carriers[limb] = { place = place, last = last }
			end
			continue
		end
		if trunk then
			local carried = follow(trunk, spine, pivot.Position)
			if LEGS[motion] and (limb.foot or not floor) then
				-- Legs stay under the body, only the front ones go up with it.
				local free = if pivot.Z < 0 then math.min((pose.rear or 0) + rear, 1) else 0
				local moved = carried * place
				place = CFrame.new(moved.Position) * place.Rotation:Lerp(moved.Rotation, free)
			else
				place = carried * place
				if tuck > 0 and trunk.axis.Z > 0 then
					local deep = trunk.size.Z * size * tuck
					if motion == "head" or motion == "ear" then
						place *= CFrame.new(0, 0, deep * 0.24)
					elseif motion == "tail" then
						place *= CFrame.new(0, 0, -deep * 0.12)
					end
				end
			end
		end
		local foot = limb.foot
		local leg: Step? = nil
		if floor and foot and not pose.floats and pose.awake > 0.05 then
			local target = footAt(limb, foot, pose, floor, size)
			leg = reach(limb, foot, target, place, size)
			-- A stunned creature lets go of the ground, and so do the front legs of one that rears up.
			local up = if limb.quad and not limb.rear then math.clamp(rear * 1.6, 0, 1) else 0
			local hold = pose.awake * (1 - up)
			place *= STILL:Lerp(leg.place, hold)
			leg.knee = leg.knee * hold + 0.4 * (1 - hold)
			leg.ankle *= hold
			if up > 0 then
				local paddle = math.sin(pose.time * 8 + (if pivot.X > 0 then 1.9 else 0))
				place *= Angles((0.75 + paddle * 0.3) * up, 0, 0)
				leg.knee += (0.95 + paddle * 0.35) * up
			end
		else
			local row = limb.chain
			local style = if row
					and limb.parts == 1
					and row.sculpt.bones
				then row.rig.style
				else "-"
			if row and style == "i" then
				limb.weld.C0 = place
				applyBones(row, spots(row, size), bendInsect(limb, row, pose, place, size))
				continue
			end
			local angle = if SIDEWAYS[motion]
					and floor
					and style == "-"
				then crawl(limb, pose)
				elseif SIDEWAYS[motion] and style == "t" then nil
				else turns[motion]
			if style == "s" then
				-- This tail lies on the ground, whatever the body above it does.
				place = CFrame.new(place.Position)
				if floor then
					place = CFrame.new(floor * (pivot.Position * size)) * floor.Rotation
				end
				angle = nil
			end
			if motion == "head" then
				place *= steady
			end
			if angle then
				place *= angle
			end
			if act ~= NOTHING and LEGS[motion] and motion ~= "hind" and not foot then
				place *= armTurn(limb, act, pose.time)
			end
		end
		local chain = limb.chain
		if motion == "head" and chain and math.abs(chain.place.X) > 0.5 then
			-- One of several heads.
			local own = chain.place.X
			place *= Angles(
				math.sin(pose.time * 1.1 + own) * 0.07 * pose.awake,
				math.sin(pose.time * 0.8 + own * 2) * 0.09 * pose.awake,
				0
			)
		end
		limb.weld.C0 = place
		local bend: Bend? = nil
		if chain and limb.parts == 1 and chain.sculpt.bones then
			local at = spots(chain, size)
			bend = bendLimb(limb, chain, at, pose, leg)
			applyBones(chain, at, bend)
		end
		if motion == "head" then
			local last = if bend and chain then bend[if chain.fromEnd then 1 else #bend] else nil
			carriers[limb] = { place = place, last = last }
		end
	end
end

return Gait
