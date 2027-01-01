--!strict
-- The far end of the dinosaur planet: a smoking volcano with lava on its slopes, two falls of
-- lava, and between them the skull of a gigantic T-Rex. Its open jaws are a cave with a glowing egg in it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DinoMap = require(ReplicatedStorage.Shared.Util.DinoMap)
local DinoShapes = require(script.Parent.DinoShapes)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local DinoVolcano = {}

local V = Vector3.new
local BONE, BONE_DARK, HOLE = DinoShapes.BONE, DinoShapes.BONE_DARK, DinoShapes.HOLE
local RUST, CLAY, CREAM = DinoShapes.RUST, DinoShapes.CLAY, DinoShapes.CREAM
local BASALT, ASH = DinoShapes.BASALT, DinoShapes.ASH
local LAVA, HOT, AMBER = DinoShapes.LAVA, DinoShapes.HOT, DinoShapes.AMBER

local CHALK, SLATE = Enum.Material.Limestone, Enum.Material.Slate
local NEON, STONE = Enum.Material.Neon, Enum.Material.Sandstone

local part, ghost = Kit.part, WildShapes.ghost

-- The volcano was drawn on a planet with a landmark at -388; it moves with the edge.
local HOME = DinoMap.ORIGIN + DinoMap.LANDMARK.at + V(0, 0, 388)

-- Middle of the volcano and its slope: radius and height of the edges from the foot to the crater.
local MIDDLE = V(0, 0, -500)
local EDGES = {
	{ radius = 184, y = -4 },
	{ radius = 142, y = 50 },
	{ radius = 104, y = 104 },
	{ radius = 72, y = 162 },
	{ radius = 48, y = 222 },
}
local SIDES = 16

local function at(x: number, y: number, z: number): CFrame
	return CFrame.new(HOME + V(x, y, z))
end

