--!strict
-- Level 7: a flying temple of white marble and gold. Columns carry a golden dome, a wreath of
-- laurel and the lightning of Zeus; great wings stand on both sides.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, engine, fang = Parts.out, Parts.disc, Parts.engine, Parts.fang
local rgb = Color3.fromRGB

local MARBLE = rgb(250, 248, 242)
local VEIN = rgb(214, 212, 222)
local GOLD = rgb(246, 192, 72)
local LAUREL = rgb(120, 170, 62)
local SUN = rgb(255, 222, 110)
local SKY = rgb(120, 200, 255)
local STONE = Enum.Material.Marble
local PLAIN = Enum.Material.SmoothPlastic
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local function gild(part: Part)
	part.Reflectance = 0.15
end

-- Round temple with a burning heart under a stepped dome.
local function temple(yard: Yard)
	local model, frame = yard.model, yard.frame
	disc(yard, 19.7, 4.2, 0.7, MARBLE, STONE)
	disc(yard, 20.2, 4.5, 0.4, GOLD, METAL)
	disc(yard, 20.55, 4.2, 0.3, yard.color, NEON)
	for i = 0, 7 do
		local at = out(yard, 22.5 + i * 45, 3.5, 23.3)
		Kit.disc(model, 0.42, 5, at.Position, MARBLE, STONE)
		Kit.part(model, Vector3.new(1.1, 0.35, 1.1), at * CFrame.new(0, 2.4, 0), GOLD, METAL)
	end
	local heart = frame * CFrame.new(0, 23.2, 0)
	Kit.light(Kit.ellipsoid(model, Vector3.new(3, 4.6, 3), heart, SUN, NEON), SUN, 32, 2)
	disc(yard, 26, 4.3, 0.6, MARBLE, STONE)
	for i = 0, 4 do
		local wide = 3.9 * math.cos(i / 5 * math.pi / 2)
		disc(yard, 26.65 + i * 0.68, wide, 0.72, if i % 2 == 0 then GOLD else MARBLE, METAL)
	end
	-- Wreath of laurel around the dome.
	for i = 0, 15 do
		local root = out(yard, i * 22.5, 4.1, 26.3)
		local tilt = CFrame.Angles(math.rad(-34), 0, 0) * CFrame.Angles(0, math.rad(90), 0)
		fang(yard, root * tilt, 0.25, 1.3, 2.3, if i % 2 == 0 then LAUREL else GOLD, PLAIN)
	end
	-- The lightning of Zeus on the tip.
	local function up(x: number, y: number): Vector3
		return frame * Vector3.new(x, y, 0)
	end
	Kit.disc(model, 0.8, 0.8, up(0, 30.2), GOLD, METAL)
	for _, line in
		{
			{ up(0, 30.2), up(1, 32.6), 0.6 },
			{ up(1, 32.6), up(-0.9, 32.9), 0.8 },
			{ up(-0.9, 32.9), up(0.5, 36), 0.55 },
		} :: { { any } }
	do
		Kit.beam(model, line[1], line[2], line[3], SUN, NEON)
	end
	-- Rays of the sun behind it.
	for i = -3, 3 do
		local ray = frame * CFrame.new(0, 29.4, 1) * CFrame.Angles(0, 0, math.rad(i * 25))
		fang(yard, ray * CFrame.new(0, 1.4, 0), 0.3, 0.7, 3.4 - math.abs(i) * 0.3, GOLD, METAL)
	end
end

-- Wing of long white feathers with short golden ones on top.
local function wing(yard: Yard, turn: number)
	for i = 0, 6 do
		local angle = math.rad(-16 + i * 15)
		-- Neighbours lie in different planes, or they would flicker.
		local from = out(yard, turn, 3.2, 12 + i * 0.55) * CFrame.new(i % 2 * 0.09, 0, 0)
		local way = Vector3.new(0, math.sin(angle), -math.cos(angle))
		-- Nothing may reach further than the fins.
		local length = math.min(6 + i * 0.8, 5.4 / math.max(math.cos(angle), 0.1))
		local tip = from * (way * length)
		Parts.blade(yard, from.Position, tip, 2.1, if i % 2 == 0 then MARBLE else VEIN)
		local over = from * CFrame.new(0.12, 0, 0)
		Parts.blade(yard, over.Position, over * (way * length * 0.62), 1.6, MARBLE)
		local gold = from * CFrame.new(0.24, 0, 0)
		Parts.blade(yard, gold.Position, gold * (way * length * 0.34), 1.5, GOLD)
		Kit.beam(yard.model, from * (way * length * 0.72), tip, 0.4, SKY, NEON)
	end
