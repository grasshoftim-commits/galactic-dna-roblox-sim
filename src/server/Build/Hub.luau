--!strict
-- Everything between the labs: avenue with planters, the raised DNA tower, the stage of the
-- leaderboard and the night sky. The ground itself is in Island.

local Kit = require(script.Parent.Kit)
local Paving = require(script.Parent.Paving)
local SpeedPads = require(script.Parent.SpeedPads)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)

local Hub = {}

Hub.STAGE = CFrame.new(0, 8, 165) -- floor below the leaderboard at the end of the avenue

local AVENUE_END = 140
local AVENUE_PIECES = 7
local METAL, PANEL, DARK = Kit.METAL, Kit.PANEL, Kit.DARK
local CYAN, VIOLET = Kit.CYAN, Kit.VIOLET
local BLUE = Color3.fromRGB(60, 120, 255)
local LIME = Color3.fromRGB(170, 255, 70)
local ORANGE = Color3.fromRGB(255, 130, 40)
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local SLATE = Enum.Material.Slate

local TOWER = Vector3.new(0, 10, -150) -- stands on two steps, above everything else

-- Steps with glowing edges and side walls. `top` is the middle of the upper edge, they lead down to
-- the -Z side of it.
local function buildStairs(folder: Instance, top: CFrame, width: number, color: Color3)
	local height = math.round(top.Y)
	local run = 1.7
	for i = 1, height do
		local tall = height - i + 0.6
		local at = top * CFrame.new(0, -height + tall / 2, -(i - 0.5) * run)
		Kit.part(folder, Vector3.new(width, tall, run), at, METAL, Enum.Material.DiamondPlate)
		local edge = at * CFrame.new(0, tall / 2 - 0.12, -run / 2)
		Kit.neon(folder, Vector3.new(width - 1, 0.14, 0.12), edge, color)
	end
	for _, side in { -1, 1 } do
		local x = side * (width / 2 + 0.7)
		local a = top * Vector3.new(x, 1, 0)
		local b = top * Vector3.new(x, 1 - height, -height * run)
		Kit.beam(folder, a, b, 1.4, DARK, STEEL)
		Kit.beam(folder, a + Vector3.yAxis * 0.8, b + Vector3.yAxis * 0.8, 0.3, color, NEON)
	end
end

-- Podium that carries the leaderboard, with wide stairs towards the avenue.
local function buildStage(root: Folder)
	local folder = Kit.look(root, "lobby_stage", Hub.STAGE * CFrame.new(0, -Hub.STAGE.Y, 0))
	local gold = Kit.GOLD
	local width, depth, height = 60, 26, Hub.STAGE.Y
	local middle = Hub.STAGE * CFrame.new(0, -height / 2, 0)
	Kit.part(
		folder,
		Vector3.new(width + 4, height - 1.6, depth + 4),
		middle * CFrame.new(0, -0.8, 0),
		DARK,
		STEEL
	)
	Kit.part(
		folder,
		Vector3.new(width, height - 0.4, depth),
		middle * CFrame.new(0, -0.2, 0),
		METAL,
		STEEL
	)
	local front = Hub.STAGE * CFrame.new(0, 0, -depth / 2)
	Paving.lay(folder, front, width, depth, Paving.glowing(Paving.AVENUE, gold), 9)
	Kit.neon(
		folder,
		Vector3.new(width + 0.2, 0.3, depth + 0.2),
		middle * CFrame.new(0, height / 2 - 0.6, 0),
		gold
	)
	Kit.neon(
		folder,
		Vector3.new(width + 4.2, 0.3, depth + 4.2),
		middle * CFrame.new(0, height / 2 - 2, 0),
		VIOLET
	)
	local stairs = 28
	buildStairs(folder, front, stairs, gold)
	for _, side in { -1, 1 } do
		local function at(x: number, z: number): Vector3
			return front * Vector3.new(side * x, 0, z)
		end
		Kit.rail(root, at(stairs / 2 + 1.5, 0.5), at(width / 2 - 0.5, 0.5), gold)
		Kit.rail(root, at(width / 2 - 0.5, 0.5), at(width / 2 - 0.5, depth), gold)
	end
end

