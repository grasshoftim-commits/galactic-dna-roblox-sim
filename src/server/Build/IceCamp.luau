--!strict
-- Traces of people on the ice age planet: a longship that the ice has caught, camps with a fire,
-- sledges, carved totems and holes for fishing. And fountains that froze while they sprang.
-- IceMap says where the solid ones are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local IceShapes = require(script.Parent.IceShapes)
local Kit = require(script.Parent.Kit)

local IceCamp = {}

type Pen = DetailKit.Pen

local SNOW, PALE, ICE = IceShapes.SNOW, IceShapes.PALE, IceShapes.ICE
local DEEP, CYAN, VIOLET = IceShapes.DEEP, IceShapes.CYAN, IceShapes.VIOLET
local ROCK = IceShapes.ROCK
local OAK = Color3.fromRGB(142, 88, 54)
local OAK_DARK = Color3.fromRGB(98, 58, 42)
local RED = Color3.fromRGB(214, 52, 62)
local CREAM = Color3.fromRGB(250, 236, 206)
local GOLD = Color3.fromRGB(255, 196, 70)
local IRON = Color3.fromRGB(88, 98, 128)
local FIRE = Color3.fromRGB(255, 130, 40)
local ORANGE = Color3.fromRGB(255, 122, 48)
local TEAL = Color3.fromRGB(36, 168, 168)
local COAL = Color3.fromRGB(34, 38, 60)

