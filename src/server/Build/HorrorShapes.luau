--!strict
-- Shapes for the horror planet: carved pumpkins, dead trees, tombstones, lanterns, crows and
-- crooked fences. What looks somewhere looks along -Z of its frame; every frame stands on the
-- ground. HorrorVillage puts the buildings together from the same pieces.

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local Kit = require(script.Parent.Kit)

local HorrorShapes = {}

local rgb = Color3.fromRGB
local NIGHT = rgb(30, 38, 48)
local IRON = rgb(52, 62, 72)
local PLANK = rgb(82, 112, 114)
local PLANK_DARK = rgb(56, 80, 86)
local ROOF = rgb(44, 54, 72)
local STONE = rgb(118, 142, 138)
local STONE_DARK = rgb(78, 102, 104)
local BARK = rgb(88, 74, 68)
local BONE = rgb(238, 230, 200)
local PUMPKIN = rgb(255, 126, 26)
local PUMPKIN_DARK = rgb(222, 92, 16)
local STEM = rgb(92, 128, 54)
local GLOW = rgb(150, 255, 70)
local WINDOW = rgb(255, 178, 56)
local EMBER = rgb(255, 165, 50)
local MOSS = rgb(92, 146, 92)

HorrorShapes.NIGHT = NIGHT
HorrorShapes.IRON = IRON
HorrorShapes.PLANK = PLANK
HorrorShapes.PLANK_DARK = PLANK_DARK
HorrorShapes.ROOF = ROOF
HorrorShapes.STONE = STONE
HorrorShapes.STONE_DARK = STONE_DARK
HorrorShapes.BONE = BONE
HorrorShapes.PUMPKIN = PUMPKIN
HorrorShapes.PUMPKIN_DARK = PUMPKIN_DARK
HorrorShapes.GLOW = GLOW
HorrorShapes.WINDOW = WINDOW
HorrorShapes.EMBER = EMBER
HorrorShapes.MOSS = MOSS

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local TIMBER = Enum.Material.Wood
local PLANKS = Enum.Material.WoodPlanks
local COBBLE = Enum.Material.Cobblestone
local SMOOTH = Enum.Material.SmoothPlastic

local V = Vector3.new
local part, trim, beam = Kit.part, Kit.trim, Kit.beam
local ghost = DesertShapes.ghost

-- Colour on the ground whose upper side lies at `top`.
function HorrorShapes.paint(
	root: Instance,
	frame: CFrame,
	width: number,
	length: number,
	top: number,
	color: Color3,
	material: Enum.Material?
): BasePart
	return trim(root, V(width, 0.2, length), frame * CFrame.new(0, top - 0.1, 0), color, material)
end

-- Plate with straight edges, `sides` is even; its axis is Z of the frame. Only decoration.
function HorrorShapes.plate(
	root: Instance,
	frame: CFrame,
	radius: number,
	depth: number,
	sides: number,
	color: Color3,
	material: Enum.Material?
): { BasePart }
	local parts: { BasePart } = {}
	local edge = 2 * radius * math.tan(math.pi / sides)
	for i = 0, sides / 2 - 1 do
		-- Each a little thicker than the last, so that none of them flicker.
		local size = V(edge, radius * 2, depth + i * 0.04)
		local turn = CFrame.Angles(0, 0, i * math.pi * 2 / sides)
		table.insert(parts, trim(root, size, frame * turn, color, material))
	end
	return parts
end

-- Triangle that glows: flat below, its high side points to `side` (-1 or 1).
local function spike(root: Instance, frame: CFrame, size: Vector3, side: number, color: Color3)
	local turned = frame * CFrame.Angles(0, side * math.pi / 2, 0)
	local p = Kit.wedge(root, V(size.Z, size.Y, size.X), turned, Kit.neonColor(color), NEON)
	ghost(p)
end
HorrorShapes.spike = spike

-- Roof with its ridge along X; `frame` is the middle of its bottom.
function HorrorShapes.gable(
	root: Instance,
	frame: CFrame,
	size: Vector3,
	color: Color3,
	material: Enum.Material
)
	for i = 0, 1 do
		local half = frame
			* CFrame.Angles(0, i * math.pi, 0)
			* CFrame.new(0, size.Y / 2, -size.Z / 4)
		Kit.wedge(root, V(size.X, size.Y, size.Z / 2), half, color, material)
	end
end

