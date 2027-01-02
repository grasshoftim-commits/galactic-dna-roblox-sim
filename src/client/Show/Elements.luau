--!strict
-- The planets of both parents in every scene of the fusion show: fire and lava, lightning,
-- a blizzard or a sandstorm. The scenes know nothing about it: this layer lies over them and
-- reacts to Kit.hit and to the creature that comes out. The rarer the result, the wilder it gets.
-- A new planet only needs an entry in ELEMENTS; until then it gets stardust in its own colour.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage
type Rig = Kit.Rig

type Flyer = {
	part: Part,
	from: Vector3,
	velocity: Vector3,
	gravity: number,
	born: number,
	life: number,
}
type Hoop = {
	parts: { Part },
	at: Vector3,
	reach: number,
	width: number,
	jagged: number, -- share of the radius
	born: number,
	seconds: number,
}
type Crack = { part: Part, at: number } -- when it opens
type Source = { emitter: ParticleEmitter, rate: number, result: boolean }

-- One planet on the stage. Two different ones share it: each has its side, but some of its effects
-- stray over to the other.
type Side = {
	element: Element,
	sign: number, -- 1 and -1 are the sides, 0 is the whole stage
	share: number, -- of the budget
	glow: Color3,
	hot: Color3,
	sources: { Source },
	spray: ParticleEmitter, -- only at the accents
	light: PointLight,
	nextTick: number,
	boost: number, -- of the light after an accent, fades away
}

type Layer = {
	stage: Stage,
	folder: Folder,
	rank: number,
	power: number, -- 0 to 1, by rank
	thrift: number, -- less on phones and tablets
	reach: number, -- half of the visible width around the middle
	time: number,
	level: number, -- how wild it is right now
	heart: Vector3, -- where the creature is or will be
	sides: { Side },
	flyers: { Flyer },
	hoops: { Hoop },
	cracks: { Crack },
	crackedAt: number,
	orbiters: Rig?,
	hitAt: number,
	hitPower: number,
	boltAt: number, -- last big lightning
	metAt: number?, -- the elements rush to the middle
	nextMeet: number,
	outAt: number?, -- the creature is there
}

type Element = {
	tone: Color3, -- tint of the whole picture
	hot: Color3?, -- its brightest colour
	lampHeight: number,
	cloudHeight: number, -- of the glowing haze
	setUp: (layer: Layer, side: Side) -> (),
	-- Now and then, returns the seconds until the next time.
	tick: (layer: Layer, side: Side) -> number,
	hit: (layer: Layer, side: Side, power: number) -> (),
	-- Several times on the way from the edge (0) to the middle (1).
	meet: (layer: Layer, side: Side, share: number) -> (),
	out: (layer: Layer, side: Side) -> (),
	-- Flat, for the short version above the running game. `unit` is the short side of the screen.
	splash: (holder: Frame, color: Color3, count: number, unit: number) -> (),
}

export type Handle = {
	folder: Folder, -- must outlive the scenes
	step: (passed: number, build: number) -> (), -- build: 0 to 1 until the creature comes
	meet: () -> (), -- at the start of the result
}

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local POWER = { 0.1, 0.16, 0.24, 0.38, 0.52, 0.74, 0.85, 0.93, 1 } -- by rank
local STONE = Color3.fromRGB(58, 40, 40)
local MEET = 0.32 -- a bit less than Result waits before the creature comes out
local MEET_STEP = 0.07
local MAX_FLYERS = 26
local MAX_HOOPS = 4
local CRACK_SECONDS = 2.4
local BOLT_GAP = 0.36 -- never more than three big ones in a second
local HIT_GAP = 0.2
local LEAST_HIT = 0.25 -- weaker ones are only ticks and clicks

local Elements = {}

Elements.CREATURE = Vector3.new(0, 3.4, -15) -- where Result shows it

---------------------------------------------------------------------------
-- What the elements are made of

local random = Random.new()

-- An edge of the stage: the own one, or any if the planet has the stage for itself.
local function pickSign(side: Side): number
	if side.sign == 0 then
		return if random:NextNumber() < 0.5 then 1 else -1
	end
	return if random:NextNumber() < 0.78 then side.sign else -side.sign
end

local function allowed(layer: Layer, side: Side, count: number): number
	return math.max(math.round(count * layer.thrift * side.share), 1)
end

-- Something that flies, longer than it is wide, always with its nose ahead.
local function throw(
	layer: Layer,
	from: Vector3,
	velocity: Vector3,
	gravity: number,
	life: number,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	always: boolean? -- even if there are enough already
)
	if not always and #layer.flyers >= MAX_FLYERS * layer.thrift then
		return
	end
	local part = Kit.part(layer.folder, size, color)
	if material then
		part.Material = material
		part.Color = color
	end
	part.CFrame = BASE * CFrame.new(from)
	table.insert(layer.flyers, {
		part = part,
		from = from,
		velocity = velocity,
		gravity = gravity,
		born = layer.time,
		life = life,
	})
end

