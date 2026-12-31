--!strict
-- Level 5: an overgrown temple that flies. A stepped pyramid with a shrine carries a palm tree,
-- bamboo trunks burn as boosters, stone faces look out from under the vines.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, orb, engine, fang = Parts.out, Parts.disc, Parts.orb, Parts.engine, Parts.fang
local rgb = Color3.fromRGB

local STONE = rgb(150, 158, 132)
local OLD = rgb(104, 114, 92)
local MOSS = rgb(78, 150, 52)
local LEAF = rgb(52, 158, 58)
local FRESH = rgb(140, 210, 62)
local BAMBOO = rgb(122, 176, 62)
local NODE = rgb(76, 116, 44)
local WOOD = rgb(112, 76, 46)
local GOLD = rgb(240, 186, 66)
local GLOW = rgb(170, 255, 70)
local PINK = rgb(255, 90, 170)
local COBBLE = Enum.Material.Cobblestone
local GRASS = Enum.Material.Grass
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

-- Flat leaf from its stem to its tip.
local function leaf(yard: Yard, from: Vector3, to: Vector3, width: number, color: Color3)
	local size = Vector3.new(width, 0.2, (to - from).Magnitude + 0.2)
	Kit.part(yard.model, size, CFrame.lookAt((from + to) / 2, to), color, GRASS)
end

-- Pyramid of three steps, a shrine with a glowing idol and a golden roof.
local function temple(yard: Yard)
	local model, frame = yard.model, yard.frame
	local function block(width: number, height: number, y: number, color: Color3)
		local size = Vector3.new(width, height, width)
		Kit.part(model, size, frame * CFrame.new(0, y, 0), color, COBBLE)
	end
	for i, width in { 8.2, 6.8, 5.4 } do
		local y = 19.4 + i * 1.5
		block(width, 1.5, y, if i == 2 then OLD else STONE)
		local edge = Vector3.new(width + 0.3, 0.35, width + 0.3)
		Kit.part(model, edge, frame * CFrame.new(0, y + 0.72, 0), MOSS, GRASS)
		-- Stairs up to the shrine.
		local step = Vector3.new(2, 1.2, 0.8)
		Kit.part(model, step, frame * CFrame.new(0, y - 0.05, -width / 2 - 0.3), GOLD, METAL)
	end
	disc(yard, 19.75, 3.75, 0.3, yard.color, NEON)
	for x = -1, 1, 2 do
		for z = -1, 1, 2 do
			local at = frame * Vector3.new(x * 1.75, 26, z * 1.75)
			Kit.disc(model, 0.42, 2.8, at, STONE, COBBLE)
		end
	end
	local idol = Kit.neon(model, Vector3.new(1.5, 2.2, 1.5), frame * CFrame.new(0, 26, 0), GLOW)
	Kit.light(idol, GLOW, 26, 1.7)
	block(5, 0.7, 27.6, OLD)
	Kit.part(model, Vector3.new(3.8, 0.8, 3.8), frame * CFrame.new(0, 28.3, 0), GOLD, METAL)
end

-- The palm tree on the roof is the tip of the rocket.
local function palm(yard: Yard)
	local frame = yard.frame
	Parts.horn(yard, {
		frame * Vector3.new(0, 28.4, 0),
		frame * Vector3.new(0.5, 30, 0.2),
		frame * Vector3.new(0.3, 31.6, 0),
	}, 1, 0.8, WOOD, Enum.Material.Wood)
	local crown = frame * CFrame.new(0.3, 31.7, 0)
	for i = 0, 6 do
		local turn = crown * CFrame.Angles(0, i / 7 * math.pi * 2, 0)
		local bend = turn * Vector3.new(0, 1.1, -2.4)
		local color = if i % 2 == 0 then LEAF else FRESH
		leaf(yard, turn.Position, bend, 1.3, color)
		leaf(yard, bend, turn * Vector3.new(0, -0.7, -4.9), 1, color)
	end
	for i = 0, 2 do
		local turn = crown * CFrame.Angles(0, i / 3 * math.pi * 2 + 0.4, 0)
		leaf(yard, turn.Position, turn * Vector3.new(0, 2.5, -1.1), 1, FRESH)
	end
end

-- Head of an old god with glowing eyes.
local function face(yard: Yard, turn: number)
	local at = out(yard, turn, 3.6, 15.6)
	local function stone(size: Vector3, x: number, y: number, z: number, color: Color3)
		Kit.part(yard.model, size, at * CFrame.new(x, y, -z), color, COBBLE)
	end
	stone(Vector3.new(3.4, 4.2, 1.2), 0, 0, 0, STONE)
	stone(Vector3.new(3.8, 0.8, 1.8), 0, 1.4, 0.2, OLD)
	stone(Vector3.new(0.8, 1.6, 0.8), 0, 0.2, 0.8, OLD)
	stone(Vector3.new(2.2, 0.5, 0.5), 0, -1.35, 0.65, OLD)
	for _, x in { -0.95, 0.95 } do
		local eye = at * CFrame.new(x, 0.55, -0.62)
		Kit.neon(yard.model, Vector3.new(0.75, 0.55, 0.2), eye, GLOW)
	end
	Kit.part(yard.model, Vector3.new(3.9, 0.4, 1.9), at * CFrame.new(0, 2, -0.2), MOSS, GRASS)
