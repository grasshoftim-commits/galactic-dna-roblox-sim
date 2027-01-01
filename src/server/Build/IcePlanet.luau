--!strict
-- The ice age planet: a white plateau between glacier cliffs, with giant ice spikes, arches,
-- frozen lakes, snowy pines and what is left of the mammoths. IceMap decides where the large
-- things are, small ones are scattered around them. IceFortress adds the landmark. Snow and the
-- northern lights are drawn by the clients, see SnowFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local IceCamp = require(script.Parent.IceCamp)
local IceFortress = require(script.Parent.IceFortress)
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local IceShapes = require(script.Parent.IceShapes)
local IceWonders = require(script.Parent.IceWonders)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local IcePlanet = {}

local GROUND = Color3.fromRGB(222, 234, 250)
local SHADE = Color3.fromRGB(176, 204, 240)
local COLD = Color3.fromRGB(18, 78, 168)
local WARM = Color3.fromRGB(255, 170, 70)
local SNOW, PALE, ICE = IceShapes.SNOW, IceShapes.PALE, IceShapes.ICE
local DEEP, CYAN, VIOLET = IceShapes.DEEP, IceShapes.CYAN, IceShapes.VIOLET
local ROCK = IceShapes.ROCK

local GLACIER = Enum.Material.Glacier
local CLEAR = Enum.Material.Ice
local POWDER = Enum.Material.Snow
local SLATE = Enum.Material.Slate
local NEON = Enum.Material.Neon

local RIM_SEGMENTS = 48

local part, disc = Kit.part, Kit.disc
local ghost, up = IceShapes.ghost, IceShapes.up

-- Glacier cliffs with snow on top and peaks behind; none where the fortress stands.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = IceMap.ORIGIN, IceMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = Vector3.new(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - IceMap.FORTRESS.at).Magnitude > IceMap.FORTRESS.radius - 18 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local dark = i % 5 == 0
			local height = rng:NextNumber(22, 44)
			local tint = if dark then ROCK else ICE:Lerp(PALE, rng:NextNumber(0, 1))
			local cliff = turn
				* CFrame.new(0, height / 2 - 6, -(radius - 3))
				* CFrame.Angles(0, rng:NextNumber(-0.05, 0.05), 0)
			local front = Vector3.new(width, height, 16)
			part(root, front, cliff, tint, if dark then SLATE else GLACIER)
			local cap = cliff * CFrame.new(0, height / 2, 0)
			ghost(part(root, Vector3.new(width + 1, 3.4, 18), cap, SNOW, POWDER))

			local tall = rng:NextNumber(50, 84)
			local wall = turn * CFrame.new(rng:NextNumber(-6, 6), tall / 2 - 6, -(radius + 15))
			local shade = DEEP:Lerp(ICE, rng:NextNumber(0, 0.8))
			part(root, Vector3.new(width, tall, 22), wall, shade, GLACIER)
			if i % 3 == 0 then
				local peak = turn * CFrame.new(0, tall - 10, -(radius + 15))
				local lean =
					CFrame.Angles(0.04, rng:NextNumber(-0.4, 0.4), rng:NextNumber(-0.1, 0.1))
				local high = rng:NextNumber(46, 80)
				IceShapes.spike(
					Kit.look(root, "ice_peak", peak * lean, Vector3.new(1, high / 60, 1)),
					peak * lean,
					30,
					high,
					if i % 2 == 0 then PALE else SNOW,
					CLEAR
				)
			elseif i % 3 == 1 then
				-- A crack that glows from inside the glacier.
				local crack = cliff
					* CFrame.new(rng:NextNumber(-10, 10), 0, 8.1)
					* CFrame.Angles(0, 0, rng:NextNumber(-0.25, 0.25))
				local size = Vector3.new(0.9, height * 0.72, 0.4)
				ghost(part(root, size, crack, if i % 2 == 0 then CYAN else VIOLET, NEON))
			end
		end
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = IceMap.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local icy = (layer + index) % 3 == 0
		local tint = if icy then PALE else SHADE:Lerp(SNOW, layer / hill.layers)
		local foot = CFrame.new(up(at, y - PlanetMap.HILL_STEP / 2))
			* CFrame.Angles(0, layer * 1.3 + index, 0)
		local group = Kit.look(root, "ice_step", foot, Vector3.new(radius / 20, 1, radius / 20))
		disc(group, radius, PlanetMap.HILL_STEP, up(at, y), tint, if icy then GLACIER else POWDER)
	end
end

