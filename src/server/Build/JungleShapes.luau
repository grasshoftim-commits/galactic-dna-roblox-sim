--!strict
-- Shapes for the jungle planet: giant trees with monkeys, giant flowers, mushrooms, ruins, totems
-- and plants that bite. What looks somewhere looks along -Z of its frame.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local JungleThings = require(ReplicatedStorage.Shared.Util.JungleThings)
local Kit = require(script.Parent.Kit)
local WildShapes = require(script.Parent.WildShapes)

local JungleShapes = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local BARK, BARK_DARK = rgb(122, 80, 52), rgb(84, 54, 44)
local EMERALD, LEAF, LIME = rgb(34, 140, 74), rgb(76, 188, 66), rgb(170, 226, 62)
local TEAL = rgb(26, 150, 126)
local STONE, STONE_DARK, STONE_PALE = rgb(142, 148, 134), rgb(92, 100, 100), rgb(188, 186, 160)
local MOSS = rgb(84, 150, 52)
local PINK, MAGENTA, ORANGE = rgb(255, 96, 170), rgb(214, 40, 140), rgb(255, 140, 40)
local VIOLET, CYAN, GLOW = rgb(150, 80, 255), rgb(70, 235, 255), rgb(190, 255, 70)
local GOLD = rgb(255, 196, 60)
local FUR, FUR_DARK, SKIN = rgb(224, 134, 58), rgb(158, 84, 42), rgb(255, 222, 168)

JungleShapes.EMERALD, JungleShapes.LEAF, JungleShapes.LIME = EMERALD, LEAF, LIME
JungleShapes.TEAL, JungleShapes.MOSS = TEAL, MOSS
JungleShapes.STONE, JungleShapes.STONE_DARK = STONE, STONE_DARK
JungleShapes.STONE_PALE = STONE_PALE
JungleShapes.BARK, JungleShapes.BARK_DARK = BARK, BARK_DARK
JungleShapes.CYAN, JungleShapes.GLOW, JungleShapes.GOLD = CYAN, GLOW, GOLD
JungleShapes.PINK, JungleShapes.VIOLET, JungleShapes.ORANGE = PINK, VIOLET, ORANGE

local WOOD, GRASS = Enum.Material.Wood, Enum.Material.LeafyGrass
local COBBLE, NEON = Enum.Material.Cobblestone, Enum.Material.Neon

local part, disc, tube = Kit.part, Kit.disc, Kit.tube
local ghost, up, blade = WildShapes.ghost, WildShapes.up, WildShapes.blade

-- Hanging vine with a blossom at its end.
function JungleShapes.vine(
	root: Instance,
	top: Vector3,
	length: number,
	tint: Color3,
	bloom: Color3?
)
	ghost(part(root, V(0.7, length, 0.7), CFrame.new(up(top, -length / 2)), tint, GRASS))
	if bloom then
		local at = CFrame.new(up(top, -length)) * CFrame.Angles(0.6, 0.8, 0.6)
		ghost(part(root, V(2, 2, 2), at, bloom, NEON))
	end
end

-- Two or three layers of leaves, the upper ones smaller and lighter; for trees and temples.
function JungleShapes.pad(
	root: Instance,
	at: Vector3,
	radius: number,
	layers: number,
	low: Color3,
	high: Color3
)
	local y = 0
	for i = 1, layers do
		local size = radius * (1 - (i - 1) * 0.3)
		local thick = radius * 0.3
		local side = V((i % 2 - 0.5) * radius * 0.16, y, (i % 2 - 0.5) * radius * 0.2)
		local tint = low:Lerp(high, (i - 1) / math.max(layers - 1, 1))
		local p = disc(root, size, thick, at + side, tint, GRASS)
		p.CanCollide = false
		p.CanQuery = false
		p.CanTouch = false
		p.CastShadow = i == 1
		y += thick * 0.86
	end
end

-- Top of a tree that stands behind something.
function JungleShapes.crown(
	parent: Instance,
	at: Vector3,
	radius: number,
	layers: number,
	low: Color3,
	high: Color3
)
	local frame = CFrame.new(at) * CFrame.Angles(0, at.X + at.Z, 0)
	local root = Kit.look(parent, "jungle_crown", frame, Vector3.one * radius / 18)
	JungleShapes.pad(root, at, radius, layers, low, high)
end

