--!strict
-- Ice lab: a frozen castle with snow on its towers, a spire of crystal and icicles at every edge.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local ICE, SNOWY = Enum.Material.Ice, Enum.Material.Snow
local SNOW, FROST = Color3.fromRGB(240, 250, 255), Color3.fromRGB(110, 205, 255)
local BLUE, DEEP = Color3.fromRGB(150, 205, 240), Color3.fromRGB(64, 120, 190)

local function icicle(b: K.Brush, at: Vector3, tall: number)
	W.spike(b, 0.9, tall, CFrame.new(at) * turn(180, 0, 0), FROST:Lerp(K.WHITE, 0.4), ICE)
end

local function tower(b: K.Brush, foot: Vector3, radius: number, height: number, roof: number)
	local base = CFrame.new(foot)
	W.drum(b, radius, height, base * c(0, height / 2, 0), BLUE, ICE)
	W.drum(b, radius * 1.05, 0.7, base * c(0, height * 0.35, 0), DEEP, ICE)
	W.drum(b, radius * 1.3, 1.6, base * c(0, height, 0), SNOW, SNOWY)
	for i = 0, 3 do
		local out = turn(0, i * 90 + 45, 0) * v(0, 0, -radius * 1.15)
		icicle(b, foot + v(out.X, height - 0.6, out.Z), 1.6 + i % 3)
	end
	K.cone(b, base * c(0, height + 0.8, 0), radius * 1.2, roof, 5, DEEP, ICE)
	W.crystal(b, radius * 0.42, roof * 0.45, base * c(0, height + roof * 0.86, 0), FROST)
	for _, side in { -1, 1 } do
		W.glow(
			b,
			v(radius * 0.36, height * 0.26, 0.4),
			base * c(side * radius * 0.45, height * 0.66, -radius * 0.9),
			FROST
		)
	end
end

-- Six arms with little branches.
local function flake(b: K.Brush, size: number)
	for i = 0, 5 do
		local arm = turn(0, i * 60, 0)
		W.glow(b, v(0.5, 0.4, 5) * size, arm * c(0, 0, -2.5 * size), SNOW)
		for _, side in { -1, 1 } do
			W.glow(
				b,
				v(0.35, 0.35, 1.7) * size,
				arm * c(side * 0.6 * size, 0, -3.5 * size) * turn(0, -side * 45, 0),
				FROST
			)
		end
	end
	W.ball(b, 1.5 * size, Vector3.zero, SNOW)
end

local function build(b: K.Brush)
	K.clad(b, { BLUE, SNOW, Color3.fromRGB(120, 178, 225) }, ICE, 5)
	-- Keep with the spire.
	W.box(b, v(24, 12, 22), c(0, 26, -9), BLUE, ICE)
	W.box(b, v(26, 1.6, 24), c(0, 32.4, -9), SNOW, SNOWY)
	K.crenels(b, v(-11.5, 34, -20.5), v(11.5, 34, -20.5), 5, v(2.2, 2.4, 1.4), SNOW, SNOWY)
	W.box(b, v(14, 11, 13), c(0, 38, -8), Color3.fromRGB(170, 218, 248), ICE)
	W.box(b, v(16, 1.3, 15), c(0, 43.8, -8), SNOW, SNOWY)
	W.crystal(b, 6.5, 24, c(0, 44, -8) * turn(0, 45, 0), FROST)
	for i = 0, 3 do
		local lean = turn(0, i * 90 + 45, 0) * c(0, 0, -5.5) * turn(-16, 0, 0)
		W.crystal(b, 2.6, 11 + i % 2 * 3, c(0, 43.6, -8) * lean, if i % 2 == 0 then DEEP else FROST)
	end
	K.light(b, v(0, 50, -15), 60, 1.8, FROST)
	-- The giant snowflake turns above the entrance.
	W.spin(b, c(0, 27.6, -21.6) * turn(-90, 0, 0), 0.5, function(inner)
		flake(inner, 1.05)
	end)

	K.both(function(side)
		tower(b, v(side * 20.6, 15, -28), 4.4, 19, 12)
		tower(b, v(side * 19.5, 16, 7), 3.6, 14, 10)
		-- Bridge between the front towers and the keep.
		W.box(b, v(7, 2, 5), c(side * 14.5, 25, -20) * turn(0, side * 40, 0), BLUE, ICE)
		-- Crystals beside the entrance.
		for i = 0, 2 do
			local lean = turn(0, i * 120 + 20, 0) * turn(if i == 0 then 0 else -22, 0, 0)
			W.crystal(
				b,
				1.7 - i * 0.2,
				9.5 - i * 1.7,
				c(side * 25, 0, -35.2) * lean,
				if i % 2 == 0 then FROST else DEEP
			)
		end
		-- Snow and icicles on the walls around the enclosure.
		for i = 0, 3 do
			local z = 19 + i * 12.5
			W.box(b, v(3, 1.5 + i % 2 * 0.7, 11.5), c(side * 26, 17.7, z), SNOW, SNOWY)
			W.crystal(
				b,
				1.5,
				6 + i % 2 * 3,
				c(side * 26.4, 18, z + 4) * turn(0, i * 25, -side * 12),
				if i % 2 == 0 then FROST else DEEP
			)
		end
	end)
	for i = -7, 7 do
		local x = i * 3.4
		if math.abs(x) < 25 then
			icicle(b, v(x, K.roofAt(x) + 0.3, K.FRONT - 1), 1.6 + math.abs(math.sin(i * 1.9)) * 2.6)
			if i % 2 == 0 then
				W.box(b, v(6.6, 1.2, 3), c(x, K.roofAt(x) + 0.7, K.FRONT + 0.4), SNOW, SNOWY)
			end
		end
	end
	K.emit(b, v(0, 34, -24), {
		Name = "Snowfall",
		Texture = Kit.SPARKLE,
		Rate = 16,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(4, 9),
		SpreadAngle = Vector2.new(80, 80),
		Acceleration = Vector3.new(0, -5, 0),
		LightEmission = 0.7,
		Size = NumberSequence.new(0.7),
		Color = ColorSequence.new(SNOW),
	})
	-- Frozen flake in the floor.
	flake(W.move(b, c(0, 0.36, -23.5)), 0.9)
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, if index % 2 == 0 then BLUE else SNOW, ICE)
		for i = -1, 1 do
			local tall = 2.4 - math.abs(i) * 0.7
			W.glow(
				p,
				v(0.6, tall, 0.3),
				c(i * 1.1, tall / 2 - 1.7, -0.2) * turn(0, 0, -i * 14),
				if i == 0 then K.WHITE else FROST
			)
		end
	end)
end

return {
	dark = Color3.fromRGB(52, 98, 146),
	light = SNOW,
	wall = ICE,
	plate = Enum.Material.Glacier,
	glow = FROST,
	accent = SNOW,
	theme = K.theme(BLUE, SNOW, FROST, DEEP, ICE),
	build = build,
} :: K.Look
