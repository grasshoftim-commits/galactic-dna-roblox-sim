--!strict
-- Icons for buttons and menus: small 3D models like toys, so they need no uploads and stay sharp at
-- every size. They stand still, therefore the engine draws each of them only once.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local GunModel = require(Shared.GunModel)
local Guns = require(Shared.Guns)

export type Kind =
	"Dna"
	| "Monster"
	| "Rebirth"
	| "Speed"
	| "Coin"
	| "Index"
	| "Rocket"
	| "Gun"
	| "Ufo"
	| "Gift"
	| "Coins"
	| "Hoard"
	| "Clover"

local WHITE = Color3.new(1, 1, 1)
local INK = Color3.fromRGB(34, 22, 66)
local CYAN = Color3.fromRGB(60, 225, 255)
local PINK = Color3.fromRGB(255, 82, 190)
local GOLD = Color3.fromRGB(255, 205, 45)
local ORANGE = Color3.fromRGB(255, 130, 25)
local GREEN = Color3.fromRGB(90, 255, 130)
local VIOLET = Color3.fromRGB(150, 80, 255)

local BLOCK, BALL = Enum.PartType.Block, Enum.PartType.Ball
local TUBE = Enum.PartType.Cylinder
local NEON = Enum.Material.Neon

local FIELD_OF_VIEW = 24
local FILL = 0.86 -- share of the picture that the model may take

local UiIcons = {}

-- The viewer looks from +Z; angles are in degrees.
local function add(
	model: Model,
	shape: Enum.PartType,
	size: Vector3,
	at: Vector3,
	color: Color3,
	turn: Vector3?,
	material: Enum.Material?
)
	local part = Instance.new("Part")
	part.Anchored = true
	part.Shape = shape
	part.Size = size
	local angles = turn or Vector3.zero
	part.CFrame = CFrame.new(at)
		* CFrame.fromOrientation(math.rad(angles.X), math.rad(angles.Y), math.rad(angles.Z))
	part.Color = color
	part.Material = material or Enum.Material.SmoothPlastic
	part.Parent = model
end

local function dna(model: Model)
	for i = 0, 8 do
		local angle = i * 0.62
		local y = (i - 4) * 0.36
		local side = Vector3.new(math.cos(angle), 0, math.sin(angle)) * 0.8
		local up = Vector3.new(0, y, 0)
		add(
			model,
			BLOCK,
			Vector3.new(1.5, 0.13, 0.13),
			up,
			WHITE,
			Vector3.new(0, -math.deg(angle), 0)
		)
		add(model, BALL, Vector3.one * 0.52, up + side, CYAN)
		add(model, BALL, Vector3.one * 0.52, up - side, PINK)
	end
end

-- Head of a horned beast.
local function monster(model: Model)
	local dark = Color3.fromRGB(96, 40, 190)
	add(model, BLOCK, Vector3.new(2.2, 1.7, 1.7), Vector3.zero, VIOLET)
	add(model, BLOCK, Vector3.new(1.7, 0.4, 1.5), Vector3.new(0, 1, -0.05), dark)
	add(model, BLOCK, Vector3.new(1.5, 0.8, 0.8), Vector3.new(0, -0.3, 1.1), CYAN)
	add(model, BLOCK, Vector3.new(1.6, 0.3, 0.8), Vector3.new(0, -0.86, 1.02), dark)
	for _, side in { -1, 1 } do
		-- Horns in three pieces that bend inwards.
		add(model, BLOCK, Vector3.new(0.5, 0.6, 0.5), Vector3.new(side * 1.05, 1, 0), GOLD)
		add(model, BLOCK, Vector3.new(0.4, 0.6, 0.4), Vector3.new(side * 1.3, 1.45, 0), GOLD)
		add(model, BLOCK, Vector3.new(0.26, 0.5, 0.26), Vector3.new(side * 1.2, 1.9, 0), WHITE)
		add(model, BLOCK, Vector3.new(0.3, 0.9, 0.7), Vector3.new(side * 1.25, 0.1, -0.2), PINK)
		add(model, BLOCK, Vector3.new(0.66, 0.44, 0.1), Vector3.new(side * 0.58, 0.4, 0.86), INK)
		add(
			model,
			BLOCK,
			Vector3.new(0.4, 0.28, 0.1),
			Vector3.new(side * 0.52, 0.38, 0.93),
			GREEN,
			nil,
			NEON
		)
		-- Angry eyebrows, nostrils and fangs.
		add(
			model,
			BLOCK,
			Vector3.new(0.8, 0.2, 0.3),
			Vector3.new(side * 0.6, 0.68, 0.9),
			dark,
			Vector3.new(0, 0, side * 18)
		)
		add(model, BLOCK, Vector3.new(0.18, 0.18, 0.1), Vector3.new(side * 0.3, -0.1, 1.5), INK)
		add(model, BLOCK, Vector3.new(0.24, 0.42, 0.2), Vector3.new(side * 0.55, -0.78, 1.5), WHITE)
	end