-- Sits on a branch and lifts a coconut; `frame` is the middle of its seat. The tag lets the clients
-- turn it, swing the model "Arm" and move the parts "Jaw" and "LeftArm" around their pivots, see
-- ThrowerMotion.
function JungleShapes.monkey(root: Instance, frame: CFrame)
	local model = Instance.new("Model")
	model.Name = "Monkey"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Atomic
	local function box(size: Vector3, at: CFrame, tint: Color3, parent: Instance?): Part
		local p = part(parent or model, size, frame * at, tint)
		ghost(p)
		return p
	end
	model.PrimaryPart = box(V(3.4, 3.9, 2.7), CFrame.new(0, 1.9, 0), FUR)
	box(V(2.4, 2.9, 0.5), CFrame.new(0, 1.8, -1.3), SKIN)
	box(V(3.7, 3.2, 3), CFrame.new(0, 5.3, -0.2), FUR)
	box(V(3, 2, 0.6), CFrame.new(0, 5.5, -1.6), SKIN)
	box(V(2.4, 1.3, 1.4), CFrame.new(0, 4.6, -2), SKIN)
	box(V(5.4, 1.9, 0.8), CFrame.new(0, 5.6, 0), SKIN) -- both ears
	box(V(3.9, 1.3, 3), CFrame.new(0, 0.5, -1.9), FUR)
	for _, side in { -1, 1 } do
		box(V(0.75, 0.95, 0.3), CFrame.new(side * 0.72, 5.8, -1.9), rgb(24, 18, 26))
		-- The legs hang over the branch.
		box(V(1.2, 2.6, 1.4), CFrame.new(side * 1.3, -1.1, -3.1), FUR_DARK)
	end
	-- Its mouth is closed until it screams.
	box(V(1.9, 0.9, 1), CFrame.new(0, 3.95, -1.7), rgb(120, 22, 40))
	box(V(1.7, 0.22, 0.16), CFrame.new(0, 3.9, -2.44), rgb(255, 250, 235))
	local function joint(p: Part, at: Vector3)
		p.PivotOffset = p.CFrame:ToObjectSpace(frame * CFrame.new(at))
	end
	local jaw = box(V(2.2, 0.6, 1.3), CFrame.new(0, 3.75, -1.9), SKIN)
	jaw.Name = "Jaw"
	joint(jaw, V(0, 3.9, -1.2))
	-- The left hand holds on to the branch.
	local left =
		box(V(1.1, 3.9, 1.1), CFrame.new(-2.5, 1.9, -0.1) * CFrame.Angles(0, 0, -0.24), FUR)
	left.Name = "LeftArm"
	joint(left, V(-2, 3.6, -0.1))
	box(V(0.9, 0.9, 5.4), CFrame.new(0, -1, 3.2) * CFrame.Angles(-0.7, 0, 0), FUR_DARK)

	-- Its pivot is the shoulder, -Z is the direction in which it throws.
	local arm = Instance.new("Model")
	arm.Name = "Arm"
	local shoulder = V(1.8, 3.4, 0)
	local elbow, hand = V(3.7, 4.4, -0.3), JungleThings.HAND
	local function bone(a: Vector3, b: Vector3, thick: number, tint: Color3)
		ghost(Kit.beam(arm, frame * a, frame * b, thick, tint, Enum.Material.SmoothPlastic))
	end
	bone(shoulder, elbow, 1.3, FUR)
	bone(elbow, hand - V(0, 1, 0), 1.2, FUR)
	local nut =
		box(V(2.3, 2.3, 2.3), CFrame.new(hand) * CFrame.Angles(0.4, 0.5, 0.2), BARK_DARK, arm)
	nut.Name = "Coconut"
	arm.WorldPivot = frame * CFrame.new(shoulder)
	arm.Parent = model

	model.Parent = root
	CollectionService:AddTag(model, Contract.TAG_THROWER)
end

