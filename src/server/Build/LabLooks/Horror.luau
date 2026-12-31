--!strict
-- Haunted lab: a crooked mansion on the roof with a giant carved pumpkin in front of it, an orange
-- moon behind it and bats around its tallest tower; pointed windows, candles, cobwebs, and tubes full
-- of green slime.

local Kit = require(script.Parent.Parent.Kit)
local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local WOOD, STONE = Enum.Material.WoodPlanks, Enum.Material.Cobblestone
local PLASTIC, METAL = Enum.Material.SmoothPlastic, Enum.Material.Metal
local PLANK, PLANK_DARK = Color3.fromRGB(74, 100, 104), Color3.fromRGB(48, 68, 76)
local BEAM, ROOF = Color3.fromRGB(44, 34, 36), Color3.fromRGB(36, 42, 60)
local ROCK, IRON = Color3.fromRGB(86, 104, 104), Color3.fromRGB(46, 54, 64)
local PUMPKIN, PUMPKIN_DARK = Color3.fromRGB(255, 122, 24), Color3.fromRGB(218, 86, 14)
local STEM, WAX = Color3.fromRGB(88, 126, 52), Color3.fromRGB(240, 230, 200)
local SLIME, CANDLE = Color3.fromRGB(130, 255, 60), Color3.fromRGB(255, 186, 60)
local MOON, SKY = Color3.fromRGB(255, 178, 56), Color3.fromRGB(24, 40, 66)
local WEB = Color3.fromRGB(214, 226, 222)

-- Moon with straight edges, looks along Z.
local function moon(b: K.Brush, at: CFrame, radius: number, pieces: number)
	local edge = 2 * radius * math.tan(math.pi / pieces / 2)
	for i = 0, pieces - 1 do
		local size = v(edge, radius * 2, 0.3 + i * 0.03)
		W.glow(b, size, at * turn(0, 0, i * 180 / pieces), MOON)
	end
end

-- Pointed window with a crooked bar, looks to -Z.
local function window(b: K.Brush, at: CFrame, wide: number, tall: number, tint: Color3)
	W.glow(b, v(wide, tall, 0.4), at, tint)
	local tip = at * c(0, tall / 2, 0) * turn(0, 0, 45)
	W.glow(b, v(wide * 0.7, wide * 0.7, 0.36), tip, tint)
	W.box(b, v(wide * 1.3, wide * 0.14, 0.7), at * turn(0, 0, 7), BEAM, WOOD)
end

local function bat(b: K.Brush, at: CFrame, s: number)
	W.box(b, v(0.9, 1.1, 1.3) * s, at, K.BLACK, PLASTIC)
	for _, side in { -1, 1 } do
		local wing = at * turn(0, 0, side * 24) * c(side * 1.7 * s, 0.1 * s, 0)
		W.box(b, v(2.7, 0.3, 1.5) * s, wing, ROOF, PLASTIC)
	end
end

-- Small carved pumpkin; `at` stands on the ground and looks to -Z.
local function lamp(b: K.Brush, at: CFrame, s: number)
	W.box(b, v(2, 1.5, 1.5) * s, at * c(0, 0.75 * s, 0), PUMPKIN, PLASTIC)
	W.box(b, v(1.4, 1.7, 2) * s, at * c(0, 0.85 * s, 0), PUMPKIN_DARK, PLASTIC)
	W.box(b, v(0.3, 0.7, 0.3) * s, at * c(0.1 * s, 1.95 * s, 0) * turn(0, 0, -18), STEM, WOOD)
	for _, side in { -1, 1 } do
		local eye = at * c(side * 0.36 * s, 1.15 * s, -s) * turn(0, 0, side * 24)
		W.glow(b, v(0.46, 0.26, 0.16) * s, eye, CANDLE)
	end
	W.glow(b, v(0.95, 0.24, 0.16) * s, at * c(0, 0.55 * s, -s), CANDLE)
end

