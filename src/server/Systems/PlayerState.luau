--!strict
-- Owns every player's progress for this session. Nothing is saved yet.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local Types = require(ReplicatedStorage.Shared.Types)

export type Profile = {
	money: number,
	stunLevel: number,
	location: Types.Location,
	carrying: string?,
	mutatingUntil: number?,
	dna: { Types.DnaSample },
	creatures: { Types.OwnedCreature },
}

local PlayerState = {}

local profiles: { [Player]: Profile } = {}

function PlayerState.create(player: Player): Profile
	local profile: Profile = {
		money = 0,
		stunLevel = 0,
		location = "Lab",
		dna = {},
		creatures = {},
	}
	profiles[player] = profile
	return profile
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

-- Rebirth, aura and skin multipliers will hook in here later.
function PlayerState.incomeOf(profile: Profile): number
	local total = 0
	for _, creature in profile.creatures do
		total += creature.income
	end
	return total
end

function PlayerState.push(player: Player)
	local profile = profiles[player]
	if not profile then
		return
	end
	local snapshot: Types.Snapshot = {
		money = profile.money,
		income = PlayerState.incomeOf(profile),
		stunLevel = profile.stunLevel,
		location = profile.location,
		carrying = profile.carrying,
		mutatingUntil = profile.mutatingUntil,
		dna = profile.dna,
		creatures = profile.creatures,
	}
	Net.event("State"):FireClient(player, snapshot)
end

function PlayerState.notify(player: Player, text: string, kind: "Info" | "Good" | "Bad")
	Net.event("Notify"):FireClient(player, text, kind)
end

function PlayerState.start()
	Net.handle("UpgradeStun", 4, 4, function(player)
		local profile = profiles[player]
		if not profile then
			return
		end
		local cost = Balance.stunCost(profile.stunLevel)
		if not cost then
			PlayerState.notify(player, "Dein Betäubungsgewehr ist voll ausgebaut.", "Info")
			return
		end
		if profile.money < cost then
			PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
			return
		end
		profile.money -= cost
		profile.stunLevel += 1
		PlayerState.push(player)
		PlayerState.notify(
			player,
			`Betäubungsgewehr auf Stufe {profile.stunLevel} von {Config.STUN_MAX_LEVEL}!`,
			"Good"
		)
	end)

	-- Passive income, also while travelling.
	local last = os.clock()
	while true do
		task.wait(1)
		local now = os.clock()
		local elapsed = now - last
		last = now
		for player, profile in profiles do
			profile.money += PlayerState.incomeOf(profile) * elapsed
			PlayerState.push(player)
		end
	end
end

return PlayerState