-- Giant tree: a trunk on roots like walls, a crown in layers and a branch for the monkey.
function JungleShapes.tree(parent: Instance, tree: JungleThings.Tree, index: number, rng: Random)
	local foot = JungleMap.ORIGIN + tree.at
	local height = tree.height
	local stand = CFrame.new(foot) * CFrame.Angles(0, index, 0)
	local root = Kit.look(parent, `jungle_{tree.style}`, stand, V(1, height / 60, 1))
	local bark = if tree.style == "fig" then BARK_DARK else BARK
	local wide = if tree.style == "palm" then 3 else 4
	disc(root, wide, height * 0.55, up(foot, height * 0.275), bark, WOOD)
	disc(root, wide * 0.78, height * 0.5, up(foot, height * 0.75), bark, WOOD)
	-- Roots like walls, steep at the trunk and flat at their end.
	local roots = if tree.style == "palm" then 3 elseif tree.style == "fig" then 6 else 5
	for i = 1, roots do
		local high = height * (0.24 + i % 2 * 0.1)
		local first = if tree.style == "kapok" then -math.rad(20) else 0
		local out = stand * CFrame.Angles(0, i / roots * math.pi * 2 + first, 0)
		local tint = bark:Lerp(BARK_DARK, i % 2 * 0.6)
		local steep = out * CFrame.new(0, high / 2 - 0.4, -wide * 0.7 - 2.2)
		Kit.wedge(root, V(1.8, high, 4.6), steep, tint, WOOD)
		if tree.style ~= "kapok" then
			continue
		end
		local flat = out * CFrame.new(0, high * 0.16 - 0.4, -wide * 0.7 - 4.6)
		Kit.wedge(root, V(1.6, high * 0.32, 5), flat, tint, WOOD)
	end

	local top = up(foot, height)
	if tree.style == "palm" then
		local crown = CFrame.new(top) * CFrame.Angles(0, index, 0)
		WildShapes.fronds(root, crown, 7, 32, 8, { LEAF, LIME, TEAL })
		ghost(disc(root, 4.4, 4, up(top, -1), GOLD, WOOD))
	else
		local low = if tree.style == "fig" then TEAL else EMERALD
		local light = if index % 4 == 1 then PINK else if index % 2 == 0 then LIME else LEAF
		for i = 1, 3 do
			local angle = i / 3 * math.pi * 2 + index * 0.7
			local out = V(math.sin(angle), 0, math.cos(angle))
			local far = rng:NextNumber(15, 20)
			local at = up(foot + out * far, height + rng:NextNumber(-7, 3))
			ghost(Kit.beam(root, up(foot, height * 0.72), at, 2.4, bark, WOOD))
			JungleShapes.pad(
				root,
				at,
				rng:NextNumber(17, 21),
				i % 2 + 1,
				low,
				light:Lerp(LEAF, 0.35)
			)
		end
		JungleShapes.pad(root, up(top, 4), 22, 2, low, light)
		-- Lianas; at the fig tree they reach the ground.
		for i = 1, 2 do
			local angle = i * math.pi + index + 0.6
			local from = up(foot + V(math.sin(angle), 0, math.cos(angle)) * 13, height - 1)
			local long = if tree.style == "fig" then height - 2 else height * 0.45
			local bloom = if tree.style == "fig" then nil else ORANGE
			JungleShapes.vine(root, from, long, MOSS, bloom)
		end
	end

	local seat = CFrame.new(JungleMap.ORIGIN) * JungleThings.perch(tree)
	local out = CFrame.Angles(0, math.rad(tree.turn), 0).LookVector
	local from = up(foot, tree.branch - 3)
	local under = seat.Position - V(0, 1, 0)
	local neck = CFrame.new(up(foot, tree.branch)) * CFrame.Angles(0, math.rad(tree.turn), 0)
	local branch = Kit.look(parent, "jungle_branch", neck)
	Kit.beam(branch, from, under, 2, bark, WOOD)
	Kit.beam(branch, under - out, under + out * 6, 1.7, bark, WOOD)
	ghost(disc(branch, 3.6, 1.6, under + out * 7.4, LIME, GRASS))
	-- Moss creeps up the trunk.
	local shag = CFrame.new(foot) * CFrame.Angles(0, index * 2, 0)
	ghost(
		part(
			root,
			V(4.6, height * 0.36, 1.2),
			shag * CFrame.new(0, height * 0.34, -wide),
			MOSS,
			GRASS
		)
	)
	JungleShapes.monkey(parent, seat)
end