local function buildCone(root: Instance, rng: Random)
	local base = CFrame.new(HOME + MIDDLE)
	root = Kit.look(root, "dino_volcano", base * CFrame.Angles(0, math.pi, 0))
	for i = 2, #EDGES do
		local low, high = EDGES[i - 1], EDGES[i]
		local height = high.y - low.y
		Kit.disc(
			root,
			high.radius + 2,
			height,
			(base * CFrame.new(0, low.y + height / 2, 0)).Position,
			BASALT,
			SLATE
		)
		WildShapes.slopes(
			root,
			base * CFrame.new(0, low.y, 0),
			SIDES,
			low.radius,
			high.radius,
			height,
			function(k)
				-- The far side is never seen.
				if k > 4 and k < 12 then
					return nil, 0
				end
				local tint = if (k + i) % 3 == 0
					then RUST:Lerp(BASALT, 0.4)
					elseif (k + i) % 3 == 1 then ASH
					else BASALT
				return tint, rng:NextNumber(0, 16)
			end
		)
	end
	local rim = EDGES[#EDGES]
	Kit.ring(
		root,
		(base * CFrame.new(0, rim.y + 3, 0)).Position,
		rim.radius - 6,
		14,
		12,
		14,
		ASH,
		SLATE
	)
	local pool = (base * CFrame.new(0, rim.y + 5, 0)).Position
	local lava = ghost(Kit.disc(root, rim.radius - 10, 3, pool, HOT, NEON))
	Kit.light(lava, LAVA, 60, 5)
	local vent = ghost(part(root, V(50, 1, 50), CFrame.new(pool), ASH))
	vent.Transparency = 1
	DinoShapes.smoke(vent, 34, 9, Color3.fromRGB(92, 74, 78), 34)
	Kit.emitter(vent, {
		Name = "Sparks",
		Texture = Kit.FIRE,
		Rate = 14,
		Lifetime = NumberRange.new(2, 3.4),
		Speed = NumberRange.new(40, 70),
		SpreadAngle = Vector2.new(26, 26),
		Acceleration = V(0, -40, 0),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(8, 1),
		Color = ColorSequence.new(HOT, LAVA),
	})
	-- Lava runs down the front, broader at every step.
	for index, turn in { -0.62, -0.2, 0.26, 0.7 } do
		for i = #EDGES, 2, -1 do
			local high, low = EDGES[i], EDGES[i - 1]
			local sway = math.sin(i * 1.7 + index * 2) * 0.07
			local before = math.sin((i + 1) * 1.7 + index * 2) * 0.07
			local function point(edge: { radius: number, y: number }, angle: number): Vector3
				local far = edge.radius + 13
				return HOME + MIDDLE + V(math.sin(angle) * far, edge.y + 5, math.cos(angle) * far)
			end
			local wide = 12 + (#EDGES - i) * 3
			local from, to = point(high, turn + before), point(low, turn + sway)
			WildShapes.blade(root, from, to, wide, 7, LAVA, NEON)
		end
	end
end

-- Lava pours out of the rock beside the skull into a pool; `look` is the middle of its foot.
local function buildLavafall(parent: Instance, look: CFrame)
	local root = Kit.look(parent, "dino_lavafall", look)
	for _, side in { -1, 1 } do
		part(root, V(15, 78, 28), look * CFrame.new(side * 12.6, 35, 3), BASALT, SLATE)
	end
	part(root, V(12, 72, 14), look * CFrame.new(0, 32, 4), RUST, STONE)
	local flow = ghost(part(root, V(12, 70, 2), look * CFrame.new(0, 34, -8), LAVA, NEON))
	local pool =
		ghost(Kit.disc(root, 15, 0.8, (look * CFrame.new(0, 0.4, -34)).Position, LAVA, NEON))
	Kit.light(flow, LAVA, 50, 3)
	Kit.light(pool, LAVA, 44, 3)
	local heat = ghost(part(root, V(16, 1, 16), look * CFrame.new(0, 1.4, -32), HOT))
	heat.Transparency = 1
	DinoShapes.smoke(heat, 5, 4, Color3.fromRGB(120, 96, 96), 9)
	Kit.emitter(heat, {
		Name = "Sparks",
		Texture = Kit.SPARKLE,
		Rate = 9,
		Lifetime = NumberRange.new(1, 2.2),
		Speed = NumberRange.new(6, 14),
		SpreadAngle = Vector2.new(30, 30),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(1.4, 0.2),
		Color = ColorSequence.new(HOT, LAVA),
	})
end

-- Towers of layered rock close the gap between the skull and the rim.
local function buildShoulders(root: Instance, rng: Random)
	local tints = { BASALT, RUST, CLAY, CREAM, CLAY }
	for _, side in { -1, 1 } do
		for i, spot in { V(64, 0, -318), V(104, 0, -304), V(122, 0, -326), V(80, 0, -356) } do
			if i == 1 then
				local foot = at(side * spot.X, 0, spot.Z)
				buildLavafall(root, foot * CFrame.Angles(0, math.pi, 0))
				continue
			end
			local tall = ({ 74, 52, 88, 112 })[i]
			local y = -4
			local stand = at(side * spot.X, 0, spot.Z)
				* CFrame.Angles(0, math.pi + side * 0.3 + i * 0.1, 0)
			local tower = Kit.look(root, "dino_tower", stand, V(1, tall / 74, 1))
			for k, tint in tints do
				local step = tall * (0.28 - k * 0.03)
				local wide = 38 - k * 3 + rng:NextNumber(-2, 3)
				local place = at(side * spot.X, y + step / 2, spot.Z)
					* CFrame.Angles(0, side * (0.3 + k * 0.09) + i, 0)
				part(tower, V(wide, step + 1, wide), place, tint, if k == 1 then SLATE else STONE)
				y += step
			end
			if i < 3 then
				DinoShapes.palmFern(root, HOME + V(side * spot.X, y - 1, spot.Z), 20, i, i)
			end
		end
		WildShapes.torch(root, HOME + V(side * 48, 0, -248), 14, BONE_DARK, LAVA, HOT, "dino")
	end
end

-- The skull looks to the landing zone; players walk over the lower jaw into its throat.
local function buildSkull(root: Instance)
	local look = at(0, 0, -300) * CFrame.Angles(0, math.pi, 0)
	root = Kit.look(root, "dino_trex", look)
	local function block(size: Vector3, place: CFrame, tint: Color3, material: Enum.Material?): Part
		return part(root, size, look * place, tint, material or CHALK)
	end
	local function tooth(place: CFrame, width: number, long: number)
		for _, p in
			WildShapes.spike(root, look * place, width, long, Color3.fromRGB(255, 250, 232), CHALK)
		do
			p.CastShadow = false
		end
	end
	local DOWN = CFrame.Angles(math.pi, 0, 0)

	-- Snout in three steps, higher at the back.
	block(V(50, 15, 18), CFrame.new(0, 47, -47), BONE)
	block(V(60, 20, 26), CFrame.new(0, 50, -28), BONE)
	block(V(72, 30, 26), CFrame.new(0, 56, -4), BONE)
	block(V(84, 42, 26), CFrame.new(0, 60, 18), BONE)
	block(V(30, 7, 58), CFrame.new(0, 63, -20) * CFrame.Angles(0.24, 0, 0), BONE_DARK)
	-- Gums and palate.
	ghost(block(V(56, 4, 66), CFrame.new(0, 38.6, -14), RUST, STONE))
	for _, side in { -1, 1 } do
		-- Nostrils, hollow cheeks and burning eyes.
		ghost(block(V(8, 6, 3), CFrame.new(side * 13, 50, -56), HOLE))
		ghost(
			block(
				V(3, 14, 15),
				CFrame.new(side * 35.6, 55, -4) * CFrame.Angles(math.pi / 4, 0, 0),
				HOLE
			)
		)
		ghost(
			block(
				V(19, 17, 3),
				CFrame.new(side * 27, 65, 4.4) * CFrame.Angles(0, 0, side * 0.2),
				HOLE
			)
		)
		local eye = ghost(block(V(10, 9, 3), CFrame.new(side * 26, 65, 3.4), LAVA, NEON))
		ghost(block(V(3, 8, 1.6), CFrame.new(side * 25, 65, 1.4), HOT, NEON))
		Kit.light(eye, LAVA, 60, 4)
		-- Horns above the eyes.
		block(
			V(28, 9, 20),
			CFrame.new(side * 27, 79, 8) * CFrame.Angles(0, 0, side * -0.22),
			BONE_DARK
		)
		tooth(CFrame.new(side * 32, 82, 8) * CFrame.Angles(0.2, 0, side * -0.5), 13, 24)
		-- Hinges.
		block(V(12, 52, 18), CFrame.new(side * 38, 24, 16), BONE)
		block(V(9, 20, 24), CFrame.new(side * 36, 34, 0) * CFrame.Angles(0.5, 0, 0), BONE_DARK)
		-- Lower jaw.
		block(V(9, 11, 56), CFrame.new(side * 32, 4, -12) * CFrame.Angles(0, side * 0.1, 0), BONE)
		block(V(10, 9, 14), CFrame.new(side * 26, 3.4, -44) * CFrame.Angles(0, side * 0.6, 0), BONE)
		for i = 0, 5 do
			local long = if i % 2 == 0 then 16 else 11
			tooth(CFrame.new(side * (31 - i * 1.4), 40, 2 - i * 10) * DOWN, 7.4, long)
			if i < 5 then
				tooth(
					CFrame.new(side * (32 - i * 0.7), 8.6, 0 - i * 9.4),
					6,
					if i % 2 == 0 then 8 else 12
				)
			end
		end
	end
	for i = -2, 2 do
		tooth(CFrame.new(i * 8.6, 40, -52) * DOWN, 7, if i % 2 == 0 then 13 else 9)
	end
	-- A crack in the forehead, and moss.
	ghost(block(V(2, 26, 1), CFrame.new(-9, 67, 4.6) * CFrame.Angles(0, 0, 0.5), HOLE))
	ghost(block(V(34, 3, 20), CFrame.new(16, 81.6, 18), DinoShapes.LIME, Enum.Material.LeafyGrass))
	ghost(
		block(V(10, 16, 2), CFrame.new(-30, 40, -17.4), DinoShapes.FERN, Enum.Material.LeafyGrass)
	)

	-- Throat.
	block(V(76, 44, 8), CFrame.new(0, 20, 27), BASALT, SLATE)
	ghost(block(V(26, 0.4, 66), CFrame.new(0, 0.1, -14), RUST, STONE))
	for i = 0, 3 do
		ghost(
			block(
				V(18, 0.4, 3),
				CFrame.new(0, 0.3, 10 - i * 14),
				if i % 2 == 0 then LAVA else HOT,
				NEON
			)
		)
	end
	Kit.disc(root, 11, 4, (look * CFrame.new(0, 2, 12)).Position, BASALT, SLATE)
	local egg = Kit.ellipsoid(root, V(13, 17, 13), look * CFrame.new(0, 11.5, 12), CREAM)
	egg.CanCollide = true
	for i = -1, 1 do
		local flat = V(13.6 - math.abs(i) * 2.4, 2.2, 13.6 - math.abs(i) * 2.4)
		ghost(
			Kit.ellipsoid(
				root,
				flat,
				look * CFrame.new(0, 11.5 + i * 4.6, 12),
				if i == 0 then LAVA else AMBER,
				NEON
			)
		)
	end
	Kit.light(egg, HOT, 56, 4)
end

function DinoVolcano.build(root: Instance)
	local rng = Random.new(12)
	buildCone(root, rng)
	buildShoulders(root, rng)
	buildSkull(root)
end

return DinoVolcano
