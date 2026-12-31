--!strict
-- Level 9: an obelisk out of the dark. Claws of black stone hold an eclipse, shards of obsidian
-- float around the hull and burn as boosters, scythes stand out as fins.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, engine, fang = Parts.out, Parts.disc, Parts.engine, Parts.fang
local rgb = Color3.fromRGB

local STONE = rgb(60, 46, 92)
local BLACK = rgb(14, 11, 22)
local EDGE = rgb(112, 86, 160)
local VOID = rgb(185, 75, 255)
local PALE = rgb(225, 165, 255)
local PINK = rgb(255, 60, 190)
local SLATE = Enum.Material.Slate
local PLAIN = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon

-- Crystal with four sides and a point at both ends.
local function shard(
	yard: Yard,
	middle: CFrame,
	width: number,
	trunk: number,
	up: number,
	down: number
)
	local turned = middle * CFrame.Angles(0, math.rad(45), 0)
	Kit.part(yard.model, Vector3.new(width, trunk, width), turned, STONE, PLAIN).Reflectance = 0.12
	Parts.point(yard, turned * CFrame.new(0, trunk / 2, 0), width, up, EDGE, PLAIN)
	if down > 0 then
		local low = turned * CFrame.new(0, -trunk / 2, 0) * CFrame.Angles(math.pi, 0, 0)
		Parts.point(yard, low, width, down, EDGE, PLAIN)
	end
	-- A line of light on every edge that is seen from outside.
	for _, side in { -1, 1 } do
		local edge = middle * CFrame.new(side * width * 0.7, 0, 0)
		Kit.neon(yard.model, Vector3.new(0.2, trunk, 0.2), edge, VOID)
	end
	local front = middle * CFrame.new(0, 0, -width * 0.7)
	Kit.neon(yard.model, Vector3.new(0.25, trunk + 0.6, 0.25), front, PALE)
end

-- Ring of light around any axis; every `gap`th piece is missing.
local function ring(
	yard: Yard,
	at: CFrame,
	radius: number,
	count: number,
	gap: number,
	tint: Color3
)
	local length = 2 * math.pi * radius / count
	for i = 1, count do
		if i % gap ~= 0 then
			local place = at
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, 0, -radius)
			Kit.neon(yard.model, Vector3.new(length + 0.08, 0.28, 0.5), place, tint)
		end
	end
end

-- The black sun and the claws around it.
local function eclipse(yard: Yard)
	local model, frame = yard.model, yard.frame
	for i = 0, 2 do
		disc(yard, 20.4 + i * 0.9, 3.7 - i * 0.9, 0.95, if i == 1 then BLACK else STONE, SLATE)
	end
	disc(yard, 19.8, 3.9, 0.3, yard.color, NEON)
	local sun = frame * CFrame.new(0, 26.6, 0)
	local ball = Kit.part(model, Vector3.one * 5, sun, BLACK, PLAIN)
	ball.Shape = Enum.PartType.Ball
	ball.Reflectance = 0.08
	Kit.light(ball, VOID, 36, 2.4)
	ring(yard, sun * CFrame.Angles(math.rad(24), 0, math.rad(12)), 3.4, 18, 99, VOID)
	ring(yard, sun * CFrame.Angles(math.rad(-34), 0, math.rad(-20)), 4.2, 20, 5, PINK)
	for i = 0, 5 do
		local turn = 30 + i * 60
		local function at(radius: number, y: number): Vector3
			return out(yard, turn, radius, y).Position
		end
		local points = { at(3, 18.6), at(5.2, 21.4), at(6.2, 25.4), at(5.2, 29.4), at(3, 32.2) }
		Parts.horn(yard, points, 1.4, 0.7, STONE, SLATE)
		-- Light on the inner side of the claw.
		Kit.beam(model, at(4.7, 21.8), at(5.6, 25.4), 0.3, VOID, NEON)
		Kit.beam(model, at(5.6, 25.4), at(4.7, 29), 0.3, VOID, NEON)
	end
	-- The largest shard floats above everything.
	shard(yard, frame * CFrame.new(0, 33.2, 0), 1.7, 1.6, 4.2, 1.9)
