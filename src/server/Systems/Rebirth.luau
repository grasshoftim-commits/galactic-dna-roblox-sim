--!strict
-- A rebirth: everything but the creatures and the upgrade tree starts from scratch, and all income
-- grows for ever.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Titles = require(ReplicatedStorage.Shared.Titles)
local Training = require(script.Parent.Training)

local Rebirth = {}

function Rebirth.start()
	Net.handle("Rebirth", 1, 2, function(player: Player)
		local profile = PlayerState.get(player)
		local lab = Plots.labOf(player)
		if not profile or not lab or profile.location ~= "Lab" then
			return
		end
		if profile.mutatingUntil then
			PlayerState.notify(player, "Warte, bis die Fusion fertig ist.", "Info")
			return
		end
		local cost = Balance.rebirthCost(profile.rebirths)
		if not cost then
			PlayerState.notify(player, "Du hast schon den höchsten Titel erreicht!", "Info")
			return
		end
		if profile.money < cost then
			PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
			return
		end
		Training.stop(player)
		PlayerState.rebirth(profile)
		player:SetAttribute(Contract.REBIRTHS, profile.rebirths)
		Plots.showFirstLevels(lab)
		Plots.refresh(player)
		Training.applySpeed(player)
		PlayerState.push(player)
		local factor = Balance.formatFactor(Balance.rebirthMultiplier(profile.rebirths))
		PlayerState.notify(
			player,
			`Du bist jetzt {Titles.of(profile.rebirths).name} und verdienst für immer {factor}-mal so viel!`,
			"Good"
		)
	end)
end

return Rebirth
