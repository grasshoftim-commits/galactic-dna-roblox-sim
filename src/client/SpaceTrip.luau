--!strict
-- The flight through space, seen only by the traveller. On the way to the electric planet the
-- rocket races past the volcano planet, which erupts right beside it, and dives into the
-- thunderstorm. On the way to the volcano planet it brakes there, and the planets that come
-- later shine in the distance.
-- Built far away from everything else. The rocket hardly moves, the world flies past it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Bolt)
local Planets = require(ReplicatedStorage:WaitForChild("Shared").Planets)
local ShotSound = require(script.Parent.ShotSound)

local BASE = CFrame.new(-9000, 4000, 0) -- the rocket flies to -Z
local WHITE = Color3.new(1, 1, 1)
local BASALT = Color3.fromRGB(74, 48, 50)
local LAVA = Color3.fromRGB(232, 72, 12)
local HOT = Color3.fromRGB(255, 150, 40)
local ARC = Color3.fromRGB(80, 190, 255)
local VIOLET = Color3.fromRGB(150, 80, 255)
local STORM = Color3.fromRGB(34, 46, 118)
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local NEON = Enum.Material.Neon

-- Moments of the trip in seconds, for a trip of ten seconds.
local LENGTH = 10
local PASS = 4.9 -- the big volcano is right beside the rocket
local STORM_FROM = 6.6
-- The same trip with another goal: when things happen on the way.
type Course = { eruption: number, rollFrom: number, rollTo: number }
local COURSES: { [string]: Course } = {
	electro = { eruption = 4.1, rollFrom = 4.75, rollTo = 5.9 },
	magma = { eruption = 7, rollFrom = 2.6, rollTo = 3.8 },
}
local BRAKE_FROM, BRAKE_TO = 6.4, 9.6 -- only in front of the volcano planet

local VOLCANO_RADIUS = 300
local VOLCANO_X = 420
local SPEED = 400 -- of the volcano planet, studs per second
local STORM_RADIUS = 380
-- Roblox does not draw things that are too far away, on phones even earlier than on a computer.
local FARTHEST = 900
local TAG_DISTANCE = 60
local STREAKS, STREAK_SPEED = 54, 620
local ROCKS, ROCK_SPEED = 18, 330

type Streak = { part: Part, x: number, y: number, start: number, speed: number }
type Rock = { parts: { Part }, x: number, y: number, start: number, spin: Vector3 }
type Bomb = { part: Part, born: number, from: Vector3, velocity: Vector3 }
type Key = { at: number, eye: Vector3, look: Vector3 }

export type Trip = {
	goal: string, -- id of the planet it leads to
	travelled: number, -- seconds at full speed
	lastClock: number,
	folder: Folder,
	rocket: Model?,
	rocketPivot: CFrame, -- relative to its upright frame
	plumes: { { part: Part, width: number, length: number } },
	volcano: Model,
	crater: Attachment,
	eruption: { ParticleEmitter },
	storm: Model,
	tag: Part?, -- name of the storm planet, when it is still far away
	streaks: { Streak },
	rocks: { Rock },
	bombs: { Bomb },
	fireLight: PointLight,
	stormLight: PointLight,
	erupted: boolean,
	nextArc: number,
}

local SpaceTrip = {}