-- Lit window with a crooked cross in it; `frame` lies in the wall.
function HorrorShapes.window(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	glow: Color3
)
	trim(root, V(width, height, 0.8), frame, glow, NEON)
	local bent = frame * CFrame.Angles(0, 0, 0.09)
	trim(root, V(width * 0.12, height * 1.1, 1.2), bent, NIGHT, TIMBER)
	trim(root, V(width * 1.24, height * 0.1, 1.3), bent, NIGHT, TIMBER)
	trim(root, V(width * 1.36, height * 0.1, 2), frame * CFrame.new(0, -height * 0.54, 0), NIGHT)
end

-- Large letters on a board; it is read from where the frame looks to.
function HorrorShapes.sign(root: Instance, size: Vector3, frame: CFrame, text: string)
	local board = trim(root, size, frame, PLANK_DARK, PLANKS)
	board:SetAttribute("Keep", true) -- because of its letters
	local label = Kit.text(board, text, GLOW)
	-- Scaled letters are 100 pixels high at most, so large boards need coarse ones.
	local surface = label.Parent :: SurfaceGui
	surface.PixelsPerStud = math.max(4, 90 / size.Y)
	label.Font = Enum.Font.Creepster
end

function HorrorShapes.crow(parent: Instance, frame: CFrame, s: number)
	local root = Kit.look(parent, "horror_crow", frame, Vector3.one * s)
	local body = frame * CFrame.new(0, 1.6 * s, 0) * CFrame.Angles(0.35, 0, 0)
	trim(root, V(1.5, 1.5, 3) * s, body, NIGHT)
	trim(root, V(1.1, 0.4, 2) * s, body * CFrame.new(0, 0.1 * s, 2 * s), IRON)
	local head = frame * CFrame.new(0, 2.9 * s, -1.4 * s)
	trim(root, V(1.2, 1.2, 1.2) * s, head, NIGHT)
	trim(root, V(1.3, 0.3, 0.3) * s, head * CFrame.new(0, 0.2 * s, -0.4 * s), GLOW, NEON)
	trim(root, V(0.4, 0.4, 1.2) * s, head * CFrame.new(0, -0.2 * s, -1.1 * s), PUMPKIN)
end

-- Bat with open wings, high in the air.
function HorrorShapes.bat(parent: Instance, frame: CFrame, s: number)
	local root = Kit.look(parent, "horror_bat", frame, Vector3.one * s)
	trim(root, V(1.7, 1.7, 2.6) * s, frame, NIGHT)
	for _, side in { -1, 1 } do
		local wing = frame * CFrame.Angles(0, 0, side * 0.42) * CFrame.new(side * 3.2 * s, 0, 0)
		trim(root, V(5, 0.4, 2.8) * s, wing, IRON)
	end
end

-- Giant carved pumpkin out of ribs. Its light comes from the face.
function HorrorShapes.pumpkin(parent: Instance, frame: CFrame, radius: number, height: number)
	local size = V(radius / 10, height / 18, radius / 10)
	local root = Kit.look(parent, "horror_pumpkin", frame, size)
	local r = radius * 0.94
	local h = height * 0.86 -- the stem stands on top
	local rib = r * 0.83
	for i = 0, 3 do
		local turn = frame * CFrame.Angles(0, i * math.pi / 4, 0)
		local tint = if i % 2 == 0 then PUMPKIN else PUMPKIN_DARK
		part(root, V(rib - i % 2 * 0.1, h * 0.68, r * 2), turn * CFrame.new(0, h * 0.5, 0), tint)
		local inner = turn * CFrame.Angles(0, math.pi / 8, 0)
		local shade = if i % 2 == 0 then PUMPKIN_DARK else PUMPKIN
		local tall = h * (0.98 + i * 0.006)
		trim(root, V(rib * 0.84, tall, r * 1.66), inner * CFrame.new(0, tall / 2, 0), shade)
	end
	local top = V(0, h * 0.95, 0)
	local knee, tip = V(r * 0.06, h * 1.1, 0), V(r * 0.3, height * 1.04, -r * 0.06)
	ghost(beam(root, frame * top, frame * knee, r * 0.26, STEM, TIMBER))
	ghost(beam(root, frame * knee, frame * tip, r * 0.19, STEM, TIMBER))

	-- The front rib is flat, the corners of the mouth lie on the ribs beside it.
	local thick = r * 0.12
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new(side * r * 0.24, h * 0.58, -r)
		spike(root, eye, V(r * 0.32, h * 0.18, thick), side, WINDOW)
		local cheek = frame
			* CFrame.Angles(0, side * math.pi / 4, 0)
			* CFrame.new(side * r * 0.2, h * 0.4, -r)
		spike(root, cheek, V(r * 0.36, h * 0.15, thick), -side, WINDOW)
	end
	for i = -1, 1 do
		local y = h * (0.34 + math.abs(i) * 0.03)
		local tooth = frame * CFrame.new(i * r * 0.26, y, -r)
		trim(root, V(r * 0.24, h * (0.12 + i % 2 * 0.05), thick), tooth, WINDOW, NEON)
	end
