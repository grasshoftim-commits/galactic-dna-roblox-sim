--!strict
-- The horror planet: a foggy Halloween night over a crooked village, a graveyard, a dead forest,
-- a field of giant carved pumpkins and an abandoned carnival. HorrorMap decides where the large
-- things are, small ones are scattered around them. HorrorMansion adds the landmark; the rolling
-- pumpkins are drawn by the clients, see RoverFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local HorrorMansion = require(script.Parent.HorrorMansion)
local HorrorMap = require(ReplicatedStorage.Shared.Util.HorrorMap)
local HorrorShapes = require(script.Parent.HorrorShapes)
local HorrorVillage = require(script.Parent.HorrorVillage)
local HorrorWonders = require(script.Parent.HorrorWonders)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local HorrorPlanet = {}

local rgb = Color3.fromRGB
local NIGHT, BONE, MOSS = HorrorShapes.NIGHT, HorrorShapes.BONE, HorrorShapes.MOSS
local STONE, STONE_DARK = HorrorShapes.STONE, HorrorShapes.STONE_DARK
local PLANK_DARK = HorrorShapes.PLANK_DARK
local GLOW, EMBER, WINDOW = HorrorShapes.GLOW, HorrorShapes.EMBER, HorrorShapes.WINDOW
local GROUND, GROUND_DARK = rgb(62, 118, 108), rgb(48, 96, 94)
local CLIFF, CLIFF_DARK = rgb(70, 100, 104), rgb(46, 68, 78)
local SOIL = rgb(92, 82, 70)
local PINE = rgb(32, 74, 72)
local MIST = rgb(176, 226, 196)

local BASALT = Enum.Material.Basalt
local GRASS = Enum.Material.Grass
local GRIT = Enum.Material.Ground
local NEON = Enum.Material.Neon
local COBBLE = Enum.Material.Cobblestone
local TIMBER = Enum.Material.Wood

local RIM_SEGMENTS = 36

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, pyramid = DesertShapes.ghost, DesertShapes.pyramid
local paint = HorrorShapes.paint

local function frameOf(at: Vector3, degrees: number): CFrame
	return CFrame.new(HorrorMap.ORIGIN + at) * CFrame.Angles(0, math.rad(degrees), 0)
end

-- Layered cliffs, slanted slabs and black pines behind them; none where the mansion stands.
local function buildRim(root: Instance, rng: Random)
	local radius = HorrorMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - HorrorMap.MANSION.at).Magnitude > HorrorMap.MANSION.radius - 14 then
			local turn = CFrame.new(HorrorMap.ORIGIN) * CFrame.Angles(0, angle, 0)
			local height = rng:NextNumber(20, 40)
			local lean = CFrame.Angles(rng:NextNumber(-0.05, 0.08), rng:NextNumber(-0.1, 0.1), 0)
			local cliff = turn * CFrame.new(0, height / 2 - 6, -(radius - 2)) * lean
			local tint = CLIFF:Lerp(CLIFF_DARK, rng:NextNumber())
			part(root, V(width, height, 16), cliff, tint, BASALT)
			local top = cliff * CFrame.new(0, height / 2, 0)
			local cap = top * CFrame.Angles(0, 0, rng:NextNumber(-0.05, 0.05))
			trim(root, V(width + 1, 3, 18), cap, if i % 2 == 0 then MOSS else GROUND, GRASS)

			local tall = rng:NextNumber(50, 84)
			local ridge = turn
				* CFrame.new(rng:NextNumber(-6, 6), tall / 2 - 8, -(radius + 20))
				* CFrame.Angles(0.05, 0, rng:NextNumber(-0.08, 0.08))
			part(root, V(width + 6, tall, 22), ridge, CLIFF_DARK, GRIT)
			if i % 3 == 0 then
				-- Something in the rock watches everybody.
				for _, side in { -1, 1 } do
					local eye = cliff
						* CFrame.new(side * 5, height * 0.2, 8.6)
						* CFrame.Angles(0, math.pi, 0)
					local glow = if i % 2 == 0 then GLOW else WINDOW
					HorrorShapes.spike(root, eye, V(6, 3.6, 1), -side, glow)
				end
			elseif i % 3 == 1 then
				local face = top * CFrame.new(rng:NextNumber(-14, 14), 1.4, 2)
				HorrorShapes.lamp(root, face * CFrame.Angles(0, math.pi, 0), 5)
			end
			if i % 2 == 0 then
				local foot = ridge * CFrame.new(rng:NextNumber(-10, 10), tall / 2 - 3, 0)
				local size = rng:NextNumber(34, 52)
				local pine = Kit.look(root, "horror_pine", foot, Vector3.one * size / 46)
				pyramid(pine, foot, size * 0.5, size * 0.7, PINE, GRASS)
				local upper = foot
					* CFrame.new(0, size * 0.42, 0)
					* CFrame.Angles(0.04, 0.6, rng:NextNumber(-0.14, 0.14))
				pyramid(pine, upper, size * 0.34, size * 0.62, NIGHT, GRASS)
			else
				local slab = ridge * CFrame.new(0, tall * 0.42, -4) * CFrame.Angles(0.1, 0.5, 0.34)
				part(root, V(20, tall * 0.7, 14), slab, CLIFF, BASALT)
			end
		end
	end
