--!strict
-- What a lab can buy at its floor buttons: a bigger enclosure, a rocket that flies farther and a
-- better fusion machine.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Lab = require(script.Parent.Parent.Build.Lab)
local Machine = require(script.Parent.Parent.Build.Machine)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local World = require(script.Parent.World)

local BUY_RANGE = 14 -- prompt distance plus some tolerance for latency

local Expansion = {}

-- Never trust the prompt alone: exploiters can trigger it from anywhere.
local function standsAt(player: Player, spot: Vector3): boolean
	local profile = PlayerState.get(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return profile ~= nil
		and profile.location == "Lab"
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - spot).Magnitude <= BUY_RANGE
end

local function upgradeRocket(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	if not profile or not standsAt(player, lab.rocketUpgrade.spot) then
		return
	end
	local cost = Balance.rocketCost(profile.rocketLevel)
	if not cost then
		PlayerState.notify(player, "Deine Rakete ist schon voll ausgebaut.", "Info")
		return
	end
	if profile.money < cost then
		PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
		return
	end
	profile.money -= cost
	profile.rocketLevel += 1
	Lab.setRocketLevel(lab, profile.rocketLevel)
	PlayerState.push(player)
	PlayerState.notify(
		player,
		"Rakete aufgerüstet! Jetzt kannst du dir aussuchen, zu welchem Planeten du fliegst.",
		"Good"
	)
end

local function upgradeFusion(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	if not profile or not standsAt(player, lab.machine.upgrade.spot) then
		return
	end
	local cost = Balance.fusionCost(profile.fusionLevel)
	if not cost then
		PlayerState.notify(player, "Deine Fusionsmaschine ist schon voll ausgebaut.", "Info")
		return
	end
	if profile.mutatingUntil then
		PlayerState.notify(player, "Warte, bis die Fusion fertig ist.", "Info")
		return
	end
	if profile.money < cost then
		PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
		return
	end
	profile.money -= cost
	profile.fusionLevel += 1
	Machine.setLevel(lab.machine, profile.fusionLevel)
	PlayerState.push(player)
	local worst, best = MutationLogic.qualityRange(profile.fusionLevel)
	local range = `{math.round(worst * 100)} bis {math.round(best * 100)} %`
	PlayerState.notify(
		player,
		`Fusionsmaschine Stufe {profile.fusionLevel}! Qualität {range}, und Events wirken stärker.`,
		"Good"
	)
end

local function expand(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	if not profile or not standsAt(player, lab.upgrade.spot) then
		return
	end
	local cost = Balance.labCost(profile.labLevel)
	if not cost then
		PlayerState.notify(player, "Dein Labor ist schon so groß wie möglich.", "Info")
		return
	end
	if profile.money < cost then
		PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
		return
	end
	profile.money -= cost
	profile.labLevel += 1
	Lab.setLevel(lab, profile.labLevel)
	Plots.refresh(player)
	PlayerState.push(player)
	local capacity = Balance.penCapacity(profile.labLevel)
	PlayerState.notify(
		player,
		`Dein Gehege ist gewachsen! Jetzt passen {capacity} Mutanten hinein.`,
		"Good"
	)
end

function Expansion.start()
	for _, lab in World.labs do
		lab.upgrade.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				expand(player, lab)
			end
		end)
		lab.rocketUpgrade.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				upgradeRocket(player, lab)
			end
		end)
		lab.machine.upgrade.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				upgradeFusion(player, lab)
			end
		end)
	end
end

return Expansion