end

-- Pumpkin of the size of a football, with a face.
function HorrorShapes.lamp(parent: Instance, frame: CFrame, s: number)
	local root = Kit.look(parent, "horror_lamp", frame, Vector3.one * s)
	trim(root, V(1.9, 1.5, 1.5) * s, frame * CFrame.new(0, 0.75 * s, 0), PUMPKIN)
	trim(root, V(1.4, 1.7, 1.9) * s, frame * CFrame.new(0, 0.85 * s, 0), PUMPKIN_DARK)
	trim(root, V(0.3, 0.7, 0.3) * s, frame * CFrame.new(0.1 * s, 1.9 * s, 0), STEM)
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new(side * 0.34 * s, 1.1 * s, -0.94 * s)
		spike(root, eye, V(0.42, 0.4, 0.14) * s, side, WINDOW)
	end
	trim(root, V(0.9, 0.24, 0.14) * s, frame * CFrame.new(0, 0.5 * s, -0.94 * s), WINDOW, NEON)
end

-- Hangs below `top`.
function HorrorShapes.hanging(parent: Instance, top: Vector3, drop: number, s: number, glow: Color3)
	local low = top - V(0, drop, 0)
	ghost(beam(parent, top, low, 0.24, IRON, METAL)):SetAttribute("Keep", true)
	local cage = CFrame.new(low) * CFrame.Angles(0.06, 0.5, 0.08)
	local root = Kit.look(parent, "horror_cage", cage, Vector3.one * s)
	trim(root, V(2.2, 0.7, 2.2) * s, cage, IRON, METAL)
	trim(root, V(1.5, 2.2, 1.5) * s, cage * CFrame.new(0, -1.4 * s, 0), glow, NEON)
	trim(root, V(2, 0.4, 2) * s, cage * CFrame.new(0, -2.6 * s, 0), IRON, METAL)
end

-- Crooked post, the lantern hangs over the road in front of it.
function HorrorShapes.lantern(parent: Instance, frame: CFrame, height: number, glow: Color3)
	local root = Kit.look(parent, "horror_lamppost", frame, V(1, height / 20, 1))
	local bend = V(0.8, height * 0.6, 0.9)
	local top = V(-0.3, height, 0.2)
	beam(root, frame * V(0, -0.4, 0), frame * bend, 1.5, NIGHT, TIMBER)
	beam(root, frame * bend, frame * top, 1.2, NIGHT, TIMBER)
	local arm = V(0, height + 0.9, -5)
	ghost(beam(root, frame * (top - V(0, 1, 0)), frame * arm, 0.8, NIGHT, TIMBER))
	HorrorShapes.hanging(parent, frame * (arm + V(0, 0, 0.5)), 2, 1.1, glow)
	-- A stone foot and a curl of iron at the end of the arm.
	trim(root, V(3.4, 1.8, 3.4), frame * CFrame.new(0, 0.6, 0) * CFrame.Angles(0, 0.4, 0.05), STONE)
	local curl = frame * CFrame.new(arm + V(0, 0.8, -0.5)) * CFrame.Angles(math.pi / 4, 0, 0)
	trim(root, V(0.6, 1.5, 1.5), curl, IRON, METAL)
end