end

-- Crooked slabs lead from the rockets around the well to the mansion.
local function buildRoad(root: Instance, rng: Random)
	local origin, well = HorrorMap.ORIGIN, HorrorMap.THINGS[1].at
	for i = 0, 23 do
		local z = 240 - i * 21.4
		local around = math.abs(z - well.Z)
		if around > 26 then
			local frame = CFrame.new(origin + V(rng:NextNumber(-1.4, 1.4), 0, z))
				* CFrame.Angles(0, rng:NextNumber(-0.06, 0.06), 0)
			local tint = if i % 2 == 0 then STONE else STONE_DARK
			paint(root, frame, 19 + i % 3, 20, 0.2 + i % 2 * 0.02, tint, COBBLE)
		end
	end
	local square = origin + well
	ghost(disc(root, 27, 0.2, square + V(0, 0.07, 0), STONE_DARK, COBBLE))
	ghost(disc(root, 21, 0.2, square + V(0, 0.16, 0), STONE, COBBLE))
	-- Trodden paths to the graveyard, the carnival and the pumpkin field.
	local ways = {
		{ V(-25, 0, 92), HorrorMap.GATE.at },
		{ V(25, 0, 109), V(165, 0, 140) },
		{ V(10, 0, -36), V(96, 0, -96) },
		{ V(-10, 0, -31), V(-117, 0, -100) },
	}
	for i, way in ways do
		local from, to = origin + way[1], origin + way[2]
		local length = (to - from).Magnitude
		paint(root, CFrame.lookAt((from + to) / 2, to), 10, length, 0.1 + i * 0.01, SOIL, GRIT)
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = HorrorMap.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = if layer % 2 == 0 then MOSS else GROUND_DARK
		local foot = CFrame.new(at + V(0, (layer - 1) * PlanetMap.HILL_STEP, 0))
			* CFrame.Angles(0, layer * 1.3, 0)
		local group = Kit.look(root, "horror_step", foot, V(radius / 20, 1, radius / 20))
		disc(group, radius, PlanetMap.HILL_STEP, at + V(0, y, 0), tint, GRASS)
	end
	-- Something small on top that everybody can walk through, turned to the rockets.
	local top = CFrame.new(at + V(0, hill.layers * PlanetMap.HILL_STEP, 0))
		* CFrame.Angles(0, math.pi + math.sin(index * 2) * 0.6, 0)
	if index % 3 == 0 then
		for i = -1, 1 do
			local turned = top
				* CFrame.new(i * 5, 0, math.abs(i) * 2)
				* CFrame.Angles(0, -i * 0.4, 0)
			HorrorShapes.lamp(root, turned, 3.4 - math.abs(i))
		end
	elseif index % 3 == 1 then
		HorrorShapes.tomb(root, top, 9, index, false)
		HorrorShapes.crow(root, top * CFrame.new(5, 0, -2), 1.3)
	else
		-- A dead stump whose cracks still glow.
		local stump = top * CFrame.new(0, 3, 0) * CFrame.Angles(0.1, 0, 0.14)
		local group = Kit.look(root, "horror_stump", top)
		trim(group, V(4, 8, 4), stump, PLANK_DARK, TIMBER)
		trim(group, V(3, 6, 3), stump * CFrame.new(0, 5, 0) * CFrame.Angles(0.3, 0.5, 0.3), NIGHT)
		trim(group, V(0.6, 6, 4.2), stump * CFrame.Angles(0, 0, 0.16), GLOW, NEON)
	end
end

