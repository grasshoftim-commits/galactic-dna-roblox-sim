--!strict
-- Gives each player a lab, spawns characters there and shows DNA jars and pen creatures.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Lab = require(script.Parent.Parent.Build.Lab)
local PlayerState = require(script.Parent.PlayerState)
local Pen = require(script.Parent.Parent.Build.Pen)
local Treadmill = require(script.Parent.Parent.Build.Treadmill)
local World = require(script.Parent.World)

local RESPAWN_DELAY = 2
local JAR_NAME = "DnaJar"

local Plots = {}

local labByPlayer: { [Player]: World.Lab } = {}

function Plots.labOf(player: Player): World.Lab?
	return labByPlayer[player]
end

local function setOwner(lab: World.Lab, player: Player?)
	local userId = if player then player.UserId else 0
	lab.sign.Text = `Labor {lab.index}\n{if player then player.DisplayName else "frei"}`
	-- A new owner starts from scratch.
	Treadmill.showLevel(lab.treadmill, 1)
	Lab.setLevel(lab, 1)
	lab.machine:SetAttribute("OwnerUserId", userId)
	lab.machine:SetAttribute("ActiveUntil", nil)
	for _, prompt in lab.prompts do
		prompt:SetAttribute("OwnerUserId", userId)
	end
end

-- Rebuilds jars and pen creatures from the profile; call after either list changes.
function Plots.refresh(player: Player)
	local lab = labByPlayer[player]
	local profile = PlayerState.get(player)
	if not lab or not profile then
		return
	end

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

	local incomes: { [number]: number } = {}
	for _, creature in profile.creatures do
		incomes[creature.pen] = creature.income
		local pen = lab.pens[creature.pen]
		if existing[creature.uid] then
			existing[creature.uid] = nil
		elseif pen then
			local size = Creatures.get(creature.creatureId).size
			local hitbox = Instance.new("Part")
			hitbox.Name = creature.uid
			hitbox.Anchored = true
			hitbox.CanCollide = false
			hitbox.CanQuery = false
			hitbox.CanTouch = false
			hitbox.Transparency = 1
			hitbox.Size = size
			hitbox.CFrame = pen.floor * CFrame.new(0, size.Y / 2, 0)
			hitbox:SetAttribute("CreatureId", creature.creatureId)
			hitbox:SetAttribute("State", "Pen")
			hitbox:SetAttribute("Trait", creature.trait)
			hitbox:SetAttribute("Quality", creature.quality)
			hitbox:SetAttribute("Income", creature.income)
			CollectionService:AddTag(hitbox, Contract.TAG_CREATURE)
			hitbox.Parent = lab.props
		end
	end
	for _, released in existing do
		released:Destroy()
	end
	for index, pen in lab.pens do
		Pen.showEnergy(pen, incomes[index])
	end
end

function Plots.freePen(profile: PlayerState.Profile): number?
	local used: { [number]: boolean } = {}
	for _, creature in profile.creatures do
		used[creature.pen] = true
	end
	for pen = 1, Balance.penCount(profile.labLevel) do
		if not used[pen] then
			return pen
		end
	end
	return nil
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
	humanoid.WalkSpeed = Balance.walkSpeed(if profile then profile.speed else 0)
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
		for _, pen in lab.pens do
			Pen.showEnergy(pen, nil)
		end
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
