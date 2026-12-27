--!strict
-- Test helpers for playtests in Studio. Does nothing on live servers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Research = require(ReplicatedStorage.Shared.Research)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local FusionEvents = require(script.Parent.FusionEvents)
local Machine = require(script.Parent.Parent.Build.Machine)
local Mutation = require(script.Parent.Mutation)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Training = require(script.Parent.Training)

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
			profile.speed += 1000
			Training.applySpeed(player)
		elseif command == "Dna" then
			-- One sample of every spawnable creature, as far as the shelf has room.
			for _, def in Creatures.LIST do
				if def.spawnWeight > 0 and #profile.dna < Research.capacity(profile.research) then
					table.insert(profile.dna, { uid = PlayerState.newUid(), creatureId = def.id })
				end
			end
		elseif command == "ClearCreatures" then
			table.clear(profile.creatures)
		elseif command == "Ultra" then
			Mutation.giveUltra(player)
		elseif command == "Look" then
			Mutation.giveLook(player)
		elseif command == "Tier" then
			Mutation.giveTier(player)
		elseif command == "Event" then
			FusionEvents.force()
		elseif command == "Fusion" then
			-- Next level of the machine for free, after the last one the first again.
			local lab = Plots.labOf(player)
			if lab then
				profile.fusionLevel = profile.fusionLevel % (#Config.FUSION_COSTS + 1) + 1
				Machine.setLevel(lab.machine, profile.fusionLevel)
			end
		else
			return
		end
		Plots.refresh(player)
		PlayerState.push(player)
	end)
end

return Cheats
