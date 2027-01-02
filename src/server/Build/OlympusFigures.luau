--!strict
-- Figures of the Greek gods planet, all of chunky bricks: marble heroes on pedestals, Atlas with the
-- sky on his back, and Zeus. All of them look along -Z of their frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)
local OlympusShapes = require(script.Parent.OlympusShapes)

local OlympusFigures = {}

local WHITE, MARBLE, SHADE = OlympusShapes.WHITE, OlympusShapes.MARBLE, OlympusShapes.SHADE
local GOLD, AMBER, SKY = OlympusShapes.GOLD, OlympusShapes.AMBER, OlympusShapes.SKY
local ROYAL = OlympusShapes.ROYAL
local SKIN = Color3.fromRGB(226, 158, 112)
local SKIN_DARK = Color3.fromRGB(196, 126, 86)
local CLOTH = Color3.fromRGB(252, 250, 255)
local FOLD = Color3.fromRGB(204, 210, 240)
local BOLT = Color3.fromRGB(255, 226, 60)

local STONE = Enum.Material.Marble
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SMOOTH = Enum.Material.SmoothPlastic

local ghost = DesertShapes.ghost

-- Draws bricks in the units of a figure.
type Pen = {
	box: (
		at: Vector3,
		size: Vector3,
		color: Color3,
		material: Enum.Material?,
		turn: Vector3?
	) -> BasePart,
	bar: (
		from: Vector3,
		to: Vector3,
		thick: number,
		color: Color3,
		material: Enum.Material?
	) -> BasePart,
	disc: (
		at: Vector3,
		radius: number,
		thick: number,
		color: Color3,
		material: Enum.Material?
	) -> BasePart,
}

local function penOf(root: Instance, frame: CFrame, scale: number): Pen
	return {
		-- `turn` in degrees around X, Y and Z.
		box = function(at, size, color, material, turn)
			local tilt = turn or Vector3.zero
			local angles = CFrame.Angles(math.rad(tilt.X), math.rad(tilt.Y), math.rad(tilt.Z))
			return Kit.part(
				root,
				size * scale,
				frame * CFrame.new(at * scale) * angles,
				color,
				material
			)
		end,
		bar = function(from, to, thick, color, material)
			return Kit.beam(
				root,
				frame * (from * scale),
				frame * (to * scale),
				thick * scale,
				color,
				material
			)
		end,
		-- Upright disc that looks forwards.
		disc = function(at, radius, thick, color, material)
			local turned = frame * CFrame.new(at * scale) * CFrame.Angles(0, math.pi / 2, 0)
			return Kit.tube(root, thick * scale, radius * scale, turned, color, material)
		end,
	}
end

local V = Vector3.new

---------------------------------------------------------------------------
-- Statues

-- Legs, skirt and chest that all statues share; about 20 units tall.
local function hero(pen: Pen, dress: boolean)
	if dress then
		pen.box(V(0, 4.6, 0), V(6.4, 9.2, 5), MARBLE, STONE)
		for i = -1, 1 do
			ghost(pen.box(V(i * 2, 4.6, -2.7), V(0.8, 9, 0.6), SHADE, STONE))
		end
	else
		for _, side in { -1, 1 } do
			pen.box(
				V(side * 1.7, 3.4, if side < 0 then -0.7 else 0.7),
				V(2.2, 6.8, 2.4),
				MARBLE,
				STONE
			)
			ghost(
				pen.box(
					V(side * 1.7, 2.6, if side < 0 then -0.9 else 0.5),
					V(2.5, 3, 2.6),
					GOLD,
					STEEL
				)
			)
		end
		pen.box(V(0, 8, 0), V(6.2, 3.4, 4.2), SHADE, STONE)
	end
	ghost(pen.box(V(0, 9.8, 0), V(6, 0.9, 4.4), GOLD, STEEL))
	pen.box(V(0, 13, 0), V(6.4, 6, 3.8), WHITE, STONE)
	pen.box(V(0, 18, 0), V(3.6, 3.8, 3.6), WHITE, STONE)
	for _, side in { -1, 1 } do
		ghost(pen.box(V(side * 0.9, 18.2, -1.9), V(0.9, 0.5, 0.3), SKY, NEON))
	end
