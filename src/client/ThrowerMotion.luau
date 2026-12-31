--!strict
-- Whoever throws something on a planet: monkeys, archers and Zeus. They turn to their target, wind
-- up, throw and go back to how they stood before. Monkeys scream and jump up and down meanwhile.
--
-- A thrower is a model with the tag Contract.TAG_THROWER. Its pivot is the middle it turns around,
-- the pivot of the model "Arm" in it is the shoulder. Parts called "Jaw" and "LeftArm" move around
-- their own pivots when it screams, one called "Coconut" is gone for a moment after a throw.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared.Contract)
local ShotSound = require(script.Parent.ShotSound)

local RANGE = 40 -- between the start of the throw and the shoulder of the thrower
local SWING_SECONDS = 0.15
local FOLLOW, HURRY = 0.65, 0.3 -- seconds until the arm is back; less if the next throw waits
local REST_AFTER = 2 -- seconds until it turns back
local STIFFNESS = 9 -- of the turn; it is over after about 0.8 seconds
local ARM_SPEED = 25 -- radians per second
local SCREAM_LEAD = 0.85 -- seconds before the throw
local SCREAM_RANGE, SCREAM_GAP = 150, 0.7
local EMPTY_SECONDS = 0.9

export type Style = {
	swing: number, -- of the arm, in radians
	turns: boolean, -- the whole body
	screams: boolean,
}
export type Throw = {
	thrower: Thrower,
	style: Style,
	hand: Vector3, -- where it starts, seen from the resting body
	yaw: number, -- from the resting body to the target
	throwAt: number, -- server time
	screamed: boolean,
}
type Thrower = {
	model: Instance,
	rest: CFrame,
	shoulder: CFrame, -- this and all following ones seen from `rest`
	jaw: CFrame?,
	left: CFrame?,
	parts: { BasePart },
	places: { CFrame },
	joints: { string },
	frames: { CFrame },
	coconut: BasePart?,
	throws: { Throw }, -- in the order in which they happen
	lastThrow: number,
	yaw: number,
	spin: number,
	arm: number,
	mood: number, -- 0 calm to 1 screaming
	body: CFrame,
}

local ThrowerMotion = {}

local active: { [Instance]: Thrower } = {}
local lastScream = 0

local function shoulderOf(model: Instance): CFrame?
	local known = active[model]
	if known then
		return known.rest * known.shoulder
	end
	local arm = model:FindFirstChild("Arm")
	return if arm and arm:IsA("PVInstance") then arm:GetPivot() else nil
end

local function wake(model: Instance, turns: boolean): Thrower?
	local known = active[model]
	if known then
		return known
	end
	local arm = model:FindFirstChild("Arm")
	if not arm or not arm:IsA("PVInstance") or not model:IsA("PVInstance") then
		return nil
	end
	local rest = model:GetPivot()
	local thrower: Thrower = {
		model = model,
		rest = rest,
		shoulder = rest:ToObjectSpace(arm:GetPivot()),
		jaw = nil,
		left = nil,
		parts = {},
		places = {},
		joints = {},
		frames = {},
		coconut = nil,
		throws = {},
		lastThrow = 0,
		yaw = 0,
		spin = 0,
		arm = 0,
		mood = 0,
		body = rest,
	}
	for _, part in (if turns then model else arm):GetDescendants() do
		if part:IsA("BasePart") then
			local joint = if part:IsDescendantOf(arm) then "Arm" else part.Name
			if joint == "Jaw" then
				thrower.jaw = rest:ToObjectSpace(part:GetPivot())
			elseif joint == "LeftArm" then
				thrower.left = rest:ToObjectSpace(part:GetPivot())
			end
			if part.Name == "Coconut" then
				thrower.coconut = part
			end
			table.insert(thrower.parts, part)
			table.insert(thrower.places, rest:ToObjectSpace(part.CFrame))
			table.insert(thrower.joints, joint)
			table.insert(thrower.frames, part.CFrame)
		end
	end
	active[model] = thrower
	return thrower
end

local function around(joint: CFrame, turn: CFrame): CFrame
	return joint * turn * joint:Inverse()
end

local function armTurn(thrower: Thrower): CFrame
	return around(thrower.shoulder, CFrame.Angles(-thrower.arm, 0, 0))
end

