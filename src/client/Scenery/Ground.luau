--!strict
-- The ground of a planet: slabs of stones with real joints, made in Blender (tools/worlds/ground.py),
-- laid over the plain disc that the server has built. The stones end where the disc ends at the top,
-- so nobody sinks in, and paths and water lie on them. Only for the eye.

local Cliffs = require(script.Parent.Cliffs)
local Contract =
	require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Contract"))
local Blocks = require(script.Parent.Blocks)
local Models = require(script.Parent.Models)

type Place = Cliffs.Place

local Ground = {}

local SIZE, SMALL = 48, 16 -- as in tools/worlds/ground.py
local USUAL = 3
local INSIDE = 10 -- the cliffs stand this far on the disc
local BEHIND = 18 -- and hide the ground this far outside of it
Ground.PICTURE = 17
local PICTURE, PICTURE_ROOM = Ground.PICTURE, 95 -- radius of a large picture, distance between two of them
local PICTURES = 9
local SINK = 0.08 -- paths and water begin a little above the disc, pictures must stay below them
local EDGE_SINK = 0.11 -- the small slabs at the edge do not meet the joints
local FLAT = 4 -- paths, water and fields are wider than this
local PER_FRAME = 24
-- What the slabs feel like; where nothing stands here they are smooth.
local STRUCTURE: { [string]: Enum.Material } = {
	magma = Enum.Material.Slate,
	desert = Enum.Material.Sand,
	jungle = Enum.Material.Slate,
	horror = Enum.Material.Slate,
	medieval = Enum.Material.Slate,
	shadow = Enum.Material.Slate,
	dino = Enum.Material.Slate,
	ice = Enum.Material.Snow,
	electro = Enum.Material.Metal,
}

-- The disc that carries the planet.
function Ground.floorOf(place: Place): BasePart?
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = place.params.FilterDescendantsInstances
	for _, hit in workspace:GetPartBoundsInRadius(place.origin - Vector3.yAxis * 2, 1, params) do
		if math.min(hit.Size.Y, hit.Size.Z) >= place.radius * 1.8 then
			return hit
		end
	end
	return nil
end

-- Paths, water and fields: rays do not meet them.
local function flatParts(place: Place): { BasePart }
	local found: { BasePart } = {}
	for _, thing in place.landscape:GetDescendants() do
		if
			thing:IsA("BasePart")
			and not thing.CanQuery
			and thing.Name ~= Contract.GROUND_PATCH
			and math.abs(thing.Position.Y - place.origin.Y) < 1.5
			and math.max(thing.Size.X, thing.Size.Y, thing.Size.Z) > FLAT
		then
			table.insert(found, thing)
		end
	end
	return found
end

-- Nothing at all stands or lies here.
local function isBare(place: Place, floor: BasePart, flats: { BasePart }, at: Vector3): boolean
	for ring = 0, 2 do
		for i = 1, if ring == 0 then 1 else 8 do
			local angle = i / 8 * math.pi * 2
			local way = Vector3.new(math.cos(angle), 0, math.sin(angle)) * ring * PICTURE / 2
			local hit =
				workspace:Raycast(at + way + Vector3.yAxis * 60, Vector3.yAxis * -70, place.params)
			if not hit or hit.Instance ~= floor then
				return false
			end
		end
	end
	for _, part in flats do
		local seen = part.CFrame:PointToObjectSpace(at)
		local half = part.Size / 2
		if (seen - seen:Max(-half):Min(half)).Magnitude < PICTURE then
			return false
		end
	end
	return true
end

local function hide(floor: BasePart, landscape: Instance, folder: Instance)
	local hidden: { BasePart } = { floor }
	for _, thing in landscape:GetDescendants() do
		if thing:IsA("BasePart") and thing.Name == Contract.GROUND_PATCH then
			table.insert(hidden, thing)
		end
	end
	for _, part in hidden do
		part.LocalTransparencyModifier = 1
	end
	folder.Destroying:Once(function()
		for _, part in hidden do
			part.LocalTransparencyModifier = 0
		end
	end)
end

-- Yields. Returns the middles of the large pictures; nil if this planet has no slabs, then it keeps
-- the plain disc.
function Ground.build(place: Place): { Vector3 }?
	local floor = Ground.floorOf(place)
	if not floor or not Models.has(`{place.id}_ground1`) then
		return nil
	end
	local usual: { Blocks.Shape } = {}
	for i = 1, USUAL do
		usual[i] = Models.get(`{place.id}_ground{i}`) :: Blocks.Shape
	end
	local picture = Models.get(`{place.id}_groundx`) :: Blocks.Shape
	local small = Models.get(`{place.id}_groundr`) :: Blocks.Shape
	if not place.alive() then
		return nil
	end

	local rng = Random.new(23)
	local laid = 0
	local function lay(shape: Blocks.Shape, offset: Vector3, turns: number)
		local foot = CFrame.new(place.origin + offset - Vector3.yAxis * SINK)
			* CFrame.Angles(0, turns * math.pi / 2, 0)
		local slab = Blocks.place(shape, place.folder, foot, Vector3.one)
		slab.Name = "Ground"
		slab.Material = STRUCTURE[place.id] or slab.Material
		laid += 1
		if laid % PER_FRAME == 0 then
			task.wait()
		end
	end

	-- Large slabs wherever they end behind the cliffs, small ones along the edge.
	local function reach(x: number, z: number, half: number): (number, number)
		local near =
			Vector2.new(math.max(math.abs(x) - half, 0), math.max(math.abs(z) - half, 0)).Magnitude
		local far = Vector2.new(math.abs(x) + half, math.abs(z) + half).Magnitude
		return near, far
	end
	local cells: { Vector3 } = {}
	local many = math.ceil(place.radius / SIZE)
	for i = -many, many do
		for k = -many, many do
			table.insert(cells, Vector3.new(i, 0, k) * SIZE)
		end
	end
	rng:Shuffle(cells)
	local pictures: { Vector3 } = {}
	local flats = flatParts(place)
	for _, at in cells do
		if not place.alive() then
			return nil
		end
		local near, far = reach(at.X, at.Z, SIZE / 2)
		if near > place.radius - INSIDE then
			continue
		elseif far <= place.radius + BEHIND then
			local free = #pictures < PICTURES
			for _, other in pictures do
				free = free and (other - at).Magnitude > PICTURE_ROOM
			end
			if free and isBare(place, floor, flats, place.origin + at) then
				table.insert(pictures, at)
				lay(picture, at, 0) -- upright for those who come from the landing pad
			else
				lay(usual[rng:NextInteger(1, USUAL)], at, rng:NextInteger(0, 3))
			end
			continue
		end
		for x = -1, 1 do
			for z = -1, 1 do
				local spot = at + Vector3.new(x, 0, z) * SMALL
				if reach(spot.X, spot.Z, SMALL / 2) <= place.radius - INSIDE then
					lay(small, spot - Vector3.yAxis * (EDGE_SINK - SINK), rng:NextInteger(0, 3))
				end
			end
		end
	end
	hide(floor, place.landscape, place.folder)
	return pictures
end

return table.freeze(Ground)