end

-- Two arrows that chase each other around a gem.
local function rebirth(model: Model)
	for half = 0, 1 do
		local color = if half == 0 then PINK else CYAN
		for i = 0, 6 do
			local angle = half * math.pi + i * 0.36
			local at = Vector3.new(math.cos(angle), math.sin(angle), 0) * 1.4
			add(
				model,
				BLOCK,
				Vector3.new(0.5, 0.6, 0.5),
				at,
				color,
				Vector3.new(0, 0, math.deg(angle))
			)
		end
		local tip = half * math.pi + 7.4 * 0.36
		for _, side in { -1, 1 } do
			local at = Vector3.new(math.cos(tip), math.sin(tip), 0) * (1.4 + side * 0.24)
			add(
				model,
				BLOCK,
				Vector3.new(0.95, 0.4, 0.5),
				at,
				color,
				Vector3.new(0, 0, math.deg(tip) + side * -38)
			)
		end
	end
	add(model, BLOCK, Vector3.one * 0.95, Vector3.zero, GOLD, Vector3.new(35, 45, 0))
	add(
		model,
		BLOCK,
		Vector3.one * 0.55,
		Vector3.new(0, 0, 0.55),
		WHITE,
		Vector3.new(35, 45, 0),
		NEON
	)
end

local function speed(model: Model)
	local function bolt(z: number, grow: number, color: Color3, material: Enum.Material?)
		local thick = 0.5 + grow
		add(
			model,
			BLOCK,
			Vector3.new(0.75 + grow, 1.9 + grow, thick),
			Vector3.new(0.3, 0.75, z),
			color,
			Vector3.new(0, 0, -24),
			material
		)
		add(
			model,
			BLOCK,
			Vector3.new(1.9 + grow, 0.55 + grow, thick),
			Vector3.new(0, 0, z),
			color,
			Vector3.new(0, 0, 8),
			material
		)
		add(
			model,
			BLOCK,
			Vector3.new(0.6 + grow, 1.9 + grow, thick),
			Vector3.new(-0.3, -0.75, z),
			color,
			Vector3.new(0, 0, -24),
			material
		)
	end
	bolt(-0.25, 0.3, ORANGE)
	bolt(0.15, 0, Color3.fromRGB(255, 232, 60))
	for i = -1, 1 do
		local long = if i == 0 then 1.3 else 0.9
		add(
			model,
			BLOCK,
			Vector3.new(long, 0.22, 0.22),
			Vector3.new(-1.75, i * 0.6, -0.2),
			CYAN,
			nil,
			NEON
		)
	end
end

