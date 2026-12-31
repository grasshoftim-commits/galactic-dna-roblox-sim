--!strict
-- The flight through space, seen only by the traveller. The rocket races past the planet before its
-- goal and dives towards the goal: past the erupting volcanoes into the thunderstorm, past the
-- lightning to the ice, past bursting glaciers to the pyramids. On the way to the volcano planet it
-- brakes there, and the electric planet shines in the distance.
-- Built far away from everything else. The rocket hardly moves, the world flies past it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Bolt)
local Globe = require(script.Parent.Space.Globe)
local RocketFire = require(ReplicatedStorage:WaitForChild("Shared").RocketFire)
local RocketJet = require(script.Parent.RocketJet)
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
local PASS = 4.9 -- the planet on the way is right beside the rocket
local STORM_FROM = 6.6
-- The same trip with another goal: when things happen on the way, and what they look like.
type Course = {
	passes: string, -- the planet on the way, the goal itself when the trip stops there
	eruption: number?, -- lumps fly out of it at this moment
	rollFrom: number,
	rollTo: number,
	lumps: { Color3 }, -- colours of the lumps, the last one is the end of their trail
	passLight: Color3, -- on the rocket beside the planet on the way
	goalLight: Color3, -- on the rocket in front of the goal
	streaks: { Color3 }, -- a common and a rare colour
	rock: Color3,
}
local MAGMA_LUMPS = { LAVA, HOT, Color3.fromRGB(160, 20, 5) }
local STAR_STREAKS = { Color3.fromRGB(170, 215, 255), VIOLET }
local COURSES: { [string]: Course } = {
	electro = {
		passes = "magma",
		eruption = 4.1,
		rollFrom = 4.75,
		rollTo = 5.9,
		lumps = MAGMA_LUMPS,
		passLight = HOT,
		goalLight = ARC,
		streaks = STAR_STREAKS,
		rock = Color3.fromRGB(110, 100, 130),
	},
	magma = {
		passes = "magma",
		eruption = 7,
		rollFrom = 2.6,
		rollTo = 3.8,
		lumps = MAGMA_LUMPS,
		passLight = HOT,
		goalLight = ARC,
		streaks = STAR_STREAKS,
		rock = Color3.fromRGB(110, 100, 130),
	},
	ice = {
		passes = "electro",
		rollFrom = 4.75,
		rollTo = 5.9,
		lumps = {},
		passLight = ARC,
		goalLight = Color3.fromRGB(150, 235, 255),
		streaks = { Color3.fromRGB(205, 240, 255), Color3.fromRGB(80, 230, 180) },
		rock = Color3.fromRGB(150, 200, 235),
	},
	desert = {
		passes = "ice",
		eruption = 4.1,
		rollFrom = 4.75,
		rollTo = 5.9,
		lumps = {
			Color3.fromRGB(120, 205, 240),
			Color3.fromRGB(190, 235, 255),
			Color3.fromRGB(60, 120, 220),
		},
		passLight = Color3.fromRGB(150, 235, 255),
		goalLight = Color3.fromRGB(255, 205, 110),
		streaks = { Color3.fromRGB(255, 220, 150), Color3.fromRGB(60, 220, 200) },
		rock = Color3.fromRGB(214, 160, 92),
	},
}
local DIVE_FROM = 7.9 -- the air begins to glow
local BRAKE_FROM, BRAKE_TO = 6.4, 9.6 -- only in front of the volcano planet

local VOLCANO_RADIUS = 300
local VOLCANO_X = 420
local SPEED = 400 -- of the volcano planet, studs per second
local GOAL_RADIUS = 380 -- of the planet that fills the picture at the end
local PASS_ARCS = 2.4 -- seconds before and after passing in which the electric planet flashes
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
	jet: RocketJet.Jet?,
	flames: { ParticleEmitter }, -- of the engines, off until the trip is seen
	heat: { Part }, -- glowing air around the nose, from the outside in
	near: Model, -- the planet on the way, or the volcano planet as the goal
	crater: Attachment, -- where the lumps come from
	eruption: { ParticleEmitter },
	far: Model, -- the goal, or the electric planet in the distance
	tag: Part?, -- name of the electric planet, when it is still far away
	streaks: { Streak },
	rocks: { Rock },
	bombs: { Bomb },
	fireLight: PointLight,
	goalLight: PointLight,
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