local PLANKS = Enum.Material.WoodPlanks
local WOOD = Enum.Material.Wood
local CLOTH = Enum.Material.Fabric
local STEEL = Enum.Material.Metal
local CLEAR = Enum.Material.Ice
local GLACIER = Enum.Material.Glacier
local POWDER = Enum.Material.Snow
local NEON = Enum.Material.Neon

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- Longship with a dragon at its bow; it leans to one side, the sail is torn.
local function buildShip(root: Instance)
	local ship = IceMap.SHIP
	local ground = C(IceMap.ORIGIN + ship.at) * turn(0, math.rad(ship.turn), 0)
	local deck = ground * C(0, 3, 0) * turn(0.07, 0, 0.17)
	local pen = DetailKit.pen(Kit.look(root, "ice_ship", deck), deck)
	local half = ship.half - 3

	-- Outline of the hull, from the stern (1) to the bow (-1).
	local function edge(share: number, side: number, y: number): Vector3
		local wide = 8.4 * math.sqrt(math.max(1 - share * share, 0.02)) * (0.72 + y * 0.045)
		return V(side * wide, y + share * share * 7, share * half)
	end
	local pieces = 6
	for _, side in { -1, 1 } do
		for i = 1, pieces do
			local a, b = -1 + (i - 1) * 2 / pieces, -1 + i * 2 / pieces
			for row = 0, 1 do
				local y = 0.6 + row * 3.8
				local from, to = edge(a, side, y), edge(b, side, y)
				local tint = if row == 0 then OAK_DARK else OAK
				local plank = pen.bar(from, to, 1.2, tint, PLANKS)
				plank.Size = V(1.2, 4.3, plank.Size.Z + 0.8)
				plank.CanCollide = true
			end
			local rail = pen.bar(edge(a, side, 6.8), edge(b, side, 6.8), 0.9, GOLD, WOOD)
			rail.Size += V(0, 0, 0.6)
		end
		-- Shields along the rail.
		for i = -2, 2 do
			local at = edge(i * 0.27, side, 5.6) + V(side * 1, 0, 0)
			local face = C(at) * turn(0, -side * math.pi / 2, 0)
			pen.wheel(2.1, 0.5, face, if i % 2 == 0 then RED else TEAL, PLANKS)
			pen.wheel(0.7, 0.9, face, GOLD, STEEL)
		end
	end
	pen.solid(V(11, 1, half * 1.3), C(0, 2, 0), OAK_DARK, PLANKS)
	pen.solid(V(5, 1, half * 1.8), C(0, 2.4, 0), OAK_DARK, PLANKS)

	-- Neck and head of the dragon.
	local neck =
		{ V(0, 5, -half), V(0, 13, -half - 3.4), V(0, 20, -half - 1.4), V(0, 24, -half - 5) }
	for i = 2, #neck do
		pen.bar(neck[i - 1], neck[i], 3.2 - i * 0.35, if i == 3 then OAK_DARK else OAK, WOOD)
	end
	local head = C(0, 24.6, -half - 6.6)
	pen.block(V(3.2, 3, 5), head, OAK, WOOD)
	pen.block(V(2.4, 1.2, 4), head * C(0, 0, -4) * turn(0.1, 0, 0), OAK, WOOD)
	pen.block(V(2.2, 0.8, 3.6), head * C(0, -1.5, -3.4) * turn(-0.24, 0, 0), RED, WOOD)
	for _, side in { -1, 1 } do
		pen.glow(V(0.4, 0.9, 1.1), head * C(side * 1.65, 0.6, -1.2), CYAN)
		pen.bar(head * V(side, 1.2, 1), head * V(side * 2, 4.4, 3.4), 0.7, GOLD, STEEL)
	end
	for i = 0, 2 do
		local y = 11 + i * 4.4
		pen.wedge(V(0.7, 3, 2.6), C(0, y, -half - 0.6 + i * 0.4), RED, WOOD)
	end
	-- Curled stern.
	pen.bar(V(0, 5, half), V(0, 15, half + 3), 2, OAK, WOOD)
	pen.bar(V(0, 15, half + 3), V(0, 18, half - 0.6), 1.5, OAK, WOOD)

	-- Mast with a crow's nest and a striped sail.
	pen.drum(0.95, 40, C(0, 22, 1), OAK_DARK, WOOD).CanCollide = true
	pen.drum(2.2, 2.2, C(0, 40, 1), OAK, PLANKS)
	-- The wind has turned the yard, so that everybody sees the sail from the rockets.
	local yard = C(0, 0, 1) * turn(0, 0.85, 0)
	pen.drum(0.6, 27, yard * C(0, 36, -1) * turn(0, 0, math.pi / 2), OAK_DARK, WOOD)
	for i = -2, 2 do
		local long = 21 - math.abs(i) * 2.6 - (if i == 1 then 7 else 0)
		local bulge = -2.4 + math.abs(i) * 0.5
		local sheet = yard * C(i * 4.8, 35.6 - long / 2, bulge) * turn(0.07, 0, 0)
		pen.block(V(4.9, long, 0.5), sheet, if i % 2 == 0 then RED else CREAM, CLOTH)
		if i % 2 == 0 then
			local drop = yard * C(i * 4.8 + 1, 34 - long, bulge - 0.6)
			pen.wedge(V(0.7, 3.4, 0.7), drop * turn(math.pi, 0, 0), PALE, CLEAR)
		end
	end
	pen.block(V(0.4, 3, 6), C(0, 43.6, 4.2), RED, CLOTH)
	for _, side in { -1, 1 } do
		pen.bar(V(0, 40, 1), V(side * 7, 7, 9), 0.3, CREAM, CLOTH)
		pen.bar(V(side * 5, 6.6, 6), V(side * 15, -1, 12), 0.6, OAK, WOOD)
	end
	local lamp = pen.glow(V(1.4, 1.8, 1.4), C(0, 12, half + 0.6), FIRE)
	Kit.light(lamp, FIRE, 40, 2)

	-- Ice that has grown up around the hull.
	local flat = DetailKit.pen(Kit.look(root, "ice_floe", ground), ground)
	for i = 1, 7 do
		local side = if i % 2 == 0 then 1 else -1
		local z = -26 + i * 6.6
		local lean = C(side * (9.5 - math.abs(z) * 0.1), -1, z) * turn(0, i, side * 0.4)
		local tint = if i % 3 == 0 then DEEP elseif i % 3 == 1 then PALE else ICE
		flat.wedge(V(7, 9 + i % 3 * 4, 8), lean * C(0, 4, 0), tint, GLACIER)
	end
	flat.ball(V(30, 5, 66), C(0, 0, 0), SNOW, POWDER)
	flat.ball(V(18, 7, 20), C(10, 0, 14), SNOW, POWDER)
end

