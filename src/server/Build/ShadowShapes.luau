--!strict
-- Shapes for the shadow planet: dead trees, runes, chains, giant eyes, broken portals and the fog
-- that hurts. What looks somewhere looks along -Z of its frame.

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local Kit = require(script.Parent.Kit)

local ShadowShapes = {}

local NIGHT = Color3.fromRGB(66, 54, 96)
local ROCK = Color3.fromRGB(94, 78, 132)
local STONE = Color3.fromRGB(124, 108, 166)
local PALE = Color3.fromRGB(172, 156, 214)
local BARK = Color3.fromRGB(84, 66, 104)
local IRON = Color3.fromRGB(104, 96, 132)
local VIOLET = Color3.fromRGB(200, 98, 255)
local MAGENTA = Color3.fromRGB(255, 84, 214)
local GHOST = Color3.fromRGB(120, 250, 232)
local AMBER = Color3.fromRGB(255, 190, 50)
local FOG = Color3.fromRGB(168, 50, 226)
local FOG_DARK = Color3.fromRGB(104, 30, 160)

local SLATE = Enum.Material.Slate
local BASALT = Enum.Material.Basalt
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SMOOTH = Enum.Material.SmoothPlastic

ShadowShapes.NIGHT = NIGHT
ShadowShapes.ROCK = ROCK
ShadowShapes.STONE = STONE
ShadowShapes.PALE = PALE
ShadowShapes.VIOLET = VIOLET
ShadowShapes.MAGENTA = MAGENTA
ShadowShapes.GHOST = GHOST
ShadowShapes.AMBER = AMBER

local part, disc, beam = Kit.part, Kit.disc, Kit.beam
local ghost, up = DesertShapes.ghost, DesertShapes.up
local V = Vector3.new

-- Chain whose links stand on edge and lie flat by turns; it hangs down by `sag`.
function ShadowShapes.chain(
	parent: Instance,
	from: Vector3,
	to: Vector3,
	sag: number,
	links: number,
	thick: number
)
	local function point(i: number): Vector3
		local share = i / links
		return from:Lerp(to, share) - V(0, sag * 4 * share * (1 - share), 0)
	end
	for i = 1, links do
		local a, b = point(i - 1), point(i)
		local reach = (b - a).Unit * thick * 0.35
		local link = ghost(beam(parent, a - reach, b + reach, thick, IRON, STEEL))
		local flat = V(thick, thick * 0.4, link.Size.Z)
		link.Size = if i % 2 == 0 then flat else V(flat.Y, flat.X, flat.Z)
		local turned = link.CFrame * CFrame.Angles(0, 0, i % 2 * math.pi / 2)
		link.Parent = Kit.look(parent, "shadow_link", turned, V(thick, thick, flat.Z))
	end
end

-- Signs that glow, one above the other; `frame` is the middle of the lowest one.
function ShadowShapes.runes(
	root: Instance,
	frame: CFrame,
	count: number,
	step: number,
	wide: number,
	glow: Color3
)
	for i = 1, count do
		local at = frame * CFrame.new(0, (i - 1) * step, 0)
		local thin = wide * 0.17
		if i % 3 == 1 then
			ghost(part(root, V(thin, step * 0.7, 0.3), at, glow, NEON))
			local arm = at * CFrame.new(wide * 0.2, step * 0.12, 0) * CFrame.Angles(0, 0, 0.8)
			ghost(part(root, V(thin, step * 0.42, 0.3), arm, glow, NEON))
		elseif i % 3 == 2 then
			local tilt = CFrame.Angles(0, 0, 0.785)
			ghost(part(root, V(wide * 0.42, wide * 0.42, 0.3), at * tilt, glow, NEON))
		else
			for _, side in { -1, 1 } do
				local arm = at
					* CFrame.new(side * wide * 0.14, 0, 0)
					* CFrame.Angles(0, 0, side * 0.5)
				ghost(part(root, V(thin, step * 0.62, 0.3), arm, glow, NEON))
			end
		end
	end
end