local function moveFlyers(layer: Layer)
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for index = #layer.flyers, 1, -1 do
		local flyer = layer.flyers[index]
		local age = layer.time - flyer.born
		if age >= flyer.life then
			flyer.part:Destroy()
			layer.flyers[index] = layer.flyers[#layer.flyers]
			layer.flyers[#layer.flyers] = nil
			continue
		end
		local fall = Vector3.new(0, -flyer.gravity, 0)
		local at = flyer.from + flyer.velocity * age + fall * age * age / 2
		local way = flyer.velocity + fall * age
		table.insert(parts, flyer.part)
		table.insert(places, BASE * CFrame.lookAt(at, at + way, Vector3.new(0.3, 0.2, 0.9)))
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

-- Ring that faces the camera and runs outwards.
local function hoop(
	layer: Layer,
	color: Color3,
	reach: number,
	width: number,
	jagged: number,
	seconds: number
)
	if #layer.hoops >= MAX_HOOPS then
		return
	end
	local parts: { Part } = {}
	for i = 1, if layer.thrift < 1 then 18 else 28 do
		parts[i] = Kit.part(layer.folder, Vector3.one, if i % 3 == 0 then WHITE else color)
		parts[i].Transparency = 1
	end
	table.insert(layer.hoops, {
		parts = parts,
		at = layer.heart,
		reach = reach,
		width = width,
		jagged = jagged,
		born = layer.time,
		seconds = seconds,
	})
end

local function moveHoops(layer: Layer)
	for index = #layer.hoops, 1, -1 do
		local ring = layer.hoops[index]
		local share = (layer.time - ring.born) / ring.seconds
		if share >= 1 then
			for _, part in ring.parts do
				part:Destroy()
			end
			table.remove(layer.hoops, index)
			continue
		end
		local radius = 1 + ring.reach * (1 - (1 - share) ^ 3)
		local wide = math.max(ring.width * (1 - share), 0.08)
		local long = TAU * radius / #ring.parts * 1.08
		for i, part in ring.parts do
			local out = radius * (1 + (if i % 2 == 0 then ring.jagged else -ring.jagged))
			part.Size = Vector3.new(long, wide, 0.25)
			part.CFrame = BASE
				* CFrame.new(ring.at)
				* CFrame.Angles(0, 0, i / #ring.parts * TAU + share * 0.6)
				* CFrame.new(0, out, 0)
			part.Transparency = 0.1 + share * share * 0.9
		end
	end
end

-- The darkness behind the stage tears open and glows, from the middle to the edge.
local function crack(layer: Layer, color: Color3, arms: number, reach: number)
	if #layer.cracks > 0 then
		return
	end
	layer.crackedAt = layer.time
	local turn = random:NextNumber(0, TAU)
	for arm = 1, arms do
		local angle = turn + arm / arms * TAU
		local last = Vector3.new(layer.heart.X, layer.heart.Y, 36)
		for piece = 1, 5 do
			angle += random:NextNumber(-0.45, 0.45)
			local step = reach / 5 * random:NextNumber(0.8, 1.2)
			local point = last + Vector3.new(math.cos(angle), math.sin(angle), 0) * step
			local wide = 2 - piece * 0.32
			local size = Vector3.new(wide, 0.4, step + wide * 0.4)
			local part = Kit.part(layer.folder, size, color:Lerp(WHITE, 0.35 - piece * 0.07))
			part.CFrame = BASE * CFrame.lookAt((last + point) / 2, point, Vector3.zAxis)
			part.Transparency = 1
			table.insert(layer.cracks, { part = part, at = piece * 0.04 })
			last = point
		end
	end
end

local function moveCracks(layer: Layer)
	if #layer.cracks == 0 then
		return
	end
	local age = layer.time - layer.crackedAt
	for _, piece in layer.cracks do
		if age >= CRACK_SECONDS then
			piece.part:Destroy()
		elseif age >= piece.at then
			piece.part.Transparency = Kit.smooth(0.5, CRACK_SECONDS, age)
		end
	end
	if age >= CRACK_SECONDS then
		table.clear(layer.cracks)
	end
end

-- Emitter that fills the part of the stage where the element is at home.
local function fill(
	layer: Layer,
	side: Side,
	place: Vector3,
	size: Vector3,
	rate: number,
	props: { [string]: any }
)
	local wide = if side.sign == 0 then size.X else size.X * 0.68
	local area = Kit.part(layer.folder, Vector3.new(wide, size.Y, size.Z), BLACK)
	area.Transparency = 1
	area.CFrame = BASE * CFrame.new(place + Vector3.new(side.sign * (size.X - wide) / 2, 0, 0))
	props.Rate = 0
	local emitter = Kit.emitter(area, props)
	table.insert(side.sources, { emitter = emitter, rate = rate, result = false })
end

-- Emitter around the creature, works only during the result.
local function surround(layer: Layer, side: Side, rate: number, props: { [string]: any })
	local area = Kit.part(layer.folder, Vector3.new(14, 9, 8), BLACK)
	area.Transparency = 1
	area.CFrame = BASE * CFrame.new(Elements.CREATURE)
	props.Rate = 0
	local emitter = Kit.emitter(area, props)
	table.insert(side.sources, { emitter = emitter, rate = rate, result = true })
end

local function arc(layer: Layer, from: Vector3, to: Vector3, width: number, color: Color3)
	Bolt.draw(BASE * from, BASE * to, {
		width = width,
		color = Kit.dim(color),
		seconds = 0.24,
		halo = layer.thrift == 1,
	})
end

-- Lightning from the sky to the ground, left or right behind the stage.
local function strike(layer: Layer, side: Side, power: number)
	if layer.time - layer.boltAt < BOLT_GAP then
		return
	end
	layer.boltAt = layer.time
	side.boost = math.max(side.boost, power)
	local x = pickSign(side) * layer.reach * random:NextNumber(0.5, 0.95)
	local z = random:NextNumber(4, 16)
	Bolt.draw(BASE * Vector3.new(x * 0.7, 34, z), BASE * Vector3.new(x, -24, z), {
		width = 0.35 + power * 0.4,
		color = Kit.dim(side.glow),
		seconds = 0.38,
		branches = if layer.thrift < 1 then 1 else 3,
		halo = true,
	})
end

local function onScreen(holder: Frame, color: Color3, size: Vector2, round: boolean): Frame
	return Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = color,
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromOffset(size.X, size.Y),
		ZIndex = 3,
		Parent = holder,
	}, if round then { Ui.round() } else nil)
end

-- Dots that fly out of the middle; `lift` is how far they rise on the way.
local function splashDots(holder: Frame, color: Color3, count: number, unit: number, lift: number)
	for i = 1, count do
		local angle = random:NextNumber(0, TAU)
		local far = unit * random:NextNumber(0.15, 0.5)
		local size = unit * random:NextNumber(0.008, 0.024)
		local tint = color:Lerp(WHITE, i % 3 * 0.25)
		local dot = onScreen(holder, tint, Vector2.one * size, true)
		TweenService:Create(
			dot,
			TweenInfo.new(
				random:NextNumber(0.4, 0.85),
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out
			),
			{
				BackgroundTransparency = 1,
				Position = UDim2.new(
					0.5,
					math.cos(angle) * far,
					0.4,
					math.sin(angle) * far - lift * unit
				),
				Size = UDim2.fromOffset(size * 0.3, size * 0.3),
			}
		):Play()
	end
end

---------------------------------------------------------------------------
-- The elements

local MAGMA: Element
MAGMA = {
	tone = Color3.fromRGB(255, 196, 150),
	hot = Color3.fromRGB(255, 85, 25),
	lampHeight = -14,
	cloudHeight = -25,
	setUp = function(layer, side)
		local embers = {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, side.glow:Lerp(WHITE, 0.5)),
				ColorSequenceKeypoint.new(0.4, side.glow),
				ColorSequenceKeypoint.new(1, side.hot),
			}),
			Lifetime = NumberRange.new(1.6, 2.8),
			Speed = NumberRange.new(8, 20),
			SpreadAngle = Vector2.new(24, 24),
			Acceleration = Vector3.new(0, 4, 0),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.9, 0.5),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}
		fill(layer, side, Vector3.new(0, -20, -2), Vector3.new(layer.reach * 2, 4, 44), 85, embers)
		if layer.rank >= 3 then
			fill(layer, side, Vector3.new(0, -25, 2), Vector3.new(layer.reach * 2.2, 2, 14), 34, {
				Texture = Kit.FIRE,
				Color = ColorSequence.new(side.glow, side.hot),
				Lifetime = NumberRange.new(0.6, 1.1),
				Speed = NumberRange.new(5, 12),
				Rotation = NumberRange.new(-20, 20),
				Size = NumberSequence.new(5 + layer.power * 6, 2),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
		end
		surround(layer, side, 34, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(side.glow:Lerp(WHITE, 0.4), side.hot),
			Lifetime = NumberRange.new(0.8, 1.6),
			Speed = NumberRange.new(2, 7),
			SpreadAngle = Vector2.new(70, 70),
			Acceleration = Vector3.new(0, 7, 0),
			Size = NumberSequence.new(0.8, 0),
		})
	end,
	tick = function(layer, side)
		-- Lava spits up from below, with rocks in it when it gets serious.
		local x = pickSign(side) * layer.reach * random:NextNumber(0.35, 1)
		local from = Vector3.new(x, -27, random:NextNumber(-4, 16))
		local up = Vector3.new(random:NextNumber(-7, 7), random:NextNumber(24, 40), 0)
		if layer.level > 0.3 and random:NextNumber() < 0.4 then
			local size = Vector3.one * random:NextNumber(0.9, 1.4 + layer.level)
			throw(layer, from, up, 26, 2.8, size, side.hot, Enum.Material.CrackedLava)
		else
			local wide = random:NextNumber(0.4, 0.9)
			local tint = side.hot:Lerp(side.glow, random:NextNumber())
			throw(layer, from, up, 26, 2.8, Vector3.new(wide, wide, wide * 2.4), tint)
		end
		return math.max(1.1 - layer.level * 1.1, 0.16)
	end,
	hit = function(layer, side, power)
		side.spray:Emit(allowed(layer, side, 6 + 34 * layer.power * math.min(power, 1.5)))
		if power >= 1 and layer.rank >= 3 then
			hoop(layer, side.hot, 26 + layer.power * 20, 2.4, 0.02, 0.8)
			for _ = 1, allowed(layer, side, 2 + layer.power * 7) do
				local out = random:NextUnitVector()
				local velocity = Vector3.new(out.X * 34, math.abs(out.Y) * 26 + 10, out.Z * 8)
				local stone = random:NextNumber() < 0.5
				throw(
					layer,
					layer.heart,
					velocity,
					30,
					2.2,
					Vector3.one * random:NextNumber(0.7, 1.7),
					if stone then STONE else side.hot,
					if stone then Enum.Material.Slate else nil
				)
			end
		end
		if power >= 1.8 and layer.rank >= 5 then
			crack(layer, side.hot, if layer.thrift < 1 then 5 else 7, 34 + layer.power * 26)
		end
	end,
	meet = function(layer, side, share)
		-- Comets of fire that all arrive at the same moment.
		local left = math.max(1 - share, 0.2) * MEET
		for _, sign in if side.sign == 0 then { 1, -1 } else { side.sign } do
			local from = Vector3.new(
				sign * layer.reach,
				random:NextNumber(-20, 16),
				random:NextNumber(-8, 14)
			)
			local size = Vector3.new(1.3, 1.3, 5 + layer.power * 5)
			local tint = side.hot:Lerp(side.glow, random:NextNumber())
			throw(layer, from, (layer.heart - from) / left, 0, left, size, tint, nil, true)
		end
	end,
	out = function(layer, side)
		MAGMA.hit(layer, side, 1.6)
		if layer.rank >= 5 then
			crack(layer, side.hot, if layer.thrift < 1 then 5 else 7, 40 + layer.power * 26)
			-- Glowing rocks circle around the creature.
			local rig = Kit.rig(layer.folder)
			local count = allowed(layer, side, 4 + layer.rank)
			for i = 1, count do
				local turn = CFrame.Angles(0, i / count * TAU, 0)
				local at = turn * CFrame.new(0, random:NextNumber(-1.5, 1.5), -12.5)
				local size = Vector3.one * random:NextNumber(0.7, 1.5)
				local lean = CFrame.Angles(i, i * 2, 0)
				if i % 2 == 0 then
					Kit.attach(rig, size, at * lean, side.hot)
				else
					Kit.solid(rig, size, at * lean, side.hot, Enum.Material.CrackedLava)
				end
			end
			layer.orbiters = rig
		end
		if layer.rank >= 4 then
			Score.play("lava", 0.25 + layer.power * 0.3)
		end
	end,
	splash = function(holder, color, count, unit)
		splashDots(holder, color:Lerp(MAGMA.hot :: Color3, 0.4), count * 2, unit, 0.16)
	end,
}