end

-- Amphora with an eternal flame.
local function amphora(yard: Yard, turn: number)
	local axis = out(yard, turn, 4.4, 0)
	local function up(y: number): Vector3
		return axis * Vector3.new(0, y, 0)
	end
	local model = yard.model
	Kit.disc(model, 0.85, 8, up(6.4), MARBLE, STONE).Name = Parts.SOLID
	Kit.ellipsoid(model, Vector3.new(2.7, 7.6, 2.7), axis * CFrame.new(0, 6.6, 0), MARBLE, PLAIN)
	for _, y in { 5, 8.2 } do
		gild(Kit.disc(model, 1.4, 0.45, up(y), GOLD, METAL))
	end
	Kit.disc(model, 1.38, 0.3, up(6.6), SKY, NEON)
	gild(Kit.disc(model, 1.3, 0.6, up(10.9), GOLD, METAL))
	fang(yard, axis * CFrame.new(0, 11.2, 0), 1.2, 1.5, 2.6, SUN, NEON)
	engine(yard, up(1.1), 1.05, 0.5, 2)
end

-- Fin in the shape of a flash of lightning.
local function bolt(yard: Yard, turn: number)
	local function at(radius: number, y: number): Vector3
		return out(yard, turn, radius, y).Position
	end
	Parts.web(yard, at(3.2, 12), at(7.6, 6.6), at(3.2, 5.6), 0.6, GOLD, METAL)
	Parts.web(yard, at(5, 7), at(8.9, 7), at(8.4, 0.7), 0.7, GOLD, METAL)
	Kit.beam(yard.model, at(3.4, 12), at(7.7, 6.8), 0.3, SUN, NEON)
	Kit.beam(yard.model, at(8.9, 7), at(8.4, 1), 0.3, SUN, NEON)
	Kit.disc(yard.model, 0.8, 0.45, at(8.3, 0.7), MARBLE, STONE)
end

return function(yard: Yard)
	local model = yard.model
	Parts.skirt(yard, GOLD, SUN)
	temple(yard)
	-- Columns around the hull, open at the cockpit.
	for i = 0, 8 do
		local at = out(yard, 48 + i * 33, 3.55, 14)
		Kit.disc(model, 0.5, 10.8, at.Position, MARBLE, STONE)
		Kit.part(model, Vector3.new(1.3, 0.5, 1), at * CFrame.new(0, 5.2, 0), GOLD, METAL)
	end
	for turn = 90, 270, 90 do
		bolt(yard, turn)
	end
	wing(yard, 90)
	wing(yard, 270)
	for i = 0, 3 do
		amphora(yard, 45 + 90 * i)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)

	-- Cockpit between two columns under a gable.
	local glass = Kit.ellipsoid(
		model,
		Vector3.new(3.2, 6, 3),
		out(yard, 0, 2.7, 15),
		SKY,
		Enum.Material.Glass
	)
	glass.Reflectance = 0.3
	for _, x in { -1.9, 1.9 } do
		local at = yard.frame * Vector3.new(x, 14.6, -3.9)
		Kit.disc(model, 0.42, 6, at, MARBLE, STONE)
		Kit.disc(model, 0.6, 0.4, at - Vector3.new(0, 2.9, 0), GOLD, METAL)
	end
	Kit.part(model, Vector3.new(5.2, 0.7, 2), out(yard, 0, 4, 17.9), GOLD, METAL)
	local gable = out(yard, 0, 4, 18.2) * CFrame.Angles(0, math.rad(90), 0)
	fang(yard, gable, 1.8, 5.2, 1.7, MARBLE, PLAIN)
	Kit.neon(model, Vector3.new(0.8, 0.8, 0.3), out(yard, 0, 4.9, 18.8), SUN)
	Kit.part(model, Vector3.new(4.6, 0.4, 1.8), out(yard, 0, 3.9, 11.4), GOLD, METAL)
end
