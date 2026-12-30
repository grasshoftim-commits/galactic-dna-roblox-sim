--!strict
-- Coconuts, arrows, the lightning of Zeus and meteorites: a spot is marked, a moment later it is
-- hit and takes a fixed share of the health of everyone who still stands there. See Hazards.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Hazards = require(ReplicatedStorage.Shared.Hazards)
local Net = require(ReplicatedStorage.Shared.Net)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local Victims = require(script.Parent.Parent.Victims)

local EDGE = 22 -- no strikes on the rim
local VIEW_RANGE = 170 -- most of them come down within sight of a player
local NEAR_CHANCE, NEAR_RANGE = 0.4, 26 -- some close by, otherwise nobody would ever meet one
local PLAYER_PAUSE = 3 -- between two of those for the same player
local TRIES = 6

local Strikes = {}

local rng = Random.new()
local pausedUntil: { [Player]: number } = {}

local function around(centre: Vector3, distance: number): Vector3
	local angle = rng:NextNumber(0, math.pi * 2)
	return centre + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

-- One of the throwers close enough to the spot, chosen at random.
local function pickThrower(planet: Planets.Planet, spot: Vector3, reach: number): Vector3?
	local close: { Vector3 } = {}
	for _, thrower in planet.throwers or {} do
		if (flat(thrower) - spot).Magnitude <= reach then
			table.insert(close, thrower)
		end
	end
	return if #close > 0 then close[rng:NextInteger(1, #close)] else nil
end

local function pickSpot(
	planet: Planets.Planet,
	strike: Hazards.Strike,
	victims: { Victims.Victim }
): (Vector3?, Vector3?)
	local target = victims[rng:NextInteger(1, #victims)]
	local position = flat(target.root.Position - planet.origin)
	local close = os.clock() >= (pausedUntil[target.player] or 0) and rng:NextNumber() < NEAR_CHANCE
	for _ = 1, TRIES do
		local distance = if close
			then rng:NextNumber(0, NEAR_RANGE)
			else math.sqrt(rng:NextNumber()) * VIEW_RANGE
		local spot = around(position, distance)
		local gap = Planets.outsideSafeZone(planet, planet.origin + spot)
		if spot.Magnitude <= planet.radius - EDGE and gap > strike.radius then
			if not planet.isBlocked(spot) then
				local slant = strike.slant
				local from = if slant then spot + slant else pickThrower(planet, spot, strike.reach)
				if from then
					if close then
						pausedUntil[target.player] = os.clock() + PLAYER_PAUSE
					end
					return spot, from
				end
			end
		end
	end
	return nil, nil
end

local function land(planet: Planets.Planet, strike: Hazards.Strike, spot: Vector3)
	for _, victim in Victims.on(planet.id) do
		local gap = flat(victim.root.Position - planet.origin) - spot
		if gap.Magnitude <= strike.radius then
			Victims.hurt(victim, strike.damage)
			PlayerState.notify(victim.player, strike.hit, "Bad")
		end
	end
end

local function run(planet: Planets.Planet, strike: Hazards.Strike)
	while true do
		task.wait(strike.interval)
		local victims = Victims.on(planet.id)
		if #victims == 0 then
			task.wait(0.5)
			continue
		end
		local spot, from = pickSpot(planet, strike, victims)
		if spot and from then
			local ground = planet.origin + spot + Vector3.new(0, planet.heightAt(spot), 0)
			local strikeAt = Workspace:GetServerTimeNow() + strike.warning
			for _, victim in victims do
				Net.event("Strike")
					:FireClient(victim.player, planet.id, ground, planet.origin + from, strikeAt)
			end
			task.delay(strike.warning, land, planet, strike, spot)
		end
	end
end

function Strikes.start()
	Players.PlayerRemoving:Connect(function(player)
		pausedUntil[player] = nil
	end)
	for id, strike in Hazards.STRIKES do
		local planet = Planets.find(id)
		if planet then
			task.spawn(run, planet, strike)
		end
	end
end

return Strikes
