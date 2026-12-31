--!strict
-- Draws one thing out of many parts in its own coordinates: everything is given relative to a
-- frame, whose front looks along -Z. Only `solid` stands in the way of players.

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local Kit = require(script.Parent.Kit)

local DetailKit = {}

local NEON = Enum.Material.Neon
local ghost = DesertShapes.ghost

export type Pen = {
	root: Instance,
	frame: CFrame,
	solid: (size: Vector3, at: CFrame, tint: Color3, material: Enum.Material?) -> Part,
	block: (size: Vector3, at: CFrame, tint: Color3, material: Enum.Material?) -> Part,
	glow: (size: Vector3, at: CFrame, tint: Color3) -> Part,
	bar: (
		from: Vector3,
		to: Vector3,
		thick: number,
		tint: Color3,
		material: Enum.Material?
	) -> Part,
	-- Upright cylinder around the Y axis of `at`.
	drum: (
		radius: number,
		height: number,
		at: CFrame,
		tint: Color3,
		material: Enum.Material?
	) -> Part,
	-- Cylinder that shows its round face to the front.
	wheel: (
		radius: number,
		width: number,
		at: CFrame,
		tint: Color3,
		material: Enum.Material?
	) -> Part,
	ball: (size: Vector3, at: CFrame, tint: Color3, material: Enum.Material?) -> Part,
	-- Its high edge is at the back.
	wedge: (size: Vector3, at: CFrame, tint: Color3, material: Enum.Material?) -> BasePart,
	-- `at` is the middle of its square bottom.
	spike: (
		width: number,
		height: number,
		at: CFrame,
		tint: Color3,
		material: Enum.Material
	) -> (),
}

function DetailKit.pen(root: Instance, frame: CFrame): Pen
	return {
		root = root,
		frame = frame,
		solid = function(size, at, tint, material)
			return Kit.part(root, size, frame * at, tint, material)
		end,
		block = function(size, at, tint, material)
			return Kit.trim(root, size, frame * at, tint, material)
		end,
		glow = function(size, at, tint)
			return Kit.trim(root, size, frame * at, tint, NEON)
		end,
		bar = function(from, to, thick, tint, material)
			local p = Kit.beam(root, frame * from, frame * to, thick, tint, material)
			ghost(p)
			return p
		end,
		drum = function(radius, height, at, tint, material)
			local turned = frame * at * CFrame.Angles(0, 0, math.pi / 2)
			local p = Kit.tube(root, height, radius, turned, tint, material)
			ghost(p)
			return p
		end,
		wheel = function(radius, width, at, tint, material)
			local turned = frame * at * CFrame.Angles(0, math.pi / 2, 0)
			local p = Kit.tube(root, width, radius, turned, tint, material)
			ghost(p)
			return p
		end,
		ball = function(size, at, tint, material)
			local p = Kit.ellipsoid(root, size, frame * at, tint, material)
			ghost(p)
			return p
		end,
		wedge = function(size, at, tint, material)
			local p = Kit.wedge(root, size, frame * at, tint, material)
			ghost(p)
			return p
		end,
		spike = function(width, height, at, tint, material)
			for _, p in DesertShapes.pyramid(root, frame * at, width, height, tint, material) do
				ghost(p)
			end
		end,
	}
end

-- Upwards from a part that is not tilted. `seconds` is how long a puff lives.
function DetailKit.smoke(
	parent: Instance,
	from: Color3,
	to: Color3,
	size: number,
	rate: number,
	speed: number,
	seconds: number
)
	Kit.emitter(parent, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(seconds * 0.7, seconds),
		Speed = NumberRange.new(speed * 0.7, speed),
		SpreadAngle = Vector2.new(10, 10),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		LightInfluence = 0.6,
		Size = NumberSequence.new(size, size * 3),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(from, to),
	})
end

function DetailKit.sparkle(
	parent: Instance,
	from: Color3,
	to: Color3,
	size: number,
	rate: number,
	speed: number,
	fall: number, -- how fast it sinks, less than 0 to rise
	spread: number
)
	Kit.emitter(parent, {
		Name = "Sparkle",
		Texture = Kit.SPARKLE,
		Rate = rate,
		Lifetime = NumberRange.new(1.4, 3),
		Speed = NumberRange.new(speed * 0.4, speed),
		SpreadAngle = Vector2.new(spread, spread),
		Acceleration = Vector3.new(0, -fall, 0),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, 0),
		Color = ColorSequence.new(from, to),
	})
end

function DetailKit.flame(parent: Instance, from: Color3, to: Color3, size: number, rate: number)
	Kit.emitter(parent, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = rate,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(size * 1.2, size * 2),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, size * 0.1),
		Color = ColorSequence.new(from, to),
	})
end

return table.freeze(DetailKit)
