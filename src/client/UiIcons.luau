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
	| "Backpack"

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
local FILL = 0.94 -- share of the picture that the model may take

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

-- A block with round edges and corners.
local function softBlock(model: Model, size: Vector3, at: Vector3, round: number, color: Color3)
	local thick = round * 2
	local core = size - Vector3.one * thick
	add(model, BLOCK, Vector3.new(size.X, core.Y, core.Z), at, color)
	add(model, BLOCK, Vector3.new(core.X, size.Y, core.Z), at, color)
	add(model, BLOCK, Vector3.new(core.X, core.Y, size.Z), at, color)
	for _, a in { -0.5, 0.5 } do
		for _, b in { -0.5, 0.5 } do
			-- Cylinders lie along their X axis.
			local alongX = at + Vector3.new(0, a * core.Y, b * core.Z)
			local alongY = at + Vector3.new(a * core.X, 0, b * core.Z)
			local alongZ = at + Vector3.new(a * core.X, b * core.Y, 0)
			add(model, TUBE, Vector3.new(core.X, thick, thick), alongX, color)
			add(
				model,
				TUBE,
				Vector3.new(core.Y, thick, thick),
				alongY,
				color,
				Vector3.new(0, 0, 90)
			)
			add(
				model,
				TUBE,
				Vector3.new(core.Z, thick, thick),
				alongZ,
				color,
				Vector3.new(0, 90, 0)
			)
			for _, c in { -0.5, 0.5 } do
				add(model, BALL, Vector3.one * thick, at + core * Vector3.new(a, b, c), color)
			end
		end
	end
end

-- Leather bag with a flap and a golden buckle.
local function backpack(model: Model)
	local leather, light = Color3.fromRGB(142, 58, 20), Color3.fromRGB(188, 82, 30)
	local dark = Color3.fromRGB(78, 30, 14)
	softBlock(model, Vector3.new(2.5, 2.7, 1.3), Vector3.new(0, -0.2, 0), 0.42, leather)
	for _, side in { -1, 1 } do
		softBlock(model, Vector3.new(0.6, 1.2, 0.95), Vector3.new(side * 1.3, -0.8, 0), 0.24, light)
		-- Handle on top.
		add(model, BLOCK, Vector3.new(0.2, 0.5, 0.24), Vector3.new(side * 0.42, 1.36, -0.1), dark)
	end
	softBlock(model, Vector3.new(1.04, 0.24, 0.26), Vector3.new(0, 1.62, -0.1), 0.11, dark)
	-- Pocket and flap; the flap gets narrower towards the buckle.
	softBlock(model, Vector3.new(1.8, 1.1, 0.5), Vector3.new(0, -0.92, 0.6), 0.22, light)
	softBlock(model, Vector3.new(2.66, 1.2, 1.5), Vector3.new(0, 0.68, 0.03), 0.42, light)
	softBlock(model, Vector3.new(1.9, 0.9, 0.36), Vector3.new(0, 0.1, 0.66), 0.17, light)
	-- Strap with the buckle.
	add(model, BLOCK, Vector3.new(0.34, 0.7, 0.08), Vector3.new(0, -0.32, 0.9), dark)
	for _, side in { -1, 1 } do
		add(model, BLOCK, Vector3.new(0.17, 0.72, 0.16), Vector3.new(side * 0.28, -0.1, 0.95), GOLD)
		add(
			model,
			BLOCK,
			Vector3.new(0.72, 0.17, 0.16),
			Vector3.new(0, side * 0.28 - 0.1, 0.95),
			GOLD
		)
	end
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
	Backpack = { draw = backpack, from = Vector3.new(0.12, 0.14, 1) },
	Ufo = { draw = ufo, from = Vector3.new(0.1, 0.38, 1) },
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
