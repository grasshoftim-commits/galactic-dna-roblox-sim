--!strict
-- The ways of the rolling pumpkins and the sand tornados. Every way is a closed loop between the
-- solid things of a planet, and where something is depends on the server time alone: the server
-- asks who gets hit, every client draws it smoothly, and nothing has to be sent.

local Hazards = require(script.Parent.Parent.Hazards)
local Planets = require(script.Parent.Parent.Planets)

type Path = { points: { Vector3 }, starts: { number }, length: number }

local CORNERS = 7
local TRIES = 90
local EDGE = 26 -- away from the rim of the planet
local SHORTEST, LONGEST = 45, 150 -- of one straight piece
local ROUNDING = 9 -- studs before and after a corner in which it is cut

local RoverPaths = {}

local cache: { [string]: { Path } } = {}

local function clear(planet: Planets.Planet, from: Vector3, to: Vector3, room: number): boolean
	local steps = math.ceil((to - from).Magnitude / 4)
	for i = 0, steps do
		local spot = from:Lerp(to, i / math.max(steps, 1))
		if
			spot.Magnitude > planet.radius - EDGE
			or planet.isBlocked(spot, room)
			or Planets.outsideSafeZone(planet, planet.origin + spot) < room + 4
		then
			return false
		end
	end
	return true
end

local function build(planet: Planets.Planet, seed: number, room: number): Path
	local random = Random.new(seed)
	local function anywhere(): Vector3
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = math.sqrt(random:NextNumber()) * (planet.radius - EDGE)
		return Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
	end

	local first = Vector3.zero
	for _ = 1, 200 do
		local spot = anywhere()
		if clear(planet, spot, spot, room + 6) then
			first = spot
			break
		end
	end
	local points = { first }
	for _ = 2, CORNERS do
		local last = points[#points]
		for _ = 1, TRIES do
			local angle = random:NextNumber(0, math.pi * 2)
			local distance = random:NextNumber(SHORTEST, LONGEST)
			local spot = last + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
			if clear(planet, last, spot, room) then
				table.insert(points, spot)
				break
			end
		end
	end
	-- Without a free way back to the start it returns the way it came.
	if #points > 1 and not clear(planet, points[#points], first, room) then
		for i = #points - 1, 2, -1 do
			table.insert(points, points[i])
		end
	end
	table.insert(points, first)

	local starts, length = { 0 }, 0
	for i = 2, #points do
		length += (points[i] - points[i - 1]).Magnitude
		table.insert(starts, length)
	end
	return { points = points, starts = starts, length = math.max(length, 1) }
end

local function along(path: Path, distance: number): Vector3
	local rest = distance % path.length
	for i = #path.points - 1, 1, -1 do
		if rest >= path.starts[i] then
			local from, to = path.points[i], path.points[i + 1]
			local gap = (to - from).Magnitude
			return if gap > 0
				then from:Lerp(to, math.min((rest - path.starts[i]) / gap, 1))
				else from
		end
	end
	return path.points[1]
end

-- All ways of a planet, always the same ones.
function RoverPaths.of(planetId: string): { Path }
	local known = cache[planetId]
	if known then
		return known
	end
	local list: { Path } = {}
	local planet, rover = Planets.find(planetId), Hazards.ROVERS[planetId]
	if planet and rover then
		for index = 1, rover.count do
			table.insert(list, build(planet, index * 71 + planet.rocketLevel, rover.radius + 2))
		end
	end
	cache[planetId] = list
	return list
end

-- Where it is on the ground, as an offset from the planet, how far it has come and where it goes.
function RoverPaths.at(planetId: string, index: number, time: number): (Vector3, number, Vector3)
	local planet, rover = Planets.find(planetId), Hazards.ROVERS[planetId]
	local path = RoverPaths.of(planetId)[index]
	if not planet or not rover or not path then
		return Vector3.zero, 0, Vector3.zAxis
	end
	local distance = time * rover.speed % path.length
	-- The mean of a few places on the way rounds the corners and the steps of the hills.
	local spot, height = Vector3.zero, 0
	for i = -2, 2 do
		local sample = along(path, distance + i * ROUNDING / 2)
		spot += sample / 5
		height += planet.heightAt(sample) / 5
	end
	local way = along(path, distance + ROUNDING) - along(path, distance - ROUNDING)
	return spot + Vector3.new(0, height, 0),
		distance,
		if way.Magnitude > 0.1 then way.Unit else Vector3.zAxis
end

return RoverPaths
