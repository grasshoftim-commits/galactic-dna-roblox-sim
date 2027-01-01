--!strict
-- What the jungle and the dinosaur planet have in common: rocks, leaves, hills and free spots for
-- small things.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local MapKit = require(ReplicatedStorage.Shared.Util.MapKit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local WildShapes = {}

local GRASS = Enum.Material.LeafyGrass

local ghost, up = DesertShapes.ghost, DesertShapes.up
WildShapes.ghost = ghost
WildShapes.up = up
WildShapes.spike = DesertShapes.pyramid

-- Finds free places for small things, at least `gap` apart; nil if there is no room left.
export type Spot = (gap: number) -> Vector3?
function WildShapes.scatter(map: MapKit.Map, rng: Random): Spot
	local taken: { Vector3 } = {}
	return function(gap)
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (map.RADIUS - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = map.isFree(offset, gap * 0.3)
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return map.ORIGIN + offset
			end
		end
		return nil
	end
end

-- Spots of another ground; each a little higher than the last, so that none of them flicker.
function WildShapes.patches(
	root: Instance,
	map: MapKit.Map,
	rng: Random,
	count: number,
	kinds: { { tint: Color3, material: Enum.Material } }
)
	local spot = WildShapes.scatter(map, rng)
	for i = 1, count do
		local at = spot(26)
		if at then
			local kind = kinds[i % #kinds + 1]
			local radius = rng:NextNumber(9, 21)
			local y = -0.03 + i * 0.002
			ghost(Kit.disc(root, radius, 0.1, up(at, y), kind.tint, kind.material)).Name =
				Contract.GROUND_PATCH
		end
	end
end

-- `tints` run from the lowest layer to the highest one.
function WildShapes.hill(
	root: Instance,
	map: MapKit.Map,
	hill: PlanetMap.Hill,
	tints: { Color3 },
	material: Enum.Material,
	world: string -- its things begin with this name, see Kit.look
)
	for layer = 1, hill.layers do
		local foot = up(map.ORIGIN + hill.at, (layer - 1) * PlanetMap.HILL_STEP)
		local tint = tints[math.min(layer, #tints)]
		local radius = PlanetMap.layerRadius(hill, layer)
		local frame = CFrame.new(foot) * CFrame.Angles(0, layer * 1.3, 0)
		local group =
			Kit.look(root, `{world}_step`, frame, Vector3.new(radius / 20, 1, radius / 20))
		local middle = up(foot, PlanetMap.HILL_STEP / 2)
		Kit.disc(group, radius, PlanetMap.HILL_STEP, middle, tint, material)
	end
end

-- Flat bar between two points, as wide as a leaf or a plank.
function WildShapes.blade(
	root: Instance,
	from: Vector3,
	to: Vector3,
	width: number,
	thick: number,
	tint: Color3,
	material: Enum.Material?
): Part
	local p = Kit.beam(root, from, to, thick, tint, material or GRASS)
	p.Size = Vector3.new(width, thick, p.Size.Z)
	ghost(p)
	return p
end

-- Leaves that rise and hang down again around a point.
function WildShapes.fronds(
	root: Instance,
	frame: CFrame,
	count: number,
	long: number,
	rise: number,
	tints: { Color3 }
)
	for i = 1, count do
		local out = frame * CFrame.Angles(0, i / count * math.pi * 2, 0)
		local reach = long * (if i % 2 == 0 then 0.86 else 1)
		local bend = out * Vector3.new(0, rise, -reach * 0.5)
		local tip = out * Vector3.new(0, -rise * 0.5, -reach)
		local tint = tints[i % #tints + 1]
		WildShapes.blade(root, frame.Position, bend, long * 0.2, 0.4, tint)
		WildShapes.blade(root, bend, tip, long * 0.13, 0.35, tint)
	end
end

-- Fern on the ground, one piece for every leaf.
function WildShapes.fern(
	root: Instance,
	foot: Vector3,
	size: number,
	turn: number,
	count: number,
	tints: { Color3 }
)
	for i = 1, count do
		local out = CFrame.new(foot) * CFrame.Angles(0, turn + i / count * math.pi * 2, 0)
		local tip = out * Vector3.new(0, size * (0.45 + i % 2 * 0.3), -size)
		WildShapes.blade(root, up(foot, 0.2), tip, size * 0.34, 0.35, tints[i % #tints + 1])
	end
end

-- Rock from three blocks that lean against each other, about `size` wide.
function WildShapes.rock(
	root: Instance,
	foot: Vector3,
	size: number,
	height: number,
	turn: number,
	tints: { Color3 },
	material: Enum.Material
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local main = Vector3.new(size * 0.66, height, size * 0.6)
	local first = frame * CFrame.new(0, height * 0.42, 0) * CFrame.Angles(0.08, 0, 0.1)
	Kit.part(root, main, first, tints[1], material)
	for i, side in { -1, 1 } do
		local tall = height * (if i == 1 then 0.62 else 0.44)
		local at = frame
			* CFrame.new(side * size * 0.32, tall * 0.4, side * size * 0.14)
			* CFrame.Angles(side * 0.1, side * 0.6, side * -0.18)
		local bulk = Vector3.new(size * 0.5, tall, size * 0.54)
		Kit.part(root, bulk, at, tints[i % #tints + 1], material)
	end
end

-- Ring of slopes around the middle of `frame`, like a layer of a cone with flat sides.
function WildShapes.slopes(
	root: Instance,
	frame: CFrame,
	count: number,
	low: number, -- radius at the bottom
	high: number, -- and at the top
	height: number,
	paint: (index: number) -> (Color3?, number) -- nil leaves a gap; and how much it sticks out
)
	for i = 1, count do
		local tint, extra = paint(i)
		if tint then
			local foot = low + extra
			local width = 2 * foot * math.tan(math.pi / count) + 1
			local at = frame
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, height / 2, -(foot + high) / 2)
			local size = Vector3.new(width, height, foot - high)
			Kit.wedge(root, size, at, tint, Enum.Material.Slate)
		end
	end
end

-- Bowl of fire on a pillar.
function WildShapes.torch(
	parent: Instance,
	foot: Vector3,
	height: number,
	stone: Color3,
	flame: Color3,
	tip: Color3,
	world: string
)
	local slate = Enum.Material.Slate
	local root = Kit.look(parent, `{world}_torch`, CFrame.new(foot), Vector3.new(1, height / 15, 1))
	Kit.part(root, Vector3.new(5, 1.6, 5), CFrame.new(up(foot, 0.8)), stone, slate)
	Kit.part(root, Vector3.new(2.8, height, 2.8), CFrame.new(up(foot, height / 2)), stone, slate)
	Kit.disc(root, 3.2, 1.6, up(foot, height), stone, slate)
	local fire = ghost(Kit.disc(root, 2.6, 0.4, up(foot, height + 0.9), flame, Enum.Material.Neon))
	Kit.emitter(fire, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 18,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(6, 10),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Right,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(4.6, 0.4),
		Color = ColorSequence.new(tip, flame),
	})
	Kit.light(fire, flame, 40, 2)
end

return table.freeze(WildShapes)