-- Dead tree that reaches out like a hand; some have a face.
function ShadowShapes.tree(
	parent: Instance,
	foot: Vector3,
	height: number,
	turn: number,
	face: boolean
)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local h = height
	local root = Kit.look(parent, "shadow_tree", frame, Vector3.one * h / 36)
	local trunk = { V(0, -0.03, 0), V(0.05, 0.16, 0.02), V(-0.05, 0.34, -0.03), V(0.03, 0.54, 0) }
	for i = 2, #trunk do
		local a, b = frame * (trunk[i - 1] * h), frame * (trunk[i] * h)
		local p = beam(root, a, b + (b - a) * 0.1, h * (0.17 - i * 0.022), BARK, Enum.Material.Wood)
		p.CastShadow = true
	end
	for i = 1, 3 do
		local way = CFrame.Angles(0, i * 2.1 + 0.4, 0).LookVector
		local a = frame * (V(0, 0.08, 0) * h)
		local b = frame * ((way * 0.17 - V(0, 0.02, 0)) * h)
		ghost(beam(root, a, b, h * 0.06, BARK, Enum.Material.Wood))
	end
	for i = 1, 4 do
		local way = CFrame.Angles(0, i * 1.7, 0).LookVector
		local start = V(0.03, 0.54, 0):Lerp(V(-0.05, 0.34, -0.03), i % 3 * 0.42)
		local reach = 0.2 + i % 3 * 0.05
		local knee = start + way * reach + V(0, 0.08, 0)
		local tip = knee + way * 0.05 + V(0, 0.2 + i % 2 * 0.09, 0)
		local claw = tip - way * 0.1 + V(0, 0.09, 0)
		ghost(beam(root, frame * (start * h), frame * (knee * h), h * 0.05, BARK, SLATE))
		ghost(beam(root, frame * (knee * h), frame * (tip * h), h * 0.034, BARK, SLATE))
		ghost(beam(root, frame * (tip * h), frame * (claw * h), h * 0.02, VIOLET, NEON))
	end
	if face then
		for _, side in { -1, 1 } do
			local eye = frame
				* CFrame.new(V(side * 0.032 - 0.01, 0.29, -0.09) * h)
				* CFrame.Angles(0, 0, side * 0.35)
			ghost(part(root, V(h * 0.04, h * 0.02, h * 0.03), eye, AMBER, NEON))
		end
		local mouth = frame * CFrame.new(V(0.005, 0.235, -0.075) * h)
		ghost(part(root, V(h * 0.07, h * 0.018, h * 0.03), mouth, AMBER, NEON))
	end
end

function ShadowShapes.obelisk(parent: Instance, frame: CFrame, height: number, glow: Color3)
	local root = Kit.look(parent, "shadow_obelisk", frame, V(1, height / 40, 1))
	part(root, V(10, 2, 10), frame * CFrame.new(0, 1, 0), ROCK, BASALT)
	part(root, V(8, 2, 8), frame * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0.2, 0), STONE, SLATE)
	local lean = frame * CFrame.new(0, 3, 0) * CFrame.Angles(0.04, 0, 0.05)
	local body = height * 0.7
	for i = 0, 2 do
		local wide = 6 - i * 0.8
		local twist = CFrame.Angles(0, (i - 1) * 0.07, 0)
		local at = lean * CFrame.new(0, body * (i + 0.5) / 3, 0) * twist
		part(root, V(wide, body / 3 + 0.4, wide), at, if i == 1 then ROCK else NIGHT, BASALT)
	end
	-- The tip has broken off and floats.
	local gap = lean * CFrame.new(0, body + 1.6, 0)
	ghost(part(root, V(2.4, 1.6, 2.4), gap, glow, NEON))
	DesertShapes.pyramid(root, gap * CFrame.new(0.4, 1.6, 0), 4.8, height * 0.2, ROCK, BASALT)
	for _, side in { 0, 1 } do
		local front = lean * CFrame.Angles(0, side * math.pi, 0) * CFrame.new(0, body * 0.14, -3.2)
		ShadowShapes.runes(root, front, 3, body * 0.27, 4.6, glow)
	end
end

-- Giant eye that looks out of a rock.
function ShadowShapes.eye(parent: Instance, frame: CFrame, radius: number, height: number)
	local root = Kit.look(parent, "shadow_eye", frame, Vector3.one * height / 30)
	local y = height * 0.52
	local r = height * 0.33
	for i = 1, 5, 2 do
		local angle = (i - 3) * 0.6
		local at = frame
			* CFrame.Angles(0, math.pi + angle, 0)
			* CFrame.new(0, 0, -radius * 0.4)
			* CFrame.Angles(0.12, i, 0)
		local tall = height * (1.1 - math.abs(i - 3) * 0.2)
		local tint = if i % 2 == 0 then ROCK else NIGHT
		DesertShapes.pyramid(root, at * CFrame.new(0, -2, 0), radius * 1.15, tall, tint, BASALT)
	end
	local block = frame * CFrame.new(0, y * 0.9, r * 0.5)
	part(root, V(r * 2.3, y * 1.9, r * 1.6), block, ROCK, BASALT)
	local ball = part(root, Vector3.one * r * 2, frame * CFrame.new(0, y, -r * 0.2), PALE, SMOOTH)
	ball.Shape = Enum.PartType.Ball
	local front = frame * CFrame.new(0, y, -r * 1.05) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(root, 1.2, r * 0.66, front, AMBER, NEON))
	ghost(Kit.tube(root, 1.5, r * 0.46, front, MAGENTA, NEON))
	local slit = frame * CFrame.new(0, y, -r * 1.12)
	ghost(part(root, V(r * 0.24, r * 0.95, 1.6), slit, NIGHT, SMOOTH))
	-- Lids of rock, half closed, with thorns as lashes.
	for _, side in { -1, 1 } do
		for i = -1, 1 do
			local lid = frame
				* CFrame.new(i * r * 0.72, y + side * r * (0.92 - math.abs(i) * 0.26), -r * 0.86)
				* CFrame.Angles(side * -0.3, 0, -side * i * 0.5)
			part(root, V(r * 0.95, r * 0.42, r * 0.9), lid, if i == 0 then STONE else ROCK, SLATE)
			if side == 1 then
				local lash = lid * CFrame.new(0, r * 0.16, -r * 0.2) * CFrame.Angles(-0.5, 0, 0)
				ShadowShapes.thorn(root, lash, r * 0.28, r * 0.7, NIGHT)
			end
		end
	end
	Kit.light(ball, AMBER, 34, 1.4)