-- Two curtains of lianas grow together over the way to the temple.
function JungleShapes.gate(parent: Instance, a: Vector3, b: Vector3, sag: number)
	-- The mask in its middle looks to the rockets.
	local right = (a - b).Unit
	local frame = CFrame.fromMatrix((a + b) / 2, right, right:Cross(Vector3.zAxis).Unit)
	local root = Kit.look(parent, "jungle_gate", frame, V((b - a).Magnitude / 152, 1, 1))
	local pieces = 6
	for strand = 0, 1 do
		local last = a
		for i = 1, pieces do
			local share = i / pieces
			local swing = math.sin(share * math.pi * 3 + strand * math.pi) * 2.6
			local drop = sag * 4 * share * (1 - share) * (1 + strand * 0.12)
			local point = a:Lerp(b, share) + V(0, swing - drop, (strand - 0.5) * 2)
			ghost(
				Kit.beam(
					root,
					last,
					point,
					2.1 - strand * 0.5,
					if strand == 0 then BARK else MOSS,
					WOOD
				)
			)
			if strand == 0 and i < pieces then
				local long = 7 + (i * 5) % 9
				JungleShapes.vine(root, point, long, LEAF, if i % 2 == 0 then PINK else GLOW)
			end
			last = point
		end
	end
end

function JungleShapes.flower(parent: Instance, frame: CFrame, height: number, index: number)
	local root = Kit.look(parent, "jungle_flower", frame, Vector3.one * height / 17)
	local tint = if index % 3 == 0 then MAGENTA elseif index % 3 == 1 then ORANGE else VIOLET
	local bend = frame * V(0, height * 0.55, 1.6)
	local neck = frame * V(0, height * 0.92, -0.8)
	Kit.beam(root, frame.Position, bend, 1.6, LEAF, GRASS)
	Kit.beam(root, bend, neck, 1.3, LEAF, GRASS)
	WildShapes.fern(root, frame.Position, height * 0.55, index, 3, { EMERALD, LEAF })
	-- It looks at whoever comes by.
	local bloom = CFrame.new(neck) * frame.Rotation * CFrame.Angles(math.rad(-52), 0, 0)
	for i = 1, 6 do
		local petal = bloom
			* CFrame.Angles(0, i / 6 * math.pi * 2, 0)
			* CFrame.Angles(0.42, 0, 0)
			* CFrame.new(0, 0, -height * 0.27)
		local size = V(height * 0.27, 0.7, height * 0.42)
		ghost(part(root, size, petal, tint:Lerp(PINK, i % 2 * 0.5)))
	end
	local up1 = bloom * CFrame.new(0, 0.9, 0)
	ghost(tube(root, 1.8, height * 0.13, up1 * CFrame.Angles(0, 0, math.pi / 2), GOLD, NEON))
end

function JungleShapes.shrooms(parent: Instance, frame: CFrame, height: number, index: number)
	local size = height / 18
	local root = Kit.look(parent, "jungle_shrooms", frame, V(size, size, 1))
	local tint = if index % 2 == 0 then VIOLET else rgb(236, 62, 88)
	for i = 1, 2 do
		local high = height * (1.24 - i * 0.34)
		local at = (frame * CFrame.Angles(0, i * math.pi, 0) * CFrame.new(0, 0, -5)).Position
		local wide = high * 0.46
		disc(root, high * 0.11, high * 0.86, up(at, high * 0.43), rgb(240, 226, 200))
		ghost(disc(root, wide * 0.8, 0.5, up(at, high * 0.82), CYAN, NEON))
		disc(root, wide, high * 0.13, up(at, high * 0.9), tint)
		disc(root, wide * 0.7, high * 0.12, up(at, high * 1.02), tint:Lerp(PINK, 0.35))
		ghost(
			part(root, V(wide * 0.5, 0.6, wide * 0.5), CFrame.new(up(at, high * 1.08)), STONE_PALE)
		)
	end
end

