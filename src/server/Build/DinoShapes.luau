--!strict
-- Shapes for the dinosaur planet: palm ferns, monkey tail trees, skeletons, skulls, nests, geysers,
-- towers of layered rock, craters and amber. What looks somewhere looks along -Z of its frame.

local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local DinoShapes = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local BONE, BONE_DARK = rgb(246, 234, 204), rgb(206, 184, 144)
local RUST, CLAY, CREAM = rgb(176, 78, 46), rgb(214, 124, 68), rgb(238, 196, 136)
local BASALT, ASH = rgb(58, 48, 54), rgb(98, 82, 84)
local FERN, OLIVE, LIME = rgb(52, 138, 66), rgb(110, 140, 48), rgb(176, 206, 70)
local JADE = rgb(24, 122, 104)
local BARK, BARK_DARK = rgb(128, 84, 54), rgb(88, 56, 44)
local LAVA, HOT = rgb(255, 92, 24), rgb(255, 184, 60)
local AMBER = rgb(255, 160, 34)
local CYAN = rgb(70, 225, 235)
local HOLE = rgb(34, 24, 26)

DinoShapes.BONE, DinoShapes.BONE_DARK = BONE, BONE_DARK
DinoShapes.RUST, DinoShapes.CLAY, DinoShapes.CREAM = RUST, CLAY, CREAM
DinoShapes.BASALT, DinoShapes.ASH = BASALT, ASH
DinoShapes.FERN, DinoShapes.OLIVE, DinoShapes.LIME = FERN, OLIVE, LIME
DinoShapes.JADE, DinoShapes.HOLE = JADE, HOLE
DinoShapes.LAVA, DinoShapes.HOT, DinoShapes.AMBER = LAVA, HOT, AMBER

local CHALK, SLATE = Enum.Material.Limestone, Enum.Material.Slate
local WOOD, GRASS = Enum.Material.Wood, Enum.Material.LeafyGrass
local STONE, NEON = Enum.Material.Sandstone, Enum.Material.Neon

local part, disc = Kit.part, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

function DinoShapes.smoke(parent: Instance, size: number, rate: number, tint: Color3, speed: number)
	Kit.emitter(parent, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(2.5, 4.5),
		Speed = NumberRange.new(speed * 0.7, speed),
		SpreadAngle = Vector2.new(9, 9),
		EmissionDirection = Enum.NormalId.Top,
		LightInfluence = 0.7,
		Transparency = NumberSequence.new(0.45, 1),
		Size = NumberSequence.new(size, size * 3),
		Color = ColorSequence.new(tint),
	})
end

