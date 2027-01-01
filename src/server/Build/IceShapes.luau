--!strict
-- Shapes for the ice age planet: spikes, crystals, arches, snowy pines, mammoth skeletons and
-- animals frozen in blocks of ice. What looks somewhere looks along -Z of its frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local Kit = require(script.Parent.Kit)

local IceShapes = {}

local SNOW = Color3.fromRGB(240, 246, 255)
local PALE = Color3.fromRGB(176, 224, 250)
local ICE = Color3.fromRGB(104, 182, 240)
local DEEP = Color3.fromRGB(48, 104, 196)
local CYAN = Color3.fromRGB(80, 230, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local ROCK = Color3.fromRGB(62, 74, 112)
local BONE = Color3.fromRGB(246, 238, 214)
local FUR = Color3.fromRGB(122, 74, 48)
local FUR_DARK = Color3.fromRGB(84, 50, 38)
local AMBER = Color3.fromRGB(255, 176, 50)
local PINE = Color3.fromRGB(30, 104, 104)
local BARK = Color3.fromRGB(98, 68, 60)

local GLACIER = Enum.Material.Glacier
local CLEAR = Enum.Material.Ice
local POWDER = Enum.Material.Snow
local NEON = Enum.Material.Neon

IceShapes.SNOW = SNOW
IceShapes.PALE = PALE
IceShapes.ICE = ICE
IceShapes.DEEP = DEEP
IceShapes.CYAN = CYAN
IceShapes.VIOLET = VIOLET
IceShapes.ROCK = ROCK

local part, disc = Kit.part, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up
IceShapes.ghost = ghost
IceShapes.up = up

-- Sharp spike; `frame` is the middle of its bottom.
function IceShapes.spike(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	color: Color3,
	material: Enum.Material
): { BasePart }
	return DesertShapes.pyramid(root, frame, width, height, color, material)
end

-- Bunch of spikes that lean outwards, with a glowing heart between them.
function IceShapes.spikes(
	parent: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number,
	glow: Color3
)
	local base = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local wide = radius / 14
	local root = Kit.look(parent, "ice_spikes", base, Vector3.new(wide, height / 66, wide))
	local sunk = CFrame.new(0, -1.5, 0)
	local main = base * CFrame.Angles(0.05, 0, 0.04) * sunk
	IceShapes.spike(root, main, radius * 0.95, height, PALE, CLEAR)
	for i = 1, 3 do
		local share = 0.36 + i % 3 * 0.13
		local lean = base
			* CFrame.Angles(0, i / 3 * math.pi * 2 + 0.4, 0)
			* CFrame.new(0, 0, -radius * 0.46)
			* CFrame.Angles(-0.2 - i % 2 * 0.12, 0.6, 0)
			* sunk
		local tint = if i % 2 == 0 then ICE else DEEP
		IceShapes.spike(root, lean, radius * 0.7, height * share, tint, GLACIER)
	end
	for i = 0, 1 do
		local shard = base
			* CFrame.Angles(0, i * math.pi + 1.1, 0)
			* CFrame.new(0, height * 0.1, -radius * 0.52)
			* CFrame.Angles(-0.35, 0, 0.2)
		local size = Vector3.new(1.5, height * 0.3, 1.5)
		ghost(part(root, size, shard, if i == 0 then glow else CYAN, NEON))
	end
	local snow = Vector3.new(radius * 1.9, 5, radius * 1.9)
	ghost(Kit.ellipsoid(root, snow, CFrame.new(foot), SNOW, POWDER))
end

-- Icicle that hangs from `top`.
function IceShapes.icicle(root: Instance, top: Vector3, length: number, width: number, turn: number)
	local frame = CFrame.new(top - Vector3.new(0, length / 2, 0))
		* CFrame.Angles(0, turn, 0)
		* CFrame.Angles(math.pi, 0, 0)
	ghost(Kit.wedge(root, Vector3.new(width, length, width), frame, PALE, CLEAR))
end

function IceShapes.arch(parent: Instance, arch: IceMap.Arch)
	local left, right = IceMap.archFeet(arch)
	local middle = IceMap.ORIGIN + arch.at
	-- The large one is a gate of ice, the small ones are two tusks tied together.
	local large = arch.span > 80
	local span, top = if large then 112 else 56, if large then 64 else 39
	local root = Kit.look(
		parent,
		if large then "ice_gate" else "ice_tusks",
		CFrame.new(middle) * CFrame.Angles(0, math.rad(arch.turn), 0),
		Vector3.new(arch.span / span, arch.height / top, 1)
	)
	local side = (right - left) / 2
	local pieces = 12
	local function point(i: number): Vector3
		local angle = math.pi * i / pieces
		return middle - side * math.cos(angle) + Vector3.new(0, math.sin(angle) * arch.height, 0)
	end
	for i = 1, pieces do
		local a, b = point(i - 1), point(i)
		local high = math.sin(math.pi * (i - 0.5) / pieces) -- 1 in the middle
		local thick = arch.radius * (1.35 - 0.6 * high)
		local tint = if i % 3 == 0 then DEEP elseif i % 3 == 1 then PALE else ICE
		local reach = (b - a).Unit * thick * 0.18 -- closes the gaps at the bends
		Kit.beam(root, a - reach, b + reach, thick, tint, GLACIER)
		if high > 0.7 then
			local lift = Vector3.new(0, thick * 0.5, 0)
			local cap = ghost(Kit.beam(root, a + lift, b + lift, thick * 0.9, SNOW, POWDER))
			cap.Size = Vector3.new(thick * 1.08, thick * 0.3, cap.Size.Z)
			local drop = arch.height * (0.12 + i % 3 * 0.05)
			local below = (a + b) / 2 - Vector3.new(0, thick * 0.42, 0)
			IceShapes.icicle(root, below, drop, thick * 0.28, i)
		end
	end
	for _, foot in { left, right } do
		local at = CFrame.new(IceMap.ORIGIN + foot)
		local mound = Vector3.new(arch.radius * 2.3, 6, arch.radius * 2.3)
		ghost(Kit.ellipsoid(root, mound, at, SNOW, POWDER))
		-- A vein of light at the inner side of the foot.
		local inwards = (arch.at - foot).Unit * arch.radius * 0.72
		local vein = CFrame.new(at.Position + inwards + Vector3.new(0, arch.radius, 0))
		ghost(part(root, Vector3.new(0.9, arch.radius * 1.8, 0.9), vein, CYAN, NEON))
	end
end

function IceShapes.pine(parent: Instance, foot: Vector3, height: number, turn: number)
	local base = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "ice_pine", base, Vector3.one * height / 24)
	disc(root, 0.9, height * 0.3, up(foot, height * 0.15), BARK, Enum.Material.Wood)
	for i = 0, 2 do
		local frame = CFrame.new(up(foot, height * (0.18 + i * 0.24)))
			* CFrame.Angles(0, turn + i * 0.5, 0)
		local width = height * (0.5 - i * 0.12)
		local tint = PINE:Lerp(SNOW, i * 0.42)
		for _, p in
			IceShapes.spike(
				root,
				frame,
				width,
				height * 0.36,
				tint,
				if i == 0 then Enum.Material.Grass else POWDER
			)
		do
			p.CanCollide = false
			p.CastShadow = i == 0
		end
	end
