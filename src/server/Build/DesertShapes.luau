--!strict
-- Shapes for the pyramid planet: smooth pyramids, obelisks, palms, columns, cacti and bones.
-- The ice planet uses the smooth pyramid as well, very slim ones are its ice spikes.

local Kit = require(script.Parent.Kit)

local DesertShapes = {}

local SANDSTONE = Color3.fromRGB(226, 172, 98)
local PALE = Color3.fromRGB(246, 214, 150)
local TERRACOTTA = Color3.fromRGB(196, 98, 58)
local GOLD = Color3.fromRGB(255, 196, 60)
local TURQUOISE = Color3.fromRGB(50, 235, 215)
local BONE = Color3.fromRGB(248, 236, 206)
local BARK = Color3.fromRGB(134, 88, 52)
local LEAF = Color3.fromRGB(70, 168, 72)
local CACTUS = Color3.fromRGB(64, 148, 88)
local BLOSSOM = Color3.fromRGB(255, 92, 150)

local STONE = Enum.Material.Sandstone
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

DesertShapes.SANDSTONE = SANDSTONE
DesertShapes.PALE = PALE
DesertShapes.TERRACOTTA = TERRACOTTA
DesertShapes.GOLD = GOLD
DesertShapes.TURQUOISE = TURQUOISE
DesertShapes.BONE = BONE
DesertShapes.LEAF = LEAF

local part, disc = Kit.part, Kit.disc

-- Only decoration: nobody bumps into it, and it casts no shadow.
function DesertShapes.ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end
local ghost = DesertShapes.ghost

function DesertShapes.up(foot: Vector3, y: number): Vector3
	return foot + Vector3.new(0, y, 0)
end
local up = DesertShapes.up

-- Smooth pyramid from four corner wedges; `frame` is the middle of its square bottom.
function DesertShapes.pyramid(
	parent: Instance,
	frame: CFrame,
	width: number,
	height: number,
	color: Color3,
	material: Enum.Material
): { BasePart }
	local parts: { BasePart } = {}
	for i = 1, 4 do
		local p = Instance.new("CornerWedgePart")
		p.Anchored = true
		p.Size = Vector3.new(width / 2, height, width / 2)
		-- The tip of a corner wedge is above its corner at +X, -Z.
		p.CFrame = frame
			* CFrame.Angles(0, i * math.pi / 2, 0)
			* CFrame.new(-width / 4, height / 2, width / 4)
		p.Color = if material == NEON then Kit.neonColor(color) else color
		p.Material = material
		p.Parent = parent
		table.insert(parts, p)
	end
	return parts
end

-- One of the smaller pyramids: weathered casing, a glowing seam and a golden tip.
function DesertShapes.smallPyramid(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	doorSide: number
)
	local width = radius * math.sqrt(2) - 2
	local frame = CFrame.new(foot)
	local share = 0.74 -- of the height, where the seam is
	local top = width * (1 - share)
	part(root, Vector3.new(width + 1.6, 2, width + 1.6), frame * CFrame.new(0, 1, 0), PALE, STONE)
	DesertShapes.pyramid(root, frame, width, height, SANDSTONE, STONE)
	-- Slightly larger pieces around the tip cover the casing below.
	local cap = frame * CFrame.new(0, height * share, 0)
	DesertShapes.pyramid(root, cap, top + 1.4, height * (1 - share) + 1.2, GOLD, STEEL)
	ghost(part(root, Vector3.new(top + 1.8, 0.7, top + 1.8), cap, TURQUOISE, NEON))
	-- Courses of stone that stick out a little.
	for i = 1, 4 do
		local y = i * 0.145
		local side = width * (1 - y) + 0.7
		local tint = if i % 2 == 0 then TERRACOTTA else PALE
		local at = frame * CFrame.new(0, height * y, 0)
		ghost(part(root, Vector3.new(side, 0.8, side), at, tint, STONE))
	end
	-- Blind door; `doorSide` is 1 for the side at +X and -1 for the other one.
	local door = frame * CFrame.new(doorSide * (width / 2 - 1), 0, 0)
	part(root, Vector3.new(5, 12, 11), door * CFrame.new(0, 6, 0), PALE, STONE)
	ghost(part(root, Vector3.new(5.2, 8.6, 6), door * CFrame.new(0, 4.3, 0), TERRACOTTA, STONE))
	ghost(part(root, Vector3.new(5.4, 0.6, 9), door * CFrame.new(0, 10, 0), TURQUOISE, NEON))
end