-- Dead twisted tree with a face and, by turns, a lantern or a crow.
function HorrorShapes.tree(parent: Instance, frame: CFrame, height: number, index: number)
	local h = height
	local root = Kit.look(parent, "horror_tree", frame, Vector3.one * h / 60)
	local trunk =
		{ V(0, -0.03, 0), V(0.07, 0.17, 0.02), V(-0.06, 0.36, -0.02), V(0.05, 0.56, 0.02) }
	for i = 2, #trunk do
		local a, b = frame * (trunk[i - 1] * h), frame * (trunk[i] * h)
		beam(root, a, b + (b - a) * 0.12, h * (0.17 - i * 0.024), BARK, TIMBER)
	end
	for i = 1, 3 do
		local way = CFrame.Angles(0, i * 2.1 + 0.6, 0).LookVector
		local a, b = frame * V(0, h * 0.09, 0), frame * (way * h * 0.17 - V(0, h * 0.02, 0))
		ghost(beam(root, a, b, h * 0.06, BARK, TIMBER))
	end
	local perch = Vector3.zero
	for i = 1, 4 do
		local way = CFrame.Angles(0, i * 1.62, 0).LookVector
		local start = trunk[4]:Lerp(trunk[3], i % 3 * 0.45)
		local knee = start + way * (0.2 + i % 2 * 0.06) + V(0, 0.03 + i % 3 * 0.05, 0)
		local tip = knee + way * 0.09 + V(0, if i % 2 == 0 then 0.2 else 0.13, 0)
		ghost(beam(root, frame * (start * h), frame * (knee * h), h * 0.055, BARK, TIMBER))
		ghost(beam(root, frame * (knee * h), frame * (tip * h), h * 0.032, BARK, TIMBER))
		if i == 1 then
			perch = frame * (knee * h)
		end
	end
	if index % 2 == 0 then
		HorrorShapes.hanging(parent, perch, h * 0.1, 1.7, if index % 4 == 0 then GLOW else EMBER)
	else
		HorrorShapes.crow(parent, CFrame.new(perch) * frame.Rotation, 1.5)
	end
	-- The face looks out of the second piece of the trunk.
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new((side * 0.036 + 0.005) * h, 0.27 * h, -0.062 * h)
		spike(root, eye, V(h * 0.045, h * 0.035, h * 0.02), side, GLOW)
	end
	local mouth = frame * CFrame.new(0.015 * h, 0.21 * h, -0.066 * h) * CFrame.Angles(0, 0, 0.12)
	trim(root, V(h * 0.075, h * 0.02, h * 0.02), mouth, GLOW, NEON)
end

-- Slanted tombstone of one of three kinds; only the large ones are solid.
function HorrorShapes.tomb(
	parent: Instance,
	frame: CFrame,
	height: number,
	kind: number,
	solid: boolean
)
	local build = if solid then part else trim
	local h = height
	local lean = frame * CFrame.Angles(0.08 - kind % 3 * 0.09, 0, 0.1 - kind % 2 * 0.2)
	local root = Kit.look(parent, `horror_tomb{kind % 3 + 1}`, lean, Vector3.one * h / 10)
	build(root, V(h * 0.66, h * 0.14, h * 0.32), frame * CFrame.new(0, h * 0.05, 0), STONE_DARK)
	if kind % 3 == 0 then
		build(root, V(h * 0.5, h * 0.8, h * 0.17), lean * CFrame.new(0, h * 0.42, 0), STONE, COBBLE)
		local cap = lean * CFrame.new(0, h * 0.87, 0)
		build(root, V(h * 0.36, h * 0.14, h * 0.17), cap, STONE, COBBLE)
		local crack = lean * CFrame.new(h * 0.1, h * 0.4, -h * 0.09) * CFrame.Angles(0, 0, 0.4)
		trim(root, V(h * 0.04, h * 0.34, 0.2), crack, GLOW, NEON)
	elseif kind % 3 == 1 then
		build(root, V(h * 0.17, h, h * 0.17), lean * CFrame.new(0, h * 0.5, 0), STONE, COBBLE)
		local arm = lean * CFrame.new(0, h * 0.68, 0)
		build(root, V(h * 0.56, h * 0.17, h * 0.16), arm, STONE, COBBLE)
		local moss = lean * CFrame.new(0, h * 0.79, 0)
		trim(root, V(h * 0.4, h * 0.05, h * 0.2), moss, MOSS, Enum.Material.Grass)
	else
		build(root, V(h * 0.46, h * 0.64, h * 0.2), lean * CFrame.new(0, h * 0.34, 0), STONE_DARK)
		HorrorShapes.gable(
			root,
			lean * CFrame.new(0, h * 0.66, 0) * CFrame.Angles(0, math.pi / 2, 0),
			V(h * 0.26, h * 0.26, h * 0.56),
			STONE,
			COBBLE
		)
	end
	-- The earth in front of it has moved a little.
	local mound = frame * CFrame.new(0, 0, -h * 0.42) * CFrame.Angles(0.06, 0.05, 0)
	trim(root, V(h * 0.5, 0.9, h * 0.56), mound, rgb(74, 82, 74), Enum.Material.Ground)
end