end

-- Hand of stone that breaks out of the ground and holds an orb.
function ShadowShapes.hand(parent: Instance, frame: CFrame, height: number)
	local s = height / 40
	local root = Kit.look(parent, "shadow_hand", frame, Vector3.one * s)
	local function bar(a: Vector3, b: Vector3, thick: number, tint: Color3)
		return beam(root, frame * (a * s), frame * (b * s), thick * s, tint, SLATE)
	end
	bar(V(0, -2, 3), V(0, 13, 1), 10, ROCK)
	ghost(bar(V(0, 7, 2), V(0, 9.4, 1.8), 11.4, IRON))
	local palm = frame * CFrame.new(V(0, 17, 0) * s) * CFrame.Angles(-0.12, 0, 0)
	part(root, V(15, 11, 6) * s, palm, STONE, SLATE)
	for i = 0, 3 do
		local x = (i - 1.5) * 3.9
		local long = 1 - math.abs(i - 1.4) * 0.13
		local a = V(x, 21.6, 0.4)
		local b = V(x * 1.16, 21.6 + 8.4 * long, 1.8)
		local c = V(x * 1.1, 21.6 + 15 * long, -3)
		local d = V(x * 0.9, 21.6 + 17 * long, -8.6)
		bar(a, b, 3.5, STONE)
		bar(b, c, 3.1, ROCK)
		bar(c, d, 2.5, STONE)
		ghost(bar(d, d + (d - c).Unit * 3, 1.5, NIGHT))
	end
	bar(V(-7, 15, 0), V(-11.6, 20, -3), 3.8, STONE)
	bar(V(-11.6, 20, -3), V(-9.6, 26, -8), 3.2, ROCK)
	-- The orb, with a ring around it.
	local middle = frame * CFrame.new(V(0, 27.4, -6.4) * s)
	local orb = ghost(part(root, Vector3.one * 9.4 * s, middle, VIOLET, NEON)) :: Part
	orb.Shape = Enum.PartType.Ball
	for i = 1, 8 do
		local at = middle * CFrame.Angles(0.5, i * math.pi / 4, 0) * CFrame.new(0, 0, -7.6 * s)
		ghost(part(root, V(2.6, 0.7, 1.6) * s, at, MAGENTA, NEON))
	end
	Kit.light(orb, VIOLET, 42, 2.4)
	-- Broken ground.
	for i = 1, 6 do
		local at = frame
			* CFrame.Angles(0, i * 1.05, 0)
			* CFrame.new(0, 1, -9.5 * s)
			* CFrame.Angles(0.7, i, 0)
		part(root, V(7, 3, 5) * s, at, if i % 2 == 0 then ROCK else NIGHT, BASALT)
	end
end

