--!strict
-- The electric planet: a dark island under thunderclouds, full of Tesla coils, humming machines,
-- glowing conductors and crystals. ElectroMap decides where coils and hills are; everything else
-- is scattered around them. ElectroGiant adds the gigantic coil. Arcs and lightning are drawn by
-- the clients, see StormFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ElectroGadgets = require(script.Parent.ElectroGadgets)
local ElectroGiant = require(script.Parent.ElectroGiant)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local TeslaCoil = require(script.Parent.TeslaCoil)

local ElectroPlanet = {}

local GROUND = Color3.fromRGB(52, 60, 92)
local ROCK = Color3.fromRGB(62, 66, 104)
local IRON = Color3.fromRGB(70, 78, 104)
local COPPER = Color3.fromRGB(214, 122, 62)
local BRASS = Color3.fromRGB(226, 176, 84)
local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local PORCELAIN = Color3.fromRGB(226, 230, 240)
local CLOUD = Color3.fromRGB(46, 48, 78)

local SLATE = Enum.Material.Slate
local STEEL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate
local NEON = Enum.Material.Neon

local part, neon, disc = Kit.part, Kit.neon, Kit.disc
local sparks = TeslaCoil.sparks

local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

local function up(foot: Vector3, y: number): Vector3
	return foot + Vector3.new(0, y, 0)
end

-- The smaller tower: a lattice mast on eight legs that carries a huge dome.
local function buildTower(parent: Instance)
	local tower = ElectroMap.TOWER
	local foot = ElectroMap.ORIGIN + tower.at
	local root = Kit.look(parent, "electro_tower", CFrame.new(foot))
	local radius, height = tower.radius, tower.height
	disc(root, radius, 2.4, up(foot, 1.2), IRON, PLATE)
	ghost(disc(root, radius + 0.08, 0.5, up(foot, 1.6), ARC, NEON))
	disc(root, radius * 0.8, 2, up(foot, 3.2), Kit.DARK, STEEL)
	ghost(disc(root, radius * 0.8 + 0.08, 0.3, up(foot, 3.8), VIOLET, NEON))

	local function leg(i: number, y: number): Vector3
		local share = y / height
		local reach = radius * 0.72 * (1 - share) ^ 1.6 + radius * 0.2
		return CFrame.new(foot)
			* CFrame.Angles(0, i / 8 * math.pi * 2, 0)
			* Vector3.new(0, y, -reach)
	end
	local steps = { 4, 16, 28, 40, 52, 64, 74 }
	for i = 1, 8 do
		for step = 2, #steps do
			local a, b = leg(i, steps[step - 1]), leg(i, steps[step])
			Kit.beam(root, a, b, 1.3, IRON, STEEL)
			local neighbour = leg(i + 1, steps[step])
			ghost(Kit.beam(root, a, neighbour, 0.45, BRASS, STEEL))
			ghost(
				Kit.beam(
					root,
					b,
					neighbour,
					0.6,
					if step % 2 == 0 then ARC else IRON,
					if step % 2 == 0 then NEON else STEEL
				)
			)
		end
	end
	-- Winding in the middle, pulsing light inside.
	for i = 0, 15 do
		local tint = if i % 3 == 0 then ARC else COPPER
		ghost(disc(root, 3.2, 2, up(foot, 7 + i * 4.3), tint, if i % 3 == 0 then NEON else STEEL))
	end
	disc(root, 2.4, 70, up(foot, 38), Kit.DARK, STEEL)

	-- Dome with ribs, like a mushroom.
	local rim = up(foot, height - 20)
	Kit.ring(root, rim, 21, 40, 2.4, 3, IRON, STEEL)
	Kit.ring(root, up(rim, -1.5), 21.6, 40, 0.5, 0.8, ARC, NEON)
	Kit.ellipsoid(root, Vector3.new(44, 26, 44), CFrame.new(rim), Kit.DARK, STEEL).Reflectance = 0.1
	for i = 1, 12 do
		local turn = CFrame.new(rim) * CFrame.Angles(0, i / 12 * math.pi * 2, 0)
		local last: Vector3? = nil
		for step = 0, 5 do
			local angle = step / 5 * math.pi / 2 * 0.95
			local point = turn * Vector3.new(0, math.sin(angle) * 13.3, -math.cos(angle) * 22.3)
			if last then
				ghost(
					Kit.beam(
						root,
						last,
						point,
						0.7,
						if i % 3 == 0 then ARC else BRASS,
						if i % 3 == 0 then NEON else STEEL
					)
				)
			end
			last = point
		end
	end
	disc(root, 1.4, 8, up(foot, height - 5), BRASS, STEEL)
	local ball = Kit.ellipsoid(root, Vector3.one * 7, CFrame.new(up(foot, height)), ARC, NEON)
	sparks(ball, 26, 1.8, 26)
	Kit.light(ball, ARC, 60, 3)
	Kit.light(ghost(disc(root, 4, 0.4, up(foot, 5), ARC, NEON)), ARC, 60, 2)