function JungleShapes.ruin(parent: Instance, frame: CFrame, height: number, index: number)
	local root = Kit.look(parent, "jungle_ruin", frame, V(1, height / 20, 1))
	part(root, V(22, 1.4, 14), frame * CFrame.new(0, 0.7, 0), STONE_DARK, COBBLE)
	for _, side in { -1, 1 } do
		local high = if side < 0 then height else height * 0.94
		part(root, V(4, high, 4), frame * CFrame.new(side * 7, high / 2, 1), STONE, COBBLE)
		part(
			root,
			V(5.2, 1.6, 5.2),
			frame * CFrame.new(side * 7, high * 0.3, 1),
			STONE_PALE,
			COBBLE
		)
	end
	local lintel = frame * CFrame.new(0.6, height + 0.6, 1) * CFrame.Angles(0, 0, -0.06)
	part(root, V(21, 3.6, 5), lintel, STONE_PALE, COBBLE)
	ghost(part(root, V(17, 1, 5.6), lintel * CFrame.new(-1, 2.1, 0), MOSS, GRASS))
	ghost(part(root, V(6, 0.7, 0.4), lintel * CFrame.new(0, 0, -2.6), GLOW, NEON))
	ghost(part(root, V(0.7, 2.4, 0.4), lintel * CFrame.new(0, 0, -2.6), GLOW, NEON))
	-- Leaves pour over the edge, a small tree breaks the wall.
	ghost(
		part(
			root,
			V(8, height * 0.34, 1),
			lintel * CFrame.new(4.6, -height * 0.1, -2.8),
			LEAF,
			GRASS
		)
	)
	ghost(
		part(
			root,
			V(4.8, height * 0.5, 4.8),
			frame * CFrame.new(-7, height * 0.66, 1.2),
			MOSS,
			GRASS
		)
	)
	WildShapes.fern(root, lintel * V(-3, 2.4, 0), 8, index, 5, { LIME, LEAF, TEAL })
	-- What has fallen down.
	local block = frame * CFrame.new(9, 1.6, -6) * CFrame.Angles(0.2, 0.7, 0.4)
	part(root, V(4.6, 4, 4), block, STONE, COBBLE)
	local wall = frame * CFrame.new(-9.6, height * 0.2, 5) * CFrame.Angles(0, 0.3, 0)
	part(root, V(6, height * 0.42, 2.6), wall, STONE_DARK, COBBLE)
	JungleShapes.vine(
		root,
		lintel * V(5, 1, -2.8),
		height * 0.5,
		LEAF,
		if index % 2 == 0 then PINK else ORANGE
	)
end

-- Pillar of stone faces.
function JungleShapes.totem(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "jungle_totem", frame, V(1, height / 26, 1))
	part(root, V(8.6, 1.6, 8.6), frame * CFrame.new(0, 0.8, 0), STONE_DARK, COBBLE)
	local step = (height - 5) / 2
	for i = 0, 1 do
		local wide = 6.4 - i * 0.7
		local head = frame * CFrame.new(0, 1.6 + step * (i + 0.5), 0)
		local tint = if i == 0 then STONE else rgb(196, 116, 70)
		part(root, V(wide, step - 0.5, wide), head, tint, COBBLE)
		ghost(
			part(
				root,
				V(wide + 1.6, 1.2, wide + 1.2),
				head * CFrame.new(0, step * 0.42, 0),
				STONE_PALE,
				COBBLE
			)
		)
		for _, side in { -1, 1 } do
			local eye = head * CFrame.new(side * wide * 0.25, step * 0.14, -wide / 2 - 0.1)
			ghost(part(root, V(1.7, 1.3, 0.5), eye, if i == 0 then GLOW else CYAN, NEON))
			local ear = head * CFrame.new(side * (wide / 2 + 0.9), 0.4, 0)
			ghost(part(root, V(2, step * 0.45, 1.4), ear, tint, COBBLE))
		end
		local mouth = head * CFrame.new(0, -step * 0.24, -wide / 2 - 0.1)
		ghost(part(root, V(wide * 0.62, 1.7, 0.5), mouth, rgb(40, 36, 44)))
	end
	WildShapes.fronds(root, frame * CFrame.new(0, height - 3, 0), 4, 6, 3, { LIME, ORANGE })
end

function JungleShapes.rocks(
	parent: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number
)
	local root = Kit.look(
		parent,
		"jungle_rocks",
		CFrame.new(foot) * CFrame.Angles(0, turn, 0),
		V(radius / 11, height / 15, radius / 11)
	)
	WildShapes.rock(
		root,
		foot,
		radius * 1.7,
		height,
		turn,
		{ STONE_DARK, STONE },
		Enum.Material.Slate
	)
	ghost(disc(root, radius * 0.56, 1.4, up(foot, height * 0.94), MOSS, GRASS))
	WildShapes.fern(root, up(foot, height), 6, turn, 5, { LIME, LEAF })
end

