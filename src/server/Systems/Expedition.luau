--!strict
-- A trip to the planet: flying, shooting, carrying stolen DNA, securing or losing it.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local GunModel = require(ReplicatedStorage.Shared.GunModel)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Training = require(script.Parent.Training)
local Wildlife = require(script.Parent.Wildlife)
local World = require(script.Parent.World)

local PAD_EXIT = CFrame.new(0, 4, -9) -- where the player stands next to the rocket

local BOARD_RANGE = 18 -- prompt distance plus some tolerance for latency
local FALL_HEIGHT = -40

local Expedition = {}

local lastShot: { [Player]: number } = {}
-- Remembered separately: Plots may already have freed the lab when a player leaves.
local awayLab: { [Player]: World.Lab } = {}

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

local function showRockets(lab: World.Lab, onPlanet: boolean)
	-- Reparenting also discards whatever clients did to the rocket during the flight.
	lab.labRocket.Parent = nil
	lab.planetRocket.Parent = nil
	local rocket = if onPlanet then lab.planetRocket else lab.labRocket
	rocket.Parent = lab.spawn.Parent
end

local function dropDna(player: Player, profile: PlayerState.Profile)
	profile.carrying = nil
	Wildlife.endTheft(player)
end

-- Puts the player back home without a flight: caught, or respawned after a death.
local function sendHome(player: Player)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	if not profile or not lab then
		return
	end
	Training.stop(player)
	dropDna(player, profile)
	profile.location = "Lab"
	removeGun(player)
	showRockets(lab, false)
	local character, root = aliveCharacter(player)
	if character and root then
		root.Anchored = false
		character:PivotTo(lab.spawn.CFrame + Vector3.new(0, 4, 0))
		task.spawn(function()
			pcall(function()
				player:RequestStreamAroundAsync(lab.spawn.Position)
			end)
		end)
	end
	PlayerState.push(player)
end

local function secure(player: Player, profile: PlayerState.Profile, creatureId: string)
	dropDna(player, profile)
	table.insert(profile.dna, { uid = PlayerState.newUid(), creatureId = creatureId })
	Plots.refresh(player)
	PlayerState.push(player)
	PlayerState.notify(player, `{Creatures.get(creatureId).name}-DNA ist gesichert!`, "Good")
end

local function fly(player: Player, toPlanet: boolean)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	local character, root = aliveCharacter(player)
	if not profile or not lab or not character or not root then
		return
	end
	if profile.location ~= (if toPlanet then "Lab" else "Planet") then
		return
	end

	-- Never trust the prompt alone: exploiters can trigger it from anywhere.
	local pad = if toPlanet then lab.labPad else lab.planetPad
	local offset = root.Position - pad.Position
	if Vector3.new(offset.X, 0, offset.Z).Magnitude > BOARD_RANGE then
		return
	end

	Training.stop(player)

	-- Reaching the rocket secures the DNA, even if the zone check has not run yet.
	if profile.carrying then
		secure(player, profile, profile.carrying)
	end

	local rocket = if toPlanet then lab.labRocket else lab.planetRocket
	local destination = if toPlanet then lab.planetPad else lab.labPad
	profile.location = "Flying"
	removeGun(player)
	awayLab[player] = lab
	character:PivotTo(CFrame.new(rocket:GetPivot().Position))
	root.Anchored = true
	PlayerState.push(player)
	Net.event("Flight"):FireAllClients(player.UserId, rocket, Config.FLIGHT_SECONDS)

	task.spawn(function()
		pcall(function()
			player:RequestStreamAroundAsync(destination.Position, Config.FLIGHT_SECONDS)
		end)
	end)

	task.wait(Config.FLIGHT_SECONDS)

	-- Died or left mid-flight: sendHome already cleaned up.
	if profile.location ~= "Flying" or player.Character ~= character or not character.Parent then
		return
	end
	showRockets(lab, toPlanet)
	profile.location = if toPlanet then "Planet" else "Lab"
	character:PivotTo(destination * PAD_EXIT)
	root.Anchored = false
	if toPlanet then
		giveGun(player, character, profile.gun)
	end
	PlayerState.push(player)
end

local function onGrab(player: Player, creatureId: string): boolean
	local profile = PlayerState.get(player)
	if not profile or profile.location ~= "Planet" then
		return false
	end
	if profile.carrying then
		PlayerState.notify(player, "Du trägst schon DNA. Bring sie erst zur Rakete!", "Bad")
		return false
	end
	if #profile.dna >= Config.DNA_CAPACITY then
		PlayerState.notify(player, "Dein DNA-Regal ist voll. Mutiere zuerst im Labor.", "Bad")
		return false
	end
	profile.carrying = creatureId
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
	if time - (lastShot[player] or 0) < gun.cooldown * 0.9 then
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
		wild and (not wall or wall.Distance > distance - math.max(wild.def.size.X, wild.def.size.Z))
	then
		local seconds = Balance.stunSeconds(wild.def.id, profile.gun)
		hit = Wildlife.stun(wild, player, seconds)
		impact = wild.root.Position
	elseif wall then
		impact = wall.Position
	end
	Net.event("Shot"):FireAllClients(from, impact, hit, profile.gun)
end

function Expedition.start()
	Wildlife.setHandlers({ onGrab = onGrab, onCaught = onCaught })
	Net.handle("Shoot", 2, 3, onShoot)

	for _, lab in World.labs do
		lab.launchPrompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				fly(player, true)
			end
		end)
		lab.returnPrompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				fly(player, false)
			end
		end)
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
		Wildlife.endTheft(player)
		local lab = awayLab[player]
		awayLab[player] = nil
		if lab then
			showRockets(lab, false)
		end
	end)

	while true do
		task.wait(0.1)
		for player, profile in PlayerState.all() do
			local carrying = profile.carrying
			local lab = Plots.labOf(player)
			local _, root = aliveCharacter(player)
			if root and root.Position.Y < FALL_HEIGHT then
				sendHome(player)
			elseif carrying and lab and root and profile.location == "Planet" then
				local offset = root.Position - lab.planetPad.Position
				if Vector3.new(offset.X, 0, offset.Z).Magnitude <= Config.SECURE_RANGE then
					secure(player, profile, carrying)
				end
			end
		end
	end
end

return Expedition