local function pose(thrower: Thrower, clock: number)
	local mood = thrower.mood
	local hop = math.abs(math.sin(clock * 13)) * 1.1 * mood
	local body = thrower.rest
		* CFrame.new(0, hop, 0)
		* CFrame.Angles(0, thrower.yaw, 0)
		* CFrame.Angles(0, 0, math.sin(clock * 13) * 0.1 * mood)
	thrower.body = body
	local arm = body * armTurn(thrower)
	local jaw, left = body, body
	if thrower.jaw then
		local open = mood * (0.55 + 0.2 * math.sin(clock * 31))
		jaw = body * around(thrower.jaw, CFrame.Angles(-open, 0, 0)) * CFrame.new(0, -open * 0.5, 0)
	end
	if thrower.left then
		-- From the branch up into the air, on the outer side.
		local raise = -mood * (2.2 + 0.45 * math.sin(clock * 17))
		left = body * around(thrower.left, CFrame.Angles(0, 0, raise))
	end
	for index, place in thrower.places do
		local joint = thrower.joints[index]
		local parent = if joint == "Arm"
			then arm
			elseif joint == "Jaw" then jaw
			elseif joint == "LeftArm" then left
			else body
		thrower.frames[index] = parent * place
	end
	Workspace:BulkMoveTo(thrower.parts, thrower.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function showCoconut(thrower: Thrower, visible: boolean)
	local coconut = thrower.coconut
	local transparency = if visible then 0 else 1
	if coconut and coconut.Transparency ~= transparency then
		coconut.Transparency = transparency
	end
end

-- Stands as it was built and is forgotten until its next throw.
local function calm(model: Instance)
	local thrower = active[model]
	if thrower then
		active[model] = nil
		thrower.yaw, thrower.arm, thrower.mood = 0, 0, 0
		showCoconut(thrower, true)
		pose(thrower, 0)
	end
end

-- Winds up before the throw, swings forward with it and comes back slowly.
local function swing(throw: Throw, untilThrow: number): number
	local wide = throw.style.swing
	if untilThrow > 0 then
		return -wide * 0.5 * (1 - math.clamp(untilThrow / 0.6, 0, 1))
	end
	local after = -untilThrow
	return if after < SWING_SECONDS
		then wide * (after / SWING_SECONDS * 1.5 - 0.5)
		else wide * math.max(0, 1 - (after - SWING_SECONDS) / 0.5)
end

local function scream(thrower: Thrower)
	local camera = Workspace.CurrentCamera
	local head = thrower.rest.Position + Vector3.new(0, 4, 0)
	local distance = if camera then (camera.CFrame.Position - head).Magnitude else SCREAM_RANGE
	if distance < SCREAM_RANGE and os.clock() - lastScream > SCREAM_GAP then
		lastScream = os.clock()
		ShotSound.boom(head, "screech", 1 - 0.8 * distance / SCREAM_RANGE)
	end
end

local function update(thrower: Thrower, time: number, dt: number)
	local throws = thrower.throws
	while throws[1] and time > throws[1].throwAt + (if throws[2] then HURRY else FOLLOW) do
		table.remove(throws, 1)
	end
	local throw: Throw? = throws[1]
	local goal, arm, mood = thrower.yaw, 0, 0
	if throw then
		local untilThrow = throw.throwAt - time
		arm = swing(throw, untilThrow)
		if throw.style.turns then
			goal = throw.yaw
		end
		if untilThrow <= 0 then
			thrower.lastThrow = throw.throwAt
		end
		if throw.style.screams and untilThrow < SCREAM_LEAD then
			mood = 1
			if not throw.screamed then
				throw.screamed = true
				scream(thrower)
			end
		end
	elseif time - thrower.lastThrow > REST_AFTER then
		goal = 0
	end

	-- A spring that does not swing over its goal, along the shorter way.
	local step = math.min(dt, 0.05)
	local gap = (goal - thrower.yaw + math.pi) % (math.pi * 2) - math.pi
	thrower.spin += (STIFFNESS * STIFFNESS * gap - 2 * STIFFNESS * thrower.spin) * step
	thrower.yaw += thrower.spin * step
	thrower.arm += math.clamp(arm - thrower.arm, -ARM_SPEED * dt, ARM_SPEED * dt)
	thrower.mood += (mood - thrower.mood) * (1 - math.exp(-10 * dt))

	local resting = goal == 0 and math.abs(gap) < 0.01 and math.abs(thrower.spin) < 0.05
	if not throw and resting and thrower.mood < 0.01 then
		calm(thrower.model)
		return
	end
	showCoconut(thrower, time - thrower.lastThrow > EMPTY_SECONDS)
	pose(thrower, os.clock())
end

-- Lets whoever stands at `from` throw something onto `spot`; nil if nobody is there.
function ThrowerMotion.aim(from: Vector3, spot: Vector3, throwAt: number, style: Style): Throw?
	local best: Instance?, nearest = nil, RANGE
	for _, model in CollectionService:GetTagged(Contract.TAG_THROWER) do
		local shoulder = shoulderOf(model)
		local gap = if shoulder then (shoulder.Position - from).Magnitude else RANGE
		if gap < nearest then
			best, nearest = model, gap
		end
	end
	local thrower = if best then wake(best, style.turns) else nil
	if not thrower then
		return nil
	end
	local way = thrower.rest:PointToObjectSpace(spot)
	local throw: Throw = {
		thrower = thrower,
		style = style,
		hand = thrower.rest:PointToObjectSpace(from),
		yaw = math.atan2(-way.X, -way.Z),
		throwAt = throwAt,
		screamed = false,
	}
	table.insert(thrower.throws, throw)
	return throw
end

-- Where the hand is right now.
function ThrowerMotion.handOf(throw: Throw): Vector3
	return throw.thrower.body * armTurn(throw.thrower) * throw.hand
end

function ThrowerMotion.update(time: number, dt: number)
	for _, thrower in active do
		update(thrower, time, dt)
	end
end

-- Everybody back to rest, e.g. when the player leaves the planet.
function ThrowerMotion.reset()
	for model in active do
		calm(model)
	end
end

CollectionService:GetInstanceRemovedSignal(Contract.TAG_THROWER):Connect(calm)

return ThrowerMotion