-- Water that froze in the air: a trunk of ice and arcs that fall back into their basin.
local function buildGeyser(pen: Pen, height: number)
	pen.drum(7.6, 1.4, C(0, 0.5, 0), PALE, GLACIER).CanCollide = true
	pen.drum(5.6, 0.4, C(0, 1.3, 0), CYAN, NEON)
	local last = 1
	for i = 1, 4 do
		local tall = height * (0.34 - i * 0.03)
		local trunk = pen.drum(3 - i * 0.55, tall, C(0, last + tall / 2, 0), ICE, CLEAR)
		trunk.Transparency = 0.15
		trunk.CanCollide = true
		last += tall * 0.86
	end
	pen.drum(0.7, height * 0.86, C(0, height * 0.46, 0), CYAN, NEON)
	for i = 1, 7 do
		local side = turn(0, i / 7 * math.pi * 2, 0)
		local reach = if i % 2 == 0 then 6 else 4.4
		local from = height * (if i % 2 == 0 then 0.78 else 0.94)
		local knee = side * V(0, from + height * 0.1, -reach * 0.6)
		local tip = side * V(0, from - height * 0.24, -reach)
		pen.bar(side * V(0, from - 2, 0), knee, 1.1, PALE, CLEAR)
		pen.bar(knee, tip, 0.8, if i % 2 == 0 then SNOW else ICE, CLEAR)
	end
	local mist = pen.glow(V(5, 0.3, 5), C(0, 2, 0), CYAN)
	mist.Transparency = 0.6
	DetailKit.smoke(mist, SNOW, PALE, 3.4, 4, 3.4, 4.5)
	DetailKit.sparkle(mist, SNOW, CYAN, 0.8, 5, 9, -1, 25)
end

-- Tent, fire and everything that belongs to an expedition.
local function buildCamp(pen: Pen)
	for _, side in { -1, 1 } do
		-- Both halves of the roof rise towards the middle.
		local roof = C(side * 3.1, 3.3, 4) * turn(0, 0, side * 0.76)
		pen.solid(V(0.5, 9, 11), roof, ORANGE, CLOTH)
		pen.block(V(0.6, 9.1, 1.2), roof, CREAM, CLOTH)
		pen.bar(V(side * 5, 0.2, -1.7), V(side * -0.8, 7.6, -1.7), 0.35, OAK_DARK, WOOD)
	end
	pen.block(V(7, 5.4, 0.3), C(0, 2.7, 8.8), OAK_DARK, CLOTH)
	local warm = pen.glow(V(4, 4, 0.3), C(0, 2, 8.4), GOLD)
	Kit.light(warm, GOLD, 24, 1.6)
	pen.block(V(6, 0.3, 9), C(0, 0.2, 3.6), RED, CLOTH)
	-- Fire between stones, a kettle hangs over it.
	for i = 1, 5 do
		local stone = C(1, 0.4, -6) * turn(0, i * 1.26, 0) * C(0, 0, -1.9)
		pen.block(V(1.3, 1, 1), stone, ROCK, Enum.Material.Slate)
	end
	local fire = pen.glow(V(1.8, 0.5, 1.8), C(1, 0.6, -6) * turn(0, 0.6, 0), FIRE)
	DetailKit.flame(fire, GOLD, FIRE, 2.6, 14)
	DetailKit.smoke(fire, PALE, IRON, 1.6, 2, 7, 5)
	Kit.light(fire, FIRE, 30, 2)
	pen.bar(V(-1.6, 0, -6), V(1, 5, -6), 0.3, OAK_DARK, WOOD)
	pen.bar(V(3.6, 0, -6), V(1, 5, -6), 0.3, OAK_DARK, WOOD)
	pen.ball(V(1.7, 1.5, 1.7), C(1, 3.4, -6), COAL, STEEL)
	-- Crates, skis and a flag.
	pen.solid(V(3, 3, 3), C(7.6, 1.5, 0) * turn(0, 0.3, 0), OAK, PLANKS)
	pen.block(V(2.2, 2.2, 2.2), C(7.4, 4.1, 0.2) * turn(0, 0.8, 0), OAK_DARK, PLANKS)
	for _, side in { -1, 1 } do
		pen.block(V(0.6, 8, 0.3), C(-7.4 + side * 0.6, 3.8, 0) * turn(0.1, 0, side * 0.12), TEAL)
	end
	pen.bar(V(-6, 0, -5), V(-6, 11, -5), 0.4, IRON, STEEL)
	pen.block(V(4.4, 2.6, 0.2), C(-3.7, 9.6, -5) * turn(0, 0.2, 0), TEAL, CLOTH)
	pen.block(V(1.4, 1.4, 0.3), C(-3.7, 9.6, -5) * turn(0, 0.2, 0.785), CREAM, CLOTH)
end

