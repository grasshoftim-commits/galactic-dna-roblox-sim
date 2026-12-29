--!strict
-- How the creatures move, in the game and in the fusion show. Legs, wings, tails and heads turn in
-- their joints, and wherever a creature is made of bricks the pieces bend as well: the back arches,
-- knees fold, a wave runs through the tail and the tips of the wings follow later.

local CreatureModel = require(script.Parent.CreatureModel)

local Gait = {}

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
}

type Limb = CreatureModel.Limb
type Chain = CreatureModel.Chain
type Bend = { CFrame } -- what happens to every bone, seen from the joint of the piece

local BONES = CreatureModel.BONES
local LEGS = { legA = true, legB = true, strideA = true, strideB = true, hind = true }
local SECOND = { legB = true, strideB = true } -- half a step later
local STILL = CFrame.identity

local Angles = CFrame.Angles

-- Turn of every kind of limb.
function Gait.angles(pose: Pose): { [string]: CFrame }
	local t, moving, awake, roar = pose.time, pose.moving, pose.awake, pose.roar
	local rear, thrust, turn = pose.rear or 0, pose.thrust or 0, pose.turn or 0
	local swing = math.sin(pose.phase) * moving * awake
	-- Mixed creatures may have wings without flying; they move them slowly.
	local flap = (if pose.floats then math.sin(pose.phase * 2.5) else math.sin(t * 3) * 0.4) * awake
	local spread = roar * 0.3 + rear * 0.35
	local snap = math.sin(t * 2.3) * awake
	local strike = math.max(0, math.sin(t * 1.1)) ^ 8 * awake
	local shiver = math.sin(t * 41) * 0.035 * math.max(roar, thrust)
	return {
		legA = Angles(swing * 0.62, 0, 0),
		legB = Angles(-swing * 0.62, 0, 0),
		crawlA = Angles(0, swing * 0.45, math.abs(swing) * 0.15),
		crawlB = Angles(0, -swing * 0.45, math.abs(swing) * 0.15),
		wingL = Angles(0, spread * 0.3, -flap * 0.5 - 0.05 - spread),
		wingR = Angles(0, -spread * 0.3, flap * 0.5 + 0.05 + spread),
		tail = Angles(
			math.sin(t * 1.7) * 0.08 - (roar + rear) * 0.1,
			math.sin(t * 2.2 + pose.phase) * 0.16 * awake,
			0
		),
		ear = Angles((0.12 + 0.45 * moving) * awake + math.sin(t * 3.1) * 0.05, 0, 0),
		head = Angles(
			math.sin(t * 1.4) * 0.05 * awake
				+ math.sin(pose.phase * 2 + 0.6) * 0.06 * moving
				+ roar * 0.15
				+ rear * 0.2
				- thrust * 0.16,
			(math.sin(t * 0.7) * 0.14 * awake) * (1 - math.abs(turn)) + turn * 0.4 + shiver,
			math.sin(t * 0.9) * 0.04 * awake + shiver
		),
		strideA = Angles(swing * 0.48, 0, 0),
		strideB = Angles(-swing * 0.48, 0, 0),
		hind = Angles(swing * 0.24, 0, 0),
		skitterA = Angles(0, swing * 0.25, math.abs(swing) * 0.08),
		skitterB = Angles(0, swing * 0.25, -math.abs(swing) * 0.08),
		-- Pincers that open and close, and a tail that strikes.
		clawL = Angles(0, snap * 0.22 + (roar + rear) * 0.3, 0),
		clawR = Angles(0, -snap * 0.22 - (roar + rear) * 0.3, 0),
		sting = Angles(
			-strike * 0.35 - thrust * 0.3 + math.sin(t * 1.7) * 0.05,
			math.sin(t * 1.3) * 0.12,
			0
		),
		orbit = Angles(0, t * 1.3 % (math.pi * 2), 0),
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
-- `step` gives the turn of the 1st, 2nd ... bone after `from`.
local function curl(
	bend: Bend,
	at: { Vector3 },
	from: number,
	to: number,
	step: (count: number) -> CFrame
)
	local way = if to > from then 1 else -1
	local count = 0
	for i = from + way, to, way do
		count += 1
		bend[i] = bend[i - way] * around((at[i] + at[i - way]) / 2, step(count))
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
	local high = math.cos(pose.phase * 2) * 0.03 * moving + math.sin(t * 1.8) * 0.008 * awake
	local tilt =
		Angles(math.sin(pose.phase * 2) * 0.03 * moving, 0, math.sin(pose.phase) * 0.045 * moving)
	local moved = CFrame.new(0, size.Y * high, -size.Z * 0.07 * thrust)
	if chain.axis.Y > 0 then
		return moved * around(middle - Vector3.new(0, size.Y / 2, 0), tilt)
	end
	local hips = middle + Vector3.new(0, -size.Y * 0.2, size.Z * 0.35)
	return moved * around(hips, Angles(rear * 0.42 - thrust * 0.06, 0, 0)) * around(middle, tilt)
end

local function bendTrunk(chain: Chain, at: { Vector3 }, pose: Pose, body: CFrame): Bend
	local bend: Bend = table.create(BONES, body)
	local t, moving, roar = pose.time, pose.moving * pose.awake, pose.roar
	local rear, thrust, turn = pose.rear or 0, pose.thrust or 0, pose.turn or 0
	local breath = math.sin(t * 1.8) * 0.012 * pose.awake
	local shiver = math.sin(t * 38) * 0.012 * math.max(roar, thrust)
	local swing = math.sin(pose.phase)
	if chain.axis.Y > 0 then
		-- Stands upright: shoulders turn against the hips.
		local step = Angles(
			breath - 0.035 * moving + roar * 0.05 + rear * 0.08 - thrust * 0.11,
			-swing * 0.06 * moving + turn * 0.09 + shiver,
			swing * 0.03 * moving + math.sin(t * 0.9) * 0.012
		)
		curl(bend, at, 1, BONES, function()
			return step
		end)
		return bend
	end
	-- On all fours: the back arches and stretches with every leap, and sways like a cat's.
	local arch = math.cos(pose.phase) * 0.085 * moving
	local middle = (BONES + 1) // 2
	local front = Angles(
		breath - arch + roar * 0.08 + rear * 0.09 - thrust * 0.07,
		swing * 0.06 * moving + turn * 0.14 + shiver,
		swing * 0.035 * moving
	)
	local back = Angles(
		breath + arch + thrust * 0.05,
		math.sin(pose.phase + 1) * 0.07 * moving - turn * 0.07 + math.sin(t * 1.1) * 0.015,
		-swing * 0.035 * moving
	)
	curl(bend, at, middle, 1, function()
		return front
	end)
	curl(bend, at, middle, BONES, function()
		return back
	end)
	return bend
end

-- What the trunk does to a point on it.
local function follow(chain: Chain, bend: Bend, point: Vector3): CFrame
	local along = (chain.place:PointToObjectSpace(point) / chain.size):Dot(chain.axis) + 0.5
	local bone, share = CreatureModel.boneAt(along)
	return bend[bone]:Lerp(bend[bone + 1], share)
end

local function bendLimb(limb: Limb, chain: Chain, at: { Vector3 }, pose: Pose): Bend
	local bend: Bend = table.create(BONES, STILL)
	local t, moving, awake = pose.time, pose.moving * pose.awake, pose.awake
	local motion = limb.motion
	local from, to = 1, BONES
	if chain.fromEnd then
		from, to = BONES, 1
	end
	if LEGS[motion] then
		-- The knee folds while the leg swings forward, the foot stretches afterwards.
		local phase = pose.phase + (if SECOND[motion] then math.pi else 0)
		local lifted = math.max(math.cos(phase), 0) * moving
		local knee = if motion == "hind" then 0.3 else 0.85
		local paw = if limb.pivot.Z < 0 then (pose.rear or 0) * 0.8 else 0
		if pose.floats then
			paw += 0.22 + math.sin(t * 2.1 + phase) * 0.08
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
		curl(bend, at, from, to, function(count)
			local wave = math.sin(t * 2.2 + pose.phase - count * 0.85) * (0.13 + 0.05 * moving)
			local lift = math.sin(t * 1.7 - count * 0.7) * 0.05
				- (pose.roar + (pose.rear or 0)) * 0.05
			return if chain.axis.Y > 0
				then Angles(lift, 0, wave * awake)
				else Angles(lift, wave * awake, 0)
		end)
	elseif motion == "wingL" or motion == "wingR" then
		-- The tips are late, so the wing bends against the air.
		local side = if motion == "wingL" then -1 else 1
		curl(bend, at, from, to, function(count)
			local late = if pose.floats
				then math.sin(pose.phase * 2.5 - count * 0.65) * 0.2
				else math.sin(t * 3 - count * 0.65) * 0.09
			return Angles(0, side * late * 0.35, side * late * awake)
		end)
	end
	return bend
end

-- Puts all limbs and bones where they belong. `scale`: what Model:ScaleTo made of the creature.
function Gait.move(limbs: { Limb }, pose: Pose, scale: number?)
	local size = scale or 1
	local angles = Gait.angles(pose)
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
	for _, limb in limbs do
		local motion = limb.motion
		if motion == "trunk" then
			continue
		end
		local pivot = limb.pivot
		local place = CFrame.new(pivot.Position * size) * pivot.Rotation
		if trunk then
			local carried = follow(trunk, spine, pivot.Position)
			if LEGS[motion] then
				-- Legs stay under the body, only the front ones go up with it.
				local free = if pivot.Z < 0 then (pose.rear or 0) else 0
				local moved = carried * place
				place = CFrame.new(moved.Position) * place.Rotation:Lerp(moved.Rotation, free)
			else
				place = carried * place
			end
		end
		local angle = angles[motion]
		limb.weld.C0 = if angle then place * angle else place
		local chain = limb.chain
		if chain and limb.parts == 1 and chain.sculpt.bones then
			local at = spots(chain, size)
			applyBones(chain, at, bendLimb(limb, chain, at, pose))
		end
	end
end

return Gait
