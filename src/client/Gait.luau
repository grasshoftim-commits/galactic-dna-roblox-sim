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
	slither: number?, -- 1 winds over the ground
}

type Limb = CreatureModel.Limb
type Chain = CreatureModel.Chain
type Bend = { CFrame } -- what happens to every bone, seen from the joint of the piece
-- Turn of a whole leg, and of its knee and ankle at joints of the chain.
type Step = { place: CFrame, knee: number, joint: number, ankle: number }

local BONES = CreatureModel.BONES
local LEGS = { legA = true, legB = true, strideA = true, strideB = true, hind = true }
local SECOND = { legB = true, strideB = true } -- half a step later
local SIDEWAYS = { crawlA = true, crawlB = true, skitterA = true, skitterB = true }
local STILL = CFrame.identity
local NOTHING: Act = {}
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

-- Turn of every kind of limb.
local function angles(pose: Pose): { [string]: CFrame }
	local t, moving, awake, roar = pose.time, pose.moving, pose.awake, pose.roar
	local rear, thrust = pose.rear or 0, pose.thrust or 0
	local act = pose.act or NOTHING
	local turn, nod = (pose.turn or 0) + (act.turn or 0), (pose.nod or 0) + (act.nod or 0)
	local swing = math.sin(pose.phase) * moving * awake
	-- Mixed creatures may have wings without flying; they move them slowly.
	local flap = (
		if pose.floats
			then math.sin(pose.flap or pose.phase * 2.5) * (pose.stroke or 1)
			else math.sin(t * 3) * 0.4
	) * awake
	local spread = roar * 0.3 + rear * 0.35 + (act.spread or 0) * 0.7
	local snap = math.sin(t * 2.3) * awake
	local strike = math.max(0, math.sin(t * 1.1)) ^ 8 * awake
	local shiver = math.sin(t * 41) * 0.035 * math.max(roar, thrust)
	local lagYaw, lagPitch = pose.lagYaw or 0, pose.lagPitch or 0
	local wag = act.wag or 0
	local free = (1 - math.min(math.abs(turn), 1)) * (if pose.floor then 0.35 else 1)
	return {
		legA = Angles(swing * 0.62, 0, 0),
		legB = Angles(-swing * 0.62, 0, 0),
		crawlA = Angles(0, swing * 0.45, math.abs(swing) * 0.15),
		crawlB = Angles(0, -swing * 0.45, math.abs(swing) * 0.15),
		wingL = Angles(lagPitch * 0.3, spread * 0.3, -flap * 0.5 - 0.05 - spread + lagYaw * 0.3),
		wingR = Angles(lagPitch * 0.3, -spread * 0.3, flap * 0.5 + 0.05 + spread + lagYaw * 0.3),
		tail = Angles(
			math.sin(t * 1.7) * 0.08 - (roar + rear) * 0.1 + lagPitch * 0.4,
			math.sin(t * 2.2 + pose.phase) * 0.16 * awake
				+ lagYaw * 0.45
				+ math.sin(t * 9) * 0.3 * wag,
			0
		),
		ear = Angles(
			(0.12 + 0.45 * moving) * awake + math.sin(t * 3.1) * 0.05 + lagPitch * 0.5,
			0,
			lagYaw * 0.3
		),
		head = Angles(
			math.sin(t * 1.4) * 0.05 * awake
				+ math.sin(pose.phase * 2 + 0.6) * 0.06 * moving
				+ roar * 0.15
				+ rear * 0.2
				- thrust * 0.16
				+ nod * 0.55,
			(math.sin(t * 0.7) * 0.14 * awake) * free
				+ turn * (if pose.floor then 0.62 else 0.4)
				+ shiver,
			math.sin(t * 0.9) * 0.04 * awake + shiver - (act.tilt or 0) * 0.45
		),
		strideA = Angles(swing * 0.48, 0, 0),
		strideB = Angles(-swing * 0.48, 0, 0),
		hind = Angles(swing * 0.24, 0, 0),
		skitterA = Angles(0, swing * 0.25, math.abs(swing) * 0.08),
		skitterB = Angles(0, swing * 0.25, -math.abs(swing) * 0.08),
		-- Pincers that open and close, and a tail that strikes.
		clawL = Angles(0, snap * 0.22 + (roar + rear) * 0.3 + (act.spread or 0) * 0.5, 0),
		clawR = Angles(0, -snap * 0.22 - (roar + rear) * 0.3 - (act.spread or 0) * 0.5, 0),
		sting = Angles(
			-strike * 0.35 - thrust * 0.3 + math.sin(t * 1.7) * 0.05 + lagPitch * 0.4,
			math.sin(t * 1.3) * 0.12 + lagYaw * 0.4,
			0
		),
		orbit = Angles(0, t * 1.3 % TURN, 0),
	}
end

---------------------------------------------------------------------------
-- Bending

