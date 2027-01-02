--!strict
-- Mutation machine: turns two samples into a creature.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Research = require(ReplicatedStorage.Shared.Research)
local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Hybrids = require(ReplicatedStorage.Shared.Hybrids)
local Index = require(script.Parent.Index)
local LuckWheel = require(ReplicatedStorage.Shared.Util.LuckWheel)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Types = require(ReplicatedStorage.Shared.Types)

local WHEEL_DELAY = 1.5 -- seconds for the way to the player and back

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

type Result = { creatureId: string, quality: number, trait: string, ufo: boolean, size: string }
type Parents = { a: string, b: string } -- creature ids, for the show on the client

-- Into the enclosure, or into the inventory when that is full.
function Mutation.keep(profile: PlayerState.Profile, result: Result)
	local full = #profile.creatures >= Balance.penCapacity(profile.labLevel)
	if full then
		profile.storageChanged = true
	end
	table.insert(if full then profile.storage else profile.creatures, {
		uid = PlayerState.newUid(),
		creatureId = result.creatureId,
		quality = result.quality,
		trait = result.trait,
		ufo = result.ufo,
		size = result.size,
		income = Balance.income(
			result.creatureId,
			result.quality,
			result.trait,
			result.ufo,
			result.size
		),
	})
end

local function deliver(
	player: Player,
	profile: PlayerState.Profile,
	result: Result,
	parents: Parents
)
	Mutation.keep(profile, result)
	Index.discover(player, result.creatureId)
	Plots.refresh(player)
	PlayerState.push(player)
	Net.event("MutationResult"):FireClient(
		player,
		result.creatureId,
		result.quality,
		result.trait,
		parents.a,
		parents.b,
		result.ufo,
		result.size
	)
end