-- Wall of a ruined hall with pointed windows, light still burns behind it.
function ShadowShapes.ruin(parent: Instance, frame: CFrame, radius: number, height: number)
	local size = V(radius / 17, height / 42, radius / 17)
	local root = Kit.look(parent, "shadow_ruin", frame, size)
	local wide = radius * 1.8
	local bay = wide / 3
	local tops = { 0.72, 1, 0.52 }
	for i = 0, 3 do
		local x = -wide / 2 + i * bay
		local tall = height * (if i == 0 then 0.86 elseif i == 3 then 0.6 else 1.08)
		part(root, V(4, tall, 6), frame * CFrame.new(x, tall / 2 - 1, 0), NIGHT, BASALT)
		local tip = frame * CFrame.new(x, tall - 1, 0)
		ShadowShapes.thorn(root, tip, 6, height * 0.2, ROCK)
	end
	for i, top in tops do
		local x = -wide / 2 + (i - 0.5) * bay
		local sill = height * 0.16
		part(root, V(bay, sill, 4), frame * CFrame.new(x, sill / 2, 0), ROCK, SLATE)
		if top > 0.6 then
			local head = height * top
			local glass = height * 0.46
			local pane = frame * CFrame.new(x, sill + glass / 2, 0.4)
			local tint = if i == 1 then VIOLET else MAGENTA
			ghost(part(root, V(bay - 3.6, glass, 0.6), pane, tint, NEON)).Transparency = 0.25
			ghost(part(root, V(0.8, glass, 1.2), pane, NIGHT, BASALT))
			ghost(part(root, V(bay - 3.6, 0.8, 1.2), pane, NIGHT, BASALT))
			for _, side in { -1, 1 } do
				local arch = frame
					* CFrame.new(x + side * bay * 0.22, sill + glass + 0.6, 0)
					* CFrame.Angles(0, 0, side * 0.75)
				part(root, V(bay * 0.72, 3, 4.4), arch, STONE, SLATE)
			end
			local rest = head - sill - glass - 3
			if rest > 2 then
				local wall = frame * CFrame.new(x, head - rest / 2, 0) * CFrame.Angles(0, 0, 0.04)
				part(root, V(bay, rest, 4), wall, ROCK, SLATE)
			end
		end
	end
	-- Stones that have come loose hang in the air.
	for i = 1, 6 do
		local at = frame
			* CFrame.new(wide * (0.2 + i % 3 * 0.14), height * (0.5 + i * 0.09), i % 2 * 4 - 2)
			* CFrame.Angles(i, i * 0.7, 0.4)
		ghost(part(root, V(3.4, 2.4, 2.6) * (1.2 - i * 0.09), at, STONE, SLATE))
	end
	for i = 1, 3 do
		local at = frame * CFrame.new(i * 7 - 15, 1, -radius * 0.55) * CFrame.Angles(0.2, i, 0.25)
		part(root, V(6, 3, 4), at, if i == 2 then STONE else ROCK, SLATE)
	end
end

-- Piece of ground that has been torn out and hangs above its hole on chains.
function ShadowShapes.floater(parent: Instance, frame: CFrame, radius: number, height: number)
	local scale = Vector3.one * radius / 12
	local hole = Kit.look(parent, "shadow_pit", frame, scale)
	for i = 1, 4 do
		local at = frame
			* CFrame.Angles(0, i * math.pi / 2, 0)
			* CFrame.new(0, 0, -radius * 0.72)
			* CFrame.Angles(0.42, 0.6, 0)
		local tall = 9 + i % 3 * 5
		DesertShapes.pyramid(hole, at * CFrame.new(0, -2, 0), radius * 0.8, tall, ROCK, BASALT)
	end
	local pit = ghost(disc(hole, radius * 0.6, 0.4, up(frame.Position, 0.2), MAGENTA, NEON))
	Kit.light(pit, MAGENTA, 34, 1.6)
	local block = frame * CFrame.new(0, height * 0.58, 0) * CFrame.Angles(0.07, 0.3, -0.09)
	local root = Kit.look(parent, "shadow_isle", block, scale)
	local flip = block * CFrame.Angles(math.pi, 0, 0)
	DesertShapes.pyramid(root, flip, radius * 2, radius * 1.7, ROCK, BASALT)
	part(root, V(radius * 2, 4, radius * 2), block * CFrame.new(0, 1.6, 0), STONE, SLATE)
	ghost(part(root, V(radius * 2.06, 0.8, radius * 2.06), block, VIOLET, NEON))
	-- A crooked tower still stands on it.
	local tower = block * CFrame.new(-radius * 0.25, 3, radius * 0.2) * CFrame.Angles(0, 0, 0.07)
	local tall = height * 0.26
	part(
		root,
		V(radius * 0.8, tall, radius * 0.8),
		tower * CFrame.new(0, tall / 2, 0),
		NIGHT,
		BASALT
	)
	local roof = tower * CFrame.new(0, tall, 0)
	DesertShapes.pyramid(root, roof, radius * 1.1, tall * 0.9, ROCK, SLATE)
	local window = tower * CFrame.new(0, tall * 0.62, -radius * 0.41)
	ghost(part(root, V(radius * 0.2, tall * 0.34, 0.5), window, AMBER, NEON))
	ShadowShapes.tree(parent, block * V(radius * 0.55, 3, -radius * 0.4), radius * 1.3, 1, false)
	for i = 1, 3 do
		local way = CFrame.Angles(0, i * math.pi * 2 / 3, 0).LookVector
		local a = block * (way * radius * 0.9)
		local b = frame * (way * radius * 0.8 + V(0, 2, 0))
		ShadowShapes.chain(parent, a, b, 0, 5, 1.9)
	end
end