local function buildLake(root: Instance, lake: IceMap.Circle, rng: Random)
	local at = IceMap.ORIGIN + lake.at
	local wide = lake.radius / 20
	local edge = Kit.look(root, "ice_shelf", CFrame.new(at), Vector3.new(wide, 1, wide))
	ghost(disc(edge, lake.radius, 0.2, up(at, 0.02), SNOW, POWDER))
	ghost(disc(root, lake.radius * 0.94, 0.2, up(at, 0.06), DEEP, CLEAR))
	local sheet = ghost(disc(root, lake.radius * 0.86, 0.2, up(at, 0.1), ICE, CLEAR))
	sheet.Reflectance = 0.3
	local core = ghost(disc(root, lake.radius * 0.5, 0.2, up(at, 0.12), CYAN, NEON))
	core.Transparency = 0.75
	-- Cracks run in all directions from one spot.
	local start = Vector3.new(rng:NextNumber(-0.2, 0.2), 0, rng:NextNumber(-0.2, 0.2)) * lake.radius
	for i = 1, 5 do
		local angle = i / 5 * math.pi * 2 + rng:NextNumber(-0.4, 0.4)
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local a = up(at + start, 0.2)
		local b = a + out * lake.radius * rng:NextNumber(0.35, 0.62)
		local crack = ghost(Kit.beam(root, a, b, 0.5, SNOW))
		crack.Size = Vector3.new(0.5, 0.1, crack.Size.Z)
	end
end

-- Open water between two banks of ice. It is dark and smooth, so nobody takes it for a lake.
local function buildRiver(root: Instance, way: PlanetMap.River)
	local half = IceMap.RIVER_HALF
	for i = 2, #way.points do
		local from, to = way.points[i - 1], way.points[i]
		local length = (to - from).Magnitude
		local frame = CFrame.lookAt(IceMap.ORIGIN + (from + to) / 2, IceMap.ORIGIN + to)
		local bank = Vector3.new(half * 2 + 2.6, 0.2, length + 2.4)
		ghost(part(root, bank, frame * CFrame.new(0, 0.02, 0), PALE, CLEAR))
		local water = Vector3.new(half * 2, 0.2, length + 1.6)
		ghost(part(root, water, frame * CFrame.new(0, 0.07, 0), COLD, CLEAR)).Reflectance = 0.15
		local middle = Vector3.new(half * 0.7, 0.2, length + 0.8)
		ghost(part(root, middle, frame * CFrame.new(0, 0.1, 0), CYAN, NEON)).Transparency = 0.35
	end
end

local function buildIgloo(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "ice_igloo", frame, Vector3.one * height / 9)
	local dome = part(root, Vector3.one * height * 2, frame, SNOW, POWDER)
	dome.Shape = Enum.PartType.Ball
	for i = 1, 2 do
		local y = height * i * 0.33
		local radius = math.sqrt(height * height - y * y) + 0.12
		ghost(disc(root, radius, 0.4, up(frame.Position, y), SHADE, CLEAR))
	end
	local door = frame * CFrame.new(0, 0, -height * 0.92)
	local tunnel = door * CFrame.Angles(0, math.pi / 2, 0)
	Kit.tube(root, 5, 3.6, tunnel, PALE, POWDER)
	local light = ghost(Kit.tube(root, 5.2, 2.6, tunnel, WARM, NEON))
	Kit.light(light, WARM, 24, 1.6)
end

local function buildThing(root: Instance, thing: IceMap.Thing, index: number, rng: Random)
	local foot = IceMap.ORIGIN + thing.at
	local turn = math.rad(thing.turn)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	if IceCamp.thing(root, frame, thing) or IceWonders.thing(root, frame, thing) then
		return
	elseif thing.kind == "spikes" then
		local glow = if index % 2 == 0 then VIOLET else CYAN
		IceShapes.spikes(root, foot, thing.radius, thing.height, turn, glow)
	elseif thing.kind == "grove" then
		for i = 1, 4 do
			local angle = turn + i / 3 * math.pi * 2
			-- The last one stands in the middle and is the tallest.
			local out = if i == 4 then 0 else thing.radius * 0.62
			local at = foot + Vector3.new(math.sin(angle), 0, math.cos(angle)) * out
			local height = thing.height * (if i == 4 then 1.15 else rng:NextNumber(0.6, 0.85))
			IceShapes.pine(root, at, height, angle)
		end
	elseif thing.kind == "skeleton" then
		IceShapes.skeleton(root, frame, thing.height)
	elseif thing.kind == "frozen" then
		IceShapes.frozen(root, frame, thing.height)
	elseif thing.kind == "igloo" then
		buildIgloo(root, frame, thing.height)
	else
		IceShapes.brazier(root, foot, thing.height)
	end
end