local function buildYard(root: Instance, rng: Random)
	local yard, gate = HorrorMap.YARD, HorrorMap.GATE
	local frame = CFrame.new(HorrorMap.ORIGIN + yard.at)
	paint(root, frame, yard.width, yard.length, 0.14, rgb(56, 88, 84), GRASS)
	paint(root, frame, yard.width - 8, 12, 0.18, SOIL, GRIT)
	paint(root, frame * CFrame.new(-20, 0, 0), 12, yard.length - 10, 0.2, SOIL, GRIT)
	HorrorShapes.gate(
		root,
		frameOf(gate.at, -90),
		gate.half,
		gate.height,
		gate.radius * 1.8,
		"FRIEDHOF"
	)
	-- The side to the church stays open.
	local x, z = yard.width / 2, yard.length / 2
	local function fence(a: Vector3, b: Vector3)
		HorrorShapes.fence(root, frame * a, frame * b, rng)
	end
	fence(V(x, 0, -z), V(x, 0, -gate.half - 4))
	fence(V(x, 0, gate.half + 4), V(x, 0, z))
	fence(V(-x, 0, -z), V(x, 0, -z))
	fence(V(-x + 42, 0, z), V(x, 0, z))
	-- Small stones between the large ones.
	local placed: { Vector3 } = {}
	for i = 1, 60 do
		local offset = yard.at + V(rng:NextNumber(-52, 52), 0, rng:NextNumber(-50, 50))
		local free = #placed < 11 and not HorrorMap.isBlocked(offset, 7)
		free = free and math.abs(offset.Z - yard.at.Z) > 9
		for _, other in placed do
			free = free and (other - offset).Magnitude > 13
		end
		if free then
			table.insert(placed, offset)
			local at = frameOf(offset, -150 + rng:NextNumber(-25, 25))
			HorrorShapes.tomb(root, at, rng:NextNumber(6, 9), i, false)
		end
	end
end

local function buildField(root: Instance, rng: Random)
	local field = HorrorMap.FIELD
	local frame = CFrame.new(HorrorMap.ORIGIN + field.at)
	paint(root, frame, field.width, field.length, 0.14, SOIL, GRIT)
	for i = 0, 6 do
		-- Rows of vines, with pumpkins that are still growing.
		local z = (i - 3) * 16
		local row = frame * CFrame.new(0, 0, z) * CFrame.Angles(0, rng:NextNumber(-0.03, 0.03), 0)
		paint(root, row, field.width - 6, 5, 0.3, rgb(74, 66, 60), GRIT)
		for k = -2, 2 do
			local x = k * 25 + rng:NextNumber(-6, 6)
			local at = row * CFrame.new(x, 0, 0)
			if not HorrorMap.isBlocked(field.at + V(x, 0, z), 5) then
				local foot = at * CFrame.new(0, 0, 1.4) * CFrame.Angles(0, i + k, 0)
				local vine =
					Kit.look(root, "horror_gourd", foot, Vector3.one * (1.8 + (i + k) % 3 * 0.4))
				trim(vine, V(12, 0.8, 1), at * CFrame.new(0, 0.5, 1.4), MOSS, GRASS)
				trim(
					vine,
					V(3.4, 0.4, 3),
					at * CFrame.new(4.4, 1.6, 1) * CFrame.Angles(0.2, 0.5, 0),
					MOSS
				)
				if (i + k) % 2 == 0 then
					local face = at * CFrame.Angles(0, math.pi + rng:NextNumber(-0.7, 0.7), 0)
					HorrorShapes.lamp(root, face, rng:NextNumber(2, 3.4))
				end
			end
		end
	end
end

