--!strict
-- What makes the Greek gods planet rich: the chariot of the sun in the sky, far golden peaks, a
-- theatre, the oracle, owls of Athena, a sundial, an altar, banners and waterfalls at the rim.
-- What looks somewhere looks along -Z of its frame; every frame stands on the ground.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)
local OlympusMap = require(ReplicatedStorage.Shared.Util.OlympusMap)
local OlympusShapes = require(script.Parent.OlympusShapes)
local WonderShapes = require(script.Parent.WonderShapes)

local OlympusWonders = {}

local WHITE, MARBLE, SHADE = OlympusShapes.WHITE, OlympusShapes.MARBLE, OlympusShapes.SHADE
local GOLD, AMBER, SKY = OlympusShapes.GOLD, OlympusShapes.AMBER, OlympusShapes.SKY
local ROSE, ROYAL, INK = OlympusShapes.ROSE, OlympusShapes.ROYAL, OlympusShapes.INK
local SUN = Color3.fromRGB(255, 176, 50)
local BERRY, LEAF = Color3.fromRGB(150, 70, 190), Color3.fromRGB(110, 166, 84)
local FAR = Color3.fromRGB(186, 190, 232)

local STONE, STEEL = Enum.Material.Marble, Enum.Material.Metal
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local CLOTH = Enum.Material.Fabric

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up

local function vapour(at: Instance, size: number, rate: number, tint: Color3)
	Kit.emitter(at, {
		Name = "Vapour",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(2.5, 4),
		Speed = NumberRange.new(3, 6),
		SpreadAngle = Vector2.new(12, 12),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(size, size * 3),
		Transparency = NumberSequence.new(0.55, 1),
		Color = ColorSequence.new(tint),
		LightInfluence = 0.3,
	})
end

-- Galloping horse with wings, about 20 * `s` long.
local function wingedHorse(root: Instance, frame: CFrame, s: number, beat: number)
	local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?)
		trim(root, size * s, frame * (CFrame.new(at.Position * s) * at.Rotation), color, material)
	end
	box(V(5, 5.6, 12), CFrame.new(0, 9, 0), WHITE)
	box(V(3.4, 9, 4.4), CFrame.new(0, 14, -7) * CFrame.Angles(-0.6, 0, 0), WHITE)
	box(V(3, 3.4, 7), CFrame.new(0, 17.6, -11) * CFrame.Angles(-0.4, 0, 0), WHITE)
	box(V(1.4, 10, 2.6), CFrame.new(0, 15.6, -5) * CFrame.Angles(-0.6, 0, 0), GOLD)
	box(V(1.6, 2.4, 9), CFrame.new(0, 10, 9.6) * CFrame.Angles(0.3, 0, 0), GOLD)
	box(V(5.4, 1.4, 4), CFrame.new(0, 9.4, -3.4), ROYAL)
	for _, side in { -1, 1 } do
		-- Front legs forwards, hind legs backwards.
		local front = CFrame.new(side * 1.7, 5.4, -7.4 - side * 1.4) * CFrame.Angles(0.9, 0, 0)
		box(V(1.7, 8, 1.9), front, SHADE)
		local back = CFrame.new(side * 1.7, 5, 7 + side * 1.2) * CFrame.Angles(-0.8, 0, 0)
		box(V(1.7, 8, 1.9), back, SHADE)
		for i = 0, 2 do
			local feather = CFrame.new(side * 2.4, 11.4, -1.6 + i * 2.4)
				* CFrame.Angles(0, side * i * -0.22, side * (beat - i * 0.16))
				* CFrame.new(side * (7.6 - i * 1.2), 0, 0)
			box(V(15 - i * 2.4, 0.8, 3), feather, if i == 1 then GOLD else WHITE)
		end
	end
end

