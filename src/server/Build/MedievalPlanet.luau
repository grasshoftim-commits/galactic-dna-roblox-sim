--!strict
-- The medieval planet: a road from the rockets past the village, the market and the tournament to
-- the castle. MedievalMap decides where the large things are, small ones are scattered around them.
-- MedievalCastle adds the landmark and the archers; their arrows are drawn by the clients.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local MedievalCastle = require(script.Parent.MedievalCastle)
local MedievalMap = require(ReplicatedStorage.Shared.Util.MedievalMap)
local MedievalQuarters = require(script.Parent.MedievalQuarters)
local MedievalShapes = require(script.Parent.MedievalShapes)
local MedievalWonders = require(script.Parent.MedievalWonders)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)

local MedievalPlanet = {}

local rgb = Color3.fromRGB
local MEADOW, MEADOW_DARK = rgb(116, 176, 78), rgb(94, 154, 70)
local EARTH, PATH = rgb(140, 100, 62), rgb(196, 160, 112)
local SAND = rgb(232, 196, 130)
local WATER = rgb(48, 140, 224)
local ROCK = rgb(134, 130, 132)
local STONE, STONE_DARK = MedievalShapes.STONE, MedievalShapes.STONE_DARK
local STONE_PALE = MedievalShapes.STONE_PALE
local WOOD, WOOD_DARK = MedievalShapes.WOOD, MedievalShapes.WOOD_DARK
local RED, BLUE, GOLD = MedievalShapes.RED, MedievalShapes.BLUE, MedievalShapes.GOLD
local GREEN, LEAF, STRAW = MedievalShapes.GREEN, MedievalShapes.LEAF, MedievalShapes.STRAW
local TINTS = { RED, BLUE, GOLD, rgb(150, 70, 210), rgb(240, 130, 40) }

local GRASS = Enum.Material.Grass
local GROUND = Enum.Material.Ground
local COBBLE = Enum.Material.Cobblestone
local ROUGH = Enum.Material.Slate
local PLANKS = Enum.Material.WoodPlanks
local TIMBER = Enum.Material.Wood
local NEON = Enum.Material.Neon

local RIM_SEGMENTS = 44
local DRAGON_SEGMENT = 5 -- no peak there, it would hide the dragon

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = MedievalShapes.ghost, MedievalShapes.up

local function frameOf(at: Vector3, degrees: number): CFrame
	return CFrame.new(MedievalMap.ORIGIN + at) * CFrame.Angles(0, math.rad(degrees), 0)
end

-- Colour on the ground whose upper side lies at `top`.
local function paint(
	root: Instance,
	frame: CFrame,
	width: number,
	length: number,
	top: number,
	color: Color3,
	material: Enum.Material
)
	trim(root, V(width, 0.2, length), frame * CFrame.new(0, top - 0.1, 0), color, material)
end