local function buildThing(root: Instance, thing: HorrorMap.Thing, index: number)
	local frame = frameOf(thing.at, thing.turn)
	local kind, height = thing.kind, thing.height
	if kind == "house" then
		HorrorVillage.house(root, frame, height, index)
	elseif kind == "church" then
		HorrorVillage.church(root, frame, height)
	elseif kind == "crypt" then
		HorrorVillage.crypt(root, frame, height)
	elseif kind == "tomb" then
		HorrorShapes.tomb(root, frame, height, index, true)
		if index % 2 == 0 then
			HorrorShapes.crow(root, frame * CFrame.new(-6, 0, -3) * CFrame.Angles(0, 0.7, 0), 1.3)
		end
	elseif kind == "tree" then
		HorrorShapes.tree(root, frame, height, index)
	elseif kind == "pumpkin" then
		HorrorShapes.pumpkin(root, frame, thing.radius, height)
		if thing.radius > 15 then
			local lamp = trim(root, Vector3.one, frame * CFrame.new(0, height * 0.4, -26), WINDOW)
			lamp.Transparency = 1
			Kit.light(lamp, EMBER, 52, 1.8)
		end
	elseif kind == "tent" then
		HorrorVillage.tent(root, frame, thing.radius, height)
	elseif kind == "ferris" then
		HorrorVillage.ferris(root, frame, height)
	elseif kind == "wagon" then
		HorrorVillage.wagon(root, frame, height)
	elseif kind == "booth" then
		HorrorVillage.booth(root, frame, height)
	elseif kind == "well" then
		HorrorVillage.well(root, frame, height)
	elseif kind == "kettle" then
		HorrorVillage.kettle(root, frame, height)
	elseif kind == "signpost" then
		HorrorVillage.signpost(root, frame, height)
	else
		HorrorShapes.lantern(root, frame, height, if index % 2 == 0 then GLOW else EMBER)
	end
end

-- The gate everybody walks through on the way from the rockets: two dead trunks with giant
-- pumpkins on top hold a crooked board.
local function buildArch(root: Instance)
	local arch = HorrorMap.ARCH
	local frame = CFrame.new(HorrorMap.ORIGIN + arch.at) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local foot = frame * V(side * arch.half, -1, 0)
		local knee = frame * V(side * (arch.half + 3), arch.height * 0.5, 0)
		local top = frame * V(side * (arch.half - 1), arch.height * 0.92, 0)
		-- Both legs are the same thing, turned to the middle.
		local turned = frame
			* CFrame.new(side * arch.half, 0, 0)
			* CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
		local leg = Kit.look(root, "horror_archleg", turned)
		Kit.beam(leg, foot, knee + V(0, 1, 0), 8, NIGHT, TIMBER)
		Kit.beam(leg, knee, top, 7, PLANK_DARK, TIMBER)
		for i = 0, 2 do
			local way = CFrame.Angles(0, i * 2.1, 0).LookVector
			local tip = frame * (V(side * arch.half, 0, 0) + way * 9)
			ghost(Kit.beam(leg, foot + V(0, 6, 0), tip, 3, NIGHT, TIMBER))
		end
		-- Both faces look at whoever comes from the rockets.
		HorrorShapes.pumpkin(root, CFrame.new(top) * frame.Rotation, 9, 17)
		local arm = frame * V(side * (arch.half - 17), arch.height * 0.95, 0)
		ghost(Kit.beam(leg, knee, arm, 2.6, NIGHT, TIMBER))
		HorrorShapes.hanging(root, arm - V(0, 3, 0), 7, 2, if side < 0 then GLOW else EMBER)
	end
	local board = frame * CFrame.new(0, arch.height * 0.94, 0) * CFrame.Angles(0, 0, 0.04)
	local group = Kit.look(root, "horror_archboard", frame * CFrame.new(0, arch.height * 0.94, 0))
	part(group, V(arch.half * 2 - 10, 3, 3), board * CFrame.new(0, 7, 0), NIGHT, TIMBER)
	for _, side in { -1, 1 } do
		local face = board * CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		local text = if side < 0 then "SPUKDORF" else "TRAU DICH!"
		local size = V(62, 13, 0.8)
		HorrorShapes.sign(root, size, face * CFrame.new(0, 0, -1), text)
	end
	HorrorShapes.crow(root, board * CFrame.new(-16, 8.5, 0), 2)
	HorrorShapes.crow(root, board * CFrame.new(12, 8.5, 0), 1.7)
end

