--!strict
-- Remembers which creatures every player has had, and hands out the skins for the lab.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Collection = require(ReplicatedStorage.Shared.Collection)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local LabSkins = require(script.Parent.Parent.Build.LabSkins)
local Net = require(ReplicatedStorage.Shared.Net)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)

local Index = {}

local function wear(player: Player, profile: PlayerState.Profile, skin: string?)
	profile.skin = skin
	local lab = Plots.labOf(player)
	if lab then
		LabSkins.show(lab, skin)
	end
end

-- Call this whenever a player gets a creature or its DNA, before the state is pushed.
function Index.discover(player: Player, creatureId: string)
	local profile = PlayerState.get(player)
	if not profile or profile.discovered[creatureId] or not Collection.counts(creatureId) then
		return
	end
	profile.discovered[creatureId] = true
	local def = Creatures.get(creatureId)
	local count, all = Collection.progress(profile.discovered, def.planet)
	if count < all then
		PlayerState.notify(player, `Neu im Index: {def.name} ({count} von {all})`, "Info")
		return
	end
	wear(player, profile, def.planet)
	PlayerState.notify(
		player,
		`Index komplett! Dein Labor ist jetzt ein {Collection.SKINS[def.planet]} und du verdienst x1,05!`,
		"Good"
	)
end

-- For the test panel: everything of the next planet that is not complete.
function Index.completeNext(player: Player)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	for _, planet in Planets.LIST do
		local planetId = planet.id
		if not Collection.isComplete(profile.discovered, planetId) then
			for _, def in Collection.of(planetId) do
				profile.discovered[def.id] = true
			end
			wear(player, profile, planetId)
			return
		end
	end
end

function Index.start()
	-- An empty text takes the skin off.
	Net.handle("SelectSkin", 2, 3, function(player, skin)
		local profile = PlayerState.get(player)
		if typeof(skin) ~= "string" or not profile then
			return
		end
		if skin == "" then
			wear(player, profile, nil)
		elseif Collection.SKINS[skin] and Collection.isComplete(profile.discovered, skin) then
			wear(player, profile, skin)
		else
			return
		end
		PlayerState.push(player)
	end)
end

return Index
