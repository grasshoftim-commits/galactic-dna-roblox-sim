--!strict
-- Level 10: the king of the lizards. A giant skull with open jaws is the nose, ribs of bone hold
-- glowing amber, thigh bones burn as boosters, and the rocket stands on claws and a tail.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, engine, fang = Parts.out, Parts.disc, Parts.engine, Parts.fang
local rgb = Color3.fromRGB

local BONE = rgb(244, 234, 206)
local OLD = rgb(206, 188, 148)
local DARK = rgb(44, 32, 26)
local SCALE = rgb(92, 126, 54)
local BACK = rgb(66, 86, 42)
local PLATE = rgb(212, 92, 34)
local AMBER = rgb(255, 170, 30)
local EMBER = rgb(255, 92, 20)
local PLAIN = Enum.Material.SmoothPlastic
local ROUGH = Enum.Material.Slate
local NEON = Enum.Material.Neon

local function skull(yard: Yard)
	local model = yard.model
	local head = yard.frame * CFrame.new(0, 26.2, 0)
	local function bone(size: Vector3, at: CFrame, tint: Color3?): Part
		return Kit.part(model, size, head * at, tint or BONE, PLAIN)
	end
	local function tooth(at: CFrame, height: number)
		fang(yard, head * at, 0.45, 0.8, height, rgb(255, 252, 240), PLAIN)
	end
	disc(yard, 20.8, 3.7, 1.8, BACK, ROUGH)
	disc(yard, 22.4, 3, 1.8, OLD, PLAIN)
	disc(yard, 19.8, 3.9, 0.3, yard.color, NEON)
	bone(Vector3.new(5.8, 4.4, 5.2), CFrame.new(0, 0.4, 1.4))
	bone(Vector3.new(4.4, 2.6, 5.6), CFrame.new(0, -0.1, -3.6))
	bone(
		Vector3.new(3.4, 0.7, 5),
		CFrame.new(0, 1.4, -3.2) * CFrame.Angles(math.rad(-7), 0, 0),
		OLD
	)
	-- Throat of embers between the jaws.
	bone(Vector3.new(3.2, 1.6, 4), CFrame.new(0, -1.9, -1.4), DARK)
	Kit.neon(model, Vector3.new(2.4, 0.9, 3.4), head * CFrame.new(0, -1.9, -2.4), EMBER)
	local jaw = CFrame.new(0, -2.7, 0.6) * CFrame.Angles(math.rad(-17), 0, 0)
	bone(Vector3.new(4.2, 1.1, 7.6), jaw * CFrame.new(0, 0, -3.8))
	bone(Vector3.new(4.6, 2.4, 1.6), jaw * CFrame.new(0, 0.8, -0.2), OLD)
	for _, side in { -1, 1 } do
		for i = 0, 3 do
			local down = CFrame.Angles(math.pi, 0, 0)
			tooth(CFrame.new(side * 1.95, -1.3, -6 + i * 1.35) * down, if i == 1 then 1.7 else 1.2)
			if i < 3 then
				tooth(jaw * CFrame.new(side * 1.75, 0.4, -7 + i * 1.7), 1.1)
			end
		end
		tooth(CFrame.new(side * 0.8, -1.3, -6.2) * CFrame.Angles(math.pi, math.rad(90), 0), 1.5)
		-- Deep eyes that glow under a heavy brow.
		bone(Vector3.new(0.5, 2, 2.2), CFrame.new(side * 2.75, 0.9, -0.1), DARK)
		local eye = head * CFrame.new(side * 2.85, 0.8, -0.2)
		Kit.neon(model, Vector3.new(0.6, 1, 1.2), eye, AMBER)
		local brow = CFrame.new(side * 2.5, 2.3, -0.3) * CFrame.Angles(math.rad(-14), 0, 0)
		bone(Vector3.new(1.3, 0.9, 3.4), brow, OLD)
		bone(Vector3.new(0.5, 0.7, 1), CFrame.new(side * 1.95, 0.7, -5.3), DARK)
		-- Horns of a king.
		Parts.horn(yard, {
			head * Vector3.new(side * 2.2, 2.2, 2),
			head * Vector3.new(side * 4.6, 4.4, 2.6),
			head * Vector3.new(side * 5.4, 8, 1.8),
			head * Vector3.new(side * 4, 11.8, 0.2),
		}, 1.5, 0.75, OLD, PLAIN)
		local tip = head * CFrame.new(side * 3.95, 11.6, 0.2) * CFrame.Angles(0, 0, side * 0.3)
		fang(yard, tip, 0.6, 0.7, 1.4, AMBER, NEON)
	end
	-- A piece of amber as large as a head floats between the horns.
	local gem = head * CFrame.new(0, 7.4, 1)
	local corner = CFrame.Angles(math.rad(45), 0, 0) * CFrame.Angles(0, 0, math.rad(35))
	local stone = Kit.neon(model, Vector3.one * 2.5, gem * corner, AMBER)
	Kit.neon(model, Vector3.one * 2.1, gem * CFrame.Angles(0, 0.8, 0) * corner, EMBER)
	Kit.light(stone, AMBER, 38, 2.4)
end

