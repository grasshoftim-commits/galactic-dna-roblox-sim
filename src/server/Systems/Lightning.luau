--!strict
-- Thunderstorm on the electric planet: a spot is marked, two seconds later lightning strikes it
-- and takes a fixed share of the health of everyone who still stands there.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)

local PLANET = "electro"
local EDGE = 22 -- no strikes on the rim
local VIEW_RANGE = 200 -- the other strikes come down within sight of a player

local Lightning = {}

local rng = Random.new()
local pausedUntil: { [Player]: number } = {}

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

local function bodyOf(player: Player): (Humanoid?, Vector3?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if humanoid and root and humanoid.Health > 0 then
		return humanoid, root.Position - ElectroMap.ORIGIN
	end
	return nil, nil
end

local function visitors(): { Player }
	local list: { Player } = {}
	for player, profile in PlayerState.all() do
		if profile.location == "Planet" and profile.planet == PLANET then
			table.insert(list, player)
		end
	end
	return list
end

local function around(centre: Vector3, distance: number): Vector3
	local angle = rng:NextNumber(0, math.pi * 2)
	return centre + Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
end

-- Somewhere around a player; some come down close by, otherwise nobody would ever meet one.
local function pickSpot(players: { Player }): Vector3?
	local time = os.clock()
	local target = players[rng:NextInteger(1, #players)]
	local _, position = bodyOf(target)
	local spot: Vector3
	if
		position
		and time >= (pausedUntil[target] or 0)
		and rng:NextNumber() < Config.LIGHTNING_NEAR_CHANCE
	then
		pausedUntil[target] = time + Config.LIGHTNING_PLAYER_PAUSE
		spot = around(flat(position), rng:NextNumber(0, Config.LIGHTNING_NEAR_RANGE))
	else
		local centre = if position then flat(position) else Vector3.zero
		spot = around(centre, math.sqrt(rng:NextNumber()) * VIEW_RANGE)
	end
	if spot.Magnitude > ElectroMap.RADIUS - EDGE then
		return nil
	end
	-- The marked circle must not reach under the shield, and the big machines are lightning rods.
	if ElectroMap.isSafe(spot, Config.LIGHTNING_RADIUS) or ElectroMap.isBlocked(spot) then
		return nil
	end
	return spot
end

local function strike(spot: Vector3)
	for _, player in visitors() do
		local humanoid, position = bodyOf(player)
		if
			humanoid
			and position
			and (flat(position) - spot).Magnitude <= Config.LIGHTNING_RADIUS
		then
			humanoid:TakeDamage(humanoid.MaxHealth * Config.LIGHTNING_DAMAGE_SHARE)
			PlayerState.notify(player, "Vom Blitz getroffen! Du verlierst 25 % Leben.", "Bad")
		end
	end
end

function Lightning.start()
	Players.PlayerRemoving:Connect(function(player)
		pausedUntil[player] = nil
	end)
	while true do
		task.wait(Config.LIGHTNING_INTERVAL)
		local players = visitors()
		local spot = if #players > 0 then pickSpot(players) else nil
		if spot then
			local ground = spot + Vector3.new(0, ElectroMap.heightAt(spot), 0)
			local strikeAt = Workspace:GetServerTimeNow() + Config.LIGHTNING_WARNING_SECONDS
			for _, player in players do
				Net.event("Lightning"):FireClient(player, ElectroMap.ORIGIN + ground, strikeAt)
			end
			task.delay(Config.LIGHTNING_WARNING_SECONDS, strike, spot)
		end
	end
end

return Lightning