local function coin(model: Model)
	local dark = Color3.fromRGB(214, 122, 10)
	local facing = Vector3.new(0, 90, 0)
	add(model, TUBE, Vector3.new(0.5, 3, 3), Vector3.zero, dark, facing)
	add(model, TUBE, Vector3.new(0.6, 2.7, 2.7), Vector3.zero, GOLD, facing)
	add(
		model,
		TUBE,
		Vector3.new(0.66, 2.1, 2.1),
		Vector3.zero,
		Color3.fromRGB(255, 176, 22),
		facing
	)
	-- The dollar sign.
	for i = -1, 1 do
		add(model, BLOCK, Vector3.new(1, 0.26, 0.3), Vector3.new(0, i * 0.52, 0.36), WHITE)
	end
	add(model, BLOCK, Vector3.new(0.28, 0.6, 0.3), Vector3.new(-0.38, 0.26, 0.36), WHITE)
	add(model, BLOCK, Vector3.new(0.28, 0.6, 0.3), Vector3.new(0.38, -0.26, 0.36), WHITE)
	add(model, BLOCK, Vector3.new(0.24, 1.8, 0.28), Vector3.new(0, 0, 0.34), WHITE)
end

-- Stacks of coins side by side, as high as the numbers say; some lean against them.
local function heap(model: Model, stacks: { { x: number, z: number, count: number } })
	local dark = Color3.fromRGB(222, 130, 12)
	for index, stack in stacks do
		for level = 1, stack.count do
			-- No stack is perfectly straight.
			local shift = Vector3.new(
				math.sin(level * 2.3 + index),
				0,
				math.cos(level * 1.7 + index)
			) * 0.06
			local at = Vector3.new(stack.x, level * 0.34, stack.z) + shift
			local upright = Vector3.new(0, 0, 90)
			add(
				model,
				TUBE,
				Vector3.new(0.3, 1.5, 1.5),
				at,
				if level % 2 == 0 then GOLD else dark,
				upright
			)
			if level == stack.count then
				add(
					model,
					TUBE,
					Vector3.new(0.34, 1.1, 1.1),
					at,
					Color3.fromRGB(255, 236, 120),
					upright
				)
			end
		end
	end
end

-- Bundle of green notes with a white band.
local function notes(model: Model, at: Vector3, turn: number)
	local facing = Vector3.new(0, turn, 0)
	add(model, BLOCK, Vector3.new(2, 0.6, 1.1), at, Color3.fromRGB(70, 200, 95), facing)
	add(model, BLOCK, Vector3.new(0.5, 0.66, 1.16), at, WHITE, facing)
end

local function gem(model: Model, at: Vector3, size: number, color: Color3)
	add(model, BLOCK, Vector3.one * size, at, color, Vector3.new(45, 30, 45))
	add(
		model,
		BLOCK,
		Vector3.one * size * 0.62,
		at + Vector3.new(0, 0, size * 0.42),
		color:Lerp(WHITE, 0.55),
		Vector3.new(45, 30, 45)
	)
end

local function coins(model: Model)
	heap(model, {
		{ x = -1.1, z = 0, count = 5 },
		{ x = 0.6, z = -0.4, count = 8 },
		{ x = 0.1, z = 1.2, count = 3 },
	})
	notes(model, Vector3.new(1.9, 0.4, 1), 24)
end

local function hoard(model: Model)
	heap(model, {
		{ x = -2.3, z = 0.2, count = 5 },
		{ x = -0.9, z = -0.9, count = 10 },
		{ x = 0.7, z = -1, count = 13 },
		{ x = 2.2, z = -0.2, count = 7 },
		{ x = -0.8, z = 0.9, count = 4 },
		{ x = 1, z = 0.8, count = 5 },
	})
	notes(model, Vector3.new(-2.2, 0.4, 1.9), -18)
	notes(model, Vector3.new(-2.1, 1, 1.9), -6)
	notes(model, Vector3.new(2.6, 0.4, 1.8), 20)
	gem(model, Vector3.new(0.1, 0.6, 2.2), 0.95, Color3.fromRGB(70, 220, 255))
	gem(model, Vector3.new(1.3, 0.5, 2.4), 0.7, Color3.fromRGB(255, 70, 120))
	gem(model, Vector3.new(-0.9, 0.5, 2.5), 0.62, Color3.fromRGB(190, 90, 255))
