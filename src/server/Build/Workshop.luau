--!strict
-- Building helpers for everything that looks different on every level: treadmills and fusion
-- machines.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

local Workshop = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL
local WHITE = Color3.new(1, 1, 1)
local SPIN_RANGE = 90

-- Building helpers bound to one model; all positions are local to it.
function Workshop.new(skin: Model, at: CFrame, color: Color3, title: string)
	local shop = { color = color }

	local anchor = Kit.part(skin, Vector3.one * 0.2, at * CFrame.new(0, 3, 0), color)
	anchor.Name = "Anchor"
	anchor.Transparency = 1

	function shop.block(size: Vector3, frame: CFrame, tint: Color3)
		Kit.part(skin, size, at * frame, tint, STEEL)
	end
	function shop.glow(size: Vector3, frame: CFrame, tint: Color3?)
		Kit.neon(skin, size, at * frame, tint or color)
	end
	function shop.disc(
		radius: number,
		height: number,
		x: number,
		y: number,
		z: number,
		tint: Color3,
		material: Enum.Material?
	): Part
		return Kit.disc(skin, radius, height, at * Vector3.new(x, y, z), tint, material or STEEL)
	end
	-- Cylinder whose flat sides look along Z.
	function shop.wheel(
		radius: number,
		depth: number,
		frame: CFrame,
		tint: Color3,
		material: Enum.Material?
	)
		local size = Vector3.new(depth, radius * 2, radius * 2)
		local place = at * frame * CFrame.Angles(0, math.rad(90), 0)
		local wheel = Kit.part(skin, size, place, tint, material or STEEL)
		wheel.Shape = Enum.PartType.Cylinder
	end
	function shop.bar(
		from: Vector3,
		to: Vector3,
		thickness: number,
		tint: Color3,
		glowing: boolean?
	)
		Kit.beam(skin, at * from, at * to, thickness, tint, if glowing then NEON else STEEL)
	end
	function shop.ball(size: number, x: number, y: number, z: number, tint: Color3?): Part
		local ball = Kit.neon(skin, Vector3.one * size, at * CFrame.new(x, y, z), tint or color)
		ball.Shape = Enum.PartType.Ball
		return ball
	end

	-- Posts, handrails and the screen; `bulk` makes everything heavier.
	function shop.frame(metal: Color3, bulk: number)
		for _, side in { -1, 1 } do
			local x = side * (2.6 + bulk * 0.2)
			local thick = 0.4 + bulk * 0.5
			shop.block(Vector3.new(thick, 4.4, thick), CFrame.new(x, 3.1, -4.8), metal)
			shop.block(Vector3.new(thick, 0.4 + bulk * 0.2, 5), CFrame.new(x, 4.2, -2.5), metal)
			shop.glow(Vector3.new(0.12, 0.12, 4.6), CFrame.new(x, 4.5 + bulk * 0.1, -2.5))
		end
		local console = CFrame.new(0, 5.2, -5) * CFrame.Angles(math.rad(-20), 0, 0)
		local size = Vector3.new(5.4 + bulk, 2, 0.4 + bulk * 0.4)
		local screen = Kit.part(skin, size, at * console, DARK, STEEL)
		Kit.text(screen, title, color:Lerp(WHITE, 0.35), true)
		for _, y in { -1.05, 1.05 } do
			shop.glow(Vector3.new(size.X + 0.2, 0.14, size.Z + 0.1), console * CFrame.new(0, y, 0))
		end
	end

	-- Heavy skirt around the belt with light strips; `width` is its half width.
	function shop.armour(metal: Color3, width: number, height: number, plates: number)
		for _, side in { -1, 1 } do
			local x = side * (3 + (width - 3) / 2)
			shop.block(Vector3.new(width - 3, height, 11.4), CFrame.new(x, height / 2, 0), metal)
			shop.glow(
				Vector3.new(0.12, 0.25, 11),
				CFrame.new(side * (width + 0.02), height * 0.6, 0)
			)
			for i = 1, plates do
				local z = -5.4 + (i - 0.5) * 10.8 / plates
				local plate = CFrame.new(side * width, height * 0.75, z)
					* CFrame.Angles(0, 0, math.rad(side * -25))
				shop.block(Vector3.new(0.5, height * 1.1, 8 / plates), plate, metal)
			end
		end
	end

	-- Glass tube with glowing content.
	function shop.tube(
		radius: number,
		height: number,
		x: number,
		y: number,
		z: number,
		cap: Color3,
		tint: Color3?
	)
		local filling = tint or color
		shop.disc(radius, height, x, y + height / 2, z, filling, GLASS).Transparency = 0.6
		shop.disc(radius * 0.5, height, x, y + height / 2, z, filling, NEON)
		for _, end_ in { y, y + height } do
			shop.disc(radius * 1.25, 0.5, x, end_, z, cap)
		end
	end

	-- Tesla coil: glowing windings on a pole with a ball on top. Returns the ball's place.
	function shop.coil(radius: number, height: number, x: number, z: number, cap: Color3): Vector3
		shop.disc(radius * 1.3, 1, x, 0.5, z, cap)
		shop.disc(radius * 0.6, height, x, height / 2, z, METAL)
		local windings = math.floor(height / 0.9)
		for i = 1, windings do
			shop.disc(radius, 0.4, x, 0.8 + i * (height - 1) / windings, z, color, NEON)
		end
		shop.ball(radius * 1.7, x, height + radius * 0.7, z)
		return Vector3.new(x, height + radius * 0.7, z)
	end

	-- Ring around `frame`'s Y axis; hoops and turbines tilt the frame.
	local function ring(
		parent: Instance,
		frame: CFrame,
		radius: number,
		pieces: number,
		thickness: number,
		tint: Color3,
		material: Enum.Material
	)
		local width = 2 * math.pi * (radius + thickness / 2) / pieces + 0.05
		for i = 1, pieces do
			local place = frame
				* CFrame.Angles(0, i / pieces * math.pi * 2, 0)
				* CFrame.new(0, 0, -radius)
			if (at:ToObjectSpace(place)).Y > 0 then
				local size = Vector3.new(width, thickness, thickness)
				Kit.part(parent, size, place, tint, material).CastShadow = false
			end
		end
	end
	-- For the filling of a spinner, or for the model itself; `frame` is in world space then.
	shop.ring = ring
	shop.skin = skin
	shop.at = at

	function shop.hoop(z: number, y: number, radius: number, thickness: number, metal: Color3)
		local frame = at * CFrame.new(0, y, z) * CFrame.Angles(math.rad(90), 0, 0)
		ring(skin, frame, radius, 20, thickness, metal, STEEL)
		ring(
			skin,
			frame * CFrame.new(0, thickness * 0.4, 0),
			radius,
			20,
			thickness * 0.5,
			color,
			NEON
		)
	end

	-- Reactor core in a round housing above the screen.
	function shop.core(size: number, y: number, z: number, housing: Color3, tint: Color3)
		local ball = shop.ball(size, 0, y, z, tint)
		Kit.light(ball, tint, 10 + size * 5, 0.4 + size * 0.15)
		local frame = at * CFrame.new(0, y, z) * CFrame.Angles(math.rad(90), 0, 0)
		ring(skin, frame, size * 0.72, 12, size * 0.28, housing, STEEL)
		ring(skin, frame, size * 0.95, 14, size * 0.12, color, NEON)
		for _, side in { -1, 1 } do
			shop.bar(
				Vector3.new(side * 2.6, 5, -4.9),
				Vector3.new(side * size * 0.6, y - size * 0.3, z),
				0.5 + size * 0.1,
				housing
			)
		end
	end

	-- Something that clients turn around the Y axis of `frame`.
	function shop.spinner(frame: CFrame, speed: number, fill: (Model, CFrame) -> ())
		local holder = Kit.taggedModel(skin, "Spinner", Contract.TAG_SPINNER)
		holder:SetAttribute("Range", SPIN_RANGE)
		holder:SetAttribute("Speed", speed)
		local model = Instance.new("Model")
		model.WorldPivot = at * frame
		fill(model, at * frame)
		model.Parent = holder
	end
	function shop.spinningRing(
		frame: CFrame,
		radius: number,
		thickness: number,
		speed: number,
		tint: Color3,
		orbs: number
	)
		shop.spinner(frame, speed, function(model, place)
			ring(model, place, radius, 20, thickness, tint, STEEL)
			ring(model, place * CFrame.new(0, thickness * 0.5, 0), radius, 20, 0.15, tint, NEON)
			for i = 1, orbs do
				local spot = place
					* CFrame.Angles(0, i / orbs * math.pi * 2, 0)
					* CFrame.new(0, 0, -radius - 0.9)
				local orb = Kit.neon(model, Vector3.one * 0.9, spot, color)
				orb.Shape = Enum.PartType.Ball
			end
		end)
	end

	-- Lightning; clients make every beam named "Arc" jump around.
	function shop.arc(from: Vector3, to: Vector3, tint: Color3?)
		local function attach(place: Vector3): Attachment
			local attachment = Instance.new("Attachment")
			attachment.Parent = anchor
			attachment.WorldCFrame = CFrame.new(at * place) * CFrame.Angles(0, 0, math.rad(90))
			return attachment
		end
		local beam = Instance.new("Beam")
		beam.Name = "Arc"
		beam.Attachment0, beam.Attachment1 = attach(from), attach(to)
		beam.Width0, beam.Width1 = 0.3, 0.3
		beam.FaceCamera = true
		beam.Segments = 12
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Color = ColorSequence.new((tint or color):Lerp(WHITE, 0.45))
		beam.Transparency = NumberSequence.new(0.05)
		beam.Parent = anchor
	end

	function shop.particles(
		x: number,
		y: number,
		z: number,
		texture: string,
		rate: number,
		size: number,
		speed: number
	)
		local source = Kit.part(skin, Vector3.one, at * CFrame.new(x, y, z), color)
		source.Transparency = 1
		Kit.emitter(source, {
			Texture = texture,
			Rate = rate,
			Lifetime = NumberRange.new(0.5, 1.1),
			Speed = NumberRange.new(speed * 0.5, speed),
			SpreadAngle = Vector2.new(20, 20),
			EmissionDirection = Enum.NormalId.Top,
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(size, 0),
			Color = ColorSequence.new(color:Lerp(WHITE, 0.5), color),
		})
	end

	return shop
end

export type Workshop =
	typeof(Workshop.new((nil :: any) :: Model, CFrame.identity, Color3.new(), ""))

return Workshop
