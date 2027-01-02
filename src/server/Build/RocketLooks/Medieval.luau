--!strict
-- Level 8: a castle that flies. Four round towers burn as boosters, battlements and a keep with a
-- red roof form the nose, and a green dragon has coiled itself around everything.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, engine, fang, cone = Parts.out, Parts.disc, Parts.engine, Parts.fang, Parts.cone
local rgb = Color3.fromRGB

local STONE = rgb(158, 160, 172)
local WALL = rgb(118, 120, 136)
local RED = rgb(204, 40, 48)
local BLUE = rgb(44, 82, 210)
local GOLD = rgb(242, 190, 70)
local WOOD = rgb(112, 74, 44)
local DRAGON = rgb(38, 150, 74)
local BELLY = rgb(236, 200, 96)
local SAIL = rgb(214, 82, 40)
local LIT = rgb(255, 205, 96)
local COBBLE = Enum.Material.Cobblestone
local PLAIN = Enum.Material.SmoothPlastic
local TILES = Enum.Material.Slate
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local function merlons(yard: Yard, y: number, radius: number, count: number, size: Vector3)
	for i = 1, count do
		Kit.part(yard.model, size, out(yard, 360 / count * i, radius, y), STONE, COBBLE)
	end
end

local function flag(yard: Yard, foot: Vector3, height: number, length: number, color: Color3)
	local top = foot + Vector3.new(0, height, 0)
	Kit.beam(yard.model, foot, top, 0.2, GOLD, METAL)
	local side = yard.frame.RightVector * length
	Parts.web(yard, top, top - Vector3.new(0, height * 0.6, 0), top + side, 0.15, color, PLAIN)
end

local function keep(yard: Yard)
	local model, frame = yard.model, yard.frame
	disc(yard, 20.2, 4.6, 1.3, WALL, COBBLE)
	disc(yard, 19.4, 4.1, 0.35, yard.color, NEON)
	merlons(yard, 21.5, 4.2, 10, Vector3.new(1.4, 1.4, 0.8))
	disc(yard, 24.2, 2.7, 7.4, STONE, COBBLE)
	for i = 0, 3 do
		Kit.neon(model, Vector3.new(0.6, 2, 0.3), out(yard, 45 + 90 * i, 2.7, 25), LIT)
	end
	disc(yard, 28.2, 3.3, 0.9, WALL, COBBLE)
	merlons(yard, 29.1, 2.9, 7, Vector3.new(1.2, 1, 0.7))
	cone(yard, frame * CFrame.new(0, 28.6, 0), 2.6, 5.2, 6, RED, TILES)
	flag(yard, frame * Vector3.new(0, 33.4, 0), 2.8, 3.4, BLUE)
	Kit.light(
		Kit.ellipsoid(model, Vector3.one * 0.9, frame * CFrame.new(0, 33.7, 0), LIT, NEON),
		LIT,
		28,
		1.6
	)
end

local function tower(yard: Yard, turn: number, roof: Color3)
	local axis = out(yard, turn, 4.4, 0)
	local function up(y: number): Vector3
		return axis * Vector3.new(0, y, 0)
	end
	Kit.disc(yard.model, 1.2, 8.6, up(6.4), STONE, COBBLE).Name = Parts.SOLID
	Kit.disc(yard.model, 1.32, 0.4, up(3.2), GOLD, METAL)
	Kit.disc(yard.model, 1.45, 0.8, up(10.8), WALL, COBBLE)
	Kit.neon(yard.model, Vector3.new(0.45, 1.7, 0.2), axis * CFrame.new(0, 7.4, -1.2), LIT)
	cone(yard, axis * CFrame.new(0, 11.2, 0), 1.4, 3.6, 5, roof, TILES)
	Kit.disc(yard.model, 0.2, 0.8, up(15), GOLD, METAL)
	engine(yard, up(1.1), 1.05, 0.5, 2)
end

-- Wall that carries the castle, with a coat of arms on its end.
local function wall(yard: Yard, turn: number)
	local model = yard.model
	Kit.wedge(model, Vector3.new(1.2, 6.4, 5), out(yard, turn, 5.8, 9), WALL, COBBLE).Name =
		Parts.SOLID
	local low = Kit.part(model, Vector3.new(1.2, 5, 5), out(yard, turn, 5.8, 3.3), STONE, COBBLE)
	low.Name = Parts.SOLID
	Kit.part(model, Vector3.new(1.7, 0.7, 5.3), out(yard, turn, 5.8, 0.95), WALL, COBBLE)
	local shield = out(yard, turn, 8.5, 4)
	Kit.part(model, Vector3.new(2.2, 1.8, 0.35), shield * CFrame.new(0, 0.6, 0), BLUE, PLAIN)
	local point = shield * CFrame.new(0, -0.3, 0) * CFrame.Angles(math.pi, math.rad(90), 0)
	fang(yard, point, 0.35, 2.2, 1.7, RED, PLAIN)
	Kit.part(model, Vector3.new(0.4, 3, 0.5), shield, GOLD, METAL)
	Kit.part(model, Vector3.new(2.2, 0.4, 0.5), shield * CFrame.new(0, 0.5, 0), GOLD, METAL)