end

-- `kind` 0 is a warrior, 1 a goddess with a laurel, 2 an athlete with his disc, 3 a messenger.
function OlympusFigures.statue(parent: Instance, frame: CFrame, height: number, kind: number)
	local root = Kit.look(parent, `olympus_hero{kind}`, frame, Vector3.one * height / 30)
	local base = height * 0.2
	local scale = (height - base) / 23
	local wide = 11 * scale
	for i = 0, 1 do
		local size = V(wide - i * 2, base / 2, wide - i * 2)
		local at = frame * CFrame.new(0, base * (i + 0.5) / 2, 0)
		Kit.part(root, size, at, if i == 0 then SHADE else MARBLE, STONE)
	end
	local rim = V(wide + 0.5, base * 0.12, wide + 0.5)
	ghost(Kit.part(root, rim, frame * CFrame.new(0, base * 0.5, 0), GOLD, STEEL))
	local plate = frame * CFrame.new(0, base * 0.74, -wide / 2 + 0.9)
	ghost(Kit.part(root, V(wide * 0.5, base * 0.22, 0.6), plate, SKY, NEON))

	local pen = penOf(root, frame * CFrame.new(0, base, 0), scale)
	hero(pen, kind == 1)
	if kind == 0 then
		-- Helmet with a crest, spear and round shield.
		pen.box(V(0, 19.6, 0.3), V(4.2, 1.8, 4.2), GOLD, STEEL)
		for i = 0, 3 do
			ghost(pen.box(V(0, 21.4 - i * 0.7, -1.2 + i * 1.3), V(0.9, 2.4, 1.4), ROYAL, SMOOTH))
		end
		pen.bar(V(3.9, 14.6, 0), V(5, 10, -1.6), 1.7, WHITE, STONE)
		pen.bar(V(5, 0, -2), V(5, 24, -2), 0.5, GOLD, STEEL)
		pen.box(V(5, 24, -2), V(1.2, 2.6, 0.5), SKY, NEON)
		pen.bar(V(-3.9, 14.6, 0), V(-4.6, 11, -2.6), 1.7, WHITE, STONE)
		pen.disc(V(-4.4, 10.6, -3.4), 4, 0.8, GOLD, STEEL)
		ghost(pen.disc(V(-4.4, 10.6, -3.6), 3, 0.8, ROYAL, SMOOTH))
		ghost(pen.disc(V(-4.4, 10.6, -3.8), 1.2, 0.8, AMBER, NEON))
	elseif kind == 1 then
		pen.box(V(0, 19.4, 1), V(4.4, 3.2, 3.4), SHADE, STONE)
		pen.box(V(0, 15.6, 2), V(3, 6, 1.4), SHADE, STONE)
		ghost(pen.box(V(0, 20.4, -0.2), V(4.6, 0.7, 4.2), GOLD, STEEL))
		pen.bar(V(3.9, 14.8, 0), V(6.4, 19.6, -0.6), 1.6, WHITE, STONE)
		pen.bar(V(-3.9, 14.8, 0), V(-4.8, 10.6, -2.4), 1.6, WHITE, STONE)
		-- Laurel wreath high up in her hand.
		for i = 1, 8 do
			local angle = i * math.pi / 4
			local at = V(6.6 + math.cos(angle) * 1.9, 22 + math.sin(angle) * 1.9, -0.6)
			ghost(pen.box(at, V(0.7, 1.5, 0.7), GOLD, STEEL, V(0, 0, math.deg(angle) + 20)))
		end
	elseif kind == 2 then
		pen.box(V(0, 20.2, 0.2), V(3.9, 1, 3.9), SHADE, STONE)
		pen.bar(V(3.6, 15, 0), V(7, 17.4, 2), 1.8, WHITE, STONE)
		pen.disc(V(8, 18.6, 1.6), 2.6, 0.9, GOLD, STEEL)
		ghost(pen.disc(V(8, 18.6, 1.4), 1.2, 1, AMBER, NEON))
		pen.bar(V(-3.6, 15, 0), V(-6.6, 12, -3), 1.8, WHITE, STONE)
		ghost(pen.box(V(0, 13, 0), V(1.4, 8, 4.2), ROYAL, SMOOTH, V(0, 0, 42)))
	else
		-- Winged helmet and shoes, staff with two wings.
		pen.box(V(0, 20.2, 0), V(4.4, 1.1, 4.4), GOLD, STEEL)
		for _, side in { -1, 1 } do
			for i = 0, 1 do
				local turn = V(0, 0, -side * (30 + i * 26))
				ghost(
					pen.box(V(side * 2.9, 21.4 - i, 0.4), V(0.8, 3.4 - i, 1.4), WHITE, STONE, turn)
				)
				ghost(
					pen.box(V(side * 3.4, 2 + i, 1), V(0.5, 2.4 - i * 0.6, 1.2), GOLD, STEEL, turn)
				)
				ghost(
					pen.box(V(5.4 + side * 1.6, 20 + i, -1.4), V(0.4, 2.6, 1), WHITE, STONE, turn)
				)
			end
		end
		pen.bar(V(3.8, 14.8, 0), V(5.4, 13.6, -1.4), 1.7, WHITE, STONE)
		pen.bar(V(5.4, 9, -1.4), V(5.4, 22, -1.4), 0.5, GOLD, STEEL)
		ghost(pen.box(V(5.4, 22.4, -1.4), V(1.2, 1.2, 1.2), SKY, NEON, V(45, 0, 45)))
		pen.bar(V(-3.8, 14.8, 0), V(-6.4, 17.6, -1.6), 1.7, WHITE, STONE)
	end
