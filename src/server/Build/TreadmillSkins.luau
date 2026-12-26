--!strict
-- Ten looks for the treadmill, one per level. Every level must look mightier than the one before:
-- taller, more parts, more light. The self test checks height and number of parts.
-- Local space of the treadmill: the runner looks to -Z, the console stands at z = -5.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

local TreadmillSkins = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL

local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 185, 50)
local ICE = Color3.fromRGB(120, 215, 255)
local BLACK = Color3.fromRGB(18, 18, 28)
local SPIN_RANGE = 90

type Skin = { name: string, color: Color3, build: (Workshop) -> () }

-- Building helpers bound to one treadmill; all positions are local to it.
local function newWorkshop(skin: Model, at: CFrame, color: Color3, title: string)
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

type Workshop = typeof(newWorkshop((nil :: any) :: Model, CFrame.identity, Color3.new(), ""))

local GREY = Color3.fromRGB(150, 155, 170)
local SIDES = { -1, 1 }

TreadmillSkins.LIST = {
	{
		name = "STARTER",
		color = Color3.fromRGB(210, 220, 235),
		build = function(shop)
			shop.frame(GREY, 0)
		end,
	},
	{
		name = "BATTERIE",
		color = Color3.fromRGB(50, 140, 255),
		build = function(shop)
			shop.frame(GREY, 0.4)
			for _, side in SIDES do
				shop.block(Vector3.new(1.8, 1.2, 2), CFrame.new(side * 3.9, 0.6, -4.2), METAL)
				shop.tube(0.7, 5.2, side * 3.9, 1.4, -4.2, DARK)
			end
		end,
	},
	{
		name = "WINDTURBO",
		color = Color3.fromRGB(40, 230, 235),
		build = function(shop)
			shop.frame(METAL, 0.5)
			shop.armour(METAL, 3.4, 1.2, 2)
			for _, side in SIDES do
				local x, y = side * 4.4, 6.8
				shop.block(Vector3.new(0.8, 5.2, 0.8), CFrame.new(x, 2.6, -5), DARK)
				local face = CFrame.new(x, y, -4.6) * CFrame.Angles(math.rad(90), 0, 0)
				shop.wheel(1.9, 0.5, CFrame.new(x, y, -5.1), DARK)
				shop.wheel(1.95, 0.15, CFrame.new(x, y, -5), shop.color, NEON)
				shop.wheel(1.6, 0.6, CFrame.new(x, y, -5.05), BLACK)
				shop.spinner(face, side * 9, function(model, place)
					for i = 0, 2 do
						local blade = place
							* CFrame.Angles(0, math.rad(i * 60), 0)
							* CFrame.Angles(math.rad(12), 0, 0)
						Kit.neon(model, Vector3.new(2.7, 0.12, 0.5), blade, shop.color)
					end
				end)
			end
		end,
	},
	{
		name = "PLASMA",
		color = Color3.fromRGB(70, 245, 90),
		build = function(shop)
			shop.frame(METAL, 0.7)
			shop.armour(METAL, 3.7, 1.4, 3)
			for _, side in SIDES do
				shop.tube(0.9, 6.6, side * 4.5, 1, -4.4, DARK)
				shop.tube(0.7, 3.4, side * 4.5, 1, 0, DARK)
				shop.tube(0.6, 2.2, side * 4.5, 1, 3.8, DARK)
				-- Feed pipes step down from tube to tube.
				local top = Vector3.new(side * 4.5, 8, -4.4)
				local middle, last =
					Vector3.new(side * 4.5, 4.8, 0), Vector3.new(side * 4.5, 3.5, 3.8)
				shop.bar(top, middle, 0.35, GREY)
				shop.bar(middle, last, 0.35, GREY)
				shop.bar(top, Vector3.new(0, 7.2, -5), 0.45, GREY)
				shop.particles(side * 4.5, 8, -4.4, Kit.SPARKLE, 8, 0.5, 4)
			end
		end,
	},
	{
		name = "TESLA",
		color = Color3.fromRGB(165, 60, 255),
		build = function(shop)
			shop.frame(METAL, 0.9)
			shop.armour(DARK, 3.8, 1.6, 4)
			local tall, short = {}, {}
			for _, side in SIDES do
				tall[side] = shop.coil(1, 8.2, side * 4.6, -4.4, DARK)
				short[side] = shop.coil(0.75, 4.6, side * 4.6, 3.4, DARK)
				shop.arc(tall[side], short[side])
			end
			shop.arc(tall[-1], tall[1])
			shop.arc(tall[-1], tall[1])
		end,
	},
	{
		name = "REAKTOR",
		color = Color3.fromRGB(255, 60, 200),
		build = function(shop)
			shop.frame(METAL, 1.1)
			shop.armour(DARK, 4, 1.8, 5)
			local core = Vector3.new(0, 8.6, -5.2)
			shop.core(2.6, core.Y, core.Z, METAL, Color3.fromRGB(255, 130, 230))
			for _, side in SIDES do
				local tall = shop.coil(1.1, 8.8, side * 4.7, -4.4, DARK)
				local short = shop.coil(0.8, 5.4, side * 4.7, 3.4, DARK)
				shop.arc(tall, core)
				shop.arc(tall, core)
				shop.arc(short, tall)
			end
			shop.particles(0, core.Y, core.Z, Kit.SPARKLE, 14, 0.7, 5)
		end,
	},
	{
		name = "FUSION",
		color = Color3.fromRGB(255, 130, 30),
		build = function(shop)
			shop.frame(METAL, 1.2)
			shop.armour(DARK, 4.2, 2, 5)
			-- The runner is inside two big hoops.
			shop.hoop(3, 4.8, 5.3, 0.7, DARK)
			shop.hoop(-1.5, 5.2, 5.7, 0.8, DARK)
			local core = Vector3.new(0, 9.4, -5.4)
			shop.core(3, core.Y, core.Z, METAL, Color3.fromRGB(255, 190, 80))
			for _, side in SIDES do
				shop.tube(1, 8, side * 5, 1, -5, DARK)
				shop.arc(Vector3.new(side * 5, 9.2, -5), core)
				shop.arc(Vector3.new(side * 5, 9.2, -5), Vector3.new(0, 10.8, -1.5))
				shop.particles(side * 5, 9.6, -5, Kit.FIRE, 22, 1.8, 7)
				shop.disc(1, 1.2, side * 4.6, 1.4, 5.2, METAL)
				shop.particles(side * 4.6, 2.2, 5.2, Kit.FIRE, 16, 1.3, 5)
			end
		end,
	},
	{
		name = "ÜBERLADUNG",
		color = Color3.fromRGB(255, 35, 45),
		build = function(shop)
			shop.frame(BLACK, 1.4)
			shop.armour(BLACK, 4.4, 2.2, 6)
			shop.hoop(3, 5, 5.6, 0.8, BLACK)
			shop.hoop(-1.5, 5.4, 6, 0.9, BLACK)
			local core = Vector3.new(0, 10, -5.6)
			shop.core(3.5, core.Y, core.Z, BLACK, Color3.fromRGB(255, 110, 80))
			for _, side in SIDES do
				local tips = {}
				for index, z in { -5, 4.4 } do
					-- Claws bend outwards and back in over the runner.
					local height = if index == 1 then 13.4 else 10.4
					local a = Vector3.new(side * 4.8, 1, z)
					local b = Vector3.new(side * 6, height * 0.55, z)
					local c = Vector3.new(side * 4, height, z)
					shop.bar(a, b, 1.3, BLACK)
					shop.bar(b, c, 0.9, BLACK)
					local out = Vector3.new(side * 0.5, 0.2, 0)
					shop.bar(a + out, b + out, 0.45, shop.color, true)
					shop.bar(b + out, c + out * 0.6, 0.35, shop.color, true)
					shop.ball(1.4, c.X, c.Y, c.Z)
					tips[index] = c
				end
				shop.arc(tips[1], core)
				shop.arc(tips[1], core)
				shop.arc(tips[1], tips[2])
				shop.arc(tips[2], Vector3.new(0, 11.2, -1.5))
				shop.particles(side * 4.8, 2.4, 5.2, Kit.FIRE, 26, 1.8, 8)
			end
			for i = -2, 2 do
				local foot = Vector3.new(i * 1.1, 11.4, -5.8)
				local tip = Vector3.new(i * 1.7, 13.6 - math.abs(i) * 0.6, -6)
				shop.bar(foot, tip, 0.5, shop.color, true)
			end
		end,
	},
	{
		name = "GOLDTITAN",
		color = GOLD,
		build = function(shop)
			local gold = Color3.fromRGB(205, 125, 25)
			shop.frame(gold, 1.6)
			shop.armour(gold, 4.6, 2.4, 6)
			shop.hoop(3, 5, 5.8, 0.8, gold)
			shop.hoop(-1.5, 5.6, 6.3, 1, gold)
			local core = Vector3.new(0, 11, -5.8)
			shop.core(4.2, core.Y, core.Z, gold, ICE)
			for _, side in SIDES do
				shop.tube(1.2, 11, side * 5.4, 1, -5.4, gold, ICE)
				shop.tube(0.9, 7, side * 5.4, 1, 4.6, gold, ICE)
				local top = Vector3.new(side * 5.4, 13, -5.4)
				shop.ball(1.8, top.X, top.Y, top.Z)
				shop.arc(top, core, ICE)
				shop.arc(top, core, ICE)
				shop.arc(top, Vector3.new(side * 5.4, 8.4, 4.6), ICE)
				shop.particles(top.X, top.Y, top.Z, Kit.SPARKLE, 14, 0.9, 6)
				shop.bar(
					Vector3.new(side * 2, 12, -5.9),
					Vector3.new(side * 5, 16, -6.4),
					0.9,
					gold
				)
			end
			shop.spinningRing(CFrame.new(0, 15.4, -3), 3.6, 0.6, 1.2, gold, 4)
			shop.spinningRing(CFrame.new(0, 17.2, -3), 2.3, 0.5, -1.8, gold, 0)
		end,
	},
	{
		name = "KOSMOS",
		color = Color3.fromRGB(110, 190, 255),
		build = function(shop)
			local gold = Color3.fromRGB(215, 135, 30)
			local violet = Color3.fromRGB(180, 80, 255)
			shop.frame(BLACK, 1.8)
			shop.armour(BLACK, 4.8, 2.6, 7)
			shop.hoop(4.4, 5, 6, 0.8, gold)
			shop.hoop(1, 5.6, 6.5, 0.9, gold)
			shop.hoop(-2.4, 6.2, 7, 1, gold)
			local core = Vector3.new(0, 12.4, -6)
			shop.core(5.2, core.Y, core.Z, gold, ICE)
			-- Beam of light into the sky.
			shop.disc(0.9, 14, 0, 21, -6, ICE, NEON)
			shop.disc(1.7, 14, 0, 21, -6, shop.color, GLASS).Transparency = 0.7
			for _, side in SIDES do
				shop.tube(1.4, 13, side * 5.6, 1, -5.6, gold, ICE)
				shop.tube(1, 9, side * 5.6, 1, 4.8, gold, violet)
				local top = Vector3.new(side * 5.6, 15.4, -5.6)
				local back = Vector3.new(side * 5.6, 11, 4.8)
				shop.ball(2.2, top.X, top.Y, top.Z)
				shop.ball(1.5, back.X, back.Y, back.Z, violet)
				for _ = 1, 3 do
					shop.arc(top, core)
				end
				shop.arc(top, back, violet)
				shop.arc(back, Vector3.new(0, 12.6, 1), violet)
				shop.particles(top.X, top.Y, top.Z, Kit.SPARKLE, 20, 1.1, 8)
				shop.particles(side * 5, 3, 5.4, Kit.FIRE, 26, 1.8, 8)
				-- Three wing blades behind the core.
				for i = 1, 3 do
					local foot = Vector3.new(side * 2.4, 10.5 + i, -6.6)
					local tip = Vector3.new(side * (8.6 - i * 1.3), 13.4 + i * 2.6, -7.4)
					shop.bar(foot, tip, 0.9, gold)
					local lift = Vector3.new(0, 0.55, 0)
					shop.bar(foot + lift, tip + lift, 0.3, shop.color, true)
				end
			end
			local middle = CFrame.new(0, 21, -6)
			shop.spinningRing(middle * CFrame.new(0, -2, 0), 5, 0.7, 0.9, gold, 6)
			shop.spinningRing(middle * CFrame.new(0, 1.4, 0), 3.8, 0.6, -1.5, gold, 4)
			shop.spinningRing(middle * CFrame.new(0, 4.4, 0), 2.7, 0.5, 2.2, gold, 3)
		end,
	},
} :: { Skin }

-- Builds the look of a level. `at` is the floor below the middle of the belt.
function TreadmillSkins.build(level: number, at: CFrame): Model
	local style = TreadmillSkins.LIST[math.clamp(level, 1, #TreadmillSkins.LIST)]
	local skin = Instance.new("Model")
	skin.Name = "Skin"
	style.build(newWorkshop(skin, at, style.color, `{style.name}\nStufe {level}`))
	for _, piece in skin:GetDescendants() do
		-- Only base and belt are solid, so nobody gets stuck between the handrails.
		if piece:IsA("BasePart") then
			piece.CanCollide = false
			piece.CanQuery = false
			piece.CanTouch = false
		end
	end
	return skin
end

return TreadmillSkins