-- The giant one is made of ribs, its corners of the mouth point upwards.
local function giant(b: K.Brush, at: CFrame, radius: number, tall: number)
	local rib = radius * 0.83
	for i = 0, 3 do
		local place = at * c(0, tall / 2, 0) * turn(0, i * 45, 0)
		local tint = if i % 2 == 0 then PUMPKIN else PUMPKIN_DARK
		W.box(b, v(rib - i % 2 * 0.1, tall * 0.7, radius * 2), place, tint, PLASTIC)
		local inner = v(rib * 0.84, tall + i * 0.06, radius * 1.66)
		local other = if i % 2 == 0 then PUMPKIN_DARK else PUMPKIN
		W.box(b, inner, place * turn(0, 22.5, 0), other, PLASTIC)
	end
	local stem = at * c(radius * 0.06, tall * 1.08, 0) * turn(0, 0, -16)
	W.box(b, v(radius * 0.26, tall * 0.28, radius * 0.26), stem, STEM, WOOD)
	for _, side in { -1, 1 } do
		local eye = at * c(side * radius * 0.23, tall * 0.62, -radius)
		W.glow(b, v(radius * 0.32, tall * 0.13, 0.5), eye * turn(0, 0, side * 24), CANDLE)
		local cheek = at * turn(0, side * 45, 0) * c(side * radius * 0.2, tall * 0.42, -radius)
		W.glow(b, v(radius * 0.36, tall * 0.1, 0.5), cheek * turn(0, 0, -side * 24), CANDLE)
	end
	for i = -1, 1 do
		local y = tall * (if i == 0 then 0.31 else 0.35)
		local tooth = at * c(i * radius * 0.26, y, -radius)
		W.glow(b, v(radius * 0.23, tall * (if i == 0 then 0.1 else 0.16), 0.5), tooth, CANDLE)
	end
end

-- Roof like the hat of a witch: every piece bends a bit more.
local function hat(b: K.Brush, foot: CFrame, width: number, height: number, lean: number)
	local place = foot
	local step = height / 4
	W.box(b, v(width * 1.16, 0.8, width * 1.16), place, BEAM, WOOD)
	for i = 0, 3 do
		local wide = width * (0.96 - i * 0.26)
		local tint = if i % 2 == 0 then ROOF else ROOF:Lerp(K.BLACK, 0.3)
		W.box(b, v(wide, step + 0.4, wide), place * c(0, step / 2, 0), tint, WOOD)
		place = place * c(0, step, 0) * turn(2, 0, lean)
	end
end

local function tower(
	b: K.Brush,
	foot: CFrame,
	width: number,
	height: number,
	lean: number,
	glow: Color3
)
	W.box(b, v(width, height * 0.6, width), foot * c(0, height * 0.3, 0), PLANK, WOOD)
	local upper = foot * c(0, height * 0.6, 0) * turn(0, 0, lean)
	local room = upper * c(0, height * 0.2, 0)
	W.box(b, v(width + 1.4, height * 0.4, width + 1.4), room, PLANK_DARK, WOOD)
	window(b, room * c(0, -0.4, -width / 2 - 0.8), width * 0.36, height * 0.17, glow)
	hat(b, upper * c(0, height * 0.4, 0), width + 1.8, height * 0.62, lean)
end

-- Cobweb in a corner; `side` is where the corner lies, the threads run away from it and down.
local function web(b: K.Brush, corner: Vector3, side: number, size: number)
	local function point(degrees: number, out: number): Vector3
		local angle = math.rad(degrees)
		return corner + v(-side * math.cos(angle), -math.sin(angle), 0) * out * size
	end
	W.bar(b, corner, point(45, 0.9), 0.1, WEB, PLASTIC)
	for i = 1, 2 do
		local out = 0.45 * i
		W.bar(b, point(0, out * 1.1), point(45, out * 0.85), 0.1, WEB, PLASTIC)
		W.bar(b, point(45, out * 0.85), point(90, out * 1.1), 0.1, WEB, PLASTIC)
	end
end

local function candle(b: K.Brush, foot: CFrame, tall: number, s: number)
	W.box(b, v(0.8 * s, tall, 0.8 * s), foot * c(0, tall / 2, 0), WAX, PLASTIC)
	local flame = foot * c(0, tall + 0.5 * s, 0) * turn(0, 45, 6)
	W.glow(b, v(0.42, 1, 0.42) * s, flame, CANDLE)
end

