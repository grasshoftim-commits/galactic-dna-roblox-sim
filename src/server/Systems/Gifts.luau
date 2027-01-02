--!strict
-- Hands out the gifts for the time in the game and for every day, see Rewards.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Index = require(script.Parent.Index)
local Mutation = require(script.Parent.Mutation)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Rewards = require(ReplicatedStorage.Shared.Rewards)
local Training = require(script.Parent.Training)
local Visits = require(script.Parent.Visits)

local Gifts = {}

-- Is there a place for this gift?
local function fits(player: Player, profile: PlayerState.Profile, reward: Rewards.Reward): boolean
	if reward.kind ~= "Creature" or Plots.hasRoom(profile) then
		return true
	end
	PlayerState.notify(
		player,
		"Gehege und Inventar sind voll. Verkaufe erst eine Kreatur, dann passt dein Geschenk rein!",
		"Bad"
	)
	return false
end

local function german(amount: number): string
	return (string.gsub(Balance.formatMoney(amount), "%.", ","))
end

local function give(player: Player, profile: PlayerState.Profile, reward: Rewards.Reward)
	local text: string
	if reward.kind == "Money" then
		local amount = Rewards.moneyOf(reward, PlayerState.incomeOf(profile))
		profile.money += amount
		text = `+{german(amount)} $`
	elseif reward.kind == "Speed" then
		local amount = Rewards.speedOf(reward, profile.speed)
		profile.speed += amount
		Training.applySpeed(player)
		text = `+{german(amount)} Tempo`
	elseif reward.kind == "Luck" then
		profile.superLuck += reward.count
		text = if reward.count == 1
			then "Super-Fuse-Luck für deine nächste Mutation"
			else `Super-Fuse-Luck für {reward.count} Mutationen`
	else
		local id = Rewards.creatureOf(reward, profile.knownRocket)
		Mutation.keep(profile, {
			creatureId = id,
			quality = Config.QUALITY_MAX,
			trait = reward.trait,
			ufo = false,
			size = reward.size,
		})
		Index.discover(player, id)
		Plots.refresh(player)
		text = Creatures.get(id).name
	end
	PlayerState.notify(player, `🎁 {text}!`, "Good")
end

local function claimPlay(player: Player, profile: PlayerState.Profile, index: number)
	local entry = Rewards.PLAY[index]
	local since = Workspace:GetServerTimeNow() - profile.visitSince
	if not entry or profile.playTaken[index] or since < entry.minutes * 60 then
		return
	end
	if fits(player, profile, entry.reward) then
		profile.playTaken[index] = true
		give(player, profile, entry.reward)
	end
end

local function claimDay(player: Player, profile: PlayerState.Profile, index: number)
	local visit = profile.visit
	if not visit or not visit.dayOpen or index ~= Rewards.nextDay(visit.daysTaken) then
		return
	end
	if not fits(player, profile, Rewards.DAYS[index]) then
		return
	end
	local taken = Visits.takeDay(player)
	if PlayerState.get(player) ~= profile then
		return
	end
	if taken then
		give(player, profile, Rewards.DAYS[taken])
	elseif profile.visit and profile.visit.dayOpen then
		PlayerState.notify(
			player,
			"Das hat gerade nicht geklappt. Versuch es gleich nochmal!",
			"Bad"
		)
	end
end

function Gifts.start()
	Net.handle("ClaimReward", 3, 6, function(player, kind, index)
		local profile = PlayerState.get(player)
		if not profile or typeof(index) ~= "number" then
			return
		end
		if kind == "Play" then
			claimPlay(player, profile, index)
		elseif kind == "Day" then
			claimDay(player, profile, index)
		else
			return
		end
		PlayerState.push(player)
	end)
	Net.handle("StoryDone", 1, 2, Visits.storySeen)
end

return Gifts