-- Heart of the shadow world: a crystal that four pillars keep in chains.
function ShadowShapes.heart(parent: Instance, foot: Vector3, radius: number, height: number)
	local root = Kit.look(parent, "shadow_heart", CFrame.new(foot))
	disc(root, radius, 1.4, up(foot, 0.7), ROCK, BASALT)
	disc(root, radius * 0.72, 1.2, up(foot, 1.8), NIGHT, BASALT)
	ghost(disc(root, radius * 0.5, 0.3, up(foot, 2.5), VIOLET, NEON))
	local middle = CFrame.new(up(foot, height * 0.56))
	local crystal = DesertShapes.pyramid(root, middle, 13, height * 0.36, VIOLET, NEON)
	local flip = middle * CFrame.Angles(math.pi, 0, 0)
	DesertShapes.pyramid(root, flip, 13, height * 0.3, MAGENTA, NEON)
	for i = 1, 4 do
		-- Splinters of a dark shell.
		local shell = middle
			* CFrame.Angles(0, i * math.pi / 2 + 0.785, 0)
			* CFrame.new(0, i % 2 * 5 - 3, -8.4)
			* CFrame.Angles(0.24, 0, 0.3)
		ghost(part(root, V(5, 13, 1.6), shell, NIGHT, BASALT))
		local turn = CFrame.new(foot) * CFrame.Angles(0, i * math.pi / 2 + 0.785, 0)
		local pillar = turn * CFrame.new(0, 0, -radius + 3) * CFrame.Angles(-0.1, 0, 0)
		local tall = height * (0.62 + i % 2 * 0.1)
		part(root, V(4.6, tall, 4.6), pillar * CFrame.new(0, tall / 2, 0), ROCK, SLATE)
		DesertShapes.pyramid(root, pillar * CFrame.new(0, tall, 0), 6, 7, NIGHT, BASALT)
		local front = pillar * CFrame.new(0, tall * 0.24, -2.4)
		ShadowShapes.runes(root, front, 3, tall * 0.2, 3.4, MAGENTA)
		local hook = pillar * V(0, tall * 0.9, 2)
		ShadowShapes.chain(parent, hook, middle * V(0, 2, 0), 1.5, 5, 1.7)
	end
	Kit.light(crystal[1], VIOLET, 60, 3)
	Kit.emitter(crystal[1], {
		Name = "Motes",
		Texture = Kit.SPARKLE,
		Rate = 14,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(3, 9),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(1.8, 0),
		Color = ColorSequence.new(MAGENTA, VIOLET),
	})
end

-- Broken mirror as tall as a house.
function ShadowShapes.mirror(parent: Instance, frame: CFrame, height: number)
	local wide = height * 0.42
	local root = Kit.look(parent, "shadow_mirror", frame, Vector3.one * height / 36)
	part(root, V(wide * 1.5, 3, 8), frame * CFrame.new(0, 1.5, 0), ROCK, BASALT)
	local lean = frame * CFrame.new(0, height / 12, 0) * CFrame.Angles(0.06, 0, -0.04)
	local tall = height * 0.72
	for _, side in { -1, 1 } do
		part(root, V(2.6, tall, 3), lean * CFrame.new(side * wide / 2, tall / 2, 0), IRON, STEEL)
		local arch = lean * CFrame.new(side * wide * 0.25, tall + wide * 0.22, 0)
		local slope = CFrame.Angles(0, 0, -side * 0.78)
		part(root, V(wide * 0.78, 2.6, 3), arch * slope, IRON, STEEL)
		local horn = lean
			* CFrame.new(side * wide * 0.5, tall, 0)
			* CFrame.Angles(0, 0, -side * 0.5)
		ShadowShapes.thorn(root, horn, 3.4, 8, NIGHT)
	end
	local glass = part(
		root,
		V(wide - 2, tall, 0.8),
		lean * CFrame.new(0, tall / 2, 0.4),
		Color3.fromRGB(120, 96, 190),
		Enum.Material.Glass
	)
	glass.Reflectance = 0.35
	glass:SetAttribute("Keep", true)
	local start = V(wide * 0.1, tall * 0.62, -0.2)
	for i = 1, 6 do
		local angle = i * math.pi / 3 + 0.3
		local tip = start + V(math.cos(angle) * wide * 0.36, math.sin(angle) * tall * 0.26, 0)
		ghost(beam(root, lean * start, lean * tip, 0.45, GHOST, NEON))
	end
	ghost(part(root, V(2.6, 2.6, 1), lean * CFrame.new(start) * CFrame.Angles(0, 0, 0.7), NIGHT))
	local jewel = lean * CFrame.new(0, tall + wide * 0.44, -1) * CFrame.Angles(0, 0, 0.785)
	Kit.light(ghost(part(root, V(3.4, 3.4, 3), jewel, GHOST, NEON)), GHOST, 26, 1.2)
	for i = 1, 5 do
		local shard = frame
			* CFrame.new((i - 3) * wide * 0.34, 3 + i % 2 * 5, -5 - i % 3)
			* CFrame.Angles(0.3, 0.4 * i, i)
		local p = ghost(part(root, V(2.4, 4, 0.4), shard, PALE, Enum.Material.Glass))
		p.Reflectance = 0.3
	end