local ELECTRO: Element
ELECTRO = {
	tone = Color3.fromRGB(165, 205, 255),
	hot = Color3.fromRGB(60, 130, 255),
	lampHeight = 18,
	cloudHeight = 25,
	setUp = function(layer, side)
		fill(layer, side, Vector3.new(0, 0, 2), Vector3.new(layer.reach * 2, 40, 40), 80, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(side.glow:Lerp(WHITE, 0.6), side.hot),
			Lifetime = NumberRange.new(0.25, 0.6),
			Speed = NumberRange.new(8, 30),
			SpreadAngle = Vector2.new(180, 180),
			Drag = 5,
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1, 0.5),
				NumberSequenceKeypoint.new(1, 0),
			}),
		})
		surround(layer, side, 30, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(WHITE, side.glow),
			Lifetime = NumberRange.new(0.2, 0.5),
			Speed = NumberRange.new(10, 26),
			SpreadAngle = Vector2.new(180, 180),
			Drag = 6,
			Size = NumberSequence.new(0.9, 0),
		})
	end,
	tick = function(layer, side)
		local width = 0.12 + layer.level * 0.16
		if layer.outAt then
			-- Arcs crawl around the creature.
			local angle = random:NextNumber(0, TAU)
			local far = angle + random:NextNumber(0.6, 1.2)
			local function point(turn: number): Vector3
				local radius = random:NextNumber(9, 11.5)
				local lift = math.sin(turn) * radius * 0.7
				local z = random:NextNumber(-3, 4)
				return layer.heart + Vector3.new(math.cos(turn) * radius, lift, z)
			end
			arc(layer, point(angle), point(far), width, side.glow)
			if layer.rank >= 6 and random:NextNumber() < 0.12 then
				strike(layer, side, 0.5)
			end
		else
			local x = pickSign(side) * layer.reach * random:NextNumber(0.55, 1)
			local from = Vector3.new(x, random:NextNumber(-20, 22), random:NextNumber(-4, 16))
			local way = random:NextUnitVector() * (8 + layer.level * 12)
			arc(layer, from, from + way, width, side.glow)
			if layer.level > 0.35 and random:NextNumber() < layer.level * 0.25 then
				strike(layer, side, layer.level * 0.7)
			end
		end
		return math.max(0.95 - layer.level * 0.95, 0.13)
	end,
	hit = function(layer, side, power)
		side.spray:Emit(allowed(layer, side, 6 + 34 * layer.power * math.min(power, 1.5)))
		if layer.rank >= 3 then
			strike(layer, side, layer.power)
		end
		if power >= 1 and layer.rank >= 3 then
			hoop(layer, side.glow, 30 + layer.power * 22, 0.9, 0.05, 0.6)
			for i = 1, allowed(layer, side, 1 + layer.power * 5) do
				local angle = i * 2.4 + layer.time
				local far = Vector3.new(math.cos(angle), math.sin(angle), 0.1) * 26
				arc(layer, layer.heart, layer.heart + far, 0.24, side.glow)
			end
		end
	end,
	meet = function(layer, side, share)
		-- Lightning eats its way from the edge to the middle.
		for _, sign in if side.sign == 0 then { 1, -1 } else { side.sign } do
			local from = Vector3.new(sign * layer.reach, random:NextNumber(-10, 18), 2)
			local to = from:Lerp(layer.heart, math.min(share + 0.25, 1))
			arc(layer, from, to, 0.25 + layer.power * 0.35, side.glow)
		end
	end,
	out = function(layer, side)
		ELECTRO.hit(layer, side, 1.6)
		if layer.rank >= 4 then
			Score.play("thunder", 0.25 + layer.power * 0.35)
		end
	end,
	splash = function(holder, color, count, unit)
		-- Jagged lines out of the middle.
		for i = 1, math.max(count // 3, 3) do
			local angle = i * 2.4 + random:NextNumber(0, 1)
			local last = Vector2.zero
			for _ = 1, 4 do
				angle += random:NextNumber(-0.9, 0.9)
				local point = last
					+ Vector2.new(math.cos(angle), math.sin(angle))
						* unit
						* random:NextNumber(0.05, 0.12)
				local middle, way = (last + point) / 2, point - last
				local thick = unit * 0.007
				local line = onScreen(
					holder,
					color:Lerp(WHITE, 0.5),
					Vector2.new(way.Magnitude + thick, thick),
					false
				)
				line.Position = UDim2.new(0.5, middle.X, 0.4, middle.Y)
				line.Rotation = math.deg(math.atan2(way.Y, way.X))
				TweenService:Create(
					line,
					TweenInfo.new(random:NextNumber(0.25, 0.5)),
					{ BackgroundTransparency = 1 }
				):Play()
				last = point
			end
		end
		splashDots(holder, color, count // 2, unit, 0)
	end,
}

-- Something hard flies out of the middle and falls, with a ring behind it.
local function scatter(
	layer: Layer,
	side: Side,
	power: number,
	count: number,
	make: (i: number) -> (Vector3, Color3, Enum.Material?)
)
	side.spray:Emit(allowed(layer, side, 6 + 34 * layer.power * math.min(power, 1.5)))
	if power < 1 or layer.rank < 3 then
		return
	end
	hoop(layer, side.glow, 28 + layer.power * 22, 1.6, 0.04, 0.75)
	for i = 1, allowed(layer, side, count) do
		local out = random:NextUnitVector()
		local velocity = Vector3.new(out.X * 38, math.abs(out.Y) * 26 + 6, out.Z * 8)
		local size, color, material = make(i)
		throw(layer, layer.heart, velocity, 26, 2.2, size, color, material)
	end
end

local FROST: Element
FROST = {
	tone = Color3.fromRGB(190, 228, 255),
	hot = Color3.fromRGB(70, 160, 255),
	lampHeight = 16,
	cloudHeight = -24,
	setUp = function(layer, side)
		-- A blizzard from one side, and calm flakes around the creature.
		fill(layer, side, Vector3.new(0, 10, 0), Vector3.new(layer.reach * 2.2, 44, 40), 130, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(WHITE, side.glow),
			Lifetime = NumberRange.new(1.2, 2.2),
			Speed = NumberRange.new(2, 6),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(16, -11, 0),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.2, 0.8, 0.4),
				NumberSequenceKeypoint.new(1, 0.2),
			}),
		})
		surround(layer, side, 34, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(WHITE, side.hot),
			Lifetime = NumberRange.new(1, 2),
			Speed = NumberRange.new(1, 4),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, -4, 0),
			Size = NumberSequence.new(1, 0),
		})
	end,
	tick = function(layer, side)
		-- Splinters of ice race through the picture.
		local sign = pickSign(side)
		local from = Vector3.new(
			sign * layer.reach * 1.15,
			random:NextNumber(4, 30),
			random:NextNumber(2, 24)
		)
		local way = Vector3.new(-sign * random:NextNumber(30, 60), random:NextNumber(-34, -14), 0)
		local wide = random:NextNumber(0.3, 0.8)
		local shiny = random:NextNumber() < 0.5
		throw(
			layer,
			from,
			way,
			0,
			1.6,
			Vector3.new(wide, wide, wide * 6),
			side.glow:Lerp(WHITE, 0.3),
			if shiny then nil else Enum.Material.Ice
		)
		return math.max(0.9 - layer.level * 0.85, 0.12)
	end,
	hit = function(layer, side, power)
		scatter(layer, side, power, 3 + layer.power * 10, function(i)
			local wide = random:NextNumber(0.4, 1)
			local tint = side.glow:Lerp(WHITE, random:NextNumber(0, 0.5))
			local material = if i % 2 == 0 then Enum.Material.Ice else nil
			return Vector3.new(wide, wide, wide * 3.4), tint, material
		end)
		if power >= 1.8 and layer.rank >= 5 then
			crack(layer, side.glow, if layer.thrift < 1 then 6 else 9, 34 + layer.power * 26)
		end
	end,
	meet = MAGMA.meet,
	out = function(layer, side)
		FROST.hit(layer, side, 2)
		if layer.rank >= 5 then
			-- A crown of crystals circles around the creature.
			local rig = Kit.rig(layer.folder)
			local count = allowed(layer, side, 6 + layer.rank)
			for i = 1, count do
				local at = CFrame.Angles(0, i / count * TAU, 0)
					* CFrame.new(0, random:NextNumber(-1, 1), -12.5)
					* CFrame.Angles(random:NextNumber(-0.4, 0.4), 0.78, 0)
				local size = Vector3.new(0.5, random:NextNumber(1, 2.2), 0.5)
				if i % 2 == 0 then
					Kit.attach(rig, size, at, side.hot)
				else
					Kit.solid(rig, size, at, side.glow:Lerp(WHITE, 0.4), Enum.Material.Ice)
				end
			end
			layer.orbiters = rig
		end
		if layer.rank >= 4 then
			Score.play("ice", 0.3 + layer.power * 0.4)
		end
	end,
	splash = function(holder, color, count, unit)
		splashDots(holder, color:Lerp(WHITE, 0.4), count * 2, unit, -0.1)
	end,
}

