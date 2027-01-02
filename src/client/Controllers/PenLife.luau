--!strict
-- Lets the creatures in the enclosures live: they stroll in curves, rest, keep out of each other's
-- way, walk side by side for a while and chase each other for fun. The server only says who lives
-- there and how big the floor is; where each one walks is decoration, so every client decides it on
-- its own and no network traffic is needed. CreatureVisuals draws the models that follow these
-- hitboxes, and Motion fills the rests with little acts.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Contract = require(Shared.Contract)
local Steer = require(Shared.Util.Steer)

local TICK = 1 / 20
local RANGE = 260 -- nobody watches enclosures that are farther away than this
local TRIES = 5 -- of these goals the one farthest from all other creatures wins
local ARRIVED = 0.9
local MARGIN = 2.5 -- studs between two bodies; closer than that they give way
local WIDEST = 5 -- radius that others keep away from; small ones run between the legs of giants
local GIANT_BACK, GIANT_FRONT = 18, 18 -- studs from the last one to the back wall, from the first to the door
local GIANT_ASIDE = 7 -- two giants in a row stand this far beside the middle
local GIANT_SPEED = 6 -- studs per second when they make room for a new one
local FRIENDS = 0.3 -- chance to do something together instead of a walk alone
local PLAY_SPEED = 1.9

type Mode = "Rest" | "Stroll" | "Pair" | "Chase" | "Flee"

type Resident = {
	hitbox: BasePart,
	mode: Mode,
	untilTime: number,
	goal: Vector2, -- on the floor of the enclosure
	at: Vector2,
	partner: Resident?,
	side: number, -- on which it walks beside its partner
	steer: Steer.State,
	gait: Steer.Gait,
	fast: Steer.Gait,
	radius: number,
	giant: boolean, -- too large to turn around in there
	settled: boolean, -- a giant that has its place
	lazy: number,
	through: boolean,
	-- Of the enclosure:
	area: CFrame,
	limit: Vector2, -- how far the middle of its body may go
}

local PenLife = {}

local residents: { [BasePart]: Resident } = {}
local groups: { [Instance]: { Resident } } = {} -- by enclosure

local function groupOf(resident: Resident): { Resident }
	local parent = resident.hitbox.Parent
	return parent and groups[parent] or {}
end

local function clampTo(resident: Resident, spot: Vector2): Vector2
	local limit = resident.limit
	return Vector2.new(math.clamp(spot.X, -limit.X, limit.X), math.clamp(spot.Y, -limit.Y, limit.Y))
end

-- Floor and size may change while it lives there. Returns false without a floor.
local function measure(resident: Resident): boolean
	local hitbox = resident.hitbox
	local area = hitbox:GetAttribute(Contract.PEN_AREA)
	local floor = hitbox:GetAttribute(Contract.PEN_SIZE)
	if typeof(area) ~= "CFrame" or typeof(floor) ~= "Vector2" then
		return false
	end
	if area ~= resident.area then
		local start = area:PointToObjectSpace(hitbox.Position)
		resident.at = Vector2.new(start.X, start.Z)
		resident.goal = resident.at
		resident.area = area
	end
	-- Head and tail stay inside the glass in every direction it may look.
	local size = hitbox.Size
	local reach = math.max(size.X, size.Z) / 2 + 0.8
	resident.giant = reach * 2 > math.min(floor.X, floor.Y)
	resident.limit =
		Vector2.new(math.max(floor.X / 2 - reach, 0.5), math.max(floor.Y / 2 - reach, 0.5))
	return true
end

local function pickGoal(resident: Resident): Vector2
	local best, bestGap = resident.at, -1
	for _ = 1, TRIES do
		local spot = Vector2.new(
			(math.random() * 2 - 1) * resident.limit.X,
			(math.random() * 2 - 1) * resident.limit.Y
		)
		local gap = (spot - resident.at).Magnitude * 1.5
		for _, other in groupOf(resident) do
			if other ~= resident then
				gap =
					math.min(gap, (other.goal - spot).Magnitude, (other.at - spot).Magnitude * 1.5)
			end
		end
		if gap > bestGap then
			best, bestGap = spot, gap
		end
	end
	return best
end

local function rest(resident: Resident, time: number)
	resident.mode = "Rest"
	resident.partner = nil
	resident.untilTime = time + 1.5 + math.random() ^ 1.5 * (4 + 5 * resident.lazy)