local function buildPlanter(root: Folder, at: CFrame, color: Color3)
	local folder = Kit.look(root, `lobby_planter{if color == VIOLET then 2 else 1}`, at)
	Kit.part(folder, Vector3.new(4.4, 2.2, 11), at * CFrame.new(0, 1.1, 0), DARK, STEEL)
	Kit.part(folder, Vector3.new(4.8, 0.4, 11.4), at * CFrame.new(0, 2.3, 0), METAL, STEEL)
	Kit.neon(folder, Vector3.new(4.6, 0.35, 11.2), at * CFrame.new(0, 0.7, 0), color)
	for plant, z in { -3, 3 } do
		for i = 1, 8 do
			local tilt = math.rad(if i % 2 == 0 then 62 else 35)
			local leaf = at
				* CFrame.new(0, 2.4, z)
				* CFrame.Angles(0, i / 8 * math.pi * 2 + plant, 0)
				* CFrame.Angles(tilt, 0, 0)
				* CFrame.new(0, 0, -2)
			local shade = if i % 2 == 0
				then Color3.fromRGB(80, 200, 85)
				else Color3.fromRGB(45, 145, 65)
			Kit.ellipsoid(folder, Vector3.new(1.3, 0.25, 4.6), leaf, shade)
		end
	end
end

local function buildAvenue(folder: Folder)
	local from, to = -14, AVENUE_END
	local length, middle = to - from, (from + to) / 2
	-- Seven pieces with pictures; the first one holds all the simple plates.
	local road: Instance = folder
	for i = 1, AVENUE_PIECES do
		local z = from + (i - 0.5) * length / AVENUE_PIECES
		local piece = Kit.look(folder, `lobby_avenue{(i - 1) % 2 + 1}`, CFrame.new(0, 0.13, z))
		if i == 1 then
			road = piece
		end
	end
	Kit.part(road, Vector3.new(26, 0.14, length), CFrame.new(0, 0, middle), DARK, STEEL)
	local paving = Paving.glowing(Paving.AVENUE, CYAN)
	Paving.lay(road, CFrame.new(0, 0.14, from), 26, length, paving, 5)
	-- Broken light lines on both sides; the speed lanes run between them and the middle.
	for i = 0, 8 do
		local z = from + 9 + i * 16
		for _, side in { -1, 1 } do
			Kit.neon(folder, Vector3.new(0.35, 0.16, 15), CFrame.new(side * 20.5, 0.02, z), BLUE)
		end
	end
	Kit.beam(folder, Vector3.new(-22, 0.1, 128), Vector3.new(-12, 0.1, 138), 0.5, LIME, NEON)
	Kit.beam(folder, Vector3.new(22, 0.1, 128), Vector3.new(12, 0.1, 138), 0.5, LIME, NEON)
	Kit.beam(folder, Vector3.new(-12, 0.1, 138), Vector3.new(12, 0.1, 138), 0.5, LIME, NEON)
	for _, z in { 118, 88, 46, 6 } do
		for _, side in { -1, 1 } do
			buildPlanter(folder, CFrame.new(side * 16.6, 0.1, z), if z == 46 then VIOLET else CYAN)
		end
	end
end