-- Where the bones are, seen from the joint.
local function spots(chain: Chain, scale: number): { Vector3 }
	local list = table.create(BONES) :: { Vector3 }
	for i = 1, BONES do
		local along = chain.axis * chain.size * (CreatureModel.boneShare(i) - 0.5)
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
	for i = 1, BONES do
		local home = CFrame.new(at[i]) * turned
		local change = home:Inverse() * bend[i] * home
		for _, bones in chain.sculpt.bones or {} do
			bones[i].Transform = change
		end
	end
end

-- The trunk as a whole: up and down with the steps, up on the hind legs, forward to attack.
local function posture(chain: Chain, pose: Pose, scale: number): CFrame
	local size = chain.size * scale
	local middle = chain.place.Position * scale
	local t, moving, awake = pose.time, pose.moving, pose.awake
	local rear, thrust = pose.rear or 0, pose.thrust or 0
	local act = pose.act or NOTHING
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
			* around(middle - Vector3.new(0, size.Y / 2, 0), tilt * Angles(-bow * 0.2, 0, 0))
	end
	local hips = middle + Vector3.new(0, -size.Y * 0.2, size.Z * 0.35)
	local chest = middle + Vector3.new(0, -size.Y * 0.2, -size.Z * 0.35)
	return moved
		* around(chest, Angles(sit * 0.5, 0, 0))
		* around(hips, Angles(rear * 0.42 - thrust * 0.06 - bow * 0.3, 0, 0))
		* around(middle, tilt)
end

local function bendTrunk(chain: Chain, at: { Vector3 }, pose: Pose, body: CFrame): Bend
	local bend: Bend = table.create(BONES, body)
	local t, moving, roar = pose.time, pose.moving * pose.awake, pose.roar
	local rear, thrust = pose.rear or 0, pose.thrust or 0
	local act = pose.act or NOTHING
	local turn = (pose.turn or 0) + (act.turn or 0)
	local nod = (pose.nod or 0) + (act.nod or 0)
	local hump, sit = act.arch or 0, act.sit or 0
	local lagYaw, slither = pose.lagYaw or 0, pose.slither or 0
	local breath = math.sin(t * 1.8) * (if pose.floor then 0.02 else 0.012) * pose.awake
	local shiver = math.sin(t * 38) * 0.012 * math.max(roar, thrust)
	local swing = math.sin(pose.phase)
	local function shake(count: number): number
		return math.sin(t * 26 - count * 1.1) * 0.13 * (act.shake or 0)
	end
	if chain.axis.Y > 0 then
		-- Stands upright: shoulders turn against the hips.
		curl(bend, at, 1, BONES, function(count)
			return Angles(
				breath
					- 0.035 * moving
					+ roar * 0.05
					+ rear * 0.08
					- thrust * 0.11
					- hump * 0.1
					+ math.min(nod, 0) * 0.08
					- sit * 0.03,
				-swing * 0.06 * moving + turn * 0.09 + shiver + shake(count) - lagYaw * 0.05,
				swing * 0.03 * moving + math.sin(t * 0.9) * 0.012 + lagYaw * 0.06
			)
		end)
		return bend
	end
	-- On all fours: the back arches and stretches with every leap, and sways like a cat's.
	local leap = 0.03 + 0.1 * (pose.gallop or 0.55)
	local arch = math.cos(pose.phase) * leap * moving
	local middle = (BONES + 1) // 2
	curl(bend, at, middle, 1, function(count)
		return Angles(
			breath
				- arch
				+ roar * 0.08
				+ rear * 0.09
				- thrust * 0.07
				+ math.min(nod, 0) * 0.13
				- hump * 0.12
				- sit * 0.1,
			swing * 0.06 * moving * (1 - slither)
				+ math.sin(pose.phase + count * 1.1) * 0.2 * slither
				+ turn * 0.14
				+ shiver,
			swing * 0.035 * moving * (1 - slither) + shake(count)
		)
	end)
	curl(bend, at, middle, BONES, function(count)
		return Angles(
			breath + arch + thrust * 0.05 + hump * 0.16,
			math.sin(pose.phase + 1) * 0.07 * moving * (1 - slither)
				- math.sin(pose.phase - count * 1.1) * 0.24 * slither
				- turn * 0.07 * (if pose.floor then 0 else 1)
				+ lagYaw * 0.2
				+ math.sin(t * 1.1) * 0.015,
			-swing * 0.035 * moving * (1 - slither) - shake(count)
		)
	end)
	return bend
end

-- What the trunk does to a point on it.
local function follow(chain: Chain, bend: Bend, point: Vector3): CFrame
	local along = (chain.place:PointToObjectSpace(point) / chain.size):Dot(chain.axis) + 0.5
	local bone, share = CreatureModel.boneAt(along)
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
	local stride = (pose.stride or 0) * pose.moving
	if limb.motion == "hind" then
		stride *= 0.5
	end
	-- In a curve the ground goes past on an arc.
	local turned = way * (pose.twist or 0)
	local back = -way * stride * (pose.along or 1) / 2
	rest = Angles(0, turned, 0) * rest + Angles(0, turned / 2, 0) * Vector3.new(0, 0, back)
	local x, y, z = 0, 0, 0
	y += lift * math.min(stride * 0.32, length * 0.42)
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
		for count = 1, BONES - 1 do
			local share = 0.5 - count / BONES
			local under = -(chain.place.Position.Y + chain.size.Y * share) * size
			if math.abs(under - long / 2) < best then
				best = math.abs(under - long / 2)
				upper, result.joint = under, count
			end
		end
		upper = math.clamp(upper, long * 0.2, long * 0.8)
		local lower = long - upper
		-- The part of the leg that turns in the ankle moves the sole, so the rest makes up for it.
		local tip = (1 - math.min(result.joint + 2, BONES - 1) / BONES) * chain.size.Y * size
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