end

-- Skeleton of a mammoth, half buried in snow.
function IceShapes.skeleton(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "ice_skeleton", frame, Vector3.one * height / 20)
	local function bone(a: Vector3, b: Vector3, thick: number)
		Kit.beam(root, frame * a, frame * b, thick, BONE, Enum.Material.Limestone)
	end
	local last = Vector3.new(0, height * 0.82, -5)
	for i = 1, 5 do
		local z = -5 + i * 3.8
		local spine = Vector3.new(0, height * (0.82 - 0.018 * i * i), z)
		bone(last, spine, 1.7)
		for _, side in { -1, 1 } do
			local elbow = Vector3.new(side * 5.4, spine.Y * 0.62, z)
			bone(last, elbow, 1)
			if i < 5 then
				bone(elbow, Vector3.new(side * 3.6, spine.Y * 0.3, z + 0.6), 0.8)
			end
		end
		last = spine
	end
	for _, side in { -1, 1 } do
		bone(Vector3.new(side * 4, height * 0.62, -4.4), Vector3.new(side * 4.6, 0, -5), 1.6)
		bone(Vector3.new(side * 3.6, height * 0.4, 13), Vector3.new(side * 4.2, 0, 13.6), 1.6)
	end
	-- Skull and mighty tusks.
	local skull = frame * CFrame.new(0, height * 0.8, -9.5)
	local chalk = Enum.Material.Limestone
	part(root, Vector3.new(6, 7.4, 6), skull, BONE, chalk)
	part(root, Vector3.new(4, 5, 4), skull * CFrame.new(0, -4.4, -2.2), BONE, chalk)
	for _, side in { -1, 1 } do
		local eye = skull * CFrame.new(side * 1.8, 0.4, -2.9)
		ghost(part(root, Vector3.new(1.5, 1.5, 0.5), eye, CYAN, NEON))
		local y = height * 0.8 - 5
		local a, b = Vector3.new(side * 2, y, -13), Vector3.new(side * 4.6, y - 5.4, -16)
		local c, d = Vector3.new(side * 4.4, y - 5.6, -19), Vector3.new(side * 2.2, y - 2, -20)
		bone(a, b, 1.4)
		bone(b, c, 1.1)
		bone(c, d, 0.8)
	end
	local drift = frame * CFrame.new(0, 0, 5)
	ghost(Kit.ellipsoid(root, Vector3.new(15, 4, 24), drift, SNOW, POWDER))