end

-- Somebody of a similar size that is close and has nothing better to do.
local function findFriend(resident: Resident): Resident?
	local best: Resident?, bestGap = nil, 40
	for _, other in groupOf(resident) do
		local ratio = other.radius / resident.radius
		local free = other ~= resident and not other.partner and not other.giant
		if free and ratio > 0.45 and ratio < 2.2 then
			local gap = (other.at - resident.at).Magnitude
			if gap < bestGap then
				best, bestGap = other, gap
			end
		end
	end
	return best
end

local function decide(resident: Resident, time: number)
	local friend = if math.random() < FRIENDS then findFriend(resident) else nil
	-- Giants have no room to run.
	local roomy = resident.limit.X > 6 and resident.limit.Y > 6
	if friend and roomy then
		friend.partner, resident.partner = resident, friend
		if math.random() < 0.55 - resident.lazy * 0.3 then
			resident.mode, friend.mode = "Chase", "Flee"
			resident.untilTime = time + 3.5 + math.random() * 4
			friend.untilTime = resident.untilTime
			friend.goal, friend.through = pickGoal(friend), true
		else
			-- One leads the way, the other one walks beside it.
			resident.mode, friend.mode = "Pair", "Stroll"
			resident.untilTime = time + 6 + math.random() * 6
			resident.side = if math.random() < 0.5 then -1 else 1
			friend.goal, friend.through = pickGoal(friend), false
		end
		return
	end
	resident.mode = "Stroll"
	resident.goal = pickGoal(resident)
	resident.through = math.random() < 0.3
end

-- Way that keeps clear of all others.
local function avoid(resident: Resident, way: Vector2): Vector2
	local far = way.Magnitude
	if far < 0.01 then
		return way
	end
	local ahead = Steer.forward(resident.steer)
	local dodge = Vector2.zero
	for _, other in groupOf(resident) do
		if other == resident or (other == resident.partner and resident.mode == "Chase") then
			continue
		end
		local apart = resident.at - other.at
		local distance = math.max(apart.Magnitude, 0.01)
		local gap = distance - resident.radius - other.radius
		-- Those ahead matter earlier than those behind.
		local reach = MARGIN + math.max(-ahead:Dot(apart / distance), 0) * 4
		if gap < reach then
			local away = apart / distance
			-- Past it on the shorter side, not straight back.
			local past = Vector2.new(-away.Y, away.X)
			if past:Dot(way) < 0 then
				past = -past
			end
			dodge += (away * 0.6 + past) * (1 - math.max(gap, 0) / reach)
		end
	end
	return (way / far + dodge * 1.4) * far
end

-- Giants stand behind each other like on a photo of a school class, the tallest at the back, and
-- look over the glass to the door.
local function pose(resident: Resident, dt: number)
	local ahead, count = 0, 0
	local own = resident.hitbox
	for _, other in groupOf(resident) do
		if other.giant then
			count += 1
			local height, mine = other.hitbox.Size.Y, own.Size.Y
			if height < mine or (height == mine and other.hitbox.Name < own.Name) then
				ahead += 1
			end
		end
	end
	local floor = own:GetAttribute(Contract.PEN_SIZE) :: Vector2
	local share = if count > 1 then ahead / (count - 1) else 0.5
	local depth = GIANT_FRONT + share * (floor.Y - GIANT_FRONT - GIANT_BACK) - floor.Y / 2
	local aside = if count > 1 then (ahead % 2 * 2 - 1) * GIANT_ASIDE else 0
	local way = Vector2.new(aside, depth) - resident.at
	local far = way.Magnitude
	if resident.settled and far < 0.01 then
		return
	end
	local step = if resident.settled then math.min(far, GIANT_SPEED * dt) else far
	if far > 0 then
		resident.at += way / far * step
	end
	resident.settled = true
	resident.steer.heading, resident.steer.spin, resident.steer.pace = 0, 0, 0
	own.CFrame = resident.area * CFrame.new(resident.at.X, own.Size.Y / 2, resident.at.Y)
end

