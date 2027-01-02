--!strict
-- The magma planet: plateau with lava rivers, waterfalls, bridges and hills.
-- PlanetVolcano adds the giant volcano.
-- PlanetMap decides where lava, bridges and hills are; everything else is scattered around them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local Kit = require(script.Parent.Kit)
local MagmaRelics = require(script.Parent.MagmaRelics)
local PlanetVolcano = require(script.Parent.PlanetVolcano)

local Planet = {}

local BASALT = Color3.fromRGB(98, 76, 78)
local LAVA = Color3.fromRGB(255, 118, 30)
local ROCK = Enum.Material.Basalt
local NEON = Enum.Material.Neon
local HOT = Color3.fromRGB(255, 190, 70)
local CRUST = Color3.fromRGB(110, 30, 15)
local STONE = Color3.fromRGB(128, 112, 112)
local LAVA_TOP = PlanetMap.LAVA_TOP

local function spray(parent: Instance, rate: number, size: number, speed: number)
	Kit.emitter(parent, {
		Name = "Embers",
		Texture = Kit.SPARKLE,
		Rate = rate,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(speed * 0.5, speed),
		SpreadAngle = Vector2.new(25, 25),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, 0),
		Color = ColorSequence.new(Color3.fromRGB(255, 210, 110), Color3.fromRGB(255, 70, 20)),
	})
end

local function smoke(parent: Instance, rate: number, size: number, speed: number, seconds: number)
	Kit.emitter(parent, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(seconds * 0.7, seconds),
		Speed = NumberRange.new(speed * 0.7, speed),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		LightInfluence = 0.6,
		Size = NumberSequence.new(size, size * 3.5),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(150, 80, 60), Color3.fromRGB(60, 52, 58)),
	})
end