end

local function buildHill(parent: Instance, hill: PlanetMap.Hill, index: number)
	for layer = 1, hill.layers do
		local at = ElectroMap.ORIGIN + hill.at
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = ROCK:Lerp(IRON, layer / hill.layers)
		local base = CFrame.new(up(at, y - PlanetMap.HILL_STEP / 2))
			* CFrame.Angles(0, layer * 1.3 + index, 0)
		local wide = Vector3.new(radius / 20, 1, radius / 20)
		local root = Kit.look(parent, "electro_step", base, wide)
		disc(
			root,
			radius,
			PlanetMap.HILL_STEP,
			up(at, y),
			tint,
			if layer == hill.layers then PLATE else SLATE
		)
		if layer % 2 == index % 2 then
			ghost(
				disc(
					root,
					radius + 0.08,
					0.22,
					up(at, layer * PlanetMap.HILL_STEP - 0.35),
					ARC,
					NEON
				)
			)
		end
	end
end

-- Conductors in the ground: glowing lines that run out from a tower and bend by 45 degrees.
local function buildCircuits(
	root: Instance,
	rng: Random,
	tower: ElectroMap.Coil,
	lines: number,
	steps: number
)
	local origin = ElectroMap.ORIGIN
	for i = 1, lines do
		local angle = i / lines * math.pi * 2
		local at = tower.at + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (tower.radius - 1)
		local tint = if i % 4 == 0 then VIOLET else ARC
		for step = 1, steps do
			local bend = angle + math.rad(45) * rng:NextInteger(-1, 1)
			local direction = Vector3.new(math.cos(bend), 0, math.sin(bend))
			local nextAt = at + direction * rng:NextNumber(18, 38)
			if nextAt.Magnitude > ElectroMap.RADIUS - 14 or ElectroMap.isSafe(nextAt) then
				break
			end
			-- Hills lie on top of the lines and hide them.
			local a, b =
				origin + at + Vector3.new(0, 0.05, 0), origin + nextAt + Vector3.new(0, 0.05, 0)
			local line = Kit.beam(root, a, b, 0.7, tint, NEON)
			line.Size = Vector3.new(0.7, 0.12, line.Size.Z)
			line.CanQuery = false
			ghost(disc(root, 1.1, 0.16, b, tint, NEON))
			if step % 3 == 0 then
				ghost(disc(root, 0.6, 0.2, b, Kit.DARK, STEEL))
				ghost(disc(root, 2.4, 0.12, b, IRON, STEEL))
			end
			at = nextAt
		end
	end
end