-- Signs that glow: `frame` is the middle of the lowest one, looking out of the stone.
function DesertShapes.glyphs(
	root: Instance,
	frame: CFrame,
	count: number,
	step: number,
	width: number
)
	for i = 1, count do
		local at = frame * CFrame.new(0, (i - 1) * step, 0)
		local kind = i % 4
		local size = Vector3.new(width, step * 0.2, 0.2)
		if kind == 1 then
			size = Vector3.new(width * 0.3, step * 0.62, 0.2)
		elseif kind == 2 then
			at *= CFrame.Angles(0, 0, math.rad(45))
			size = Vector3.new(width * 0.5, width * 0.5, 0.2)
		elseif kind == 3 then
			at *= CFrame.Angles(0, 0, math.rad(-28))
		end
		ghost(part(root, size, at, TURQUOISE, NEON))
	end
end

function DesertShapes.obelisk(root: Instance, foot: Vector3, height: number, lit: boolean)
	part(root, Vector3.new(7, 1.6, 7), CFrame.new(up(foot, 0.8)), TERRACOTTA, STONE)
	part(root, Vector3.new(5.8, 1.6, 5.8), CFrame.new(up(foot, 2.4)), PALE, STONE)
	local body = height - 3.2 - 5
	for i = 0, 2 do
		local width = 4.6 - i * 0.5
		local at = CFrame.new(up(foot, 3.2 + body * (i + 0.5) / 3))
		part(root, Vector3.new(width, body / 3, width), at, SANDSTONE, STONE)
		if i > 0 then
			local band = CFrame.new(up(foot, 3.2 + body * i / 3))
			ghost(part(root, Vector3.new(width + 0.7, 0.7, width + 0.7), band, GOLD, STEEL))
		end
		-- The signs look towards the landing zone.
		local face = CFrame.new(up(foot, 3.2 + body * (i + 0.24) / 3))
			* CFrame.Angles(0, math.pi, 0)
			* CFrame.new(0, 0, -width / 2 - 0.02)
		DesertShapes.glyphs(root, face, 2, body / 6, 2)
	end
	local tip = up(foot, 3.2 + body)
	local tips = DesertShapes.pyramid(root, CFrame.new(tip), 4, 5, GOLD, STEEL)
	local rim = ghost(part(root, Vector3.new(4.3, 0.5, 4.3), CFrame.new(tip), TURQUOISE, NEON))
	for _, p in tips do
		p.Reflectance = 0.15
	end
	if lit then
		Kit.light(rim, TURQUOISE, 34, 1.6)
	end
end

-- Column with a glowing band; a broken one has no capital.
function DesertShapes.column(root: Instance, foot: Vector3, height: number, broken: boolean)
	disc(root, 2.5, 1.2, up(foot, 0.6), PALE, STONE)
	disc(root, 1.7, height - 1.2, up(foot, height / 2 + 0.6), SANDSTONE, STONE)
	ghost(disc(root, 1.82, 0.7, up(foot, height * 0.62), TURQUOISE, NEON))
	if broken then
		local stump = CFrame.new(up(foot, height)) * CFrame.Angles(0.35, foot.X, 0.2)
		part(root, Vector3.new(2.3, 1.8, 2.3), stump, PALE, STONE)
	else
		disc(root, 2.3, 1.4, up(foot, height + 0.4), TERRACOTTA, STONE)
		part(root, Vector3.new(5.4, 1.4, 5.4), CFrame.new(up(foot, height + 1.8)), PALE, STONE)
	end
end

