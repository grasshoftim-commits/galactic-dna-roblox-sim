--!strict
-- Builds a gun from its definition: for the player's hand, the trader's stands and the shop menu.
-- The barrel points to -Z. Everything is welded to the part named "Handle"; GunSkins has the looks.

local GunSkins = require(script.Parent.GunSkins)
local Types = require(script.Parent.Types)

local GunModel = {}

local GRIP = Color3.fromRGB(32, 34, 44)
local ALONG_Z = CFrame.Angles(0, math.rad(90), 0) -- turns a cylinder's X axis along the barrel
local AXIS = 0.7 -- height of the barrel above the grip
local FRONT = 0.95 -- distance from the grip to where `length` starts

-- Neon is drawn brighter than its colour; darker, purer colours do not turn white.
local function neonColor(color: Color3): Color3
	local function channel(value: number): number
		return value ^ 1.6 * 0.78
	end
	return Color3.new(channel(color.R), channel(color.G), channel(color.B))
end

function GunModel.build(def: Types.GunDef): Model
	local model = Instance.new("Model")
	model.Name = def.id

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.34, 0.95, 0.42)
	handle.Color = GRIP
	handle.Material = Enum.Material.SmoothPlastic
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
		material: Enum.Material?
	): Part
		local part = Instance.new("Part")
		part.Shape = shape
		part.Size = size
		part.Material = material or Enum.Material.SmoothPlastic
		part.Color = if material == Enum.Material.Neon then neonColor(color) else color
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
		return part
	end

	local skin = GunSkins.BUILD[def.id]
	assert(skin, `No look for gun {def.id}`)
	skin({
		glow = def.glow,
		body = def.body,
		tip = -FRONT - def.length,
		block = function(size, at, color, material)
			return add(Enum.PartType.Block, size, at, color, material)
		end,
		wedge = function(size, at, color, material)
			return add(Enum.PartType.Wedge, size, at, color, material)
		end,
		ball = function(size, at, color, material)
			return add(Enum.PartType.Ball, Vector3.one * size, at, color, material)
		end,
		disc = function(width, thick, at, color, material)
			return add(
				Enum.PartType.Cylinder,
				Vector3.new(thick, width, width),
				at,
				color,
				material
			)
		end,
		tube = function(from, to, width, color, material, x, y)
			local at = CFrame.new(x or 0, AXIS + (y or 0), (from + to) / 2) * ALONG_Z
			local size = Vector3.new(math.abs(to - from), width, width)
			return add(Enum.PartType.Cylinder, size, at, color, material)
		end,
		bar = function(from, to, width, color, material)
			local size = Vector3.new(width, width, (to - from).Magnitude + width * 0.4)
			local at = CFrame.lookAt((from + to) / 2, to)
			return add(Enum.PartType.Block, size, at, color, material)
		end,
	})
	return model
end

-- Tip of the barrel, seen from the handle.
function GunModel.muzzle(def: Types.GunDef): Vector3
	return Vector3.new(0, AXIS, -FRONT - def.length)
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