-- Fence of iron spears, some of them bent.
function HorrorShapes.fence(parent: Instance, from: Vector3, to: Vector3, rng: Random)
	local count = math.max(2, math.round((to - from).Magnitude / 9))
	local along = CFrame.lookAt(from, to).Rotation
	local field = (to - from).Magnitude / count
	local root = parent
	for i = 0, count do
		if i < count then
			-- The thing reaches along +X to the next spear.
			local foot = CFrame.new(from:Lerp(to, i / count))
				* along
				* CFrame.Angles(0, math.pi / 2, 0)
			root = Kit.look(parent, "horror_fence", foot, V(field / 9, 1, 1))
		end
		local tall = rng:NextNumber(6, 8)
		local spear = CFrame.new(from:Lerp(to, i / count))
			* along
			* CFrame.Angles(rng:NextNumber(-0.16, 0.16), 0, rng:NextNumber(-0.1, 0.1))
		trim(root, V(0.7, tall, 0.7), spear * CFrame.new(0, tall / 2, 0), IRON, METAL)
	end
	for _, y in { 2, 5 } do
		local up = V(0, y, 0)
		ghost(beam(root, from + up, to + up * rng:NextNumber(0.85, 1.1), 0.45, IRON, METAL))
	end
end

-- Iron gate between two pillars, its wings stand open.
function HorrorShapes.gate(
	parent: Instance,
	frame: CFrame,
	half: number,
	height: number,
	wide: number,
	text: string
)
	for _, side in { -1, 1 } do
		local foot = frame * CFrame.new(side * half, 0, 0) * CFrame.Angles(0, 0, -side * 0.05)
		local size = V(wide / 7, height / 30, wide / 7)
		local pillar = Kit.look(parent, "horror_gatepost", foot, size)
		local middle = foot * CFrame.new(0, height / 2 - 0.5, 0)
		part(pillar, V(wide, height, wide), middle, STONE, COBBLE)
		part(pillar, V(wide + 1.6, 1.6, wide + 1.6), foot * CFrame.new(0, height, 0), STONE_DARK)
		HorrorShapes.lamp(parent, foot * CFrame.new(0, height + 0.8, 0), wide * 0.55)
		-- A wing of the gate hangs crooked in its hinges.
		local wing = foot
			* CFrame.new(-side * wide / 2, 0, 0)
			* CFrame.Angles(0, side * 1.05, side * 0.06)
		local reach = half - wide / 2 - 1
		-- The thing reaches along +X.
		local way = if side > 0 then wing * CFrame.Angles(0, math.pi, 0) else wing
		local root = Kit.look(parent, "horror_gatewing", way, V(reach / 10, height / 24, 1))
		for i = 1, 4 do
			local tall = height * (0.62 + i * 0.04)
			local bar = wing * CFrame.new(-side * reach * (i - 0.5) / 4, tall / 2 + 0.6, 0)
			trim(root, V(0.8, tall, 0.8), bar, IRON, METAL)
		end
		for _, y in { 0.16, 0.52 } do
			local rail = wing * CFrame.new(-side * reach / 2, height * y, 0)
			trim(root, V(reach, 0.8, 0.9), rail, IRON, METAL)
		end
		local a, b = V(side * (half - 1), height * 0.92, 0), V(0, height * 1.22, 0)
		ghost(beam(parent, frame * a, frame * b, 1.2, IRON, METAL))
	end
	local board = frame * CFrame.new(0, height * 0.98, 0) * CFrame.Angles(0, 0, 0.05)
	HorrorShapes.sign(parent, V(half * 1.5, height * 0.2, 0.8), board, text)
	HorrorShapes.crow(parent, frame * CFrame.new(0, height * 1.22, 0), 1.3)
end

-- Thin fog that crawls over the ground, out of an invisible plate.
function HorrorShapes.mist(root: Instance, at: Vector3, wide: number, color: Color3)
	local plate = trim(root, V(wide, 0.4, wide), CFrame.new(at + V(0, 1, 0)), color, SMOOTH)
	plate.Transparency = 1
	Kit.emitter(plate, {
		Name = "Mist",
		Texture = Kit.SMOKE,
		Rate = 2.5,
		Lifetime = NumberRange.new(6, 9),
		Speed = NumberRange.new(0.4, 1.4),
		SpreadAngle = Vector2.new(80, 80),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-8, 8),
		Size = NumberSequence.new(wide * 0.22, wide * 0.42),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.35, 0.8),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(color),
		LightInfluence = 0.4,
	})
end

return HorrorShapes