end

-- Woolly mammoth; `s` is its scale, about 20 studs tall at 1. Its tusks glow a little.
function IceShapes.mammoth(parent: Instance, frame: CFrame, s: number): Model
	local root = Kit.look(parent, "ice_mammoth", frame, Vector3.one * s)
	local function lump(x: number, y: number, z: number, size: Vector3, tint: Color3)
		local at = frame * CFrame.new(Vector3.new(x, y, z) * s)
		ghost(Kit.ellipsoid(root, size * s, at, tint, Enum.Material.Fabric))
	end
	local function bar(a: Vector3, b: Vector3, thick: number, tint: Color3, m: Enum.Material)
		ghost(Kit.beam(root, frame * (a * s), frame * (b * s), thick * s, tint, m))
	end
	lump(0, 11.5, 3, Vector3.new(12, 12, 18), FUR)
	lump(0, 16, -1, Vector3.new(9, 9, 10), FUR_DARK)
	lump(0, 15, -8, Vector3.new(8.4, 9.4, 8), FUR)
	lump(0, 19.4, -7.6, Vector3.new(5.4, 4, 5.4), FUR_DARK)
	local fur = Enum.Material.Fabric
	for _, side in { -1, 1 } do
		lump(side * 5, 15, -6.4, Vector3.new(2, 5.4, 4.4), FUR_DARK)
		for _, z in { -3, 8.6 } do
			bar(Vector3.new(side * 3.6, 9, z), Vector3.new(side * 3.8, 0, z), 3.8, FUR_DARK, fur)
		end
		local eye = frame * CFrame.new(Vector3.new(side * 2.4, 16, -11.4) * s)
		ghost(Kit.ellipsoid(root, Vector3.one * 1.3 * s, eye, AMBER, NEON))
		local a, b = Vector3.new(side * 2.4, 12, -11), Vector3.new(side * 5.4, 6.6, -14)
		local c, d = Vector3.new(side * 5.6, 6, -18.4), Vector3.new(side * 3, 9.6, -21)
		bar(a, b, 1.5, BONE, Enum.Material.Marble)
		bar(b, c, 1.2, BONE, Enum.Material.Marble)
		bar(c, d, 0.9, BONE, Enum.Material.Marble)
	end
	local trunk = {
		Vector3.new(0, 14, -11.4),
		Vector3.new(0, 9, -13.4),
		Vector3.new(0, 4.4, -13),
		Vector3.new(0, 2, -14.6),
	}
	for i = 2, #trunk do
		bar(trunk[i - 1], trunk[i], 2.8 - i * 0.4, FUR, fur)
	end
	return root
