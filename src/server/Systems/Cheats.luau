--!strict
-- Test helpers for playtests in Studio. Does nothing on live servers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Research = require(ReplicatedStorage.Shared.Research)
local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Index = require(script.Parent.Index)
local Lab = require(script.Parent.Parent.Build.Lab)
local Machine = require(script.Parent.Parent.Build.Machine)
local Treadmill = require(script.Parent.Parent.Build.Treadmill)
local Mutation = require(script.Parent.Mutation)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Training = require(script.Parent.Training)
local UfoEvent = require(script.Parent.UfoEvent)
local Visits = require(script.Parent.Visits)
local Wildlife = require(script.Parent.Wildlife)

local Cheats = {}

function Cheats.start()
	if not RunService:IsStudio() then
		return
	end
	Net.handle("Cheat", 5, 10, function(player, command)
		local profile = PlayerState.get(player)
		if not profile then
			return
		end
		if command == "Money" then
			profile.money += math.max(1000, profile.money) -- doubles, so that every upgrade is near
		elseif command == "Speed" then
			profile.speed += math.max(1000, profile.speed)
			Training.applySpeed(player)
		elseif command == "Dna" then
			-- Samples of random creatures, as many as the shelf has room for.
			local natives = table.clone(Creatures.LIST)
			Random.new():Shuffle(natives)
			for _, def in natives do
				if def.spawnWeight > 0 and #profile.dna < Research.capacity(profile.research) then
					table.insert(profile.dna, {
						uid = PlayerState.newUid(),
						creatureId = def.id,
						ufo = if #profile.dna % 3 == 0 then true else nil,
					})
				end
			end
		elseif command == "ClearCreatures" then
			table.clear(profile.creatures)
			table.clear(profile.storage)
			profile.storageChanged = true
		elseif command == "Fill" then
			Mutation.fill(player)
		elseif command == "Ultra" then
			Mutation.giveUltra(player)
		elseif command == "Look" then
			Mutation.giveLook(player)
		elseif command == "Size" then
			Mutation.giveSize(player)
		elseif command == "Tier" then
			Mutation.giveTier(player)
		elseif command == "Luck" then
			profile.superLuck += 1
		elseif command == "Gifts" then
			profile.visitSince -= 300 -- five minutes more in the game
		elseif command == "Story" then
			Visits.tellAgain(player)
		elseif command == "Day" then
			Visits.nextDay(player)
		elseif command == "Ufo" then
			UfoEvent.force()
		elseif command == "Rare" then
			Wildlife.spawnRare()
		elseif command == "Index" then
			Index.completeNext(player)
		elseif command == "Title" then
			-- The next title for free, after the last one none again.
			profile.rebirths = (profile.rebirths + 1) % (#Config.REBIRTH_COSTS + 1)
			player:SetAttribute(Contract.REBIRTHS, profile.rebirths)
		elseif command == "Fusion" then
			-- Next level of the machine for free, after the last one the first again.
			local lab = Plots.labOf(player)
			if lab then
				profile.fusionLevel = profile.fusionLevel % (#Config.FUSION_COSTS + 1) + 1
				Machine.setLevel(lab.machine, profile.fusionLevel)
			end
		elseif command == "Treadmill" then
			local lab = Plots.labOf(player)
			if lab then
				profile.treadmillLevel = profile.treadmillLevel % (#Config.TREADMILL_COSTS + 1) + 1
				Treadmill.showLevel(lab.treadmill, profile.treadmillLevel)
			end
		elseif command == "Rocket" then
			local lab = Plots.labOf(player)
			if lab then
				profile.rocketLevel = #Config.ROCKET_COSTS + 1
				Lab.setRocketLevel(lab, profile.rocketLevel)
			end
		else
			return
		end
		Plots.refresh(player)
		PlayerState.push(player)
	end)
end

return Cheats
