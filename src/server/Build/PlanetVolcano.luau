--!strict
-- The giant volcano opposite the rockets on the magma planet: a cone of terrain whose foot reaches
-- onto the plateau, lava streams from a glowing crater, rock spikes and a lit eruption column.
-- PlanetMap decides about its shape, so creatures and players meet the same slope.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local PlanetVolcano = {}

local LAVA = Color3.fromRGB(255, 118, 30)
local HOT = Color3.fromRGB(255, 190, 70)
local SPIKE = Color3.fromRGB(72, 56, 60)
local AIR = Enum.Material.Air
local BASALT = Enum.Material.Basalt
local CRACKED = Enum.Material.CrackedLava
local NEON = Enum.Material.Neon

local VOXEL = 4
local BOTTOM, TOP = -64, 232
local SLAB = 6 -- rows of voxels that are written at once
local WALL_RADIUS = PlanetMap.RADIUS - 11 -- in line with the inner face of the rim
local WALL_HALF_ANGLE = math.rad(24)

local ARMOUR_ANGLE = math.rad(115)

local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- Is there a lava stream on the slope at this spot?
local function nearStream(point: Vector3, width: number): boolean
	for _, path in PlanetMap.STREAMS do
		for _, at in path.points do
			if math.abs(at.X - point.X) < width and math.abs(at.Z - point.Z) < width then
				return true
			end
		end
	end
	return false
end

local function materialAt(point: Vector3, share: number): Enum.Material
	if share < PlanetMap.VOLCANO.crater + 0.03 or nearStream(point, 9) then
		return CRACKED
	end
	-- Glowing cracks, more of them towards the top.
	local crack = math.abs(math.noise(point.X / 34, point.Z / 34, 2.7))
	return if crack < 0.05 * (1.15 - share) then CRACKED else BASALT
end

-- Writes the cone slab by slab with a pause in between; takes a few seconds in the background.
local function buildTerrain(origin: Vector3)
	local terrain = Workspace.Terrain
	terrain:SetMaterialColor(BASALT, Color3.fromRGB(64, 63, 63)) -- a red tint turns green
	local volcano = PlanetMap.VOLCANO
	-- The ribs widen the foot by up to a tenth.
	local halfX = math.ceil(volcano.halfX * 1.1 / VOXEL) * VOXEL
	local halfZ = math.ceil(volcano.halfZ * 1.1 / VOXEL) * VOXEL
	local west = -halfX
	local north = math.floor((volcano.at.Z - halfZ) / VOXEL) * VOXEL
	local columns, layers = halfX * 2 / VOXEL, (TOP - BOTTOM) / VOXEL
	local rows = halfZ * 2 / VOXEL
	for first = 0, rows - 1, SLAB do
		local count = math.min(SLAB, rows - first)
		local materials: { { { Enum.Material } } } = table.create(columns)
		local fill: { { { number } } } = table.create(columns)
		for i = 1, columns do
			materials[i], fill[i] = table.create(layers), table.create(layers)
			for j = 1, layers do
				materials[i][j] = table.create(count, AIR)
				fill[i][j] = table.create(count, 0)
			end
			for k = 1, count do
				local point =
					Vector3.new(west + (i - 0.5) * VOXEL, 0, north + (first + k - 0.5) * VOXEL)
				local share = PlanetMap.volcanoShare(point)
				if share >= 1 then
					continue
				end
				local top = PlanetMap.volcanoHeight(point)
				-- Below the plateau it ends in a rough cone, like a floating rock.
				local rough = math.noise(point.X / 18, point.Z / 18, 9.2) * 14
				local bottom = math.max(BOTTOM + 4, -5 - 50 * (1 - share) ^ 0.7 - math.abs(rough))
				local surface = materialAt(point, share)
				for j = 1, layers do
					local y = BOTTOM + (j - 0.5) * VOXEL
					local part = math.clamp(math.min(top - y, y - bottom) / VOXEL + 0.5, 0, 1)
					if part > 0 then
						fill[i][j][k] = part
						materials[i][j][k] = if y > top - VOXEL * 2.5 then surface else BASALT
					end
				end
			end
		end
		local from = origin + Vector3.new(west, BOTTOM, north + first * VOXEL)
		local to = from + Vector3.new(columns * VOXEL, TOP - BOTTOM, count * VOXEL)
		terrain:WriteVoxels(Region3.new(from, to), VOXEL, materials, fill)
		task.wait()
	end