end

local function bamboo(yard: Yard, turn: number)
	local axis = out(yard, turn, 4.45, 0)
	local function up(y: number): Vector3
		return axis * Vector3.new(0, y, 0)
	end
	Kit.disc(yard.model, 1.1, 10.4, up(7.4), BAMBOO, Enum.Material.SmoothPlastic).Name = Parts.SOLID
	for _, y in { 3.4, 6.4, 9.4 } do
		Kit.disc(yard.model, 1.28, 0.4, up(y), NODE, Enum.Material.SmoothPlastic)
	end
	Kit.disc(yard.model, 1.2, 0.25, up(4.9), GLOW, NEON)
	-- Cut at an angle, with a young leaf.
	fang(yard, axis * CFrame.new(0, 12.5, 0), 1.5, 1.9, 2.6, FRESH, GRASS)
	engine(yard, up(1.1), 1.05, 0.5, 2)
end

-- Steps of stone with grass on them carry the temple.
local function buttress(yard: Yard, turn: number)
	for i, height in { 10.4, 7.6, 4.6 } do
		local at = out(yard, turn, 2.5 + i * 1.75, 0.9 + height / 2)
		local size = Vector3.new(1.7, height, 1.75)
		local step = Kit.part(yard.model, size, at, if i % 2 == 0 then OLD else STONE, COBBLE)
		step.Name = Parts.SOLID
		local top = at * CFrame.new(0, height / 2 + 0.1, 0)
		Kit.part(yard.model, Vector3.new(1.95, 0.4, 1.95), top, MOSS, GRASS)
	end
	local edge = out(yard, turn, 8.68, 3.3)
	Kit.neon(yard.model, Vector3.new(0.5, 3.4, 0.2), edge, GLOW)
	orb(yard, out(yard, turn, 7.75, 6.2), 0.9, GLOW)
	Kit.disc(yard.model, 1, 0.5, out(yard, turn, 7.7, 0.7).Position, OLD, COBBLE)
end

-- Vine around the hull; it leaves the hatch free.
local function vine(yard: Yard, from: number, to: number, low: number, high: number)
	local last: Vector3? = nil
	for i = 0, 9 do
		local share = i / 9
		local turn = from + (to - from) * share
		local at = out(yard, turn, 3.75, low + (high - low) * share)
		if last then
			Kit.beam(yard.model, last, at.Position, 0.42, LEAF, GRASS)
		end
		last = at.Position
		if i % 2 == 1 then
			local tip = at * Vector3.new(if i % 4 == 1 then 0.8 else -0.8, -0.9, -0.7)
			leaf(yard, at.Position, tip, 0.9, FRESH)
		elseif i % 4 == 2 then
			local flower = at * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, math.rad(45))
			Kit.neon(yard.model, Vector3.new(0.8, 0.8, 0.3), flower, PINK)
		end
	end
end

return function(yard: Yard)
	Parts.skirt(yard, OLD, GLOW, COBBLE)
	temple(yard)
	palm(yard)
	for turn = 90, 270, 90 do
		face(yard, turn)
		buttress(yard, turn)
	end
	for i = 0, 3 do
		bamboo(yard, 45 + 90 * i)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)
	vine(yard, 32, 328, 11, 19)
	vine(yard, -32, -328, 6, 17.5)

	-- The cockpit sits in the mouth of a feathered snake.
	local canopy = Kit.ellipsoid(
		yard.model,
		Vector3.new(3.4, 5.4, 3),
		out(yard, 0, 2.9, 14.6),
		rgb(40, 150, 110),
		Enum.Material.Glass
	)
	canopy.Reflectance = 0.25
	local jaw = out(yard, 0, 3.9, 17.6)
	Kit.part(yard.model, Vector3.new(4, 1.5, 3), jaw, LEAF, Enum.Material.SmoothPlastic)
	Kit.part(yard.model, Vector3.new(4.2, 0.35, 3.2), jaw * CFrame.new(0, -0.6, 0), GOLD, METAL)
	for _, side in { -1, 1 } do
		local eye = jaw * CFrame.new(side * 1.2, 0.9, -0.9)
		Kit.neon(yard.model, Vector3.new(0.9, 0.7, 0.9), eye, rgb(255, 190, 50))
		local tooth = jaw * CFrame.new(side * 1.5, -0.7, -1.2) * CFrame.Angles(math.pi, 0, 0)
		fang(yard, tooth, 0.4, 0.7, 1.7, rgb(245, 240, 220), Enum.Material.SmoothPlastic)
		for i = 0, 1 do
			local root = jaw * CFrame.new(side * 1.9, 0.2, 0.6 - i)
			local tilt = CFrame.Angles(0, 0, math.rad(side * -(55 + i * 22)))
			fang(yard, root * tilt, 0.3, 1, 2.2, if i == 0 then PINK else GOLD, GRASS)
		end
	end
end
