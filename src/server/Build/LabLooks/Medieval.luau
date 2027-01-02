--!strict
-- Knight lab: a castle with gate towers, a keep, banners, a raised portcullis and a drawbridge.

local LookKit = require(script.Parent.LookKit)
local Workshop = require(script.Parent.Parent.Workshop)

local W, K = Workshop, LookKit
local v, c, turn = K.v, K.c, K.turn
local BRICK, WOOD, METAL = Enum.Material.Cobblestone, Enum.Material.WoodPlanks, Enum.Material.Metal
local NEON, CLOTH = Enum.Material.Neon, Enum.Material.Fabric
local STONE, PALE = Color3.fromRGB(128, 126, 132), Color3.fromRGB(166, 162, 160)
local RED, BLUE = Color3.fromRGB(190, 34, 44), Color3.fromRGB(38, 74, 170)
local OAK, IRON = Color3.fromRGB(112, 72, 40), Color3.fromRGB(58, 60, 70)
local FIRE, GOLD = Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 200, 70)

local function tower(b: K.Brush, foot: Vector3, radius: number, height: number, roof: Color3)
	local base = CFrame.new(foot)
	W.drum(b, radius, height, base * c(0, height / 2, 0), STONE, BRICK)
	W.drum(b, radius * 1.18, 2.4, base * c(0, height + 0.6, 0), PALE, BRICK)
	for i = 0, 5 do
		local at = base * turn(0, i * 60, 0) * c(0, height + 2.8, -radius * 1.02)
		W.box(b, v(radius * 0.56, 2, 1.1), at, PALE, BRICK)
	end
	for i = 0, 1 do
		local window = base * turn(0, i * 56 - 28, 0) * c(0, height * 0.62, -radius - 0.02)
		W.box(b, v(1.5, 3.2, 0.3), window, IRON, METAL)
		W.glow(b, v(0.9, 2.6, 0.5), window, FIRE)
	end
	W.drum(b, radius * 0.8, 3, base * c(0, height + 3, 0), STONE, BRICK)
	K.cone(
		b,
		base * c(0, height + 4.4, 0),
		radius * 1.15,
		radius * 2.3,
		6,
		roof,
		Enum.Material.RoofShingles
	)
	-- Flag on the tip.
	local tip = foot + v(0, height + 4.4 + radius * 2.3, 0)
	W.drum(b, 0.2, 5, CFrame.new(tip + v(0, 1.5, 0)), IRON, METAL)
	W.box(b, v(3.6, 1.7, 0.15), CFrame.new(tip + v(1.9, 3, 0)) * turn(0, 14, 0), roof, CLOTH)
	W.ball(b, 0.7, tip + v(0, 4.2, 0), GOLD, METAL)
end

local function shield(b: K.Brush, at: CFrame, s: number, tint: Color3)
	W.box(b, v(3, 2.4, 0.4) * s, at * CFrame.new(v(0, 0.7, 0) * s), tint, METAL)
	W.box(
		b,
		v(2.12, 2.12, 0.38) * s,
		at * CFrame.new(v(0, -0.5, 0) * s) * turn(0, 0, 45),
		tint,
		METAL
	)
	W.box(b, v(0.5, 3.6, 0.6) * s, at * CFrame.new(v(0, 0.1, 0) * s), GOLD, METAL)
	W.box(b, v(2.9, 0.5, 0.6) * s, at * CFrame.new(v(0, 0.8, 0) * s), GOLD, METAL)
end

local function sword(b: K.Brush, at: CFrame, s: number)
	W.box(
		b,
		v(0.5, 5, 0.15) * s,
		at * CFrame.new(v(0, 1.4, 0) * s),
		Color3.fromRGB(215, 222, 235),
		METAL
	)
	W.box(b, v(1.8, 0.4, 0.4) * s, at * CFrame.new(v(0, -1.2, 0) * s), GOLD, METAL)
	W.box(b, v(0.35, 1.2, 0.35) * s, at * CFrame.new(v(0, -1.9, 0) * s), OAK, WOOD)
end

local function torch(b: K.Brush, at: Vector3)
	W.bar(b, at - v(0, 1.6, -0.6), at, 0.4, OAK, WOOD)
	K.flame(b, at + v(0, 0.2, 0), 1.6, FIRE)
end