local SANDSTORM: Element
SANDSTORM = {
	tone = Color3.fromRGB(255, 226, 170),
	hot = Color3.fromRGB(255, 170, 40),
	lampHeight = 16,
	cloudHeight = -22,
	setUp = function(layer, side)
		local gold = Color3.fromRGB(255, 215, 95)
		fill(layer, side, Vector3.new(0, -6, 0), Vector3.new(layer.reach * 2.2, 34, 40), 130, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(gold:Lerp(WHITE, 0.4), side.hot),
			Lifetime = NumberRange.new(0.9, 1.8),
			Speed = NumberRange.new(4, 9),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(-26, 3, 0),
			Size = NumberSequence.new(0.6, 0.1),
		})
		if layer.rank >= 3 then
			fill(layer, side, Vector3.new(0, -20, 14), Vector3.new(layer.reach * 2.4, 6, 14), 16, {
				Texture = Kit.SMOKE,
				LightEmission = 0.4,
				Color = ColorSequence.new(Color3.fromRGB(235, 165, 75)),
				Lifetime = NumberRange.new(1.2, 2),
				Speed = NumberRange.new(1, 4),
				Acceleration = Vector3.new(-18, 0, 0),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-40, 40),
				Size = NumberSequence.new(9, 16),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.3, 0.72),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
		end
		surround(layer, side, 34, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(gold, side.glow),
			Lifetime = NumberRange.new(0.8, 1.6),
			Speed = NumberRange.new(2, 6),
			SpreadAngle = Vector2.new(180, 180),
			Acceleration = Vector3.new(0, 5, 0),
			Size = NumberSequence.new(1, 0),
		})
	end,
	tick = function(layer, side)
		-- Stones and golden grains carried by the storm.
		local from =
			Vector3.new(layer.reach * 1.2, random:NextNumber(-22, 16), random:NextNumber(2, 22))
		local way = Vector3.new(-random:NextNumber(40, 75), random:NextNumber(4, 16), 0)
		local wide = random:NextNumber(0.3, 0.9)
		if random:NextNumber() < 0.45 then
			local stone = Vector3.one * wide * 1.5
			throw(
				layer,
				from,
				way,
				12,
				2,
				stone,
				STONE:Lerp(side.hot, 0.5),
				Enum.Material.Sandstone
			)
		else
			throw(layer, from, way, 12, 2, Vector3.new(wide, wide, wide * 5) * 0.7, side.hot)
		end
		return math.max(0.9 - layer.level * 0.85, 0.12)
	end,
	hit = function(layer, side, power)
		scatter(layer, side, power, 3 + layer.power * 10, function(i)
			local size = Vector3.one * random:NextNumber(0.6, 1.5)
			if i % 3 == 0 then
				return size, side.glow, nil
			elseif i % 3 == 1 then
				return size, side.hot, nil
			end
			return size, Color3.fromRGB(205, 150, 80), Enum.Material.Sandstone
		end)
		if power >= 1.8 and layer.rank >= 5 then
			crack(layer, side.hot, if layer.thrift < 1 then 5 else 8, 34 + layer.power * 26)
		end
	end,
	meet = MAGMA.meet,
	out = function(layer, side)
		SANDSTORM.hit(layer, side, 2)
		if layer.rank >= 5 then
			-- Golden plates like the necklace of a pharaoh, every third one of turquoise.
			local rig = Kit.rig(layer.folder)
			local count = allowed(layer, side, 10 + layer.rank)
			for i = 1, count do
				local at = CFrame.Angles(0, i / count * TAU, 0) * CFrame.new(0, -4, -12.5)
				local size = Vector3.new(0.8, 1.3, 0.3)
				Kit.attach(rig, size, at, if i % 3 == 0 then side.glow else side.hot)
			end
			layer.orbiters = rig
		end
		if layer.rank >= 4 then
			Score.play("sand", 0.3 + layer.power * 0.4)
		end
	end,
	splash = function(holder, color, count, unit)
		splashDots(holder, color:Lerp(SANDSTORM.hot :: Color3, 0.6), count * 2, unit, 0.04)
	end,
}