end

-- Glowing bars on the slope, wider towards the foot. The bars are thick because the surface of
-- the terrain is not exact.
local function buildStreams(root: Instance, origin: Vector3)
	for _, path in PlanetMap.STREAMS do
		local count = #path.points
		for i = 2, count do
			local a, b = origin + path.points[i - 1], origin + path.points[i]
			local width = 7 + 6 * i / count
			-- On the plateau players wade through it, so it must be flat there.
			local thick = math.min(4, 0.8 + math.max(a.Y, b.Y) - origin.Y)
			local lava = Kit.beam(root, a, b, thick, LAVA, NEON)
			lava.Size = Vector3.new(width, thick, lava.Size.Z + 1.5)
			ghost(lava)
			local core = Kit.beam(root, a, b, thick, HOT, NEON)
			core.Size = Vector3.new(width * 0.4, thick + 0.5, core.Size.Z + 1.5)
			ghost(core)
		end
	end
end

-- Cloud of light between two heights above the crater. Unlike particles it is visible from afar.
local function column(
	base: BasePart,
	from: number,
	to: number,
	widths: Vector2,
	colors: ColorSequence,
	transparency: number,
	glow: number
)
	local a, b = Instance.new("Attachment"), Instance.new("Attachment")
	a.Position, b.Position = Vector3.new(0, from, 0), Vector3.new(0, to, 0)
	a.Parent, b.Parent = base, base
	local beam = Instance.new("Beam")
	beam.Name = "Column"
	beam.Attachment0, beam.Attachment1 = a, b
	beam.Width0, beam.Width1 = widths.X, widths.Y
	beam.FaceCamera = true
	beam.Segments = 1
	beam.Texture = Kit.SMOKE
	beam.TextureMode = Enum.TextureMode.Stretch
	beam.TextureLength = 0.5
	beam.TextureSpeed = 0.25
	beam.LightEmission = glow
	beam.LightInfluence = 1 - glow
	beam.Color = colors
	beam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, transparency),
		NumberSequenceKeypoint.new(0.6, transparency + (1 - transparency) * 0.3),
		NumberSequenceKeypoint.new(1, 1),
	})
	beam.Parent = base
end