local function buildSnowman(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "ice_snowman", frame)
	local function ball(size: number, y: number)
		local p = part(root, Vector3.one * size, frame * CFrame.new(0, y, 0), SNOW, POWDER)
		p.Shape = Enum.PartType.Ball
	end
	ball(5, 2)
	ball(3.6, 5.3)
	ball(2.6, 7.7)
	local coal = Color3.fromRGB(34, 38, 60)
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new(side * 0.5, 8.1, -1.15)
		ghost(Kit.ellipsoid(root, Vector3.one * 0.35, eye, coal))
		local shoulder = frame * Vector3.new(side * 1.6, 5.6, 0)
		ghost(Kit.beam(root, shoulder, frame * Vector3.new(side * 4, 7.2, 0), 0.3, coal))
	end
	local nose = frame * CFrame.new(0, 7.7, -1.8)
	ghost(part(root, Vector3.new(0.4, 0.4, 1.6), nose, WARM))
	local scarf = Color3.fromRGB(235, 60, 110)
	ghost(disc(root, 1.45, 0.6, frame * Vector3.new(0, 6.6, 0), scarf, Enum.Material.Fabric))
end

function IcePlanet.build(parent: Instance)
	local origin, radius = IceMap.ORIGIN, IceMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "IcePlanet"
	local rng = Random.new(31)
	local looks = Random.new(5) -- only turns the finished shapes
	local function look(name: string, at: CFrame, size: Vector3): Model
		local turn = CFrame.Angles(0, looks:NextNumber(0, math.pi * 2), 0)
		return Kit.look(root, `ice_{name}`, at * turn, size)
	end

	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = IceMap.isFree(offset, gap * 0.3)
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return origin + offset
			end
		end
		return nil
	end

	disc(root, radius, 6, origin - Vector3.new(0, 3, 0), GROUND, POWDER)
	-- Bare ice between the snow; each a little higher than the last, so that none of them flicker.
	for i = 1, 24 do
		local at = spot(26)
		if at then
			local tint = if i % 3 == 0 then PALE else SHADE:Lerp(GROUND, rng:NextNumber(0, 0.6))
			local material = if i % 3 == 0 then CLEAR else POWDER
			ghost(disc(root, rng:NextNumber(8, 19), 0.1, up(at, -0.03 + i * 0.002), tint, material)).Name =
				Contract.GROUND_PATCH
		end
	end
	table.clear(taken)

	buildRim(root, rng)
	IceFortress.build(root)
	IceCamp.build(root)
	for _, lake in IceMap.LAKES do
		buildLake(root, lake, rng)
	end
	for _, way in IceMap.RIVERS do
		buildRiver(root, way)
	end
	for index, hill in IceMap.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in IceMap.OBSTACLES do
		buildThing(root, thing, index, rng)
	end
	for _, arch in IceMap.ARCHES do
		IceShapes.arch(root, arch)
	end
	-- They wave at everybody who comes out of the rockets.
	for _, side in { -1, 1 } do
		local at = CFrame.new(origin + IceMap.LANDING + Vector3.new(side * 24, 0, -54))
		buildSnowman(root, at * CFrame.Angles(0, math.pi + side * 0.4, 0))
	end

	-- Small crystals that glow.
	for index = 1, 14 do
		local at = spot(26)
		if at then
			local glow = if index % 2 == 0 then VIOLET else CYAN
			local size3 = Vector3.one * looks:NextNumber(0.8, 1.4)
			local group = look("crystal", CFrame.new(at), size3)
			for i = 1, 3 do
				local height = rng:NextNumber(3, 8)
				local frame = CFrame.new(at)
					* CFrame.Angles(0, i / 3 * math.pi * 2, 0)
					* CFrame.Angles(-rng:NextNumber(0.15, 0.5), 0, 0)
					* CFrame.new(0, height * 0.4, 0)
				local size = Vector3.new(height * 0.22, height, height * 0.22)
				ghost(part(group, size, frame, glow, if i == 1 then NEON else CLEAR))
			end
		end
	end
	-- Snow that the wind has piled up.
	for _ = 1, 24 do
		local at = spot(18)
		if at then
			local size = Vector3.new(rng:NextNumber(12, 24), 2, rng:NextNumber(4, 8))
			local frame = CFrame.new(at) * CFrame.Angles(0, 0.6 + rng:NextNumber(-0.3, 0.3), 0)
			local scale = Vector3.new(size.X / 20, 1, size.Z / 6.5)
			ghost(
				Kit.ellipsoid(Kit.look(root, "ice_drift", frame, scale), size, frame, SNOW, POWDER)
			)
		end
	end
	for i = 1, 20 do
		local at = spot(14)
		if at then
			local size = rng:NextNumber(3, 7)
			local frame = CFrame.new(up(at, size * 0.2))
				* CFrame.Angles(rng:NextNumber(-0.5, 0.5), rng:NextNumber(0, 6), 0.3)
			local bulk = Vector3.new(size * 1.1, size * 0.9, size * 0.8)
			part(
				look("boulder", CFrame.new(at), Vector3.one * size / 6),
				bulk,
				frame,
				if i % 3 == 0 then ROCK else ICE,
				if i % 3 == 0 then SLATE else CLEAR
			)
		end
	end
	root.Parent = parent
end

return IcePlanet
