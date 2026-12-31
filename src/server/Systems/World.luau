--!strict
-- Builds the world from code: station with six labs around an avenue, and the planets.
-- Geometry only. Other systems read positions from here in their start() phase.

local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = script.Parent.Parent.Build
local Board = require(Build.Board)
local Hub = require(Build.Hub)
local Island = require(Build.Island)
local Lab = require(Build.Lab)
local NewsScreen = require(Build.NewsScreen)
local Planet = require(Build.Planet)
local DesertPlanet = require(Build.DesertPlanet)
local ElectroPlanet = require(Build.ElectroPlanet)
local IcePlanet = require(Build.IcePlanet)
local JunglePlanet = require(Build.JunglePlanet)
local HorrorPlanet = require(Build.HorrorPlanet)
local OlympusPlanet = require(Build.OlympusPlanet)
local MedievalPlanet = require(Build.MedievalPlanet)
local ShadowPlanet = require(Build.ShadowPlanet)
local DinoPlanet = require(Build.DinoPlanet)
local Planets = require(ReplicatedStorage.Shared.Planets)
local Plaza = require(Build.Plaza)
local SafeZone = require(Build.SafeZone)
local SellStand = require(Build.SellStand)
local Strata = require(Build.Strata)

export type Lab = Lab.Lab

-- Labs stand in pairs on both sides of the avenue; the pairs further back stand higher.
local LAB_DISTANCE = 84 -- from the middle of the avenue
local ROWS = {
	{ z = -84, height = 8 },
	{ z = 0, height = 4 },
	{ z = 84, height = 0 },
}
local PLAZA_CENTRE = Vector3.new(0, 0, -28)

-- Between the eastern leaderboard and the rocket of lab 6, turned towards the avenue.
local SELL_STAND = CFrame.new(48, 0, 151) * CFrame.Angles(0, math.rad(32), 0)

local BLACK_SKY = "rbxasset://textures/blackBkg_square.png"
local LAB_COLORS = {
	Color3.fromRGB(165, 60, 255),
	Color3.fromRGB(50, 140, 255),
	Color3.fromRGB(60, 235, 90),
	Color3.fromRGB(255, 210, 50),
	Color3.fromRGB(255, 55, 75),
	Color3.fromRGB(255, 155, 40),
}

local World = {}

World.LAB_DISTANCE = LAB_DISTANCE
World.RIM = 25 -- creatures stay this far away from the edge of a planet
World.shop = (nil :: any) :: Plaza.Shop -- set in init()
World.boards = (nil :: any) :: Board.Boards -- set in init()
World.sellStand = Vector3.zero -- where the buyer stands, set in init()
World.labs = {} :: { Lab }
World.creatureFolder = Instance.new("Folder")

local function buildLab(root: Folder, index: number): Lab
	local row = ROWS[(index - 1) // 2 + 1]
	local side = if index % 2 == 1 then -1 else 1 -- odd numbers on the left
	local color = LAB_COLORS[index]
	local origin = CFrame.new(side * LAB_DISTANCE, row.height, row.z)
		* CFrame.Angles(0, math.rad(side * 90), 0)
	Hub.buildPath(root, side * (LAB_DISTANCE + Lab.FRONT - Lab.RAMP), row.z, color)

	-- Two rows of three keep every pad about equally far from the creatures.
	local column, line = (index - 1) % 3, (index - 1) // 3
	local planetPads: { [string]: CFrame } = {}
	for _, planet in Planets.LIST do
		local landing = planet.origin + planet.landing
		planetPads[planet.id] = CFrame.new(landing + Vector3.new((column - 1) * 24, 0, line * 24))
	end
	-- All rockets stand on the side of the lab that is closer to the southern end.
	return Lab.build(root, index, origin, -side, row.height, color, planetPads)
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

	-- A sun below a black sky: only direct light brings out materials, edges and shadows. The mood
	-- of station and planet is set by the clients, see Flight. LightingStyle cannot be set by
	-- scripts, it is in default.project.json.
	Lighting.GlobalShadows = true
	Lighting.ShadowSoftness = 0.2
	Lighting.ClockTime = 9.5
	Lighting.GeographicLatitude = 25
	Lighting.Brightness = 3
	Lighting.ExposureCompensation = 0.25
	Lighting.Ambient = Color3.fromRGB(104, 102, 146)
	Lighting.OutdoorAmbient = Color3.fromRGB(116, 112, 160)
	Lighting.EnvironmentDiffuseScale = 0.4
	Lighting.EnvironmentSpecularScale = 1
	Lighting.FogEnd = 100000
	for _, class in { "Atmosphere", "Sky", "Clouds" } do
		local existing = Lighting:FindFirstChildOfClass(class)
		if existing then
			existing:Destroy()
		end
	end
	local sky = Instance.new("Sky")
	sky.StarCount = 0 -- SkyFx has its own stars
	for _, face in { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" } do
		(sky :: any)[`Skybox{face}`] = BLACK_SKY
	end
	sky.CelestialBodiesShown = false
	sky.Parent = Lighting

	Island.build(root)
	Hub.build(root)
	World.shop = Plaza.build(root, PLAZA_CENTRE)
	World.boards = Board.buildAll(root, Hub.STAGE, Config.LEADERBOARD_SIZE)
	World.sellStand = SellStand.build(root, SELL_STAND)
	NewsScreen.build(root, Hub.STAGE)
	for index = 1, Config.LAB_COUNT do
		table.insert(World.labs, buildLab(root, index))
	end
	Planet.build(root)
	ElectroPlanet.build(root)
	IcePlanet.build(root)
	DesertPlanet.build(root)
	JunglePlanet.build(root)
	HorrorPlanet.build(root)
	OlympusPlanet.build(root)
	MedievalPlanet.build(root)
	ShadowPlanet.build(root)
	DinoPlanet.build(root)
	-- Before the safe zones and creatures come, so that only the landscape gets it.
	for index, planet in Planets.LIST do
		local folder =
			root:FindFirstChild(planet.id:sub(1, 1):upper() .. planet.id:sub(2) .. "Planet")
		if folder then
			Strata.add(folder, planet.origin, index)
		end
	end
	for _, planet in Planets.LIST do
		SafeZone.build(root, planet)
	end

	World.creatureFolder.Name = "Creatures"
	World.creatureFolder.Parent = root
	root.Parent = Workspace
end

return World
