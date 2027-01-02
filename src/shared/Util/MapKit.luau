--!strict
-- What the maps of the later planets have in common. A map only lists where its large things are;
-- the questions of server and clients (is it blocked, how high is the ground) are answered here.
-- All positions are offsets from `origin`, the landing zone lies towards +Z.

local PlanetMap = require(script.Parent.PlanetMap)

local MapKit = {}

export type Circle = { at: Vector3, radius: number }
export type Spec = {
	origin: Vector3,
	radius: number,
	landmark: Circle, -- opposite the landing zone; creatures stay outside
	solids: { Circle }, -- everything nobody can walk through
	hills: { PlanetMap.Hill },
	soft: { Circle }?, -- ponds, fog, paths: walkable, but no decoration on them
	-- Where things are thrown from: monkeys, archers, Zeus. Height included.
	throwers: { Vector3 }?,
}
export type Map = {
	ORIGIN: Vector3,
	RADIUS: number,
	LANDING: Vector3,
	SAFE_CENTRE: Vector3,
	SAFE_RADIUS: number,
	LANDMARK: Circle,
	SOLIDS: { Circle },
	HILLS: { PlanetMap.Hill },
	SOFT: { Circle },
	THROWERS: { Vector3 },
	isBlocked: (offset: Vector3, margin: number?) -> boolean,
	heightAt: (offset: Vector3) -> number,
	isSafe: (offset: Vector3, margin: number?) -> boolean,
	isFree: (offset: Vector3, margin: number) -> boolean,
}

local SAFE_RADIUS = 46

function MapKit.v(x: number, z: number): Vector3
	return Vector3.new(x, 0, z)
end

local function flat(offset: Vector3): Vector3
	return Vector3.new(offset.X, 0, offset.Z)
end

local function touches(list: { any }, point: Vector3, margin: number): boolean
	for _, circle in list do
		if (point - circle.at).Magnitude <= circle.radius + margin then
			return true
		end
	end
	return false
end

function MapKit.new(spec: Spec): Map
	local landing = Vector3.new(0, 0, spec.radius - 50)
	local centre = landing + Vector3.new(0, 0, 12) -- middle of all rocket pads
	local soft = spec.soft or {}

	-- Does something solid stand at this spot, or closer than `margin`?
	local function isBlocked(offset: Vector3, margin: number?): boolean
		local point, extra = flat(offset), margin or 0
		return (point - spec.landmark.at).Magnitude <= spec.landmark.radius + extra
			or touches(spec.solids, point, extra)
	end
	-- In the empty zone around the rockets?
	local function isSafe(offset: Vector3, margin: number?): boolean
		return (flat(offset) - centre).Magnitude <= SAFE_RADIUS + (margin or 0)
	end

	return {
		ORIGIN = spec.origin,
		RADIUS = spec.radius,
		LANDING = landing,
		SAFE_CENTRE = centre,
		SAFE_RADIUS = SAFE_RADIUS,
		LANDMARK = spec.landmark,
		SOLIDS = spec.solids,
		HILLS = spec.hills,
		SOFT = soft,
		THROWERS = spec.throwers or {},
		isBlocked = isBlocked,
		-- Height of the ground above the plateau.
		heightAt = function(offset: Vector3): number
			return PlanetMap.hillHeight(spec.hills, flat(offset))
		end,
		isSafe = isSafe,
		-- Room for decoration, with `margin` studs to spare.
		isFree = function(offset: Vector3, margin: number): boolean
			local point = flat(offset)
			return not isSafe(point, margin + 6)
				and not isBlocked(point, margin)
				and not touches(soft, point, margin)
				and not touches(spec.hills, point, margin)
		end,
	}
end

return table.freeze(MapKit)