-- Tree fern: a thick, ringed trunk under a wide star of leaves.
function DinoShapes.palmFern(
	root: Instance,
	foot: Vector3,
	height: number,
	turn: number,
	index: number
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_palm", frame, Vector3.one * height / 30)
	local knee, top = frame * V(0, height * 0.5, -height * 0.06), frame * V(0, height, 0)
	Kit.beam(root, foot, knee, 3, BARK_DARK, WOOD)
	Kit.beam(root, knee, top, 2.4, BARK, WOOD)
	local tints = if index % 3 == 0
		then { JADE, FERN }
		elseif index % 3 == 1 then { FERN, LIME }
		else { OLIVE, LIME }
	WildShapes.fronds(
		root,
		CFrame.new(top) * CFrame.Angles(0, turn, 0),
		5,
		height * 0.56,
		height * 0.16,
		tints
	)
	ghost(
		part(
			root,
			V(3.4, 2.6, 3.4),
			CFrame.new(top) * CFrame.Angles(0, 0.8, 0),
			if index % 2 == 0 then AMBER else RUST,
			WOOD
		)
	)
end

-- Cycad: a barrel with a stiff crown and a glowing cone.
function DinoShapes.cycad(root: Instance, foot: Vector3, size: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_cycad", frame, Vector3.one * size / 10)
	disc(root, size * 0.26, size * 0.5, up(foot, size * 0.25), BARK_DARK, WOOD)
	WildShapes.fern(root, up(foot, size * 0.46), size * 0.95, turn, 5, { JADE, FERN, LIME })
	local cone = CFrame.new(up(foot, size * 0.72))
	ghost(part(root, V(size * 0.2, size * 0.5, size * 0.2), cone, AMBER, NEON))
end

function DinoShapes.grove(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number,
	rng: Random
)
	for i = 1, 2 do
		local angle = turn + i / 2 * math.pi * 2
		local at = foot + V(math.sin(angle), 0, math.cos(angle)) * radius * 0.55
		DinoShapes.palmFern(root, at, height * (1.14 - i * 0.2), rng:NextNumber(0, 6), i)
	end
	DinoShapes.cycad(root, foot, 9, turn)
end

-- Monkey tail tree: bare trunk and flat umbrellas at the top.
function DinoShapes.monkeytail(root: Instance, foot: Vector3, height: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_monkeytail", frame, Vector3.one * height / 68)
	disc(root, 2.8, height * 0.5, up(foot, height * 0.25), BARK_DARK, WOOD)
	disc(root, 2, height * 0.5, up(foot, height * 0.74), BARK, WOOD)
	for i = 0, 3 do
		local y = height * (0.66 + i * 0.12)
		local long = height * (0.34 - i * 0.05)
		for k = 0, 1 do
			local out = CFrame.new(up(foot, y))
				* CFrame.Angles(0, turn + i * 0.75 + k * math.pi / 2, 0)
			local leaf = part(
				root,
				V(long * 0.24, 2.4, long * 2),
				out,
				if i % 2 == 0 then JADE else FERN,
				GRASS
			)
			ghost(leaf)
			leaf.CastShadow = i == 0
		end
	end
	ghost(disc(root, height * 0.12, 3, up(foot, height * 1.1), LIME, GRASS))
end

local function bone(root: Instance, frame: CFrame, a: Vector3, b: Vector3, thick: number)
	Kit.beam(root, frame * a, frame * b, thick, BONE, CHALK)
end

-- Skeleton of a long-necked dinosaur; its neck still stands upright.
function DinoShapes.longneck(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "dino_longneck", frame, V(1, height / 30, 1))
	local spine = {
		V(0, height * 0.97, -21),
		V(0, height * 0.72, -16),
		V(0, height * 0.5, -10),
		V(0, height * 0.46, -3),
		V(0, height * 0.46, 5),
		V(0, height * 0.32, 12),
		V(2, height * 0.12, 18),
		V(6, 0.4, 23),
	}
	for i = 2, #spine do
		bone(root, frame, spine[i - 1], spine[i], 2.4 - math.abs(i - 4.5) * 0.24)
		if i < 7 then
			local at = CFrame.new(spine[i]) * CFrame.Angles(0.6, 0, 0)
			ghost(part(root, V(1, 3.4, 1.6), frame * at, BONE_DARK, CHALK))
		end
	end
	for i = 0, 4 do
		local z = -8 + i * 3.6
		local y = height * 0.46
		local wide = 6.4 - math.abs(i - 2) * 0.8
		for _, side in { -1, 1 } do
			bone(root, frame, V(0, y, z), V(side * wide, y * 0.62, z), 1)
			bone(
				root,
				frame,
				V(side * wide, y * 0.62, z),
				V(side * wide * 0.7, y * 0.1, z + 0.8),
				0.9
			)
		end
	end
	for _, side in { -1, 1 } do
		bone(root, frame, V(side * 4.6, height * 0.42, -9), V(side * 5.6, 0, -10), 1.9)
		bone(root, frame, V(side * 4.4, height * 0.36, 9), V(side * 5.6, 0, 10.6), 1.9)
	end
	local head = frame * CFrame.new(0, height * 0.99, -24) * CFrame.Angles(-0.2, 0, 0)
	part(root, V(4.4, 4, 5), head, BONE, CHALK)
	part(root, V(3.4, 2, 4), head * CFrame.new(0, -0.9, -4), BONE, CHALK)
	for _, side in { -1, 1 } do
		ghost(part(root, V(0.6, 1.6, 1.6), head * CFrame.new(side * 2.1, 0.5, -0.8), CYAN, NEON))
	end
end

-- Skull of a horned giant that lies on the ground.
function DinoShapes.skull(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "dino_skull", frame, Vector3.one * height / 23)
	local head = frame * CFrame.new(0, height * 0.3, 0) * CFrame.Angles(0.1, 0, 0.05)
	part(root, V(11, height * 0.5, 12), head, BONE, CHALK)
	part(root, V(7, height * 0.34, 8), head * CFrame.new(0, -1.6, -8.6), BONE, CHALK)
	part(
		root,
		V(4.4, 4, 4),
		head * CFrame.new(0, -1, -13.4) * CFrame.Angles(0.5, 0, 0),
		BONE_DARK,
		CHALK
	)
	-- Collar with points.
	for i = -2, 2 do
		local plate = head
			* CFrame.new(0, 1, 6)
			* CFrame.Angles(0, 0, -i * 0.5)
			* CFrame.new(0, height * 0.36, 0)
		part(root, V(7, height * 0.5, 2.4), plate, if i % 2 == 0 then BONE else BONE_DARK, CHALK)
		local tip = plate * CFrame.new(0, height * 0.25, 0)
		ghost(part(root, V(2.6, 2.6, 2), tip * CFrame.Angles(0, 0, math.pi / 4), RUST, STONE))
	end
	for _, side in { -1, 1 } do
		local a, b =
			head * V(side * 3.4, height * 0.24, -3), head * V(side * 6.4, height * 0.46, -10)
		Kit.beam(root, a, b, 2.2, BONE_DARK, CHALK)
		Kit.beam(root, b, head * V(side * 6.6, height * 0.72, -15), 1.3, BONE, CHALK)
		local eye = head * CFrame.new(side * 4.4, 1.6, -4.4)
		ghost(part(root, V(3.4, 3.4, 4), eye * CFrame.Angles(0, 0, math.pi / 4), HOLE))
		ghost(part(root, V(1.4, 1.4, 4.6), eye, HOT, NEON))
	end
	Kit.beam(root, head * V(0, 1.6, -11), head * V(0, height * 0.34, -14), 1.8, BONE_DARK, CHALK)
end

local SHELLS = { rgb(120, 220, 230), rgb(255, 170, 90), rgb(190, 130, 235), rgb(170, 220, 100) }

function DinoShapes.nest(root: Instance, foot: Vector3, radius: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_nest", frame, Vector3.one * radius / 11)
	disc(root, radius * 0.9, 2, up(foot, 1), BARK_DARK, Enum.Material.Ground)
	for i = 1, 7 do
		local at = CFrame.new(up(foot, 2.6))
			* CFrame.Angles(0, turn + i / 7 * math.pi * 2, 0)
			* CFrame.new(0, i % 2 * 0.9, -radius * 0.78)
			* CFrame.Angles(0, 0.2, (i % 3 - 1) * 0.16)
		part(
			root,
			V(radius, 2.4, 2.8),
			at,
			if i % 2 == 0 then BARK else CREAM:Lerp(BARK, 0.5),
			WOOD
		)
	end
	for i = 1, 4 do
		local angle = turn + i / 3 * math.pi * 2
		local far = if i == 4 then 0 else radius * 0.4
		local size = if i == 4 then 7.4 else 5.2
		local at = CFrame.new(
			up(foot, 1.8 + size * 0.46) + V(math.sin(angle), 0, math.cos(angle)) * far
		) * CFrame.Angles(0.14, i, 0.1)
		local shell = SHELLS[i]
		local egg =
			Kit.ellipsoid(root, V(size * 0.78, size, size * 0.78), at, CREAM:Lerp(shell, 0.4))
		egg.CanCollide = true
		-- Speckles.
		ghost(
			Kit.ellipsoid(
				root,
				V(size * 0.82, size * 0.24, size * 0.82),
				at * CFrame.new(0, size * 0.06, 0),
				shell,
				NEON
			)
		)
	end
end

function DinoShapes.geyser(root: Instance, foot: Vector3, radius: number, height: number)
	local wide = radius / 8
	root = Kit.look(root, "dino_geyser", CFrame.new(foot), V(wide, height / 8.6, wide))
	for i = 0, 2 do
		local tint = if i == 1 then rgb(240, 150, 60) else CREAM
		disc(
			root,
			radius * (1 - i * 0.24),
			height / 3 + 0.2,
			up(foot, height * (i + 0.5) / 3),
			tint,
			STONE
		)
	end
	ghost(disc(root, radius * 0.9, 0.3, up(foot, height / 3 + 0.2), CYAN, NEON)).Transparency = 0.2
	local mouth = ghost(disc(root, radius * 0.34, 0.4, up(foot, height + 0.2), CYAN, NEON))
	local vent = ghost(part(root, V(2, 1, 2), CFrame.new(up(foot, height)), CYAN))
	vent.Transparency = 1
	DinoShapes.smoke(vent, 3, 16, rgb(226, 250, 255), 26)
	mouth.Name = "Geyser"
end

-- Tower of layered rock with a hat, hot at its foot.
function DinoShapes.hoodoo(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number
)
	local share = radius / 13
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_hoodoo", frame, V(share, height / 56, share))
	local tints = { BASALT, RUST, CLAY, CREAM, RUST }
	local y = 0
	for i, tint in tints do
		local tall = height * (0.24 - i * 0.02)
		local wide = radius * (1.3 - i * 0.2 + (if i == 5 then 0.5 else 0))
		local at = CFrame.new(up(foot, y + tall / 2)) * CFrame.Angles(0, turn + i * 0.35, 0)
		part(root, V(wide, tall + 1, wide * 0.9), at, tint, if i == 1 then SLATE else STONE)
		y += tall
	end
	local side = CFrame.new(foot) * CFrame.Angles(0, turn + 2, 0) * CFrame.new(0, 0, -radius * 0.62)
	part(
		root,
		V(radius * 0.8, height * 0.4, radius * 0.7),
		side * CFrame.new(0, height * 0.16, 0) * CFrame.Angles(-0.08, 0.4, 0),
		CLAY,
		STONE
	)
	for i = 0, 1 do
		local crack = CFrame.new(foot) * CFrame.Angles(0, turn + i * math.pi + 0.35, 0)
		local slit = crack * CFrame.new(0, height * 0.12, -radius * 0.52) * CFrame.Angles(0, 0, 0.2)
		ghost(part(root, V(1.2, height * 0.2, 1), slit, LAVA, NEON))
	end
	local vent = ghost(part(root, V(4, 1, 4), CFrame.new(up(foot, y)), ASH))
	vent.Transparency = 1
	DinoShapes.smoke(vent, 4, 3, rgb(200, 180, 170), 6)
end

-- Where a meteorite has hit: a rim of broken ground and a glowing stone.
function DinoShapes.crater(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "dino_crater", frame, Vector3.one * radius / 13)
	ghost(disc(root, radius, 0.3, up(foot, 0.1), ASH, SLATE))
	ghost(disc(root, radius * 0.66, 0.3, up(foot, 0.16), HOLE, SLATE))
	ghost(disc(root, radius * 0.44, 0.3, up(foot, 0.22), LAVA, NEON))
	for i = 1, 7 do
		local at = CFrame.new(foot)
			* CFrame.Angles(0, turn + i / 7 * math.pi * 2, 0)
			* CFrame.new(0, height * 0.22, -radius * 0.8)
			* CFrame.Angles(0.5, 0, (i % 3 - 1) * 0.2)
		local size = V(radius * 0.8, height * (0.9 + i % 3 * 0.3), radius * 0.26)
		part(root, size, at, if i % 2 == 0 then BASALT else RUST, SLATE)
	end
	local rock = CFrame.new(up(foot, height * 0.6)) * CFrame.Angles(0.5, turn, 0.6)
	local size = radius * 0.46
	part(root, V(size, size, size), rock, BASALT, Enum.Material.Basalt)
	ghost(
		part(
			root,
			V(size * 0.5, size * 1.1, size * 0.5),
			rock * CFrame.Angles(0.4, 0.4, 0),
			HOT,
			NEON
		)
	)
	ghost(
		part(
			root,
			V(size * 1.1, size * 0.3, size * 0.4),
			rock * CFrame.Angles(0, 0.3, 0.2),
			LAVA,
			NEON
		)
	)
	local heat = ghost(part(root, V(size, 1, size), CFrame.new(up(foot, height)), HOT))
	heat.Transparency = 1
	DinoShapes.smoke(heat, 2.4, 4, rgb(120, 100, 100), 8)
end

-- Block of amber with a small dinosaur in it.
function DinoShapes.amber(
	root: Instance,
	frame: CFrame,
	radius: number,
	height: number,
	index: number
)
	root = Kit.look(root, "dino_amber", frame, V(radius / 8, height / 19, radius / 8))
	local tint = if index % 2 == 0 then rgb(74, 150, 96) else rgb(150, 74, 150)
	local function lump(size: Vector3, at: CFrame, color: Color3)
		ghost(part(root, size, frame * CFrame.new(0, height * 0.36, 0) * at, color))
	end
	lump(V(2.6, 3, 6), CFrame.new(0, 0, 0.4) * CFrame.Angles(0.2, 0, 0), tint)
	lump(V(2.2, 2.4, 3.8), CFrame.new(0, 3.4, -3.6), tint)
	lump(V(1.2, 1.2, 5.4), CFrame.new(0, 0.6, 5) * CFrame.Angles(0.3, 0, 0), tint)
	for _, side in { -1, 1 } do
		lump(V(1, 4, 1.2), CFrame.new(side * 1.2, -2.8, 1), tint)
		lump(V(0.5, 0.7, 0.7), CFrame.new(side * 1.1, 3.8, -4.2), CYAN)
	end
	local block = part(
		root,
		V(radius * 1.25, height, radius * 1.6),
		frame * CFrame.new(0, height * 0.44, 0) * CFrame.Angles(0.08, 0.2, 0.07),
		AMBER,
		Enum.Material.Glass
	)
	block:SetAttribute("Keep", true) -- clear as glass, which the things cannot be
	block.Transparency = 0.42
	block.Reflectance = 0.06
	block.CastShadow = false
	Kit.light(block, AMBER, 26, 1.4)
	for i = 1, 3 do
		local shard = frame
			* CFrame.Angles(0, i * 2.1, 0)
			* CFrame.new(0, height * 0.14, -radius * 0.76)
			* CFrame.Angles(-0.35, 0.5, 0)
		part(
			root,
			V(3.4, height * (0.3 + i * 0.05), 3.4),
			shard,
			if i == 2 then HOT else AMBER,
			if i == 2 then NEON else Enum.Material.Glass
		)
	end
	WildShapes.fern(root, frame.Position, radius, 0, 5, { FERN, JADE })
end

-- Two ribs that meet high above the way, with a vertebra on top. `lean` tips them backwards.
function DinoShapes.ribs(root: Instance, foot: Vector3, span: number, height: number, thick: number)
	root = Kit.look(root, "dino_rib", CFrame.new(foot), V(span / 100, height / 58, thick / 9))
	local pieces = 5
	local top = up(foot, height)
	for _, side in { -1, 1 } do
		local last = foot + V(side * span / 2, -2, 0)
		for i = 1, pieces do
			local angle = i / pieces * math.pi / 2
			local point = foot
				+ V(side * math.cos(angle) ^ 0.75 * span / 2, math.sin(angle) * height, -i * 0.8)
			local wide = thick * (0.62 + i * 0.1)
			local reach = (point - last).Unit * wide * 0.2
			Kit.beam(
				root,
				last - reach,
				point + reach,
				wide,
				if i % 2 == 0 then BONE else BONE:Lerp(BONE_DARK, 0.4),
				CHALK
			)
			last = point
		end
	end
	local at = CFrame.new(top + V(0, 1, -4))
	part(root, V(12, 9, 11), at, BONE, CHALK)
	part(root, V(3.6, 15, 6), at * CFrame.new(0, 9, 2) * CFrame.Angles(0.3, 0, 0), BONE_DARK, CHALK)
	ghost(part(root, V(20, 3.4, 5), at * CFrame.new(0, 1, 0), BONE_DARK, CHALK))
	-- Moss grows on it.
	ghost(part(root, V(8, 1.6, 9), at * CFrame.new(1, 4.8, 0), LIME, GRASS))
end

return table.freeze(DinoShapes)
