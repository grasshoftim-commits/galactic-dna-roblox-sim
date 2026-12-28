--!strict
-- A trip to the planet: flying, shooting, carrying stolen DNA, securing or losing it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Computer = require(script.Parent.Computer)
local Research = require(ReplicatedStorage.Shared.Research)
local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local DnaModel = require(ReplicatedStorage.Shared.DnaModel)
local GunModel = require(ReplicatedStorage.Shared.GunModel)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Index = require(script.Parent.Index)
local Net = require(ReplicatedStorage.Shared.Net)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Training = require(script.Parent.Training)
local Wildlife = require(script.Parent.Wildlife)
local World = require(script.Parent.World)

local PAD_EXIT = CFrame.new(0, 4, -9) -- where the player stands next to the rocket

local BOARD_RANGE = 18 -- prompt distance plus some tolerance for latency
local FALL_HEIGHT = -60
local DNA_NAME = "CarriedDna"

local Expedition = {}

local lastShot: { [Player]: number } = {}
-- Remembered separately: Plots may already have freed the lab when a player leaves.
local awayLab: { [Player]: World.Lab } = {}
-- Flights to a planet, which the traveller may shorten.
local trips: { [Player]: { arrival: number } } = {}

local function aliveCharacter(player: Player): (Model?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return character, root
	end
	return nil, nil
end

local function removeGun(player: Player)
	local backpack = player:FindFirstChildOfClass("Backpack")
	local stored = backpack and backpack:FindFirstChild(Contract.TOOL_NAME)
	if stored then
		stored:Destroy()
	end
	local character = player.Character
	local held = character and character:FindFirstChild(Contract.TOOL_NAME)
	if held then
		held:Destroy()
	end
end

local function giveGun(player: Player, character: Model, gunId: string)
	removeGun(player)
	local tool = Instance.new("Tool")
	tool.Name = Contract.TOOL_NAME
	tool.ToolTip = "Betäubungsgewehr"
	tool.CanBeDropped = false
	for _, piece in GunModel.build(Guns.get(gunId)):GetChildren() do
		piece.Parent = tool
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	tool.Parent = player:FindFirstChildOfClass("Backpack")
	if humanoid then
		humanoid:EquipTool(tool)
	end
end

-- The gun is in the right hand, the stolen DNA in the left one, upright beside the body.
local function showDna(character: Model, creatureId: string, ufo: boolean)
	local hand = character:FindFirstChild("LeftHand") or character:FindFirstChild("Left Arm")
	if not hand or not hand:IsA("BasePart") then
		return
	end
	local model = DnaModel.build(Creatures.get(creatureId), ufo)
	local grip = model.PrimaryPart :: BasePart
	local below = if hand.Name == "Left Arm" then -hand.Size.Y / 2 else 0
	local hold = CFrame.new(-0.35, below, -0.55)
	model:PivotTo(hand.CFrame * hold)
	local weld = Instance.new("Weld")
	weld.Part0 = hand
	weld.Part1 = grip
	weld.C0 = hold
	weld.Parent = grip
	model.Parent = character
end

-- `planetId` is where the player is now, nil at home.
local function showRockets(lab: World.Lab, planetId: string?)
	-- Reparenting also discards whatever clients did to the rocket during the flight.
	lab.labRocket.Parent = nil
	for _, rocket in lab.planetRockets do
		rocket.Parent = nil
	end
	local rocket = if planetId then lab.planetRockets[planetId] else lab.labRocket
	rocket.Parent = lab.spawn.Parent
end

local function dropDna(player: Player, profile: PlayerState.Profile)
	profile.carrying = nil
	profile.carryingUfo = nil
	local shown = player.Character and player.Character:FindFirstChild(DNA_NAME)
	if shown then
		shown:Destroy()
	end
	Wildlife.endTheft(player)
end

-- Puts the player back home without a flight: caught, fallen, or respawned after a death.
local function sendHome(player: Player, place: CFrame?)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	if not profile or not lab then
		return
	end
	Computer.leave(player)
	Training.stop(player)
	dropDna(player, profile)
	profile.location = "Lab"
	profile.planet = nil
	removeGun(player)
	Training.applySpeed(player)
	showRockets(lab, nil)
	local character, root = aliveCharacter(player)
	if character and root then
		root.Anchored = false
		root.AssemblyLinearVelocity = Vector3.zero
		character:PivotTo(place or lab.spawn.CFrame + Vector3.new(0, 4, 0))
		task.spawn(function()
			pcall(function()
				player:RequestStreamAroundAsync(lab.spawn.Position)
			end)
		end)
	end
	PlayerState.push(player)
end

local function secure(player: Player, profile: PlayerState.Profile, creatureId: string)
	local ufo = profile.carryingUfo
	dropDna(player, profile)
	table.insert(profile.dna, { uid = PlayerState.newUid(), creatureId = creatureId, ufo = ufo })
	Index.discover(player, creatureId)
	Plots.refresh(player)
	PlayerState.push(player)
	PlayerState.notify(
		player,
		`{Creatures.get(creatureId).name}-DNA ist sicher in deiner Rakete!`,
		"Good"
	)
end

-- `target` is the planet to fly to, nil means home.
local function fly(player: Player, target: Planets.Planet?)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	local character, root = aliveCharacter(player)
	if not profile or not lab or not character or not root then
		return
	end
	if profile.location ~= (if target then "Lab" else "Planet") then
		return
	end
	if target and profile.rocketLevel < target.rocketLevel then
		PlayerState.notify(player, "Dafür musst du erst deine Rakete aufrüsten.", "Bad")
		return
	end
	local planetId = if target then target.id else profile.planet
	if not planetId or profile.atComputer then
		return
	end

	-- Never trust the prompt alone: exploiters can trigger it from anywhere.
	local pad = if target then lab.labPad else lab.planetPads[planetId]
	local offset = root.Position - pad.Position
	if Vector3.new(offset.X, 0, offset.Z).Magnitude > BOARD_RANGE then
		return
	end

	Training.stop(player)

	-- At the rocket the DNA is safe, even if the zone check has not run yet.
	if profile.carrying then
		secure(player, profile, profile.carrying)
	end

	local rocket = if target then lab.labRocket else lab.planetRockets[planetId]
	local destination = if target then lab.planetPads[planetId] else lab.labPad
	local seconds = Config.FLIGHT_SECONDS
	if target then
		seconds += target.tripSeconds
	end
	profile.location = "Flying"
	profile.planet = planetId
	removeGun(player)
	awayLab[player] = lab
	character:PivotTo(CFrame.new(rocket:GetPivot().Position))
	root.Anchored = true
	PlayerState.push(player)
	Net.event("Flight")
		:FireAllClients(player.UserId, rocket, seconds, if target then planetId else nil)

	task.spawn(function()
		pcall(function()
			player:RequestStreamAroundAsync(destination.Position, seconds)
		end)
	end)

	local trip = { arrival = os.clock() + seconds }
	trips[player] = if target then trip else nil
	while
		os.clock() < trip.arrival
		and profile.location == "Flying"
		and player.Character == character
	do
		task.wait()
	end
	if trips[player] == trip then
		trips[player] = nil
	end

	-- Died or left mid-flight: sendHome already cleaned up.
	if profile.location ~= "Flying" or player.Character ~= character or not character.Parent then
		return
	end
	showRockets(lab, if target then planetId else nil)
	profile.location = if target then "Planet" else "Lab"
	profile.planet = if target then planetId else nil
	Training.applySpeed(player)
	character:PivotTo(destination * PAD_EXIT)
	root.Anchored = false
	if target then
		giveGun(player, character, profile.gun)
	end
	PlayerState.push(player)
end

local function onGrab(player: Player, creatureId: string, ufo: boolean): boolean
	local profile = PlayerState.get(player)
	if not profile or profile.location ~= "Planet" then
		return false
	end
	if profile.carrying then
		PlayerState.notify(player, "Du trägst schon DNA. Lauf erst in die sichere Zone!", "Bad")
		return false
	end
	if #profile.dna >= Research.capacity(profile.research) then
		PlayerState.notify(player, "Dein DNA-Regal ist voll. Mutiere zuerst im Labor.", "Bad")
		return false
	end
	profile.carrying = creatureId
	profile.carryingUfo = ufo or nil
	local character = player.Character
	if character then
		showDna(character, creatureId, ufo)
	end
	PlayerState.push(player)
	return true
end

local function onCaught(player: Player, creatureId: string)
	sendHome(player)
	PlayerState.notify(
		player,
		`{Creatures.get(creatureId).name} hat dich erwischt! Die DNA ist verloren.`,
		"Bad"
	)
end

local function onShoot(player: Player, target: unknown)
	if typeof(target) ~= "Vector3" or target ~= target then
		return
	end
	local profile = PlayerState.get(player)
	local character, root = aliveCharacter(player)
	if not profile or profile.location ~= "Planet" or not character or not root then
		return
	end
	if not character:FindFirstChild(Contract.TOOL_NAME) then
		return
	end
	local gun = Guns.get(profile.gun)
	local time = os.clock()
	-- Slightly lenient so latency jitter never eats a legitimate shot.
	if time - (lastShot[player] or 0) < Config.GUN_COOLDOWN * 0.9 then
		return
	end

	local from = root.Position + Vector3.new(0, 1.5, 0)
	local offset = target - from
	local length = offset.Magnitude
	if length < 0.1 or length > 1e6 then
		return
	end
	lastShot[player] = time
	local direction = offset / length

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local characters: { Instance } = {}
	for _, other in Players:GetPlayers() do
		if other.Character then
			table.insert(characters, other.Character)
		end
	end
	params.FilterDescendantsInstances = characters

	local wild, distance = Wildlife.hitTest(from, direction, gun.range)
	local wall = Workspace:Raycast(from, direction * distance, params)
	local hit = false
	local impact = from + direction * distance
	if
		wild
		and (not wall or wall.Distance > distance - math.max(wild.root.Size.X, wild.root.Size.Z))
	then
		local seconds = Balance.stunSeconds(wild.def.id, profile.gun)
		hit = Wildlife.stun(wild, player, seconds)
		impact = wild.root.Position
	elseif wall then
		impact = wall.Position
	end
	Net.event("Shot"):FireAllClients(from, impact, hit, profile.gun, player.UserId)
end

function Expedition.start()
	Wildlife.setHandlers({ onGrab = onGrab, onCaught = onCaught })
	Net.handle("Shoot", 4, 5, onShoot)
	Net.handle("Launch", 2, 3, function(player, planetId)
		local planet = if typeof(planetId) == "string" then Planets.find(planetId) else nil
		if planet then
			fly(player, planet)
		end
	end)

	Net.handle("SkipFlight", 2, 3, function(player)
		local trip = trips[player]
		if trip then
			trip.arrival = math.min(trip.arrival, os.clock() + Config.LANDING_SECONDS)
		end
	end)

	for _, lab in World.labs do
		lab.launchPrompt.Triggered:Connect(function(player)
			local profile = PlayerState.get(player)
			-- With a better rocket the client opens a menu instead and answers with "Launch".
			if profile and profile.rocketLevel == 1 and Plots.labOf(player) == lab then
				fly(player, Planets.LIST[1])
			end
		end)
		for _, prompt in lab.returnPrompts do
			prompt.Triggered:Connect(function(player)
				if Plots.labOf(player) == lab then
					fly(player, nil)
				end
			end)
		end
	end

	local function watch(player: Player)
		player.CharacterAdded:Connect(function()
			sendHome(player)
		end)
		player.CharacterRemoving:Connect(function()
			local profile = PlayerState.get(player)
			if profile then
				dropDna(player, profile)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in Players:GetPlayers() do
		watch(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastShot[player] = nil
		trips[player] = nil
		Wildlife.endTheft(player)
		local lab = awayLab[player]
		awayLab[player] = nil
		if lab then
			showRockets(lab, nil)
		end
	end)

	while true do
		task.wait(0.1)
		for player, profile in PlayerState.all() do
			local carrying = profile.carrying
			local planet = Planets.find(profile.planet)
			local _, root = aliveCharacter(player)
			if root and root.Position.Y < FALL_HEIGHT then
				local lab = Plots.labOf(player)
				sendHome(player, lab and lab.doorstep)
				PlayerState.notify(
					player,
					"Runtergefallen! Du stehst wieder vor deinem Labor.",
					"Info"
				)
			elseif
				carrying
				and root
				and planet
				and profile.location == "Planet"
				and Planets.outsideSafeZone(planet, root.Position) <= 0
			then
				-- The rocket takes the DNA by itself, and the creature gives up.
				secure(player, profile, carrying)
			end
		end
	end
end

return Expedition