end

-- Four-leaf clover in front of a golden star.
local function clover(model: Model)
	for ray = 0, 3 do
		add(
			model,
			BLOCK,
			Vector3.new(4.1, 1.05, 0.2),
			Vector3.new(0, 0, -0.9),
			GOLD,
			Vector3.new(0, 0, ray * 45)
		)
	end
	local leaf, bright = Color3.fromRGB(24, 170, 70), Color3.fromRGB(70, 225, 105)
	for index = 0, 3 do
		-- Every leaf is a heart: two round halves and a tip that points to the middle.
		local turn = index * 90
		local out = Vector3.new(math.cos(math.rad(turn)), math.sin(math.rad(turn)), 0)
		local across = Vector3.new(-out.Y, out.X, 0)
		add(
			model,
			BLOCK,
			Vector3.new(0.98, 0.98, 0.5),
			out * 0.78,
			leaf,
			Vector3.new(0, 0, turn + 45)
		)
		for _, side in { -1, 1 } do
			local at = out * 1.13 + across * side * 0.35
			add(model, TUBE, Vector3.new(0.5, 0.98, 0.98), at, leaf, Vector3.new(0, 90, 0))
			add(
				model,
				TUBE,
				Vector3.new(0.1, 0.56, 0.56),
				at + Vector3.new(0, 0, 0.26),
				bright,
				Vector3.new(0, 90, 0)
			)
		end
	end
	add(model, BALL, Vector3.one * 0.5, Vector3.new(0, 0, 0.25), bright)
	add(
		model,
		BLOCK,
		Vector3.new(0.28, 1.5, 0.28),
		Vector3.new(0.5, -1.6, -0.3),
		leaf,
		Vector3.new(0, 0, 24)
	)
end

-- Thick book with a paw on its cover.
local function index(model: Model)
	add(model, BLOCK, Vector3.new(2.3, 2.9, 0.2), Vector3.new(0, 0, 0.45), PINK)
	add(model, BLOCK, Vector3.new(2.3, 2.9, 0.2), Vector3.new(0, 0, -0.45), PINK)
	add(model, BLOCK, Vector3.new(0.24, 2.9, 1.1), Vector3.new(-1.15, 0, 0), VIOLET)
	add(model, BLOCK, Vector3.new(2.1, 2.7, 0.7), Vector3.new(-0.05, 0, 0), WHITE)
	for _, x in { -0.9, 0.98 } do
		for _, y in { -1.28, 1.28 } do
			add(model, BLOCK, Vector3.new(0.45, 0.45, 0.26), Vector3.new(x, y, 0.46), GOLD)
		end
	end
	local facing = Vector3.new(0, 90, 0)
	add(model, TUBE, Vector3.new(0.2, 1.05, 1.05), Vector3.new(0.05, -0.25, 0.56), CYAN, facing)
	for i, x in { -0.62, -0.22, 0.32, 0.72 } do
		local y = if i == 1 or i == 4 then 0.4 else 0.74
		add(model, TUBE, Vector3.new(0.2, 0.42, 0.42), Vector3.new(x, y, 0.56), CYAN, facing)
	end
	add(model, BLOCK, Vector3.new(0.34, 1, 0.12), Vector3.new(0.6, -1.7, 0.1), GOLD)
end

