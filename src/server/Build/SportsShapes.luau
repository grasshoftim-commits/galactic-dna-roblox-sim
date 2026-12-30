--!strict
-- Shapes for the sports planet: hoops, goals, floodlights, trophies, giant sports gear and the fans.
-- What looks somewhere looks along -Z of its frame; every frame stands on the ground.

local Kit = require(script.Parent.Kit)

local SportsShapes = {}

local rgb = Color3.fromRGB
local WHITE = rgb(246, 248, 255)
local NIGHT = rgb(28, 32, 54)
local STEEL = rgb(120, 130, 158)
local GOLD = rgb(255, 196, 46)
local SILVER = rgb(206, 216, 232)
local BRONZE = rgb(214, 128, 62)
local ORANGE = rgb(255, 122, 30)
local BLUE = rgb(36, 120, 255)
local RED = rgb(236, 48, 58)
local LIME = rgb(190, 255, 50)
local CYAN = rgb(70, 225, 255)
local PINK = rgb(255, 80, 170)
local VIOLET = rgb(130, 70, 235)
local WOOD = rgb(214, 150, 84)
local SKINS = { rgb(255, 214, 170), rgb(224, 168, 116), rgb(158, 104, 66), rgb(104, 66, 44) }
local SHIRTS = { RED, BLUE, rgb(255, 214, 40), rgb(60, 200, 90), ORANGE, WHITE, PINK, CYAN, VIOLET }

SportsShapes.WHITE = WHITE
SportsShapes.NIGHT = NIGHT
SportsShapes.STEEL = STEEL
SportsShapes.GOLD = GOLD
SportsShapes.ORANGE = ORANGE
SportsShapes.BLUE = BLUE
SportsShapes.RED = RED
SportsShapes.LIME = LIME
SportsShapes.CYAN = CYAN
SportsShapes.PINK = PINK
SportsShapes.VIOLET = VIOLET
SportsShapes.SHIRTS = SHIRTS

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local CLOTH = Enum.Material.Fabric
local PLANKS = Enum.Material.WoodPlanks
local SMOOTH = Enum.Material.SmoothPlastic

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc

-- Only decoration: nobody bumps into it, and it casts no shadow.
function SportsShapes.ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.CastShadow = false
	return p
end
local ghost = SportsShapes.ghost

function SportsShapes.shine(p: BasePart): BasePart
	p.Reflectance = 0.18
	return p
end
local shine = SportsShapes.shine