-- Helios crosses the sky, the sun itself is behind him.
local function buildSun(root: Instance, rng: Random)
	local at = OlympusMap.ORIGIN + V(-318, 196, -210)
	local viewer = OlympusMap.ORIGIN + OlympusMap.LANDING
	local flight = CFrame.lookAt(at, at + V(0.86, 0.14, 0.44))
	OlympusShapes.chariot(root, flight, 30)
	for i, side in { -1, 1 } do
		local horse = flight * CFrame.new(side * 11, 2, -52 - i * 3)
		wingedHorse(root, horse, 2.1, if side < 0 then 0.7 else 0.45)
		local rein = flight * V(side * 11, 26, -56)
		ghost(Kit.beam(root, flight * V(side * 3, 24, -6), rein, 0.7, GOLD, STEEL))
	end

	local sun = CFrame.lookAt(at, viewer) * CFrame.new(6, 16, 62)
	local round = sun * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(root, 3, 40, round, SUN, NEON))
	ghost(Kit.tube(root, 4, 31, round, AMBER, NEON))
	ghost(Kit.tube(root, 1, 54, round, AMBER, NEON)).Transparency = 0.8
	for i = 0, 15 do
		local long = if i % 2 == 0 then 26 else 15
		local ray = sun * CFrame.Angles(0, 0, i * math.pi / 8) * CFrame.new(0, 45 + long / 2, 0)
		trim(root, V(if i % 2 == 0 then 6 else 4, long, 2), ray, GOLD, STEEL)
	end
	-- Clouds under the wheels, and sparks in the track.
	for i = 0, 3 do
		local puff = flight * CFrame.new(i % 2 * 14 - 7, -7 - i * 2, 14 + i * 22)
		local size = V(40 - i * 5, 11, 24)
		OlympusShapes.cloud(root, puff, size, 2, if i % 2 == 0 then ROSE else WHITE, rng)
	end
	local track = trim(root, V(16, 4, 4), flight * CFrame.new(0, 6, 18), AMBER)
	track.Transparency = 1
	Kit.emitter(track, {
		Name = "Track",
		Texture = Kit.SPARKLE,
		Rate = 14,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(14, 24),
		EmissionDirection = Enum.NormalId.Back,
		SpreadAngle = Vector2.new(12, 12),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0),
		Color = ColorSequence.new(AMBER, SUN),
	})
end

-- Pale mountains far away with tips of gold.
local function buildHorizon(root: Instance)
	for i, place in
		{
			{ 38, 540, 170 },
			{ 84, 500, 130 },
			{ 124, 480, 116 },
			{ -40, 540, 190 },
			{ -92, 500, 150 },
		}
	do
		local at = WonderShapes.outside(OlympusMap.ORIGIN, place[1], place[2])
		local height = place[3]
		local foot = at * CFrame.new(0, -14, 0) * CFrame.Angles(0, i, 0)
		local tint = FAR:Lerp(ROSE, i % 3 * 0.3)
		WonderShapes.peak(root, foot, height * 1.1, height, tint, Enum.Material.Slate)
		local tip = foot * CFrame.new(0, height * 0.72, 0)
		WonderShapes.peak(root, tip, height * 0.33, height * 0.3, GOLD, STEEL)
	end
end

-- Cloth that hangs between two columns of the rim.
function OlympusWonders.banner(root: Instance, frame: CFrame, index: number)
	trim(root, V(9, 19, 0.5), frame, if index % 2 == 0 then ROYAL else WHITE, CLOTH)
	trim(root, V(4, 4, 0.9), frame * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, 0.785), GOLD, STEEL)
end

-- Bright water over the wall of the rim; `frame` lies at the foot of the wall and looks outwards.
function OlympusWonders.waterfall(root: Instance, frame: CFrame)
	trim(root, V(16, 17, 1.4), frame * CFrame.new(0, 8, 0.4), SKY, NEON).Transparency = 0.35
	trim(root, V(5, 17, 1.8), frame * CFrame.new(-2, 8, 0.5), WHITE, NEON).Transparency = 0.3
	local pool = (frame * CFrame.new(0, 0, 6)).Position
	ghost(disc(root, 13, 0.2, up(pool, 0.08), SKY, NEON)).Transparency = 0.4
	for _, side in { -1, 1 } do
		local puff = frame * CFrame.new(side * 10, 1, 4)
		ghost(Kit.ellipsoid(root, V(12, 6, 9), puff, WHITE, SMOOTH))
	end
	local mist = trim(root, V(12, 0.4, 5), CFrame.new(up(pool, 0.6)), WHITE)
	mist.Transparency = 1
	vapour(mist, 4, 4, WHITE)