-- Without the rings the rocket can pass close to it.
local function buildStormPlanet(folder: Folder, radius: number, ringed: boolean): Model
	local random = Random.new(9)
	local planet = Instance.new("Model")
	planet.Name = "StormPlanet"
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
	local tilts = if ringed
		then { CFrame.Angles(0.35, 0, 0.4), CFrame.Angles(-0.5, 0, -0.25) }
		else {}
	for index, tilt in tilts do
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

-- Any other planet; its best side looks to +Z.
local function buildGlobe(folder: Folder, id: string, radius: number, ringed: boolean): Model
	local info = Planets.find(id)
	local planet = Globe.build(
		id,
		if info then info.color else STORM,
		if info then info.accent else ARC,
		{ radius = radius, detail = 2, ring = ringed, world = true }
	)
	planet.Parent = folder
	return planet
end

-- The later planets: past the one before, in the colours of both.
local function courseTo(goal: string): Course
	local known = COURSES[goal]
	if known then
		return known
	end
	local planet = Planets.find(goal)
	local before = if planet then Planets.LIST[planet.rocketLevel - 1] else nil
	if not planet or not before then
		return COURSES.ice
	end
	local course: Course = {
		passes = before.id,
		eruption = 4.1,
		rollFrom = 4.75,
		rollTo = 5.9,
		lumps = { before.accent, before.accent:Lerp(WHITE, 0.4), before.color },
		passLight = before.accent,
		goalLight = planet.accent,
		streaks = { planet.accent:Lerp(WHITE, 0.55), before.accent },
		rock = before.color:Lerp(Color3.fromRGB(120, 115, 130), 0.5),
	}
	COURSES[goal] = course
	return course
end