end

-- Atlas kneels and carries the globe of the sky.
function OlympusFigures.atlas(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "olympus_atlas", frame, Vector3.new(1, height / 44, 1))
	local scale = height / 40
	Kit.disc(root, 11, 2.4, frame.Position + V(0, 1.2, 0), SHADE, STONE)
	ghost(Kit.disc(root, 11.2, 0.6, frame.Position + V(0, 1.8, 0), GOLD, STEEL))
	local pen = penOf(root, frame * CFrame.new(0, 2.2, 0), scale)
	-- One knee on the ground, the other one up.
	pen.box(V(3.6, 2, 2), V(4, 4, 9), MARBLE, STONE)
	pen.box(V(3.6, 5, -1.4), V(4.2, 7, 4), WHITE, STONE, V(18, 0, 0))
	pen.box(V(-3.8, 4.4, -4.6), V(3.8, 8.8, 3.8), MARBLE, STONE)
	pen.box(V(-3.8, 8.4, -1.6), V(4.2, 4, 8.6), WHITE, STONE)
	pen.box(V(0, 9.6, 0.6), V(9.6, 4, 6.4), SHADE, STONE)
	ghost(pen.box(V(0, 11.6, 0.6), V(9.4, 1, 6.4), GOLD, STEEL))
	pen.box(V(0, 16, -0.6), V(10, 8.4, 5.6), WHITE, STONE, V(-12, 0, 0))
	pen.box(V(0, 20.6, -4), V(4.6, 4.8, 4.6), WHITE, STONE, V(-18, 0, 0))
	pen.box(V(0, 18.6, -6), V(3.8, 3, 1.6), SHADE, STONE)
	for _, side in { -1, 1 } do
		ghost(pen.box(V(side * 1.1, 21, -6.3), V(1.1, 0.6, 0.4), SKY, NEON))
		pen.bar(V(side * 6, 18.6, 0), V(side * 10, 21, 0), 3.2, WHITE, STONE)
		pen.bar(V(side * 10, 20.4, 0), V(side * 8.6, 26.6, 0), 2.9, MARBLE, STONE)
	end
	local globe =
		pen.box(V(0, 31, 1), Vector3.one * 19, Color3.fromRGB(36, 62, 160), SMOOTH) :: Part
	globe.Shape = Enum.PartType.Ball
	local middle = frame * CFrame.new(0, 2.2 + 31 * scale, scale)
	for i = 0, 2 do
		local at = middle * CFrame.Angles(0.4, i * math.pi / 3, 0)
		ghost(Kit.tube(root, 0.9 * scale, 9.8 * scale, at, GOLD, STEEL))
	end
	-- Stars on the sky.
	for i = 1, 8 do
		local way = CFrame.Angles(0, i * 2.4, 0) * CFrame.Angles(-0.9 + i * 0.15, 0, 0)
		local at = middle * way * CFrame.new(0, 0, -9.5 * scale) * CFrame.Angles(0, 0, 0.785)
		ghost(Kit.part(root, V(1.3, 1.3, 0.8) * scale, at, if i % 3 == 0 then AMBER else SKY, NEON))
	end