local function bendLimb(limb: Limb, chain: Chain, at: { Vector3 }, pose: Pose, leg: Step?): Bend
	local bend: Bend = table.create(BONES, STILL)
	local t, moving, awake = pose.time, pose.moving * pose.awake, pose.awake
	local motion = limb.motion
	local from, to = 1, BONES
	if chain.fromEnd then
		from, to = BONES, 1
	end
	if leg then
		curl(bend, at, BONES, 1, function(count)
			local turn = if count == leg.joint then -leg.knee else 0
			if count == math.min(leg.joint + 2, BONES - 1) then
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
		if pose.floats then
			paw += 0.22 + math.sin(t * 2.1 + phase) * 0.08
		elseif pose.floor then
			paw += (1 - awake) * 0.4
		end
		curl(bend, at, from, to, function(count)
			if count == 2 then
				return Angles(-lifted * knee - paw, 0, 0)
			elseif count == 4 then
				return Angles(lifted * knee * 0.45 + paw * 0.3, 0, 0)
			end
			return STILL
		end)
	elseif motion == "tail" then
		local lagYaw, lagPitch = pose.lagYaw or 0, pose.lagPitch or 0
		local act = pose.act or NOTHING
		local slither = pose.slither or 0
		curl(bend, at, from, to, function(count)
			local late = 0.6 + count * 0.2
			local wave = math.sin(t * 2.2 + pose.phase - count * 0.85) * (0.13 + 0.05 * moving)
			wave += lagYaw * 0.3 * late + math.sin(t * 9 - count * 0.7) * 0.12 * (act.wag or 0)
			wave -= math.sin(pose.phase - count * 1.1 - 2.2) * 0.2 * slither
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
			return Angles(0, side * late * 0.35, side * late * awake)
		end)
	end
	return bend
end

-- Legs that stick out to the side, all of one side in one piece.
local function crawl(limb: Limb, pose: Pose): CFrame
	local motion = limb.motion
	local side = if math.abs(limb.pivot.X) > 0.1
		then math.sign(limb.pivot.X)
		elseif motion == "skitterA" or motion == "crawlA" then -1
		else 1
	local second = (motion == "crawlB") ~= (side < 0)
	local way, lift = step(pose.phase + (if second then math.pi else 0), pose.duty or 0.5)
	local wide = (if motion:sub(1, 5) == "crawl" then 0.42 else 0.28) * pose.moving
	return Angles(0, side * way * wide, side * lift * 0.14 * pose.moving)
end

-- Puts all limbs and bones where they belong. `scale`: what Model:ScaleTo made of the creature.
function Gait.move(limbs: { Limb }, pose: Pose, scale: number?)
	local size = scale or 1
	local turns = angles(pose)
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
				spine = table.create(BONES, body) -- made of one piece
				limb.weld.C0 = body * place
			end
			break
		end
	end
	local floor = pose.floor
	for _, limb in limbs do
		local motion = limb.motion
		if motion == "trunk" then
			continue
		end
		local pivot = limb.pivot
		local place = CFrame.new(pivot.Position * size) * pivot.Rotation
		if trunk then
			local carried = follow(trunk, spine, pivot.Position)
			if LEGS[motion] and (limb.foot or not floor) then
				-- Legs stay under the body, only the front ones go up with it.
				local free = if pivot.Z < 0 then (pose.rear or 0) else 0
				local moved = carried * place
				place = CFrame.new(moved.Position) * place.Rotation:Lerp(moved.Rotation, free)
			else
				place = carried * place
			end
		end
		local foot = limb.foot
		local leg: Step? = nil
		if floor and foot and not pose.floats and pose.awake > 0.05 then
			local target = footAt(limb, foot, pose, floor, size)
			leg = reach(limb, foot, target, place, size)
			-- A stunned creature lets go of the ground.
			local hold = pose.awake
			place *= STILL:Lerp(leg.place, hold)
			leg.knee = leg.knee * hold + 0.4 * (1 - hold)
			leg.ankle *= hold
		else
			local angle = if floor and SIDEWAYS[motion] then crawl(limb, pose) else turns[motion]
			if angle then
				place *= angle
			end
		end
		limb.weld.C0 = place
		local chain = limb.chain
		if chain and limb.parts == 1 and chain.sculpt.bones then
			local at = spots(chain, size)
			applyBones(chain, at, bendLimb(limb, chain, at, pose, leg))
		end
	end
end

return Gait
