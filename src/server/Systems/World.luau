--!strict
-- Builds the placeholder world from code: station with six labs, rockets, magma planet.
-- Geometry only. Other systems read positions from here in their start() phase.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)

export type Lab = {
	index: number,
	spawn: SpawnLocation,
	sign: TextLabel,
	labPad: Vector3,
	planetPad: Vector3,
	labRocket: Model,
	planetRocket: Model,
	launchPrompt: ProximityPrompt,
	returnPrompt: ProximityPrompt,
	machine: BasePart,
	prompts: { ProximityPrompt },
	pens: { CFrame }, -- floor centre of each pen, facing the lab entrance
	jars: { CFrame },
	props: Folder, -- runtime contents: jars and pen creatures
}

local LAB_PITCH = 80
local PLANET_ORIGIN = Vector3.new(0, 0, 6000)
local PLANET_RADIUS = 215
local LANDING = PLANET_ORIGIN + Vector3.new(0, 0, 165)

local METAL = Color3.fromRGB(52, 60, 88)
local PANEL = Color3.fromRGB(225, 232, 245)
local CYAN = Color3.fromRGB(70, 225, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local LAB_COLORS = {
	Color3.fromRGB(70, 225, 255),
	Color3.fromRGB(255, 110, 180),
	Color3.fromRGB(120, 240, 120),
	Color3.fromRGB(255, 190, 60),
	Color3.fromRGB(165, 95, 255),
	Color3.fromRGB(255, 105, 75),
}

local World = {}

World.LANDING = LANDING
World.labs = {} :: { Lab }
World.creatureFolder = Instance.new("Folder")

local function part(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function neon(parent: Instance, size: Vector3, cframe: CFrame, color: Color3): Part
	local p = part(parent, size, cframe, color)
	p.Material = Enum.Material.Neon
	p.CanCollide = false
	return p
end

-- Upright cylinder; `position` is its centre.
local function disc(
	parent: Instance,
	radius: number,
	height: number,
	position: Vector3,
	color: Color3
): Part
	local p = part(
		parent,
		Vector3.new(height, radius * 2, radius * 2),
		CFrame.new(position) * CFrame.Angles(0, 0, math.rad(90)),
		color
	)
	p.Shape = Enum.PartType.Cylinder
	return p
end

local function prompt(
	parent: Instance,
	action: string,
	object: string,
	menu: string?
): ProximityPrompt
	local p = Instance.new("ProximityPrompt")
	p.ActionText = action
	p.ObjectText = object
	p.HoldDuration = 0
	p.MaxActivationDistance = 14
	p.RequiresLineOfSight = false
	p:SetAttribute("OwnerUserId", 0)
	if menu then
		p:SetAttribute("Menu", menu)
	end
	CollectionService:AddTag(p, Contract.TAG_PROMPT)
	p.Parent = parent
	return p
end

local function buildRocket(
	position: Vector3,
	color: Color3,
	action: string
): (Model, ProximityPrompt)
	local model = Instance.new("Model")
	model.Name = "Rocket"
	local body = disc(model, 3.5, 12, position + Vector3.new(0, 9, 0), PANEL)
	body.Name = "Body"
	local band = disc(model, 3.6, 1.4, position + Vector3.new(0, 11, 0), color)
	band.Material = Enum.Material.Neon
	disc(model, 2.7, 2, position + Vector3.new(0, 16, 0), color)
	disc(model, 1.7, 2, position + Vector3.new(0, 18, 0), color)
	disc(model, 0.7, 2, position + Vector3.new(0, 20, 0), color)
	local nozzle = disc(model, 2.2, 2, position + Vector3.new(0, 2.4, 0), METAL)

	local window = part(
		model,
		Vector3.new(2.6, 2.6, 0.6),
		CFrame.new(position + Vector3.new(0, 13.4, -3.3)),
		CYAN
	)
	window.Material = Enum.Material.Neon

	for i = 0, 2 do
		local fin = Instance.new("WedgePart")
		fin.Anchored = true
		fin.Size = Vector3.new(0.6, 5, 3.4)
		fin.Color = color
		fin.CFrame = CFrame.new(position + Vector3.new(0, 3.4, 0))
			* CFrame.Angles(0, math.rad(120 * i), 0)
			* CFrame.new(0, 0, -4.6)
		fin.Parent = model
	end

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(-1, 0, 0) -- cylinder axis is X, so this is the bottom
	attachment.Orientation = Vector3.new(0, 0, 90)
	attachment.Parent = nozzle
	local flame = Instance.new("ParticleEmitter")
	flame.Name = "Flame"
	flame.Enabled = false
	flame.Rate = 120
	flame.Lifetime = NumberRange.new(0.3, 0.6)
	flame.Speed = NumberRange.new(22, 30)
	flame.SpreadAngle = Vector2.new(12, 12)
	flame.LightEmission = 1
	flame.Size = NumberSequence.new(3.4, 0)
	flame.Color = ColorSequence.new(Color3.fromRGB(255, 230, 130), Color3.fromRGB(255, 80, 20))
	flame.Parent = attachment

	model.PrimaryPart = body
	return model, prompt(body, action, "Rakete")
end

local function buildLab(root: Folder, index: number): Lab
	local color = LAB_COLORS[(index - 1) % #LAB_COLORS + 1]
	local origin = CFrame.new((index - (Config.LAB_COUNT + 1) / 2) * LAB_PITCH, 0, 0)
	local folder = Instance.new("Folder")
	folder.Name = `Lab{index}`
	folder.Parent = root

	-- Shell: open front, glass sides so neighbours can look in.
	part(folder, Vector3.new(44, 0.4, 74), origin * CFrame.new(0, 0.2, 4), PANEL)
	part(folder, Vector3.new(44, 14, 1), origin * CFrame.new(0, 7, 41), METAL)
	for _, side in { -1, 1 } do
		local glass =
			part(folder, Vector3.new(0.6, 11, 74), origin * CFrame.new(side * 22, 5.5, 4), CYAN)
		glass.Material = Enum.Material.Glass
		glass.Transparency = 0.8
		neon(folder, Vector3.new(0.8, 0.5, 74), origin * CFrame.new(side * 22, 11.2, 4), color)
	end
	neon(folder, Vector3.new(44, 0.15, 0.8), origin * CFrame.new(0, 0.45, -32), color)

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(7, 0.3, 7)
	spawn.Color = color
	spawn.Material = Enum.Material.Neon
	spawn.CFrame = origin * CFrame.new(2, 0.5, -20) * CFrame.Angles(0, math.rad(180), 0)
	spawn.Parent = folder

	-- Owner sign above the entrance.
	local signPart = part(folder, Vector3.new(26, 5, 0.6), origin * CFrame.new(0, 14, -32), METAL)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 30
	surface.Parent = signPart
	local sign = Instance.new("TextLabel")
	sign.Size = UDim2.fromScale(1, 1)
	sign.BackgroundTransparency = 1
	sign.Font = Enum.Font.GothamBold
	sign.TextScaled = true
	sign.TextColor3 = color
	sign.Text = "Freies Labor"
	sign.Parent = surface
	local backSurface = surface:Clone()
	backSurface.Face = Enum.NormalId.Back
	backSurface.Parent = signPart
	local backSign = backSurface:FindFirstChildOfClass("TextLabel") :: TextLabel
	sign:GetPropertyChangedSignal("Text"):Connect(function()
		backSign.Text = sign.Text
	end)

	-- Mutation machine: two tubes feeding a glowing core.
	local machineAt = origin * CFrame.new(-13, 0, -6)
	part(folder, Vector3.new(12, 1.6, 7), machineAt * CFrame.new(0, 1.2, 0), METAL)
	for _, side in { -1, 1 } do
		local tube = disc(
			folder,
			1.4,
			6,
			(machineAt * CFrame.new(side * 4.2, 5, 0)).Position,
			if side < 0 then CYAN else VIOLET
		)
		tube.Material = Enum.Material.Glass
		tube.Transparency = 0.45
	end
	local machine =
		neon(folder, Vector3.new(3.4, 3.4, 3.4), machineAt * CFrame.new(0, 5, 0), VIOLET)
	machine.Name = "MachineCore"
	machine.Shape = Enum.PartType.Ball
	machine:SetAttribute("OwnerUserId", 0)
	CollectionService:AddTag(machine, Contract.TAG_MACHINE)
	local mutatePrompt = prompt(machine, "DNA verschmelzen", "Mutationsmaschine", "Mutation")

	-- Upgrade terminal.
	local terminal = part(folder, Vector3.new(4, 5, 1.4), origin * CFrame.new(-14, 2.9, -25), METAL)
	neon(folder, Vector3.new(3.4, 2.4, 0.2), origin * CFrame.new(-14, 4, -24.2), color)
	local upgradePrompt = prompt(terminal, "Verbessern", "Betäubungsgewehr", "Upgrade")

	-- DNA shelf: three boards with four slots each.
	local jars: { CFrame } = {}
	for row = 0, 2 do
		part(folder, Vector3.new(3, 0.4, 19), origin * CFrame.new(19, 1.8 + row * 3, -9), METAL)
		for column = 0, 3 do
			table.insert(jars, origin * CFrame.new(19, 3.1 + row * 3, -16 + column * 4.6))
		end
	end

	-- Pens: front row on the floor, back row raised so both are visible.
	local pens: { CFrame } = {}
	for i = 0, Config.PEN_COUNT - 1 do
		local row = i // 3
		local height = 0.8 + row * 4
		local floor = origin * CFrame.new(-14 + (i % 3) * 14, 0, 16 + row * 16)
		part(
			folder,
			Vector3.new(13, height, 14),
			floor * CFrame.new(0, height / 2 + 0.2, 0),
			Color3.fromRGB(70, 80, 115)
		)
		neon(folder, Vector3.new(13, 0.2, 0.5), floor * CFrame.new(0, height + 0.3, -6.8), color)
		table.insert(pens, floor * CFrame.new(0, height + 0.2, 0))
	end

	-- Landing pad beside the lab, and this lab's own pad on the planet.
	local labPad = (origin * CFrame.new(40, 0, -14)).Position
	disc(folder, 10, 0.6, labPad + Vector3.new(0, 0.3, 0), METAL)
	disc(folder, 7, 0.7, labPad + Vector3.new(0, 0.35, 0), color).Material = Enum.Material.Neon
	local labRocket, launchPrompt = buildRocket(labPad, color, "Zum Magma-Planeten")
	labRocket.Parent = folder

	-- Two rows of three keep every pad about equally far from the creatures.
	local column, row = (index - 1) % 3, (index - 1) // 3
	local planetPad = LANDING + Vector3.new((column - 1) * 24, 0, row * 24)
	disc(folder, 10, 0.4, planetPad + Vector3.new(0, 0.2, 0), METAL)
	disc(folder, 7, 0.5, planetPad + Vector3.new(0, 0.25, 0), color).Material = Enum.Material.Neon
	-- Not parented until the player is on the planet.
	local planetRocket, returnPrompt = buildRocket(planetPad, color, "Zurück zum Labor")

	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = folder

	return {
		index = index,
		spawn = spawn,
		sign = sign,
		labPad = labPad,
		planetPad = planetPad,
		labRocket = labRocket,
		planetRocket = planetRocket,
		launchPrompt = launchPrompt,
		returnPrompt = returnPrompt,
		machine = machine,
		prompts = { mutatePrompt, upgradePrompt, launchPrompt, returnPrompt },
		pens = pens,
		jars = jars,
		props = props,
	}
end

-- Backdrop: the row of planets, nearest first. Only the first one can be visited yet.
local function buildBackdrop(root: Folder)
	local planets = {
		{ at = Vector3.new(-260, 60, -520), size = 170, color = Color3.fromRGB(230, 80, 35) },
		{ at = Vector3.new(-40, 120, -820), size = 190, color = Color3.fromRGB(150, 220, 255) },
		{ at = Vector3.new(270, 90, -1150), size = 230, color = Color3.fromRGB(70, 190, 90) },
		{ at = Vector3.new(640, 190, -1500), size = 260, color = Color3.fromRGB(200, 110, 255) },
		{ at = Vector3.new(1050, 130, -1900), size = 300, color = Color3.fromRGB(50, 42, 80) },
	}
	-- Always replicated, no matter how far away, even with StreamingEnabled.
	local backdrop = Instance.new("Model")
	backdrop.Name = "Backdrop"
	backdrop.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	backdrop.Parent = root
	for _, planet in planets do
		local ball = part(backdrop, Vector3.one * planet.size, CFrame.new(planet.at), planet.color)
		ball.Shape = Enum.PartType.Ball
		ball.Material = Enum.Material.Slate
		ball.CanCollide = false
		ball.CastShadow = false
	end
end

local function buildPlanet(root: Folder)
	local basalt = Color3.fromRGB(62, 48, 52)
	local lava = Color3.fromRGB(255, 85, 20)
	local rng = Random.new(7)

	local ground = disc(root, PLANET_RADIUS, 6, PLANET_ORIGIN - Vector3.new(0, 3, 0), basalt)
	ground.Material = Enum.Material.Basalt

	-- Rock rim keeps players on the plateau.
	local segments = 48
	for i = 1, segments do
		local angle = i / segments * math.pi * 2
		local height = rng:NextNumber(22, 40)
		local rock = part(
			root,
			Vector3.new(31, height, 12),
			CFrame.new(PLANET_ORIGIN)
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, height / 2 - 1, -(PLANET_RADIUS - 5)),
			basalt:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
		)
		rock.Material = Enum.Material.Basalt
	end

	-- Lava pools are decoration; loose rocks give cover. Both stay clear of the landing zone.
	for _ = 1, 16 do
		local angle, distance = rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 185)
		local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		if offset.Z < 90 then
			local pool = disc(root, rng:NextNumber(5, 13), 0.2, PLANET_ORIGIN + offset, lava)
			pool.Material = Enum.Material.Neon
			pool.CanCollide = false
		end
	end
	for _ = 1, 34 do
		local angle, distance = rng:NextNumber(0, math.pi * 2), rng:NextNumber(20, 190)
		local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		if offset.Z < 100 then
			local size = rng:NextNumber(3, 8)
			local rock = part(
				root,
				Vector3.new(size, size * 0.8, size),
				CFrame.new(PLANET_ORIGIN + offset + Vector3.new(0, size * 0.25, 0))
					* CFrame.Angles(
						rng:NextNumber(-0.4, 0.4),
						rng:NextNumber(0, 6),
						rng:NextNumber(-0.4, 0.4)
					),
				basalt
			)
			rock.Material = Enum.Material.Basalt
		end
	end

	-- Volcano behind the rim.
	local volcano = PLANET_ORIGIN + Vector3.new(0, 0, -PLANET_RADIUS - 70)
	for i = 0, 7 do
		local step = disc(root, 90 - i * 10, 14, volcano + Vector3.new(0, i * 13, 0), basalt)
		step.Material = Enum.Material.Basalt
	end
	local crater = disc(root, 17, 2, volcano + Vector3.new(0, 98, 0), lava)
	crater.Material = Enum.Material.Neon
end

function World.init()
	local root = Instance.new("Folder")
	root.Name = "GameWorld"

	-- The default baseplate and spawn of a Studio template would sit inside the station.
	for _, name in { "Baseplate", "SpawnLocation" } do
		local existing = Workspace:FindFirstChild(name)
		if existing then
			existing:Destroy()
		end
	end

	Lighting.ClockTime = 0
	Lighting.Brightness = 2
	Lighting.Ambient = Color3.fromRGB(95, 100, 140)
	Lighting.OutdoorAmbient = Color3.fromRGB(95, 100, 140)
	Lighting.FogEnd = 100000
	for _, class in { "Atmosphere", "Sky", "Clouds" } do
		local existing = Lighting:FindFirstChildOfClass(class)
		if existing then
			existing:Destroy()
		end
	end
	local sky = Instance.new("Sky")
	sky.StarCount = 5000
	sky.CelestialBodiesShown = false
	sky.Parent = Lighting

	part(root, Vector3.new(Config.LAB_COUNT * LAB_PITCH + 40, 4, 110), CFrame.new(10, -2, 0), METAL)
	-- Invisible railing: nobody should fall off the station by accident.
	local halfWidth = (Config.LAB_COUNT * LAB_PITCH + 40) / 2
	for _, side in { -1, 1 } do
		local long = Vector3.new(halfWidth * 2, 60, 1)
		local short = Vector3.new(1, 60, 110)
		part(root, long, CFrame.new(10, 30, side * 55), METAL).Transparency = 1
		part(root, short, CFrame.new(10 + side * halfWidth, 30, 0), METAL).Transparency = 1
	end
	for index = 1, Config.LAB_COUNT do
		table.insert(World.labs, buildLab(root, index))
	end
	buildBackdrop(root)
	buildPlanet(root)

	World.creatureFolder.Name = "Creatures"
	World.creatureFolder.Parent = root
	root.Parent = Workspace
end

return World
