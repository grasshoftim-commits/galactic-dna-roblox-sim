--!strict
-- Gives each player a lab, spawns characters there and shows DNA jars and pen creatures.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local HeldPet = require(script.Parent.Parent.Build.HeldPet)
local Lab = require(script.Parent.Parent.Build.Lab)
local LabSkins = require(script.Parent.Parent.Build.LabSkins)
local Machine = require(script.Parent.Parent.Build.Machine)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local PlayerState = require(script.Parent.PlayerState)
local Pen = require(script.Parent.Parent.Build.Pen)
local Stock = require(ReplicatedStorage.Shared.Util.Stock)
local Treadmill = require(script.Parent.Parent.Build.Treadmill)
local World = require(script.Parent.World)

local RESPAWN_DELAY = 2
local JAR_NAME = "DnaJar"

local Plots = {}

local rng = Random.new()
local labByPlayer: { [Player]: World.Lab } = {}

function Plots.labOf(player: Player): World.Lab?
	return labByPlayer[player]
end

function Plots.showFirstLevels(lab: World.Lab)
	Treadmill.showLevel(lab.treadmill, 1)
	Lab.setLevel(lab, 1)
	Lab.setRocketLevel(lab, 1)
	Machine.setLevel(lab.machine, 1)
end

local function setOwner(lab: World.Lab, player: Player?)
	local userId = if player then player.UserId else 0
	lab.sign.Text = `Labor {lab.index}\n{if player then player.DisplayName else "frei"}`
	Plots.showFirstLevels(lab) -- a new owner starts from scratch
	LabSkins.show(lab, nil)
	lab.machine.core:SetAttribute("OwnerUserId", userId)
	lab.machine.core:SetAttribute("ActiveUntil", nil)
	for _, prompt in lab.prompts do
		prompt:SetAttribute("OwnerUserId", userId)
	end
end

local function setArea(hitbox: Instance, pen: Pen.Pen)
	hitbox:SetAttribute(Contract.PEN_AREA, pen.area)
	hitbox:SetAttribute(Contract.PEN_SIZE, pen.areaSize)
end

