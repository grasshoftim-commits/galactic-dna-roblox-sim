--!strict
-- The rocket: fuselage with a smooth nose, four boosters, fins, hatch, windows and engines.
-- Emitters named "Flame" stay off until a client shows the launch.

local Kit = require(script.Parent.Kit)

local Rocket = {}

local WHITE = Color3.fromRGB(238, 241, 248)
local STEEL = Color3.fromRGB(135, 142, 160)
local SOOT = Color3.fromRGB(38, 40, 50)
local PLASMA = Color3.fromRGB(90, 210, 255)
local METAL = Enum.Material.Metal

local RADIUS = 3.4
local BODY_BOTTOM = 5
local BODY_HEIGHT = 15

-- Bell-shaped engine whose exhaust leaves at `bottom`.
local function engine(model: Model, bottom: Vector3, radius: number, strength: number)
	for i = 0, 3 do
		local ring = Kit.disc(
			model,
			radius * (1 - i * 0.15),
			0.5,
			bottom + Vector3.new(0, 0.25 + i * 0.45, 0),
			if i == 0 then STEEL else SOOT,
			METAL
		)
		ring.CanCollide = false
	end
	local outlet = Kit.disc(
		model,
		radius * 0.75,
		0.1,
		bottom + Vector3.new(0, 0.04, 0),
		Color3.fromRGB(255, 140, 60),
		Enum.Material.Neon
	)
	outlet.CanCollide = false

	local attachment = Instance.new("Attachment")
	attachment.Name = "Exhaust"
	attachment.Parent = outlet
	-- The world's down direction, whatever the orientation of the cylinder.
	attachment.WorldCFrame = CFrame.new(bottom) * CFrame.Angles(math.pi, 0, 0)

	-- Hot core, wide fire, sparks and the smoke trail.
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.FIRE,
		Rate = 110 * strength,
		Lifetime = NumberRange.new(0.25, 0.45),
		Speed = NumberRange.new(34, 46),
		SpreadAngle = Vector2.new(5, 5),
		Rotation = NumberRange.new(0, 360),
		LightEmission = 1,
		LightInfluence = 0,
		ZOffset = 1,
		Size = NumberSequence.new(radius * 2.2, radius * 0.6),
		Transparency = NumberSequence.new(0, 1),
		Color = ColorSequence.new(Color3.fromRGB(255, 250, 215), Color3.fromRGB(255, 190, 70)),
	})
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.FIRE,
		Rate = 130 * strength,
		Lifetime = NumberRange.new(0.5, 0.95),
		Speed = NumberRange.new(24, 38),
		SpreadAngle = Vector2.new(14, 14),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-160, 160),
		LightEmission = 0.75,
		LightInfluence = 0,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, radius * 2),
			NumberSequenceKeypoint.new(0.4, radius * 3.4),
			NumberSequenceKeypoint.new(1, radius * 0.8),
		}),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.1),
			NumberSequenceKeypoint.new(0.6, 0.35),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 225, 120)),
			ColorSequenceKeypoint.new(0.4, Color3.fromRGB(255, 130, 30)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 35, 10)),
		}),
	})
	Kit.emitter(attachment, {
		Name = "Flame",
		Enabled = false,
		Texture = Kit.SMOKE,
		Rate = 26 * strength,
		Lifetime = NumberRange.new(1.6, 2.6),
		Speed = NumberRange.new(10, 18),
		Drag = 1.5,
		SpreadAngle = Vector2.new(22, 22),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-40, 40),
		LightInfluence = 0.4,
		ZOffset = -2,
		Size = NumberSequence.new(radius * 2, radius * 7),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.9),
			NumberSequenceKeypoint.new(0.2, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(235, 205, 180), Color3.fromRGB(120, 120, 130)),
	})
	if strength >= 1 then
		Kit.emitter(attachment, {
			Name = "Flame",
			Enabled = false,
			Texture = Kit.SPARKLE,
			Rate = 60,
			Lifetime = NumberRange.new(0.5, 1.1),
			Speed = NumberRange.new(30, 60),
			Acceleration = Vector3.new(0, -30, 0),
			SpreadAngle = Vector2.new(28, 28),
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(0.7, 0),
			Color = ColorSequence.new(Color3.fromRGB(255, 220, 130), Color3.fromRGB(255, 90, 20)),
		})
	end
end

