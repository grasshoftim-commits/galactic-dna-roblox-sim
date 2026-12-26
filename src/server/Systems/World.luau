--!strict
-- Builds the placeholder world from code: station with six labs, rockets, magma planet.
-- Geometry only. Other systems read positions from here in their start() phase.

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Build = script.Parent.Parent.Build
local Kit = require(Build.Kit)
local Planet = require(Build.Planet)
local Plaza = require(Build.Plaza)
local Rocket = require(Build.Rocket)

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
	treadmill: Model,
	treadmillStand: CFrame, -- on the belt, looking in running direction
	treadmillPrompt: ProximityPrompt,
	prompts: { ProximityPrompt },
	pens: { CFrame }, -- floor centre of each pen, facing the lab entrance
	jars: { CFrame },
	props: Folder, -- runtime contents: jars and pen creatures
}

local LAB_PITCH = 80
local PLANET_ORIGIN = Vector3.new(0, 0, 6000)
local PLANET_RADIUS = 215
local LANDING = PLANET_ORIGIN + Vector3.new(0, 0, 165)

local DECK_DEPTH = 110
local PLAZA_CENTRE = Vector3.new(0, 0, -84)
local PLAZA_GAP = 18 -- half width of the opening between station and plaza

local METAL, PANEL, DARK = Kit.METAL, Kit.PANEL, Kit.DARK
local CYAN, VIOLET = Kit.CYAN, Kit.VIOLET
local part, neon, disc = Kit.part, Kit.neon, Kit.disc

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
World.PLANET_ORIGIN = PLANET_ORIGIN
World.WILD_RADIUS = PLANET_RADIUS - 25 -- creatures stay clear of the rock rim
World.shop = (nil :: any) :: Plaza.Shop -- set in init()
World.labs = {} :: { Lab }
World.creatureFolder = Instance.new("Folder")

-- Running direction is -Z, out of the open lab front. The belt stripes are moved by clients.
local function buildTreadmill(
	folder: Folder,
	at: CFrame,
	color: Color3
): (Model, CFrame, ProximityPrompt)
	local model = Kit.taggedModel(folder, "Treadmill", Contract.TAG_TREADMILL)
	model:SetAttribute("Active", false)
	local metal = Enum.Material.Metal
	local base = part(model, Vector3.new(6, 1, 11), at * CFrame.new(0, 0.5, 0), METAL, metal)
	model.PrimaryPart = base
	local belt = part(model, Vector3.new(4.2, 0.2, 10), at * CFrame.new(0, 1.1, 0), DARK)
	belt.Material = Enum.Material.Rubber
	for i = 0, 4 do
		local stripe =
			neon(model, Vector3.new(4, 0.06, 0.3), at * CFrame.new(0, 1.22, -4 + i * 2), color)
		stripe.Name = "Stripe"
	end
	for _, side in { -1, 1 } do
		neon(model, Vector3.new(0.3, 0.2, 10.6), at * CFrame.new(side * 2.5, 1.1, 0), color)
		part(model, Vector3.new(0.4, 4, 0.4), at * CFrame.new(side * 2.6, 3, -4.8), PANEL, metal)
		part(model, Vector3.new(0.4, 0.4, 5), at * CFrame.new(side * 2.6, 4.2, -2.5), PANEL, metal)
	end
	local console = at * CFrame.new(0, 5, -5) * CFrame.Angles(math.rad(-20), 0, 0)
	local screen = part(model, Vector3.new(5.4, 2, 0.4), console, DARK, metal)
	Kit.text(screen, "TEMPO-TRAINING", color, true)
	for _, piece in model:GetChildren() do
		-- Only base and belt are solid, so nobody gets stuck between the handrails.
		if piece:IsA("BasePart") and piece ~= base and piece ~= belt then
			piece.CanCollide = false
		end
	end
	local prompt = Kit.ownedPrompt(base, "Trainieren", "Laufband")
	return model, at * CFrame.new(0, 1.2, 0.5), prompt
end

