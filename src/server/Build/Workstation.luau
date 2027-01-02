--!strict
-- The computer in the corner of a lab: desk with screens, a tower full of lights and a gaming
-- chair. Whoever sits down on the chair looks at the part named "Screen".

local Kit = require(script.Parent.Kit)

export type Workstation = {
	prompt: ProximityPrompt,
	seat: Seat,
	exit: CFrame, -- floor behind the chair, where the player gets up
}

local Workstation = {}

local STEEL, NEON, GLASS = Enum.Material.SmoothPlastic, Enum.Material.Neon, Enum.Material.Glass
local WHITE = Color3.fromRGB(150, 164, 214)
local BLACK = Color3.fromRGB(24, 26, 38)
local GREY = Color3.fromRGB(52, 56, 78)
local SCREEN = Color3.fromRGB(10, 14, 36)
local ORANGE = Color3.fromRGB(255, 150, 50)
local PAPER = Color3.fromRGB(255, 226, 90)

local part, neon = Kit.part, Kit.neon

local function detail(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Wheel that faces the player, unlike Kit.disc.
local function wheel(
	parent: Instance,
	at: CFrame,
	radius: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(depth, radius * 2, radius * 2)
	local p = part(parent, size, at * CFrame.Angles(0, math.rad(90), 0), color, material)
	p.Shape = Enum.PartType.Cylinder
	detail(p)
	return p
end

-- Screen with a glowing frame; the picture is on its -Z side.
local function monitor(parent: Instance, at: CFrame, size: Vector2, color: Color3): BasePart
	part(parent, Vector3.new(size.X + 0.24, size.Y + 0.24, 0.22), at, BLACK)
	detail(
		neon(
			parent,
			Vector3.new(size.X + 0.3, size.Y + 0.3, 0.08),
			at * CFrame.new(0, 0, 0.1),
			color
		)
	)
	return detail(
		part(parent, Vector3.new(size.X, size.Y, 0.06), at * CFrame.new(0, 0, -0.11), SCREEN)
	)
end

local function bars(parent: Instance, at: CFrame, size: Vector2, values: { number }, color: Color3)
	local step = size.X * 0.84 / #values
	for index, value in values do
		local height = size.Y * 0.5 * value
		local x = size.X * 0.42 - (index - 0.5) * step -- seen from -Z, +X is on the left
		local bar = at * CFrame.new(x, -size.Y * 0.4 + height / 2, -0.16)
		detail(
			neon(
				parent,
				Vector3.new(step * 0.62, height, 0.04),
				bar,
				color:Lerp(WHITE, index / #values * 0.4)
			)
		)
	end
end

local function title(parent: Instance, at: CFrame, size: Vector2, text: string, color: Color3)
	local plate = detail(part(parent, Vector3.new(size.X * 0.9, size.Y * 0.24, 0.04), at, SCREEN))
	Kit.text(plate, text, color:Lerp(WHITE, 0.35))
end

local function buildDesk(folder: Instance, at: CFrame, color: Color3)
	part(folder, Vector3.new(9.4, 0.3, 3), at * CFrame.new(0, 3, 0), WHITE)
	part(folder, Vector3.new(9.4, 0.2, 2.8), at * CFrame.new(0, 2.76, 0.05), GREY)
	detail(neon(folder, Vector3.new(9.45, 0.12, 0.1), at * CFrame.new(0, 2.76, -1.4), color))
	for _, side in { -1, 1 } do
		-- Slanted legs with a strip of light.
		local leg = at * CFrame.new(side * 4.1, 1.35, 0.1) * CFrame.Angles(0, 0, math.rad(side * 7))
		part(folder, Vector3.new(0.5, 2.8, 2.3), leg, BLACK)
		detail(neon(folder, Vector3.new(0.14, 2.6, 0.08), leg * CFrame.new(0, 0, -1.17), color))
	end
	-- Drawers.
	local box = at * CFrame.new(-2.7, 1.4, 0.2)
	part(folder, Vector3.new(1.9, 2.5, 2.1), box, WHITE)
	for row = -1, 1 do
		local drawer = box * CFrame.new(0, row * 0.8, -1.07)
		detail(part(folder, Vector3.new(1.7, 0.7, 0.08), drawer, GREY))
		detail(
			neon(folder, Vector3.new(0.7, 0.1, 0.06), drawer * CFrame.new(0, 0.16, -0.06), color)
		)
	end
	-- Board with a frame of light on the wall behind the screens.
	local wall = at * CFrame.new(0, 6, 1.5)
	detail(part(folder, Vector3.new(9.2, 5.2, 0.15), wall, BLACK))
	for _, side in { -1, 1 } do
		detail(
			neon(folder, Vector3.new(9.4, 0.14, 0.2), wall * CFrame.new(0, side * 2.6, 0), color)
		)
		detail(
			neon(folder, Vector3.new(0.14, 5.3, 0.2), wall * CFrame.new(side * 4.65, 0, 0), color)
		)
	end
end

local function buildScreens(folder: Instance, at: CFrame, color: Color3)
	local tones = Kit.tones(color)
	-- The big one in the middle stands in front of the player.
	local middle = at * CFrame.new(0, 5.15, 0.75)
	local wide = Vector2.new(4.2, 2.5)
	local screen = monitor(folder, middle, wide, tones.light)
	screen.Name = "Screen"
	title(folder, middle * CFrame.new(0, 0.62, -0.16), wide, "GALACTIC OS", tones.light)
	-- Small picture of the upgrade tree.
	local function dot(x: number, y: number, tint: Color3)
		local spot = middle * CFrame.new(x, y, -0.17)
		detail(neon(folder, Vector3.new(0.26, 0.26, 0.05), spot, tint))
	end
	local function line(x1: number, y1: number, x2: number, y2: number, tint: Color3)
		local a, b = middle * Vector3.new(x1, y1, -0.15), middle * Vector3.new(x2, y2, -0.15)
		detail(Kit.beam(folder, a, b, 0.07, tint, NEON))
	end
	for index, tint in { tones.cool, color, tones.warm } do
		local x = (2 - index) * 1.2
		line(0, -1, x, -0.62, WHITE)
		line(x, -0.62, x, -0.22, tint)
		line(x, -0.22, x - 0.3, 0.16, tint)
		line(x, -0.22, x + 0.3, 0.16, tint)
		dot(x, -0.62, tint)
		dot(x, -0.22, tint)
		dot(x - 0.3, 0.16, tint)
		dot(x + 0.3, 0.16, tint)
	end
	dot(0, -1, WHITE)
	part(folder, Vector3.new(0.4, 1, 0.3), at * CFrame.new(0, 3.6, 0.95), GREY)
	part(folder, Vector3.new(1.8, 0.14, 1), at * CFrame.new(0, 3.2, 0.9), GREY)

	local small = Vector2.new(2, 1.7)
	for _, side in { -1, 1 } do
		local tint = if side == 1 then tones.cool else tones.warm
		local frame = at
			* CFrame.new(side * 3.35, 4.9, 0.35)
			* CFrame.Angles(0, math.rad(side * 24), 0)
		monitor(folder, frame, small, tint)
		title(
			folder,
			frame * CFrame.new(0, 0.55, -0.16),
			small,
			if side == 1 then "TEMPO" else "RAKETE",
			tint
		)
		bars(
			folder,
			frame,
			small,
			if side == 1 then { 0.3, 0.45, 0.6, 0.8, 1 } else { 0.9, 0.5, 0.7, 1, 0.6 },
			tint
		)
		part(folder, Vector3.new(0.3, 0.9, 0.24), frame * CFrame.new(0, -1.3, 0.14), GREY)
	end
	-- Note with the password.
	local note = middle * CFrame.new(-1.72, -1.5, -0.22) * CFrame.Angles(0, 0, math.rad(6))
	Kit.text(detail(part(folder, Vector3.new(0.95, 0.62, 0.04), note, PAPER)), "GATC", BLACK)
	Kit.light(screen, color, 11, 0.9)
end

local function buildThings(folder: Instance, at: CFrame, color: Color3)
	local tones = Kit.tones(color)
	-- Keyboard with glowing keys, mouse on its pad.
	detail(part(folder, Vector3.new(4.4, 0.04, 1.3), at * CFrame.new(-0.4, 3.18, -0.75), BLACK))
	local board = at * CFrame.new(0, 3.27, -0.75) * CFrame.Angles(math.rad(-4), 0, 0)
	part(folder, Vector3.new(2.7, 0.16, 0.95), board, GREY)
	for row = 0, 2 do
		for column = 0, 8 do
			local key = board * CFrame.new(1.14 - column * 0.285, 0.12, 0.28 - row * 0.28)
			local tint = tones.deep:Lerp(tones.light, (column + row) / 10)
			detail(neon(folder, Vector3.new(0.22, 0.1, 0.2), key, tint))
		end
	end
	detail(part(folder, Vector3.new(0.36, 0.2, 0.55), at * CFrame.new(-1.95, 3.29, -0.75), WHITE))
	detail(neon(folder, Vector3.new(0.08, 0.06, 0.3), at * CFrame.new(-1.95, 3.4, -0.85), color))
	-- Mug, and a little rocket as decoration.
	Kit.disc(folder, 0.24, 0.55, at * Vector3.new(2.3, 3.42, -0.8), color)
	local toy = at * CFrame.new(-4.2, 3.15, -0.6)
	Kit.disc(folder, 0.3, 0.1, toy.Position + Vector3.new(0, 0.05, 0), GREY)
	Kit.disc(folder, 0.18, 0.7, toy.Position + Vector3.new(0, 0.6, 0), WHITE)
	detail(part(folder, Vector3.new(0.22, 0.22, 0.22), toy * CFrame.new(0, 1.05, 0), ORANGE))
	for _, side in { -1, 1 } do
		local fin = toy * CFrame.new(side * 0.22, 0.32, 0)
		detail(part(folder, Vector3.new(0.16, 0.3, 0.1), fin, ORANGE))
	end

	-- Tower with a window: fans, cooler and memory inside.
	local tower = at * CFrame.new(3, 1.25, -0.1)
	part(folder, Vector3.new(1.6, 2.4, 2), tower, BLACK)
	detail(neon(folder, Vector3.new(1.66, 0.1, 0.1), tower * CFrame.new(0, 1.2, -1), color))
	for index, tint in { tones.light, color, tones.cool } do
		local fan = tower * CFrame.new(0, 1.55 - index * 0.75, -1.02)
		wheel(folder, fan, 0.33, 0.06, tint, NEON)
		wheel(folder, fan, 0.25, 0.1, BLACK)
		for blade = 0, 1 do
			local turn = fan
				* CFrame.new(0, 0, -0.06)
				* CFrame.Angles(0, 0, math.rad(45 + blade * 90))
			detail(part(folder, Vector3.new(0.4, 0.08, 0.04), turn, GREY))
		end
	end
	local glass = detail(
		part(folder, Vector3.new(0.05, 2.1, 1.7), tower * CFrame.new(-0.83, 0, 0), color, GLASS)
	)
	glass.Transparency = 0.6
end

local function buildChair(folder: Instance, at: CFrame, color: Color3): Seat
	local foot = at.Position
	Kit.disc(folder, 0.2, 1.3, foot + Vector3.new(0, 0.95, 0), GREY, STEEL)
	for index = 0, 4 do
		local arm = at * CFrame.Angles(0, index * math.pi * 2 / 5, 0) * CFrame.new(0, 0.3, -0.6)
		detail(part(folder, Vector3.new(0.26, 0.2, 1.3), arm, BLACK))
		detail(part(folder, Vector3.new(0.3, 0.3, 0.3), arm * CFrame.new(0, -0.14, -0.55), GREY))
	end
	local cushion = part(folder, Vector3.new(2.3, 0.4, 2.2), at * CFrame.new(0, 1.7, 0), BLACK)
	cushion.CanCollide = false
	for _, side in { -1, 1 } do
		detail(
			part(folder, Vector3.new(0.4, 0.5, 2.1), at * CFrame.new(side * 1.1, 1.85, 0), color)
		)
		detail(
			part(folder, Vector3.new(0.2, 0.8, 0.3), at * CFrame.new(side * 1.35, 2.3, -0.1), GREY)
		)
		detail(
			part(folder, Vector3.new(0.4, 0.18, 1.3), at * CFrame.new(side * 1.35, 2.75, 0), BLACK)
		)
	end
	-- High back with wings and a head rest, leaning a little.
	local back = at * CFrame.new(0, 3.5, -1.15) * CFrame.Angles(math.rad(-7), 0, 0)
	detail(part(folder, Vector3.new(1.7, 3.4, 0.4), back, BLACK))
	for _, side in { -1, 1 } do
		local wing = back
			* CFrame.new(side * 1, 0.1, 0.12)
			* CFrame.Angles(0, math.rad(side * -22), 0)
		detail(part(folder, Vector3.new(0.5, 2.7, 0.42), wing, color))
		detail(
			neon(
				folder,
				Vector3.new(0.09, 2.9, 0.06),
				back * CFrame.new(side * 0.6, 0, -0.22),
				color
			)
		)
	end
	detail(part(folder, Vector3.new(1.2, 0.6, 0.3), back * CFrame.new(0, 1.15, 0.3), color))
	detail(part(folder, Vector3.new(1.3, 0.5, 0.25), back * CFrame.new(0, -0.9, 0.3), color))

	local seat = Instance.new("Seat")
	seat.Name = "Chair"
	seat.Anchored = true
	seat.CanCollide = true
	seat.CanTouch = false -- only the prompt puts somebody on it
	seat.Transparency = 1
	seat.Size = Vector3.new(2, 0.4, 2)
	-- The front of a seat is its -Z side.
	seat.CFrame = at * CFrame.new(0, 1.75, 0) * CFrame.Angles(0, math.pi, 0)
	seat.Parent = folder
	return seat
end

-- `at` is the floor below the desk; the player sits at -Z and looks to +Z.
function Workstation.build(parent: Instance, at: CFrame, color: Color3): Workstation
	local model = Instance.new("Model")
	model.Name = "Workstation"
	buildDesk(model, at, color)
	buildScreens(model, at, color)
	buildThings(model, at, color)
	local seat = buildChair(model, at * CFrame.new(0, 0, -2.7), color)
	model.Parent = parent

	local prompt = Kit.ownedPrompt(seat, "Hinsetzen", "Labor-Computer")
	prompt.MaxActivationDistance = 9
	return { prompt = prompt, seat = seat, exit = at * CFrame.new(0, 0, -5.6) }
end

return Workstation