-- Two jaws with teeth on a stem.
function JungleShapes.trap(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "jungle_trap", frame, V(1, height / 19, 1))
	local red, white = rgb(214, 36, 80), rgb(250, 244, 214)
	Kit.beam(root, frame.Position, frame * V(0, height * 0.4, 2.6), 2, EMERALD, GRASS)
	Kit.beam(
		root,
		frame * V(0, height * 0.4, 2.6),
		frame * V(0, height * 0.66, 0.4),
		1.7,
		LEAF,
		GRASS
	)
	WildShapes.fern(root, frame.Position, 8, 0.4, 5, { EMERALD, TEAL })
	local throat = frame * CFrame.new(0, height * 0.7, 1.4)
	for _, side in { -1, 1 } do
		local jaw = throat
			* CFrame.Angles(side * 0.44 + 0.2, 0, 0)
			* CFrame.new(0, side * 0.6, -4.2)
		part(root, V(9, 1.6, 9), jaw, LIME, GRASS)
		ghost(part(root, V(7.4, 0.6, 7.6), jaw * CFrame.new(0, side * -0.8, -0.2), red, NEON))
		for i = -1, 1, 2 do
			local tooth = jaw * CFrame.new(i * 3.2, side * -1.5, -4.2) * CFrame.Angles(0, 0.78, 0)
			ghost(part(root, V(0.9, 2.8, 0.9), tooth, white))
		end
	end
	ghost(part(root, V(3, 0.5, 8), throat * CFrame.new(0, -1.6, -6), MAGENTA))
end

function JungleShapes.bamboo(
	parent: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	rng: Random
)
	local look = V(radius / 9, height / 36, radius / 9)
	local root = Kit.look(parent, "jungle_bamboo", CFrame.new(foot), look)
	for i = 1, 6 do
		local angle = i * 2.4
		local out = V(math.sin(angle), 0, math.cos(angle)) * radius * (0.2 + i / 6 * 0.7)
		local tall = height * rng:NextNumber(0.65, 1)
		local tint = if i % 3 == 0 then rgb(206, 196, 84) else rgb(104, 184, 74)
		local lean = CFrame.new(foot + out) * CFrame.Angles(out.Z * 0.008, 0, -out.X * 0.008)
		local pole = lean * CFrame.new(0, tall / 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
		tube(root, tall, 0.75, pole, tint)
		if i % 2 == 0 then
			local tip = lean * V(0, tall * 0.9, 0)
			local leaf = tip + CFrame.Angles(0, i, 0).LookVector * 6.5 + V(0, 1.6, 0)
			blade(root, tip, leaf, 2.4, 0.3, if i % 4 == 0 then LIME else LEAF)
		end
	end
end

-- Fallen trunk on two rocks.
function JungleShapes.log(parent: Instance, log: JungleThings.Log)
	local left, right = JungleThings.logFeet(log)
	local origin = JungleMap.ORIGIN
	local a, b = up(origin + left, log.height), up(origin + right, log.height + 1.6)
	local way = (b - a).Unit
	local frame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
	local long = (b - a).Magnitude + 20
	local root = Kit.look(parent, "jungle_log", frame, V(long / 77, 1, 1))
	tube(root, long, 3.4, frame, BARK, WOOD)
	ghost(part(root, V(long * 0.8, 1, 4.6), frame * CFrame.new(0, 3.1, 0), MOSS, GRASS))
	for i, foot in { left, right } do
		local stand = CFrame.new(origin + foot) * CFrame.Angles(0, i, 0)
		local size = log.radius / 10
		WildShapes.rock(
			Kit.look(parent, "jungle_rocks", stand, V(size, (log.height - 1) / 15, size)),
			origin + foot,
			log.radius * 1.9,
			log.height,
			i,
			{ STONE, STONE_DARK },
			Enum.Material.Slate
		)
	end
	for _, side in { -1, 1 } do
		local stump = frame * CFrame.new(side * (long / 2 + 0.1), 0, 0)
		ghost(tube(root, 0.4, 2.6, stump, rgb(226, 178, 116), WOOD))
	end
	for i = -1, 1 do
		local at = (a + b) / 2 + way * i * log.span * 0.26
		JungleShapes.vine(
			root,
			up(at, -2.6),
			5 + (i + 1) * 1.6,
			LEAF,
			if i == 0 then GLOW else PINK
		)
	end
end

return table.freeze(JungleShapes)
