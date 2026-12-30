--!strict
-- Magma lab: a volcano has broken through the roof. It erupts, its lava runs down over the front
-- wall, and rocks circle around the crater.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local BASALT, SLATE = Enum.Material.Basalt, Enum.Material.Slate
local NEON = Enum.Material.Neon
local LAVA, EMBER = Color3.fromRGB(255, 84, 10), Color3.fromRGB(255, 190, 50)
local ROCK, COAL = Color3.fromRGB(62, 46, 48), Color3.fromRGB(34, 26, 30)

local TOP = 48 -- of the volcano
local MIDDLE = -11

local function volcano(b: K.Brush)
	local steps = 7
	for i = 1, steps do
		local share = (i - 1) / (steps - 1)
		local wide = 38 - 27 * share ^ 0.75
		local tall = (TOP - 17) / steps
		local place = c(0, 17 + (i - 0.5) * tall, MIDDLE)
		for layer = 0, 1 do
			W.box(
				b,
				v(wide, tall + 0.6, wide * 0.72),
				place * turn(0, i * 17 + layer * 58, 0),
				if (i + layer) % 2 == 0 then ROCK else COAL,
				if layer == 0 then BASALT else SLATE
			)
		end
	end
	-- Rim of the crater with the lake of lava.
	for i = 0, 8 do
		local at = c(0, TOP, MIDDLE) * turn(0, i * 40, 0) * c(0, 0, -5) * turn(-20, i * 13, 0)
		W.box(b, v(3.6, 3.4 + i % 3, 2.6), at, if i % 2 == 0 then ROCK else COAL, BASALT)
	end
	W.drum(b, 4.6, 1.4, c(0, TOP + 0.6, MIDDLE), EMBER, NEON)
	local mouth = v(0, TOP + 1.4, MIDDLE)
	K.emit(b, mouth, {
		Name = "Eruption",
		Texture = Kit.SPARKLE,
		Rate = 60,
		Lifetime = NumberRange.new(1.4, 2.4),
		Speed = NumberRange.new(24, 40),
		SpreadAngle = Vector2.new(20, 20),
		EmissionDirection = Enum.NormalId.Top,
		Acceleration = Vector3.new(0, -34, 0),
		LightEmission = 1,
		Size = NumberSequence.new(2.6, 0.6),
		Color = ColorSequence.new(EMBER, LAVA),
	})
	K.emit(b, mouth, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = 5,
		Lifetime = NumberRange.new(4, 6),
		Speed = NumberRange.new(6, 9),
		SpreadAngle = Vector2.new(9, 9),
		EmissionDirection = Enum.NormalId.Top,
		RotSpeed = NumberRange.new(-20, 20),
		Size = NumberSequence.new(5, 16),
		Transparency = NumberSequence.new(0.35, 1),
		Color = ColorSequence.new(Color3.fromRGB(150, 60, 40), Color3.fromRGB(45, 40, 46)),
	})
	W.particles(b, mouth, Kit.FIRE, 16, 7, 14)
	K.light(b, mouth + v(0, 3, 0), 60, 2.4, LAVA)
	W.spin(b, c(0, TOP - 5, MIDDLE), 0.5, function(inner)
		for i = 0, 5 do
			local place = turn(0, i * 60, 0)
				* c(0, math.sin(i * 2.1) * 3, -13)
				* turn(i * 40, i * 25, 0)
			W.box(inner, Vector3.one * (1.8 + i % 3 * 0.6), place, COAL, BASALT)
			W.glow(inner, v(2, 0.4, 2) * (1 + i % 3 * 0.33), place, LAVA)
		end
	end)
end