local function build(b: K.Brush)
	K.clad(b, { STONE, PALE, Color3.fromRGB(108, 106, 114) }, BRICK, 6)
	-- Main wall with battlements, the keep behind it.
	W.box(b, v(34, 7, 4), c(0, 23, -31), STONE, BRICK)
	K.crenels(b, v(-14, 27.6, -32.6), v(14, 27.6, -32.6), 8, v(2.2, 2.4, 1.3), PALE, BRICK)
	W.box(b, v(26, 16, 24), c(0, 28, -7), STONE, BRICK)
	W.box(b, v(28, 2, 26), c(0, 36.6, -7), PALE, BRICK)
	K.crenels(b, v(-12.4, 38.8, -19.4), v(12.4, 38.8, -19.4), 7, v(2.2, 2.4, 1.3), PALE, BRICK)
	K.both(function(side)
		K.crenels(
			b,
			v(side * 13.4, 38.8, -15),
			v(side * 13.4, 38.8, 4),
			5,
			v(2.2, 2.4, 1.3),
			PALE,
			BRICK
		)
	end)
	tower(b, v(0, 36, -6), 6.5, 11, RED)
	K.light(b, v(0, 34, -24), 50, 1.6, FIRE)
	-- Round window over the gate.
	W.drum(b, 2.7, 0.8, c(0, 30.4, -19.2) * turn(90, 0, 0), PALE, BRICK)
	W.drum(b, 2.1, 1, c(0, 30.4, -19.2) * turn(90, 0, 0), FIRE, NEON)
	for i = 0, 2 do
		W.box(b, v(4.2, 0.35, 1.2), c(0, 30.4, -19.2) * turn(0, 0, i * 60), IRON, METAL)
	end
	-- Coat of arms with two swords above the sign.
	sword(b, c(0, 23, -33.6) * turn(0, 0, 48), 1.15)
	sword(b, c(0, 23, -33.7) * turn(0, 0, -48), 1.15)
	shield(b, c(0, 23, -34), 1.25, RED)

	-- Portcullis pulled up: only its teeth show below the sign.
	for i = -4, 4 do
		W.box(b, v(0.45, 2.2, 0.45), c(i * 3.1, 11.8, -33.4), IRON, METAL)
		W.spike(b, 0.6, 0.8, c(i * 3.1, 10.7, -33.4) * turn(180, 0, 0), IRON, METAL)
	end
	W.box(b, v(27.6, 0.5, 0.5), c(0, 11.9, -33.4), IRON, METAL)
	K.both(function(side)
		tower(b, v(side * 21.2, 15.5, -30), 5.2, 17, if side < 0 then BLUE else RED)
		tower(b, v(side * 21.5, 16, 8.5), 3.8, 13, if side < 0 then RED else BLUE)
		-- Chains of the drawbridge.
		local from, to = v(side * 14.8, 14, -33.6), v(side * 14.4, 0.8, -41.6)
		for i = 0, 6 do
			local link = CFrame.lookAt(from:Lerp(to, i / 6), to) * turn(0, 0, i % 2 * 90)
			W.box(b, v(0.9, 0.3, 1.8), link, IRON, METAL)
		end
		K.banner(
			b,
			c(side * 20.8, 14.8, K.FRONT - 0.9),
			4.4,
			8.4,
			if side < 0 then BLUE else RED,
			GOLD
		)
		torch(b, v(side * 16.4, 8.6, -34.6))
		torch(b, v(side * 25.2, 8.6, -34.6))
		-- Battlements and banners around the enclosure.
		K.crenels(
			b,
			v(side * 26, 18.4, 16),
			v(side * 26, 18.4, 60),
			7,
			v(2.1, 2.8, 1.5),
			PALE,
			BRICK
		)
		for i = 0, 2 do
			K.banner(
				b,
				c(side * 24.9, 16.6, 23 + i * 14) * turn(0, side * 90, 0),
				2.6,
				3.6,
				if i % 2 == 0 then RED else BLUE,
				GOLD
			)
		end
	end)
	-- Planks of the drawbridge and a red carpet behind it.
	for i = 0, 5 do
		W.box(
			b,
			v(26, 0.1, 1.3),
			c(0, 0.16, -41 + i * 1.42),
			if i % 2 == 0 then OAK else OAK:Lerp(K.BLACK, 0.2),
			WOOD
		)
	end
	W.box(b, v(4.6, 0.06, 14), c(0, 0.49, -24), RED, CLOTH)
	for _, x in { -2.5, 2.5 } do
		W.box(b, v(0.4, 0.08, 14), c(x, 0.5, -24), GOLD, CLOTH)
	end
	K.panels(b, function(p, index)
		W.box(
			p,
			v(4.6, 4, 0.4),
			CFrame.identity,
			if index % 2 == 0 then STONE else OAK,
			if index % 2 == 0 then BRICK else WOOD
		)
		if index % 2 == 0 then
			shield(p, c(0, 0.1, -0.4), 0.85, if index % 4 == 0 then BLUE else RED)
		else
			sword(p, c(0, -0.2, -0.35) * turn(0, 0, 40), 0.8)
		end
	end)
end

return {
	dark = Color3.fromRGB(56, 52, 58),
	light = Color3.fromRGB(196, 186, 170),
	wall = BRICK,
	plate = WOOD,
	glow = FIRE,
	accent = GOLD,
	theme = K.theme(STONE, PALE, FIRE, GOLD, BRICK),
	build = build,
} :: K.Look
