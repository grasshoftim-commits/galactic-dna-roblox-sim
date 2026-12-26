--!strict
-- Mutation machine and creature ownership.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Hybrids = require(ReplicatedStorage.Shared.Hybrids)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Types = require(ReplicatedStorage.Shared.Types)

local Mutation = {}

local random = Random.new()
local function rng(): number
	return random:NextNumber()
end

local function findSample(profile: PlayerState.Profile, uid: string): Types.DnaSample?
	for _, sample in profile.dna do
		if sample.uid == uid then
			return sample
		end
	end
	return nil
end

type Result = { creatureId: string, quality: number, trait: string }

local function deliver(player: Player, profile: PlayerState.Profile, pen: number, result: Result)
	table.insert(profile.creatures, {
		uid = PlayerState.newUid(),
		creatureId = result.creatureId,
		quality = result.quality,
		trait = result.trait,
		pen = pen,
		income = Balance.income(result.creatureId, result.quality, result.trait),
	})
	Plots.refresh(player)
	PlayerState.push(player)
	Net.event("MutationResult"):FireClient(player, result.creatureId, result.quality, result.trait)
end

-- For the test panel: an ultra creature of two random parents.
function Mutation.giveUltra(player: Player)
	local profile = PlayerState.get(player)
	local pen = profile and Plots.freePen(profile)
	if not profile or not pen then
		return
	end
	local parents: { string } = {}
	for _, def in Creatures.LIST do
		if Hybrids.canMix(def.id) then
			table.insert(parents, def.id)
		end
	end
	local a, b = parents[random:NextInteger(1, #parents)], parents[random:NextInteger(1, #parents)]
	deliver(player, profile, pen, {
		creatureId = Hybrids.id(a, b, Hybrids.ULTRA_TIER, MutationLogic.rollParts(rng)),
		quality = 1,
		trait = "None",
	})
end

-- For the test panel: Gold, Rainbow and Shiny in turn.
local nextLook = 0
function Mutation.giveLook(player: Player)
	local profile = PlayerState.get(player)
	local pen = profile and Plots.freePen(profile)
	if not profile or not pen then
		return
	end
	local looks: { string } = {}
	for _, trait in Config.TRAITS do
		if trait.look then
			table.insert(looks, trait.id)
		end
	end
	nextLook = nextLook % #looks + 1
	local result = MutationLogic.mutate("lava_wolf", "solar_phoenix", rng)
	result.trait = looks[nextLook]
	deliver(player, profile, pen, result)
end

local function onMutate(player: Player, uidA: unknown, uidB: unknown)
	if typeof(uidA) ~= "string" or typeof(uidB) ~= "string" or uidA == uidB then
		return
	end
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	if not profile or not lab or profile.location ~= "Lab" or profile.mutatingUntil then
		return
	end
	local a, b = findSample(profile, uidA), findSample(profile, uidB)
	if not a or not b then
		return
	end
	local pen = Plots.freePen(profile)
	if not pen then
		PlayerState.notify(
			player,
			"Alle Gehege sind belegt. Vergrößere dein Labor oder lass eine Kreatur frei.",
			"Bad"
		)
		return
	end

	-- Consume the samples before waiting, so they cannot be used twice.
	for _, used in { a, b } do
		local index = table.find(profile.dna, used)
		if index then
			table.remove(profile.dna, index)
		end
	end
	local result = MutationLogic.mutate(a.creatureId, b.creatureId, rng)
	local readyAt = Workspace:GetServerTimeNow() + Config.MUTATION_SECONDS
	profile.mutatingUntil = readyAt
	lab.machine:SetAttribute("ActiveUntil", readyAt)
	Plots.refresh(player)
	PlayerState.push(player)

	task.wait(Config.MUTATION_SECONDS)
	if PlayerState.get(player) ~= profile then
		return
	end
	profile.mutatingUntil = nil
	lab.machine:SetAttribute("ActiveUntil", nil)
	deliver(player, profile, pen, result)
end

local function onRelease(player: Player, uid: unknown)
	local profile = PlayerState.get(player)
	if typeof(uid) ~= "string" or not profile then
		return
	end
	for index, creature in profile.creatures do
		if creature.uid == uid then
			table.remove(profile.creatures, index)
			Plots.refresh(player)
			PlayerState.push(player)
			return
		end
	end
end

function Mutation.start()
	Net.handle("Mutate", 2, 3, onMutate)
	Net.handle("ReleaseCreature", 3, 6, onRelease)
end

return Mutation