-- For planets that have no element yet.
local STARDUST: Element
STARDUST = {
	tone = WHITE,
	lampHeight = 12,
	cloudHeight = -25,
	setUp = function(layer, side)
		local dust = {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(WHITE, side.glow),
			Lifetime = NumberRange.new(1.4, 2.6),
			Speed = NumberRange.new(1, 5),
			SpreadAngle = Vector2.new(180, 180),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.4, 0.9, 0.4),
				NumberSequenceKeypoint.new(1, 0),
			}),
		}
		fill(layer, side, Vector3.new(0, 0, 2), Vector3.new(layer.reach * 2, 40, 40), 50, dust)
		surround(layer, side, 24, table.clone(dust))
	end,
	tick = function()
		return 1
	end,
	hit = function(layer, side, power)
		side.spray:Emit(allowed(layer, side, 6 + 30 * layer.power * math.min(power, 1.5)))
		if power >= 1 then
			hoop(layer, side.glow, 26 + layer.power * 20, 1, 0, 0.8)
		end
	end,
	meet = MAGMA.meet,
	out = function(layer, side)
		STARDUST.hit(layer, side, 1.6)
	end,
	splash = function(holder, color, count, unit)
		splashDots(holder, color, count, unit, 0)
	end,
}

---------------------------------------------------------------------------
-- The later planets: each has its own air, things that fly through the picture, and a crown