-- Humming machine: a row of glass tubes with plasma on an iron block.
local function buildGenerator(parent: Instance, at: Vector3, turn: number)
	local frame = CFrame.new(at) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "electro_generator", frame)
	part(root, Vector3.new(10, 2.4, 5), frame * CFrame.new(0, 1.2, 0), IRON, PLATE)
	neon(root, Vector3.new(10.1, 0.25, 5.1), frame * CFrame.new(0, 1.9, 0), ARC)
	for i = -1, 1 do
		local foot = frame * Vector3.new(i * 3.1, 2.4, 0)
		disc(root, 1.15, 0.6, up(foot, 0.3), BRASS, STEEL)
		local glass = disc(root, 1, 4.4, up(foot, 2.8), ARC, Enum.Material.Glass)
		glass.Transparency = 0.65
		glass.CastShadow = false
		ghost(disc(root, 0.35, 4.4, up(foot, 2.8), if i == 0 then VIOLET else ARC, NEON))
		disc(root, 1.15, 0.6, up(foot, 5.3), BRASS, STEEL)
	end
	local pipe = Kit.beam(
		root,
		frame * Vector3.new(-3.1, 8.2, 0),
		frame * Vector3.new(3.1, 8.2, 0),
		0.7,
		COPPER,
		STEEL
	)
	sparks(pipe, 4, 0.5, 8)
end

-- Tall column of iron drums with plasma glowing in the gaps between them.
local function buildColumn(parent: Instance, at: Vector3, glow: Color3)
	local root = Kit.look(parent, "electro_column", CFrame.new(at))
	disc(root, 5, 1.4, up(at, 0.7), IRON, PLATE)
	ghost(disc(root, 2.4, 21, up(at, 11.5), glow, NEON))
	for i = 0, 3 do
		disc(
			root,
			3.6 - i * 0.3,
			3.8,
			up(at, 3.6 + i * 5.2),
			if i % 2 == 0 then IRON else COPPER,
			STEEL
		)
	end
	disc(root, 3.8, 0.8, up(at, 22.4), BRASS, STEEL)
	local ball = Kit.ellipsoid(root, Vector3.one * 4, CFrame.new(up(at, 25)), glow, NEON)
	sparks(ball, 5, 0.8, 9)
	Kit.light(ball, glow, 36, 1.6)
end

-- Mast with cross arms and insulators.
local function buildPylon(parent: Instance, foot: Vector3, turn: number): { Vector3 }
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	local root = Kit.look(parent, "electro_pylon", frame)
	local hooks: { Vector3 } = {}
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local a = frame * Vector3.new(x * 2.6, 0, z * 2.6)
			local b = frame * Vector3.new(x * 0.5, 34, z * 0.5)
			Kit.beam(root, a, b, 0.6, IRON, STEEL)
		end
	end
	for i = 1, 5 do
		local reach = 2.6 - i * 0.38
		local bar = Vector3.new(reach * 2, 0.35, reach * 2)
		ghost(part(root, bar, frame * CFrame.new(0, i * 5.6, 0), IRON, STEEL))
	end
	for _, y in { 27, 33 } do
		ghost(part(root, Vector3.new(15, 0.6, 0.8), frame * CFrame.new(0, y, 0), IRON, STEEL))
		for _, side in { -1, 1 } do
			local hook = frame * Vector3.new(side * 6.8, y - 1.8, 0)
			ghost(disc(root, 0.45, 2.4, up(hook, 0.6), PORCELAIN))
			table.insert(hooks, hook)
		end
	end
	ghost(Kit.ellipsoid(root, Vector3.one * 1.4, frame * CFrame.new(0, 35, 0), ARC, NEON))
	return hooks
end

local function hangCable(root: Instance, a: Vector3, b: Vector3)
	local last = a
	for i = 1, 6 do
		local t = i / 6
		local point = a:Lerp(b, t) - Vector3.new(0, math.sin(t * math.pi) * 9, 0)
		ghost(
			Kit.beam(
				root,
				last,
				point,
				0.25,
				if i % 3 == 0 then ARC else Kit.DARK,
				if i % 3 == 0 then NEON else STEEL
			)
		)
		last = point
	end
end

