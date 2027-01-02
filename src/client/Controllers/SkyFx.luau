--!strict
-- Life in space: twinkling stars, comets, shooting stars, ships, turning planets and asteroids.
-- Pure decoration, so it runs on the client only. What flies when is derived from the server
-- clock, so all players see the same comet without any network traffic.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
local Air = require(script.Parent.Parent.Air)
local Glow = require(script.Parent.Parent.Ufo.Glow)
local SkyArt = require(script.Parent.Parent.SkyArt)

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local STAR_COUNT = 340
local GLINT_COUNT = 52 -- the brightest stars also flash as a cross
-- Devices on a low setting do not draw further than about 1400.
local STAR_DISTANCE = 1380
local STAR_GROUPS = 5 -- every frame updates one group
local PICTURE_DISTANCE = 1340 -- of the painted stars, a little in front of the others
local PIXELS_PER_STUD = 0.6
local PICTURE_BRIGHTNESS = 2.2
local DOME_STEP = 25 -- the stars follow the camera in steps of this size
local BACKDROP_RANGE = 1500

local STAR_COLORS = {
	Color3.fromRGB(190, 215, 255),
	Color3.fromRGB(80, 200, 255),
	Color3.fromRGB(170, 110, 255),
	Color3.fromRGB(255, 215, 130),
}
-- Colours of the head and the gas tail; the dust tail is always warm.
local COMET_COLORS = {
	Color3.fromRGB(40, 170, 255),
	Color3.fromRGB(150, 60, 255),
	Color3.fromRGB(40, 235, 130),
	Color3.fromRGB(255, 70, 170),
	Color3.fromRGB(255, 140, 30),
}
local DUST = Color3.fromRGB(255, 200, 120)
local NEBULA_COLORS = {
	Color3.fromRGB(120, 40, 255),
	Color3.fromRGB(255, 50, 170),
	Color3.fromRGB(30, 120, 255),
}
local NEBULA_CLOUDS = 44
local NEBULA_DISTANCE = 1300
-- During the UFO event stars and clouds turn greenish by this share, and the clouds shine more.
local GREEN_STARS, GREEN_CLOUDS, GREEN_SHINE = 0.5, 0.68, 0.7
-- Green clouds of the event. Much closer than the band, because weak devices do not draw that far.
local AURORA_CLOUDS, AURORA_DISTANCE = 40, 520
local AURORA_ALPHA, AURORA_SHINE = 0.48, 1.8
local AURORA_GREEN = Color3.fromRGB(40, 220, 90)
local CLOUD = "rbxasset://textures/particles/smoke_main.dds"

type Star = {
	part: Part,
	color: Color3,
	cross: { Part }, -- empty for ordinary stars
	direction: Vector3,
	size: number,
	speed: number,
	phase: number,
}
-- Something on its way across the sky; `move` gets the progress from 0 to 1.
type Flyer = { root: Instance, born: number, seconds: number, move: (number, number) -> () }
type Turner = { part: BasePart, rest: CFrame, centre: Vector3, axis: Vector3, speed: number }
type Cloud = { beam: Beam, color: Color3 }
type Tail = { back: Attachment, beam: Beam }

local SkyFx = {}

local folder = Instance.new("Folder")
local stars: { Star } = {}
local starFolder: Folder
-- Painted pieces of the sky; they hang in the folder of the stars.
local pictures: { { part: Part, offset: CFrame } } = {}
local flyers: { Flyer } = {}
local turners: { Turner } = {}
local domeCentre = Vector3.new(math.huge, 0, 0)
local group = 0
local nebula: Part
local clouds: { Cloud } = {}
local aurora: Part
local auroraBeams: { Beam } = {}
local green = 0 -- share of the UFO event

