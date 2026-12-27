--!strict
-- Tesla coil: stepped base, copper winding, toroid and a glowing tip. Stands on the electric planet
-- and on the ridge around the lobby; clients draw the arcs.

local Kit = require(script.Parent.Kit)

local TeslaCoil = {}

local IRON = Color3.fromRGB(70, 78, 104)
local COPPER = Color3.fromRGB(214, 122, 62)
local ARC = Color3.fromRGB(90, 210, 255)
local PORCELAIN = Color3.fromRGB(226, 230, 240)
local STEEL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate
local NEON = Enum.Material.Neon

local disc = Kit.disc

local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

function TeslaCoil.sparks(parent: Instance, rate: number, size: number, speed: number)
	Kit.emitter(parent, {
		Name = "Sparks",
		Texture = Kit.SPARKLE,
		Rate = rate,
		Lifetime = NumberRange.new(0.4, 1),
		Speed = NumberRange.new(speed * 0.4, speed),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = Vector3.new(0, -8, 0),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, 0),
		Color = ColorSequence.new(Color3.fromRGB(225, 245, 255), ARC),
	})
end

-- Flat ring of balls on top of the coil.
local function toroid(parent: Instance, centre: Vector3, radius: number, thick: number)
	local count = 14
	for i = 1, count do
		local at = CFrame.new(centre)
			* CFrame.Angles(0, i / count * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
		local size = Vector3.new(2 * math.pi * radius / count * 1.35, thick, thick)
		local bead = Kit.ellipsoid(parent, size, at, PORCELAIN, STEEL)
		bead.Reflectance = 0.25
		bead.CastShadow = false
	end
	disc(parent, radius * 0.9, thick * 0.35, centre, IRON, STEEL)
end

function TeslaCoil.build(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	glow: Color3
)
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	disc(root, radius, 1.6, up(0.8), IRON, PLATE)
	ghost(disc(root, radius + 0.06, 0.3, up(1.2), glow, NEON))
	disc(root, radius * 0.72, 1.6, up(2.4), Kit.DARK, STEEL)
	-- Short copper coil around the foot of the long one.
	for i = 0, 3 do
		disc(root, radius * 0.64, 0.4, up(4 + i * 0.9), COPPER, STEEL)
	end
	local column = height - 6
	disc(root, radius * 0.26, column, up(3 + column / 2), Kit.DARK, STEEL)
	local turns = math.floor(column / 2.2)
	for i = 1, turns do
		local lit = i % 4 == 0
		local at = up(3.4 + i * (column - 1) / turns)
		local color, material = if lit then glow else COPPER, if lit then NEON else STEEL
		ghost(disc(root, radius * 0.31, 1.1, at, color, material))
	end
	toroid(root, up(height - 2), radius * 0.62, radius * 0.34)
	local tip = Kit.ellipsoid(root, Vector3.one * radius * 0.42, CFrame.new(up(height)), glow, NEON)
	TeslaCoil.sparks(tip, 6, 0.8, 9)
	Kit.light(tip, glow, 46, 1.8)
	for i = 0, 3 do
		-- Porcelain insulators around the foot.
		local side = CFrame.new(foot) * CFrame.Angles(0, math.rad(45 + i * 90), 0)
		local stand = side * Vector3.new(0, 0, -radius * 0.86)
		for ring = 0, 2 do
			local at = stand + Vector3.new(0, 2 + ring * 0.7, 0)
			disc(root, 0.7 - ring * 0.1, 0.5, at, PORCELAIN)
		end
	end
end

return TeslaCoil
