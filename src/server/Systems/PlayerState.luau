--!strict
-- Owns every player's progress for this session. It is not saved yet, apart from what Visits remembers.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Collection = require(ReplicatedStorage.Shared.Collection)
local Config = require(ReplicatedStorage.Shared.Config)
local Guns = require(ReplicatedStorage.Shared.Guns)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Net = require(ReplicatedStorage.Shared.Net)
local Research = require(ReplicatedStorage.Shared.Research)
local Rewards = require(ReplicatedStorage.Shared.Rewards)
local Stock = require(ReplicatedStorage.Shared.Util.Stock)
local Types = require(ReplicatedStorage.Shared.Types)

export type Profile = {
	money: number,
	speed: number,
	rebirths: number,
	treadmillLevel: number,
	labLevel: number,
	rocketLevel: number,
	fusionLevel: number,
	trainingSince: number?,
	atComputer: boolean,
	research: Research.Owned,
	gun: string,
	guns: { string },
	knownGun: number, -- index of the best one ever owned; a rebirth does not change it
	location: Types.Location,
	planet: string?,
	carrying: string?,
	carryingUfo: boolean?,
	pace: number, -- see Balance.limitSpeed
	mutatingUntil: number?,
	dna: { Types.DnaSample },
	creatures: { Types.OwnedCreature }, -- in the enclosure, only they earn money
	storage: { Types.OwnedCreature }, -- the inventory
	storageChanged: boolean, -- the client does not know the inventory yet
	discovered: Collection.Discovered, -- for the index; a rebirth does not change it
	skin: string?, -- of the lab, a planet id; a rebirth does not change it either
	played: number, -- seconds since the first visit, for the luck of a beginner
	unlucky: number, -- fusions in a row without a mutation
	dry: number, -- turns of the wheel in a row that brought little
	superLuck: number, -- turns that surely bring the best
	wheel: Types.Wheel?,
	visitSince: number, -- server time
	playTaken: { boolean },
	visit: Types.Visit?, -- see Visits
	knownRocket: number, -- the best level ever; a rebirth does not change it
	holding: string?, -- uid of the creature in the hand, see Presents
}

local PlayerState = {}

local profiles: { [Player]: Profile } = {}

function PlayerState.create(player: Player): Profile
	local profile: Profile = {
		money = 0,
		rebirths = 0,
		speed = Config.SPEED_START,
		pace = 1,
		treadmillLevel = 1,
		labLevel = 1,
		rocketLevel = 1,
		fusionLevel = 1,
		atComputer = false,
		research = {},
		gun = Guns.STARTER,
		guns = { Guns.STARTER },
		knownGun = 1,
		location = "Lab",
		dna = {},
		creatures = {},
		storage = {},
		storageChanged = true,
		discovered = {},
		played = 0,
		unlucky = 0,
		dry = 0,
		superLuck = 0,
		visitSince = Workspace:GetServerTimeNow(),
		playTaken = table.create(#Rewards.PLAY, false),
		knownRocket = 1,
	}
	profiles[player] = profile
	return profile
end

-- Everything back to the start, except for the creatures, the upgrade tree and the index. The trader
-- still shows all guns that the player had, so that some can be skipped this time.
function PlayerState.rebirth(profile: Profile)
	profile.rebirths += 1
	profile.money = 0
	profile.speed = Config.SPEED_START
	profile.treadmillLevel = 1
	profile.labLevel = 1
	profile.rocketLevel = 1
	profile.fusionLevel = 1
	profile.gun = Guns.STARTER
	profile.guns = { Guns.STARTER }
	profile.dna = {}
	-- The enclosure is small again: the best ones stay in it, the others move into the inventory, even
	-- if that gets fuller than it may be. Nobody is lost.
	profile.creatures, profile.storage =
		Stock.arrange(profile.creatures, profile.storage, Balance.penCapacity(profile.labLevel))
	profile.storageChanged = true
end

function PlayerState.remove(player: Player)
	profiles[player] = nil
end

function PlayerState.get(player: Player): Profile?
	return profiles[player]
end

function PlayerState.all(): { [Player]: Profile }
	return profiles
end

function PlayerState.newUid(): string
	return HttpService:GenerateGUID(false)
end

-- Multiplies everything that creatures bring in.
function PlayerState.factorOf(profile: Profile): number
	return Balance.rebirthMultiplier(profile.rebirths) * Collection.multiplier(profile.discovered)
end

function PlayerState.incomeOf(profile: Profile): number
	local total = 0
	for _, creature in profile.creatures do
		total += creature.income
	end
	return total * PlayerState.factorOf(profile)
end

-- Studs per second on foot, without the speed lanes.
function PlayerState.walkSpeed(profile: Profile): number
	return Balance.limitSpeed(
		Balance.walkSpeed(profile.speed, Research.speed(profile.research)),
		profile.pace,
		profile.location == "Lab"
	)
end

function PlayerState.push(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	-- It can be long, so it is not part of the snapshot that goes out every second.
	if profile.storageChanged then
		profile.storageChanged = false
		Net.event("Storage"):FireClient(player, profile.storage)
	end
	profile.knownRocket = math.max(profile.knownRocket, profile.rocketLevel)
	local snapshot: Types.Snapshot = {
		money = profile.money,
		income = PlayerState.incomeOf(profile),
		speed = profile.speed,
		rebirths = profile.rebirths,
		treadmillLevel = profile.treadmillLevel,
		labLevel = profile.labLevel,
		rocketLevel = profile.rocketLevel,
		fusionLevel = profile.fusionLevel,
		trainingSince = profile.trainingSince,
		atComputer = profile.atComputer,
		research = profile.research,
		gun = profile.gun,
		guns = profile.guns,
		knownGun = profile.knownGun,
		location = profile.location,
		planet = profile.planet,
		carrying = profile.carrying,
		carryingUfo = profile.carryingUfo,
		pace = profile.pace,
		mutatingUntil = profile.mutatingUntil,
		dna = profile.dna,
		creatures = profile.creatures,
		storage = {},
		discovered = profile.discovered,
		skin = profile.skin,
		starter = MutationLogic.starterShare(profile.played),
		wheel = profile.wheel,
		superLuck = profile.superLuck,
		visitSince = profile.visitSince,
		playTaken = profile.playTaken,
		visit = profile.visit,
		knownRocket = profile.knownRocket,
		holding = profile.holding,
	}
	Net.event("State"):FireClient(player, snapshot)
end

function PlayerState.notify(player: Player, text: string, kind: "Info" | "Good" | "Bad")
	Net.event("Notify"):FireClient(player, text, kind)
end

function PlayerState.start()
	-- Passive income, also while travelling.
	local last = os.clock()
	while true do
		task.wait(1)
		local now = os.clock()
		local elapsed = now - last
		last = now
		for player, profile in profiles do
			profile.played += elapsed
			profile.money += PlayerState.incomeOf(profile) * elapsed
			PlayerState.push(player)
		end
	end
end

return PlayerState