local function newPart(
	parent: Instance,
	size: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Material = material or Enum.Material.Neon
	part.Color = color
	part.Size = size
	part.Parent = parent
	return part
end

---------------------------------------------------------------------------
-- Stars

local function buildStars()
	local random = Random.new(7)
	local sky = Instance.new("Folder")
	sky.Name = "Stars"
	for i = 1, STAR_COUNT do
		local direction = random:NextUnitVector()
		direction = Vector3.new(direction.X, math.abs(direction.Y) * 0.9 + 0.02, direction.Z).Unit
		local bright = i <= GLINT_COUNT
		local size = if bright then random:NextNumber(11, 14) else random:NextNumber(4, 9)
		local color = STAR_COLORS[random:NextInteger(1, #STAR_COLORS)]
		local part = newPart(sky, Vector3.one * size, color)
		part.Shape = Enum.PartType.Ball
		local star: Star = {
			part = part,
			color = color,
			cross = {},
			direction = direction,
			size = size,
			speed = random:NextNumber(1.2, 3.6),
			phase = random:NextNumber(0, math.pi * 2),
		}
		if bright then
			for _ = 1, 2 do
				table.insert(star.cross, newPart(sky, Vector3.one, color:Lerp(WHITE, 0.4)))
			end
		end
		table.insert(stars, star)
	end
	sky.Parent = folder
	starFolder = sky
end

-- `across` and `up` in degrees say where it hangs, `roll` turns it in its own plane.
local function hang(
	art: Content,
	size: Vector2,
	across: number,
	up: number,
	roll: number,
	dim: number?
)
	local part = newPart(starFolder, Vector3.new(size.X, size.Y, 1), WHITE)
	part.Name = "Picture"
	part.Transparency = 1
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Back -- looks at the camera in the middle
	surface.LightInfluence = 0
	surface.Brightness = PICTURE_BRIGHTNESS
	surface.MaxDistance = math.huge
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = PIXELS_PER_STUD
	local label = Instance.new("ImageLabel")
	label.BackgroundTransparency = 1
	label.ImageContent = art
	label.ImageTransparency = dim or 0
	label.Size = UDim2.fromScale(1, 1)
	label.Parent = surface
	surface.Parent = part
	local offset = CFrame.Angles(0, math.rad(across), 0)
		* CFrame.Angles(math.rad(up), 0, 0)
		* CFrame.new(0, 0, -PICTURE_DISTANCE)
		* CFrame.Angles(0, 0, math.rad(roll))
	part.CFrame = nebula.CFrame * offset
	table.insert(pictures, { part = part, offset = offset })
end

-- Yields while the pictures are painted.
local function buildPictures()
	local field = SkyArt.paint("Field")
	if field then
		for i = 1, 8 do
			hang(field, Vector2.one * 1020, i * 45, 24, i % 4 * 90)
		end
		for i = 1, 4 do
			hang(field, Vector2.one * 1020, i * 90 + 20, 64, i * 90 + 45)
		end
	end
	local way = SkyArt.paint("MilkyWay")
	if way then
		-- An arc from one side of the horizon over the top to the other one.
		for i = -2, 2 do
			local along = CFrame.Angles(0, math.rad(40), 0)
				* CFrame.Angles(0, 0, math.rad(-38))
				* CFrame.Angles(0, math.rad(i * 33), 0)
				* CFrame.Angles(math.rad(8), 0, 0)
			hang(way, Vector2.new(1060, 530), 0, 0, if i % 2 == 0 then 0 else 180)
			local last = pictures[#pictures]
			last.offset = along * CFrame.new(0, 0, -PICTURE_DISTANCE) * last.offset.Rotation
			last.part.CFrame = nebula.CFrame * last.offset
		end
	end
	local galaxy = SkyArt.paint("Galaxy")
	if galaxy then
		hang(galaxy, Vector2.new(500, 330), 200, 30, 24)
		hang(galaxy, Vector2.new(270, 245), 318, 40, -40)
		hang(galaxy, Vector2.new(210, 105), 120, 48, 60, 0.15)
	end
end

-- Band of glowing clouds around the horizon. It moves with the stars.
local function buildNebula()
	local random = Random.new(3)
	nebula = newPart(folder, Vector3.one, WHITE)
	nebula.Name = "Nebula"
	nebula.Transparency = 1
	nebula.CFrame = CFrame.identity
	for i = 1, NEBULA_CLOUDS do
		local turn = i / NEBULA_CLOUDS * math.pi * 2
		local angle = turn + random:NextNumber(-0.08, 0.08)
		local height = 330 + math.sin(turn * 2) * 220 + random:NextNumber(-110, 110)
		local middle = Vector3.new(math.cos(angle), 0, math.sin(angle)) * NEBULA_DISTANCE
			+ Vector3.yAxis * height
		local size = random:NextNumber(520, 980)
		local way = random:NextUnitVector() * size / 2
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Position, to.Position = middle - way, middle + way
		from.Parent, to.Parent = nebula, nebula
		local cloud = Instance.new("Beam")
		cloud.Attachment0, cloud.Attachment1 = from, to
		cloud.Width0, cloud.Width1 = size, size
		cloud.FaceCamera = true
		cloud.Segments = 1
		cloud.Texture = CLOUD
		cloud.TextureSpeed = 0
		cloud.LightEmission = 1
		cloud.LightInfluence = 0
		cloud.Transparency = NumberSequence.new(random:NextNumber(0.6, 0.78))
		-- Neighbours share a colour, so the band changes slowly from violet to pink and blue.
		local step = (i - 1) / NEBULA_CLOUDS * #NEBULA_COLORS * 2
		local first = NEBULA_COLORS[math.floor(step) % #NEBULA_COLORS + 1]
		local second = NEBULA_COLORS[(math.floor(step) + 1) % #NEBULA_COLORS + 1]
		local color = first:Lerp(second, step % 1)
		cloud.Color = ColorSequence.new(color)
		cloud.Parent = nebula
		table.insert(clouds, { beam = cloud, color = color })
	end
end

local function buildAurora()
	local random = Random.new(5)
	aurora = newPart(folder, Vector3.one, WHITE)
	aurora.Name = "Aurora"
	aurora.Transparency = 1
	for i = 1, AURORA_CLOUDS do
		local angle = i / AURORA_CLOUDS * math.pi * 2
		-- Every other cloud belongs to a second, higher ring.
		local height = (if i % 2 == 0 then 150 else 310)
			+ math.sin(angle * 3) * 45
			+ random:NextNumber(-30, 30)
		local middle = Vector3.new(math.cos(angle), 0, math.sin(angle)) * AURORA_DISTANCE
			+ Vector3.yAxis * height
		local size = random:NextNumber(280, 400)
		local way = random:NextUnitVector() * size / 2
		local from, to = Instance.new("Attachment"), Instance.new("Attachment")
		from.Position, to.Position = middle - way, middle + way
		from.Parent, to.Parent = aurora, aurora
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = from, to
		beam.Width0, beam.Width1 = size, size
		beam.FaceCamera = true
		beam.Segments = 1
		beam.Texture = CLOUD
		beam.TextureSpeed = 0
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.Brightness = AURORA_SHINE
		beam.Color = ColorSequence.new(Config.UFO_COLOR:Lerp(AURORA_GREEN, 0.7))
		beam.Enabled = false
		beam.Parent = aurora
		table.insert(auroraBeams, beam)
	end
end

local function paintNebula()
	local amount = Glow.amount()
	if amount == green then
		return
	end
	green = amount
	for _, cloud in clouds do
		local color = cloud.color:Lerp(Config.UFO_COLOR, GREEN_CLOUDS * green)
		cloud.beam.Color = ColorSequence.new(color)
		cloud.beam.Brightness = 1 + GREEN_SHINE * green
	end
	for _, beam in auroraBeams do
		beam.Enabled = green > 0
		beam.Transparency = NumberSequence.new(1 - (1 - AURORA_ALPHA) * green)
	end
end

local function twinkle(eye: Vector3, time: number)
	-- Far away, a step of the camera is invisible; moving all stars every frame is not needed.
	if (eye - domeCentre).Magnitude > DOME_STEP then
		domeCentre = eye
		nebula.CFrame = CFrame.new(eye)
		aurora.CFrame = nebula.CFrame
		for _, picture in pictures do
			picture.part.CFrame = nebula.CFrame * picture.offset
		end
		for _, star in stars do
			local at = CFrame.lookAt(eye + star.direction * STAR_DISTANCE, eye)
			star.part.CFrame = at
			for _, ray in star.cross do
				ray.CFrame = at
			end
		end
	end

	local day = Air.isDay()
	if day == (starFolder.Parent ~= nil) then
		starFolder.Parent = if day then nil else folder
	end
	if day then
		return
	end

	group = (group + 1) % STAR_GROUPS
	for index = group + 1, #stars, STAR_GROUPS do
		local star = stars[index]
		-- Two waves of different length look irregular.
		local wave = math.sin(time * star.speed + star.phase)
			+ math.sin(time * star.speed * 1.7 + star.phase * 3)
		local glow = (wave + 2) / 4 -- 0 to 1
		local color = star.color:Lerp(Config.UFO_COLOR, GREEN_STARS * green)
		star.part.Size = Vector3.one * star.size * (0.45 + glow * 0.75)
		-- Transparent parts are not drawn this far away, so stars get darker instead.
		star.part.Color = BLACK:Lerp(color, 0.15 + glow * 0.85)
		if #star.cross > 0 then
			local flash = glow ^ 3
			local long, thin = star.size * (0.3 + 6.5 * flash), star.size * 0.24
			star.cross[1].Size = Vector3.new(long, thin, thin)
			star.cross[2].Size = Vector3.new(thin, long, thin)
			for _, ray in star.cross do
				ray.Color = BLACK:Lerp(color, math.min(1, flash * 1.5))
			end
		end
	end
end

---------------------------------------------------------------------------
-- Flying things

-- Straight way past the camera: `distance` is the closest point, `reach` half of the length.
local function newPath(
	random: Random,
	eye: Vector3,
	distance: number,
	reach: number,
	lowest: number,
	highest: number
): (Vector3, Vector3)
	local turn = random:NextNumber(0, math.pi * 2)
	local rise = math.rad(random:NextNumber(lowest, highest))
	local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
	local middle = eye + (out * math.cos(rise) + Vector3.yAxis * math.sin(rise)) * distance
	local side = out:Cross(Vector3.yAxis) * (if random:NextNumber() < 0.5 then -1 else 1)
	local way = (side + Vector3.new(0, random:NextNumber(-0.22, 0.04), 0)).Unit * reach
	return middle - way, middle + way
end

-- Glowing tail behind `part`; the caller moves `back`.
local function newTail(
	part: BasePart,
	color: Color3,
	width: number,
	endWidth: number,
	alpha: number
): Tail
	local front, back = Instance.new("Attachment"), Instance.new("Attachment")
	front.Parent, back.Parent = part, part
	local beam = Instance.new("Beam")
	beam.Attachment0, beam.Attachment1 = front, back
	beam.Width0, beam.Width1 = width, endWidth
	beam.FaceCamera = true
	beam.Segments = 16
	beam.LightEmission = 1
	beam.LightInfluence = 0
	beam.Brightness = 2
	beam.Color = ColorSequence.new(color:Lerp(WHITE, 0.6), color)
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, alpha),
		NumberSequenceKeypoint.new(0.4, alpha + (1 - alpha) * 0.45),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.Parent = part
	return { back = back, beam = beam }
end

local function fly(
	root: Instance,
	born: number,
	seconds: number,
	move: (progress: number, time: number) -> ()
)
	root.Parent = folder
	table.insert(flyers, { root = root, born = born, seconds = seconds, move = move })
end

-- Grows at the start and shrinks at the end, so nothing pops in or out.
local function fade(progress: number): number
	return math.clamp(math.min(progress, 1 - progress) * 7, 0, 1)
end

local function spawnComet(random: Random, eye: Vector3, born: number)
	local giant = random:NextNumber() < 0.25
	local distance = random:NextNumber(420, 620)
	local from, to = newPath(random, eye, distance, distance * 1.5, 14, 34)
	local size = if giant then random:NextNumber(26, 32) else random:NextNumber(11, 17)
	local color = COMET_COLORS[random:NextInteger(1, #COMET_COLORS)]
	local length = size * random:NextNumber(13, 17)
	local direction = (to - from).Unit

	local model = Instance.new("Model")
	model.Name = "Comet"
	local head = newPart(model, Vector3.one * size, color:Lerp(WHITE, 0.35))
	head.Shape = Enum.PartType.Ball
	local halo = newPart(model, Vector3.one * size * 1.7, color)
	halo.Shape = Enum.PartType.Ball
	local gas = newTail(head, color, size, size * 3.4, 0.15)
	local core = newTail(head, WHITE, size * 0.6, size * 0.3, 0.05)
	local dust = newTail(head, DUST, size * 0.8, size * 4.2, 0.45)

	-- Glowing chunks that fall behind and tumble around the tail.
	local chunks: { { part: Part, lag: number, phase: number, radius: number } } = {}
	for i = 1, if giant then 12 else 6 do
		local part = newPart(model, Vector3.one, if i % 2 == 0 then DUST else color)
		table.insert(chunks, {
			part = part,
			lag = random:NextNumber(0.08, 0.6) * length,
			phase = random:NextNumber(0, math.pi * 2),
			radius = random:NextNumber(0.5, 1.5) * size,
		})
	end

	local frame = CFrame.lookAt(Vector3.zero, direction)
	local seconds = random:NextNumber(9, 12) * (if giant then 1.3 else 1)
	fly(model, born, seconds, function(progress, time)
		local scale = fade(progress)
		local at = from:Lerp(to, progress)
		head.CFrame = frame + at
		head.Size = Vector3.one * math.max(0.1, size * scale)
		halo.CFrame = head.CFrame
		halo.Size = head.Size * (1.6 + math.sin(time * 5) * 0.12)
		halo.Transparency = 0.72
		gas.back.Position = Vector3.new(0, 0, length * scale)
		core.back.Position = Vector3.new(0, 0, length * 0.55 * scale)
		dust.back.Position = Vector3.new(size * 1.8, size * 2.6, length * 0.8) * scale
		for index, tail in { gas, core, dust } do
			tail.beam.Width0 = size
				* scale
				* (if index == 1 then 1 elseif index == 2 then 0.6 else 0.8)
		end
		for _, chunk in chunks do
			local angle = chunk.phase + time * 1.6
			local offset = Vector3.new(
				math.cos(angle) * chunk.radius,
				math.sin(angle) * chunk.radius,
				chunk.lag * scale
			)
			chunk.part.CFrame = head.CFrame
				* CFrame.new(offset)
				* CFrame.Angles(angle, angle * 2, 0)
			chunk.part.Size = Vector3.one * math.max(0.1, size * 0.14 * scale)
		end
	end)
end

local function spawnStreak(eye: Vector3, born: number, from: Vector3, way: Vector3, color: Color3)
	local head = newPart(folder, Vector3.one * 2.6, color:Lerp(WHITE, 0.6))
	head.Name = "ShootingStar"
	head.Shape = Enum.PartType.Ball
	local length = way.Magnitude * 0.45
	local tail = newTail(head, color, 3, 0.3, 0)
	local frame = CFrame.lookAt(Vector3.zero, way)
	local start = eye + from
	fly(head, born, 1.1, function(progress)
		head.CFrame = frame + (start + way * progress)
		tail.back.Position = Vector3.new(0, 0, length * math.sin(progress * math.pi))
		head.Size = Vector3.one * math.max(0.1, 2.6 * fade(progress))
	end)
end

local function spawnShootingStar(random: Random, eye: Vector3, born: number)
	local from, to = newPath(random, eye, 700, 170, 15, 50)
	local way = to - from - Vector3.new(0, random:NextNumber(40, 130), 0)
	spawnStreak(eye, born, from - eye, way, STAR_COLORS[random:NextInteger(1, 2)])
end

-- Many shooting stars that all come from the same direction.
local function spawnShower(random: Random, eye: Vector3, born: number)
	local turn = random:NextNumber(0, math.pi * 2)
	local out = Vector3.new(math.cos(turn), 0, math.sin(turn))
	local side = out:Cross(Vector3.yAxis)
	local way = (side * 0.8 - Vector3.yAxis * 0.55) * 330
	for i = 1, 34 do
		local from = out * random:NextNumber(550, 750)
			+ side * random:NextNumber(-650, 450)
			+ Vector3.yAxis * random:NextNumber(260, 480)
		local color = COMET_COLORS[random:NextInteger(1, #COMET_COLORS)]
		spawnStreak(eye, born + i * 0.27 + random:NextNumber(0, 0.2), from, way, color)
	end
end

-- Three small ships in a wedge, with long engine flames.
local function spawnConvoy(random: Random, eye: Vector3, born: number)
	local from, to = newPath(random, eye, 200, 460, 22, 34)
	local color = COMET_COLORS[random:NextInteger(1, #COMET_COLORS)]
	local frame = CFrame.lookAt(Vector3.zero, to - from)
	local steel, dark = Color3.fromRGB(190, 198, 220), Color3.fromRGB(60, 66, 96)
	local convoy = Instance.new("Model")
	convoy.Name = "Convoy"
	local ships: { { model: Model, offset: Vector3, flames: { Tail } } } = {}
	for _, offset in { Vector3.zero, Vector3.new(-34, 8, 44), Vector3.new(34, -6, 44) } do
		local ship = Instance.new("Model")
		ship.WorldPivot = CFrame.identity
		local metal = Enum.Material.Metal
		local function piece(
			size: Vector3,
			at: CFrame,
			tint: Color3,
			material: Enum.Material?
		): Part
			local part = newPart(ship, size, tint, material)
			part.CFrame = at
			return part
		end
		piece(Vector3.new(4, 3, 17), CFrame.identity, steel, metal)
		piece(Vector3.new(2.6, 2, 6), CFrame.new(0, 0, -11), steel, metal)
		piece(Vector3.new(2.4, 1.6, 4), CFrame.new(0, 1.9, -5), color)
		piece(Vector3.new(0.6, 5, 5), CFrame.new(0, 3.5, 6), dark, metal)
		local flames: { Tail } = {}
		for _, side in { -1, 1 } do
			local wing = CFrame.new(side * 5.5, 0, 4) * CFrame.Angles(0, side * -0.5, side * -0.12)
			piece(Vector3.new(9, 0.6, 5), wing, dark, metal)
			piece(Vector3.new(0.5, 0.8, 7), CFrame.new(side * 9.6, -0.5, 6), color)
			local engine = piece(Vector3.new(2, 2, 3), CFrame.new(side * 3, 0, 9), color)
			table.insert(flames, newTail(engine, color, 2.6, 0.4, 0))
		end
		ship:ScaleTo(1.7)
		ship.Parent = convoy
		table.insert(ships, { model = ship, offset = offset, flames = flames })
	end
	fly(convoy, born, 13, function(progress, time)
		local at = frame + from:Lerp(to, progress)
		for index, ship in ships do
			local sway = math.sin(time * 1.3 + index * 2)
			ship.model:PivotTo(
				at
					* CFrame.new(ship.offset + Vector3.new(0, sway * 2, 0))
					* CFrame.Angles(0, 0, sway * 0.2)
			)
			for _, flame in ship.flames do
				flame.back.Position = Vector3.new(0, 0, 26 + math.sin(time * 30 + index) * 4)
			end
		end
	end)
end

-- Flying saucer: hovers past, wobbles and blinks.
local function spawnSaucer(random: Random, eye: Vector3, born: number)
	local from, to = newPath(random, eye, 190, 420, 22, 34)
	local model = Instance.new("Model")
	model.Name = "Saucer"
	model.WorldPivot = CFrame.identity
	local function disc(radius: number, height: number, y: number, tint: Color3, glowing: boolean)
		local size = Vector3.new(height, radius * 2, radius * 2)
		local part = newPart(model, size, tint, if glowing then nil else Enum.Material.Metal)
		part.Shape = Enum.PartType.Cylinder
		part.CFrame = CFrame.new(0, y, 0) * CFrame.Angles(0, 0, math.rad(90))
	end
	disc(14, 2, 0, Color3.fromRGB(150, 158, 190), false)
	disc(10, 2, 1.8, Color3.fromRGB(190, 198, 220), false)
	disc(9, 1.6, -1.6, Color3.fromRGB(60, 66, 96), false)
	disc(5, 0.6, -2.6, Color3.fromRGB(40, 235, 130), true)
	local dome = newPart(model, Vector3.one * 11, Color3.fromRGB(80, 200, 255), Enum.Material.Glass)
	dome.Shape = Enum.PartType.Ball
	dome.Transparency = 0.35
	dome.CFrame = CFrame.new(0, 3, 0)
	local lamps: { Part } = {}
	for i = 1, 10 do
		local lamp = newPart(model, Vector3.one * 2.2, WHITE)
		lamp.Shape = Enum.PartType.Ball
		lamp.CFrame = CFrame.Angles(0, i / 10 * math.pi * 2, 0) * CFrame.new(0, 0, -13.6)
		table.insert(lamps, lamp)
	end
	fly(model, born, 15, function(progress, time)
		-- Slows down in the middle, as if it looked at the station.
		local eased = progress + math.sin(progress * math.pi * 2) / (math.pi * 2) * 0.7
		local at = from:Lerp(to, eased) + Vector3.new(0, math.sin(time * 2) * 6, 0)
		model:PivotTo(
			CFrame.new(at)
				* CFrame.Angles(math.sin(time * 1.7) * 0.2, time * 1.5, math.cos(time * 1.7) * 0.2)
		)
		for index, lamp in lamps do
			local color = COMET_COLORS[(index + math.floor(time * 6)) % #COMET_COLORS + 1]
			if lamp.Color ~= color then
				lamp.Color = color
			end
		end
	end)
end

type Event = {
	period: number, -- seconds between two starts
	offset: number,
	latest: number, -- players who join later than this after the start miss it
	spawn: (Random, Vector3, number) -> (),
	last: number,
}
local events: { Event } = {
	{ period = 14, offset = 0, latest = 6, spawn = spawnComet, last = 0 },
	{ period = 3.2, offset = 1, latest = 0.5, spawn = spawnShootingStar, last = 0 },
	{ period = 80, offset = 37, latest = 3, spawn = spawnShower, last = 0 },
	{ period = 55, offset = 9, latest = 5, spawn = spawnConvoy, last = 0 },
	{ period = 95, offset = 62, latest = 5, spawn = spawnSaucer, last = 0 },
}

local function startEvents(eye: Vector3, now: number)
	for index, event in events do
		local slot = (now - event.offset) // event.period
		if slot ~= event.last then
			event.last = slot
			local born = slot * event.period + event.offset
			if now - born <= event.latest then
				event.spawn(Random.new(slot * #events + index), eye, born)
			end
		end
	end
end

local function moveFlyers(now: number)
	for index = #flyers, 1, -1 do
		local flyer = flyers[index]
		local progress = (now - flyer.born) / flyer.seconds
		if progress >= 1 then
			flyer.root:Destroy()
			table.remove(flyers, index)
		else
			-- Shower streaks wait at their start, too small to be seen.
			flyer.move(math.max(0, progress), now % 1000)
		end
	end
end

---------------------------------------------------------------------------
-- Planets and asteroids of the backdrop

local function onBackdropPart(part: Instance)
	if not part:IsA("BasePart") then
		return
	end
	local at = part.Position
	if part.Name == "Planet" then
		local axis = Vector3.new(0.25, 1, 0.1).Unit
		-- Continents turn around the middle of their planet.
		local centre = part:GetAttribute("Centre")
		table.insert(turners, {
			part = part,
			rest = part.CFrame,
			centre = if typeof(centre) == "Vector3" then centre else at,
			axis = axis,
			speed = 0.03,
		})
	elseif part.Name == "Asteroid" then
		-- All rocks of one asteroid share the centre, so they get the same axis and speed.
		local random = Random.new(math.round(at.X * 7 + at.Z * 13))
		table.insert(turners, {
			part = part,
			rest = part.CFrame,
			centre = at,
			axis = random:NextUnitVector(),
			speed = random:NextNumber(0.1, 0.35),
		})
	end
end

local nextTurn = 0
local function turnBackdrop(eye: Vector3, time: number)
	-- They are far away and slow, so 15 steps a second look smooth.
	if eye.Magnitude > BACKDROP_RANGE or os.clock() < nextTurn then
		return
	end
	nextTurn = os.clock() + 1 / 15
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for _, turner in turners do
		local turn = CFrame.fromAxisAngle(turner.axis, time * turner.speed % (math.pi * 2))
		table.insert(parts, turner.part)
		table.insert(places, CFrame.new(turner.centre) * turn * (turner.rest - turner.centre))
	end
	Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
end

local function update()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local eye, now = camera.CFrame.Position, Workspace:GetServerTimeNow()
	paintNebula()
	twinkle(eye, now % 1000)
	startEvents(eye, now)
	moveFlyers(now)
	turnBackdrop(eye, now % 100000)
end

function SkyFx.start()
	folder.Name = "SkyFx"
	buildStars()
	buildNebula()
	buildAurora()
	folder.Parent = Workspace
	RunService.PreRender:Connect(update)
	task.spawn(buildPictures)

	local backdrop = Workspace:WaitForChild("GameWorld"):WaitForChild(Contract.BACKDROP)
	backdrop.ChildAdded:Connect(onBackdropPart)
	for _, part in backdrop:GetChildren() do
		onBackdropPart(part)
	end
end

return SkyFx
