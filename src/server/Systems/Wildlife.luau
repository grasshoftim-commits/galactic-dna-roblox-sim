--!strict
-- Creatures on the planet: spawning, wandering, being stunned, chasing the DNA thief.
-- They are only invisible hitboxes here; every client draws and animates the model.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local Types = require(ReplicatedStorage.Shared.Types)
local World = require(script.Parent.World)

type State = "Wander" | "Stunned" | "Chase"

export type Wild = {
	def: Types.CreatureDef,
	root: Part,
	prompt: ProximityPrompt,
	home: Vector3,
	goal: Vector3,
	pauseUntil: number,
	state: State,
	wakeAt: number,
	shooter: Player?,
	priorityUntil: number,
	thief: Player?,
}

type Handlers = {
	-- Returns true if the player may carry the DNA now.
	onGrab: (player: Player, creatureId: string) -> boolean,
	onCaught: (player: Player, creatureId: string) -> (),
}

local TICK = 1 / 15
local SPAWN_TRIES = 250

local Wildlife = {}

local rng = Random.new()
local wilds: { Wild } = {}
local handlers: Handlers? = nil

function Wildlife.setHandlers(value: Handlers)
	handlers = value
end

local function now(): number
	return Workspace:GetServerTimeNow()
end

local function rootOf(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not character or not humanoid or humanoid.Health <= 0 then
		return nil
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

local function flat(v: Vector3): Vector3
	return Vector3.new(v.X, 0, v.Z)
end

-- Creatures live beside the lava; only when chasing a thief do they wade through it.
local function isDry(position: Vector3, def: Types.CreatureDef): boolean
	return not PlanetMap.isLava(
		position - World.PLANET_ORIGIN,
		math.max(def.size.X, def.size.Z) / 2
	)
end

-- Puts a position on the ground: up hills and over bridges.
local function onGround(position: Vector3, def: Types.CreatureDef): Vector3
	local origin = World.PLANET_ORIGIN
	local height = origin.Y + PlanetMap.heightAt(position - origin) + def.size.Y / 2
	return Vector3.new(position.X, height, position.Z)
end

local function setState(wild: Wild, state: State)
	wild.state = state
	wild.root:SetAttribute("State", state)
	wild.root:SetAttribute("WakeAt", if state == "Stunned" then wild.wakeAt else nil)
	wild.prompt.Enabled = state == "Stunned" and wild.thief == nil
end

local function remove(wild: Wild)
	local index = table.find(wilds, wild)
	if index then
		table.remove(wilds, index)
		wild.root:Destroy()
	end
end

local function onGrabbed(wild: Wild, player: Player)
	if wild.state ~= "Stunned" or wild.thief or not handlers then
		return
	end
	if player ~= wild.shooter and now() < wild.priorityUntil then
		return
	end
	local root = rootOf(player)
	local reach = Config.PICKUP_RANGE + 4 -- tolerance for latency
	if not root or (root.Position - wild.root.Position).Magnitude > reach then
		return
	end
	if handlers.onGrab(player, wild.def.id) then
		wild.thief = player
		wild.prompt.Enabled = false
	end
end

local function pickDef(): Types.CreatureDef
	local total = 0
	for _, def in Creatures.LIST do
		total += def.spawnWeight
	end
	local roll = rng:NextNumber() * total
	for _, def in Creatures.LIST do
		if def.spawnWeight > 0 then
			roll -= def.spawnWeight
			if roll <= 0 then
				return def
			end
		end
	end
	return Creatures.LIST[1]
end

-- Creatures live all over the plateau, rarer ones farther from the rockets. Of many random spots
-- the one farthest from all other creatures wins, so they never bunch up.
local function pickHome(def: Types.CreatureDef): Vector3
	local best = World.LANDING + Vector3.new(0, 0, -def.minDistance)
	local bestGap = -1
	for _ = 1, SPAWN_TRIES do
		local angle = rng:NextNumber(0, math.pi * 2)
		local radius = World.WILD_RADIUS * math.sqrt(rng:NextNumber()) -- even over the whole area
		local spot = World.PLANET_ORIGIN
			+ Vector3.new(math.sin(angle) * radius, 0, math.cos(angle) * radius)
		local distance = flat(spot - World.LANDING).Magnitude
		local inRange = distance >= def.minDistance and distance <= def.maxDistance
		if inRange and isDry(spot, def) then
			local gap = Config.SPAWN_SPACING
			for _, other in wilds do
				gap = math.min(gap, flat(other.home - spot).Magnitude)
			end
			if gap > bestGap then
				best, bestGap = spot, gap
			end
			if gap >= Config.SPAWN_SPACING then
				break
			end
		end
	end
	return onGround(best, def)
end

local function spawnOne()
	local def = pickDef()
	local home = pickHome(def)

	local root = Instance.new("Part")
	root.Name = "WildCreature"
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = def.size
	root.CFrame = CFrame.new(home) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	root:SetAttribute("CreatureId", def.id)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "DNA stehlen"
	prompt.ObjectText = def.name
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = Config.PICKUP_RANGE
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = root

	local wild: Wild = {
		def = def,
		root = root,
		prompt = prompt,
		home = home,
		goal = home,
		pauseUntil = 0,
		state = "Wander",
		wakeAt = 0,
		priorityUntil = 0,
	}
	setState(wild, "Wander")
	prompt.Triggered:Connect(function(player)
		onGrabbed(wild, player)
	end)
	CollectionService:AddTag(root, Contract.TAG_CREATURE)
	root.Parent = World.creatureFolder
	table.insert(wilds, wild)
end

local function moveTowards(wild: Wild, target: Vector3, distance: number): boolean
	local position = wild.root.Position
	local delta = flat(target - position)
	if delta.Magnitude < 0.5 then
		return true
	end
	local step = delta.Unit * math.min(distance, delta.Magnitude)
	local nextPosition = onGround(position + step, wild.def)
	wild.root.CFrame = CFrame.lookAt(nextPosition, nextPosition + delta)
	return false
end

-- Next place to wander to. Stays put if the way there would lead through lava.
local function pickGoal(wild: Wild): Vector3
	local angle = rng:NextNumber(0, math.pi * 2)
	local distance = rng:NextNumber(0, Config.WANDER_RADIUS)
	local goal = wild.home + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	for i = 1, 6 do
		if not isDry(wild.root.Position:Lerp(goal, i / 6), wild.def) then
			return wild.root.Position
		end
	end
	return goal
end

local function step(wild: Wild, dt: number)
	local time = now()
	if wild.state == "Stunned" then
		if time >= wild.wakeAt then
			setState(wild, if wild.thief then "Chase" else "Wander")
		end
	elseif wild.state == "Chase" then
		local thief = wild.thief
		local target = thief and rootOf(thief)
		if not thief or not target then
			remove(wild)
			return
		end
		moveTowards(wild, target.Position, wild.def.chaseSpeed * dt)
		local radius = math.max(wild.def.size.X, wild.def.size.Z) / 2
		local gap = flat(target.Position - wild.root.Position).Magnitude
		if gap <= radius + Config.CATCH_RANGE and handlers then
			remove(wild)
			handlers.onCaught(thief, wild.def.id)
		end
	elseif time >= wild.pauseUntil then
		if moveTowards(wild, wild.goal, Config.WANDER_SPEED * dt) then
			wild.pauseUntil = time + rng:NextNumber(1, 4)
			wild.goal = pickGoal(wild)
		end
	end
end

-- The theft is over (secured, lost, or the player left): that creature disappears.
function Wildlife.endTheft(player: Player)
	for index = #wilds, 1, -1 do
		if wilds[index].thief == player then
			remove(wilds[index])
		end
	end
end

-- Finds the first creature along a shot. Generous radius because players aim on phones.
function Wildlife.hitTest(from: Vector3, direction: Vector3, range: number): (Wild?, number)
	local best: Wild? = nil
	local bestAlong = range
	for _, wild in wilds do
		local offset = wild.root.Position - from
		local along = offset:Dot(direction)
		if along > 0 and along < bestAlong then
			local radius = math.max(wild.def.size.X, wild.def.size.Y, wild.def.size.Z) / 2
			local miss = (offset - direction * along).Magnitude
			if miss <= radius + Config.GUN_AIM_ASSIST then
				best = wild
				bestAlong = along
			end
		end
	end
	return best, bestAlong
end

-- Returns false if the creature cannot be stunned right now.
function Wildlife.stun(wild: Wild, player: Player, seconds: number): boolean
	if wild.state ~= "Wander" then
		return false
	end
	local time = now()
	wild.shooter = player
	wild.priorityUntil = time + Config.PICKUP_PRIORITY_SECONDS
	wild.wakeAt = time + seconds
	setState(wild, "Stunned")
	return true
end

function Wildlife.start()
	for _ = 1, Config.MAX_WILD_CREATURES do
		spawnOne()
	end

	task.spawn(function()
		while true do
			task.wait(Config.RESPAWN_SECONDS)
			if #wilds < Config.MAX_WILD_CREATURES then
				spawnOne()
			end
		end
	end)

	local accumulated = 0
	RunService.Heartbeat:Connect(function(dt)
		accumulated += dt
		if accumulated < TICK then
			return
		end
		local elapsed = math.min(accumulated, 0.25)
		accumulated = 0
		for _, wild in table.clone(wilds) do
			if wild.root.Parent then
				step(wild, elapsed)
			end
		end
	end)
end

return Wildlife