-- Loaded sledge.
local function buildSledge(pen: Pen)
	for _, side in { -1, 1 } do
		pen.block(V(0.6, 0.6, 11), C(side * 2.2, 0.5, 0), IRON, STEEL)
		pen.bar(V(side * 2.2, 0.5, -5.4), V(side * 2.2, 3, -7), 0.6, IRON, STEEL)
		for _, z in { -3, 3 } do
			pen.block(V(0.5, 1.6, 0.5), C(side * 2.2, 1.4, z), OAK_DARK, WOOD)
		end
		pen.bar(V(side * 2.2, 2.4, 4.6), V(side * 1.8, 6, 6.4), 0.45, OAK_DARK, WOOD)
	end
	pen.solid(V(5.4, 0.7, 10), C(0, 2.4, 0), OAK, PLANKS)
	pen.block(V(4, 0.5, 0.5), C(0, 6, 6.4), OAK_DARK, WOOD)
	pen.solid(V(4.4, 2.6, 4), C(0, 4, 1.8), TEAL, CLOTH)
	pen.block(V(4.6, 0.5, 0.7), C(0, 4.4, 1.8), CREAM, CLOTH)
	pen.block(V(0.7, 2.7, 4.2), C(0, 4, 1.8), CREAM, CLOTH)
	pen.drum(1.2, 4.6, C(0, 4, -2) * turn(0, 0, math.pi / 2), RED, CLOTH)
	-- A crystal they have found.
	pen.block(V(1.5, 3.6, 1.5), C(0.4, 4.4, -4) * turn(0.4, 0.4, 0.3), VIOLET, NEON)
	pen.bar(V(0, 2.4, -5), V(0.6, 0.3, -9), 0.25, CREAM, CLOTH)
end

-- Post with three carved faces: owl, bear and mammoth.
local function buildTotem(pen: Pen, height: number)
	local s = height / 26
	local function at(x: number, y: number, z: number): CFrame
		return C(V(x, y, z) * s)
	end
	pen.drum(4.6 * s, 1.4, C(0, 0.6, 0), SNOW, POWDER)
	pen.solid(V(5, 7.4, 5) * s, at(0, 4.4, 0), OAK_DARK, WOOD)
	pen.solid(V(5.6, 7, 5.4) * s, at(0, 11.6, 0), TEAL, WOOD)
	pen.solid(V(5, 6.6, 5) * s, at(0, 18.4, 0), OAK, WOOD)
	for _, side in { -1, 1 } do
		-- Mammoth with tusks.
		pen.glow(V(1, 0.7, 0.4) * s, at(side * 1.4, 6, -2.6), CYAN)
		pen.bar(
			at(side * 1.6, 3.6, -2.4).Position,
			at(side * 2.6, 2.4, -5).Position,
			0.8 * s,
			CREAM
		)
		pen.block(V(1, 4, 3) * s, at(side * 2.9, 5.6, 0), OAK_DARK, WOOD)
		-- Bear.
		pen.glow(V(0.9, 0.9, 0.4) * s, at(side * 1.4, 13, -2.8), GOLD)
		pen.block(V(1.6, 1.6, 1.4) * s, at(side * 2, 15.4, -1), TEAL, WOOD)
		pen.block(V(0.5, 1.2, 0.5) * s, at(side * 0.8, 9.8, -3), CREAM)
		-- Owl with wings.
		pen.wheel(1.2 * s, 0.5 * s, at(side * 1.25, 19.4, -2.6), CREAM, WOOD)
		pen.wheel(0.6 * s, 0.7 * s, at(side * 1.25, 19.4, -2.7), VIOLET, NEON)
		local wing = at(side * 5, 18.4, 0) * turn(0, 0, side * 0.3)
		pen.block(V(5.6, 2.2, 1) * s, wing, RED, WOOD)
		pen.block(V(4, 1.6, 0.9) * s, wing * at(-side * 0.6, -1.8, 0), CREAM, WOOD)
		pen.wedge(V(1.2, 2.4, 1.6) * s, at(side * 1.8, 22.8, 0), OAK, WOOD)
	end
	pen.block(V(1.2, 4, 1.6) * s, at(0, 3, -3) * turn(-0.2, 0, 0), OAK, WOOD)
	pen.block(V(2, 1.6, 1.4) * s, at(0, 11.4, -3), CREAM, WOOD)
	pen.block(V(0.8, 1.4, 1) * s, at(0, 18, -2.9), GOLD, WOOD)
	pen.block(V(6.4, 0.8, 6.2) * s, at(0, 8, 0), RED, WOOD)
	pen.block(V(6.4, 0.8, 6.2) * s, at(0, 15.2, 0), GOLD, WOOD)
	pen.block(V(6, 1, 6) * s, at(0, 22, 0), SNOW, POWDER)