-- Glass cylinder with a turning helix, ring-shaped roof and light arcs.
local function buildTower(root: Folder)
	local ground = CFrame.new(TOWER.X, 0, TOWER.Z)
	local folder = Kit.look(root, "lobby_tower", ground)
	local function at(y: number): Vector3
		return TOWER + Vector3.new(0, y, 0)
	end
	-- Two round steps lift it, the stairs come from the plaza.
	Kit.disc(folder, 46, 5, at(-7.5), DARK, SLATE)
	Kit.disc(folder, 46.1, 0.4, at(-5.5), BLUE, NEON)
	Kit.disc(folder, 38, 5, at(-2.5), METAL, STEEL)
	Kit.disc(folder, 38.1, 0.4, at(-0.5), CYAN, NEON)
	local front = CFrame.new(at(0)) * CFrame.Angles(0, math.pi, 0) * CFrame.new(0, 0, -37)
	buildStairs(Kit.look(root, "lobby_towerstairs", ground), front, 20, CYAN)
	Kit.disc(folder, 30, 2, at(1), DARK, STEEL)
	Kit.disc(folder, 30.2, 0.4, at(1.2), VIOLET, NEON)
	Kit.disc(folder, 24, 4, at(3), METAL, STEEL)
	Kit.disc(folder, 24.2, 0.4, at(4), CYAN, NEON)
	Kit.disc(folder, 18, 6, at(7), DARK, STEEL)
	Kit.disc(folder, 18.2, 0.6, at(9), BLUE, NEON)
	Kit.disc(folder, 13, 1, at(10.4), CYAN, NEON)

	local glass = Kit.disc(root, 14, 44, at(32), Color3.fromRGB(90, 170, 255), Enum.Material.Glass)
	glass.Transparency = 0.82
	glass.CastShadow = false
	local spinner = Kit.taggedModel(root, "TowerHelix", Contract.TAG_SPINNER)
	local helix = Instance.new("Model")
	helix.Name = "Helix"
	helix.WorldPivot = CFrame.new(at(32))
	Kit.helix(helix, at(12), 40, 8, 34, 1.5, Color3.fromRGB(90, 215, 255), BLUE)
	helix.Parent = spinner
	local glow = Kit.neon(root, Vector3.one, CFrame.new(at(30)), CYAN)
	glow.Transparency = 1
	Kit.light(glow, Color3.fromRGB(90, 180, 255), 60, 1.6)

	folder = Kit.look(root, "lobby_towertop", ground)
	for i = 0, 5 do
		local pillar = CFrame.new(TOWER) * CFrame.Angles(0, math.rad(i * 60 + 30), 0)
		Kit.part(folder, Vector3.new(3, 46, 3), pillar * CFrame.new(0, 32, -16), DARK, STEEL)
		Kit.neon(folder, Vector3.new(0.6, 40, 0.3), pillar * CFrame.new(0, 32, -17.6), BLUE)
	end
	Kit.disc(folder, 20, 4, at(56), DARK, STEEL)
	Kit.disc(folder, 20.2, 0.6, at(55), CYAN, NEON)
	Kit.disc(folder, 11, 5, at(60), METAL, STEEL)
	Kit.disc(folder, 11.2, 0.6, at(61), VIOLET, NEON)

	Kit.ring(folder, at(55), 30, 40, 3, 4, DARK, STEEL)
	Kit.ring(folder, at(56.8), 30, 40, 0.6, 1.4, LIME, NEON)
	Kit.ring(folder, at(53.4), 31, 40, 0.6, 1.4, CYAN, NEON)
	for i = 0, 5 do
		local spoke = CFrame.new(at(55)) * CFrame.Angles(0, math.rad(i * 60), 0)
		Kit.part(folder, Vector3.new(3, 2, 12), spoke * CFrame.new(0, 0, -25), METAL, STEEL)
	end
	local halo = Kit.look(root, "lobby_halo", CFrame.new(at(64)))
	Kit.ring(halo, at(64), 64, 60, 2, 2.4, DARK, STEEL)
	Kit.ring(halo, at(62.8), 64, 60, 0.6, 1.2, VIOLET, NEON)
	Kit.ring(root, at(14), 34, 44, 0.7, 0.7, VIOLET, NEON)
	Kit.ring(root, at(20), 38, 44, 0.5, 0.5, CYAN, NEON)
end

-- Continents: smaller balls that stick out of the surface a little. Every patch of the coast looks
-- different, and all of them turn around the centre of the planet.
local function buildContinents(sky: Model, at: Vector3, radius: number, color: Color3, seed: number)
	local random = Random.new(seed)
	local direction = random:NextUnitVector()
	for i = 1, 30 do
		-- Three patches each lie close together and form one land mass.
		direction = if i % 3 == 1
			then random:NextUnitVector()
			else (direction + random:NextUnitVector() * 0.35).Unit
		local size = radius * random:NextNumber(0.3, 0.5)
		local out = direction * (radius * random:NextNumber(1.03, 1.045) - size)
		local tint = if (i - 1) // 3 % 3 == 0
			then color:Lerp(Color3.new(1, 1, 1), 0.2)
			else color:Lerp(Color3.new(), 0.3)
		local patch = Kit.part(sky, Vector3.one * size * 2, CFrame.new(at + out), tint)
		patch.Name = "Planet"
		patch:SetAttribute("Centre", at)
		patch.Shape = Enum.PartType.Ball
		patch.Material = Enum.Material.Slate
		patch.CanCollide = false
		patch.CastShadow = false
	end
end