-- Wooded cliffs, and here and there a piece of an old border wall with a beacon.
local function buildRim(root: Instance, rng: Random)
	local radius = MedievalMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - MedievalMap.CASTLE.at).Magnitude > MedievalMap.CASTLE.radius - 16 then
			local turn = CFrame.new(MedievalMap.ORIGIN) * CFrame.Angles(0, angle, 0)
			local fort = i % 6 == 0
			local height = if fort then 26 else rng:NextNumber(18, 34)
			local cliff = turn
				* CFrame.new(0, height / 2 - 6, -(radius - 3))
				* CFrame.Angles(0, rng:NextNumber(-0.06, 0.06), 0)
			local front = V(width, height, 16)
			part(root, front, cliff, if fort then STONE else ROCK, if fort then COBBLE else ROUGH)
			local top = cliff * CFrame.new(0, height / 2, 0)
			if fort then
				for k = -2, 2 do
					local tooth = top * CFrame.new(k * 9.6, 2, -6)
					trim(root, V(5.4, 4.4, 3), tooth, STONE_PALE, COBBLE)
				end
				local banner = cliff * CFrame.new(0, 2, 8.4) * CFrame.Angles(0, math.pi, 0)
				MedievalShapes.banner(root, banner, 8, 15, if i % 12 == 0 then RED else BLUE)
				MedievalShapes.torch(root, top, 6, i % 12 == 0)
			else
				trim(root, V(width + 1, 3.4, 18), top, if i % 2 == 0 then GREEN else LEAF, GRASS)
			end

			local tall = rng:NextNumber(44, 78)
			local hill = turn * CFrame.new(rng:NextNumber(-6, 6), tall / 2 - 6, -(radius + 18))
			local shade = GREEN:Lerp(rgb(40, 96, 70), rng:NextNumber(0, 0.9))
			part(root, V(width + 2, tall, 26), hill, shade, GRASS)
			if i % 2 == 0 then
				local foot = hill * V(rng:NextNumber(-10, 10), tall / 2 - 1, 0)
				MedievalShapes.pine(root, foot, rng:NextNumber(30, 48), angle)
			elseif i % 4 == 1 and i ~= DRAGON_SEGMENT then
				local peak = turn * CFrame.new(0, tall - 12, -(radius + 26))
				local size, high = rng:NextNumber(46, 64), rng:NextNumber(50, 90)
				local scale = V(size, high, size) / 100
				local mountain = Kit.look(root, "medieval_mountain", peak, scale)
				MedievalShapes.spire(mountain, peak, size, high, ROCK)
			end
		end
	end
end

local function buildRoad(root: Instance)
	local origin = MedievalMap.ORIGIN
	for i = 0, 17 do
		local z = 280 - i * 33.2
		-- Around the statue it is a square.
		local wide = if i % 2 == 0 then 17 else 16
		paint(root, CFrame.new(origin + V(0, 0, z)), wide, 34, 0.13 + i % 2 * 0.02, PATH, COBBLE)
	end
	for i, square in { V(0, 0, 83), V(0, 0, 184) } do
		local radius = if i == 1 then 34 else 26
		ghost(disc(root, radius, 0.2, up(origin + square, 0.08), STONE_PALE, COBBLE))
		ghost(disc(root, radius - 3, 0.2, up(origin + square, 0.12), PATH, COBBLE))
	end
	for i, way in MedievalMap.WAYS do
		local from, to = origin + way[1], origin + way[2]
		local frame = CFrame.lookAt((from + to) / 2, to)
		paint(root, frame, 10, (to - from).Magnitude + 5, 0.04 + i * 0.01, EARTH, GROUND)
	end
end