end

---------------------------------------------------------------------------
-- Zeus

local ZEUS = 1.9 -- studs per unit, he is 61 units tall
local HAND = V(17, 60, -1) -- his right one, high up in the air
local SHOULDER = V(11.4, 41.5, 0)

local function zeusBody(pen: Pen)
	for _, side in { -1, 1 } do
		-- Sandals and legs.
		pen.box(V(side * 5, 1.2, -1.4), V(6, 2.4, 11), GOLD, STEEL)
		pen.box(V(side * 5, 8, 0), V(5.6, 13, 5.8), SKIN)
		for i = 0, 1 do
			ghost(pen.box(V(side * 5, 5 + i * 4.4, 0), V(6.1, 1, 6.3), GOLD, STEEL))
		end
	end
	-- Skirt of the toga with folds.
	pen.box(V(0, 17, 0), V(19, 9, 12), CLOTH)
	pen.box(V(0, 24, 0), V(17, 7, 10.6), CLOTH)
	for i = -3, 3 do
		local tall = 13 + i % 2 * 2
		local at = V(i * 2.7, 26.6 - tall / 2, -6.1)
		ghost(pen.box(at, V(1, tall, 0.9), if i % 2 == 0 then FOLD else CLOTH, SMOOTH, V(-3, 0, i)))
	end
	ghost(pen.box(V(0, 13.2, 0), V(19.6, 1.3, 12.6), GOLD, STEEL))
	-- Belt with a jewel.
	pen.box(V(0, 27.6, 0), V(17.6, 2.4, 11.2), GOLD, STEEL)
	ghost(pen.box(V(0, 27.6, -5.8), V(3.4, 3.4, 0.8), SKY, NEON, V(0, 0, 45)))
	-- Mighty chest.
	pen.box(V(0, 32, 0), V(15, 7, 9), SKIN)
	pen.box(V(0, 39.4, 0), V(19, 8.8, 10.4), SKIN)
	for _, side in { -1, 1 } do
		pen.box(V(side * 4.4, 39.6, -5.1), V(8, 6.4, 1.6), SKIN)
		for i = 0, 1 do
			ghost(pen.box(V(side * 2.7, 33.8 - i * 3, -4.6), V(4.4, 2.3, 0.8), SKIN_DARK))
		end
	end
	-- Sash over his left shoulder.
	for _, z in { -6.3, 5.6 } do
		pen.box(V(-2.4, 36.4, z), V(7, 23, 1), CLOTH, SMOOTH, V(0, 0, 40))
	end
	ghost(pen.box(V(-4.4, 38.6, -6.7), V(1.2, 23, 0.8), GOLD, STEEL, V(0, 0, 40)))
	ghost(pen.box(V(-0.4, 34.2, -6.7), V(1.2, 23, 0.8), ROYAL, SMOOTH, V(0, 0, 40)))
	pen.box(V(-10.6, 43.6, 0), V(8, 3.4, 11.6), CLOTH, SMOOTH, V(0, 0, 12))
	-- Cape.
	pen.box(V(0, 28, 7.4), V(21, 33, 1.4), ROYAL, Enum.Material.Fabric, V(-6, 0, 0))
	ghost(pen.box(V(0, 11.6, 9.2), V(22, 1.6, 1.8), GOLD, STEEL))
	-- Left arm: he points at the plateau.
	pen.box(V(-12.4, 40.6, 0), V(6.4, 6.4, 7), SKIN)
	pen.bar(V(-13, 40, 0), V(-17.6, 33, -3), 5.4, SKIN)
	pen.bar(V(-17.4, 33.6, -2), V(-19, 36, -14), 4.8, SKIN)
	ghost(pen.bar(V(-18.2, 35, -8), V(-18.7, 35.6, -11.6), 5.6, GOLD, STEEL))
	pen.box(V(-19.1, 36.2, -15.4), V(4.8, 4, 4.4), SKIN)
	pen.bar(V(-18.2, 36.8, -16), V(-18.6, 37.4, -22), 1.6, SKIN)