function DesertShapes.palm(root: Instance, foot: Vector3, height: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local function trunk(share: number): Vector3
		return frame * Vector3.new(0, height * share, -height * 0.28 * share * share)
	end
	for i = 1, 4 do
		local thick = 1.7 - i * 0.18
		Kit.beam(root, trunk((i - 1) / 4), trunk(i / 4), thick, BARK, Enum.Material.Wood)
	end
	local crown = CFrame.new(trunk(1)) * CFrame.Angles(0, turn, 0)
	for i = 1, 6 do
		local leaf = crown * CFrame.Angles(0, i / 6 * math.pi * 2, 0)
		local tint = LEAF:Lerp(Color3.fromRGB(176, 214, 84), i % 3 * 0.22)
		local bend = leaf * Vector3.new(0, 1.5, -4.4)
		local inner = Kit.beam(root, leaf.Position, bend, 0.4, tint, Enum.Material.Grass)
		inner.Size = Vector3.new(2, 0.4, inner.Size.Z)
		local tip = leaf * Vector3.new(0, -1.8, -9.2)
		local outer = Kit.beam(root, bend, tip, 0.35, tint, Enum.Material.Grass)
		outer.Size = Vector3.new(1.5, 0.35, outer.Size.Z)
		ghost(inner)
		ghost(outer)
	end
	for i = 1, 2 do
		local at = crown * CFrame.new(i * 1.4 - 2.1, -0.9, 0.3)
		ghost(Kit.ellipsoid(root, Vector3.one * 1.5, at, TERRACOTTA, Enum.Material.Wood))
	end
end

function DesertShapes.cactus(root: Instance, foot: Vector3, height: number, turn: number)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local green = Enum.Material.Grass
	disc(root, 1, height, up(foot, height / 2), CACTUS, green)
	ghost(Kit.ellipsoid(root, Vector3.new(2, 1.8, 2), CFrame.new(up(foot, height)), CACTUS, green))
	for _, side in { -1, 1 } do
		local y = height * (if side < 0 then 0.42 else 0.58)
		local elbow = frame * Vector3.new(side * 2.4, y, 0)
		ghost(Kit.beam(root, frame * Vector3.new(0, y, 0), elbow, 1.1, CACTUS, green))
		ghost(disc(root, 0.6, height * 0.34, up(elbow, height * 0.15), CACTUS, green))
	end
	local bloom = CFrame.new(up(foot, height + 0.9))
	ghost(Kit.ellipsoid(root, Vector3.new(1.3, 0.8, 1.3), bloom, BLOSSOM))
end

-- Skeleton of a huge beast, half sunken into the sand; it looks along -Z of its frame.
function DesertShapes.ribs(root: Instance, frame: CFrame, height: number)
	local function bone(a: Vector3, b: Vector3, thick: number)
		Kit.beam(root, frame * a, frame * b, thick, BONE, Enum.Material.Limestone)
	end
	local last = Vector3.new(0, height * 0.55, -8)
	for i = 1, 6 do
		local z = -8 + i * 4
		local y = height * (0.55 + 0.35 * math.sin(i / 6 * math.pi))
		local spine = Vector3.new(0, y, z)
		bone(last, spine, 1.7)
		if i < 6 then
			for _, side in { -1, 1 } do
				local elbow = Vector3.new(side * y * 0.5, y * 0.62, z + 0.6)
				bone(spine, elbow, 1)
				bone(elbow, Vector3.new(side * y * 0.36, -0.6, z + 1.4), 0.8)
			end
		end
		last = spine
	end
	-- Skull with horns.
	local skull = frame * CFrame.new(0, 4, -12) * CFrame.Angles(math.rad(-14), 0, 0)
	part(root, Vector3.new(6, 5, 6), skull, BONE, Enum.Material.Limestone)
	part(
		root,
		Vector3.new(4, 2.6, 4),
		skull * CFrame.new(0, -1.4, -4.6),
		BONE,
		Enum.Material.Limestone
	)
	for _, side in { -1, 1 } do
		local eye = skull * CFrame.new(side * 1.7, 0.5, -2.8)
		ghost(part(root, Vector3.new(1.4, 1.4, 0.6), eye, Color3.fromRGB(60, 36, 28)))
		bone(Vector3.new(side * 3, 6, -11), Vector3.new(side * 6.4, 9, -11.6), 1.3)
		bone(Vector3.new(side * 6.4, 9, -11.6), Vector3.new(side * 6, 12.6, -13.4), 0.8)
	end
end

-- Bowl on a pillar with a fire in it.
function DesertShapes.brazier(root: Instance, foot: Vector3, height: number)
	part(root, Vector3.new(5, 1.4, 5), CFrame.new(up(foot, 0.7)), TERRACOTTA, STONE)
	part(root, Vector3.new(3, height - 4, 3), CFrame.new(up(foot, height / 2 - 0.6)), PALE, STONE)
	disc(root, 2.6, 1, up(foot, height - 2.3), GOLD, STEEL)
	disc(root, 3.4, 1.2, up(foot, height - 1.2), GOLD, STEEL)
	local fire = ghost(disc(root, 2.9, 0.3, up(foot, height - 0.5), TURQUOISE, NEON))
	Kit.emitter(fire, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 22,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(6, 10),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Right,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(4.6, 0.4),
		Color = ColorSequence.new(Color3.fromRGB(190, 255, 240), TURQUOISE),
	})
	Kit.light(fire, TURQUOISE, 40, 2)
end

return DesertShapes