local function buildRiver(root: Instance)
	local way, half = MedievalMap.RIVER, MedievalMap.RIVER_HALF
	for i = 2, #way.points do
		local from, to = way.points[i - 1], way.points[i]
		local length = (to - from).Magnitude
		local frame = CFrame.lookAt(MedievalMap.ORIGIN + (from + to) / 2, MedievalMap.ORIGIN + to)
		paint(root, frame, half * 2 + 5, length + 5, 0.03 + i % 2 * 0.01, EARTH, GROUND)
		paint(root, frame, half * 2, length + 4, 0.16 + i % 2 * 0.01, WATER, Enum.Material.Glass)
		paint(root, frame, half * 1.2, length + 3, 0.2, rgb(74, 166, 240), Enum.Material.Glass)
	end
	for _, bridge in MedievalMap.BRIDGES do
		local size = MedievalMap.BRIDGE
		local frame = CFrame.new(MedievalMap.ORIGIN + bridge)
		MedievalShapes.bridge(root, frame, size.width, size.length)
	end
	for _, boat in MedievalMap.BOATS do
		MedievalQuarters.boat(root, frameOf(boat.at, boat.turn), boat.bank)
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = MedievalMap.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = if layer % 2 == 0 then LEAF else GREEN:Lerp(LEAF, layer / hill.layers)
		local foot = CFrame.new(up(at, (layer - 1) * PlanetMap.HILL_STEP))
			* CFrame.Angles(0, layer * 1.3, 0)
		local group = Kit.look(root, "medieval_step", foot, V(radius / 20, 1, radius / 20))
		disc(group, radius, PlanetMap.HILL_STEP, up(at, y), tint, GRASS)
	end
	local top = up(at, hill.layers * PlanetMap.HILL_STEP)
	if index % 3 == 0 then
		MedievalShapes.flag(root, CFrame.new(top), 18, TINTS[index % #TINTS + 1])
	elseif index % 3 == 1 then
		-- Stones of a forgotten circle.
		for i = 0, 4 do
			local foot = CFrame.new(top) * CFrame.Angles(0, i * 1.257, 0) * CFrame.new(0, 0, -7)
			local stone = Kit.look(root, "medieval_menhir", foot)
			trim(stone, V(2.6, 6, 1.6), foot * CFrame.new(0, 2.6, 0), STONE_DARK, ROUGH)
		end
	end
end

local function buildTournament(root: Instance, rng: Random)
	local field, stand = MedievalMap.TOURNAMENT, MedievalMap.STAND
	local frame = CFrame.new(MedievalMap.ORIGIN + field.at)
	paint(root, frame, field.width + 4, field.length + 4, 0.09, WOOD_DARK, GROUND)
	paint(root, frame, field.width, field.length, 0.14, SAND, Enum.Material.Sand)
	-- Barrier between the riders.
	for i = -4, 4 do
		local x = i * 9
		local piece = Kit.look(root, "medieval_barrier", frame * CFrame.new(x, 0, 0))
		part(
			piece,
			V(9, 3.4, 1),
			frame * CFrame.new(x, 3, 0),
			if i % 2 == 0 then RED else rgb(255, 250, 238),
			PLANKS
		)
		part(piece, V(1.2, 6, 1.6), frame * CFrame.new(x - 4.5, 3, 0), WOOD_DARK, TIMBER)
	end
	for i, corner in { V(-1, 0, -1), V(1, 0, -1), V(-1, 0, 1), V(1, 0, 1) } do
		local at = frame * CFrame.new(corner * V(field.width / 2, 0, field.length / 2))
		MedievalShapes.flag(root, at, 26, TINTS[i])
	end
	-- Two targets with a shield.
	for _, side in { -1, 1 } do
		local at = frame * CFrame.new(side * 40, 0, 15)
		local turned = at * CFrame.Angles(0, if side < 0 then math.pi else 0, 0)
		local target = Kit.look(root, "medieval_quintain", turned)
		trim(target, V(1.2, 10, 1.2), at * CFrame.new(0, 5, 0), WOOD_DARK, TIMBER)
		trim(target, V(8, 1, 1), at * CFrame.new(0, 9, 0), WOOD, TIMBER)
		trim(
			target,
			V(1, 4.6, 4),
			at * CFrame.new(side * 3.6, 7, 0),
			if side < 0 then BLUE else RED
		)
		trim(target, V(1.2, 1.4, 1.2), at * CFrame.new(side * 3.6, 7, 0), GOLD)
	end
	-- The stand of the nobles.
	local house = CFrame.new(MedievalMap.ORIGIN + stand.at)
	root = Kit.look(root, "medieval_stand", house)
	for row = 0, 2 do
		local step = house * CFrame.new(0, 1.5 + row * 1.6, -4 + row * 5)
		part(
			root,
			V(stand.width, 3 + row * 3.2, 5),
			step,
			if row % 2 == 0 then WOOD else WOOD_DARK,
			PLANKS
		)
		if row < 2 then
			for i = 1, 7 do
				local x = (i - 4) * 7.4 + rng:NextNumber(-1, 1)
				local seat = step * CFrame.new(x, 1.5 + row * 1.6, 0)
				trim(
					root,
					V(3.4, 4.4, 2.6),
					seat * CFrame.new(0, 2.2, 0),
					TINTS[rng:NextInteger(1, 5)]
				)
				trim(root, V(2.4, 2.4, 2.4), seat * CFrame.new(0, 5.6, 0), rgb(255, 214, 170))
			end
		end
	end
	for i = -3, 3 do
		local tint = if i % 2 == 0 then RED else rgb(255, 250, 238)
		local cloth = house * CFrame.new(i * 8.2, 19, 1) * CFrame.Angles(0.16, 0, 0)
		trim(root, V(8.2, 0.7, 20), cloth, tint, Enum.Material.Fabric)
		if i % 3 == 0 then
			part(root, V(1.2, 20, 1.2), house * CFrame.new(i * 8.2, 10, 8), WOOD_DARK, TIMBER)
			part(root, V(1.2, 18, 1.2), house * CFrame.new(i * 8.2, 9, -7), WOOD_DARK, TIMBER)
		end
	end
end

local function buildField(root: Instance)
	local field = MedievalMap.FIELD
	local frame = CFrame.new(MedievalMap.ORIGIN + field.at)
	paint(root, frame, field.width, field.length, 0.08, EARTH, GROUND)
	for i = 0, 6 do
		local row = frame * CFrame.new(0, 0, (i - 3) * 7.2)
		if i % 2 == 0 then
			for k = 0, 3 do
				local foot = row
					* CFrame.new((k - 1.5) * 17, 0, 0)
					* CFrame.Angles(0, k * math.pi, 0)
				local wheat = Kit.look(root, "medieval_wheat", foot)
				trim(wheat, V(17, 2.6, 2.6), foot * CFrame.new(0, 1.3, 0), STRAW, GRASS)
			end
		else
			trim(root, V(field.width - 8, 0.7, 3), row * CFrame.new(0, 0.3, 0), WOOD, GROUND)
			for k = -2, 2 do
				local foot = row * CFrame.new(k * 13, 0.6, 0) * CFrame.Angles(0, i + k * 2, 0)
				local plant = Kit.look(root, "medieval_pumpkin", foot)
				trim(
					plant,
					V(2.4, 2, 2.4),
					foot * CFrame.new(0, 0.6, 0),
					if k % 2 == 0 then rgb(240, 120, 30) else LEAF
				)
			end
		end
	end
	-- Scarecrow.
	local crow = frame * CFrame.new(10, 0, 7.2)
	root = Kit.look(root, "medieval_scarecrow", crow)
	trim(root, V(0.8, 10, 0.8), crow * CFrame.new(0, 5, 0), WOOD_DARK, TIMBER)
	trim(root, V(9, 1.6, 1.6), crow * CFrame.new(0, 7, 0), BLUE, Enum.Material.Fabric)
	trim(root, V(3.4, 4.6, 2), crow * CFrame.new(0, 6, 0), RED, Enum.Material.Fabric)
	trim(root, V(2.6, 2.6, 2.6), crow * CFrame.new(0, 10, 0), STRAW, GRASS)
	trim(root, V(4.6, 0.6, 4.6), crow * CFrame.new(0, 11.4, 0), WOOD_DARK)
	trim(root, V(2.2, 2, 2.2), crow * CFrame.new(0, 12.4, 0), WOOD_DARK)
end

local function buildGraveyard(root: Instance, rng: Random)
	local yard = MedievalMap.GRAVEYARD
	local frame = CFrame.new(MedievalMap.ORIGIN + yard.at)
	paint(root, frame, yard.width, yard.length, 0.07, rgb(74, 96, 70), GRASS)
	for i = 0, 11 do
		local x, z = (i % 4 - 1) * 13 + 6, (i // 4 - 1) * 17 + 4
		local offset = yard.at + V(x, 0, z)
		if not MedievalMap.isBlocked(offset, 4) then
			local at = frame * CFrame.new(x, 0, z) * CFrame.Angles(0, rng:NextNumber(-0.3, 0.3), 0)
			MedievalShapes.tomb(root, at, i)
		end
	end
	for i = 0, 2 do
		-- Dead trees and cold little lights.
		local foot = frame * CFrame.new(30, 0, i * 24 - 26) * CFrame.Angles(0, i * 2, 0)
		local tree = Kit.look(root, "medieval_deadtree", foot)
		ghost(Kit.beam(tree, foot * V(0, 0, 0), foot * V(1, 11, 0), 2, WOOD_DARK, TIMBER))
		ghost(Kit.beam(tree, foot * V(1, 10, 0), foot * V(6, 17, 1), 1.1, WOOD_DARK, TIMBER))
		ghost(Kit.beam(tree, foot * V(1, 8, 0), foot * V(-5, 15, -1), 1.1, WOOD_DARK, TIMBER))
		local light = frame * CFrame.new(i * 18 - 14, 4 + i, i * 9 - 14)
		trim(root, V(1.2, 1.8, 1.2), light, rgb(120, 255, 170), NEON)
	end
	for _, side in { -1, 1 } do
		for i = -3, 3 do
			local foot = frame * CFrame.new(i * 11, 0, side * yard.length / 2)
			local fence = Kit.look(root, "medieval_fence", foot)
			local iron, metal = MedievalShapes.IRON, Enum.Material.Metal
			trim(fence, V(1, 4.4, 1), foot * CFrame.new(0, 2.2, 0), iron, metal)
			trim(fence, V(11, 0.5, 0.5), foot * CFrame.new(0, 3.2, 0), iron, metal)
		end
	end
end

local function buildThing(root: Instance, thing: MedievalMap.Thing, index: number)
	local frame = frameOf(thing.at, thing.turn)
	local kind, height = thing.kind, thing.height
	local tint = TINTS[index % #TINTS + 1]
	if kind == "house" then
		MedievalShapes.house(root, frame, height, index)
		if index % 2 == 0 then
			MedievalWonders.chimney(root, frame, height)
		end
	elseif kind == "forge" then
		MedievalShapes.forge(root, frame, height)
	elseif kind == "mill" then
		MedievalShapes.mill(root, frame, height)
		MedievalShapes.sails(root, frame, height)
	elseif kind == "well" then
		MedievalShapes.well(root, frame, height)
	elseif kind == "tent" then
		MedievalShapes.tent(root, frame, height, index)
	elseif kind == "pavilion" then
		MedievalShapes.pavilion(root, frame, height, tint)
	elseif kind == "watch" then
		MedievalShapes.watchTower(root, frame, height, if index % 2 == 0 then RED else BLUE)
	elseif kind == "statue" then
		MedievalShapes.statue(root, frame, height)
	elseif kind == "grove" then
		for i = 0, 3 do
			-- The last one stands in the middle and is the tallest.
			local out = if i == 3 then 0 else thing.radius * 0.66
			local foot = (frame * CFrame.Angles(0, i * 2.1, 0)) * V(0, 0, -out)
			local tall = height * (if i == 3 then 1.1 else 0.66 + i * 0.1)
			MedievalShapes.pine(root, foot, tall, i)
		end
	elseif kind == "oak" then
		MedievalShapes.oak(root, frame, height)
	elseif kind == "crypt" then
		MedievalShapes.crypt(root, frame, height)
	elseif kind == "ruin" then
		MedievalShapes.ruin(root, frame, height)
	elseif kind == "catapult" then
		MedievalShapes.catapult(root, frame, height)
	elseif kind == "siege" then
		MedievalShapes.siegeTower(root, frame, height)
	elseif kind == "sword" then
		MedievalShapes.swordInStone(root, frame, height)
	elseif kind == "skeleton" then
		MedievalShapes.dragonBones(root, frame, height)
	elseif kind == "table" then
		MedievalWonders.roundTable(root, frame)
	elseif kind == "camp" then
		MedievalWonders.camp(root, frame)
	elseif kind == "targets" then
		MedievalWonders.targets(root, frame)
	elseif kind == "rack" then
		MedievalWonders.rack(root, frame)
	elseif kind == "wizard" then
		MedievalWonders.wizard(root, frame, height)
	elseif kind == "helm" then
		MedievalWonders.helm(root, frame, height)
	elseif kind == "mimic" then
		MedievalWonders.mimic(root, frame, height)
	elseif kind == "lion" then
		MedievalWonders.lion(root, frame)
	elseif kind == "watermill" then
		MedievalQuarters.watermill(root, frame, height)
	elseif kind == "pasture" then
		MedievalQuarters.pasture(root, frame)
	elseif kind == "goods" then
		MedievalQuarters.goods(root, frame, index)
	elseif kind == "rampart" then
		MedievalQuarters.rampart(root, frame, height)
	elseif kind == "bastion" then
		MedievalQuarters.bastion(root, frame, height, tint)
	elseif kind == "abbey" then
		MedievalQuarters.abbey(root, frame)
	elseif kind == "stones" then
		MedievalQuarters.stones(root, frame)
	else
		MedievalShapes.hay(root, frame, height)
	end
end

-- Palisade with an open gate, the first thing everybody sees.
local function buildGate(root: Instance)
	local gate = MedievalMap.GATE
	local frame = CFrame.new(MedievalMap.ORIGIN + gate.at) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local foot = frame * CFrame.new(side * gate.half, 0, 0)
		local tower = Kit.look(root, "medieval_gatetower", foot)
		part(tower, V(9, gate.height, 9), foot * CFrame.new(0, gate.height / 2, 0), STONE, COBBLE)
		part(tower, V(11, 4, 11), foot * CFrame.new(0, 2, 0), STONE_DARK, COBBLE)
		part(tower, V(11.6, 2.4, 11.6), foot * CFrame.new(0, gate.height, 0), STONE_PALE, COBBLE)
		local roof = foot * CFrame.new(0, gate.height + 1, 0)
		MedievalShapes.spire(tower, roof, 14, 15, if side < 0 then RED else BLUE)
		local cloth = foot * CFrame.new(0, gate.height * 0.58, -5)
		MedievalShapes.banner(tower, cloth, 6.4, 17, if side < 0 then RED else BLUE)
		MedievalShapes.torch(root, foot * CFrame.new(-side * 6.4, 9, -2), 0, true)
	end
	local beam = frame * CFrame.new(0, gate.height * 0.86, 0)
	local bar = Kit.look(root, "medieval_gatebeam", beam)
	part(bar, V(gate.half * 2 - 9, 3, 4), beam, WOOD_DARK, TIMBER)
	local board = trim(root, V(42, 8, 1.4), beam * CFrame.new(0, -4, -2), WOOD, PLANKS)
	local label = Kit.text(board, "KÖNIGREICH DER RITTER", rgb(255, 226, 150))
	label.Font = Enum.Font.Fantasy
	local surface = label.Parent :: SurfaceGui
	surface.PixelsPerStud = 14
end

local function buildSmallThings(root: Instance, rng: Random)
	local origin, radius = MedievalMap.ORIGIN, MedievalMap.RADIUS
	local taken: { Vector3 } = {}
	local function each(count: number, gap: number, build: (frame: CFrame, index: number) -> ())
		for i = 1, count do
			for _ = 1, 60 do
				local angle = rng:NextNumber(0, math.pi * 2)
				local distance = math.sqrt(rng:NextNumber()) * (radius - 28)
				local offset = V(math.cos(angle) * distance, 0, math.sin(angle) * distance)
				local free = MedievalMap.isFree(offset, gap * 0.3)
				for _, other in taken do
					free = free and (other - offset).Magnitude >= gap
				end
				if free then
					table.insert(taken, offset)
					local turn = CFrame.Angles(0, rng:NextNumber(0, 6.28), 0)
					build(CFrame.new(origin + offset) * turn, i)
					break
				end
			end
		end
	end

	-- Carts, barrels, bushes with flowers, signposts, stones and mushrooms.
	each(5, 40, function(frame)
		MedievalQuarters.cart(root, frame)
	end)
	each(9, 26, function(frame)
		MedievalQuarters.barrels(root, frame)
	end)
	each(16, 24, function(frame, i)
		local size = rng:NextNumber(3.4, 6)
		local group = Kit.look(root, "medieval_bush", frame, Vector3.one * (size / 2.9))
		trim(
			group,
			V(size * 1.4, size * 0.8, size),
			frame * CFrame.new(0, size * 0.36, 0),
			GREEN,
			GRASS
		)
		local bloom = frame * CFrame.new(size * 0.2, size * 0.8, 0)
		trim(group, V(size * 0.8, 0.8, size * 0.6), bloom, TINTS[i % #TINTS + 1])
	end)
	each(7, 40, function(frame)
		local group = Kit.look(root, "medieval_sign", frame)
		trim(group, V(0.9, 9, 0.9), frame * CFrame.new(0, 4.5, 0), WOOD_DARK, TIMBER)
		trim(group, V(6, 1.8, 0.5), frame * CFrame.new(1.8, 7.6, -0.5), WOOD, PLANKS)
		trim(group, V(5, 1.8, 0.5), frame * CFrame.new(-1.4, 5.4, -0.5), WOOD, PLANKS)
	end)
	each(12, 24, function(frame)
		local size = rng:NextNumber(3, 7)
		local group = Kit.look(root, "medieval_boulder", frame, Vector3.one * (size / 6))
		local lean = CFrame.Angles(rng:NextNumber(-0.4, 0.4), 0, 0.3)
		part(
			group,
			V(size * 1.1, size * 0.8, size),
			frame * CFrame.new(0, size * 0.2, 0) * lean,
			ROCK,
			ROUGH
		)
	end)
	each(7, 40, function(frame)
		local group = Kit.look(root, "medieval_shroom", frame, Vector3.one * 1.3)
		for i = 0, 2 do
			local high = 2.4 - i * 0.5
			local at = frame * V(i * 1.8 - 1.8, 0, i % 2 * 1.4)
			ghost(disc(group, 0.4, high, up(at, high / 2), rgb(255, 244, 224)))
			ghost(disc(group, 1.2, 0.7, up(at, high), RED))
		end
	end)
	each(7, 40, function(frame, i)
		MedievalShapes.torch(root, frame, 8, i == 1)
	end)
	each(9, 18, function(frame, i)
		MedievalWonders.sheep(root, frame, i)
	end)
end

function MedievalPlanet.build(parent: Instance)
	local origin, radius = MedievalMap.ORIGIN, MedievalMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "MedievalPlanet"
	local rng = Random.new(41)

	disc(root, radius, 6, origin - V(0, 3, 0), MEADOW, GRASS)
	-- Darker meadows; each a little higher than the last, so that none of them flicker.
	for i = 1, 16 do
		local angle, distance =
			rng:NextNumber(0, math.pi * 2), math.sqrt(rng:NextNumber()) * (radius - 50)
		local at = origin + V(math.cos(angle) * distance, 0, math.sin(angle) * distance)
		local tint = MEADOW:Lerp(MEADOW_DARK, rng:NextNumber(0.5, 1))
		ghost(disc(root, rng:NextNumber(14, 34), 0.1, up(at, -0.045 + i * 0.00225), tint, GRASS)).Name =
			Contract.GROUND_PATCH
	end

	buildRim(root, rng)
	MedievalCastle.build(root)
	buildRoad(root)
	buildRiver(root)
	buildField(root)
	buildGraveyard(root, rng)
	buildTournament(root, rng)
	for index, hill in MedievalMap.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in MedievalMap.THINGS do
		buildThing(root, thing, index)
	end
	buildGate(root)
	MedievalWonders.build(root)
	buildSmallThings(root, rng)
	root.Parent = parent
end

return MedievalPlanet