local function newPart(
	parent: Instance,
	size: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = material or NEON
	part.Parent = parent
	return part
end

local function sphere(
	parent: Instance,
	size: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local part = newPart(parent, size, color, material)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = part
	return part
end

-- Frame on the surface of a planet: +Y points outwards.
local function onSurface(direction: Vector3, radius: number): CFrame
	local side = if math.abs(direction.Y) > 0.95 then Vector3.xAxis else Vector3.yAxis
	local right = direction:Cross(side).Unit
	return CFrame.fromMatrix(direction * radius, right, direction)
end

-- Glowing line that wanders over the surface.
local function crack(
	parent: Instance,
	random: Random,
	direction: Vector3,
	radius: number,
	width: number,
	color: Color3
)
	local heading = random:NextUnitVector()
	local last = direction
	for step = 1, 6 do
		heading = (heading + random:NextUnitVector() * 0.7).Unit
		local nextDirection = (last + heading * 0.13).Unit
		local a, b = last * radius, nextDirection * radius
		local thin = width * (1 - step * 0.12)
		local bar =
			newPart(parent, Vector3.new(thin, thin * 0.6, (b - a).Magnitude + thin * 0.5), color)
		bar.CFrame = CFrame.lookAt((a + b) / 2, b, (a + b).Unit)
		last = nextDirection
	end
end

local function emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local created = Instance.new("ParticleEmitter")
	for key, value in props do
		(created :: any)[key] = value
	end
	created.Parent = parent
	return created
end

-- Stepped cone with a glowing crater and lava running down.
local function cone(planet: Model, direction: Vector3, radius: number, size: number): CFrame
	local ground = onSurface(direction, radius - size * 0.12)
	for i = 0, 6 do
		local width = size * (1.9 - i * 0.24)
		local disc = newPart(
			planet,
			Vector3.new(size * 0.2, width, width),
			BASALT:Lerp(Color3.new(), 0.1 + i % 2 * 0.15),
			Enum.Material.Basalt
		)
		disc.Shape = Enum.PartType.Cylinder
		disc.CFrame = ground * CFrame.new(0, i * size * 0.17, 0) * CFrame.Angles(0, 0, math.rad(90))
	end
	for i = 1, 5 do
		local turn = ground * CFrame.Angles(0, i / 5 * math.pi * 2, 0)
		local a = turn * Vector3.new(0, size * 1.12, -size * 0.24)
		local b = turn * Vector3.new(size * 0.12, 0, -size * 0.98)
		local stream =
			newPart(planet, Vector3.new(size * 0.1, size * 0.06, (b - a).Magnitude), LAVA)
		stream.CFrame = CFrame.lookAt((a + b) / 2, b)
	end
	local mouth = ground * CFrame.new(0, size * 1.14, 0)
	local crater = newPart(planet, Vector3.new(size * 0.08, size * 0.42, size * 0.42), HOT)
	crater.Shape = Enum.PartType.Cylinder
	crater.CFrame = mouth * CFrame.Angles(0, 0, math.rad(90))
	return mouth
end

local function eruptionEffects(
	attachment: Attachment,
	size: number,
	enabled: boolean
): { ParticleEmitter }
	return {
		emitter(attachment, {
			Enabled = enabled,
			LockedToPart = true,
			Texture = FIRE,
			Rate = 60,
			Lifetime = NumberRange.new(0.8, 1.7),
			Speed = NumberRange.new(size * 0.9, size * 2),
			SpreadAngle = Vector2.new(17, 17),
			Rotation = NumberRange.new(0, 360),
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(size * 0.4, size * 0.1),
			Transparency = NumberSequence.new(0, 1),
			Color = ColorSequence.new(Color3.fromRGB(255, 225, 120), Color3.fromRGB(230, 45, 10)),
		}),
		emitter(attachment, {
			Enabled = enabled,
			LockedToPart = true,
			Texture = SMOKE,
			Rate = 16,
			Lifetime = NumberRange.new(1.8, 3),
			Speed = NumberRange.new(size * 0.6, size * 1.1),
			SpreadAngle = Vector2.new(22, 22),
			Rotation = NumberRange.new(0, 360),
			LightInfluence = 0.3,
			ZOffset = -4,
			Size = NumberSequence.new(size * 0.3, size * 1.1),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.7),
				NumberSequenceKeypoint.new(0.3, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Color = ColorSequence.new(Color3.fromRGB(150, 66, 40), Color3.fromRGB(46, 38, 44)),
		}),
	}
end

local function buildVolcanoPlanet(folder: Folder): (Model, Attachment, { ParticleEmitter })
	local random = Random.new(5)
	local planet = Instance.new("Model")
	planet.Name = "VolcanoPlanet"
	local radius = VOLCANO_RADIUS
	local ball = newPart(planet, Vector3.one * radius * 2, BASALT, Enum.Material.CrackedLava)
	ball.Shape = Enum.PartType.Ball
	planet.PrimaryPart = ball
	-- Glowing air around it.
	local air = newPart(planet, Vector3.one * radius * 2.09, LAVA, Enum.Material.ForceField)
	air.Shape = Enum.PartType.Ball
	air.Transparency = 0.6
	-- Dark plates and seas of lava: balls that stick out a little.
	for i = 1, 26 do
		local size = radius * random:NextNumber(0.2, 0.5)
		local direction = random:NextUnitVector()
		local sea = i % 4 == 0
		local bulge = newPart(
			planet,
			Vector3.one * size * 2,
			if sea then LAVA else BASALT:Lerp(Color3.new(), random:NextNumber(0.1, 0.5)),
			if sea then NEON else Enum.Material.Basalt
		)
		bulge.Shape = Enum.PartType.Ball
		bulge.CFrame = CFrame.new(direction * (radius * (if sea then 1.012 else 1.025) - size))
	end
	for _ = 1, 20 do
		crack(
			planet,
			random,
			random:NextUnitVector(),
			radius * 1.012,
			random:NextNumber(4, 8),
			LAVA
		)
	end
	-- The rocket passes on the -X side; the big volcano stands there, small ones around it.
	for _, direction in
		{
			Vector3.new(-1, 0.55, 0.5),
			Vector3.new(-1, -0.5, -0.45),
			Vector3.new(-0.8, 0.2, -0.95),
			Vector3.new(-0.5, 0.8, -0.5),
			Vector3.new(-0.7, -0.4, 0.8),
		}
	do
		local mouth = cone(planet, direction.Unit, radius, random:NextNumber(24, 38))
		local vent = Instance.new("Attachment")
		vent.Parent = ball
		vent.WorldCFrame = mouth
		eruptionEffects(vent, 26, true)
	end
	local mouth = cone(planet, Vector3.new(-1, 0.02, 0).Unit, radius, 62)
	local crater = Instance.new("Attachment")
	crater.Parent = ball
	crater.WorldCFrame = mouth
	local eruption = eruptionEffects(crater, 58, false)
	planet.Parent = folder
	return planet, crater, eruption
end

local function buildStormPlanet(folder: Folder): Model
	local random = Random.new(9)
	local planet = Instance.new("Model")
	planet.Name = "StormPlanet"
	local radius = STORM_RADIUS
	local ball = newPart(planet, Vector3.one * radius * 2, STORM, Enum.Material.Slate)
	ball.Shape = Enum.PartType.Ball
	planet.PrimaryPart = ball
	local air = newPart(planet, Vector3.one * radius * 2.1, ARC, Enum.Material.ForceField)
	air.Shape = Enum.PartType.Ball
	air.Transparency = 0.4
	for i = 1, 24 do
		local size = radius * random:NextNumber(0.2, 0.45)
		local bulge = newPart(
			planet,
			Vector3.one * size * 2,
			STORM:Lerp(if i % 2 == 0 then VIOLET else Color3.new(), random:NextNumber(0.1, 0.4)),
			Enum.Material.Slate
		)
		bulge.Shape = Enum.PartType.Ball
		bulge.CFrame = CFrame.new(random:NextUnitVector() * (radius * 1.02 - size))
	end
	for i = 1, 26 do
		-- Most of them on the side that the rocket sees.
		local direction = (random:NextUnitVector() + Vector3.new(0, 0, 0.9)).Unit
		crack(planet, random, direction, radius * 1.01, 5, if i % 3 == 0 then VIOLET else ARC)
	end
	-- Two rings of light around it.
	for index, tilt in { CFrame.Angles(0.35, 0, 0.4), CFrame.Angles(-0.5, 0, -0.25) } do
		local distance = radius * (1.3 + index * 0.14)
		for i = 1, 44 do
			local at = tilt
				* CFrame.Angles(0, i / 44 * math.pi * 2, 0)
				* CFrame.new(0, 0, -distance)
			local length = 2 * math.pi * distance / 44 * (if index == 1 then 1.02 else 0.55)
			local piece =
				newPart(planet, Vector3.new(length, 3, 7), if index == 1 then ARC else VIOLET)
			piece.CFrame = at
			piece.Transparency = 0.25
		end
	end
	planet.Parent = folder
	return planet
end

local function cloneRocket(source: Model, folder: Folder): (Model, CFrame)
	local copy = source:Clone()
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("ProximityPrompt") then
			descendant:Destroy()
		elseif descendant:IsA("ParticleEmitter") then
			-- Smoke would hide the view from behind.
			descendant.Enabled = descendant.Name == "Flame" and descendant.Texture ~= SMOKE
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.LocalTransparencyModifier = 0
		end
	end
	local pivot = copy:GetPivot()
	copy.Parent = folder
	return copy, pivot.Rotation
end

-- The camera flies on the -X side; nothing may rush through it.
local function clearOfCamera(angle: number, distance: number): number
	return if math.cos(angle) < 0.35 then distance + 62 else distance
end

-- Name over a planet that can be reached later. The planets are too far away to carry it, so it
-- hangs near the camera in the same direction.
local function nameTag(folder: Folder, info: Planets.Planet, rocketLevel: number): Part
	local open = rocketLevel >= info.rocketLevel
	local holder = newPart(folder, Vector3.one, WHITE)
	holder.Name = "NameTag"
	holder.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Adornee = holder
	gui.Size = UDim2.fromScale(TAG_DISTANCE * 0.3, TAG_DISTANCE * 0.09)
	gui.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Size = UDim2.fromScale(1, 1)
	label.Font = Enum.Font.FredokaOne
	label.Text = if open then info.name else `{info.name}\n🔒 Raketen-Stufe {info.rocketLevel}`
	label.TextColor3 = info.accent
	label.TextScaled = true
	label.TextStrokeColor3 = Color3.new()
	label.TextStrokeTransparency = 0.3
	label.Parent = gui
	gui.Parent = holder
	return holder
end

function SpaceTrip.create(source: Model?, goal: string, rocketLevel: number): Trip
	local folder = Instance.new("Folder")
	folder.Name = "SpaceTrip"
	local random = Random.new()
	local rocket: Model? = nil
	local rocketPivot = CFrame.identity
	if source then
		rocket, rocketPivot = cloneRocket(source, folder)
	end

	local plumes = {}
	for _, look in
		{
			{ width = 6, length = 46, color = Color3.fromRGB(60, 110, 255), clear = 0.72 },
			{ width = 4, length = 32, color = ARC, clear = 0.45 },
			{ width = 2.2, length = 18, color = WHITE, clear = 0.05 },
		}
	do
		local part = sphere(folder, Vector3.new(look.width, look.width, look.length), look.color)
		part.Transparency = look.clear
		table.insert(plumes, { part = part, width = look.width, length = look.length })
	end

	local streaks: { Streak } = {}
	for _ = 1, STREAKS do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = clearOfCamera(angle, random:NextNumber(26, 190))
		local size = Vector3.new(0.35, 0.35, random:NextNumber(22, 70)) * (0.6 + distance / 130)
		local color = if random:NextNumber() < 0.3 then VIOLET else Color3.fromRGB(170, 215, 255)
		local part = newPart(folder, size, color)
		part.Transparency = 0.35
		table.insert(streaks, {
			part = part,
			x = math.cos(angle) * distance,
			y = math.sin(angle) * distance,
			start = random:NextNumber(0, 1400),
			speed = STREAK_SPEED * random:NextNumber(0.8, 1.3),
		})
	end
	local rocks: { Rock } = {}
	for i = 1, ROCKS do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = clearOfCamera(angle, random:NextNumber(34, 150))
		local size = random:NextNumber(5, 20)
		-- Three blocks in one another look like a broken boulder.
		local parts: { Part } = {}
		local tint = BASALT:Lerp(Color3.fromRGB(110, 100, 130), random:NextNumber())
		for _, shape in
			{ Vector3.new(1, 0.7, 0.75), Vector3.new(0.7, 0.9, 0.8), Vector3.one * 0.78 }
		do
			table.insert(parts, newPart(folder, shape * size, tint, Enum.Material.Slate))
		end
		table.insert(rocks, {
			parts = parts,
			x = math.cos(angle) * distance,
			y = math.sin(angle) * distance,
			start = i / ROCKS * 1300,
			spin = random:NextUnitVector() * random:NextNumber(1, 3),
		})
	end

	local function lamp(offset: Vector3, color: Color3): PointLight
		local holder = newPart(folder, Vector3.one, WHITE)
		holder.Transparency = 1
		holder.CFrame = BASE * CFrame.new(offset)
		local light = Instance.new("PointLight")
		light.Color = color
		light.Range = 60
		light.Brightness = 0
		light.Parent = holder
		return light
	end

	local volcano, crater, eruption = buildVolcanoPlanet(folder)
	local storm = buildStormPlanet(folder)
	local later = Planets.find("electro")
	local tag = if goal == "magma" and later then nameTag(folder, later, rocketLevel) else nil
	local trip: Trip = {
		goal = goal,
		travelled = 0,
		lastClock = os.clock(),
		folder = folder,
		rocket = rocket,
		rocketPivot = rocketPivot,
		plumes = plumes,
		volcano = volcano,
		crater = crater,
		eruption = eruption,
		storm = storm,
		tag = tag,
		streaks = streaks,
		rocks = rocks,
		bombs = {},
		fireLight = lamp(Vector3.new(26, 4, 0), HOT),
		stormLight = lamp(Vector3.new(0, 14, -34), ARC),
		erupted = false,
		nextArc = 0,
	}
	SpaceTrip.update(trip, 0, LENGTH, nil)
	folder.Parent = Workspace
	return trip
end

local function smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Behind the rocket, then beside it with the planet in the back, then behind it again.
local PASSING: { Key } = {
	{ at = 0, eye = Vector3.new(-34, 10, -58), look = Vector3.new(4, 0, 6) },
	{ at = 1.9, eye = Vector3.new(-26, 13, 50), look = Vector3.new(34, -2, -110) },
	{ at = 3.6, eye = Vector3.new(-44, 7, 26), look = Vector3.new(40, 0, -26) },
	{ at = 5.2, eye = Vector3.new(-50, -3, -4), look = Vector3.new(30, 3, 2) },
	{ at = 6.6, eye = Vector3.new(-30, 14, 48), look = Vector3.new(4, 0, -60) },
	{ at = 8.4, eye = Vector3.new(4, 13, 62), look = Vector3.new(0, 0, -120) },
	{ at = 10, eye = Vector3.new(0, 7, 40), look = Vector3.new(0, -2, -160) },
}

-- Beside the rocket with the later planets in the back, then behind it down to the volcanoes.
local STOPPING: { Key } = {
	{ at = 0, eye = Vector3.new(-34, 10, -58), look = Vector3.new(4, 0, 6) },
	{ at = 1.9, eye = Vector3.new(-26, 13, 50), look = Vector3.new(34, 2, -110) },
	{ at = 4.2, eye = Vector3.new(-30, 2, 36), look = Vector3.new(34, 12, -90) },
	{ at = 6.2, eye = Vector3.new(20, 14, 50), look = Vector3.new(4, 2, -100) },
	{ at = 8.2, eye = Vector3.new(4, 14, 62), look = Vector3.new(4, 0, -120) },
	{ at = 10, eye = Vector3.new(0, 8, 42), look = Vector3.new(0, -4, -160) },
}

local function cameraAt(keys: { Key }, time: number): (Vector3, Vector3)
	for i = 2, #keys do
		local a, b = keys[i - 1], keys[i]
		if time <= b.at or i == #keys then
			local t = smooth(a.at, b.at, time)
			return a.eye:Lerp(b.eye, t), a.look:Lerp(b.look, t)
		end
	end
	return keys[1].eye, keys[1].look
end

-- Lumps of lava that shoot across the way of the rocket.
local function throwBombs(trip: Trip, time: number)
	local from = trip.crater.WorldPosition
	for i = 1, 16 do
		local size = 3 + math.random() * 7
		local part = newPart(trip.folder, Vector3.one * size, if i % 3 == 0 then HOT else LAVA)
		part.Shape = Enum.PartType.Ball
		part.Position = from
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, size * 0.4, 0), Vector3.new(0, -size * 0.4, 0)
		a.Parent, b.Parent = part, part
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Color = ColorSequence.new(HOT, Color3.fromRGB(160, 20, 5))
		trail.Transparency = NumberSequence.new(0.1, 1)
		trail.LightEmission = 1
		trail.LightInfluence = 0
		trail.Lifetime = 0.5
		trail.FaceCamera = true
		trail.Parent = part
		-- They arrive around the rocket while it is passing.
		local arrival = 0.75 + i * 0.075
		local target = BASE
			* Vector3.new(
				0,
				(if i % 2 == 0 then 1 else -1) * (13 + math.random() * 34),
				math.random(-60, 34)
			)
		table.insert(trip.bombs, {
			part = part,
			born = time,
			from = from,
			velocity = (target - from) / arrival,
		})
	end
end

-- A planet beyond the farthest distance comes closer and shrinks by the same amount, which looks
-- exactly the same from `eye`.
local function placePlanet(planet: Model, at: CFrame, eye: Vector3)
	local offset = at.Position - eye
	local wanted = math.min(1, FARTHEST / offset.Magnitude)
	local scale = planet:GetScale()
	if math.abs(scale / wanted - 1) > 0.01 or (wanted == 1 and scale ~= 1) then
		planet:ScaleTo(wanted)
		scale = wanted
	end
	planet:PivotTo(CFrame.new(eye + offset * scale) * at.Rotation)
end

-- `elapsed` runs from 0 to `seconds`; without a camera only the scenery is moved.
function SpaceTrip.update(trip: Trip, elapsed: number, seconds: number, camera: Camera?)
	local time = elapsed / seconds * LENGTH
	local clock = os.clock()
	local stops = trip.goal == "magma"
	local course = COURSES[trip.goal] or COURSES.electro
	local brake = if stops then smooth(BRAKE_FROM, BRAKE_TO, time) else 0
	trip.travelled += (clock - trip.lastClock) * (1 - brake * 0.85)
	trip.lastClock = clock
	local travelled = trip.travelled

	-- Rocket: sways a little and rolls once, on the way to the storm away from the lava.
	local turned = smooth(course.rollFrom, course.rollTo, time)
	local roll = turned * math.pi * 2
	local dodge = math.sin(turned * math.pi)
	local frame = BASE
		* CFrame.new(
			math.sin(clock * 1.3) * 0.8 - dodge * 7,
			math.sin(clock * 1.7) * 0.7 + dodge * 9,
			0
		)
		* CFrame.Angles(
			math.sin(clock * 1.1) * 0.03,
			dodge * 0.18,
			roll + math.sin(clock * 0.9) * 0.08
		)
	if trip.rocket then
		trip.rocket:PivotTo(frame * CFrame.Angles(math.rad(-90), 0, 0) * trip.rocketPivot)
	end
	for index, plume in trip.plumes do
		local flicker = 1 + math.noise(clock * 14, index * 7) * 0.4
		local length = plume.length * flicker * (1 - brake * 0.6)
		plume.part.Size = Vector3.new(plume.width, plume.width, length)
		plume.part.CFrame = frame * CFrame.new(0, 0, 11 + length * 0.42)
	end

	for _, streak in trip.streaks do
		local z = (streak.start + travelled * streak.speed) % 1400 - 1150
		streak.part.CFrame = BASE * CFrame.new(streak.x, streak.y, z)
	end
	for _, rock in trip.rocks do
		local z = (rock.start + travelled * ROCK_SPEED) % 1300 - 1100
		local spin = rock.spin * clock
		local at = BASE * CFrame.new(rock.x, rock.y, z) * CFrame.Angles(spin.X, spin.Y, spin.Z)
		for index, part in rock.parts do
			part.CFrame = at * CFrame.Angles(index * 0.7, index * 1.1, index * 0.4)
		end
	end

	local viewer, target = cameraAt(if stops then STOPPING else PASSING, time)
	local eye = BASE * viewer
	local closeness: number
	if stops then
		-- The volcano planet grows until it fills the picture, the electric one stays far away.
		local approach = smooth(2.5, 10.8, time)
		placePlanet(
			trip.volcano,
			BASE
				* CFrame.new(-20, -60, -4300 + approach * 3690)
				* CFrame.Angles(0, math.rad(62) + (time - LENGTH) * 0.03, 0),
			eye
		)
		closeness = smooth(6.8, LENGTH, time)
		local drift = smooth(0, LENGTH, time)
		placePlanet(
			trip.storm,
			BASE
				* CFrame.new(1250 + drift * 750, 260 + drift * 380, -2900)
				* CFrame.Angles(0, clock * 0.05 % (math.pi * 2), 0),
			eye
		)
	else
		-- The big volcano turns towards the rocket exactly when it passes.
		local volcanoZ = (time - PASS) * SPEED
		local turn = (time - PASS) * 0.16
		placePlanet(
			trip.volcano,
			BASE * CFrame.new(VOLCANO_X, -14, volcanoZ) * CFrame.Angles(0, turn, 0),
			eye
		)
		closeness = math.clamp(1 - math.abs(time - PASS) / 2.2, 0, 1)
		-- The electric planet comes closer and fills the picture at the end.
		local approach = smooth(4.5, 10.6, time)
		placePlanet(
			trip.storm,
			BASE
				* CFrame.new(0, -30, -4200 + approach * 3450)
				* CFrame.Angles(0, clock * 0.05 % (math.pi * 2), 0),
			eye
		)
		trip.stormLight.Brightness = smooth(7, 9.5, time) * (4 + math.noise(clock * 12, 4) * 4)
	end
	trip.fireLight.Brightness = closeness * (5 + math.noise(clock * 9) * 2)

	local shake = 0
	if camera then
		if time >= course.eruption and not trip.erupted then
			trip.erupted = true
			if time < course.eruption + 1 then -- otherwise that part was skipped
				for _, effect in trip.eruption do
					effect.Enabled = true
					effect:Emit(40)
				end
				throwBombs(trip, clock)
				ShotSound.boom(camera.CFrame.Position, "eruption", 1)
			end
		end
		for _, bomb in trip.bombs do
			bomb.part.Position = bomb.from + bomb.velocity * (clock - bomb.born)
		end
		if (stops or time >= STORM_FROM) and clock >= trip.nextArc then
			trip.nextArc = clock + (if stops then 0.25 else 0.07) + math.random() * 0.12
			-- Arcs over the planet, near the end also around the rocket.
			local centre = trip.storm:GetPivot().Position
			local a = (Vector3.new(math.random() - 0.5, math.random() - 0.5, 0.75)).Unit
			local b = (a + Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.7).Unit
			local size = trip.storm:GetScale()
			local reach = STORM_RADIUS * 1.03 * size
			Bolt.draw(centre + a * reach, centre + b * reach, {
				width = (if stops then 9 else 4) * size,
				color = if math.random() < 0.4 then VIOLET else ARC,
				seconds = 0.35,
				halo = true,
			})
			if time > 8 and not stops then
				local angle = math.random() * math.pi * 2
				local out = Vector3.new(math.cos(angle) * 46, math.sin(angle) * 32, 0)
				local from = BASE * (out + Vector3.new(0, 0, -190))
				Bolt.draw(from, BASE * (out * 0.8 + Vector3.new(0, 0, 60)), {
					width = 0.7,
					color = ARC,
					seconds = 0.3,
					halo = true,
					branches = 2,
				})
				if math.random() < 0.22 then
					ShotSound.boom(camera.CFrame.Position, "thunder", 0.45)
				end
			end
		end

		shake = closeness * closeness * 0.9 + smooth(7.8, 10, time) * 0.8 + 0.08
		local wobble = Vector3.new(math.noise(clock * 13, 1), math.noise(clock * 13, 2), 0) * shake
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(BASE * (viewer + wobble), BASE * (target + wobble * 2))
		camera.Focus = BASE
		if trip.tag then
			local over = trip.storm:GetPivot().Position
				+ Vector3.new(0, STORM_RADIUS * 1.7 * trip.storm:GetScale(), 0)
			local from = camera.CFrame.Position
			trip.tag.Position = from + (over - from).Unit * TAG_DISTANCE
		end
		camera.FieldOfView = 70 + closeness * 8 + smooth(8.2, 10, time) * 22
	end
end

function SpaceTrip.destroy(trip: Trip)
	trip.folder:Destroy()
	local camera = Workspace.CurrentCamera
	if camera then
		camera.FieldOfView = 70
	end
end

return SpaceTrip
