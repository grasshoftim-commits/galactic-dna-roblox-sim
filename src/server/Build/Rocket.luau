--!strict
-- The rocket: body, hatch and ladder are always the same, everything else belongs to the level and
-- comes from RocketSkins. Emitters named "Flame" stay off until a client shows the launch.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local RocketFire = require(ReplicatedStorage.Shared.RocketFire)
local RocketSkins = require(script.Parent.RocketSkins)

local Rocket = {}

local STEEL = Color3.fromRGB(135, 142, 160)
local METAL = Enum.Material.Metal

local RADIUS = RocketSkins.RADIUS
local BODY_BOTTOM = 5
local BODY_HEIGHT = 15
local PAD_OFFSET = BODY_BOTTOM + BODY_HEIGHT / 2 -- height of the pivot above the pad

-- Name of the look of a level, nil behind the last one.
function Rocket.nameOf(level: number): string?
	local skin = RocketSkins.LIST[level]
	return if skin then skin.name else nil
end

-- Builds the look that the attribute "Look" asks for.
local function dress(rocket: Model)
	local level = rocket:GetAttribute("Look") :: number
	if rocket:GetAttribute("Built") == level then
		return
	end
	rocket:SetAttribute("Built", level)
	local old = rocket:FindFirstChild("Look")
	if old then
		old:Destroy()
	end
	local skin = RocketSkins.LIST[level]
	local body = rocket.PrimaryPart :: BasePart
	body.Color = skin.hull
	body.Reflectance = skin.shine
	body.Material = skin.stuff or METAL

	local model = Instance.new("Model")
	model.Name = "Look"
	local base = rocket:GetPivot().Position - Vector3.new(0, PAD_OFFSET, 0)
	skin.build({
		model = model,
		frame = CFrame.lookAlong(base, rocket:GetAttribute("Facing") :: Vector3),
		color = rocket:GetAttribute("Tint") :: Color3,
		fire = RocketFire.of(level),
	})
	for _, piece in model:GetDescendants() do
		if piece:IsA("BasePart") then
			local solid = piece.Name == RocketSkins.SOLID
			piece.CanCollide = solid
			piece.CanTouch = false
			piece.CanQuery = solid
			piece.CastShadow = piece.Material ~= Enum.Material.Neon and piece.Size.Magnitude > 6
		end
	end
	model.Parent = rocket
end

-- Gives a rocket the look of a level. The rockets on the planets are not in the world most of the
-- time; they are built when they are needed.
function Rocket.setLevel(rocket: Model, level: number)
	rocket:SetAttribute("Look", math.clamp(level, 1, #RocketSkins.LIST))
	if rocket.Parent then
		dress(rocket)
	end
end

-- `base` is the centre of the launch pad. The hatch faces its -Z side.
function Rocket.build(base: CFrame, color: Color3, action: string): (Model, ProximityPrompt)
	local model = Instance.new("Model")
	model.Name = "Rocket"

	local middle = base.Position + Vector3.new(0, PAD_OFFSET, 0)
	local body = Kit.disc(model, RADIUS, BODY_HEIGHT, middle, STEEL, METAL)
	body.Name = "Body"

	local function trim(size: Vector3, x: number, y: number, out: number, tint: Color3): Part
		return Kit.trim(model, size, base * CFrame.new(x, y, -RADIUS - out), tint, METAL)
	end
	-- Hatch with frame, lines of light, handle and ladder.
	trim(Vector3.new(2.9, 4.2, 0.5), 0, 7.8, -0.05, STEEL)
	local hatch = trim(Vector3.new(2.3, 3.6, 0.5), 0, 7.8, 0.08, color)
	hatch.Name = "Hatch"
	for _, x in { -1.3, 1.3 } do
		Kit.neon(
			model,
			Vector3.new(0.16, 4.2, 0.2),
			base * CFrame.new(x, 7.8, -RADIUS - 0.25),
			color
		)
	end
	Kit.neon(model, Vector3.new(2.76, 0.16, 0.2), base * CFrame.new(0, 9.85, -RADIUS - 0.25), color)
	Kit.neon(
		model,
		Vector3.new(0.2, 0.9, 0.2),
		base * CFrame.new(0.75, 7.8, -RADIUS - 0.4),
		Kit.GOLD
	)
	for _, x in { -0.7, 0.7 } do
		trim(Vector3.new(0.15, 6, 0.15), x, 3.1, 0.3, STEEL)
	end
	for i = 0, 5 do
		trim(Vector3.new(1.4, 0.14, 0.2), 0, 0.7 + i, 0.3, STEEL)
	end

	model.PrimaryPart = body
	-- Clients need the ground below the rocket for the launch cloud.
	model:SetAttribute("PadOffset", PAD_OFFSET)
	model:SetAttribute("Facing", base.LookVector)
	model:SetAttribute("Tint", color)
	Rocket.setLevel(model, 1)
	model:GetPropertyChangedSignal("Parent"):Connect(function()
		if model.Parent then
			dress(model)
		end
	end)
	return model, Kit.ownedPrompt(hatch, action, "Rakete")
end

return Rocket
