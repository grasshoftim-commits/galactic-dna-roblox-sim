--!strict
-- Lets the creatures in the enclosures roam. The server only says who lives there and how big the
-- floor is; where each one walks is decoration, so every client decides it on its own and no
-- network traffic is needed. CreatureVisuals draws the models that follow these hitboxes.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Contract = require(ReplicatedStorage:WaitForChild("Shared").Contract)

local TICK = 1 / 20
local RANGE = 260 -- nobody watches enclosures that are farther away than this
local TURN_RATE = 3
local TRIES = 5 -- of these goals the one farthest from all other creatures wins
local MAX_PAUSE = 4

type Resident = {
	goal: Vector2, -- on the floor of the enclosure
	pauseUntil: number,
	speed: number,
	heading: number,
}

local PenLife = {}

local residents: { [BasePart]: Resident } = {}

local function places(area: CFrame): { Vector2 }
	local list: { Vector2 } = {}
	for hitbox, resident in residents do
		if hitbox:GetAttribute(Contract.PEN_AREA) == area then
			table.insert(list, resident.goal)
		end
	end
	return list
end

local function pickGoal(area: CFrame, room: Vector2): Vector2
	local others = places(area)
	local best, bestGap = Vector2.zero, -1
	for _ = 1, TRIES do
		local spot = Vector2.new((math.random() - 0.5) * room.X, (math.random() - 0.5) * room.Y)
		local gap = math.huge
		for _, other in others do
			gap = math.min(gap, (other - spot).Magnitude)
		end
		if gap > bestGap then
			best, bestGap = spot, gap
		end
	end
	return best
end

local function roam(hitbox: BasePart, resident: Resident, time: number, dt: number)
	local area = hitbox:GetAttribute(Contract.PEN_AREA)
	local size = hitbox:GetAttribute(Contract.PEN_SIZE)
	if typeof(area) ~= "CFrame" or typeof(size) ~= "Vector2" then
		return
	end
	if time < resident.pauseUntil then
		return
	end
	-- Wings and tails stay inside the glass, too.
	local reach = math.max(hitbox.Size.X, hitbox.Size.Z) + 3
	local room = Vector2.new(math.max(size.X - reach, 1), math.max(size.Y - reach, 1))
	local at = area:PointToObjectSpace(hitbox.Position)
	local position = Vector2.new(at.X, at.Z)
	local way = resident.goal - position
	if way.Magnitude < 1.5 then
		resident.goal = pickGoal(area, room)
		resident.speed = 3.5 + math.random() * 4
		resident.pauseUntil = time + math.random() ^ 2 * MAX_PAUSE
		return
	end
	-- Creatures face -Z; they turn while they walk, which gives natural bows.
	local wanted = math.atan2(-way.X, -way.Y)
	local turn = (wanted - resident.heading + math.pi) % (math.pi * 2) - math.pi
	resident.heading += math.clamp(turn, -TURN_RATE * dt, TURN_RATE * dt)
	local pace = resident.speed * math.clamp(1.1 - math.abs(turn) / math.pi, 0.15, 1)
	local direction = Vector2.new(-math.sin(resident.heading), -math.cos(resident.heading))
	position += direction * math.min(pace * dt, way.Magnitude)
	local limit = room / 2
	hitbox.CFrame = area
		* CFrame.new(
			math.clamp(position.X, -limit.X, limit.X),
			hitbox.Size.Y / 2,
			math.clamp(position.Y, -limit.Y, limit.Y)
		)
		* CFrame.Angles(0, resident.heading, 0)
end

local function onAdded(instance: Instance)
	if instance:IsA("BasePart") and instance:GetAttribute("State") == "Pen" then
		local area = instance:GetAttribute(Contract.PEN_AREA)
		local start = if typeof(area) == "CFrame"
			then area:PointToObjectSpace(instance.Position)
			else Vector3.zero
		residents[instance] = {
			goal = Vector2.new(start.X, start.Z),
			pauseUntil = os.clock() + math.random(),
			speed = 4,
			heading = math.random() * math.pi * 2,
		}
	end
end

function PenLife.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_CREATURE):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_CREATURE):Connect(function(instance)
		residents[instance :: BasePart] = nil
	end)
	for _, instance in CollectionService:GetTagged(Contract.TAG_CREATURE) do
		onAdded(instance)
	end

	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		local camera = Workspace.CurrentCamera
		if elapsed < TICK or not camera then
			return
		end
		local step = math.min(elapsed, 0.2)
		elapsed = 0
		local eye = camera.CFrame.Position
		local time = os.clock()
		for hitbox, resident in residents do
			if (hitbox.Position - eye).Magnitude < RANGE then
				roam(hitbox, resident, time, step)
			end
		end
	end)
end

return PenLife