end

local function zeusHead(pen: Pen)
	pen.box(V(0, 44.8, 0), V(6, 3, 6), SKIN_DARK)
	pen.box(V(0, 50.4, -0.6), V(10, 9.6, 9.4), SKIN)
	pen.box(V(0, 50, -5.8), V(2, 3.4, 2), SKIN_DARK)
	for _, side in { -1, 1 } do
		ghost(pen.box(V(side * 2.7, 51.4, -5.4), V(2.7, 1.3, 0.6), SKY, NEON))
		pen.box(V(side * 2.7, 53, -5.6), V(3.8, 1.2, 1.4), CLOTH, SMOOTH, V(0, 0, side * 16))
		-- Moustache, beard and hair.
		pen.box(V(side * 2.3, 47.8, -6.2), V(4.4, 1.6, 1.8), CLOTH, SMOOTH, V(0, 0, side * 14))
		pen.box(V(side * 4.6, 46.6, -3), V(2.6, 7, 6.6), CLOTH)
		pen.box(V(side * 5.8, 50, 1.6), V(2.6, 10, 7), CLOTH, SMOOTH, V(0, 0, side * 6))
		pen.box(V(side * 6, 44.8, 3.4), V(3, 6, 5), FOLD, SMOOTH, V(0, 0, side * 14))
	end
	pen.box(V(0, 45, -5.4), V(8.4, 4.6, 3.6), CLOTH)
	pen.box(V(0, 41.6, -6.4), V(6.6, 4.6, 3.2), FOLD)
	pen.box(V(0, 38.4, -7), V(4.4, 4, 2.6), CLOTH)
	pen.box(V(0, 35.8, -7.2), V(2.4, 3, 2), FOLD)
	pen.box(V(0, 55.8, 0), V(11.4, 2.8, 10.8), CLOTH)
	pen.box(V(0, 50, 5), V(11, 13, 3.6), CLOTH)
	-- Wreath of golden leaves, open in front.
	ghost(pen.box(V(0, 54.6, 0), V(12.2, 1, 11.6), GOLD, STEEL))
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			local angle = side * (24 + i * 32)
			local way = CFrame.Angles(0, math.rad(-angle), 0).LookVector
			local at = V(0, 55.8, 0) + V(way.X * 6.6, i % 2 * 0.6, way.Z * 6.4)
			local turn = V(-24, -angle, side * 24)
			ghost(pen.box(at, V(1.9, 3.8, 0.9), if i % 2 == 0 then GOLD else AMBER, STEEL, turn))
		end
	end
end

