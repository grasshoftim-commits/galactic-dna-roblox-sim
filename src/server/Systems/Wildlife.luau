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
local Hybrids = require(ReplicatedStorage.Shared.Hybrids)
local Planets = require(ReplicatedStorage.Shared.Planets)
local Net = require(ReplicatedStorage.Shared.Net)
local Steer = require(ReplicatedStorage.Shared.Util.Steer)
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
	steer: Steer.State,
	gait: Steer.Gait,
	lazy: number, -- 0 to 1: how long it rests
	through: boolean, -- walks on at its goal without a rest
	stuck: number, -- seconds in front of something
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
local CHASE_TURN = 9 -- how eagerly it turns to the thief
local CHASE_SPIN, CHASE_SPIN_GIANT = 9, 5.5 -- radians per second at most, for small ones and giants
local CHASE_DRIFT = 0.45 -- share of its speed that carries it sideways while it still turns
local ARRIVED = 0.7
local STUCK_SECONDS = 0.8 -- in front of lava, then it goes somewhere else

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

-- Clients write under the name when it despawns; whoever is stunned or angry stays.
local function showTime(wild: Wild)
	local stays = wild.thief ~= nil or wild.state ~= "Wander"
	wild.root:SetAttribute(Contract.LEAVES_AT, if stays then nil else wild.leavesAt)
end

local function setState(wild: Wild, state: State)
	wild.state = state
	wild.root:SetAttribute("State", state)
	wild.root:SetAttribute("WakeAt", if state == "Stunned" then wild.wakeAt else nil)
	wild.prompt.Enabled = state == "Stunned" and wild.thief == nil
	showTime(wild)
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
				if other.planet ~= planet then
					continue
				end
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

-- The best of a planet are so rare that everybody hears about them, wherever they are; on the later
-- planets that is Eternal and the rarity which only they have.
local function isSensation(def: Types.CreatureDef): boolean
	local planet = Planets.find(def.planet)
	return planet ~= nil
		and def.spawnWeight > 0
		and def.tier >= math.min(planet.bestTier, Hybrids.COMMON_TIERS)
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
	local heading = rng:NextNumber(0, math.pi * 2)
	root.CFrame = CFrame.new(home) * CFrame.Angles(0, heading, 0)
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
		steer = Steer.new(heading),
		gait = Steer.gait(root.Size, rng:NextNumber()),
		lazy = rng:NextNumber(),
		through = false,
		stuck = 0,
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

local function place(wild: Wild, position: Vector3)
	local ground = onGround(wild.planet, position, wild.def)
	wild.root.CFrame = CFrame.new(ground) * CFrame.Angles(0, wild.steer.heading, 0)
end

-- Turns to the thief as fast as a body of this size can.
local function turnTo(wild: Wild, way: Vector3, dt: number)
	local steer = wild.steer
	local angle = Steer.angleTo(steer, Vector2.new(way.X, way.Z))
	local share = math.clamp((radiusOf(wild.def) - 4) / 24, 0, 1)
	local most = CHASE_SPIN + (CHASE_SPIN_GIANT - CHASE_SPIN) * share
	local spin = math.clamp(angle * CHASE_TURN, -most, most)
	steer.spin += (spin - steer.spin) * (1 - math.exp(-14 * dt))
	-- Never past the thief, however long the step is.
	local limit = math.abs(angle) / dt
	steer.spin = math.clamp(steer.spin, -limit, limit)
	steer.heading = (steer.heading + steer.spin * dt) % (math.pi * 2)
end