end

-- Bunch of dark crystals with a burning core.
function ShadowShapes.crystals(
	parent: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	turn: number
)
	local base = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local size = V(radius / 13, height / 48, radius / 13)
	local root = Kit.look(parent, "shadow_crystals", base, size)
	local dark = Color3.fromRGB(84, 40, 140)
	local main = base * CFrame.Angles(0.06, 0, 0.05) * CFrame.new(0, -2, 0)
	DesertShapes.pyramid(root, main, radius * 0.95, height, dark, Enum.Material.Glacier)
	for i = 1, 3 do
		local lean = base
			* CFrame.Angles(0, i * math.pi / 1.5 + 0.4, 0)
			* CFrame.new(0, -1.5, -radius * 0.44)
			* CFrame.Angles(-0.26 - i % 2 * 0.14, 0.6, 0)
		local tint = if i % 2 == 0 then ROCK else dark
		local tall = height * (0.34 + i % 3 * 0.13)
		DesertShapes.pyramid(root, lean, radius * 0.66, tall, tint, Enum.Material.Glacier)
		local core = lean * CFrame.new(0, tall * 0.4, -radius * 0.22) * CFrame.Angles(0.12, 0, 0)
		local glow = if i % 2 == 0 then MAGENTA else VIOLET
		ghost(part(root, V(1.4, tall * 0.62, 1.4), core, glow, NEON))
	end
end

-- Crooked tower whose clock has stopped.
function ShadowShapes.clock(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "shadow_clock", frame, Vector3.one * height / 52)
	part(root, V(17, 4, 17), frame * CFrame.new(0, 1, 0), ROCK, BASALT)
	local lean = frame * CFrame.Angles(0.03, 0, 0.08)
	local low, high = height * 0.44, height * 0.3
	part(root, V(12, low, 12), lean * CFrame.new(0, low / 2 + 2, 0), NIGHT, BASALT)
	local belt = lean * CFrame.new(0, low + 2, 0)
	part(root, V(14, 2, 14), belt, STONE, SLATE)
	local room = belt * CFrame.Angles(0, 0, -0.05) * CFrame.new(0, high / 2 + 1, 0)
	part(root, V(13, high, 13), room, ROCK, SLATE)
	for i = 0, 1 do
		local face = room * CFrame.Angles(0, i * math.pi, 0) * CFrame.new(0, 0, -6.7)
		local turned = face * CFrame.Angles(0, math.pi / 2, 0)
		ghost(Kit.tube(root, 0.8, 5.6, turned, IRON, STEEL))
		ghost(Kit.tube(root, 1.1, 4.8, turned, GHOST, NEON))
		for k = 0, 3 do
			local mark = face * CFrame.Angles(0, 0, k * math.pi / 2) * CFrame.new(0, 3.8, -0.6)
			ghost(part(root, V(0.7, 1.4, 0.5), mark, NIGHT))
		end
		local big = face * CFrame.Angles(0, 0, -0.4) * CFrame.new(0, 1.7, -0.8)
		ghost(part(root, V(0.7, 4, 0.5), big, NIGHT))
		local small = face * CFrame.Angles(0, 0, 1.3) * CFrame.new(0, 1.2, -0.8)
		ghost(part(root, V(0.9, 2.6, 0.5), small, NIGHT))
	end
	local roof = room * CFrame.new(0, high / 2, 0)
	part(root, V(15, 1.6, 15), roof, STONE, SLATE)
	DesertShapes.pyramid(root, roof * CFrame.Angles(0, 0, 0.09), 14, height * 0.28, NIGHT, BASALT)
	local door = lean * CFrame.new(0, 6, -6.1)
	ghost(part(root, V(4, 8, 0.6), door, VIOLET, NEON))
	for i = 1, 4 do
		local gear = frame
			* CFrame.new(10 - i * 5.4, 1.4 + i % 2, -9.4)
			* CFrame.Angles(0.5, i, math.pi / 2 - 0.4)
		ghost(Kit.tube(root, 1, 2.4 - i * 0.3, gear, IRON, STEEL))
	end
end