-- Rebuilds jars and pen creatures from the profile; call after either list changes.
function Plots.refresh(player: Player)
	local lab = labByPlayer[player]
	local profile = PlayerState.get(player)
	if not lab or not profile then
		return
	end

	-- The one in the hand is not in the enclosure; it may have been sold or given away meanwhile.
	local held = if profile.holding then Stock.find(profile, profile.holding) else nil
	if not held then
		profile.holding = nil
	end
	HeldPet.show(player, held, function()
		if held and profile.holding == held.uid and PlayerState.get(player) == profile then
			profile.holding = nil
			Plots.refresh(player)
			PlayerState.push(player)
		end
	end)

	-- Pen creatures are kept while they exist, otherwise every client would rebuild its models.
	local existing: { [string]: Instance } = {}
	for _, child in lab.props:GetChildren() do
		if child.Name == JAR_NAME then
			child:Destroy()
		else
			existing[child.Name] = child
		end
	end

	for index, sample in profile.dna do
		local slot = lab.jars[index]
		if slot then
			local jar = Instance.new("Part")
			jar.Name = JAR_NAME
			jar.Anchored = true
			jar.CanCollide = false
			jar.Shape = Enum.PartType.Cylinder
			jar.Size = Vector3.new(2, 1.6, 1.6)
			jar.CFrame = slot * CFrame.Angles(0, 0, math.rad(90))
			jar.Color = Creatures.RARITY_COLORS[Creatures.get(sample.creatureId).tier]
			jar.Material = Enum.Material.Neon
			jar.Parent = lab.props
		end
	end

	local pen = lab.pen
	for _, creature in profile.creatures do
		if creature == held then
			continue
		end
		local known = existing[creature.uid]
		if known then
			existing[creature.uid] = nil
			setArea(known, pen)
		else
			local growth = MutationLogic.sizeInfo(creature.size).scale
			local size = Creatures.penSize(Creatures.get(creature.creatureId), growth)
			local hitbox = Instance.new("Part")
			hitbox.Name = creature.uid
			hitbox.Anchored = true
			hitbox.CanCollide = false
			hitbox.CanQuery = false
			hitbox.CanTouch = false
			hitbox.Transparency = 1
			hitbox.Size = size
			-- Clients let it roam from here, see PenLife.
			local room = (pen.areaSize / 2 - Vector2.new(size.X, size.Z) / 2):Max(Vector2.zero)
			hitbox.CFrame = pen.area
				* CFrame.new(
					rng:NextNumber(-room.X, room.X),
					size.Y / 2,
					rng:NextNumber(-room.Y, room.Y)
				)
				* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
			setArea(hitbox, pen)
			hitbox:SetAttribute("CreatureId", creature.creatureId)
			hitbox:SetAttribute("State", "Pen")
			hitbox:SetAttribute("Trait", creature.trait)
			hitbox:SetAttribute("Ufo", creature.ufo or nil)
			hitbox:SetAttribute("SizeId", creature.size)
			hitbox:SetAttribute("Quality", creature.quality)
			hitbox:SetAttribute("Income", creature.income)
			CollectionService:AddTag(hitbox, Contract.TAG_CREATURE)
			hitbox.Parent = lab.props
		end
	end
	for _, released in existing do
		released:Destroy()
	end
	local capacity = Balance.penCapacity(profile.labLevel)
	Pen.show(pen, #profile.creatures, capacity, PlayerState.incomeOf(profile))
end

-- Is there room for another creature, in the enclosure or in the inventory?
function Plots.hasRoom(profile: PlayerState.Profile): boolean
	return Stock.hasRoom(#profile.creatures, #profile.storage, profile.labLevel)
end

-- CharacterAutoLoads is off, so a failed load must be retried here.
local function loadCharacter(player: Player)
	while player.Parent == Players do
		local ok, message = pcall(function()
			player:LoadCharacterAsync()
		end)
		if ok then
			return
		end
		warn(`Could not load the character of {player.Name}: {message}`)
		task.wait(RESPAWN_DELAY)
	end
end

local function onCharacter(player: Player, character: Model)
	local humanoid = character:WaitForChild("Humanoid", 10)
	if not humanoid or not humanoid:IsA("Humanoid") then
		return
	end
	local profile = PlayerState.get(player)
	if profile and profile.holding then
		profile.holding = nil -- it went home when the player fell
		Plots.refresh(player)
	end
	humanoid.WalkSpeed = if profile then PlayerState.walkSpeed(profile) else Balance.walkSpeed(0)
	humanoid.Died:Once(function()
		task.wait(RESPAWN_DELAY)
		if player.Character == character or player.Character == nil then
			loadCharacter(player)
		end
	end)
end

local function onJoin(player: Player)
	if PlayerState.get(player) then
		return
	end
	local free: World.Lab? = nil
	local taken: { [World.Lab]: boolean } = {}
	for _, lab in labByPlayer do
		taken[lab] = true
	end
	for _, lab in World.labs do
		if not taken[lab] then
			free = lab
			break
		end
	end
	if not free then
		player:Kick("Alle sechs Labore sind belegt. Bitte versuche es auf einem anderen Server.")
		return
	end

	labByPlayer[player] = free
	PlayerState.create(player)
	player:SetAttribute(Contract.REBIRTHS, 0)
	setOwner(free, player)
	player.RespawnLocation = free.spawn
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	PlayerState.push(player)
	loadCharacter(player)
end

local function onLeave(player: Player)
	local lab = labByPlayer[player]
	labByPlayer[player] = nil
	PlayerState.remove(player)
	if lab then
		lab.props:ClearAllChildren()
		Pen.show(lab.pen, 0, Balance.penCapacity(1), 0)
		setOwner(lab, nil)
	end
end

function Plots.start()
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(onLeave)
	for _, player in Players:GetPlayers() do
		task.spawn(onJoin, player)
	end
end

return Plots