local function buildEruption(root: Instance, centre: Vector3)
	local volcano = PlanetMap.VOLCANO
	local level = centre + Vector3.new(0, volcano.lava, 0)
	ghost(Kit.disc(root, 25, 4, level - Vector3.new(0, 2, 0), LAVA, NEON))
	ghost(Kit.disc(root, 13, 4, level - Vector3.new(0, 1.6, 0), HOT, NEON))
	local mouth = Kit.part(root, Vector3.new(34, 1, 26), CFrame.new(level), LAVA)
	mouth.Transparency = 1
	ghost(mouth)

	local fire = ColorSequence.new(Color3.fromRGB(255, 200, 90), Color3.fromRGB(230, 50, 15))
	local ash = ColorSequence.new(Color3.fromRGB(150, 62, 38), Color3.fromRGB(62, 48, 54))
	column(mouth, -6, 115, Vector2.new(46, 74), fire, 0.1, 1)
	column(mouth, -6, 70, Vector2.new(26, 34), ColorSequence.new(HOT), 0, 1)
	column(mouth, 40, 260, Vector2.new(90, 230), ash, 0.25, 0.15)

	Kit.emitter(mouth, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = 7,
		Lifetime = NumberRange.new(7, 10),
		Speed = NumberRange.new(24, 34),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		LightInfluence = 0.6,
		Size = NumberSequence.new(34, 110),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ash,
	})
	Kit.emitter(mouth, {
		Name = "Eruption",
		Texture = Kit.FIRE,
		Rate = 30,
		Lifetime = NumberRange.new(1.8, 3.2),
		Speed = NumberRange.new(45, 95),
		Acceleration = Vector3.new(0, -30, 0),
		SpreadAngle = Vector2.new(20, 20),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(24, 5),
		Transparency = NumberSequence.new(0, 1),
		Color = fire,
	})
	Kit.emitter(mouth, {
		Name = "Embers",
		Texture = Kit.SPARKLE,
		Rate = 24,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(40, 90),
		Acceleration = Vector3.new(0, -26, 0),
		SpreadAngle = Vector2.new(40, 40),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0),
		Color = fire,
	})
	for i = 1, 4 do
		local at = CFrame.Angles(0, i * math.pi / 2, 0) * Vector3.new(0, 12, -24)
		local lamp = Kit.part(root, Vector3.one, CFrame.new(level + at), LAVA)
		lamp.Transparency = 1
		ghost(lamp)
		Kit.light(lamp, LAVA, 60, 4)
	end
end

-- Steam and embers where the streams reach the plateau.
local function buildFoot(root: Instance, origin: Vector3)
	for i = 1, 3 do
		local points = PlanetMap.STREAMS[i].points
		local splash = Kit.part(
			root,
			Vector3.new(10, 0.2, 10),
			CFrame.new(origin + points[#points] + Vector3.new(0, 1, 0)),
			LAVA
		)
		splash.Transparency = 1
		ghost(splash)
		Kit.light(splash, LAVA, 50, 2.6)
		Kit.emitter(splash, {
			Name = "Embers",
			Texture = Kit.SPARKLE,
			Rate = 16,
			Lifetime = NumberRange.new(1.5, 3),
			Speed = NumberRange.new(8, 17),
			SpreadAngle = Vector2.new(30, 30),
			EmissionDirection = Enum.NormalId.Top,
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new(1, 0),
			Color = ColorSequence.new(HOT, Color3.fromRGB(255, 70, 20)),
		})
		Kit.emitter(splash, {
			Name = "Smoke",
			Texture = Kit.SMOKE,
			Rate = 3,
			Lifetime = NumberRange.new(3, 5),
			Speed = NumberRange.new(5, 9),
			EmissionDirection = Enum.NormalId.Top,
			Rotation = NumberRange.new(0, 360),
			LightInfluence = 0.6,
			Size = NumberSequence.new(6, 20),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.2, 0.6),
				NumberSequenceKeypoint.new(1, 1),
			}),
			Color = ColorSequence.new(Color3.fromRGB(150, 80, 60), Color3.fromRGB(60, 52, 58)),
		})
	end
end