local function rocket(model: Model)
	local lean = CFrame.Angles(0, 0, math.rad(-32))
	local function piece(
		shape: Enum.PartType,
		size: Vector3,
		at: Vector3,
		color: Color3,
		turn: number,
		material: Enum.Material?
	)
		add(model, shape, size, lean * at, color, Vector3.new(0, 0, turn - 32), material)
	end
	piece(TUBE, Vector3.new(2, 1.2, 1.2), Vector3.zero, WHITE, 90)
	piece(BALL, Vector3.one * 1.2, Vector3.new(0, 1, 0), PINK, 0)
	piece(BALL, Vector3.one * 0.7, Vector3.new(0, 1.45, 0), PINK, 0)
	piece(TUBE, Vector3.new(0.3, 1.26, 1.26), Vector3.new(0, -0.7, 0), CYAN, 90)
	piece(BALL, Vector3.one * 0.7, Vector3.new(0, 0.3, 0.4), INK, 0)
	piece(BALL, Vector3.one * 0.5, Vector3.new(0, 0.3, 0.55), CYAN, 0, NEON)
	for _, side in { -1, 1 } do
		piece(BLOCK, Vector3.new(0.45, 1, 0.3), Vector3.new(side * 0.75, -0.8, 0), PINK, side * 24)
	end
	piece(BALL, Vector3.one * 0.95, Vector3.new(0, -1.3, 0), ORANGE, 0, NEON)
	piece(BALL, Vector3.one * 0.6, Vector3.new(0, -1.8, 0), GOLD, 0, NEON)
end