local function window(model: Model, at: CFrame, radius: number)
	-- A cylinder's axis is X; turned so that its flat side looks to -Z.
	local turn = CFrame.Angles(0, math.rad(90), 0)
	local frame =
		Kit.part(model, Vector3.new(0.5, radius * 2.5, radius * 2.5), at * turn, STEEL, METAL)
	frame.Shape = Enum.PartType.Cylinder
	frame.CanCollide = false
	local glass = Kit.part(
		model,
		Vector3.new(0.6, radius * 1.9, radius * 1.9),
		at * CFrame.new(0, 0, -0.06) * turn,
		Color3.fromRGB(120, 215, 255),
		Enum.Material.Neon
	)
	glass.Shape = Enum.PartType.Cylinder
	glass.CanCollide = false
	local shine = Kit.ellipsoid(
		model,
		Vector3.new(radius * 0.5, radius * 0.3, 0.1),
		at * CFrame.new(-radius * 0.35, radius * 0.4, -0.4) * CFrame.Angles(0, 0, math.rad(30)),
		Color3.new(1, 1, 1),
		Enum.Material.Neon
	)
	shine.CastShadow = false
end

-- From level 2 on the rocket has a plasma drive: rings of light, and coils on the boosters.
function Rocket.setLevel(rocket: Model, level: number)
	local old = rocket:FindFirstChild("PlasmaDrive")
	if (level > 1) == (old ~= nil) then
		return
	end
	if old then
		old:Destroy()
		return
	end
	local drive = Instance.new("Model")
	drive.Name = "PlasmaDrive"
	local base = rocket:GetPivot().Position - Vector3.new(0, BODY_BOTTOM + BODY_HEIGHT / 2, 0)
	local facing = rocket:GetAttribute("Facing") :: Vector3
	local frame = CFrame.lookAt(base, base + facing)
	local function up(y: number): Vector3
		return base + Vector3.new(0, y, 0)
	end
	for index, y in { 6.6, 18.9 } do
		Kit.ring(drive, up(y), RADIUS + 0.9, 20, 0.7, 0.6, SOOT, METAL)
		Kit.ring(drive, up(y), RADIUS + 1.35, 20, 0.3, 0.25, PLASMA, Enum.Material.Neon)
		for i = 0, 3 do
			local spoke = frame * CFrame.Angles(0, math.rad(45 + 90 * i), 0)
			local size = Vector3.new(0.5, 0.5, 1.2)
			local at = spoke * CFrame.new(0, y, -(RADIUS + 0.5))
			Kit.part(drive, size, at, if index == 1 then STEEL else Kit.GOLD, METAL).CanCollide =
				false
		end
	end
	for i = 0, 3 do
		local axis = frame
			* CFrame.Angles(0, math.rad(45 + 90 * i), 0)
			* CFrame.new(0, 0, -(RADIUS + 1.1))
		local at = axis.Position
		for turn = 0, 2 do
			Kit.disc(
				drive,
				1.42,
				0.25,
				at + Vector3.new(0, 6 + turn * 1.1, 0),
				PLASMA,
				Enum.Material.Neon
			)
		end
		Kit.disc(drive, 0.2, 1.6, at + Vector3.new(0, 14.4, 0), Kit.GOLD, METAL)
		local orb = CFrame.new(at + Vector3.new(0, 15.4, 0))
		Kit.ellipsoid(drive, Vector3.one * 1.1, orb, PLASMA, Enum.Material.Neon)
	end
	for _, piece in drive:GetChildren() do
		if piece:IsA("BasePart") then
			piece.CanCollide = false
			piece.CastShadow = false
		end
	end
	drive.Parent = rocket
end