-- Colour on the ground whose upper side lies at `top`.
function SportsShapes.paint(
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

function SportsShapes.paintDisc(
	root: Instance,
	at: Vector3,
	radius: number,
	top: number,
	color: Color3,
	material: Enum.Material?
): BasePart
	return ghost(disc(root, radius, 0.2, at + V(0, top - 0.1, 0), color, material))
end

-- Thin circle on the ground.
function SportsShapes.circle(
	root: Instance,
	at: Vector3,
	radius: number,
	width: number,
	top: number,
	color: Color3
)
	Kit.ring(root, at + V(0, top - 0.1, 0), radius, 20, 0.2, width, color, SMOOTH)
end

-- Outline of a rectangle on the ground.
function SportsShapes.outline(
	root: Instance,
	frame: CFrame,
	width: number,
	length: number,
	line: number,
	top: number,
	color: Color3
)
	for _, side in { -1, 1 } do
		local x, z = side * (width - line) / 2, side * (length - line) / 2
		SportsShapes.paint(root, frame * CFrame.new(x, 0, 0), line, length, top, color)
		SportsShapes.paint(root, frame * CFrame.new(0, 0, z), width, line, top + 0.01, color)
	end
end

-- Large letters on a board; it is read from where the frame looks to.
function SportsShapes.sign(
	root: Instance,
	size: Vector3,
	frame: CFrame,
	text: string,
	color: Color3,
	back: Color3
)
	local board = trim(root, size, frame, back)
	local label = Kit.text(board, text, color)
	-- Scaled letters are 100 pixels high at most, so large boards need coarse ones.
	local surface = label.Parent :: SurfaceGui
	surface.PixelsPerStud = math.max(4, 90 / size.Y)
	label.Font = Enum.Font.LuckiestGuy
end

-- A fan; cheap, because there are hundreds of them.
function SportsShapes.fan(root: Instance, frame: CFrame, index: number, rng: Random)
	local shirt = SHIRTS[rng:NextInteger(1, #SHIRTS)]
	trim(root, V(6, 7, 4), frame * CFrame.new(0, 3.5, 0), shirt)
	trim(root, V(4.2, 4, 4), frame * CFrame.new(0, 9, -0.2), SKINS[index * 7 % #SKINS + 1])
	if index % 6 == 0 then
		-- Holds up a scarf.
		local scarf = SHIRTS[(index * 5) % #SHIRTS + 1]
		trim(root, V(9, 2, 0.8), frame * CFrame.new(0, 13.4, 0), scarf, CLOTH)
	end
end

-- Cup with two handles; `s` is its height.
function SportsShapes.cup(root: Instance, foot: Vector3, s: number, color: Color3, turn: number)
	local function ring(radius: number, low: number, high: number, tint: Color3?)
		local at = foot + V(0, (low + high) / 2 * s, 0)
		shine(disc(root, radius * s, (high - low) * s, at, tint or color))
	end
	ring(0.24, 0, 0.12, NIGHT)
	ring(0.18, 0.12, 0.2)
	ring(0.06, 0.2, 0.42)
	ring(0.2, 0.42, 0.52)
	ring(0.29, 0.52, 0.66)
	ring(0.33, 0.66, 0.9)
	ring(0.37, 0.9, 0.96)
	ghost(disc(root, 0.3 * s, 0.01 * s, foot + V(0, 0.965 * s, 0), NIGHT))
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	for _, side in { -1, 1 } do
		local a, b = V(side * 0.33, 0.84, 0) * s, V(side * 0.52, 0.8, 0) * s
		local c, d = V(side * 0.5, 0.6, 0) * s, V(side * 0.27, 0.54, 0) * s
		for _, piece in { { a, b }, { b, c }, { c, d } } do
			ghost(shine(Kit.beam(root, frame * piece[1], frame * piece[2], 0.06 * s, color)))
		end
	end
end

-- Star out of five rays, standing upright.
function SportsShapes.star(root: Instance, frame: CFrame, size: number, color: Color3)
	for i = 0, 4 do
		local ray = frame * CFrame.Angles(0, 0, i * math.pi * 2 / 5) * CFrame.new(0, size * 0.3, 0)
		if size > 10 then
			for _, side in { -1, 1 } do
				local wing = ray * CFrame.new(side * size * 0.06, 0, 0)
				local lean = CFrame.Angles(0, 0, side * 0.3)
				trim(root, V(size * 0.17, size * 0.62, size * 0.18), wing * lean, color, NEON)
			end
		else
			trim(root, V(size * 0.27, size * 0.62, size * 0.18), ray, color, NEON)
		end
	end
	trim(root, V(size * 0.4, size * 0.4, size * 0.2), frame, color, NEON)
end

function SportsShapes.hoop(root: Instance, frame: CFrame, height: number)
	part(root, V(7, 3, 7), frame * CFrame.new(0, 1.5, 2), NIGHT, METAL)
	part(root, V(2.4, height * 0.8, 2.4), frame * CFrame.new(0, height * 0.4, 2), STEEL, METAL)
	local a, b = frame * V(0, height * 0.72, 2), frame * V(0, height * 0.86, -7)
	Kit.beam(root, a, b, 1.8, STEEL, METAL)
	local board = frame * CFrame.new(0, height * 0.86, -8)
	part(root, V(20, 13, 0.9), board, WHITE)
	trim(root, V(21.4, 14.4, 0.6), board * CFrame.new(0, 0, 0.3), VIOLET, NEON)
	local square = board * CFrame.new(0, -1.6, -0.5)
	for _, side in { -1, 1 } do
		trim(root, V(0.7, 6, 0.3), square * CFrame.new(side * 3.6, 0, 0), ORANGE)
		trim(root, V(7.9, 0.7, 0.3), square * CFrame.new(0, side * 2.7, 0), ORANGE)
	end
	local rim = (board * CFrame.new(0, -4.6, -5)).Position
	Kit.ring(root, rim, 4, 8, 0.8, 0.8, ORANGE, NEON)
	for i = 0, 5 do
		local angle = i / 6 * math.pi * 2
		local way = V(math.cos(angle), 0, math.sin(angle))
		ghost(Kit.beam(root, rim + way * 3.8, rim + way * 2.3 - V(0, 5.6, 0), 0.24, WHITE))
	end
end

-- `size` is width, height and depth; the net hangs towards +Z.
function SportsShapes.goal(root: Instance, frame: CFrame, size: Vector3, post: number)
	local half, high, deep = size.X / 2, size.Y, size.Z
	for _, side in { -1, 1 } do
		part(root, V(post, high, post), frame * CFrame.new(side * half, high / 2, 0), WHITE)
		local top, low = frame * V(side * half, high, 0), frame * V(side * half, 0, deep)
		ghost(Kit.beam(root, top, low, 0.7, WHITE))
	end
	part(root, V(size.X + post, post, post), frame * CFrame.new(0, high, 0), WHITE)
	for i = 0, 8 do
		local x = -half + size.X * i / 8
		ghost(Kit.beam(root, frame * V(x, high, 0), frame * V(x, 0, deep), 0.2, WHITE))
	end
	for i = 1, 4 do
		local y, z = high * (1 - i / 5), deep * i / 5
		ghost(Kit.beam(root, frame * V(-half, y, z), frame * V(half, y, z), 0.2, WHITE))
	end
end

function SportsShapes.mast(root: Instance, frame: CFrame, height: number, lit: boolean)
	disc(root, 4.6, 3, frame * V(0, 1.5, 0), NIGHT, METAL)
	part(root, V(3.2, height, 3.2), frame * CFrame.new(0, height / 2, 0), SILVER, METAL)
	for i = 1, 3 do
		local band = frame * CFrame.new(0, height * i * 0.2, 0)
		trim(root, V(3.7, 1.4, 3.7), band, if i % 2 == 0 then ORANGE else CYAN, NEON)
	end
	local head = frame * CFrame.new(0, height, -1.5) * CFrame.Angles(-0.35, 0, 0)
	trim(root, V(24, 15, 2), head, NIGHT, METAL)
	for x = -1, 1 do
		for y = -1, 1, 2 do
			local lamp = head * CFrame.new(x * 7.4, y * 3.5, -1.2)
			trim(root, V(6, 5.6, 0.7), lamp, rgb(255, 250, 225), NEON)
		end
	end
	if lit then
		local lamp = trim(root, V(1, 1, 1), head * CFrame.new(0, 0, -3), WHITE)
		lamp.Transparency = 1
		Kit.light(lamp, rgb(255, 246, 220), 60, 1.6)
	end
end

function SportsShapes.podium(root: Instance, frame: CFrame, height: number)
	local steps = {
		{ x = 0, high = height, text = "1", tint = GOLD, cup = 26 },
		{ x = 13, high = height * 0.66, text = "2", tint = SILVER, cup = 19 },
		{ x = -13, high = height * 0.42, text = "3", tint = BRONZE, cup = 17 },
	}
	disc(root, 21, 1.4, frame * V(0, 0.7, 0), NIGHT)
	ghost(disc(root, 21.4, 0.5, frame * V(0, 0.7, 0), CYAN, NEON))
	for _, step in steps do
		local block = frame * CFrame.new(step.x, step.high / 2 + 1, 0)
		part(root, V(12.6, step.high, 13), block, WHITE)
		local top = frame * CFrame.new(step.x, step.high + 1.2, 0)
		trim(root, V(13, 0.8, 13.6), top, step.tint, NEON)
		local plate = frame * CFrame.new(step.x, step.high / 2 + 1, -6.7)
		local size = V(8, step.high * 0.86, 0.3)
		SportsShapes.sign(root, size, plate, step.text, step.tint, NIGHT)
		SportsShapes.cup(root, top.Position + V(0, 0.4, 0), step.cup, step.tint, 0)
	end
end

function SportsShapes.boxingRing(root: Instance, frame: CFrame)
	local side = 36
	part(root, V(side + 4, 5, side + 4), frame * CFrame.new(0, 2.5, 0), BLUE)
	part(root, V(side, 0.4, side), frame * CFrame.new(0, 5.2, 0), WHITE, CLOTH)
	trim(root, V(side + 4.4, 0.8, side + 4.4), frame * CFrame.new(0, 4.2, 0), GOLD, NEON)
	local mark = frame * CFrame.new(0, 5.35, 0) * CFrame.Angles(math.pi / 2, 0, 0)
	SportsShapes.star(root, mark, 14, RED)
	local ropes = { RED, WHITE, BLUE }
	for i = 0, 3 do
		local face = frame * CFrame.Angles(0, i * math.pi / 2, 0)
		local corner = face * CFrame.new(side / 2, 0, -side / 2)
		local tint = if i % 2 == 0 then RED else BLUE
		part(root, V(2, 10.6, 2), corner * CFrame.new(0, 10, 0), tint)
		trim(root, V(3.6, 7, 3.6), corner * CFrame.new(0, 11, 0), tint, CLOTH)
		for k, rope in ropes do
			trim(root, V(side, 0.6, 0.6), face * CFrame.new(0, 6 + k * 2.6, -side / 2), rope)
		end
		-- Stairs on two sides.
		if i % 2 == 0 then
			local step = face * CFrame.new(0, 1.2, -side / 2 - 4)
			part(root, V(6, 2.4, 5), step, STEEL, METAL)
		end
	end
end

function SportsShapes.diving(root: Instance, frame: CFrame, height: number)
	for _, x in { -5, 5 } do
		part(root, V(2.4, height, 3), frame * CFrame.new(x, height / 2, 3), WHITE)
	end
	for i = 1, 3 do
		local y = height * (i / 3) - 1
		local long = 26 - i * 3
		local deck = frame * CFrame.new(0, y, -long / 2 + 7)
		part(root, V(13, 1.4, long), deck, if i % 2 == 0 then ORANGE else CYAN)
		trim(root, V(13.4, 0.5, long + 0.4), deck, WHITE, NEON)
		for _, x in { -6, 6 } do
			local rail = frame * CFrame.new(x, y + 2.6, 1)
			trim(root, V(0.5, 4, 12), rail, SILVER, METAL).Transparency = 0.3
		end
	end
	for i = 1, 5 do
		local rung = frame * CFrame.new(0, i * height / 5.6, 5)
		trim(root, V(6, 0.6, 0.6), rung, SILVER, METAL)
	end
end

function SportsShapes.halfpipe(root: Instance, frame: CFrame, height: number)
	local long = 34
	for _, side in { -1, 1 } do
		-- Curved wall out of straight pieces.
		local last = V(side * 7, 0.4, 0)
		for i = 1, 5 do
			local angle = i / 5 * math.pi / 2.1
			local reach = side * (7 + math.sin(angle) * 11)
			local point = V(reach, 0.4 + (1 - math.cos(angle)) * height, 0)
			local way = point - last
			local at = frame
				* CFrame.new((last + point) / 2)
				* CFrame.Angles(0, 0, math.atan2(way.Y, way.X))
			local size = V(way.Magnitude + 0.7, 1, long)
			part(root, size, at, if i % 2 == 0 then WOOD else CYAN, PLANKS)
			last = point
		end
		local deck = frame * CFrame.new(side * 21, height * 0.88, 0)
		part(root, V(7, 1.2, long), deck, NIGHT)
		local edge = deck * CFrame.new(-side * 3.6, 0.6, 0)
		trim(root, V(0.9, 0.9, long + 0.6), edge, PINK, NEON)
		for _, z in { -1, 1 } do
			local leg = frame * CFrame.new(side * 22, height * 0.44, z * long * 0.42)
			part(root, V(2.4, height * 0.88, 2.4), leg, STEEL, METAL)
		end
	end
	part(root, V(16, 1, long), frame * CFrame.new(0, 0.3, 0), WOOD, PLANKS)
end

-- Football, basketball or tennis ball of any size, as a monument.
function SportsShapes.ball(root: Instance, at: Vector3, radius: number, kind: string)
	local tint = if kind == "football" then WHITE elseif kind == "tennis" then LIME else ORANGE
	local body = part(root, Vector3.one * radius * 2, CFrame.new(at), tint)
	body.Shape = Enum.PartType.Ball
	local turned = CFrame.new(at) * CFrame.Angles(0.4, 0.5, 0.2)
	if kind == "football" then
		-- Twelve black spots, like the corners of an icosahedron.
		local golden = (1 + math.sqrt(5)) / 2
		for _, a in { -1, 1 } do
			for _, b in { -golden, golden } do
				for _, way in { V(0, a, b), V(a, b, 0), V(b, 0, a) } do
					local out = turned:VectorToWorldSpace(way.Unit)
					local spot = CFrame.lookAt(at + out * radius * 0.94, at + out * radius * 2)
						* CFrame.Angles(0, math.pi / 2, 0)
					ghost(Kit.tube(root, radius * 0.1, radius * 0.3, spot, NIGHT))
				end
			end
		end
		return
	end
	local seam = if kind == "tennis" then WHITE else NIGHT
	local turns = { CFrame.identity }
	if kind ~= "tennis" then
		table.insert(turns, CFrame.Angles(0, math.pi / 2, 0))
		table.insert(turns, CFrame.Angles(0, 0, math.pi / 2))
	end
	for _, turn in turns do
		ghost(Kit.tube(root, radius * 0.07, radius * 1.012, turned * turn, seam))
	end
	for _, side in { -1, 1 } do
		local cut = turned * CFrame.new(side * radius * 0.62, 0, 0)
		ghost(Kit.tube(root, radius * 0.07, radius * 0.8, cut, seam))
	end
end

-- Giant racket, stuck in the ground, and the ball it has just hit.
function SportsShapes.racket(root: Instance, frame: CFrame, height: number)
	local tilt = frame * CFrame.Angles(0, 0, 0.16)
	part(root, V(3.4, height * 0.42, 3.4), tilt * CFrame.new(0, height * 0.2, 0), NIGHT, CLOTH)
	for i = 1, 3 do
		trim(root, V(3.8, 0.9, 3.8), tilt * CFrame.new(0, height * 0.08 * i, 0), LIME)
	end
	local centre = tilt * CFrame.new(0, height * 0.7, 0)
	local wide, high = height * 0.24, height * 0.3
	local function around(i: number): Vector3
		local angle = i / 16 * math.pi * 2
		return centre * V(math.sin(angle) * wide, math.cos(angle) * high, 0)
	end
	for i = 1, 16 do
		Kit.beam(root, around(i - 1), around(i), 2.2, if i % 4 < 2 then RED else WHITE)
	end
	for i = -3, 3 do
		local share = i / 4
		local reach = math.sqrt(1 - share * share) * 2
		trim(root, V(0.35, high * reach, 0.35), centre * CFrame.new(share * wide, 0, 0), WHITE)
		trim(root, V(wide * reach, 0.35, 0.35), centre * CFrame.new(0, share * high, 0), WHITE)
	end
	SportsShapes.ball(root, (centre * CFrame.new(3, 2, -6)).Position, 5, "tennis")
	disc(root, 9, 1.6, frame * V(0, 0.4, 0), rgb(196, 98, 52), Enum.Material.Ground)
end

function SportsShapes.monument(
	root: Instance,
	frame: CFrame,
	radius: number,
	high: number,
	kind: string
)
	local ball = radius * 0.86
	local foot = high - ball * 2
	disc(root, radius * 0.8, foot, frame * V(0, foot / 2, 0), NIGHT)
	disc(root, radius * 0.96, 2, frame * V(0, 1, 0), WHITE)
	local glow = if kind == "football" then CYAN else VIOLET
	ghost(disc(root, radius * 0.84, 0.9, frame * V(0, foot - 0.8, 0), glow, NEON))
	SportsShapes.ball(root, frame * V(0, foot + ball - 1.4, 0), ball, kind)
end

function SportsShapes.pins(root: Instance, frame: CFrame, height: number)
	for row = 0, 2 do
		for i = 0, row do
			local foot = frame * V((i - row / 2) * 9, 0, row * 7.4 - 7)
			local function ring(radius: number, low: number, high: number, tint: Color3): BasePart
				local at = foot + V(0, (low + high) / 2 * height, 0)
				return disc(root, radius, (high - low) * height, at, tint)
			end
			ring(2.4, 0, 0.16, WHITE)
			ring(3.4, 0.15, 0.51, WHITE)
			ring(2.2, 0.5, 0.72, WHITE)
			ghost(ring(2.35, 0.54, 0.575, RED))
			local top = CFrame.new(foot + V(0, height * 0.8, 0))
			part(root, Vector3.one * height * 0.24, top, WHITE).Shape = Enum.PartType.Ball
		end
	end
end

function SportsShapes.barbell(root: Instance, frame: CFrame, height: number)
	local middle = frame * CFrame.new(0, height / 2, 0)
	Kit.tube(root, 38, 1.2, middle, SILVER, METAL)
	for _, side in { -1, 1 } do
		for i, tint in { RED, NIGHT, GOLD } do
			local plate = middle * CFrame.new(side * (6 + i * 2.8), 0, 0)
			Kit.tube(root, 2.6, height * (0.56 - i * 0.06), plate, tint)
			ghost(Kit.tube(root, 2.8, height * 0.12, plate, WHITE))
		end
	end
end

function SportsShapes.kart(root: Instance, frame: CFrame, tint: Color3, number: string)
	local function block(size: Vector3, x: number, y: number, z: number, color: Color3)
		part(root, size, frame * CFrame.new(x, y, z), color)
	end
	block(V(5, 2, 17), 0, 2.4, 0, tint)
	block(V(3.6, 1.6, 5), 0, 2, -10, tint)
	block(V(11, 0.8, 3), 0, 1.6, -12.4, WHITE)
	block(V(11, 0.9, 3), 0, 6.6, 8.6, NIGHT)
	block(V(1, 4, 2), 0, 4.8, 8.4, NIGHT)
	block(V(9, 2.4, 7), 0, 2.4, 1.6, NIGHT)
	block(V(3, 2.6, 3.4), 0, 4.2, 5, tint)
	trim(root, V(3.4, 3.4, 3.4), frame * CFrame.new(0, 4.8, 0.6), WHITE)
	trim(root, V(3.6, 1.2, 3.6), frame * CFrame.new(0, 5, 0.4), CYAN, NEON)
	for _, x in { -1, 1 } do
		for _, z in { -7.6, 6.6 } do
			local wheel = frame * CFrame.new(x * 5, 2.2, z)
			Kit.tube(root, 2.6, 2.4, wheel, NIGHT, Enum.Material.Rubber)
			ghost(Kit.tube(root, 2.8, 1.1, wheel, LIME, NEON))
		end
	end
	local plate = frame * CFrame.new(0, 3.5, -5) * CFrame.Angles(math.pi / 2, 0, 0)
	SportsShapes.sign(root, V(4, 4, 0.2), plate, number, NIGHT, WHITE)
end

function SportsShapes.sneaker(root: Instance, frame: CFrame, height: number)
	part(root, V(12, 3, 31), frame * CFrame.new(0, 1.5, 0), WHITE)
	trim(root, V(12.6, 0.8, 31.6), frame * CFrame.new(0, 1.3, 0), CYAN, NEON)
	part(root, V(11, height * 0.5, 13), frame * CFrame.new(0, 3 + height * 0.25, 8), RED)
	local cuff = frame * CFrame.new(0, height * 0.74, 10)
	part(root, V(11.6, height * 0.24, 9), cuff, WHITE, CLOTH)
	part(root, V(11, 5, 11), frame * CFrame.new(0, 5.4, -9), RED)
	trim(root, V(11.6, 4, 4.6), frame * CFrame.new(0, 5, -13.2), WHITE)
	-- The tongue rises towards the ankle.
	local slope = frame * CFrame.new(0, 3 + height * 0.25, -2.5)
	Kit.wedge(root, V(11, height * 0.5, 9), slope, RED)
	for i = 0, 3 do
		local lace = frame * CFrame.new(0, 5.6 + i * 2.1, -6 + i * 2.1) * CFrame.Angles(0.8, 0, 0)
		trim(root, V(8, 0.9, 1.6), lace, WHITE)
	end
	for _, side in { -1, 1 } do
		-- Two plain bars, no brand.
		for i = 0, 1 do
			local at = frame * CFrame.new(side * 5.7, 7.6, 5.5 + i * 4)
			trim(root, V(0.6, 7, 1.8), at, GOLD, NEON)
		end
	end
end

function SportsShapes.umpire(root: Instance, frame: CFrame, height: number)
	for _, x in { -2.4, 2.4 } do
		for _, z in { -2.4, 2.4 } do
			local a, b = frame * V(x * 1.4, 0, z * 1.4), frame * V(x, height * 0.7, z)
			Kit.beam(root, a, b, 0.8, WHITE)
		end
	end
	part(root, V(6, 1, 6), frame * CFrame.new(0, height * 0.7, 0), BLUE)
	part(root, V(6, 6, 1), frame * CFrame.new(0, height * 0.86, 2.6), BLUE)
	for i = 1, 4 do
		trim(root, V(6, 0.5, 0.5), frame * CFrame.new(0, i * height * 0.14, -3), WHITE)
	end
	trim(root, V(12, 0.8, 9), frame * CFrame.new(0, height * 1.24, 0), ORANGE, CLOTH)
	trim(root, V(0.6, height * 0.5, 0.6), frame * CFrame.new(0, height, 3), WHITE)
end

return SportsShapes