end

local function scythe(yard: Yard, turn: number)
	local function at(radius: number, y: number): Vector3
		return out(yard, turn, radius, y).Position
	end
	-- One blade bends up, the other one carries the rocket.
	Parts.web(yard, at(3.2, 15), at(7.2, 12.6), at(3.2, 9.4), 0.5, STONE, SLATE)
	Parts.web(yard, at(5.4, 12.2), at(7.4, 13), at(9.1, 18.4), 0.4, EDGE, PLAIN)
	Kit.beam(yard.model, at(3.2, 9.4), at(7.4, 12.9), 0.28, VOID, NEON)
	Kit.beam(yard.model, at(7.4, 12.9), at(9.1, 18.2), 0.28, VOID, NEON)
	Parts.web(yard, at(3.2, 9), at(7.6, 5.4), at(3.2, 4.4), 0.6, STONE, SLATE)
	Parts.web(yard, at(5.6, 5), at(8, 5.8), at(8.6, 0.4), 0.5, EDGE, PLAIN)
	Kit.beam(yard.model, at(3.4, 9), at(7.9, 5.7), 0.28, VOID, NEON)
	Kit.beam(yard.model, at(7.9, 5.7), at(8.6, 0.7), 0.28, VOID, NEON)
end

return function(yard: Yard)
	local model = yard.model
	Parts.skirt(yard, STONE, VOID, SLATE)
	eclipse(yard)
	for i = 0, 3 do
		local axis = out(yard, 45 + 90 * i, 4.6, 0)
		shard(yard, axis * CFrame.new(0, 6.7, 0), 1.7, 6.6, 4.2, 0)
		Kit.disc(model, 1.2, 0.9, axis * Vector3.new(0, 2.9, 0), BLACK, SLATE).Name = Parts.SOLID
		engine(yard, axis * Vector3.new(0, 1.1, 0), 1.05, 0.5, 2)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)
	for turn = 90, 270, 90 do
		scythe(yard, turn)
	end
	-- The stone is breaking open, light comes out of the cracks.
	for _, turn in { 66, 114, 160, 200, 246, 294 } do
		local last: Vector3? = nil
		for i = 0, 4 do
			local y = 19 - i * (if turn % 4 == 0 then 1.5 else 2.3)
			local at = out(yard, turn + (if i % 2 == 0 then -6 else 7), 3.42, y).Position
			if last then
				Kit.beam(model, last, at, 0.42 - i * 0.05, if i % 2 == 0 then PINK else VOID, NEON)
			end
			last = at
		end
	end
	-- Broken pieces of stone float around the hull.
	for i, turn in { 60, 120, 240, 300 } do
		local at = out(yard, turn, 5, 17.2 + i % 2 * 1.4)
			* CFrame.Angles(math.rad(20), math.rad(i * 40), math.rad(35))
		Kit.part(model, Vector3.new(1.3, 0.9, 1), at, STONE, SLATE)
		Kit.neon(model, Vector3.new(1.35, 0.2, 1.05), at, VOID)
	end

	-- The cockpit is an eye.
	local eye = out(yard, 0, 3, 15.4)
	Kit.ellipsoid(model, Vector3.new(4.6, 5.8, 2.6), eye, BLACK, PLAIN).Reflectance = 0.1
	Kit.ellipsoid(model, Vector3.new(3.1, 4.4, 2.5), eye * CFrame.new(0, 0, -0.35), VOID, NEON)
	Kit.ellipsoid(model, Vector3.new(1.7, 3.6, 2.4), eye * CFrame.new(0, 0, -0.6), PALE, NEON)
	Kit.ellipsoid(model, Vector3.new(0.7, 3.4, 2.4), eye * CFrame.new(0, 0, -0.75), BLACK, PLAIN)
	for _, side in { -1, 1 } do
		for i = 0, 1 do
			local lash = eye
				* CFrame.new(side * (1.6 + i * 0.4), 2 - i * 1.6, -0.5)
				* CFrame.Angles(0, 0, math.rad(side * -(35 + i * 30)))
			fang(yard, lash, 0.5, 0.8, 2.2, EDGE, PLAIN)
		end
	end
end