local function gun(model: Model)
	local source = GunModel.build(Guns.LIST[#Guns.LIST])
	GunModel.anchor(source)
	source:PivotTo(CFrame.Angles(0, math.rad(-90), 0) * CFrame.Angles(math.rad(14), 0, 0))
	source.Parent = model
end

local function ufo(model: Model)
	local flat = Vector3.new(0, 0, 90)
	local hull = Color3.fromRGB(190, 200, 232)
	add(model, BALL, Vector3.one * 1.7, Vector3.new(0, 0.45, 0), Color3.fromRGB(150, 255, 190))
	add(model, TUBE, Vector3.new(0.4, 3.2, 3.2), Vector3.zero, hull, flat)
	add(model, TUBE, Vector3.new(0.3, 2.4, 2.4), Vector3.new(0, 0.3, 0), VIOLET, flat)
	add(model, TUBE, Vector3.new(0.4, 2.2, 2.2), Vector3.new(0, -0.35, 0), VIOLET, flat)
	add(model, TUBE, Vector3.new(0.3, 1.2, 1.2), Vector3.new(0, -0.65, 0), GREEN, flat, NEON)
	for i = 0, 7 do
		local angle = i / 8 * math.pi * 2
		local at = Vector3.new(math.cos(angle) * 1.55, 0.02, math.sin(angle) * 1.55)
		add(model, BALL, Vector3.one * 0.36, at, if i % 2 == 0 then GOLD else PINK, nil, NEON)
	end
end

local function gift(model: Model)
	local red, dark = Color3.fromRGB(255, 62, 92), Color3.fromRGB(205, 30, 66)
	add(model, BLOCK, Vector3.new(2.3, 1.7, 2.3), Vector3.new(0, -0.5, 0), red)
	add(model, BLOCK, Vector3.new(2.6, 0.55, 2.6), Vector3.new(0, 0.55, 0), dark)
	add(model, BLOCK, Vector3.new(0.55, 1.72, 2.36), Vector3.new(0, -0.5, 0), GOLD)
	add(model, BLOCK, Vector3.new(2.36, 1.72, 0.55), Vector3.new(0, -0.5, 0), GOLD)
	add(model, BLOCK, Vector3.new(0.6, 0.6, 2.68), Vector3.new(0, 0.56, 0), GOLD)
	add(model, BLOCK, Vector3.new(2.68, 0.6, 0.6), Vector3.new(0, 0.56, 0), GOLD)
	for _, side in { -1, 1 } do
		local turn = Vector3.new(0, 0, side * -32)
		add(model, BLOCK, Vector3.new(1, 0.62, 0.5), Vector3.new(side * 0.6, 1.25, 0), GOLD, turn)
		add(
			model,
			BLOCK,
			Vector3.new(0.5, 0.26, 0.54),
			Vector3.new(side * 0.62, 1.26, 0),
			ORANGE,
			turn
		)
	end
	add(model, BLOCK, Vector3.new(0.5, 0.5, 0.6), Vector3.new(0, 1.05, 0), GOLD)
end

-- What it looks like and from where: to the right of the front, above it.
local DRAW: { [Kind]: { draw: (Model) -> (), from: Vector3 } } = {
	Dna = { draw = dna, from = Vector3.new(0.15, 0.2, 1) },
	Monster = { draw = monster, from = Vector3.new(0.5, 0.22, 1) },
	Rebirth = { draw = rebirth, from = Vector3.new(0.2, 0.15, 1) },
	Speed = { draw = speed, from = Vector3.new(0.35, 0.12, 1) },
	Coin = { draw = coin, from = Vector3.new(0.42, 0.16, 1) },
	Index = { draw = index, from = Vector3.new(-0.42, 0.2, 1) },
	Rocket = { draw = rocket, from = Vector3.new(0.1, 0.1, 1) },
	Gun = { draw = gun, from = Vector3.new(0.15, 0.12, 1) },
	Ufo = { draw = ufo, from = Vector3.new(0.1, 0.38, 1) },
	Gift = { draw = gift, from = Vector3.new(0.5, 0.32, 1) },
	Coins = { draw = coins, from = Vector3.new(0.25, 0.42, 1) },
	Hoard = { draw = hoard, from = Vector3.new(0.2, 0.42, 1) },
	Clover = { draw = clover, from = Vector3.new(0.22, 0.1, 1) },
}

-- Moves the camera back until all corners of all parts are in the picture.
local function frame(camera: Camera, model: Model, from: Vector3)
	local box, size = model:GetBoundingBox()
	local middle = box.Position
	local view = CFrame.lookAt(middle + from.Unit * size.Magnitude * 4, middle)
	local low, high = Vector2.one * math.huge, Vector2.one * -math.huge
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			local round = part:IsA("Part") and part.Shape == BALL
			for corner = 0, 7 do
				local sign = Vector3.new(
					if corner % 2 == 0 then -0.5 else 0.5,
					if corner // 2 % 2 == 0 then -0.5 else 0.5,
					if corner // 4 == 0 then -0.5 else 0.5
				) * (if round then 0.6 else 1)
				local at = view:PointToObjectSpace(part.CFrame * (part.Size * sign))
				local flat = Vector2.new(at.X, at.Y)
				low, high = low:Min(flat), high:Max(flat)
			end
		end
	end
	local centre = (low + high) / 2
	local half = math.max(high.X - low.X, high.Y - low.Y) / 2 / FILL
	local target = middle + view.RightVector * centre.X + view.UpVector * centre.Y
	local distance = half / math.tan(math.rad(FIELD_OF_VIEW / 2)) + size.Magnitude * 0.25
	camera.CFrame = CFrame.lookAt(target + from.Unit * distance, target)
end

-- A square that fits into its parent.
function UiIcons.build(kind: Kind, parent: Instance): ViewportFrame
	local icon = Instance.new("ViewportFrame")
	icon.Name = "Icon"
	icon.Ambient = Color3.fromRGB(168, 160, 190)
	icon.AnchorPoint = Vector2.new(0.5, 0.5)
	icon.BackgroundTransparency = 1
	icon.LightColor = Color3.fromRGB(255, 250, 240)
	icon.LightDirection = Vector3.new(-0.5, -1, -0.9)
	icon.Position = UDim2.fromScale(0.5, 0.5)
	icon.Size = UDim2.fromScale(1, 1)
	Instance.new("UIAspectRatioConstraint").Parent = icon
	local model = Instance.new("Model")
	DRAW[kind].draw(model)
	model.Parent = icon
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	frame(camera, model, DRAW[kind].from)
	camera.Parent = icon
	icon.CurrentCamera = camera
	icon.Parent = parent
	return icon
end

return UiIcons
