--!strict
-- rolling pumpkins and sand tornados: whoever they touch loses health and is thrown away.
-- RoverPaths knows where they are, the clients draw them (RoverFx).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Hazards = require(ReplicatedStorage.Shared.Hazards)
local Net = require(ReplicatedStorage.Shared.Net)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local RoverPaths = require(ReplicatedStorage.Shared.Util.RoverPaths)
local Victims = require(script.Parent.Parent.Victims)

local TICK = 0.1
local PAUSE = 3.5 -- seconds in which nobody gets hit again
local BODY = 1.5 -- radius of a player

local Rovers = {}

local pausedUntil: { [Player]: number } = {}

local function check(planet: Planets.Planet, rover: Hazards.Rover, victims: { Victims.Victim })
	local time = Workspace:GetServerTimeNow()
	for index = 1, rover.count do
		local spot, _, way = RoverPaths.at(planet.id, index, time)
		local centre = planet.origin + spot
		for _, victim in victims do
			local gap = victim.root.Position - centre
			local out = Vector3.new(gap.X, 0, gap.Z)
			if
				out.Magnitude <= rover.radius + BODY
				and gap.Y < rover.radius * 2 + 2
				and time >= (pausedUntil[victim.player] or 0)
				and Planets.outsideSafeZone(planet, victim.root.Position) > 0
			then
				pausedUntil[victim.player] = time + PAUSE
				-- Forwards and to the side, so that it does not roll over the player again.
				local aside = if out.Magnitude > 0.1 then out.Unit else way
				local push = (way + aside).Magnitude
				local direction = if push > 0.1 then (way + aside) / push else aside
				Net.event("Knock")
					:FireClient(
						victim.player,
						direction * rover.push + Vector3.new(0, rover.lift, 0)
					)
				Victims.hurt(victim, rover.damage)
				PlayerState.notify(victim.player, rover.hit, "Bad")
			end
		end
	end
end

function Rovers.start()
	Players.PlayerRemoving:Connect(function(player)
		pausedUntil[player] = nil
	end)
	while true do
		task.wait(TICK)
		for id, rover in Hazards.ROVERS do
			local planet = Planets.find(id)
			local victims = if planet then Victims.on(id) else {}
			if planet and #victims > 0 then
				check(planet, rover, victims)
			end
		end
	end
end

return Rovers