local function buildSmallThings(root: Instance, rng: Random)
	local origin, radius = HorrorMap.ORIGIN, HorrorMap.RADIUS
	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 60 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 28)
			local offset = V(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = HorrorMap.isFree(offset, gap * 0.3)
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
	local function each(count: number, gap: number, build: (frame: CFrame, index: number) -> ())
		for i = 1, count do
			local at = spot(gap)
			if at then
				build(CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), i)
			end
		end
	end

	-- Lanterns out of pumpkins, mushrooms, candles, dry grass and crows; nobody trips over them.
	each(10, 24, function(frame, i)
		local turned = CFrame.new(frame.Position) * CFrame.Angles(0, math.pi + math.sin(i) * 0.9, 0)
		HorrorShapes.lamp(root, turned, rng:NextNumber(2, 3.6))
	end)
	each(9, 26, function(frame, i)
		local group = Kit.look(root, "horror_shroom", frame, Vector3.one * (1.5 + i % 3 * 0.3))
		for k = 0, 2 do
			local tall = 1.6 + (i + k) % 3 * 1.1
			local stem = frame * CFrame.new(k * 1.8 - 1.8, tall / 2, k % 2 * 1.8)
			trim(group, V(0.6, tall, 0.6), stem, BONE)
			local cap = stem * CFrame.new(0, tall / 2, 0) * CFrame.Angles(0.12, k, 0.12)
			trim(group, V(2.4, 0.9, 2.4), cap, if k == 1 then EMBER else GLOW, NEON)
		end
	end)
	each(7, 28, function(frame)
		local group = Kit.look(root, "horror_candles", frame, Vector3.one * 1.3)
		for k = 0, 2 do
			local tall = 1.4 + k * 0.9
			local candle = frame * CFrame.Angles(0, k * 2.1, 0) * CFrame.new(0, tall / 2, -1.1)
			trim(group, V(1, tall, 1), candle, BONE)
			local flame = candle * CFrame.new(0, tall / 2 + 0.5, 0) * CFrame.Angles(0, 0.8, 0.1)
			trim(group, V(0.5, 1, 0.5), flame, WINDOW, NEON)
		end
	end)
	each(8, 20, function(frame)
		local group = Kit.look(root, "horror_tuft", frame, Vector3.one * 2.1)
		for k = 0, 2 do
			local blade = frame * CFrame.Angles(0, k * 2.1, 0) * CFrame.new(0, 1.8, -0.8)
			local tint = if k == 0 then MOSS else GROUND_DARK
			trim(group, V(0.8, 4.6, 0.8), blade * CFrame.Angles(-0.4, 0, 0.1), tint, GRASS)
		end
	end)
	each(7, 30, function(frame)
		HorrorShapes.crow(root, frame, rng:NextNumber(1, 1.5))
	end)
	each(6, 44, function(frame)
		-- A forgotten piece of fence.
		local group = Kit.look(root, "horror_fence", frame * CFrame.new(-4.5, 0, 0))
		for k = -1, 1 do
			local post = frame * CFrame.new(k * 3.4, 2.4, 0) * CFrame.Angles(k * 0.12, 0, k * 0.1)
			trim(group, V(1, 6 - math.abs(k), 0.7), post, PLANK_DARK, TIMBER)
		end
		trim(
			group,
			V(9.6, 0.9, 0.6),
			frame * CFrame.new(0, 3, 0) * CFrame.Angles(0, 0, 0.14),
			NIGHT
		)
	end)
end

function HorrorPlanet.build(parent: Instance)
	local origin, radius = HorrorMap.ORIGIN, HorrorMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "HorrorPlanet"
	local rng = Random.new(31)

	disc(root, radius, 6, origin - V(0, 3, 0), GROUND, GRASS)
	-- Darker and lighter ground; each a little higher than the last, so that none of them flicker.
	for i = 1, 16 do
		local out = radius * (0.15 + i * 0.045)
		local at = origin + V(math.cos(i * 2.4) * out, -0.06 + i * 0.006, math.sin(i * 2.4) * out)
		local tint = if i % 3 == 0 then MOSS:Lerp(GROUND, 0.4) else GROUND_DARK
		ghost(disc(root, rng:NextNumber(18, 34), 0.2, at, tint, if i % 2 == 0 then GRIT else GRASS)).Name =
			Contract.GROUND_PATCH
	end

	buildRim(root, rng)
	HorrorMansion.build(root)
	buildRoad(root, rng)
	buildYard(root, rng)
	buildField(root, rng)
	buildArch(root)
	for index, hill in HorrorMap.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in HorrorMap.THINGS do
		buildThing(root, thing, index)
	end
	HorrorWonders.build(root)
	buildSmallThings(root, rng)
	local fogs = {
		V(-180, 0, 65),
		V(-178, 0, -105),
		V(-105, 0, -31),
		V(157, 0, -63),
		V(188, 0, 94),
		V(0, 0, -209),
		V(-63, 0, 115),
		V(73, 0, 73),
	}
	for _, at in fogs do
		HorrorShapes.mist(root, origin + at, 60, MIST)
	end
	root.Parent = parent
end

return HorrorPlanet