type Piece = { size: Vector3, color: Color3?, material: Enum.Material? } -- else of the planet
type Nature = {
	tone: Color3,
	hot: Color3,
	texture: string,
	tints: { Color3 }, -- of the air, from and to
	air: Vector3, -- where the wind blows
	grain: number, -- size of the particles
	spin: number, -- degrees per second
	pieces: { Piece },
	gravity: number, -- of the pieces that fly
	falling: Vector3?, -- they fall slanting instead of flying across
	bolts: boolean?,
	crown: { Piece }, -- circles around the creature, by turns
	crownTurn: CFrame,
	cue: string, -- when the creature comes out
	lift: number, -- of the dots in the short version
}

local function natural(nature: Nature): Element
	local own: Element
	local function pick(side: Side, piece: Piece): (Color3, Enum.Material?)
		return piece.color or side.glow, piece.material
	end
	own = {
		tone = nature.tone,
		hot = nature.hot,
		lampHeight = 14,
		cloudHeight = -23,
		setUp = function(layer, side)
			local function air(scale: number): { [string]: any }
				return {
					Texture = nature.texture,
					Color = ColorSequence.new(nature.tints[1], nature.tints[2]),
					Lifetime = NumberRange.new(1.1, 2.2),
					Speed = NumberRange.new(2, 7),
					SpreadAngle = Vector2.new(180, 180),
					Acceleration = nature.air * scale,
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-nature.spin, nature.spin),
					Size = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(0.25, nature.grain, nature.grain * 0.4),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}
			end
			local size = Vector3.new(layer.reach * 2.2, 44, 40)
			local rate = if nature.grain > 3 then 26 else 110
			fill(layer, side, Vector3.new(0, 2, 0), size, rate, air(1))
			surround(layer, side, if nature.grain > 3 then 8 else 34, air(0.2))
		end,
		tick = function(layer, side)
			local piece = nature.pieces[random:NextInteger(1, #nature.pieces)]
			local color, material = pick(side, piece)
			local sign = pickSign(side)
			local depth = random:NextNumber(2, 24)
			local from = Vector3.new(sign * layer.reach * 1.15, random:NextNumber(-18, 14), depth)
			local way = Vector3.new(-sign * random:NextNumber(34, 64), random:NextNumber(8, 20), 0)
			local falling = nature.falling
			if falling then
				from = Vector3.new(random:NextNumber(-1, 1) * layer.reach + 14, 32, depth)
				way = falling * random:NextNumber(0.8, 1.3)
			end
			local size = piece.size * random:NextNumber(0.7, 1.4)
			throw(layer, from, way, nature.gravity, 2, size, color, material)
			if nature.bolts and random:NextNumber() < layer.level * 0.4 then
				strike(layer, side, 0.7)
			end
			return math.max(0.95 - layer.level * 0.85, 0.13)
		end,
		hit = function(layer, side, power)
			scatter(layer, side, power, 3 + layer.power * 10, function(i)
				local piece = nature.pieces[i % #nature.pieces + 1]
				local color, material = pick(side, piece)
				return piece.size, color, material
			end)
			if nature.bolts and power >= 1 then
				strike(layer, side, power)
			end
			if power >= 1.8 and layer.rank >= 5 then
				crack(layer, nature.hot, if layer.thrift < 1 then 5 else 8, 34 + layer.power * 26)
			end
		end,
		meet = MAGMA.meet,
		out = function(layer, side)
			own.hit(layer, side, 2)
			if layer.rank >= 5 then
				local rig = Kit.rig(layer.folder)
				local count = allowed(layer, side, 7 + layer.rank)
				for i = 1, count do
					local piece = nature.crown[i % #nature.crown + 1]
					local color, material = pick(side, piece)
					local at = CFrame.Angles(0, i / count * TAU, 0)
						* CFrame.new(0, i % 2 - 0.5, -12.5)
						* nature.crownTurn
					if material then
						Kit.solid(rig, piece.size, at, color, material)
					else
						Kit.attach(rig, piece.size, at, color)
					end
				end
				layer.orbiters = rig
			end
			if layer.rank >= 4 then
				Score.play(nature.cue, 0.3 + layer.power * 0.4)
			end
		end,
		splash = function(holder, color, count, unit)
			splashDots(holder, color:Lerp(nature.hot, 0.4), count * 2, unit, nature.lift)
		end,
	}
	return own
end

local GOLD, BONE = Color3.fromRGB(255, 200, 60), Color3.fromRGB(236, 222, 190)
local SLATE, METAL, WOOD, PLASTIC =
	Enum.Material.Slate, Enum.Material.Metal, Enum.Material.Wood, Enum.Material.SmoothPlastic
local LEAF = Color3.fromRGB(70, 190, 60)

-- Leaves and blossoms in a warm wind.
local WILDS = natural({
	tone = Color3.fromRGB(206, 255, 190),
	hot = Color3.fromRGB(120, 255, 60),
	texture = Kit.SPARKLE,
	tints = { Color3.fromRGB(240, 255, 150), LEAF },
	air = Vector3.new(9, 4, 0),
	grain = 0.8,
	spin = 60,
	pieces = {
		{ size = Vector3.new(1.6, 0.2, 0.9), color = LEAF, material = Enum.Material.Grass },
		{
			size = Vector3.new(1.3, 0.2, 0.7),
			color = Color3.fromRGB(160, 230, 70),
			material = Enum.Material.Grass,
		},
		{ size = Vector3.new(0.9, 0.3, 0.9), color = Color3.fromRGB(255, 80, 170) },
	},
	gravity = 7,
	crown = {
		{ size = Vector3.new(1.8, 0.3, 1), color = LEAF, material = Enum.Material.Grass },
		{ size = Vector3.new(0.9, 0.9, 0.9), color = Color3.fromRGB(255, 80, 170) },
	},
	crownTurn = CFrame.Angles(0.5, 0.3, 0),
	cue = "roar",
	lift = 0.02,
})

-- Green fog, bats and splinters of pumpkins with will-o'-the-wisps between them.
local HAUNT = natural({
	tone = Color3.fromRGB(226, 255, 200),
	hot = Color3.fromRGB(255, 112, 20),
	texture = Kit.SMOKE,
	tints = { Color3.fromRGB(150, 230, 80), Color3.fromRGB(34, 74, 44) },
	air = Vector3.new(7, 1, 0),
	grain = 6,
	spin = 24,
	pieces = {
		{
			size = Vector3.new(2.8, 0.25, 1.1),
			color = Color3.fromRGB(20, 16, 22),
			material = PLASTIC,
		},
		{ size = Vector3.new(0.5, 0.5, 2.2), color = Color3.fromRGB(166, 255, 58) },
		{
			size = Vector3.new(1.3, 0.8, 1.5),
			color = Color3.fromRGB(236, 112, 24),
			material = PLASTIC,
		},
	},
	gravity = 5,
	crown = {
		{
			size = Vector3.new(1.5, 1.2, 1.5),
			color = Color3.fromRGB(236, 112, 24),
			material = PLASTIC,
		},
		{ size = Vector3.new(0.5, 1.8, 0.5), color = Color3.fromRGB(166, 255, 58) },
	},
	crownTurn = CFrame.Angles(0.2, 0.4, 0.3),
	cue = "bell",
	lift = 0.03,
})

-- Golden light and lightning.
local HEAVEN = natural({
	tone = Color3.fromRGB(255, 246, 206),
	hot = GOLD,
	texture = Kit.SPARKLE,
	tints = { WHITE, GOLD },
	air = Vector3.new(0, 8, 0),
	grain = 0.9,
	spin = 20,
	pieces = {
		{ size = Vector3.new(0.3, 0.3, 3), color = GOLD },
		{
			size = Vector3.new(0.9, 0.9, 1.1),
			color = Color3.fromRGB(240, 236, 226),
			material = Enum.Material.Marble,
		},
	},
	gravity = 6,
	bolts = true,
	crown = {
		{ size = Vector3.new(0.5, 1.9, 0.3), color = GOLD },
		{ size = Vector3.new(0.4, 1.1, 0.3), color = WHITE },
	},
	crownTurn = CFrame.Angles(-0.5, 0, 0),
	cue = "thunder",
	lift = 0.06,
})

-- Sparks of the forge, arrows and splinters of shields.
local FORGE = natural({
	tone = Color3.fromRGB(255, 220, 190),
	hot = Color3.fromRGB(255, 120, 35),
	texture = Kit.SPARKLE,
	tints = { Color3.fromRGB(255, 240, 180), Color3.fromRGB(255, 80, 10) },
	air = Vector3.new(4, 11, 0),
	grain = 0.6,
	spin = 0,
	pieces = {
		{ size = Vector3.new(0.25, 0.25, 4), color = Color3.fromRGB(255, 150, 50) },
		{
			size = Vector3.new(0.25, 0.25, 3.4),
			color = Color3.fromRGB(140, 96, 56),
			material = WOOD,
		},
		{
			size = Vector3.new(1, 0.25, 1.3),
			color = Color3.fromRGB(200, 208, 222),
			material = METAL,
		},
	},
	gravity = 22,
	crown = {
		{
			size = Vector3.new(0.5, 2.6, 0.2),
			color = Color3.fromRGB(215, 222, 235),
			material = METAL,
		},
		{
			size = Vector3.new(1, 1.2, 0.3),
			color = Color3.fromRGB(205, 35, 45),
			material = PLASTIC,
		},
	},
	crownTurn = CFrame.identity,
	cue = "clank",
	lift = 0.05,
})

-- Violet fog that creeps, with black splinters in it.
local GLOOM = natural({
	tone = Color3.fromRGB(222, 190, 255),
	hot = Color3.fromRGB(140, 40, 255),
	texture = Kit.SMOKE,
	tints = { Color3.fromRGB(170, 70, 255), Color3.fromRGB(40, 0, 100) },
	air = Vector3.new(-5, 3, 0),
	grain = 7,
	spin = 50,
	pieces = {
		{ size = Vector3.new(0.5, 0.5, 3), color = Color3.fromRGB(24, 12, 40), material = PLASTIC },
		{ size = Vector3.new(0.3, 0.3, 2), color = Color3.fromRGB(200, 100, 255) },
	},
	gravity = -5,
	crown = {
		{
			size = Vector3.new(0.6, 2.4, 0.6),
			color = Color3.fromRGB(24, 12, 40),
			material = PLASTIC,
		},
		{ size = Vector3.new(0.4, 1.2, 0.4), color = Color3.fromRGB(200, 100, 255) },
	},
	crownTurn = CFrame.Angles(0.5, 0.78, 0),
	cue = "suck",
	lift = -0.03,
})

-- Ash, bones and small meteorites that fall slanting.
local EXTINCTION = natural({
	tone = Color3.fromRGB(255, 218, 178),
	hot = Color3.fromRGB(255, 100, 25),
	texture = Kit.SPARKLE,
	tints = { Color3.fromRGB(255, 220, 130), Color3.fromRGB(255, 60, 0) },
	air = Vector3.new(-10, -8, 0),
	grain = 0.7,
	spin = 0,
	pieces = {
		{ size = Vector3.one * 1.3, color = Color3.fromRGB(255, 120, 30) },
		{ size = Vector3.one * 1.1, color = Color3.fromRGB(78, 58, 50), material = SLATE },
		{ size = Vector3.new(0.5, 0.5, 1.8), color = BONE, material = PLASTIC },
	},
	gravity = 20,
	falling = Vector3.new(-34, -36, 0),
	crown = {
		{ size = Vector3.new(0.7, 1.8, 0.6), color = BONE, material = PLASTIC },
		{ size = Vector3.one * 0.9, color = Color3.fromRGB(255, 120, 30) },
	},
	crownTurn = CFrame.Angles(0.4, 0, 0.2),
	cue = "roar",
	lift = -0.06,
})

-- By planet id.
local ELEMENTS: { [string]: Element } = {
	magma = MAGMA,
	electro = ELECTRO,
	ice = FROST,
	desert = SANDSTORM,
	jungle = WILDS,
	horror = HAUNT,
	olympus = HEAVEN,
	medieval = FORGE,
	shadow = GLOOM,
	dino = EXTINCTION,
}

local function elementOf(planet: string): Element
	return ELEMENTS[planet] or STARDUST
end

---------------------------------------------------------------------------
-- The layer over the scenes

local function buildSide(layer: Layer, theme: Kit.Theme, sign: number, share: number): Side
	local element = elementOf(theme.planet)
	local hot = element.hot or theme.glow
	local centre = Kit.part(layer.folder, Vector3.one * 4, BLACK)
	centre.Transparency = 1
	centre.CFrame = BASE * CFrame.new(layer.heart)
	local lampX = if sign == 0 then 0 else sign * 30
	local side: Side = {
		element = element,
		sign = sign,
		share = share,
		glow = theme.glow,
		hot = hot,
		sources = {},
		spray = Kit.emitter(centre, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(theme.glow:Lerp(WHITE, 0.5), hot),
			Rate = 0,
			Lifetime = NumberRange.new(0.6, 1.3),
			Speed = NumberRange.new(20, 60),
			SpreadAngle = Vector2.new(180, 180),
			Drag = 2,
			Acceleration = if element == MAGMA then Vector3.new(0, -16, 0) else Vector3.zero,
			Size = NumberSequence.new(1.5, 0),
		}),
		light = Kit.lamp(
			layer.folder,
			Vector3.new(lampX, element.lampHeight, -24),
			theme.glow:Lerp(hot, 0.4),
			60,
			0
		),
		nextTick = random:NextNumber(0, 0.3),
		boost = 0,
	}
	element.setUp(layer, side)
	if layer.rank >= 5 then
		-- Glowing haze: heat from below or a charged sky.
		local size = Vector3.new(layer.reach * 2.4, 2, 10)
		fill(layer, side, Vector3.new(0, element.cloudHeight, 20), size, 9, {
			Texture = Kit.SMOKE,
			Color = ColorSequence.new(hot),
			Lifetime = NumberRange.new(1.8, 2.8),
			Speed = NumberRange.new(0, 2),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-12, 12),
			Size = NumberSequence.new(18, 26),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.3, 0.8),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
	end
	return side
end

-- Half of the visible width at the middle of the stage, see the camera in FusionShow.
local function visibleReach(): number
	local shape = Workspace.CurrentCamera.ViewportSize
	local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
	local width = -Kit.EYE.Z * back * math.tan(math.rad(30)) * shape.X / math.max(shape.Y, 1)
	return math.clamp(width, 18, 48)
end

-- Destroying the stage is enough to end it: it has no connections of its own.
function Elements.attach(stage: Stage, rank: number): Handle
	local folder = Instance.new("Folder")
	folder.Name = "Elements"
	folder.Parent = stage.home
	local layer: Layer = {
		stage = stage,
		folder = folder,
		rank = rank,
		power = POWER[rank],
		thrift = if UserInputService.TouchEnabled then 0.6 else 1,
		reach = visibleReach(),
		time = 0,
		level = 0,
		heart = Vector3.zero,
		sides = {},
		flyers = {},
		hoops = {},
		cracks = {},
		crackedAt = 0,
		hitAt = -10,
		hitPower = 0,
		boltAt = -10,
		nextMeet = 0,
	}
	local a, b = stage.themes[1], stage.themes[2]
	local tone = elementOf(a.planet).tone
	if a.planet == b.planet then
		table.insert(layer.sides, buildSide(layer, a, 0, 1))
	else
		-- +X is on the left of the screen.
		table.insert(layer.sides, buildSide(layer, a, 1, 0.6))
		table.insert(layer.sides, buildSide(layer, b, -1, 0.6))
		tone = tone:Lerp(elementOf(b.planet).tone, 0.5)
	end

	stage.cue = function(cue, power)
		if cue == "out" then
			layer.outAt = layer.time
			layer.metAt = nil
			for _, side in layer.sides do
				side.boost = 1.5
				side.nextTick = layer.time
				side.element.out(layer, side)
			end
			return
		end
		-- The result hits as well, but "out" has already answered that.
		local close = layer.time - layer.hitAt < HIT_GAP and power <= layer.hitPower + 0.5
		if stage.calm or power < LEAST_HIT or close or layer.metAt or layer.outAt then
			return
		end
		layer.hitAt, layer.hitPower = layer.time, power
		for _, side in layer.sides do
			side.boost = math.max(side.boost, math.min(power, 1.5))
			side.element.hit(layer, side, power)
		end
	end

	local nextRates = 0
	local function step(passed: number, build: number)
		layer.time += passed
		local time = layer.time
		if layer.outAt then
			-- A last outburst, then calm enough to see the creature.
			layer.level = layer.power * (0.45 + 0.55 * math.exp(-1.1 * (time - layer.outAt)))
		else
			layer.level = layer.power * (0.35 + 0.65 * build ^ 1.5)
		end

		if stage.calm then
			layer.level = 0 -- the scenes in space have effects of their own
		end
		local metAt = layer.metAt
		if metAt and time >= layer.nextMeet and time - metAt < MEET then
			layer.nextMeet = time + MEET_STEP
			for _, side in layer.sides do
				side.element.meet(layer, side, (time - metAt) / MEET)
			end
		end
		for _, side in layer.sides do
			if time >= side.nextTick and not stage.calm and (not metAt or time - metAt > MEET) then
				side.nextTick = time + side.element.tick(layer, side) / (0.5 + side.share / 2)
			end
			side.boost *= math.exp(-4 * passed)
			local breath = 0.85 + 0.15 * math.sin(time * 5 + side.sign)
			side.light.Brightness = (layer.level * 2.2 * breath + side.boost * 2)
				* side.share
				* (if stage.ground then 0.3 else 1) -- white walls are close there
		end
		if time >= nextRates then
			nextRates = time + 0.1
			for _, side in layer.sides do
				for _, source in side.sources do
					local on = not source.result or layer.outAt ~= nil
					local budget = layer.level * side.share * layer.thrift
					source.emitter.Rate = if on then source.rate * budget else 0
				end
			end
		end
		local depth = (0.12 + layer.level * 0.4) * (if layer.outAt then 0.5 else 1)
		stage.tone.TintColor = WHITE:Lerp(tone, depth)
		moveFlyers(layer)
		moveHoops(layer)
		moveCracks(layer)
		if layer.orbiters then
			layer.orbiters.hub.CFrame = BASE
				* CFrame.new(layer.heart)
				* CFrame.Angles(math.rad(-14), 0, math.rad(10))
				* CFrame.Angles(0, time * 1.1, 0)
		end
	end

	local function meet()
		layer.heart = Elements.CREATURE
		layer.metAt = layer.time
		for _, side in layer.sides do
			local centre = side.spray.Parent
			if centre and centre:IsA("BasePart") then
				centre.CFrame = BASE * CFrame.new(layer.heart)
			end
		end
	end

	return { folder = folder, step = step, meet = meet }
end

-- The short version: when the sparks of both parents meet above the running game.
function Elements.splash(root: Frame, themes: { Kit.Theme }, rank: number)
	local holder = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		Parent = root,
	})
	local unit = math.min(root.AbsoluteSize.X, root.AbsoluteSize.Y)
	local planets: { [string]: Kit.Theme } = {}
	for _, theme in themes do
		planets[theme.planet] = theme
	end
	local power = POWER[rank]
	for planet, theme in planets do
		elementOf(planet).splash(holder, theme.glow, math.round(8 + power * 14), unit)
	end
	for planet in planets do
		if planet == "electro" then
			Score.play("thunder", 0.12 + power * 0.12)
		elseif planet == "magma" then
			Score.play("lava", 0.12 + power * 0.12)
		elseif planet == "olympus" then
			Score.play("thunder", 0.1 + power * 0.1)
		end
	end
	task.delay(0.95, holder.Destroy, holder)
end

return Elements
