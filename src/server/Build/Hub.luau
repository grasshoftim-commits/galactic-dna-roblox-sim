--!strict
-- Everything between the labs: deck, avenue with planters, the DNA tower and the night sky.

local Kit = require(script.Parent.Kit)
local Paving = require(script.Parent.Paving)
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)

local Hub = {}

-- Extent of the deck; the avenue runs along Z through X = 0.
Hub.HALF_WIDTH = 212 -- the largest labs must fit, see the self test
Hub.NORTH = -168
Hub.SOUTH = 146

local METAL, PANEL, DARK = Kit.METAL, Kit.PANEL, Kit.DARK
local CYAN, VIOLET = Kit.CYAN, Kit.VIOLET
local BLUE = Color3.fromRGB(60, 120, 255)
local LIME = Color3.fromRGB(170, 255, 70)
local ORANGE = Color3.fromRGB(255, 130, 40)
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local TOWER = Vector3.new(0, 0, -128)

local function buildDeck(folder: Folder)
	local depth = Hub.SOUTH - Hub.NORTH
	local middle = (Hub.SOUTH + Hub.NORTH) / 2
	local width = Hub.HALF_WIDTH * 2
	Kit.part(folder, Vector3.new(width, 3.7, depth), CFrame.new(0, -2.15, middle), DARK, STEEL)
	Paving.lay(folder, CFrame.new(0, 0.03, Hub.NORTH), width, depth, Paving.DECK, 11)
	-- Glowing underside, so the station seems to hover.
	Kit.part(folder, Vector3.new(width - 40, 6, depth - 40), CFrame.new(0, -7, middle), DARK, STEEL)
	for _, side in { -1, 1 } do
		local x = side * Hub.HALF_WIDTH
		Kit.neon(folder, Vector3.new(0.4, 0.8, depth), CFrame.new(x, -1.2, middle), BLUE)
		Kit.rail(folder, Vector3.new(x, 0, Hub.NORTH), Vector3.new(x, 0, Hub.SOUTH), BLUE)
	end
	for _, z in { Hub.NORTH, Hub.SOUTH } do
		Kit.neon(folder, Vector3.new(width, 0.8, 0.4), CFrame.new(0, -1.2, z), BLUE)
		local a = Vector3.new(-Hub.HALF_WIDTH, 0, z)
		Kit.rail(folder, a, Vector3.new(Hub.HALF_WIDTH, 0, z), BLUE)
	end
	-- Invisible walls: nobody should fall off the station by accident.
	for _, side in { -1, 1 } do
		local x = side * Hub.HALF_WIDTH
		local z = if side < 0 then Hub.NORTH else Hub.SOUTH
		for _, wall in
			{
				Kit.part(folder, Vector3.new(1, 80, depth), CFrame.new(x, 40, middle), METAL),
				Kit.part(folder, Vector3.new(width, 80, 1), CFrame.new(0, 40, z), METAL),
			}
		do
			wall.Transparency = 1
			wall.CanQuery = false
		end
	end
end

local function buildPlanter(folder: Folder, at: CFrame, color: Color3)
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
	local from, to = -14, Hub.SOUTH - 6
	local length, middle = to - from, (from + to) / 2
	Kit.part(folder, Vector3.new(26, 0.14, length), CFrame.new(0, 0, middle), DARK, STEEL)
	local paving = Paving.glowing(Paving.AVENUE, CYAN)
	Paving.lay(folder, CFrame.new(0, 0.14, from), 26, length, paving, 5)
	-- Broken light lines on both sides.
	for i = 0, 8 do
		local z = from + 9 + i * 16
		for _, side in { -1, 1 } do
			local color = if i % 3 == 2 then VIOLET else CYAN
			Kit.neon(folder, Vector3.new(0.5, 0.16, 11), CFrame.new(side * 9.6, 0.1, z), color)
			Kit.neon(folder, Vector3.new(0.35, 0.16, 15), CFrame.new(side * 20.5, 0.02, z), BLUE)
		end
	end
	Kit.beam(folder, Vector3.new(-22, 0.1, 128), Vector3.new(-12, 0.1, 138), 0.5, LIME, NEON)
	Kit.beam(folder, Vector3.new(22, 0.1, 128), Vector3.new(12, 0.1, 138), 0.5, LIME, NEON)
	Kit.beam(folder, Vector3.new(-12, 0.1, 138), Vector3.new(12, 0.1, 138), 0.5, LIME, NEON)
	for _, z in { 118, 88, 46, 6 } do
		for _, side in { -1, 1 } do
			buildPlanter(folder, CFrame.new(side * 15.5, 0.1, z), if z == 46 then VIOLET else CYAN)
		end
	end