local function build(b: K.Brush)
	K.clad(b, { PLANK, PLANK_DARK, Color3.fromRGB(60, 84, 88) }, WOOD, 4)
	W.box(b, v(44, 3, 42), c(0, 21, -11), ROCK, STONE)
	W.glow(b, v(44.4, 0.4, 42.4), c(0, 22, -11), SLIME)

	-- The mansion, no floor stands straight on the one below.
	local ground = c(0, 22.4, -4)
	W.box(b, v(22, 12, 16), ground * c(0, 6, 0) * turn(0, 0, 2), PLANK, WOOD)
	local floor = ground * c(0, 12, 0) * turn(0, 0, -4)
	W.box(b, v(24, 0.9, 18), floor, BEAM, WOOD)
	W.box(b, v(19, 9, 15), floor * c(0, 4.5, 0), PLANK_DARK, WOOD)
	W.spike(b, 22, 12, floor * c(0, 9, 0) * turn(0, 0, 5), ROOF, WOOD)
	for _, side in { -1, 1 } do
		window(b, floor * c(side * 5.4, 3.8, -7.7), 3, 4.2, if side < 0 then SLIME else CANDLE)
	end
	tower(b, c(-15.4, 22, -5) * turn(0, 0, 4), 7, 23, 5, CANDLE)
	tower(b, c(15.4, 22, -5) * turn(0, 0, -5), 6.4, 18, -6, SLIME)
	tower(b, c(1.5, 40, -1), 6.4, 15, -5, MOON)
	moon(b, c(9.5, 47, 11.4), 9.5, 6)
	W.box(b, v(13, 1.8, 0.8), c(15, 43.6, 10.6), ROOF, PLASTIC)
	W.spin(b, c(0, 62, -4), 0.5, function(inner)
		for i = 0, 3 do
			local place = turn(0, i * 90, 0) * c(0, math.sin(i * 2) * 3, -10) * turn(0, 90, 0)
			bat(inner, place, 1.2 + i % 2 * 0.4)
		end
	end)
	giant(b, c(0, 22.4, -23.5), 6.4, 10)
	K.light(b, v(0, 29, -33), 50, 2.2, PUMPKIN)
	K.light(b, v(0, 44, -14), 50, 1.6, SLIME)
	K.emit(b, v(0, 24, -20), {
		Name = "Fog",
		Texture = Kit.SMOKE,
		Rate = 6,
		Lifetime = NumberRange.new(4, 6),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(90, 90),
		RotSpeed = NumberRange.new(-15, 15),
		Size = NumberSequence.new(5, 12),
		Transparency = NumberSequence.new(0.7, 1),
		Color = ColorSequence.new(SLIME, ROOF),
	})

	K.both(function(side)
		-- Crooked beams carry a gable over the sign.
		local knee = v(side * 15.4, 11, K.FRONT - 1.4)
		W.bar(b, v(side * 16.6, 0.4, K.FRONT - 1.4), knee, 1.5, BEAM, WOOD)
		W.bar(b, knee, v(side * 16.4, 20, K.FRONT - 1.4), 1.3, BEAM, WOOD)
		W.bar(
			b,
			v(side * 18.4, 19.4, K.FRONT - 1.6),
			v(-side * 1.6, 25, K.FRONT - 1.6),
			1.2,
			BEAM,
			WOOD
		)
		web(b, v(side * 14, 12, K.FRONT - 0.9), side, 4.4)

		-- Tall window with the moon and a bat in it.
		local place = c(side * 20.8, 8.6, K.FRONT - 0.7)
		W.box(b, v(6.6, 9.6, 0.5), place, BEAM, WOOD)
		W.box(b, v(4.7, 4.7, 0.48), place * c(0, 4.8, 0) * turn(0, 0, 45), BEAM, WOOD)
		W.box(b, v(5.6, 9, 0.7), place, SKY, PLASTIC)
		W.box(b, v(4, 4, 0.68), place * c(0, 4.5, 0) * turn(0, 0, 45), SKY, PLASTIC)
		moon(b, place * c(side * 0.5, 2.4, -0.3), 2, 3)
		bat(b, place * c(-side * 0.6, 0, -0.7), 0.8)
		W.box(b, v(0.35, 11.6, 0.3), place * c(0, 1.2, -0.75) * turn(0, 0, side * 2), BEAM, WOOD)

		-- Slime climbs through a tube to the tank on the roof.
		local x = side * 26
		W.tube(b, 1, 10, c(x, 6.4, K.FRONT - 1.8), SLIME)
		for _, y in { 1, 11.8 } do
			W.drum(b, 1.35, 1, c(x, y, K.FRONT - 1.8), IRON, METAL)
		end
		local pipe = { v(x, 12, K.FRONT - 1.8), v(x, 20, K.FRONT - 1), v(side * 18, 26, -26) }
		K.stream(b, pipe, 0.8, SLIME, SLIME)
		local tank = c(side * 17.5, 22.4, -24) * turn(0, 0, -side * 5)
		W.tube(b, 2.5, 8, tank * c(0, 5, 0), SLIME)
		for _, y in { 0.6, 9.4 } do
			W.drum(b, 3, 1.2, tank * c(0, y, 0), IRON, METAL)
		end

		-- Pumpkins and candles beside the entrance.
		lamp(b, c(side * 17.6, 0.3, K.FRONT - 3.4) * turn(0, -side * 12, 0), 1.7)
		for i = 0, 1 do
			candle(b, c(side * (21.4 + i * 1.7), 0.3, K.FRONT - 2.6 - i * 0.5), 2.6 - i * 0.9, 1.3)
		end
		W.particles(b, v(side * 21.4, 3.9, K.FRONT - 2.6), Kit.FIRE, 8, 0.8, 2, CANDLE)

		-- A crooked fence with pumpkins around the enclosure.
		W.box(b, v(0.4, 0.5, 44), c(side * 26.4, 21, 38), IRON, METAL)
		for i = 0, 5 do
			local z = 17 + i * 8.4
			local post = c(side * 26.4, 18, z) * turn(if i % 2 == 0 then 7 else -5, 0, 0)
			W.box(b, v(0.8, 6 + i % 3, 0.8), post * c(0, 3, 0), BEAM, WOOD)
			if i % 3 == 1 then
				lamp(b, c(side * 26.4, 18.2, z + 4.2) * turn(0, side * 90, 0), 1.6)
			end
		end
	end)

	-- Old runner from the entrance to the machine.
	W.box(b, v(4.8, 0.06, 14), c(0, 0.49, -24), ROOF, Enum.Material.Fabric)
	for _, x in { -2.5, 2.5 } do
		W.box(b, v(0.4, 0.08, 14), c(x, 0.5, -24), PUMPKIN, Enum.Material.Fabric)
	end
	K.panels(b, function(p, index)
		W.box(
			p,
			v(4.6, 4, 0.4),
			CFrame.identity,
			if index % 2 == 0 then PLANK else PLANK_DARK,
			WOOD
		)
		if index % 3 == 0 then -- window to the night
			W.box(p, v(2.4, 3.2, 0.3), c(0, 0, -0.2), SKY, PLASTIC)
			W.glow(p, v(1.2, 1.2, 0.3), c(0.4, 0.6, -0.3) * turn(0, 0, 22), MOON)
			W.box(p, v(2.8, 0.25, 0.4), c(0, -0.2, -0.4) * turn(0, 0, 5), BEAM, WOOD)
		elseif index % 3 == 1 then -- candle on a shelf
			W.box(p, v(3, 0.3, 1), c(0, -1.2, -0.6) * turn(0, 0, -3), BEAM, WOOD)
			candle(p, c(0, -1.05, -0.6), 1.3, 0.9)
		else -- a crooked picture whose eyes glow
			local picture = c(0, 0, -0.25) * turn(0, 0, 6)
			W.box(p, v(2.6, 3.2, 0.3), picture, K.BLACK, PLASTIC)
			for _, x in { -0.5, 0.5 } do
				local eye = picture * c(x, 0.4, -0.15) * turn(0, 0, x * 44)
				W.glow(p, v(0.7, 0.36, 0.2), eye, SLIME)
			end
		end
	end)
end

return {
	dark = Color3.fromRGB(24, 32, 40),
	light = Color3.fromRGB(128, 150, 146),
	wall = WOOD,
	plate = STONE,
	glow = PUMPKIN,
	accent = SLIME,
	theme = K.theme(PLANK, BEAM, PUMPKIN, SLIME, WOOD),
	build = build,
} :: K.Look