-- Huge splinters of rock on the lower slope, all behind the invisible wall.
local function buildSpikes(root: Instance, origin: Vector3)
	local rng = Random.new(31)
	local volcano = PlanetMap.VOLCANO
	for i = 1, 14 do
		local side = if i % 2 == 0 then 1 else -1
		local turn = side * (0.2 + (i // 2) * 0.17)
		local share = if i % 4 < 2 then 0.8 else 0.68
		local at = volcano.at
			+ Vector3.new(
				math.sin(turn) * volcano.halfX * share,
				0,
				math.cos(turn) * volcano.halfZ * share
			)
		if nearStream(at, 13) then
			continue
		end
		local size = rng:NextNumber(11, 16)
		local tall = size * rng:NextNumber(2.6, 3.6)
		local foot = CFrame.new(origin + at + Vector3.new(0, PlanetMap.volcanoHeight(at) - 6, 0))
			* CFrame.Angles(0, turn, 0)
			* CFrame.Angles(rng:NextNumber(0.1, 0.35), rng:NextNumber(-0.6, 0.6), 0)
		local group =
			Kit.look(root, "magma_splinter", foot, Vector3.new(size / 11, tall / 26, size / 11))
		-- Two pairs of wedges, back to back and crossed, make a jagged splinter.
		for quarter = 0, 1 do
			local half = foot * CFrame.Angles(0, quarter * math.pi, 0)
			local tint = SPIKE:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
			Kit.wedge(
				group,
				Vector3.new(size * 0.8, tall, size / 2),
				half * CFrame.new(0, tall / 2, -size / 4),
				tint,
				BASALT
			)
			Kit.wedge(
				group,
				Vector3.new(size * 0.7, tall * 0.62, size / 2),
				half * CFrame.Angles(0, math.pi / 2, 0) * CFrame.new(0, tall * 0.31, -size / 4),
				tint,
				BASALT
			)
		end
	end
end

-- Slabs of rock on the side that looks at the plateau, like the armour of the creatures.
local function buildArmour(root: Instance, origin: Vector3)
	local rng = Random.new(53)
	local volcano = PlanetMap.VOLCANO
	local centre = volcano.at
	local index = 0
	for row = 0, 6 do
		local share = 0.95 - row * 0.115
		local count = math.ceil(volcano.halfX * share * ARMOUR_ANGLE * 2 / 27)
		for i = 1, count do
			local angle = ((i - 0.5 * (row % 2)) / count * 2 - 1) * ARMOUR_ANGLE
			local out =
				Vector3.new(math.sin(angle) * volcano.halfX, 0, math.cos(angle) * volcano.halfZ)
			local at = centre + out * share
			if nearStream(at, 10) then
				continue
			end
			local narrow = nearStream(at, 18)
			local function surface(place: Vector3): Vector3
				return place + Vector3.new(0, PlanetMap.volcanoHeight(place), 0)
			end
			local foot, above = surface(at), surface(centre + out * (share - 0.06))
			local uphill = (above - foot).Unit
			local side = uphill:Cross(Vector3.yAxis).Unit
			index += 1
			local place = CFrame.lookAlong(origin + foot, uphill, side:Cross(uphill))
				* CFrame.Angles(0, rng:NextNumber(-0.12, 0.12), 0)
			local size = Vector3.one * rng:NextNumber(0.85, 1.1)
			if narrow then
				size *= Vector3.new(0.45, 0.8, 0.9)
			end
			Kit.look(root, `magma_slab{index % 2 + 1}`, place, size)
		end
	end
end

-- The rim is open here; an invisible wall keeps players at the foot of the slope.
local function buildWall(root: Instance, origin: Vector3)
	local count = 10
	for i = 1, count do
		local angle = ((i - 0.5) / count * 2 - 1) * WALL_HALF_ANGLE
		local width = 2 * WALL_HALF_ANGLE / count * WALL_RADIUS + 2
		local wall = Kit.part(
			root,
			Vector3.new(width, 120, 1),
			CFrame.new(origin) * CFrame.Angles(0, angle, 0) * CFrame.new(0, 58, -WALL_RADIUS),
			SPIKE
		)
		wall.Name = "Wall"
		wall.Transparency = 1
		wall.CanQuery = false
		wall.CastShadow = false
	end
end

function PlanetVolcano.build(parent: Instance)
	local origin = PlanetMap.ORIGIN
	local model = Instance.new("Model")
	model.Name = "Volcano"
	-- Must be there right after the landing, however far away it stands.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	buildStreams(model, origin)
	buildEruption(model, origin + PlanetMap.VOLCANO.at)
	buildFoot(model, origin)
	buildSpikes(model, origin)
	buildArmour(model, origin)
	buildWall(model, origin)
	model.Parent = parent
	task.spawn(buildTerrain, origin)
end

return PlanetVolcano