-- `base` is the centre of the launch pad. The hatch faces its -Z side.
function Rocket.build(base: CFrame, color: Color3, action: string): (Model, ProximityPrompt)
	local model = Instance.new("Model")
	model.Name = "Rocket"
	local position = base.Position
	local deep = color:Lerp(Color3.new(0, 0, 0), 0.35)
	local function up(y: number): Vector3
		return position + Vector3.new(0, y, 0)
	end

	-- Fuselage and nose; the upper half of a long ellipsoid makes a smooth tip.
	local top = BODY_BOTTOM + BODY_HEIGHT
	local body =
		Kit.disc(model, RADIUS, BODY_HEIGHT, up(BODY_BOTTOM + BODY_HEIGHT / 2), WHITE, METAL)
	body.Name = "Body"
	body.Reflectance = 0.08
	Kit.ellipsoid(
		model,
		Vector3.new(RADIUS * 2, 15, RADIUS * 2),
		base * CFrame.new(0, top, 0),
		color,
		METAL
	)
	Kit.disc(model, RADIUS + 0.08, 0.7, up(top), STEEL, METAL)
	Kit.disc(model, 0.14, 3, up(top + 8.4), STEEL, METAL)
	Kit.ellipsoid(
		model,
		Vector3.one * 0.7,
		base * CFrame.new(0, top + 10, 0),
		Color3.fromRGB(255, 70, 60),
		Enum.Material.Neon
	)

	-- Coloured bands, glowing line and panel seams.
	Kit.disc(model, RADIUS + 0.06, 1.6, up(top - 2.2), color, METAL)
	Kit.disc(model, RADIUS + 0.1, 0.25, up(top - 3.4), color, Enum.Material.Neon)
	Kit.disc(model, RADIUS + 0.06, 1.1, up(BODY_BOTTOM + 1), deep, METAL)
	for _, y in { 8, 11.5, 14.5 } do
		Kit.disc(model, RADIUS + 0.03, 0.1, up(y), STEEL, METAL)
	end
	-- Engine section, narrower than the fuselage.
	Kit.disc(model, RADIUS * 0.9, 1.4, up(BODY_BOTTOM - 0.7), SOOT, METAL)

	window(model, base * CFrame.new(0, 15, -RADIUS), 1.15)
	window(model, base * CFrame.new(0, 11.6, -RADIUS), 0.7)

	-- Hatch with frame, handle and ladder.
	Kit.part(
		model,
		Vector3.new(2.9, 4.2, 0.5),
		base * CFrame.new(0, 7.8, -RADIUS + 0.05),
		STEEL,
		METAL
	).CanCollide =
		false
	local hatch = Kit.part(
		model,
		Vector3.new(2.3, 3.6, 0.5),
		base * CFrame.new(0, 7.8, -RADIUS - 0.08),
		color,
		METAL
	)
	hatch.Name = "Hatch"
	hatch.CanCollide = false
	Kit.neon(
		model,
		Vector3.new(0.2, 0.9, 0.2),
		base * CFrame.new(0.75, 7.8, -RADIUS - 0.4),
		Kit.GOLD
	)
	for _, x in { -0.7, 0.7 } do
		Kit.part(
			model,
			Vector3.new(0.15, 6, 0.15),
			base * CFrame.new(x, 3.1, -RADIUS - 0.3),
			STEEL,
			METAL
		).CanCollide =
			false
	end
	for i = 0, 5 do
		Kit.part(
			model,
			Vector3.new(1.4, 0.14, 0.2),
			base * CFrame.new(0, 0.7 + i, -RADIUS - 0.3),
			STEEL,
			METAL
		).CanCollide =
			false
	end

	-- Four boosters on the diagonals, fins between them carry the landing feet.
	for i = 0, 3 do
		local side = base * CFrame.Angles(0, math.rad(45 + 90 * i), 0)
		local axis = side * CFrame.new(0, 0, -(RADIUS + 1.1))
		local at = axis.Position
		Kit.disc(model, 1.25, 9, at + Vector3.new(0, 7, 0), WHITE, METAL)
		Kit.ellipsoid(
			model,
			Vector3.new(2.5, 5, 2.5),
			CFrame.new(at + Vector3.new(0, 11.5, 0)),
			color,
			METAL
		)
		Kit.disc(model, 1.3, 0.6, at + Vector3.new(0, 9.8, 0), deep, METAL)
		Kit.disc(model, 1.3, 0.2, at + Vector3.new(0, 4, 0), color, Enum.Material.Neon)
		for _, y in { 5, 9 } do
			Kit.part(
				model,
				Vector3.new(0.6, 0.6, 1.6),
				side * CFrame.new(0, y, -(RADIUS + 0.1)),
				STEEL,
				METAL
			)
		end
		engine(model, at + Vector3.new(0, 1.1, 0), 1.05, 0.5)

		if i ~= 1 then -- the ladder side stays free
			local fin = base * CFrame.Angles(0, math.rad(90 * (i + 2)), 0)
			-- The slope of a wedge rises towards +Z, i.e. towards the fuselage.
			Kit.wedge(
				model,
				Vector3.new(0.5, 7, 3.6),
				fin * CFrame.new(0, 5, -(RADIUS + 1.7)),
				color,
				METAL
			)
			Kit.part(
				model,
				Vector3.new(0.5, 1.8, 1),
				fin * CFrame.new(0, 1, -(RADIUS + 3)),
				STEEL,
				METAL
			)
			Kit.part(
				model,
				Vector3.new(1.8, 0.4, 1.8),
				fin * CFrame.new(0, 0.5, -(RADIUS + 3)),
				SOOT,
				METAL
			)
		end
	end
	engine(model, up(1.7), 2.3, 1)

	model.PrimaryPart = body
	-- Clients need the ground below the rocket for the launch cloud.
	model:SetAttribute("PadOffset", BODY_BOTTOM + BODY_HEIGHT / 2)
	model:SetAttribute("Facing", base.LookVector)
	return model, Kit.ownedPrompt(hatch, action, "Rakete")
end

return Rocket