end

-- Half round theatre with a stage; the two masks laugh and wonder.
function OlympusWonders.theatre(root: Instance, frame: CFrame)
	disc(root, 17.6, 0.6, frame * V(0, 0.1, 0), SHADE, STONE)
	disc(root, 7.4, 0.8, frame * V(0, 0.3, 0), WHITE, STONE)
	ghost(disc(root, 4, 0.3, frame * V(0, 0.7, 0), AMBER, NEON))
	for tier = 0, 2 do
		local radius, high = 9.4 + tier * 3.2, 2 + tier * 1.9
		for i = -2, 2 do
			local seat = frame
				* CFrame.Angles(0, i * 0.62, 0)
				* CFrame.new(0, high / 2 + 0.2, radius)
			local tint = if (tier + i) % 2 == 0 then MARBLE else WHITE
			part(root, V(radius * 0.66, high, 3.4), seat, tint, STONE)
		end
	end
	for i = -1, 1 do
		local foot = frame * V(i * 8, 0.4, -10.5 - (1 - math.abs(i)) * 3)
		OlympusShapes.column(root, foot, 14, 1.2, false, true)
	end
	part(root, V(20, 1.6, 2.4), frame * CFrame.new(0, 15, -12), GOLD, STEEL)
	for _, side in { -1, 1 } do
		-- They look to the seats.
		local mask = frame * CFrame.new(side * 4, 8, -11.6) * CFrame.Angles(0, math.pi, 0)
		trim(root, V(4.6, 5.4, 1), mask, if side < 0 then GOLD else WHITE)
		for _, x in { -1, 1 } do
			local tilt = CFrame.Angles(0, 0, x * side * 0.35)
			trim(root, V(1.2, 0.8, 0.4), mask * CFrame.new(x * 1.1, 1, -0.5) * tilt, INK)
		end
		local mouth = V(2.4, if side < 0 then 0.9 else 1.9, 0.4)
		trim(root, mouth, mask * CFrame.new(0, -1.3, -0.5), INK)
	end
end

-- Bowl on three legs over a crack from which coloured steam rises.
function OlympusWonders.oracle(root: Instance, frame: CFrame)
	disc(root, 7, 1.2, frame * V(0, 0.5, 0), SHADE, STONE)
	disc(root, 5.4, 1.2, frame * V(0, 1.5, 0), WHITE, STONE)
	local crack = frame * CFrame.new(0, 2.15, 0) * CFrame.Angles(0, 0.5, 0)
	trim(root, V(1.2, 0.3, 8), crack, BERRY, NEON)
	for i = 0, 2 do
		local out = frame * CFrame.Angles(0, i * 2.1, 0)
		Kit.beam(root, out * V(0, 2, -4), out * V(0, 9.4, -2.4), 0.8, GOLD, STEEL)
	end
	disc(root, 3.4, 1.8, frame * V(0, 9.6, 0), GOLD, STEEL)
	ghost(disc(root, 2.8, 0.3, frame * V(0, 10.6, 0), BERRY, NEON))
	local steam = trim(root, V(3, 0.4, 3), frame * CFrame.new(0, 10.8, 0), BERRY)
	steam.Transparency = 1
	vapour(steam, 2.4, 5, Color3.fromRGB(206, 160, 255))
end