end

-- Hole in a frozen lake with a stool and a rod; nothing of it is in the way.
local function buildFishing(pen: Pen)
	pen.drum(3, 0.3, C(0, 0.2, 0), SNOW, POWDER)
	pen.drum(2.2, 0.4, C(0, 0.22, 0), DEEP, CLEAR)
	pen.drum(1.2, 0.8, C(1, 1, 5), OAK, WOOD)
	pen.drum(0.4, 0.8, C(1, 0.4, 5), OAK_DARK, WOOD)
	pen.bar(V(1.4, 1, 4), V(0.4, 5, 0.6), 0.25, OAK, WOOD)
	pen.bar(V(0.4, 5, 0.6), V(0, 0.4, 0), 0.1, CREAM)
	for i = 0, 1 do
		local fish = C(-3.4, 0.5, 2 + i * 1.6) * turn(0, 0.5 + i, 0)
		pen.ball(V(2.4, 0.7, 1), fish, if i == 0 then CYAN else ORANGE)
		pen.wedge(V(0.3, 0.9, 0.9), fish * C(1.4, 0, 0) * turn(math.pi / 2, 0, 0), ORANGE)
	end
end

-- Waterfalls that froze on the cliffs, and white mountains far behind them.
local function buildHorizon(root: Instance)
	local origin, radius = IceMap.ORIGIN, IceMap.RADIUS
	for i = 1, 6 do
		local angle = math.rad(35 + (i - 1) * 56)
		local wall = C(origin) * turn(0, angle, 0)
		local foot = wall * C(0, 0, -(radius - 13)) * turn(0, math.pi, 0)
		local pen = DetailKit.pen(Kit.look(root, "ice_fall", foot), foot)
		for k = -1, 1 do
			local tall = 27 - math.abs(k) * 7 + (i + k) % 3 * 2
			local sheet = C(k * 5, tall / 2 - 1, k % 2 * 0.8)
			pen.block(V(5.6, tall, 3), sheet, if k == 0 then PALE else ICE, CLEAR)
		end
		pen.glow(V(1, 17, 0.6), C(i % 3 * 2 - 2, 8, -2), if i % 2 == 0 then VIOLET else CYAN)
		pen.ball(V(24, 6, 12), C(0, 0, 0), SNOW, POWDER)

		local far = angle + math.rad(24)
		local out = radius + 170 + i % 3 * 40
		if math.cos(far) < 0.7 then -- not behind the fortress
			local wide, tall = 200 + i % 3 * 50, 150 + i % 4 * 26
			local base = C(origin) * turn(0, far, 0) * C(0, -20, -out)
			local size = V(wide / 200, tall / 150, wide / 200)
			local group = Kit.look(root, "ice_mountain", base * turn(0, i * 1.7, 0), size)
			local peak = DetailKit.pen(group, base)
			peak.spike(wide, tall, turn(0, i, 0), DEEP:Lerp(ICE, 0.35), GLACIER)
			local cap = C(0, tall * 0.62, 0) * turn(0, i, 0)
			peak.spike(wide * 0.38 + 5, tall * 0.38 + 4, cap, SNOW, POWDER)
		end
	end
end

function IceCamp.build(root: Instance)
	buildShip(root)
	buildHorizon(root)
	for i, spot in { IceMap.LAKES[3].at + V(4, 0, 8), IceMap.LAKES[1].at + V(-13, 0, 11) } do
		local at = C(IceMap.ORIGIN + spot) * turn(0, i * 2, 0)
		buildFishing(DetailKit.pen(Kit.look(root, "ice_fishing", at), at))
	end
end

-- Returns whether it knows this kind of thing.
function IceCamp.thing(root: Instance, frame: CFrame, thing: IceMap.Thing): boolean
	local function pen(size: Vector3): Pen
		return DetailKit.pen(Kit.look(root, `ice_{thing.kind}`, frame, size), frame)
	end
	if thing.kind == "geyser" then
		buildGeyser(pen(V(1, thing.height / 30, 1)), thing.height)
	elseif thing.kind == "camp" then
		buildCamp(pen(Vector3.one))
	elseif thing.kind == "sledge" then
		buildSledge(pen(Vector3.one))
	elseif thing.kind == "totem" then
		buildTotem(pen(Vector3.one * thing.height / 26), thing.height)
	else
		return false
	end
	return true
end

return table.freeze(IceCamp)