local function buildPlanetRing(sky: Model, at: Vector3, radius: number, color: Color3)
	local plane = CFrame.new(at) * CFrame.Angles(math.rad(24), 0, math.rad(-18))
	local count = 60
	for index, ring in { { 1.45, 0.16 }, { 1.68, 0.2 }, { 1.9, 0.07 } } do
		local distance, width = ring[1] * radius, ring[2] * radius
		local length = 2 * math.pi * (distance + width / 2) / count + 0.5
		local tint = color:Lerp(Color3.new(1, 1, 1), index * 0.18)
		for i = 1, count do
			local segment = plane
				* CFrame.Angles(0, i / count * math.pi * 2, 0)
				* CFrame.new(0, 0, -distance)
			local piece = Kit.part(sky, Vector3.new(length, 1.5, width), segment, tint)
			piece.Material = Enum.Material.Slate
			piece.CanCollide = false
			piece.CastShadow = false
		end
	end
end

-- Planets and asteroids; clients turn them and add stars and comets. The planets of the
-- game are drawn by the clients (PlanetRow), the two behind the DNA tower are only decoration.
local function buildSky(root: Folder)
	-- Always replicated, no matter how far away, even with StreamingEnabled.
	local sky = Instance.new("Model")
	sky.Name = Contract.BACKDROP
	sky.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	sky.Parent = root
	local planets = {
		{ at = Vector3.new(-560, 250, -900), size = 230, color = Color3.fromRGB(80, 65, 130) },
		{
			at = Vector3.new(640, 260, -820),
			size = 260,
			color = Color3.fromRGB(150, 95, 200),
			ring = true,
		},
	}
	for index, planet in planets do
		local ball = Kit.part(sky, Vector3.one * planet.size, CFrame.new(planet.at), planet.color)
		ball.Name = "Planet"
		ball.Shape = Enum.PartType.Ball
		ball.Material = Enum.Material.Slate
		ball.CanCollide = false
		ball.CastShadow = false
		buildContinents(sky, planet.at, planet.size / 2, planet.color, index)
		if planet.ring then
			buildPlanetRing(sky, planet.at, planet.size / 2, planet.color)
		end
	end
	local random = Random.new(7)
	for i = 1, 26 do
		local angle = i / 26 * math.pi * 2 + random:NextNumber(-0.1, 0.1)
		local distance = random:NextNumber(310, 430)
		local centre = Vector3.new(
			math.cos(angle) * distance,
			random:NextNumber(15, 140),
			math.sin(angle) * distance
		)
		if centre.Z > 60 and centre.X < 80 then
			continue -- free sight at the row of planets
		end
		local size = random:NextNumber(8, 26)
		for _ = 1, 3 do
			local turn = random:NextUnitVector() * math.pi
			local rock = Kit.part(
				sky,
				Vector3.new(1, random:NextNumber(0.6, 0.9), random:NextNumber(0.7, 1)) * size,
				CFrame.new(centre) * CFrame.Angles(turn.X, turn.Y, turn.Z),
				Color3.fromRGB(105, 95, 140),
				Enum.Material.Slate
			)
			rock.Name = "Asteroid"
			rock.CanCollide = false
			rock.CastShadow = false
		end
	end
end

-- Path from the avenue to the foot of a lab's ramp.
function Hub.buildPath(folder: Instance, x: number, z: number, color: Color3)
	for _, offset in { -14, 14 } do
		local a = Vector3.new(math.sign(x) * 13, 0.08, z + offset * 0.6)
		Kit.beam(folder, a, Vector3.new(x, 0.08, z + offset), 0.4, color, NEON)
	end
end

function Hub.build(root: Folder)
	local folder = Instance.new("Folder")
	folder.Name = "Hub"
	folder.Parent = root
	buildAvenue(folder)
	SpeedPads.build(folder)
	buildStage(folder)
	buildTower(folder)
	for _, side in { -1, 1 } do
		for _, z in { -92, -104 } do
			local crate = CFrame.new(side * 47, 1.6, z) * CFrame.Angles(0, side * 0.3, 0)
			local size = Vector3.new(4, 3.2, 4)
			local skin = Kit.skin(folder, "crate", crate * CFrame.new(0, -1.6, 0), size)
			Kit.part(skin, size, crate, PANEL:Lerp(DARK, 0.7), STEEL)
			Kit.neon(folder, Vector3.new(4.1, 0.3, 4.1), crate, ORANGE)
		end
	end
	buildSky(root)
end

return Hub