local function buildLab(root: Folder, index: number): Lab
	local color = LAB_COLORS[(index - 1) % #LAB_COLORS + 1]
	local origin = CFrame.new((index - (Config.LAB_COUNT + 1) / 2) * LAB_PITCH, 0, 0)
	local folder = Instance.new("Folder")
	folder.Name = `Lab{index}`
	folder.Parent = root

	-- Shell: open front, glass sides so neighbours can look in.
	part(folder, Vector3.new(44, 0.4, 74), origin * CFrame.new(0, 0.2, 4), Kit.FLOOR)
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
	local signPart = part(folder, Vector3.new(26, 5, 0.6), origin * CFrame.new(0, 14, -32), DARK)
	local sign = Kit.text(signPart, "Freies Labor", color, true)
	neon(folder, Vector3.new(26.6, 0.3, 0.8), origin * CFrame.new(0, 11.4, -32), color)
	neon(folder, Vector3.new(26.6, 0.3, 0.8), origin * CFrame.new(0, 16.6, -32), color)
	for _, side in { -1, 1 } do
		part(folder, Vector3.new(1.2, 17, 1.2), origin * CFrame.new(side * 21.4, 8.5, -32), PANEL)
		neon(folder, Vector3.new(0.3, 14, 0.2), origin * CFrame.new(side * 21.4, 8, -32.7), color)
		part(folder, Vector3.new(8, 1, 1), origin * CFrame.new(side * 17, 14, -32), PANEL)
	end
	-- Floor tiles, ceiling beams with lamps, and a big DNA helix on the back wall.
	for x = -2, 2 do
		part(folder, Vector3.new(0.12, 0.04, 73), origin * CFrame.new(x * 8, 0.42, 4), METAL)
	end
	for z = -3, 5 do
		part(folder, Vector3.new(43, 0.04, 0.12), origin * CFrame.new(0, 0.42, z * 8), METAL)
	end
	for _, z in { -12, 12, 34 } do
		part(folder, Vector3.new(45, 0.8, 1.4), origin * CFrame.new(0, 14, z), PANEL)
		local lamp = neon(folder, Vector3.new(26, 0.3, 0.7), origin * CFrame.new(0, 13.5, z), CYAN)
		Kit.light(lamp, Color3.fromRGB(215, 235, 255), 34, 0.35)
		for _, side in { -1, 1 } do
			part(folder, Vector3.new(0.9, 14, 0.9), origin * CFrame.new(side * 22, 7, z), PANEL)
		end
	end
	for i = 0, 18 do
		local x, angle = -18 + i * 2, i * 0.55
		local rise = math.sin(angle) * 1.7
		for _, side in { -1, 1 } do
			Kit.ellipsoid(
				folder,
				Vector3.one * 0.9,
				origin * CFrame.new(x, 10.8 + rise * side, 40.2 + math.cos(angle) * 0.4 * side),
				if side < 0 then CYAN else VIOLET,
				Enum.Material.Neon
			)
		end
		part(
			folder,
			Vector3.new(0.2, math.abs(rise) * 2 + 0.1, 0.2),
			origin * CFrame.new(x, 10.8, 40.2),
			PANEL
		)
	end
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
		local foot = (machineAt * CFrame.new(side * 4.2, 0, 0)).Position
		disc(folder, 1.7, 0.6, foot + Vector3.new(0, 2.2, 0), PANEL, Enum.Material.Metal)
		disc(folder, 1.7, 0.6, foot + Vector3.new(0, 8.2, 0), PANEL, Enum.Material.Metal)
		disc(
			folder,
			0.5,
			5,
			foot + Vector3.new(0, 5, 0),
			if side < 0 then CYAN else VIOLET,
			Enum.Material.Neon
		)
		part(
			folder,
			Vector3.new(3.4, 0.6, 0.6),
			machineAt * CFrame.new(side * 2.4, 8.4, 0) * CFrame.Angles(0, 0, math.rad(side * -20)),
			PANEL,
			Enum.Material.Metal
		)
	end
	local machine =
		neon(folder, Vector3.new(3.4, 3.4, 3.4), machineAt * CFrame.new(0, 5, 0), VIOLET)
	machine.Name = "MachineCore"
	machine.Shape = Enum.PartType.Ball
	machine:SetAttribute("OwnerUserId", 0)
	CollectionService:AddTag(machine, Contract.TAG_MACHINE)
	local mutatePrompt =
		Kit.ownedPrompt(machine, "DNA verschmelzen", "Mutationsmaschine", "Mutation")

	local treadmill, treadmillStand, treadmillPrompt =
		buildTreadmill(folder, origin * CFrame.new(-14, 0.4, -22), color)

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
	local labRocket, launchPrompt = Rocket.build(labPad, color, "Zum Magma-Planeten")
	labRocket.Parent = folder

	-- Two rows of three keep every pad about equally far from the creatures.
	local column, row = (index - 1) % 3, (index - 1) // 3
	local planetPad = LANDING + Vector3.new((column - 1) * 24, 0, row * 24)
	disc(folder, 10, 0.4, planetPad + Vector3.new(0, 0.2, 0), METAL)
	disc(folder, 7, 0.5, planetPad + Vector3.new(0, 0.25, 0), color).Material = Enum.Material.Neon
	-- Not parented until the player is on the planet.
	local planetRocket, returnPrompt = Rocket.build(planetPad, color, "Zurück zum Labor")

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
		treadmill = treadmill,
		treadmillStand = treadmillStand,
		treadmillPrompt = treadmillPrompt,
		prompts = { mutatePrompt, treadmillPrompt, launchPrompt, returnPrompt },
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

	local length = Config.LAB_COUNT * LAB_PITCH + 40
	part(root, Vector3.new(length, 4, DECK_DEPTH), CFrame.new(10, -2, 0), METAL)
	-- Invisible railing: nobody should fall off the station by accident. Open towards the plaza.
	local left, right = 10 - length / 2, 10 + length / 2
	local edge = DECK_DEPTH / 2
	local function wall(fromX: number, toX: number, z: number)
		local size = Vector3.new(toX - fromX, 60, 1)
		part(root, size, CFrame.new((fromX + toX) / 2, 30, z), METAL).Transparency = 1
	end
	wall(left, right, edge)
	wall(left, -PLAZA_GAP, -edge)
	wall(PLAZA_GAP, right, -edge)
	for _, x in { left, right } do
		part(root, Vector3.new(1, 60, DECK_DEPTH), CFrame.new(x, 30, 0), METAL).Transparency = 1
	end
	-- Glowing edge and a path from every lab to the plaza.
	neon(root, Vector3.new(length, 0.3, 0.5), CFrame.new(10, 0.05, -edge), CYAN)
	neon(root, Vector3.new(length - 60, 0.1, 0.5), CFrame.new(0, 0.05, -44), VIOLET)
	neon(root, Vector3.new(0.5, 0.1, 12), CFrame.new(0, 0.05, -50), VIOLET)
	World.shop = Plaza.build(root, PLAZA_CENTRE, -edge)
	for index = 1, Config.LAB_COUNT do
		table.insert(World.labs, buildLab(root, index))
	end
	buildBackdrop(root)
	Planet.build(root, PLANET_ORIGIN, PLANET_RADIUS)

	World.creatureFolder.Name = "Creatures"
	World.creatureFolder.Parent = root
	root.Parent = Workspace
end

return World