local function cloneRocket(source: Model, folder: Folder): (Model, CFrame, { ParticleEmitter })
	local copy = source:Clone()
	local flames: { ParticleEmitter } = {}
	for _, descendant in copy:GetDescendants() do
		if descendant:IsA("ProximityPrompt") then
			descendant:Destroy()
		elseif descendant:IsA("ParticleEmitter") then
			descendant.Enabled = false
			-- Smoke would hide the view from behind.
			if descendant.Name == "Flame" and descendant.Texture ~= SMOKE then
				table.insert(flames, descendant)
			end
		elseif descendant:IsA("BasePart") then
			descendant.CanCollide = false
			descendant.CanQuery = false
			descendant.LocalTransparencyModifier = 0
		end
	end
	local pivot = copy:GetPivot()
	copy.Parent = folder
	return copy, pivot.Rotation, flames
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
	local course = courseTo(goal)
	local folder = Instance.new("Folder")
	folder.Name = "SpaceTrip"
	local random = Random.new()
	local rocket: Model? = nil
	local rocketPivot = CFrame.identity
	local jet: RocketJet.Jet? = nil
	local flames: { ParticleEmitter } = {}
	local fire = RocketFire.of(source and source:GetAttribute("Look"))
	if source then
		local copy, turned, engines = cloneRocket(source, folder)
		rocket, rocketPivot, flames = copy, turned, engines
		jet = RocketJet.create(copy, folder)
	end

	-- The air glows in front of the rocket when it dives towards the goal.
	local heat: { Part } = {}
	for _, color in { fire.outer, fire.middle } do
		local part = sphere(folder, Vector3.one, RocketFire.deep(color))
		part.Transparency = 1
		table.insert(heat, part)
	end

	local streaks: { Streak } = {}
	for _ = 1, STREAKS do
		local angle = random:NextNumber(0, math.pi * 2)
		local distance = clearOfCamera(angle, random:NextNumber(26, 190))
		local size = Vector3.new(0.35, 0.35, random:NextNumber(22, 70)) * (0.6 + distance / 130)
		local color = course.streaks[if random:NextNumber() < 0.3 then 2 else 1]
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
		local tint = BASALT:Lerp(course.rock, random:NextNumber())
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

	local near: Model, crater: Attachment, eruption: { ParticleEmitter }
	if course.passes == "magma" then
		near, crater, eruption = buildVolcanoPlanet(folder)
	else
		near = if course.passes == "electro"
			then buildStormPlanet(folder, VOLCANO_RADIUS, false)
			else buildGlobe(folder, course.passes, VOLCANO_RADIUS, false)
		crater, eruption = Instance.new("Attachment"), {}
		crater.Position = Vector3.new(0, 0, VOLCANO_RADIUS)
		crater.Parent = near.PrimaryPart
	end
	local far = if goal == "electro" or goal == "magma"
		then buildStormPlanet(folder, GOAL_RADIUS, true)
		else buildGlobe(folder, goal, GOAL_RADIUS, true)
	local later = Planets.find("electro")
	local tag = if goal == "magma" and later then nameTag(folder, later, rocketLevel) else nil
	local trip: Trip = {
		goal = goal,
		travelled = 0,
		lastClock = os.clock(),
		folder = folder,
		rocket = rocket,
		rocketPivot = rocketPivot,
		jet = jet,
		flames = flames,
		heat = heat,
		near = near,
		crater = crater,
		eruption = eruption,
		far = far,
		tag = tag,
		streaks = streaks,
		rocks = rocks,
		bombs = {},
		fireLight = lamp(Vector3.new(26, 4, 0), course.passLight),
		goalLight = lamp(Vector3.new(0, 14, -34), course.goalLight),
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

-- Lumps of lava or ice that shoot across the way of the rocket.
local function throwBombs(trip: Trip, time: number, colors: { Color3 })
	local from = trip.crater.WorldPosition
	for i = 1, 16 do
		local size = 3 + math.random() * 7
		local part = newPart(trip.folder, Vector3.one * size, colors[if i % 3 == 0 then 2 else 1])
		part.Shape = Enum.PartType.Ball
		part.Position = from
		local a, b = Instance.new("Attachment"), Instance.new("Attachment")
		a.Position, b.Position = Vector3.new(0, size * 0.4, 0), Vector3.new(0, -size * 0.4, 0)
		a.Parent, b.Parent = part, part
		local trail = Instance.new("Trail")
		trail.Attachment0, trail.Attachment1 = a, b
		trail.Color = ColorSequence.new(colors[2], colors[3])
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

-- A blow at `at` that dies away.
local function pulse(time: number, at: number): number
	return if time < at then 0 else math.exp(-(time - at) * 2.2)
end

-- `elapsed` runs from 0 to `seconds`; without a camera only the scenery is moved.
function SpaceTrip.update(trip: Trip, elapsed: number, seconds: number, camera: Camera?)
	local time = elapsed / seconds * LENGTH
	local clock = os.clock()
	local stops = trip.goal == "magma"
	local course = courseTo(trip.goal)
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
	local pivot = frame * CFrame.Angles(math.rad(-90), 0, 0) * trip.rocketPivot
	if trip.rocket then
		trip.rocket:PivotTo(pivot)
	end
	local dive = smooth(DIVE_FROM, LENGTH, time)
	if trip.jet then
		-- The engines kick when the rocket sets off, after its roll and in the dive.
		local kick = pulse(time, 0.2) + pulse(time, course.rollTo) + dive * 0.5
		RocketJet.update(trip.jet, pivot, 1 - brake * 0.55, math.min(kick, 1) * 0.6)
	end
	for index, part in trip.heat do
		local width = (19 - index * 3) * (1 + math.noise(clock * 16, index * 9) * 0.12)
		local length = 60 - index * 6
		part.Size = Vector3.new(width, width, length)
		part.CFrame = frame * CFrame.new(0, 0, -5 - index * 2)
		part.Transparency = 1 - dive * (0.14 + index * 0.1)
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
			trip.near,
			BASE
				* CFrame.new(-20, -60, -4300 + approach * 3690)
				* CFrame.Angles(0, math.rad(62) + (time - LENGTH) * 0.03, 0),
			eye
		)
		closeness = smooth(6.8, LENGTH, time)
		local drift = smooth(0, LENGTH, time)
		placePlanet(
			trip.far,
			BASE
				* CFrame.new(1250 + drift * 750, 260 + drift * 380, -2900)
				* CFrame.Angles(0, clock * 0.05 % (math.pi * 2), 0),
			eye
		)
	else
		-- The best side turns towards the rocket exactly when it passes: the big volcano stands at
		-- -X, the other planets show their +Z side.
		local volcanoZ = (time - PASS) * SPEED
		local turn = (time - PASS) * 0.16 + (if course.passes == "magma" then 0 else math.rad(-90))
		placePlanet(
			trip.near,
			BASE * CFrame.new(VOLCANO_X, -14, volcanoZ) * CFrame.Angles(0, turn, 0),
			eye
		)
		closeness = math.clamp(1 - math.abs(time - PASS) / 2.2, 0, 1)
		-- The goal comes closer and fills the picture at the end.
		local approach = smooth(4.5, 10.6, time)
		-- Storms look the same from all sides, the others arrive with their best side in front.
		local spin = if trip.goal == "electro"
			then clock * 0.05 % (math.pi * 2)
			else (time - LENGTH) * 0.05
		placePlanet(
			trip.far,
			BASE * CFrame.new(0, -30, -4200 + approach * 3450) * CFrame.Angles(0, spin, 0),
			eye
		)
		local flicker = if trip.goal == "electro" then math.noise(clock * 12, 4) * 4 else 0
		trip.goalLight.Brightness = smooth(7, 9.5, time) * (4 + flicker)
	end
	trip.fireLight.Brightness = closeness * (5 + math.noise(clock * 9) * 2)

	local shake = 0
	if camera then
		for _, flame in trip.flames do
			flame.Enabled = true
		end
		table.clear(trip.flames)
		local eruption = course.eruption
		if eruption and time >= eruption and not trip.erupted then
			trip.erupted = true
			if time < eruption + 1 then -- otherwise that part was skipped
				for _, effect in trip.eruption do
					effect.Enabled = true
					effect:Emit(40)
				end
				throwBombs(trip, clock, course.lumps)
				ShotSound.boom(camera.CFrame.Position, "eruption", 1)
			end
		end
		for _, bomb in trip.bombs do
			bomb.part.Position = bomb.from + bomb.velocity * (clock - bomb.born)
		end
		local passing = course.passes == "electro" and math.abs(time - PASS) < PASS_ARCS
		if passing and clock >= trip.nextArc then
			-- Lightning on the side that the rocket sees, some of it jumps over.
			trip.nextArc = clock + 0.08 + math.random() * 0.14
			local centre, size = trip.near:GetPivot().Position, trip.near:GetScale()
			local reach = VOLCANO_RADIUS * 1.03 * size
			local a = Vector3.new(-0.8, math.random() - 0.5, math.random() - 0.5).Unit
			local b = (a + Vector3.new(0, math.random() - 0.5, math.random() - 0.5) * 0.7).Unit
			local jumps = math.abs(time - PASS) < 0.9 and math.random() < 0.25
			local to = if jumps
				then BASE * Vector3.new(34, math.random(-30, 40), math.random(-60, 30))
				else centre + b * reach
			Bolt.draw(centre + a * reach, to, {
				width = if jumps then 1.6 else 4 * size,
				color = if math.random() < 0.4 then VIOLET else ARC,
				seconds = 0.35,
				halo = true,
			})
			if jumps then
				ShotSound.boom(camera.CFrame.Position, "thunder", 0.5)
			end
		end
		local stormy = stops or (trip.goal == "electro" and time >= STORM_FROM)
		if stormy and clock >= trip.nextArc then
			trip.nextArc = clock + (if stops then 0.25 else 0.07) + math.random() * 0.12
			-- Arcs over the planet, near the end also around the rocket.
			local centre = trip.far:GetPivot().Position
			local a = (Vector3.new(math.random() - 0.5, math.random() - 0.5, 0.75)).Unit
			local b = (a + Vector3.new(math.random() - 0.5, math.random() - 0.5, 0) * 0.7).Unit
			local size = trip.far:GetScale()
			local reach = GOAL_RADIUS * 1.03 * size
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

		shake = pulse(time, course.rollTo) * 0.5
			+ closeness * closeness * 0.9
			+ smooth(7.8, 10, time) * 0.8
			+ 0.08
		local wobble = Vector3.new(math.noise(clock * 13, 1), math.noise(clock * 13, 2), 0) * shake
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = CFrame.lookAt(BASE * (viewer + wobble), BASE * (target + wobble * 2))
		camera.Focus = BASE
		if trip.tag then
			local over = trip.far:GetPivot().Position
				+ Vector3.new(0, GOAL_RADIUS * 1.7 * trip.far:GetScale(), 0)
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
