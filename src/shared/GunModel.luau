--!strict
-- Builds a gun from its definition: for the player's hand, the trader's stands and the shop menu.
-- The barrel points to -Z. Everything is welded to the part named "Handle".

local Types = require(script.Parent.Types)

local GunModel = {}

local DARK = Color3.fromRGB(32, 34, 44)
local STEEL = Color3.fromRGB(150, 158, 175)
local ALONG_Z = CFrame.Angles(0, math.rad(90), 0) -- turns a cylinder's X axis along the barrel

function GunModel.build(def: Types.GunDef): Model
	local model = Instance.new("Model")
	model.Name = def.id

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.34, 0.95, 0.42)
	handle.Color = DARK
	handle.CanCollide = false
	handle.Massless = true
	handle.CastShadow = false
	handle.Parent = model
	model.PrimaryPart = handle

	local function add(
		shape: Enum.PartType,
		size: Vector3,
		at: CFrame,
		color: Color3,
		material: Enum.Material
	)
		local part = Instance.new("Part")
		part.Shape = shape
		part.Size = size
		part.Color = color
		part.Material = material
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		part.CastShadow = false
		part.CFrame = at
		part.Parent = model
		local weld = Instance.new("Weld")
		weld.Part0 = handle
		weld.Part1 = part
		weld.C0 = at
		weld.Parent = part
	end
	local BLOCK, CYLINDER, BALL = Enum.PartType.Block, Enum.PartType.Cylinder, Enum.PartType.Ball
	local METAL, NEON = Enum.Material.Metal, Enum.Material.Neon

	-- Receiver, top rail, sight, stock and trigger guard.
	add(BLOCK, Vector3.new(0.5, 0.62, 1.5), CFrame.new(0, 0.68, -0.2), def.body, METAL)
	add(BLOCK, Vector3.new(0.26, 0.14, 1.7), CFrame.new(0, 1.05, -0.3), DARK, METAL)
	add(BLOCK, Vector3.new(0.12, 0.26, 0.3), CFrame.new(0, 1.22, 0.2), STEEL, METAL)
	add(BLOCK, Vector3.new(0.36, 0.42, 0.7), CFrame.new(0, 0.6, 0.85), DARK, METAL)
	add(BLOCK, Vector3.new(0.12, 0.1, 0.6), CFrame.new(0, 0, -0.45), STEEL, METAL)

	-- Energy cell on both sides.
	add(BALL, Vector3.one * 0.5, CFrame.new(0.2, 0.7, 0.15), def.glow, NEON)
	add(BALL, Vector3.one * 0.5, CFrame.new(-0.2, 0.7, 0.15), def.glow, NEON)

	local front = -0.95
	local middle = front - def.length / 2
	local tip = front - def.length
	local spread = if def.barrels > 1 then 0.17 else 0
	for index = 1, def.barrels do
		local angle = index / def.barrels * math.pi * 2
		local offset = Vector3.new(math.cos(angle) * spread, 0.7 + math.sin(angle) * spread, middle)
		local width = if def.barrels > 1 then 0.24 else 0.34
		add(
			CYLINDER,
			Vector3.new(def.length, width, width),
			CFrame.new(offset) * ALONG_Z,
			STEEL,
			METAL
		)
	end
	for index = 1, def.coils do
		local z = front - def.length * (index - 0.4) / def.coils * 0.85
		add(
			CYLINDER,
			Vector3.new(0.12, 0.72, 0.72),
			CFrame.new(0, 0.7, z) * ALONG_Z,
			def.glow,
			NEON
		)
	end
	add(CYLINDER, Vector3.new(0.3, 0.66, 0.66), CFrame.new(0, 0.7, tip) * ALONG_Z, DARK, METAL)
	add(
		CYLINDER,
		Vector3.new(0.06, 0.42, 0.42),
		CFrame.new(0, 0.7, tip - 0.17) * ALONG_Z,
		def.glow,
		NEON
	)
	return model
end

-- For stands and viewports, where nothing may fall down.
function GunModel.anchor(model: Model)
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
		end
	end
end

return GunModel