-- Crooked lamp with a ghost light.
function ShadowShapes.lantern(parent: Instance, frame: CFrame, height: number, lit: boolean)
	local h = height
	local root = Kit.look(parent, "shadow_lamp", frame, Vector3.one * h / 18)
	part(root, V(3.6, 1.2, 3.6), frame * CFrame.new(0, 0.6, 0), ROCK, BASALT)
	local points =
		{ V(0, 0, 0), V(0.07, 0.42, 0), V(-0.04, 0.78, 0), V(0.1, 1, 0), V(0.3, 0.94, 0) }
	for i = 2, #points do
		local a, b = frame * (points[i - 1] * h), frame * (points[i] * h)
		beam(root, a, b + (b - a).Unit * 0.3, 1.3 - i * 0.12, IRON, STEEL)
	end
	local hook = frame * CFrame.new(points[5] * h)
	ghost(part(root, V(0.3, 2, 0.3), hook * CFrame.new(0, -1, 0), IRON, STEEL))
	local cage = hook * CFrame.new(0, -3.4, 0) * CFrame.Angles(0, 0.6, 0.12)
	local flame = ghost(part(root, V(1.7, 2.4, 1.7), cage, GHOST, NEON))
	ghost(part(root, V(2.6, 0.5, 2.6), cage * CFrame.new(0, -1.4, 0), NIGHT, STEEL))
	ghost(part(root, V(3, 0.7, 3), cage * CFrame.new(0, 1.5, 0), NIGHT, STEEL))
	if lit then
		Kit.light(flame, GHOST, 30, 1.6)
	end
end

function ShadowShapes.brazier(parent: Instance, foot: Vector3, height: number)
	local root = Kit.look(parent, "shadow_brazier", CFrame.new(foot), V(1, height / 17, 1))
	part(root, V(6, 2, 6), CFrame.new(up(foot, 1)), ROCK, BASALT)
	disc(root, 1.6, height - 4, up(foot, height / 2), NIGHT, BASALT)
	disc(root, 3.8, 2, up(foot, height - 1.8), IRON, STEEL)
	for i = 1, 4 do
		local claw = CFrame.new(up(foot, height - 1.6))
			* CFrame.Angles(0, i * math.pi / 2, 0)
			* CFrame.new(0, 0, -3.8)
			* CFrame.Angles(-0.3, 0, 0)
		ShadowShapes.thorn(root, claw, 1.8, 4.6, NIGHT)
	end
	local fire = ghost(disc(root, 3, 0.3, up(foot, height - 0.7), MAGENTA, NEON))
	Kit.emitter(fire, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 20,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(6, 10),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Right,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0.4),
		Color = ColorSequence.new(Color3.fromRGB(255, 180, 255), VIOLET),
	})
	Kit.light(fire, VIOLET, 44, 2.2)
end

-- Two huge thorns that bend towards each other and never meet, held by a chain.
function ShadowShapes.thorns(
	parent: Instance,
	frame: CFrame,
	span: number,
	height: number,
	thick: number
)
	local root = Kit.look(parent, "shadow_thorngate", frame, V(span / 96, height / 66, 1))
	local tips: { Vector3 } = {}
	for _, side in { -1, 1 } do
		local last = frame * V(side * span / 2, -3, 0)
		for i = 1, 9 do
			local share = i / 9
			local angle = share * math.pi * 0.44
			local x = side * span / 2 * math.cos(angle) * (1 + 0.16 * math.sin(share * math.pi))
			local high = height * (if side > 0 then 1 else 0.9)
			local at = frame * V(x, math.sin(angle) * high, math.sin(share * 5) * 2.4)
			local wide = thick * 1.7 * (1 - share * 0.82)
			local reach = (at - last).Unit * wide * 0.24
			local tint = if i % 2 == 0 then ROCK else NIGHT
			beam(root, last - reach, at + reach, wide, tint, BASALT)
			if i > 1 and i < 9 then
				-- Small thorns on the outside and light in the joints.
				local out = CFrame.new(last)
					* frame.Rotation
					* CFrame.Angles(0, 0, -side * (1.2 - angle))
				ShadowShapes.thorn(root, out, wide * 0.7, wide * 1.5, STONE)
				if i % 2 == 0 then
					local joint = CFrame.lookAt(last, at)
					local size = V(wide * 1.03, wide * 1.03, 1)
					ghost(part(root, size, joint, if side > 0 then MAGENTA else VIOLET, NEON))
				end
			end
			last = at
		end
		table.insert(tips, last)
	end
	local a, b = tips[1], tips[2]
	ShadowShapes.chain(parent, a, b, 7, 9, 2)
	-- An eye of light hangs in the middle.
	local hang = CFrame.new((a + b) / 2 - V(0, 10, 0)) * frame.Rotation * CFrame.Angles(0, 0, 0.785)
	local jewel = ghost(part(root, V(6, 6, 3), hang, GHOST, NEON))
	ghost(part(root, V(8, 8, 2), hang, IRON, STEEL))
	Kit.light(jewel, GHOST, 50, 2)
end