-- Lava never blocks: players sink in up to their knees and the server burns them.
local function soft(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

-- An upright helper: cylinders lie on their side, so their "top" points sideways.
local function source(root: Instance, at: Vector3, size: number): Part
	local p = Kit.part(root, Vector3.new(size, 0.2, size), CFrame.new(at), LAVA)
	p.Transparency = 1
	soft(p)
	return p
end

local function buildRiver(root: Instance, path: PlanetMap.River, origin: Vector3)
	local half = PlanetMap.RIVER_HALF
	for i = 2, #path.points do
		local a, b = origin + path.points[i - 1], origin + path.points[i]
		local frame = CFrame.lookAt((a + b) / 2, b)
		local length = (b - a).Magnitude
		local function layer(width: number, top: number, color: Color3, material: Enum.Material)
			local at = frame * CFrame.new(0, top / 2, 0)
			soft(Kit.part(root, Vector3.new(width * 2, top, length + 0.6), at, color, material))
			if width > half * 0.5 then -- fills the gap at the bend
				soft(Kit.disc(root, width, top, b + Vector3.new(0, top / 2, 0), color, material))
			end
		end
		layer(half + 1.2, LAVA_TOP * 0.55, CRUST, ROCK)
		layer(half, LAVA_TOP, LAVA, NEON)
		layer(half * 0.4, LAVA_TOP + 0.04, HOT, NEON)
		if i % 3 == 0 then
			local glow = source(root, b + Vector3.new(0, 1, 0), half * 1.6)
			spray(glow, 5, 0.7, 9)
			Kit.light(glow, LAVA, 30, 1.6)
		end
	end
end

-- Arched stone bridge with parapets, piers in the lava and a lamp at each corner.
local function buildBridge(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "magma_bridge", frame)
	local halfWidth, halfLength = PlanetMap.BRIDGE_HALF_WIDTH, PlanetMap.BRIDGE_HALF_LENGTH
	local steps = 8
	local function deck(z: number): Vector3
		return frame * Vector3.new(0, PlanetMap.deckHeight(z), z)
	end
	for i = 1, steps do
		local a = deck(-halfLength + (i - 1) / steps * halfLength * 2)
		local b = deck(-halfLength + i / steps * halfLength * 2)
		local slab = CFrame.lookAt((a + b) / 2, b)
		local length = (b - a).Magnitude + 0.15
		local tint = STONE:Lerp(Color3.new(0, 0, 0), if i % 2 == 0 then 0.12 else 0)
		local size = Vector3.new(halfWidth * 2, 1.2, length)
		Kit.part(root, size, slab * CFrame.new(0, -0.6, 0), tint, Enum.Material.Cobblestone)
		for _, side in { -1, 1 } do
			local tall = if i % 2 == 0 then 1.8 else 1.3
			local wall = slab * CFrame.new(side * (halfWidth - 0.4), tall / 2, 0)
			local stone = tint:Lerp(Color3.new(0, 0, 0), 0.2)
			Kit.part(root, Vector3.new(0.9, tall, length), wall, stone, Enum.Material.Cobblestone)
		end
	end
	for _, side in { -1, 1 } do
		local pier = frame * CFrame.new(0, 1.4, side * 5)
		Kit.part(root, Vector3.new(halfWidth * 1.7, 2.8, 2), pier, STONE, ROCK).CanCollide = false
		for _, bank in { -1, 1 } do
			local post = frame * CFrame.new(side * (halfWidth + 0.6), 1.8, bank * (halfLength - 1))
			Kit.part(root, Vector3.new(1.5, 3.6, 1.5), post, STONE, ROCK)
			local lamp = post * CFrame.new(0, 2.2, 0)
			Kit.neon(root, Vector3.new(0.9, 0.9, 0.9), lamp, HOT)
		end
	end
end

local function buildHill(parent: Instance, hill: PlanetMap.Hill, origin: Vector3)
	for layer = 1, hill.layers do
		local tint = BASALT:Lerp(STONE, layer / hill.layers * 0.45)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local at = origin + hill.at + Vector3.new(0, y, 0)
		local wide = PlanetMap.layerRadius(hill, layer)
		local foot = CFrame.new(at - Vector3.new(0, PlanetMap.HILL_STEP / 2, 0))
			* CFrame.Angles(0, layer * 1.3, 0)
		local group = Kit.look(parent, "magma_step", foot, Vector3.new(wide / 20, 1, wide / 20))
		Kit.disc(group, wide, PlanetMap.HILL_STEP, at, tint, ROCK)
	end
	-- Heat shines through between two layers.
	local seam = origin + hill.at + Vector3.new(0, PlanetMap.HILL_STEP * 2 - 0.2, 0)
	soft(Kit.disc(parent, PlanetMap.layerRadius(hill, 2) + 0.1, 0.3, seam, LAVA, NEON))
end

local function buildFall(root: Instance, fall: PlanetMap.Fall, origin: Vector3)
	local foot = fall.foot + origin
	local function sheet(width: number, z: number, color: Color3)
		local at = foot * CFrame.new(0, fall.height / 2, z)
		soft(Kit.part(root, Vector3.new(width, fall.height, 0.8), at, color, NEON))
	end
	sheet(fall.width, 0, LAVA)
	sheet(fall.width * 0.35, -0.1, HOT)
	-- The lip where the lava bends over the edge.
	local lip = foot * CFrame.new(0, fall.height, 2.4)
	soft(Kit.part(root, Vector3.new(fall.width, 1.2, 5.6), lip, LAVA, NEON))
	local splash = source(root, foot * Vector3.new(0, 1, -2), fall.width * 0.8)
	spray(splash, 22, 1, 16)
	smoke(splash, 4, 4, 7, 3)
	Kit.light(splash, LAVA, 40, 2.4)
end

function Planet.build(parent: Instance)
	local origin, radius = PlanetMap.ORIGIN, PlanetMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "MagmaPlanet"
	root.Parent = parent
	local rng = Random.new(7)

	local function shade(): Color3
		return BASALT:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
	end
	-- Random spot on the plateau, away from everything on the map and from earlier spots.
	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = PlanetMap.isFree(offset, gap * 0.25)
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
	-- A simple part for the simple shape, see Kit.look.
	local function look(name: string, at: Vector3, scale: Vector3): Model
		local turn = CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		return Kit.look(root, `magma_{name}`, CFrame.new(at) * turn, scale)
	end
	local function boulder(at: Vector3, size: number)
		local rock = Kit.part(
			look("boulder", at, Vector3.one * size / 6),
			Vector3.new(size, size * rng:NextNumber(0.7, 1.2), size * rng:NextNumber(0.7, 1.1)),
			CFrame.new(at + Vector3.new(0, size * 0.2, 0))
				* CFrame.Angles(
					rng:NextNumber(-0.5, 0.5),
					rng:NextNumber(0, 6),
					rng:NextNumber(-0.5, 0.5)
				),
			shade(),
			ROCK
		)
		rock.CastShadow = size > 3
	end

	local crystals =
		{ Color3.fromRGB(255, 120, 50), Color3.fromRGB(255, 60, 110), Color3.fromRGB(255, 190, 70) }
	local function crystal(at: Vector3, index: number)
		local group = look("crystal", at, Vector3.one * rng:NextNumber(0.8, 1.35))
		for i = 1, 5 do
			local height = rng:NextNumber(3, 8)
			local shard = Kit.part(
				group,
				Vector3.new(height * 0.22, height, height * 0.22),
				CFrame.new(at)
					* CFrame.Angles(0, i / 5 * math.pi * 2, 0)
					* CFrame.Angles(rng:NextNumber(0.15, 0.55), 0, 0)
					* CFrame.new(0, height * 0.4, 0),
				crystals[index % #crystals + 1],
				NEON
			)
			shard.Transparency = 0.15
			shard.CastShadow = false
		end
	end
	Kit.disc(root, radius, 6, origin - Vector3.new(0, 3, 0), BASALT, ROCK)

	-- Rock rim keeps players on the plateau; a second, higher row gives it depth.
	local segments = 60
	for i = 1, segments do
		for row = 0, 1 do
			local frame = CFrame.Angles(0, (i + row * 0.5) / segments * math.pi * 2, 0)
				* CFrame.new(0, 0, -(radius - 5 + row * 13))
			-- Open where the volcano reaches onto the plateau, and lower beside it.
			if frame.Z < 0 and math.abs(frame.X) < 68 then
				continue
			end
			local share = if frame.Z < 0
				then math.clamp((math.abs(frame.X) - 50) / 120, 0, 1)
				else 1
			local height = (rng:NextNumber(24, 44) + row * 18) * (0.45 + 0.55 * share)
			local wall = CFrame.new(origin)
				* frame
				* CFrame.new(0, height / 2 - 1, 0)
				* CFrame.Angles(0, rng:NextNumber(-0.15, 0.15), 0)
			local tint = shade()
			Kit.part(root, Vector3.new(33, height, 14), wall, tint, ROCK)
			if row == 1 and i % 5 < 2 then
				-- Jagged crest; its steep side looks at the plateau.
				local tall = 8 + i % 4 * 5
				local crest = wall
					* CFrame.new(i % 5 * 12 - 6, height / 2 + tall / 2, 0)
					* CFrame.Angles(0, if i % 2 == 0 then math.pi / 2 else -math.pi / 2, 0)
				soft(Kit.wedge(root, Vector3.new(13, tall, 18), crest, tint, ROCK))
			elseif row == 0 and i % 4 == 0 then
				-- Lava that trickles out of a crack.
				local crack = wall * CFrame.new(i % 3 * 6 - 6, -height * 0.15, 7.1)
				soft(Kit.part(root, Vector3.new(1.6, height * 0.7, 0.6), crack, LAVA, NEON))
				local sill = crack * CFrame.new(0, height * 0.36, 0.6)
				soft(Kit.part(root, Vector3.new(6, 2.4, 3), sill, CRUST, ROCK))
			end
		end
	end
	PlanetVolcano.build(root)

	for _, path in PlanetMap.RIVERS do
		buildRiver(root, path, origin)
		-- Stones along both banks, with gaps to climb out.
		for distance = 6, path.length - 6, 9 do
			local at, direction = PlanetMap.along(path, distance)
			for _, side in { -1, 1 } do
				local shore = at
					+ direction:Cross(Vector3.yAxis) * side * (PlanetMap.RIVER_HALF + 1.4)
				local clear = not PlanetMap.isLava(shore)
				for _, frame in PlanetMap.BRIDGES do
					clear = clear and (shore - frame.Position).Magnitude > 16
				end
				if clear and rng:NextNumber() < 0.6 then
					boulder(origin + shore, rng:NextNumber(1.4, 2.8))
				end
			end
		end
		-- A few flat stones to jump across on.
		for distance = 62, path.length - 40, 62 do
			local at, direction = PlanetMap.along(path, distance)
			for _, side in { -4.6, 0.4, 5.2 } do
				local stone = at + direction:Cross(Vector3.yAxis) * side
				local clear = true
				for _, frame in PlanetMap.BRIDGES do
					clear = clear and (stone - frame.Position).Magnitude > 13
				end
				if clear then
					local middle = origin + stone + Vector3.new(0, 0.8, 0)
					Kit.disc(root, rng:NextNumber(1.5, 2), 1.6, middle, shade(), ROCK)
				end
			end
		end
	end
	for _, frame in PlanetMap.BRIDGES do
		buildBridge(root, frame + origin)
		MagmaRelics.gems(root, frame + origin)
	end

	-- Lava lakes with a crusty shore.
	for _, lake in PlanetMap.LAKES do
		local at, size = origin + lake.at, lake.radius
		local function layer(width: number, top: number, color: Color3, material: Enum.Material)
			soft(Kit.disc(root, width, top, at + Vector3.new(0, top / 2, 0), color, material))
		end
		layer(size + 1.4, LAVA_TOP * 0.5, CRUST, ROCK)
		layer(size, LAVA_TOP + 0.02, LAVA, NEON)
		layer(size * 0.55, LAVA_TOP + 0.08, HOT, NEON)
		local stones = math.floor(size * 0.9)
		for i = 1, stones do
			local angle = i / stones * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
			local shore = lake.at + Vector3.new(math.cos(angle), 0, math.sin(angle)) * (size + 0.8)
			if not PlanetMap.isLava(shore) then
				boulder(origin + shore, rng:NextNumber(1.2, 2.6))
			end
		end
		local glow = source(root, at, size)
		spray(glow, 7, 0.7, 9)
		if size >= 8 then
			Kit.light(glow, LAVA, 26, 2)
		end
	end

	MagmaRelics.build(root)

	-- Hills, each with crystals or a rock on top.
	for index, hill in PlanetMap.HILLS do
		buildHill(root, hill, origin)
		local top = origin + hill.at + Vector3.new(0, hill.layers * PlanetMap.HILL_STEP, 0)
		if index % 2 == 0 then
			boulder(top, rng:NextNumber(3, 4.5))
		else
			crystal(top, index)
		end
	end

	-- Waterfalls and the cliffs they come from.
	for index, fall in PlanetMap.FALLS do
		buildFall(root, fall, origin)
		local foot = fall.foot + origin
		local size = Vector3.new(fall.width + 16, fall.height, 20)
		local group = Kit.look(
			root,
			"magma_falls",
			foot,
			Vector3.new((fall.width + 16) / 28, fall.height / 32, 1)
		)
		local cliff = foot * CFrame.new(0, fall.height / 2 - 0.3, 10.3)
		Kit.part(group, size, cliff, shade(), ROCK)
		for _, side in { -1, 1 } do
			for step = 0, 2 do
				local height = fall.height * rng:NextNumber(0.55, 1.15)
				local x = side * (fall.width / 2 + 3 + step * 5)
				local pillar = foot * CFrame.new(x, height / 2, 1.5 + step * 1.5 - index % 2)
				local twist = CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), 0)
				Kit.part(group, Vector3.new(6, height, 7), pillar * twist, shade(), ROCK)
			end
		end
	end

	-- Tall splinters of rock with a vein of lava: landmarks between the hills.
	for _ = 1, 9 do
		local at = spot(46)
		if at then
			local group = look("splinter", at, Vector3.one * rng:NextNumber(0.9, 1.3))
			for i = 1, 4 do
				local height = if i == 1 then rng:NextNumber(20, 30) else rng:NextNumber(7, 15)
				local size = height * 0.2 + 1
				local lean = CFrame.new(at)
					* CFrame.Angles(0, i * 2.1 + height, 0)
					* CFrame.Angles(if i == 1 then 0.05 else 0.3, 0, 0)
				local body = lean * CFrame.new(0, height / 2 - 1, 0)
				Kit.part(group, Vector3.new(size, height, size * 0.8), body, shade(), ROCK)
				if i <= 2 then
					local vein = Vector3.new(size * 0.22, height * 0.8, 0.3)
					Kit.neon(group, vein, body * CFrame.new(size * 0.15, 0, -size * 0.4), LAVA)
				end
			end
		end
	end

	-- Basalt columns.
	for _ = 1, 18 do
		local at = spot(18)
		if at then
			local group = look("pillars", at, Vector3.one * rng:NextNumber(0.95, 1.4))
			for i = 1, 7 do
				local angle = i / 6 * math.pi * 2
				local reach = if i == 7 then 0 else 2.5
				local height = rng:NextNumber(2, 8)
				local offset =
					Vector3.new(math.cos(angle) * reach, height / 2, math.sin(angle) * reach)
				Kit.disc(group, 1.35, height, at + offset, shade(), ROCK)
			end
		end
	end
	-- Glowing cracks: short chains of thin neon strips.
	for _ = 1, 24 do
		local at = spot(12)
		if at then
			local frame = CFrame.new(at + Vector3.new(0, 0.05, 0))
				* CFrame.Angles(0, rng:NextNumber(0, 6), 0)
			for step = 1, 5 do
				local length = rng:NextNumber(3, 6)
				frame *= CFrame.Angles(0, rng:NextNumber(-0.8, 0.8), 0)
				Kit.neon(
					root,
					Vector3.new(0.9 - step * 0.13, 0.1, length),
					frame * CFrame.new(0, 0, -length / 2),
					LAVA
				)
				frame *= CFrame.new(0, 0, -length)
			end
		end
	end

	-- Smoking vents.
	for _ = 1, 14 do
		local at = spot(22)
		if at then
			local cone = look("vent", at, Vector3.one)
			for i = 0, 3 do
				Kit.disc(
					cone,
					4 - i * 0.8,
					1.2,
					at + Vector3.new(0, 0.6 + i * 1.1, 0),
					shade(),
					ROCK
				)
			end
			local mouth = Kit.part(
				cone,
				Vector3.new(2, 0.2, 2),
				CFrame.new(at + Vector3.new(0, 4.6, 0)),
				LAVA,
				NEON
			)
			smoke(mouth, 5, 2.5, 7, 5)
			spray(mouth, 5, 0.5, 14)
		end
	end

	for index = 1, 22 do
		local at = spot(16)
		if at then
			crystal(at, index)
		end
	end

	-- Loose rocks give cover.
	for _ = 1, 36 do
		local at = spot(9)
		if at then
			local size = rng:NextNumber(3.5, 8.5)
			boulder(at, size)
			boulder(at + Vector3.new(size * 0.6, 0, rng:NextNumber(-2, 2)), size * 0.5)
		end
	end
end

return Planet