end

-- Something from the ice age, asleep in a clear block.
function IceShapes.frozen(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "ice_frozen", frame, Vector3.new(1, height / 17, 1))
	local body = Enum.Material.Fabric
	local function lump(x: number, y: number, z: number, size: Vector3, tint: Color3)
		ghost(Kit.ellipsoid(root, size, frame * CFrame.new(x, y, z), tint, body))
	end
	-- A cat with sabre teeth.
	local coat = Color3.fromRGB(214, 138, 66)
	lump(0, 7.4, 1.4, Vector3.new(5, 5, 9), coat)
	lump(0, 10, -3.2, Vector3.new(4.4, 4.2, 4.4), coat)
	for _, side in { -1, 1 } do
		for _, z in { -1.6, 4 } do
			local leg = frame * CFrame.new(side * 1.6, 4, z)
			ghost(part(root, Vector3.new(1.5, 5.4, 1.5), leg, coat, body))
		end
		local fang = frame * CFrame.new(side * 0.8, 7.6, -5)
		ghost(part(root, Vector3.new(0.5, 3, 0.5), fang, BONE, Enum.Material.Marble))
		local eye = frame * CFrame.new(side * 1, 10.6, -5.2)
		ghost(part(root, Vector3.new(0.9, 0.6, 0.4), eye, AMBER, NEON))
	end
	local block = part(
		root,
		Vector3.new(11, height, 14.5),
		frame * CFrame.new(0, height / 2 - 0.5, 0) * CFrame.Angles(0.04, 0, 0.05),
		ICE,
		Enum.Material.Glass
	)
	block.Transparency = 0.55
	block.Reflectance = 0.08
	block:SetAttribute("Keep", true) -- one looks through it at the new cat
	block.CastShadow = false
	ghost(
		Kit.ellipsoid(
			root,
			Vector3.new(12, 3, 15),
			frame * CFrame.new(0, height - 0.6, 0),
			SNOW,
			POWDER
		)
	)
	ghost(Kit.ellipsoid(root, Vector3.new(18, 4, 19), frame, SNOW, POWDER))
end

-- Bowl of ice with a cold flame.
function IceShapes.brazier(parent: Instance, foot: Vector3, height: number)
	local size = Vector3.new(1, height / 14, 1)
	-- The sign on it looks to the rockets.
	local base = CFrame.new(foot) * CFrame.Angles(0, math.pi, 0)
	local root = Kit.look(parent, "ice_brazier", base, size)
	part(root, Vector3.new(5, 1.6, 5), CFrame.new(up(foot, 0.8)), ROCK, Enum.Material.Slate)
	disc(root, 1.5, height - 3, up(foot, height / 2), DEEP, GLACIER)
	disc(root, 3.4, 1.8, up(foot, height - 1.4), PALE, CLEAR)
	local fire = ghost(disc(root, 2.8, 0.3, up(foot, height - 0.4), CYAN, NEON))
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
		Color = ColorSequence.new(Color3.fromRGB(220, 250, 255), VIOLET),
	})
	Kit.light(fire, CYAN, 40, 2)
end

return IceShapes
