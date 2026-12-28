--!strict
-- Creatures on the planets: spawning, wandering, being stunned, chasing the DNA thief.
-- They are only invisible hitboxes here; every client draws and animates the model.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Planets = require(ReplicatedStorage.Shared.Planets)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Types = require(ReplicatedStorage.Shared.Types)
local UfoEvent = require(script.Parent.UfoEvent)
local World = require(script.Parent.World)

type Planet = Planets.Planet
type State = "Wander" | "Stunned" | "Chase"

export type Wild = {
	def: Types.CreatureDef,
	ufo: boolean, -- has the UFO trait
	planet: Planets.Planet,
	root: Part,
	prompt: ProximityPrompt,
	home: Vector3,
	goal: Vector3,
	pauseUntil: number,
	state: State,
	wakeAt: number,
	shooter: Player?,
	priorityUntil: number,
	leavesAt: number, -- server time when somebody else takes its place
	thief: Player?,
}

type Handlers = {
	-- Returns true if the player may carry the DNA now.
	onGrab: (player: Player, creatureId: string, ufo: boolean) -> boolean,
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

local function radiusOf(def: Types.CreatureDef): number
	return math.max(def.size.X, def.size.Z) * def.scale / 2
end

-- Creatures live beside lava and machines; only when chasing a thief do they cross them.
local function isClear(planet: Planet, position: Vector3, def: Types.CreatureDef): boolean
	local radius = radiusOf(def)
	return Planets.outsideSafeZone(planet, position) > radius
		and not planet.isBlocked(position - planet.origin, math.min(radius, 12))
end

-- Puts a position on the ground: up hills and over bridges.
local function onGround(planet: Planet, position: Vector3, def: Types.CreatureDef): Vector3
	local origin = planet.origin
	local height = origin.Y + planet.heightAt(position - origin) + def.size.Y * def.scale / 2
	return Vector3.new(position.X, height, position.Z)
end

-- How near a player must be to take the DNA: large creatures are touched from farther away.
local function pickupRange(def: Types.CreatureDef): number
	return Config.PICKUP_RANGE + def.size.Magnitude * def.scale * 0.4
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
	local reach = pickupRange(wild.def) + 4 -- tolerance for latency
	if not root or (root.Position - wild.root.Position).Magnitude > reach then
		return
	end
	if handlers.onGrab(player, wild.def.id, wild.ufo) then
		wild.thief = player
		wild.root:SetAttribute(Contract.THIEF, player.UserId)
		wild.prompt.Enabled = false
	end
end

local function pickDef(planet: Planet): Types.CreatureDef
	local natives: { Types.CreatureDef } = {}
	local total = 0
	for _, def in Creatures.LIST do
		if def.planet == planet.id and def.spawnWeight > 0 then
			table.insert(natives, def)
			total += def.spawnWeight
		end
	end
	local roll = rng:NextNumber() * total
	for _, def in natives do
		roll -= def.spawnWeight
		if roll <= 0 then
			return def
		end
	end
	return natives[1]
end

-- Creatures live all over the plateau, rarer ones farther from the rockets. Of many random spots
-- the one farthest from all other creatures wins, so they never bunch up.
local function pickHome(planet: Planet, def: Types.CreatureDef): Vector3
	local landing = planet.origin + planet.landing
	local best = landing + Vector3.new(0, 0, -def.minDistance)
	local bestGap = -1
	for _ = 1, SPAWN_TRIES do
		local angle = rng:NextNumber(0, math.pi * 2)
		-- Even over the whole area.
		local radius = (planet.radius - World.RIM) * math.sqrt(rng:NextNumber())
		local spot = planet.origin
			+ Vector3.new(math.sin(angle) * radius, 0, math.cos(angle) * radius)
		local distance = flat(spot - landing).Magnitude
		local inRange = distance >= def.minDistance and distance <= def.maxDistance
		if inRange and isClear(planet, spot, def) then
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
	return onGround(planet, best, def)
end

-- The best of a planet are so rare that everybody hears about them.
local function isSensation(def: Types.CreatureDef): boolean
	local planet = Planets.find(def.planet)
	return planet ~= nil and def.spawnWeight > 0 and def.tier >= planet.bestTier
end

-- `quiet`: without the news for everybody, `wanted`: a certain creature for tests.
local function spawnOne(planet: Planet, quiet: boolean?, wanted: Types.CreatureDef?): Wild
	local def = wanted or pickDef(planet)
	local ufo = UfoEvent.isRunning() and rng:NextNumber() < Config.UFO_SPAWN_CHANCE
	local home = pickHome(planet, def)

	local root = Instance.new("Part")
	root.Name = "WildCreature"
	root.Anchored = true
	root.CanCollide = false
	root.CanQuery = false
	root.CanTouch = false
	root.Transparency = 1
	root.Size = def.size * def.scale
	root.CFrame = CFrame.new(home) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
	root:SetAttribute("CreatureId", def.id)
	root:SetAttribute("Ufo", ufo or nil)

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "DNA stehlen"
	prompt.ObjectText = def.name
	prompt.HoldDuration = 0.3
	prompt.MaxActivationDistance = pickupRange(def)
	prompt.RequiresLineOfSight = false
	prompt.Enabled = false
	prompt.Parent = root

	local wild: Wild = {
		def = def,
		ufo = ufo,
		planet = planet,
		root = root,
		prompt = prompt,
		home = home,
		goal = home,
		pauseUntil = 0,
		state = "Wander",
		wakeAt = 0,
		priorityUntil = 0,
		leavesAt = now() + Config.CREATURE_LIFETIME,
	}
	setState(wild, "Wander")
	prompt.Triggered:Connect(function(player)
		onGrabbed(wild, player)
	end)
	CollectionService:AddTag(root, Contract.TAG_CREATURE)
	root.Parent = World.creatureFolder
	table.insert(wilds, wild)
	if not quiet and isSensation(def) then
		Net.event("RareSpawn"):FireAllClients(def.id, ufo)
	end
	return wild
end

local function moveTowards(wild: Wild, target: Vector3, distance: number): boolean
	local position = wild.root.Position
	local delta = flat(target - position)
	if delta.Magnitude < 0.5 then
		return true
	end
	local step = delta.Unit * math.min(distance, delta.Magnitude)
	local wanted = position + step
	local inside = radiusOf(wild.def) - Planets.outsideSafeZone(wild.planet, wanted)
	if inside > 0 then
		-- An angry creature paces along the edge of the zone.
		local out = flat(wanted - Planets.safeCentre(wild.planet))
		wanted += (if out.Magnitude > 0.1 then out.Unit else Vector3.zAxis) * inside
	end
	local nextPosition = onGround(wild.planet, wanted, wild.def)
	wild.root.CFrame = CFrame.lookAt(nextPosition, nextPosition + delta)
	return false
end

-- Next place to wander to. Stays put if the way there would lead through lava or a machine.
local function pickGoal(wild: Wild): Vector3
	local angle = rng:NextNumber(0, math.pi * 2)
	local distance = rng:NextNumber(0, Config.WANDER_RADIUS)
	local goal = wild.home + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	for i = 1, 6 do
		if not isClear(wild.planet, wild.root.Position:Lerp(goal, i / 6), wild.def) then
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
		local radius = math.max(wild.root.Size.X, wild.root.Size.Z) / 2
		local gap = flat(target.Position - wild.root.Position).Magnitude
		local safe = Planets.outsideSafeZone(wild.planet, target.Position) <= 0
		if gap <= radius + Config.CATCH_RANGE and not safe and handlers then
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
			local radius = math.max(wild.root.Size.X, wild.root.Size.Y, wild.root.Size.Z) / 2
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

-- For the test panel: a random creature that is worth the news.
function Wildlife.spawnRare()
	local rare: { Types.CreatureDef } = {}
	for _, def in Creatures.LIST do
		if isSensation(def) then
			table.insert(rare, def)
		end
	end
	local def = rare[rng:NextInteger(1, #rare)]
	local planet = Planets.find(def.planet)
	if planet then
		spawnOne(planet, false, def)
	end
end

-- Planets without visitors stand still.
local function visitedPlanets(): { [string]: boolean }
	local visited: { [string]: boolean } = {}
	for _, profile in PlayerState.all() do
		if profile.planet then
			visited[profile.planet] = true
		end
	end
	return visited
end

-- How many creatures live on a planet: larger ones have more.
local function crowd(planet: Planet): number
	return math.round(planet.radius * Config.WILD_CREATURES_PER_STUD)
end

function Wildlife.start()
	for _, planet in Planets.LIST do
		for index = 1, crowd(planet) do
			-- The first ones leave one after the other, not all at once.
			local wild = spawnOne(planet, true)
			wild.leavesAt = now() + Config.CREATURE_LIFETIME * index / crowd(planet)
			if index % 10 == 0 then
				task.wait()
			end
		end
	end

	task.spawn(function()
		while true do
			task.wait(Config.RESPAWN_SECONDS)
			local time = now()
			for _, wild in table.clone(wilds) do
				local busy = wild.thief ~= nil or time < wild.wakeAt
				if time >= wild.leavesAt and not busy then
					remove(wild)
					spawnOne(wild.planet)
				end
			end
			for _, planet in Planets.LIST do
				local count = 0
				for _, wild in wilds do
					count += if wild.planet == planet then 1 else 0
				end
				if count < crowd(planet) then
					spawnOne(planet)
				end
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
		local visited = visitedPlanets()
		for _, wild in table.clone(wilds) do
			if wild.root.Parent and visited[wild.planet.id] then
				step(wild, elapsed)
			end
		end
	end)
end

return Wildlife