-- Right arm with the bolt, one model that clients swing around the shoulder.
local function zeusArm(root: Instance, frame: CFrame)
	local arm = Instance.new("Model")
	arm.Name = "Arm"
	local pen = penOf(arm, frame, ZEUS)
	local elbow = V(19, 49, 1)
	pen.box(SHOULDER, V(7, 7, 7.6), SKIN)
	ghost(pen.box(SHOULDER + V(0.6, 2.6, 0), V(7.4, 2.4, 8.4), GOLD, STEEL, V(0, 0, 14)))
	pen.bar(SHOULDER, elbow, 5.8, SKIN)
	pen.bar(elbow - V(0, 1.6, 0), HAND - V(0, 2, 0), 5, SKIN)
	ghost(pen.bar(elbow + V(-0.6, 3, -0.6), elbow + V(-1.2, 6, -1), 5.8, GOLD, STEEL))
	pen.box(HAND, V(5, 4.8, 5), SKIN)
	-- Classic zigzag: two long strokes that overlap in the middle.
	local along = V(0.86, -0.22, -0.46).Unit
	local aside = V(0.2, 0.97, 0).Unit
	local points = { { -21, 0 }, { -3, 3.6 }, { -6, -2.6 }, { 6, 2.6 }, { 3, -3.6 }, { 21, 0 } }
	local thick = { 2.6, 2.2, 4, 2.2, 2.6 }
	local core: BasePart? = nil
	for i = 2, #points do
		local a = HAND + along * points[i - 1][1] + aside * points[i - 1][2]
		local b = HAND + along * points[i][1] + aside * points[i][2]
		local reach = (b - a).Unit * 0.7
		local bolt = ghost(pen.bar(a - reach, b + reach, thick[i - 1], BOLT, NEON))
		-- A golden edge keeps its shape readable in front of the white mountain.
		local edge = ghost(pen.bar(a - reach, b + reach, thick[i - 1] + 1.1, GOLD, NEON))
		edge.Transparency = 0.55
		if i == 4 then
			core = bolt
		end
	end
	for _, share in { -1, 1 } do
		local tip = HAND + along * 21 * share
		ghost(pen.bar(tip, tip + along * 6 * share, 1.3, BOLT, NEON))
	end
	if core then
		Kit.light(core, BOLT, 60, 4)
		Kit.emitter(core, {
			Name = "Sparks",
			Texture = Kit.SPARKLE,
			Rate = 26,
			Lifetime = NumberRange.new(0.4, 0.9),
			Speed = NumberRange.new(18, 40),
			SpreadAngle = Vector2.new(180, 180),
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(4.5, 0),
			Color = ColorSequence.new(WHITE, BOLT),
		})
	end
	arm.WorldPivot = frame * CFrame.new(SHOULDER * ZEUS)
	arm.Parent = root
end

-- Rings and rays of light behind his back.
local function zeusAura(root: Instance, frame: CFrame)
	local middle = frame * CFrame.new(V(0, 44, 11) * ZEUS)
	local function around(
		count: number,
		distance: number,
		size: Vector3,
		tint: Color3,
		shift: number
	)
		for i = 1, count do
			local at = middle
				* CFrame.Angles(0, 0, (i + shift) / count * math.pi * 2)
				* CFrame.new(0, distance * ZEUS, 0)
			ghost(Kit.part(root, size * ZEUS, at, tint, NEON))
		end
	end
	local glow =
		Kit.tube(root, 0.6, 25 * ZEUS, middle * CFrame.Angles(0, math.pi / 2, 0), AMBER, NEON)
	ghost(glow).Transparency = 0.72
	around(18, 26, V(9.2, 1.8, 1.4), GOLD, 0)
	around(20, 31, V(9.9, 0.9, 1), AMBER, 0)
	around(10, 38, V(1.9, 11, 1.2), GOLD, 0)
	around(10, 36, V(1.2, 6.6, 1), WHITE, 0.5)
	local lamp = ghost(Kit.part(root, Vector3.one, frame * CFrame.new(V(0, 40, -26) * ZEUS), AMBER))
	lamp.Transparency = 1
	Kit.light(lamp, AMBER, 60, 2)
	Kit.emitter(glow, {
		Name = "Aura",
		Texture = Kit.SPARKLE,
		Rate = 24,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(4, 12),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0),
		Color = ColorSequence.new(AMBER, WHITE),
	})
end

-- `hand` is where the bolt is held; everything else follows from it.
function OlympusFigures.zeus(root: Instance, hand: Vector3)
	local frame = CFrame.new(hand) * CFrame.Angles(0, math.pi, 0) * CFrame.new(-HAND * ZEUS)
	local model = Kit.taggedModel(root, "Zeus", Contract.TAG_THROWER)
	local pen = penOf(model, frame, ZEUS)
	zeusBody(pen)
	zeusHead(pen)
	zeusAura(model, frame)
	zeusArm(model, frame)
end

return table.freeze(OlympusFigures)