-- Four pairs of ribs from the spine to both sides of the cockpit, amber behind them.
local function ribs(yard: Yard)
	for i = 0, 2 do
		disc(yard, 15.3 + i * 1.7, 3.5, 0.7, if i == 1 then EMBER else AMBER, NEON)
	end
	for i = 0, 3 do
		local y = 14.6 + i * 1.55
		for _, side in { -1, 1 } do
			local points: { Vector3 } = {}
			for step = 0, 4 do
				local turn = 180 + side * step * 35
				local sink = if step == 4 then 0.9 else step * 0.15
				table.insert(points, out(yard, turn, 3.95, y - sink).Position)
			end
			Parts.horn(yard, points, 0.85, 0.5, BONE, PLAIN)
		end
	end
	-- Plates along the spine, the largest ones in the middle.
	for i = 0, 6 do
		local size = 1.7 + math.sin(i / 6 * math.pi) * 1.6
		local root = out(yard, 180, 3.5, 9.6 + i * 2.5) * CFrame.Angles(math.rad(-68), 0, 0)
		fang(yard, root, 0.45, size * 1.15, size * 1.25, if i % 2 == 0 then PLATE else AMBER, PLAIN)
		Kit.part(
			yard.model,
			Vector3.new(1.4, 1.5, 1),
			out(yard, 180, 3.7, 9.6 + i * 2.5),
			OLD,
			PLAIN
		)
	end
end

local function thighBone(yard: Yard, turn: number)
	local axis = out(yard, turn, 4.4, 0)
	local function up(y: number): Vector3
		return axis * Vector3.new(0, y, 0)
	end
	local model = yard.model
	Kit.disc(model, 0.95, 9, up(6.8), BONE, PLAIN).Name = Parts.SOLID
	for _, x in { -0.75, 0.75 } do
		Kit.ellipsoid(model, Vector3.new(1.7, 2.2, 1.9), axis * CFrame.new(x, 11.8, 0), BONE, PLAIN)
	end
	Kit.disc(model, 1.25, 1.2, up(3), OLD, PLAIN)
	Kit.disc(model, 1.2, 2, up(7.6), AMBER, NEON)
	Kit.disc(model, 1.35, 0.4, up(8.8), DARK, ROUGH)
	Kit.disc(model, 1.35, 0.4, up(6.4), DARK, ROUGH)
	engine(yard, up(1.1), 1.05, 0.5, 2)
end

local function leg(yard: Yard, turn: number)
	local function at(radius: number, y: number): Vector3
		return out(yard, turn, radius, y).Position
	end
	local model = yard.model
	Kit.beam(model, at(3, 11.6), at(7, 8.6), 2, SCALE, ROUGH).Name = Parts.SOLID
	Kit.beam(model, at(7.2, 9), at(5.9, 4.4), 1.5, SCALE, ROUGH).Name = Parts.SOLID
	Kit.beam(model, at(5.8, 4.8), at(7.4, 1.4), 1.1, BACK, ROUGH)
	Kit.part(model, Vector3.new(2.4, 0.9, 1.8), out(yard, turn, 7.4, 0.95), BACK, ROUGH)
	for x = -1, 1 do
		local claw = out(yard, turn, 8, 0.8) * CFrame.new(x * 0.85, 0, 0)
		local flat = claw * CFrame.Angles(math.rad(-82), 0, 0)
		fang(yard, flat, 0.55, 0.8, 1.3, BONE, PLAIN)
	end
	-- Stripes like those of a tiger.
	for i = 0, 1 do
		local stripe = out(yard, turn, 4.6 + i * 1.4, 10.6 - i * 1)
			* CFrame.Angles(math.rad(37), 0, 0)
		Kit.part(model, Vector3.new(2.2, 2.2, 0.5), stripe, PLATE, ROUGH)
	end
end

return function(yard: Yard)
	local model = yard.model
	Parts.skirt(yard, OLD, AMBER, PLAIN)
	skull(yard)
	ribs(yard)
	leg(yard, 90)
	leg(yard, 270)
	for i = 0, 3 do
		thighBone(yard, 45 + 90 * i)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)

	-- The tail is the third leg.
	local tail = {
		out(yard, 180, 3, 8.4).Position,
		out(yard, 180, 5.6, 6.6).Position,
		out(yard, 180, 7.4, 3.8).Position,
		out(yard, 180, 8.7, 1).Position,
	}
	Parts.horn(yard, tail, 2.2, 1, SCALE, ROUGH)
	for i = 1, 2 do
		local root = CFrame.new(tail[i]:Lerp(tail[i + 1], 0.5))
			* yard.frame.Rotation
			* CFrame.Angles(math.rad(48), 0, 0)
			* CFrame.new(0, 0.5, 0)
		fang(yard, root, 0.4, 1.3, 1.9 - i * 0.2, if i == 2 then AMBER else PLATE, PLAIN)
	end

	-- Cockpit: a drop of amber between the ribs, and two small arms.
	local drop = Kit.ellipsoid(
		model,
		Vector3.new(3.4, 5.4, 3),
		out(yard, 0, 2.8, 16),
		AMBER,
		Enum.Material.Glass
	)
	drop.Reflectance = 0.2
	drop.Transparency = 0.15
	for _, side in { -1, 1 } do
		local elbow = yard.frame * Vector3.new(side * 2.5, 12.6, -5)
		local hand = yard.frame * Vector3.new(side * 1.5, 13.4, -6.3)
		Kit.beam(model, out(yard, side * -24, 3.3, 14).Position, elbow, 0.9, SCALE, ROUGH)
		Kit.beam(model, elbow, hand, 0.7, SCALE, ROUGH)
		for i = 0, 1 do
			local claw = CFrame.new(hand)
				* yard.frame.Rotation
				* CFrame.new(side * (i * 0.5 - 0.25), 0, -0.2)
				* CFrame.Angles(math.rad(-100), 0, 0)
			fang(yard, claw, 0.25, 0.4, 0.8, BONE, PLAIN)
		end
	end
end