end

-- Its tail begins at the back, the neck rises beside the keep and looks over the hatch.
local function dragon(yard: Yard)
	local model = yard.model
	local count = 11
	local points: { Vector3 } = {}
	for i = 0, count do
		local share = i / count
		-- Not over the cockpit: it turns back before it.
		table.insert(points, out(yard, 38 + 290 * share, 4.25, 15 + 4 * share).Position)
	end
	table.insert(points, out(yard, 338, 5.4, 21.4).Position)
	table.insert(points, out(yard, 346, 5.9, 24).Position)
	table.insert(points, out(yard, 354, 5, 26.2).Position)
	for i = 1, #points - 1 do
		local thick = math.min(0.55 + i * 0.13, 1.5)
		local from, to = points[i], points[i + 1]
		local over = (to - from).Unit * thick * 0.2
		Kit.beam(model, from - over, to + over, thick, DRAGON, PLAIN)
		if i % 2 == 0 then
			local spike = CFrame.lookAt((from + to) / 2, to) * CFrame.new(0, thick * 0.4, 0)
			fang(yard, spike, 0.3, thick, 0.7 + thick * 0.4, BELLY, PLAIN)
		end
	end
	local head = out(yard, 0, 6, 27)
	local function piece(size: Vector3, x: number, y: number, z: number, tint: Color3): Part
		return Kit.part(model, size, head * CFrame.new(x, y, -z), tint, PLAIN)
	end
	piece(Vector3.new(2.3, 1.8, 2.4), 0, 0, 0, DRAGON)
	piece(Vector3.new(1.7, 0.8, 1.9), 0, 0, 2, DRAGON)
	piece(Vector3.new(1.5, 0.4, 2), 0, -1, 1.7, BELLY)
	piece(Vector3.new(1.1, 0.3, 1.3), 0, -0.6, 2, LIT).Material = NEON
	for _, side in { -1, 1 } do
		local eye = head * CFrame.new(side * 1.05, 0.4, -0.75)
		Kit.neon(model, Vector3.new(0.35, 0.5, 0.7), eye, rgb(255, 80, 40))
		Parts.horn(yard, {
			head * Vector3.new(side * 0.8, 0.8, 0.8),
			head * Vector3.new(side * 1.4, 2, 1.8),
			head * Vector3.new(side * 1.2, 3.4, 2.1),
		}, 0.6, 0.35, BELLY, PLAIN)
		piece(Vector3.new(0.4, 0.4, 0.4), side * 0.5, 0.5, 2.7, BELLY)
	end
end

local function sail(yard: Yard, turn: number)
	local function at(radius: number, y: number): Vector3
		return out(yard, turn, radius, y).Position
	end
	local root, elbow = at(4.3, 18.6), at(6.6, 27)
	local tips = { at(9.2, 24.6), at(9.1, 20.2), at(7.2, 16.8) }
	Kit.beam(yard.model, root, elbow, 0.7, DRAGON, PLAIN)
	for i, tip in tips do
		Kit.beam(yard.model, elbow, tip, 0.4, DRAGON, PLAIN)
		Parts.web(yard, elbow, tip, tips[i + 1] or root, 0.2, SAIL, Enum.Material.Fabric)
	end
	fang(yard, CFrame.new(elbow) * yard.frame.Rotation, 0.4, 0.8, 1.8, BELLY, PLAIN)
end

return function(yard: Yard)
	local model = yard.model
	Parts.skirt(yard, WALL, LIT, COBBLE)
	keep(yard)
	for i = 0, 3 do
		tower(yard, 45 + 90 * i, if i % 2 == 0 then BLUE else RED)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)
	for turn = 90, 270, 90 do
		wall(yard, turn)
	end
	dragon(yard)
	sail(yard, 90)
	sail(yard, 270)

	-- Oriel with a pointed window of coloured glass.
	local oriel = out(yard, 0, 3.7, 14)
	Kit.part(model, Vector3.new(3.8, 5, 1.8), oriel, WALL, COBBLE)
	for i, tint in { RED, LIT, BLUE } do
		local pane = oriel * CFrame.new((i - 2) * 0.95, 0.1 + (i % 2) * -0.4, -0.82)
		Kit.neon(model, Vector3.new(0.75, 3.6 - i % 2 * 0.8, 0.3), pane, tint)
	end
	local roof = oriel * CFrame.new(0, 2.5, 0) * CFrame.Angles(0, math.rad(90), 0)
	fang(yard, roof, 2.2, 4.4, 2.2, BLUE, TILES)
	Kit.part(
		model,
		Vector3.new(4.1, 0.5, 2.1),
		oriel * CFrame.new(0, -2.6, 0),
		WOOD,
		Enum.Material.WoodPlanks
	)
end