-- For the test panel: an ultra creature of two random parents.
function Mutation.giveUltra(player: Player)
	local profile = PlayerState.get(player)
	if not profile or not Plots.hasRoom(profile) then
		return
	end
	local parents: { string } = {}
	for _, def in Creatures.LIST do
		if Hybrids.canMix(def) then
			table.insert(parents, def.id)
		end
	end
	local a, b = parents[random:NextInteger(1, #parents)], parents[random:NextInteger(1, #parents)]
	deliver(player, profile, {
		creatureId = Hybrids.id(a, b, Hybrids.ULTRA_TIER, MutationLogic.rollParts(rng)),
		quality = 1,
		trait = "None",
		ufo = false,
		size = MutationLogic.rollSize(rng),
	}, { a = a, b = b })
end

-- For the test panel: ten random mutants at once, without any show.
function Mutation.fill(player: Player)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	local parents: { string } = {}
	for _, def in Creatures.LIST do
		if Hybrids.canMix(def) then
			table.insert(parents, def.id)
		end
	end
	for _ = 1, 10 do
		if Plots.hasRoom(profile) then
			local a, b =
				parents[random:NextInteger(1, #parents)], parents[random:NextInteger(1, #parents)]
			Mutation.keep(profile, MutationLogic.mutate(a, b, rng, profile.fusionLevel))
		end
	end
end

-- For the test panel: every extra mutation in turn, each second round with the UFO trait.
local nextLook = 0
function Mutation.giveLook(player: Player)
	local profile = PlayerState.get(player)
	if not profile or not Plots.hasRoom(profile) then
		return
	end
	local looks: { string } = {}
	for _, trait in Config.TRAITS do
		table.insert(looks, trait.id)
	end
	nextLook = nextLook % (#looks * 2) + 1
	local parents = { a = "ember_scorpion", b = "comet_lion" }
	local result = MutationLogic.mutate(parents.a, parents.b, rng, profile.fusionLevel)
	result.trait = looks[(nextLook - 1) % #looks + 1]
	result.ufo = nextLook > #looks
	deliver(player, profile, result, parents)
end

-- For the test panel: the reveal of every tier in turn, with two pairs of parents.
local SHOW_PARENTS: { Parents } = {
	{ a = "ember_scorpion", b = "thunder_ram" },
	{ a = "shock_eel", b = "tesla_colossus" },
	{ a = "spark_hedgehog", b = "volcano_turtle" },
}
-- Mutants never have the tier Secret, only the creatures of the secret recipes have it.
local SECRET_TIER, SECRET_ID = Hybrids.SECRET_TIER, "ember_cerberus"
local nextTier = 0
function Mutation.giveTier(player: Player)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	nextTier = nextTier % #Config.SHOW_ODDS + 1
	local parents = SHOW_PARENTS[nextTier % #SHOW_PARENTS + 1]
	local result = {
		creatureId = if nextTier == SECRET_TIER
			then SECRET_ID
			else Hybrids.id(parents.a, parents.b, nextTier, MutationLogic.rollParts(rng)),
		quality = 1,
		trait = "None",
		ufo = false,
		size = MutationLogic.rollSize(rng),
	}
	if Plots.hasRoom(profile) then
		deliver(player, profile, result, parents)
	else
		-- Without any room there is still the show.
		Net.event("MutationResult")
			:FireClient(
				player,
				result.creatureId,
				1,
				"None",
				parents.a,
				parents.b,
				false,
				result.size
			)
	end
end

-- For the test panel: every size in turn, from the smallest to the largest.
local nextSize = 0
function Mutation.giveSize(player: Player)
	local profile = PlayerState.get(player)
	if not profile or not Plots.hasRoom(profile) then
		return
	end
	local parents = SHOW_PARENTS[nextSize % #SHOW_PARENTS + 1]
	nextSize = nextSize % #Config.SIZES + 1
	local result = MutationLogic.mutate(parents.a, parents.b, rng, profile.fusionLevel)
	result.size = Config.SIZES[nextSize].id
	deliver(player, profile, result, parents)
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
	if not Plots.hasRoom(profile) then
		PlayerState.notify(
			player,
			"Gehege und Inventar sind voll. Verkaufe Kreaturen am Stand neben der Bestenliste!",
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
	local beginner = MutationLogic.starterShare(profile.played)
	local luck, traits = MutationLogic.withStarter(
		Research.luck(profile.research),
		Research.traitBonus(profile.research),
		beginner
	)
	-- The wheel of fortune multiplies all of it.
	local super = profile.superLuck > 0
	local factor = LuckWheel.roll(rng, profile.dry, super)
	if super then
		profile.superLuck -= 1
	else
		profile.dry = LuckWheel.dryAfter(profile.dry, factor)
	end
	luck, traits = LuckWheel.apply(luck, traits, factor)
	local result = MutationLogic.mutate(
		a.creatureId,
		b.creatureId,
		rng,
		profile.fusionLevel,
		luck,
		traits,
		(if a.ufo then 1 else 0) + (if b.ufo then 1 else 0),
		super
	)
	result.trait = MutationLogic.comfort(result.trait, rng, traits, profile.unlucky, beginner)
	profile.unlucky = if result.trait == "None" then profile.unlucky + 1 else 0
	-- The machine waits until the wheel has stopped on the screen of the player.
	local wheel = { factor = factor, super = super }
	local patience = Config.WHEEL_SECONDS + LuckWheel.showSeconds(factor) + WHEEL_DELAY
	profile.wheel = wheel
	profile.mutatingUntil = Workspace:GetServerTimeNow() + patience + Config.MUTATION_SECONDS
	Plots.refresh(player)
	PlayerState.push(player)
	local deadline = os.clock() + patience
	while profile.wheel == wheel and os.clock() < deadline do
		task.wait()
	end
	if PlayerState.get(player) ~= profile then
		return
	end
	profile.wheel = nil

	local readyAt = Workspace:GetServerTimeNow() + Config.MUTATION_SECONDS
	profile.mutatingUntil = readyAt
	lab.machine.core:SetAttribute("ActiveUntil", readyAt)
	PlayerState.push(player)

	task.wait(Config.MUTATION_SECONDS)
	if PlayerState.get(player) ~= profile then
		return
	end
	profile.mutatingUntil = nil
	lab.machine.core:SetAttribute("ActiveUntil", nil)
	deliver(player, profile, result, { a = a.creatureId, b = b.creatureId })
end

function Mutation.start()
	Net.handle("Mutate", 2, 3, onMutate)
	Net.handle("WheelDone", 2, 3, function(player)
		local profile = PlayerState.get(player)
		if profile then
			profile.wheel = nil
		end
	end)
end

return Mutation