function ElectroPlanet.build(parent: Instance)
	local origin, radius = ElectroMap.ORIGIN, ElectroMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "ElectroPlanet"
	local rng = Random.new(11)
	local looks = Random.new(5) -- only turns the finished shapes
	local function look(name: string, at: Vector3, size: Vector3): Model
		local turn = CFrame.Angles(0, looks:NextNumber(0, math.pi * 2), 0)
		return Kit.look(root, `electro_{name}`, CFrame.new(at) * turn, size)
	end

	local function shade(): Color3
		return ROCK:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
	end
	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = ElectroMap.isFree(offset, gap * 0.3)
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return origin + offset
			end
		end
		return nil
	end

	disc(root, radius, 6, origin - Vector3.new(0, 3, 0), GROUND, SLATE)
	-- Steel plates break up the rock.
	for i = 1, 56 do
		local at = spot(8)
		if at then
			local size = Vector3.new(rng:NextNumber(7, 15), 0.16, rng:NextNumber(7, 15))
			local frame = CFrame.new(up(at, 0.02)) * CFrame.Angles(0, math.rad(45) * i, 0)
			local tint = IRON:Lerp(GROUND, rng:NextNumber(0.2, 0.7))
			local wide = Vector3.new(size.X / 11, 1, size.Z / 11)
			local base = CFrame.new(at) * frame.Rotation
			local board = Kit.look(root, "electro_board", base, wide)
			part(board, size, frame, tint, PLATE).CastShadow = false
		end
	end
	table.clear(taken)

	-- Rim: jagged rock with crystals between the peaks.
	local segments = 80
	for i = 1, segments do
		for row = 0, 1 do
			local height = rng:NextNumber(24, 48) + row * 18
			local frame = CFrame.new(origin)
				* CFrame.Angles(0, (i + row * 0.5) / segments * math.pi * 2, 0)
				* CFrame.new(0, height / 2 - 1, -(radius - 5 + row * 13))
				* CFrame.Angles(0, rng:NextNumber(-0.2, 0.2), rng:NextNumber(-0.06, 0.06))
			part(root, Vector3.new(33, height, 14), frame, shade(), SLATE)
			if row == 0 and i % 3 == 0 then
				local shard = frame * CFrame.new(rng:NextNumber(-8, 8), 0, 7.4)
				local tall = height * 0.7
				neon(root, Vector3.new(0.6, tall, 0.4), shard, if i % 2 == 0 then ARC else VIOLET)
			end
		end
	end

	buildCircuits(root, rng, ElectroMap.TOWER, 8, 8)
	buildCircuits(root, rng, ElectroMap.GIANT, 12, 11)
	buildTower(root)
	ElectroGiant.build(root)
	ElectroGadgets.build(root)
	for index, coil in ElectroMap.COILS do
		local glow = if index % 3 == 0 then VIOLET else ARC
		local name = if glow == VIOLET then "electro_coil2" else "electro_coil1"
		local size = Vector3.new(coil.radius / 9, coil.height / 40, coil.radius / 9)
		local group = Kit.look(root, name, CFrame.new(origin + coil.at), size)
		TeslaCoil.build(group, origin + coil.at, coil.radius, coil.height, glow)
	end
	for index, hill in ElectroMap.HILLS do
		buildHill(root, hill, index)
	end

	-- Power line on the rim, all the way around the island.
	local first: { Vector3 }? = nil
	local previous: { Vector3 }? = nil
	for i = 1, 14 do
		local angle = (i + 0.5) / 14 * math.pi * 2
		local foot = origin + Vector3.new(math.sin(angle), 0, math.cos(angle)) * (radius - 18)
		local hooks = buildPylon(root, foot, angle + math.rad(90) + math.rad(90))
		if previous then
			for hook = 1, #hooks do
				hangCable(root, previous[hook], hooks[hook])
			end
		end
		first = first or hooks
		previous = hooks
	end
	if first and previous then
		for hook = 1, #first do
			hangCable(root, previous[hook], first[hook])
		end
	end

	-- Edge of the shield against lightning, right inside the ring of the safe zone (SafeZone).
	local safe = origin + ElectroMap.SAFE_CENTRE
	Kit.ring(root, up(safe, 0.1), ElectroMap.SAFE_RADIUS, 48, 0.2, 0.35, ARC, NEON)
	for i = -1, 1, 2 do
		local at = safe + Vector3.new(i * 26, 0, -ElectroMap.SAFE_RADIUS + 9)
		Kit.beam(root, at, up(at, 7), 0.6, IRON, STEEL)
		local board = CFrame.new(up(at, 7) + Vector3.new(0, 0, 0.5))
			* CFrame.Angles(0, math.rad(180), 0)
		local sign = part(root, Vector3.new(11, 3.4, 0.4), board, Kit.DARK, STEEL)
		Kit.text(sign, "BLITZSCHUTZ\nHier bist du sicher", Color3.fromRGB(90, 255, 170), true)
	end

	-- Reactor columns: landmarks between the coils.
	for index = 1, 9 do
		local at = spot(60)
		if at then
			buildColumn(root, at, if index % 3 == 0 then VIOLET else ARC)
		end
	end

	-- Crystals charged with electricity.
	local colors = { ARC, VIOLET, Color3.fromRGB(120, 150, 255) }
	for index = 1, 48 do
		local at = spot(18)
		if at then
			local group = look("crystal", at, Vector3.one * looks:NextNumber(0.8, 1.3))
			for i = 1, 5 do
				local height = rng:NextNumber(3, 11)
				local frame = CFrame.new(at)
					* CFrame.Angles(0, i / 5 * math.pi * 2, 0)
					* CFrame.Angles(rng:NextNumber(0.1, 0.55), 0, 0)
					* CFrame.new(0, height * 0.4, 0)
				local size = Vector3.new(height * 0.2, height, height * 0.2)
				local shard = part(
					group,
					size,
					frame,
					colors[index % 3 + 1],
					if i % 2 == 0 then NEON else Enum.Material.Glass
				)
				shard.Transparency = if i % 2 == 0 then 0.1 else 0.3
				shard.CastShadow = false
			end
			if index % 4 == 0 then
				local heart =
					ghost(Kit.ellipsoid(group, Vector3.one * 1.6, CFrame.new(up(at, 1)), ARC, NEON))
				Kit.light(heart, colors[index % 3 + 1], 22, 1.6)
				sparks(heart, 4, 0.5, 7)
			end
		end
	end
	for index = 1, 14 do
		local at = spot(30)
		if at then
			buildGenerator(root, at, index * 0.8)
		end
	end
	-- Lightning rods with a ball on top.
	for _ = 1, 22 do
		local at = spot(18)
		if at then
			local height = rng:NextNumber(9, 17)
			local rod = look("rod", at, Vector3.new(1, height / 13, 1))
			disc(rod, 1.6, 0.8, up(at, 0.4), IRON, STEEL)
			disc(rod, 0.3, height, up(at, height / 2), COPPER, STEEL)
			for ring = 1, 3 do
				ghost(disc(rod, 0.9, 0.25, up(at, height * ring / 4), PORCELAIN))
			end
			Kit.ellipsoid(rod, Vector3.one * 1.5, CFrame.new(up(at, height)), VIOLET, NEON)
		end
	end
	for _ = 1, 46 do
		local at = spot(10)
		if at then
			local size = rng:NextNumber(3, 7.5)
			local frame = CFrame.new(up(at, size * 0.2))
				* CFrame.Angles(
					rng:NextNumber(-0.5, 0.5),
					rng:NextNumber(0, 6),
					rng:NextNumber(-0.5, 0.5)
				)
			local group = look("boulder", at, Vector3.one * size / 6)
			part(group, Vector3.new(size, size * 0.9, size * 0.8), frame, shade(), SLATE)
		end
	end

	-- Thunderclouds, low enough to feel heavy; the lightning comes out of them.
	for i = 1, 60 do
		local angle = i * 2.4
		local distance = math.sqrt(i / 60) * (radius + 170)
		local size = rng:NextNumber(110, 200)
		local at = Vector3.new(
			math.cos(angle) * distance,
			ElectroMap.CLOUD_HEIGHT + rng:NextNumber(0, 34),
			math.sin(angle) * distance
		)
		local tint = CLOUD:Lerp(Color3.fromRGB(86, 78, 140), rng:NextNumber(0, 0.6))
		local cloud = Kit.ellipsoid(
			root,
			Vector3.new(size, size * 0.24, size * 0.75),
			CFrame.new(origin + at),
			tint
		)
		ghost(cloud)
		cloud.Name = "Cloud"
		cloud.Transparency = 0.12
	end
	root.Parent = parent
end

return ElectroPlanet