end

-- Glass cylinder with a turning helix, ring-shaped roof and light arcs.
local function buildTower(folder: Folder)
	local function at(y: number): Vector3
		return TOWER + Vector3.new(0, y, 0)
	end
	Kit.disc(folder, 30, 2, at(1), DARK, STEEL)
	Kit.disc(folder, 30.2, 0.4, at(1.2), VIOLET, NEON)
	Kit.disc(folder, 24, 4, at(3), METAL, STEEL)
	Kit.disc(folder, 24.2, 0.4, at(4), CYAN, NEON)
	Kit.disc(folder, 18, 6, at(7), DARK, STEEL)
	Kit.disc(folder, 18.2, 0.6, at(9), BLUE, NEON)
	Kit.disc(folder, 13, 1, at(10.4), CYAN, NEON)

	local glass =
		Kit.disc(folder, 14, 44, at(32), Color3.fromRGB(90, 170, 255), Enum.Material.Glass)
	glass.Transparency = 0.82
	glass.CastShadow = false
	local spinner = Kit.taggedModel(folder, "TowerHelix", Contract.TAG_SPINNER)
	local helix = Instance.new("Model")
	helix.Name = "Helix"
	helix.WorldPivot = CFrame.new(at(32))
	Kit.helix(helix, at(12), 40, 8, 34, 1.5, Color3.fromRGB(90, 215, 255), BLUE)
	helix.Parent = spinner
	local glow = Kit.neon(folder, Vector3.one, CFrame.new(at(30)), CYAN)
	glow.Transparency = 1
	Kit.light(glow, Color3.fromRGB(90, 180, 255), 60, 1.6)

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
	Kit.ring(folder, at(64), 64, 60, 2, 2.4, DARK, STEEL)
	Kit.ring(folder, at(62.8), 64, 60, 0.6, 1.2, VIOLET, NEON)
	Kit.ring(folder, at(14), 34, 44, 0.7, 0.7, VIOLET, NEON)
	Kit.ring(folder, at(20), 38, 44, 0.5, 0.5, CYAN, NEON)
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

-- Planets and asteroids; clients turn them and add stars and comets. Only the first planet can be
-- visited yet.
local function buildSky(root: Folder)
	-- Always replicated, no matter how far away, even with StreamingEnabled.
	local sky = Instance.new("Model")
	sky.Name = Contract.BACKDROP
	sky.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	sky.Parent = root
	local planets = {
		{ at = Vector3.new(-430, 170, -620), size = 230, color = Color3.fromRGB(230, 80, 35) },
		{ at = Vector3.new(560, 210, -640), size = 460, color = Color3.fromRGB(45, 110, 235) },
		{ at = Vector3.new(-820, 220, 250), size = 230, color = Color3.fromRGB(70, 190, 90) },
		{
			at = Vector3.new(900, 260, 420),
			size = 260,
			color = Color3.fromRGB(200, 110, 255),
			ring = true,
		},
		{ at = Vector3.new(-300, 330, 1300), size = 300, color = Color3.fromRGB(80, 65, 130) },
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
		local distance = random:NextNumber(275, 400)
		local centre = Vector3.new(
			math.cos(angle) * distance,
			random:NextNumber(15, 140),
			math.sin(angle) * distance
		)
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
	buildDeck(folder)
	buildAvenue(folder)
	buildTower(folder)
	for _, side in { -1, 1 } do
		for _, z in { -100, -112 } do
			local crate = CFrame.new(side * 27, 1.6, z) * CFrame.Angles(0, side * 0.3, 0)
			Kit.part(folder, Vector3.new(4, 3.2, 4), crate, PANEL:Lerp(DARK, 0.7), STEEL)
			Kit.neon(folder, Vector3.new(4.1, 0.3, 4.1), crate, ORANGE)
		end
	end
	buildSky(root)
end

return Hub