-- The hunt. Every step brings it nearer by exactly `distance`, like a straight way would; the swing
-- out of its last direction only carries it around the thief, so a curve never helps or harms anybody.
local function moveTowards(wild: Wild, target: Vector3, distance: number, dt: number)
	local position = wild.root.Position
	local delta = flat(target - position)
	local gap = delta.Magnitude
	if gap < 0.5 then
		return
	end
	turnTo(wild, delta, dt)
	local ahead = delta.Unit
	local left = gap - math.min(distance, gap)
	local wanted = position + ahead * (gap - left)
	-- Close to the thief there is no room for it any more.
	local radius = radiusOf(wild.def)
	local room = math.clamp((left - radius - 6) / (radius + 12), 0, 1)
	if room > 0 then
		local facing = Steer.forward(wild.steer)
		local forward = Vector3.new(facing.X, 0, facing.Y)
		local aside = forward - ahead * forward:Dot(ahead)
		local from = flat(wanted + aside * (distance * CHASE_DRIFT * room) - target)
		local around = target + from.Unit * left
		wanted = Vector3.new(around.X, position.Y, around.Z)
	end
	local inside = radius - Planets.outsideSafeZone(wild.planet, wanted)
	if inside > 0 then
		-- An angry creature paces along the edge of the zone.
		local out = flat(wanted - Planets.safeCentre(wild.planet))
		wanted += (if out.Magnitude > 0.1 then out.Unit else Vector3.zAxis) * inside
	end
	place(wild, wanted)
end

-- Next place to wander to, rather ahead than behind. Stays put if the way there would lead through
-- lava or a machine.
local function pickGoal(wild: Wild): Vector3
	local position = wild.root.Position
	local best, bestAngle = position, math.huge
	for _ = 1, 4 do
		local angle = rng:NextNumber(0, math.pi * 2)
		local reach = Config.WANDER_RADIUS + math.min(radiusOf(wild.def) * 0.5, 6)
		local distance = reach * math.sqrt(rng:NextNumber())
		local goal = wild.home
			+ Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		local way = goal - position
		local turn = math.abs(Steer.angleTo(wild.steer, Vector2.new(way.X, way.Z)))
		if flat(way).Magnitude > 3 and turn < bestAngle then
			local clear = true
			for i = 1, 6 do
				if not isClear(wild.planet, position:Lerp(goal, i / 6), wild.def) then
					clear = false
					break
				end
			end
			if clear then
				best, bestAngle = goal, turn
			end
		end
	end
	return best
end

-- Strolls around its home: rests, turns, walks in a curve and brakes again.
local function wander(wild: Wild, time: number, dt: number)
	local steer, gait = wild.steer, wild.gait
	local position = wild.root.Position
	local way = flat(wild.goal - position)
	local resting = time < wild.pauseUntil
	if
		not resting
		and way.Magnitude < (if wild.through then ARRIVED + gait.cruise * 0.4 else ARRIVED)
	then
		if not wild.through then
			wild.pauseUntil = time + rng:NextNumber(1.5, 4 + 4 * wild.lazy)
			resting = true
		end
		wild.goal = pickGoal(wild)
		wild.through = rng:NextNumber() < 0.35
		way = flat(wild.goal - position)
	end
	if resting and steer.pace == 0 and math.abs(steer.spin) < 0.01 then
		return -- nothing to send to the clients
	end
	local move = if resting or way.Magnitude < ARRIVED
		then Steer.halt(steer, gait, dt)
		else Steer.towards(steer, Vector2.new(way.X, way.Z), gait, dt, wild.through)
	local wanted = position + Vector3.new(move.X, 0, move.Y)
	if isClear(wild.planet, wanted, wild.def) or not isClear(wild.planet, position, wild.def) then
		wild.stuck = 0
	else
		-- Its curve would touch the lava: it turns on the spot first.
		wanted = position
		steer.pace = 0
		wild.stuck += dt
		if wild.stuck > STUCK_SECONDS then
			wild.stuck = 0
			wild.goal = pickGoal(wild)
		end
	end
	place(wild, wanted)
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
		moveTowards(wild, target.Position, wild.def.chaseSpeed * dt, dt)
		local radius = math.max(wild.root.Size.X, wild.root.Size.Z) / 2
		local gap = flat(target.Position - wild.root.Position).Magnitude
		local safe = Planets.outsideSafeZone(wild.planet, target.Position) <= 0
		if gap <= radius + Config.CATCH_RANGE and not safe and handlers then
			remove(wild)
			handlers.onCaught(thief, wild.def.id)
		end
	else
		wander(wild, time, dt)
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
	wild.steer.pace, wild.steer.spin = 0, 0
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
			showTime(wild)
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
