--!strict
-- What lies and grows on the ground of a planet: plates in shades of the ground, plants, stones and
-- lamp posts. Only where the bare ground is, never on paths, water or houses.

local Blocks = require(script.Parent.Blocks)
local Cliffs = require(script.Parent.Cliffs)
local Ground = require(script.Parent.Ground)
local Life = require(script.Parent.Life)
local Models = require(script.Parent.Models)
local Shapes = require(script.Parent.Shapes)

type Place = Cliffs.Place

local EDGE = 15 -- studs that stay free along the walls
local TRIES = 4 -- for every thing
local MORE = 1.5
local PER_FRAME = 30
local LAMPS = 20
local LAMP_ROOM = 38
local PATCHES = 2
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local WAY = 11 -- half the width of the way from the landing pad to the landmark

local Meadow = {}

local function isWay(offset: Vector3): boolean
	return math.abs(offset.X) < WAY
end

-- Yields between the pieces. Returns nothing before everything stands.
function Meadow.build(
	place: Place,
	life: Life.Life,
	lantern: Blocks.Shape,
	plants: { Blocks.Shape },
	pictures: { Vector3 }? -- in the ground, nothing grows there; nil if the ground is plain
)
	local theme, folder = place.theme, place.folder
	local floor = Ground.floorOf(place)
	if not floor then
		return
	end
	local rng = Random.new(97)

	local function onPicture(at: Vector3): boolean
		for _, picture in pictures or {} do
			local away = at - place.origin - picture
			if Vector2.new(away.X, away.Z).Magnitude < Ground.PICTURE then
				return true
			end
		end
		return false
	end
	local function spot(): (Vector3?, BasePart?)
		for _ = 1, TRIES do
			local angle = rng:NextNumber(0, math.pi * 2)
			local far = math.sqrt(rng:NextNumber()) * (place.radius - EDGE)
			local from = place.origin
				+ Vector3.new(math.cos(angle) * far, 120, math.sin(angle) * far)
			local hit = workspace:Raycast(from, Vector3.yAxis * -140, place.params)
			local on = hit and hit.Instance
			if
				hit
				and on
				and on:IsA("BasePart")
				and hit.Normal.Y > 0.98
				and on.Material == floor.Material
				and math.min(on.Size.Y, on.Size.Z) >= 12
				and hit.Position.Y < place.origin.Y + 14
				and not onPicture(hit.Position)
				and not isWay(hit.Position - place.origin)
			then
				return hit.Position, on
			end
		end
		return nil, nil
	end
	-- Room for something wide? All around must be the same ground.
	local function isEven(at: Vector3, on: BasePart, reach: number): boolean
		for i = 0, 3 do
			local way = CFrame.Angles(0, i * math.pi / 2 + 0.4, 0) * Vector3.new(reach, 6, 0)
			local hit = workspace:Raycast(at + way, Vector3.yAxis * -8, place.params)
			if not hit or hit.Instance ~= on then
				return false
			end
		end
		return true
	end

	local patches: { Blocks.Shape } = {}
	for i = 1, if pictures then 0 else PATCHES do
		patches[i] = Models.shape(`{place.id}_patch{i}`, Shapes.patch(i * 17))
	end
	for i = 1, if pictures then 0 else math.floor(theme.patches * place.share) do
		local at, on = spot()
		if at and on and isEven(at, on, 7) then
			local size = rng:NextNumber(0.8, 1.7)
			local foot = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
			local part =
				Blocks.place(patches[i % PATCHES + 1], folder, foot, Vector3.new(size, 0.8, size))
			local by = rng:NextNumber(-1, 1) * theme.plate
			part.Color = on.Color:Lerp(if by > 0 then WHITE else BLACK, math.abs(by) * 0.8)
			part.Material = on.Material
			part.Name = "Plates"
		end
		if i % PER_FRAME == 0 then
			task.wait()
			if not place.alive() then
				return
			end
		end
	end

	-- Plants stand together in groups of their kind.
	for index, prop in theme.props do
		local shape = plants[index]
		local count = math.floor(prop.count * MORE * place.share)
		local done = 0
		while done < count do
			local middle, on = spot()
			local group = rng:NextInteger(2, 6)
			done += group
			if not middle or not on then
				continue
			end
			for k = 1, group do
				local away = if k == 1 then 0 else rng:NextNumber(2, 6.5)
				local turn = CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
				local from = middle + turn * Vector3.new(away, 5, 0)
				local hit = workspace:Raycast(from, Vector3.yAxis * -9, place.params)
				if
					hit
					and hit.Instance == on
					and not isWay(hit.Position - place.origin)
					and not onPicture(hit.Position)
				then
					local size = prop.size * rng:NextNumber(0.9, 1.8)
					local foot = CFrame.new(hit.Position) * turn
					local part = Blocks.place(shape, folder, foot, Vector3.one * size)
					if prop.kind ~= "Pebbles" and prop.kind ~= "Crystal" and not shape.more then
						Life.sway(life, foot, part, shape.middle * size)
					end
				end
			end
			if done % 24 < 6 then
				task.wait()
				if not place.alive() then
					return
				end
			end
		end
	end

	local post = Models.shape(`{place.id}_post`, Shapes.post(theme))
	local lamps: { Vector3 } = {}
	for _ = 1, LAMPS * 6 do
		if #lamps >= math.ceil(LAMPS * place.share) then
			break
		end
		local at, on = spot()
		if at and on and isEven(at, on, 4) then
			local free = true
			for _, other in lamps do
				free = free and (other - at).Magnitude > LAMP_ROOM
			end
			if free then
				table.insert(lamps, at)
				-- They look to the middle, where the ways are.
				local foot = CFrame.lookAt(
					at,
					Vector3.new(place.origin.X, at.Y, place.origin.Z) + Vector3.xAxis
				)
				Blocks.place(post, folder, foot, Vector3.one).CastShadow = true
				Cliffs.hangLantern(place, life, lantern, foot * CFrame.new(Shapes.HOOK), true)
			end
		end
	end
end

return table.freeze(Meadow)