local function live(resident: Resident, time: number, dt: number)
	if not measure(resident) then
		return
	end
	if resident.giant then
		pose(resident, dt)
		return
	end
	local mode, partner = resident.mode, resident.partner
	if partner and partner.partner ~= resident then
		partner, resident.partner = nil, nil
	end
	local steer, gait = resident.steer, resident.gait
	local way = resident.goal - resident.at
	local through = resident.through
	local close = ARRIVED + (if through then gait.cruise * 0.4 else 0)
	local walks = true

	if mode == "Rest" then
		walks = false
		if time >= resident.untilTime then
			decide(resident, time)
		end
	elseif
		(mode == "Pair" or mode == "Chase" or mode == "Flee")
		and (not partner or time >= resident.untilTime)
	then
		if partner then
			partner.partner = nil
		end
		rest(resident, time)
		walks = false
	elseif mode == "Pair" and partner then
		local ahead = Steer.forward(partner.steer)
		local beside = Vector2.new(-ahead.Y, ahead.X)
			* resident.side
			* (resident.radius + partner.radius + 0.8)
		way = clampTo(resident, partner.at + beside + ahead * partner.steer.pace * 0.5)
			- resident.at
		gait = if way.Magnitude > 5 then resident.fast else gait
		through = false
		walks = way.Magnitude > ARRIVED
	elseif mode == "Chase" and partner then
		gait = resident.fast
		way = clampTo(resident, partner.at) - resident.at
		through = true
		if way.Magnitude < resident.radius + partner.radius + 0.6 then
			-- Caught: now the other way round.
			resident.mode, partner.mode = "Flee", "Chase"
			resident.goal, resident.through = pickGoal(resident), true
		end
	elseif way.Magnitude < close then
		if mode == "Flee" then
			resident.goal = pickGoal(resident)
		elseif through then
			resident.goal, resident.through = pickGoal(resident), math.random() < 0.3
		else
			if partner then
				partner.partner = nil
			end
			rest(resident, time)
			walks = false
		end
	elseif mode == "Flee" then
		gait = resident.fast
	end

	local move = if walks
		then Steer.towards(steer, avoid(resident, way), gait, dt, through)
		else Steer.halt(steer, gait, dt)
	local at = resident.at + move
	-- Bodies never overlap: the lighter one is pushed aside.
	for _, other in groupOf(resident) do
		if other ~= resident then
			local apart = at - other.at
			local overlap = resident.radius + other.radius - apart.Magnitude
			if overlap > 0 and apart.Magnitude > 0.01 then
				local share = other.radius ^ 2 / (other.radius ^ 2 + resident.radius ^ 2)
				at += apart.Unit * math.min(overlap * share, 3 * dt)
			end
		end
	end
	at = clampTo(resident, at)
	if at == resident.at and math.abs(steer.spin) < 0.002 then
		return
	end
	resident.at = at
	local hitbox = resident.hitbox
	hitbox.CFrame = resident.area
		* CFrame.new(at.X, hitbox.Size.Y / 2, at.Y)
		* CFrame.Angles(0, steer.heading, 0)
end

local function onAdded(instance: Instance)
	if instance:IsA("BasePart") and instance:GetAttribute("State") == "Pen" then
		local size = instance.Size
		local lively = math.random()
		local gait = Steer.gait(size, lively)
		residents[instance] = {
			hitbox = instance,
			mode = "Rest",
			untilTime = os.clock() + math.random() * 2,
			goal = Vector2.zero,
			at = Vector2.zero,
			steer = Steer.new(math.random() * math.pi * 2),
			gait = gait,
			fast = {
				cruise = gait.cruise * PLAY_SPEED,
				push = gait.push * 2.5,
				turn = gait.turn * 1.4,
			},
			side = 1,
			radius = math.min((size.X + size.Z) / 4, WIDEST),
			giant = false,
			settled = false,
			lazy = 1 - lively,
			through = false,
			area = CFrame.identity,
			limit = Vector2.zero,
		}
	end
end

function PenLife.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_CREATURE):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_CREATURE):Connect(function(instance)
		local resident = residents[instance :: BasePart]
		if resident then
			if resident.partner then
				resident.partner.partner = nil
			end
			residents[instance :: BasePart] = nil
		end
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
		table.clear(groups)
		for hitbox, resident in residents do
			local parent = hitbox.Parent
			if parent and (hitbox.Position - eye).Magnitude < RANGE then
				local group = groups[parent]
				if not group then
					group = {}
					groups[parent] = group
				end
				table.insert(group, resident)
			end
		end
		for _, group in groups do
			for _, resident in group do
				live(resident, time, step)
			end
		end
	end)
end

return PenLife