-- Ring of stone that has burst, a rest of the gate still shimmers in it.
function ShadowShapes.portal(
	parent: Instance,
	frame: CFrame,
	span: number,
	height: number,
	thick: number
)
	local root = Kit.look(parent, "shadow_portal", frame, V(span / 40, height / 42, 1))
	local middle = frame * CFrame.new(0, height / 2, 0)
	local rx, ry = span / 2, height / 2
	local pieces = 14
	for i = 1, pieces do
		local a = (i - 0.5) / pieces * math.pi * 2 - math.pi / 2
		local lost = i == 9 or i == 10 -- these have drifted away
		local out = if lost then 1.22 else 1
		local at = middle
			* CFrame.new(math.cos(a) * rx * out, math.sin(a) * ry * out, if lost then -3 else 0)
			* CFrame.Angles(0, 0, a + (if lost then 0.5 else 0))
		local long = math.pi * (rx + ry) / pieces + 1.4
		local tint = if i % 2 == 0 then ROCK else NIGHT
		part(root, V(thick, long, thick * 1.2), at, tint, BASALT)
		if i % 2 == 0 then
			for _, face in { -1, 1 } do
				local rune = at * CFrame.new(0, 0, face * thick * 0.61) * CFrame.Angles(0, 0, 0.785)
				ghost(part(root, V(2.2, 2.2, 0.4), rune, MAGENTA, NEON))
			end
		end
	end
	for i, size in { 0.84, 0.6, 0.34 } do
		local film = middle * CFrame.new(0, 0, i * 0.2 - 0.4) * CFrame.Angles(0, 0, i * 0.5)
		local tint = if i == 1 then FOG_DARK elseif i == 2 then VIOLET else MAGENTA
		local round =
			ghost(Kit.ellipsoid(parent, V(rx * 2, ry * 2, 0) * size + V(0, 0, 0.8), film, tint))
		round.Material = NEON
		round.Color = Kit.neonColor(tint)
		round.Transparency = 0.3 + i * 0.1
	end
	for _, side in { -1, 1 } do
		local block = frame * CFrame.new(side * span / 2, 1.5, 0) * CFrame.Angles(0, side * 0.2, 0)
		part(root, V(thick * 1.7, 5, thick * 1.9), block, STONE, SLATE)
	end
end

-- Shadow energy on the ground: patches that glow, and mist that creeps over them.
function ShadowShapes.fog(root: Instance, at: Vector3, radius: number, index: number, rng: Random)
	local lift = index % 5 * 0.004
	ghost(disc(root, radius * 0.93, 0.2, up(at, 0.05 + lift), FOG, NEON))
	ghost(disc(root, radius * 0.74, 0.2, up(at, 0.1 + lift), FOG_DARK, NEON))
	ghost(disc(root, radius * 0.4, 0.2, up(at, 0.15 + lift), FOG, NEON))
	local lobes = 3
	for i = 1, lobes do
		local angle = (i + rng:NextNumber(-0.25, 0.25)) / lobes * math.pi * 2
		local way = V(math.cos(angle), 0, math.sin(angle))
		local size = radius * rng:NextNumber(0.3, 0.44)
		local spot = at + way * (radius * 1.04 - size)
		ghost(disc(root, size, 0.2, up(spot, 0.02 + i * 0.006 + lift), FOG, NEON))
		-- Banks of mist.
		local bank = CFrame.new(up(at + way * radius * 0.46, 1.1)) * CFrame.Angles(0, angle, 0)
		local bulk = V(radius * 1.1, 2.6 + i % 2 * 1.2, radius * 0.8)
		local mist = ghost(Kit.ellipsoid(root, bulk, bank, FOG_DARK:Lerp(FOG, i % 2 * 0.7), SMOOTH))
		mist.Transparency = 0.5
	end
	local source =
		ghost(part(root, V(radius * 1.4, 0.4, radius * 1.4), CFrame.new(up(at, 0.8)), FOG))
	source.Transparency = 1
	Kit.emitter(source, {
		Name = "Mist",
		Texture = Kit.SMOKE,
		Rate = 7,
		Lifetime = NumberRange.new(2.5, 4),
		Speed = NumberRange.new(0.4, 1.4),
		SpreadAngle = Vector2.new(70, 70),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
		LightEmission = 0.25,
		LightInfluence = 0,
		Size = NumberSequence.new(radius * 0.4, radius * 0.75),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.45),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(150, 60, 235), Color3.fromRGB(60, 16, 110)),
	})
	Kit.emitter(source, {
		Name = "Sparks",
		Texture = Kit.SPARKLE,
		Rate = 5,
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(2, 5),
		SpreadAngle = Vector2.new(20, 20),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(0.9, 0),
		Color = ColorSequence.new(MAGENTA, VIOLET),
	})
end

-- Thorn out of a single wedge, for the many small ones; its pointed side looks along Z.
function ShadowShapes.thorn(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	tint: Color3
)
	local at = frame * CFrame.new(0, height / 2, 0) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.wedge(root, V(width * 0.7, height, width), at, tint, BASALT))
end

return table.freeze(ShadowShapes)