-- Down the slope, over the edge of the roof and along the wall into a pool.
local function rivers(b: K.Brush)
	for i, x in { -21.5, -17, 17, 21.5 } do
		local edge = K.roofAt(x) + 0.6
		local side = math.sign(x)
		local width = if i % 3 == 1 then 2.2 else 1.7
		K.stream(b, {
			v(side * 2.6, TOP + 0.6, MIDDLE - 3.6),
			v(side * 5.5, TOP - 9, MIDDLE - 7.5),
			v(x * 0.5, 31, MIDDLE - 12),
			v(x * 0.8, edge + 3.5, -28),
			v(x, edge, K.FRONT - 0.7),
			v(x - side * 0.7, 10.5, K.FRONT - 0.7),
			v(x + side * 0.5, 5, K.FRONT - 0.7),
			v(x, 0.3, K.FRONT - 0.9),
		}, width, LAVA, EMBER)
		W.drum(b, 2.1, 0.24, c(x, 0.14, K.FRONT - 1.2), EMBER, NEON)
		W.drum(b, 2.6, 0.16, c(x, 0.1, K.FRONT - 1.2), COAL, BASALT)
	end
	-- One more stream right over the entrance, ending in drips above the sign.
	K.stream(b, {
		v(0, TOP + 0.4, MIDDLE - 5),
		v(1.6, TOP - 10, MIDDLE - 9),
		v(-1, 29, MIDDLE - 15),
		v(0, 23, -30),
		v(0, 22, K.FRONT - 1.4),
	}, 3, EMBER, LAVA)
	for i = -4, 4 do
		local tall = 1.4 + math.abs(math.sin(i * 2.3)) * 1.8
		W.glow(
			b,
			v(1.3, tall, 0.5),
			c(i * 3, 21.6 - tall / 2, K.FRONT - 1.2),
			if i % 2 == 0 then LAVA else EMBER
		)
	end
end

local function build(b: K.Brush)
	K.clad(b, { ROCK, COAL, Color3.fromRGB(84, 54, 50) }, BASALT, 5)
	volcano(b)
	rivers(b)
	K.both(function(side)
		-- Fangs of rock guard the entrance.
		local root = v(side * 25, 0, -35)
		W.limb(
			b,
			{ root, v(side * 25.6, 9, -35.6), v(side * 23.5, 17, -35.4), v(side * 19, 23, -35) },
			3.2,
			ROCK,
			LAVA
		)
		K.flame(b, v(side * 19, 23.6, -35), 2.6)
		for i = 1, 3 do
			local z = 18 + i * 11
			W.spike(
				b,
				3,
				7 + i % 2 * 3,
				c(side * 28, 0, z) * turn(0, i * 30, -side * 6),
				COAL,
				BASALT
			)
			W.glow(b, v(0.5, 15, 0.8), c(side * 26.9, 8, z - 4), if i % 2 == 0 then EMBER else LAVA)
		end
	end)
	-- Cracks in the floor between the door and the machine.
	for i = 0, 5 do
		local z = -30.5 + i * 2.6
		local wide = 1 + math.abs(math.sin(i * 1.7)) * 2.2
		local place = c(math.sin(i * 2.2) * 2, 0.52, z) * turn(0, 30 + i * 47, 0)
		W.glow(b, v(0.35, 0.06, wide * 2.4), place, if i % 2 == 0 then LAVA else EMBER)
	end
	-- Every panel is a window into glowing rock.
	K.panels(b, function(p, index)
		W.box(p, v(4.6, 4, 0.4), CFrame.identity, COAL, BASALT)
		local lean = if index % 2 == 0 then 28 else -34
		W.glow(p, v(0.45, 4.2, 0.3), c(-0.9, 0, -0.15) * turn(0, 0, lean), LAVA)
		W.glow(p, v(0.35, 2.6, 0.3), c(1, 0.2, -0.15) * turn(0, 0, -lean * 1.4), EMBER)
	end)
end

return {
	dark = Color3.fromRGB(26, 16, 18),
	light = Color3.fromRGB(150, 74, 52),
	wall = BASALT,
	plate = SLATE,
	glow = LAVA,
	accent = EMBER,
	theme = K.theme(ROCK, COAL, LAVA, EMBER, BASALT),
	build = build,
} :: K.Look
