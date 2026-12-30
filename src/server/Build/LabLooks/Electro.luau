--!strict
-- Storm lab: a giant Tesla crown. Lightning jumps from the ball in the middle to six coils around it.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local NEON, METAL = Enum.Material.Neon, Enum.Material.Metal
local ARC, BOLT = Color3.fromRGB(60, 195, 255), Color3.fromRGB(255, 222, 60)
local COPPER, NAVY = Color3.fromRGB(205, 112, 58), Color3.fromRGB(30, 38, 82)
local MIDDLE = -11

-- Zigzag of light with a dark back.
local function flash(b: K.Brush, at: CFrame, size: number, tint: Color3)
	local points = { v(1.6, 5, 0), v(-1.4, 0.6, 0), v(0.9, 1, 0), v(-1.6, -5, 0) }
	for i = 1, 3 do
		local a, z = at * (points[i] * size), at * (points[i + 1] * size)
		W.bar(b, a + v(0, 0, 0.7), z + v(0, 0, 0.7), 1.5 * size, K.BLACK, METAL)
		W.bar(b, a, z, (1.1 - i * 0.12) * size, tint, NEON)
	end
end

local function coil(
	b: K.Brush,
	foot: Vector3,
	height: number,
	radius: number,
	rings: number
): Vector3
	W.drum(b, radius * 1.25, height * 0.12, CFrame.new(foot + v(0, height * 0.06, 0)), NAVY)
	W.drum(b, radius * 0.55, height * 0.85, CFrame.new(foot + v(0, height * 0.45, 0)), K.BLACK)
	for i = 1, rings do
		local share = i / (rings + 1)
		W.drum(
			b,
			radius * (1.08 - share * 0.45),
			height * 0.5 / rings,
			CFrame.new(foot + v(0, height * (0.1 + share * 0.75), 0)),
			if i % 2 == 0 then ARC else COPPER,
			if i % 2 == 0 then NEON else METAL
		)
	end
	return foot + v(0, height, 0)
end

local function build(b: K.Brush)
	K.clad(b, { NAVY, Color3.fromRGB(44, 56, 110), Color3.fromRGB(24, 28, 58) }, METAL, 4)
	-- The big one on a stepped base.
	W.drum(b, 15, 3, c(0, 21.5, MIDDLE), NAVY)
	W.drum(b, 15.2, 0.6, c(0, 22, MIDDLE), ARC, NEON)
	W.drum(b, 11, 3, c(0, 24, MIDDLE), Color3.fromRGB(44, 56, 110))
	W.drum(b, 11.2, 0.5, c(0, 24.8, MIDDLE), BOLT, NEON)
	local top = coil(b, v(0, 25, MIDDLE), 27, 6, 9)
	W.ring(b, CFrame.new(top - v(0, 2.4, 0)), 7.4, 16, 2.6, COPPER, METAL)
	W.ring(b, CFrame.new(top - v(0, 2.4, 0)), 8.9, 16, 0.6, ARC, NEON)
	W.ball(b, 8, top + v(0, 1.6, 0), BOLT)
	W.ball(b, 9.4, top + v(0, 1.6, 0), ARC, Enum.Material.ForceField)
	K.light(b, top + v(0, 6, 0), 60, 2.2, ARC)
	K.emit(b, top + v(0, 1.6, 0), {
		Name = "Charge",
		Texture = Kit.SPARKLE,
		Rate = 30,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(9, 18),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		Size = NumberSequence.new(1.8, 0),
		Color = ColorSequence.new(K.WHITE, ARC),
	})
	for i, speed in { 0.9, -1.2 } do
		W.spin(
			b,
			CFrame.new(top + v(0, 1.6, 0)) * turn(28 * (3 - i * 2), 0, 14),
			speed,
			function(inner)
				W.ring(
					inner,
					CFrame.identity,
					7.5 + i * 1.8,
					14,
					0.5,
					if i == 1 then BOLT else ARC,
					NEON
				)
			end
		)
	end

	-- Crown of coils.
	local tips: { Vector3 } = {}
	for i = 0, 5 do
		local out = turn(0, i * 60 + 30, 0) * v(0, 0, -19)
		local x, z = out.X * 1.1, MIDDLE + out.Z
		local foot = v(x, K.roofAt(x), z)
		local tall = if i % 2 == 0 then 14 else 11
		local tip = coil(b, foot, tall, 2, 4)
		W.ball(b, 3, tip, if i % 2 == 0 then BOLT else ARC)
		tips[i + 1] = tip
	end
	for i, tip in tips do
		W.arc(b, tip, top + v(0, 1.6, 0), ARC)
		W.arc(b, tip, top + v(0, 1.6, 0), BOLT)
		W.arc(b, tip, tips[i % 6 + 1], ARC)
	end

	flash(b, c(-20.8, 9, K.FRONT - 0.9), 1.25, BOLT)
	flash(b, c(20.8, 9, K.FRONT - 0.9) * turn(0, 0, 0), 1.25, BOLT)
	flash(b, c(0, 25.2, K.FRONT - 0.6), 0.75, ARC)
	K.both(function(side)
		-- Isolators beside the entrance with a cable up to the crown.
		local foot = v(side * 25.2, 0, -35.2)
		local tip = coil(b, foot, 17, 1.5, 6)
		W.ball(b, 2.8, tip, ARC)
		W.arc(b, tip, tips[if side < 0 then 1 else 6], ARC)
		W.bar(b, v(side * 14.6, 12.4, -33.6), v(side * 14.6, 0.4, -33.6), 0.6, COPPER, METAL)
		-- High voltage lines along the open part.
		for i = 0, 3 do
			local z = 16 + i * 14.5
			W.drum(b, 0.7, 5, c(side * 27.3, 19.5, z), COPPER)
			W.ball(b, 1.7, v(side * 27.3, 22.4, z), if i % 2 == 0 then BOLT else ARC)
			if i > 0 then
				W.arc(b, v(side * 27.3, 22.4, z), v(side * 27.3, 22.4, z - 14.5), ARC)
			end
		end
	end)
	-- Lane of arrows from the door to the machine.
	for i = 0, 3 do
		for _, side in { -1, 1 } do
			local place = c(side * 1.05, 0.52, -29.5 + i * 3.6) * turn(0, side * 45, 0)
			W.glow(b, v(3, 0.06, 0.6), place, if i % 2 == 0 then BOLT else ARC)
		end
	end
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, NAVY, METAL)
		if index % 2 == 0 then
			flash(p, CFrame.new(0, 0, -0.5), 0.36, BOLT)
		else
			for i = -1, 1 do
				W.drum(
					p,
					0.45,
					3 - math.abs(i) * 0.7,
					c(i * 1.3, 0, -0.3),
					if i == 0 then ARC else COPPER,
					if i == 0 then NEON else METAL
				)
			end
		end
	end)
end

return {
	dark = Color3.fromRGB(16, 20, 44),
	light = Color3.fromRGB(104, 128, 190),
	wall = METAL,
	plate = Enum.Material.DiamondPlate,
	glow = ARC,
	accent = BOLT,
	theme = K.theme(NAVY, Color3.fromRGB(44, 56, 110), ARC, BOLT, METAL),
	build = build,
} :: K.Look