-- Owl of Athena on a column.
function OlympusWonders.owl(root: Instance, frame: CFrame, height: number)
	local perch = height - 9
	OlympusShapes.column(root, frame.Position, perch, 2, false, true)
	local foot = frame * CFrame.new(0, perch, 0)
	trim(root, V(5, 6, 4.4), foot * CFrame.new(0, 3.4, 0), GOLD, STEEL)
	trim(root, V(3.4, 4, 0.6), foot * CFrame.new(0, 3, -2.3), WHITE, STONE)
	trim(root, V(5.6, 4, 4.6), foot * CFrame.new(0, 7.4, -0.2), GOLD, STEEL)
	for _, side in { -1, 1 } do
		trim(root, V(1.2, 5.6, 4), foot * CFrame.new(side * 2.9, 3.4, 0.5), ROYAL)
		trim(root, V(2, 2, 0.5), foot * CFrame.new(side * 1.3, 7.7, -2.6), SKY, NEON)
		local ear = foot * CFrame.new(side * 2, 9.8, -0.4) * CFrame.Angles(0, 0, side * -0.4)
		trim(root, V(1, 2.2, 1.4), ear, GOLD, STEEL)
	end
	trim(root, V(0.8, 1.4, 0.8), foot * CFrame.new(0, 6.8, -2.8), SUN)
end

-- Large sundial; its pointer throws no real shadow, but the hours glow.
function OlympusWonders.sundial(root: Instance, frame: CFrame)
	disc(root, 11, 0.8, frame * V(0, 0.2, 0), SHADE, STONE)
	disc(root, 9.8, 0.8, frame * V(0, 0.6, 0), WHITE, STONE)
	ghost(disc(root, 4, 0.3, frame * V(0, 1, 0), GOLD, STEEL))
	for i = 0, 11 do
		local hour = frame * CFrame.Angles(0, i * math.pi / 6, 0) * CFrame.new(0, 1.05, -8)
		local main = i % 3 == 0
		local size = V(if main then 1.4 else 0.8, 0.3, if main then 3 else 2)
		trim(root, size, hour, if main then AMBER else ROYAL, if main then NEON else SMOOTH)
	end
	Kit.wedge(root, V(1, 8, 8), frame * CFrame.new(0, 4.8, 0), GOLD, STEEL)
end

function OlympusWonders.altar(root: Instance, frame: CFrame)
	part(root, V(13, 1.2, 9), frame * CFrame.new(0, 0.6, 0), SHADE, STONE)
	part(root, V(9, 4.6, 5), frame * CFrame.new(0, 3.4, 0), MARBLE, STONE)
	part(root, V(10.4, 1, 6), frame * CFrame.new(0, 6.2, 0), WHITE, STONE)
	trim(root, V(3.4, 5, 6.3), frame * CFrame.new(0, 4.4, 0), ROYAL, CLOTH)
	-- Fruits and a golden cup for the gods.
	for i, tint in { BERRY, SUN, LEAF, Color3.fromRGB(236, 70, 80) } do
		local fruit = frame
			* CFrame.new(i * 2 - 5, 7.4, i % 2 * 1.4 - 0.7)
			* CFrame.Angles(0, i, 0.3)
		trim(root, V(1.6, 1.5, 1.6), fruit, tint)
	end
	trim(root, V(1.4, 2.4, 1.4), frame * CFrame.new(4.2, 7.8, 0), GOLD, STEEL)
end

function OlympusWonders.build(root: Instance, rng: Random)
	buildSun(root, rng)
	buildHorizon(root)
	-- Urns with flowers along the golden path.
	for i, z in { 118, -52, -124 } do
		for _, side in { -1, 1 } do
			local foot = CFrame.new(OlympusMap.ORIGIN + V(side * 11, 0, z)) * CFrame.Angles(0, i, 0)
			trim(root, V(2.4, 1.6, 2.4), foot * CFrame.new(0, 0.8, 0), GOLD, STEEL)
			trim(root, V(3.6, 2.6, 3.6), foot * CFrame.new(0, 2.8, 0), WHITE, STONE)
			trim(root, V(4.2, 1.6, 4.2), foot * CFrame.new(0, 4.7, 0), LEAF, Enum.Material.Grass)
			local bloom = foot * CFrame.new(0, 5.6, 0) * CFrame.Angles(0, 0.8, 0)
			trim(root, V(2.6, 1, 2.6), bloom, if i % 2 == 0 then BERRY else ROSE)
		end
	end
end

return table.freeze(OlympusWonders)
