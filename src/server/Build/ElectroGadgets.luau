--!strict
-- Oversized electric things on the electric planet, as if a giant had emptied his pockets: a
-- plasma globe as tall as a tower, batteries, magnets, light bulbs, plugs and switchboards. The
-- masts of a sleeping city stand behind the rim. ElectroMap says where the solid ones are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local ElectroWonders = require(script.Parent.ElectroWonders)
local Kit = require(script.Parent.Kit)

local ElectroGadgets = {}

type Pen = DetailKit.Pen

local IRON = Color3.fromRGB(70, 78, 104)
local DARK = Color3.fromRGB(34, 38, 58)
local COPPER = Color3.fromRGB(214, 122, 62)
local BRASS = Color3.fromRGB(226, 176, 84)
local CHROME = Color3.fromRGB(206, 214, 232)
local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local PINK = Color3.fromRGB(255, 80, 200)
local RED = Color3.fromRGB(222, 48, 62)
local LIME = Color3.fromRGB(110, 255, 130)
local AMBER = Color3.fromRGB(255, 176, 60)
local WHITE = Color3.fromRGB(240, 246, 255)

local STEEL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate
local GLASS = Enum.Material.Glass
local SMOOTH = Enum.Material.SmoothPlastic

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- Bolts grow from the core of the globe to its glass and end in a spot of light.
local function buildGlobe(pen: Pen)
	local steps = { { 22, 2.4, IRON }, { 18.5, 2.4, DARK }, { 14, 3, IRON } }
	local y = 0
	for i, step in steps do
		local radius, height, tint = step[1] :: number, step[2] :: number, step[3] :: Color3
		local base = pen.drum(radius, height, C(0, y + height / 2, 0), tint, PLATE)
		base.CanCollide = true
		local ring = C(0, y + height - 0.7, 0)
		pen.drum(radius + 0.1, 0.5, ring, if i == 2 then PINK else VIOLET, Enum.Material.Neon)
		y += height
	end
	pen.drum(6, 8, C(0, 11, 0), DARK, STEEL).CanCollide = true
	for i = 0, 2 do
		pen.drum(6.6, 1.2, C(0, 9.4 + i * 2.2, 0), if i == 1 then BRASS else COPPER, STEEL)
	end
	local heart = C(0, 37, 0)
	for i = 1, 6 do
		-- Claws hold the glass from below.
		local side = turn(0, i / 6 * math.pi * 2, 0)
		pen.bar(side * V(0, 9, -11), side * V(0, 18, -20), 2.4, IRON, STEEL)
		pen.bar(side * V(0, 17, -20), side * V(0, 30, -24.6), 1.9, IRON, STEEL)
		pen.glow(V(2.4, 2.4, 2.4), side * C(0, 31, -24.6) * turn(0.7, 0, 0.7), PINK)
	end
	local shell = pen.ball(V(47, 47, 47), heart, VIOLET, GLASS)
	shell:SetAttribute("Keep", true) -- one sees the new bolts through it
	shell.Transparency = 0.78
	shell.Reflectance = 0.06
	local core = pen.ball(V(9, 9, 9), heart, PINK, Enum.Material.Neon)
	pen.bar(V(0, 15, 0), V(0, 33, 0), 1.6, CHROME, STEEL)
	for i = 1, 9 do
		local way = heart * turn(0, i * 2.4, 0) * turn((i % 3 - 1) * 0.75 + 0.12, 0, 0)
		local last = way.Position
		for step = 1, 3 do
			local bend = if step == 3 then 0 else 3.4 - step * 0.4
			local point = way * V(math.sin(i * 1.9 + step * 2) * bend, bend * 0.6, -step * 7.6)
			local tint = if i % 3 == 0 then ARC elseif i % 3 == 1 then PINK else VIOLET
			pen.bar(last, point, 1.3 - step * 0.28, tint, Enum.Material.Neon)
			last = point
		end
	end
	pen.drum(5, 1.2, C(0, 60, 0), BRASS, STEEL)
	pen.spike(5, 9, C(0, 60.6, 0), IRON, STEEL)
	DetailKit.sparkle(core, PINK, ARC, 2.4, 22, 14, 0, 180)
	Kit.light(core, VIOLET, 60, 4)
end

-- Two standing cells and one that has tipped over; the bars show how full they are.
local function buildBatteries(pen: Pen, index: number)
	local cells = {
		{ at = C(-3.6, 0, 1.6), tall = 15, tint = RED, full = 4 },
		{ at = C(4, 0, 2.6) * turn(0, 0.4, 0), tall = 12, tint = COPPER, full = 2 },
		{
			at = C(-3.6, 2.6, -5) * turn(0, 0.3, 0) * turn(0, 0, -math.pi / 2),
			tall = 11,
			tint = VIOLET,
			full = 1,
		},
	}
	for i, cell in cells do
		local at, tall = cell.at, cell.tall
		pen.drum(2.8, tall * 0.68, at * C(0, tall * 0.34, 0), DARK, SMOOTH).CanCollide = true
		pen.drum(2.85, tall * 0.26, at * C(0, tall * 0.8, 0), cell.tint, SMOOTH).CanCollide = true
		pen.drum(2.6, 0.6, at * C(0, tall * 0.95, 0), CHROME, STEEL)
		pen.drum(1.1, 1.2, at * C(0, tall * 0.99, 0), CHROME, STEEL)
		for bar = 1, cell.full do
			local spot = at * C(0, tall * (0.02 + bar * 0.14), -2.75)
			pen.glow(V(2.6, tall * 0.1, 0.5), spot, if cell.full < 2 then RED else LIME)
		end
		if i < 3 then
			pen.block(V(1.9, 0.5, 0.4), at * C(0, tall * 0.8, -2.8), WHITE, SMOOTH)
			pen.block(V(0.5, 1.9, 0.4), at * C(0, tall * 0.8, -2.8), WHITE, SMOOTH)
		end
	end
	if index % 2 == 0 then
		local pole = pen.glow(V(0.8, 0.8, 0.8), C(-3.6, 15.8, 1.6), LIME)
		DetailKit.sparkle(pole, WHITE, LIME, 0.6, 5, 9, 8, 60)
	end
end

-- Horseshoe magnet that keeps scrap metal in the air.
local function buildMagnet(pen: Pen)
	pen.solid(V(15, 1.4, 8), C(0, 0.7, 0), IRON, PLATE)
	local bend = C(0, 8, 0)
	for i = 0, 5 do
		-- The bow is below, both ends point to the sky.
		local a, b = math.pi * (1 + i / 6), math.pi * (1 + (i + 1) / 6)
		local from = V(math.cos(a) * 5.4, math.sin(a) * 5.4, 0)
		local to = V(math.cos(b) * 5.4, math.sin(b) * 5.4, 0)
		local reach = (to - from).Unit * 0.7
		local p = pen.bar(bend * (from - reach), bend * (to + reach), 3.8, RED, SMOOTH)
		p.CanCollide = true
	end
	for _, side in { -1, 1 } do
		pen.solid(V(3.8, 5, 3.8), C(side * 5.4, 10.4, 0), RED, SMOOTH)
		pen.solid(V(4, 3.4, 4), C(side * 5.4, 14.6, 0), CHROME, STEEL)
		pen.glow(V(4.1, 0.4, 4.1), C(side * 5.4, 12.9, 0), if side < 0 then ARC else PINK)
	end
	-- Field between the poles.
	for i = 1, 2 do
		local high = 16.6 + i * 2.4
		local tint = if i == 1 then ARC else PINK
		pen.bar(V(-5.4, 16.6, 0), V(-2, high, 0), 0.35, tint, Enum.Material.Neon)
		pen.bar(V(-2, high, 0), V(2, high, 0), 0.35, tint, Enum.Material.Neon)
		pen.bar(V(2, high, 0), V(5.4, 16.6, 0), 0.35, tint, Enum.Material.Neon)
	end
	pen.block(V(3, 0.7, 0.9), C(-1.6, 14, 0.6) * turn(0.4, 0.3, 0.7), CHROME, STEEL)
	pen.wheel(1.4, 0.6, C(1.6, 16, -0.4) * turn(0.5, 0.6, 0), BRASS, STEEL)
	pen.drum(0.7, 1.4, C(0.4, 11.6, 0.2) * turn(0.5, 0, 0.6), COPPER, STEEL)
end

-- Light bulb that has dropped into the ground, still burning.
local function buildBulb(pen: Pen, index: number)
	local tint = if index % 2 == 0 then AMBER else LIME
	local lean = C(0, -0.6, 0) * turn(0.16, 0, 0.3)
	for i = 0, 3 do
		local radius = if i % 2 == 0 then 3.4 else 3
		pen.drum(radius, 1.3, lean * C(0, 0.8 + i * 1.3, 0), CHROME, STEEL).CanCollide = true
	end
	pen.drum(3.9, 1.6, lean * C(0, 6.3, 0), DARK, STEEL)
	local glass = pen.ball(V(14, 16, 14), lean * C(0, 13.6, 0), tint, GLASS)
	glass:SetAttribute("Keep", true)
	glass.Transparency = 0.7
	glass.CanCollide = true
	pen.bar(lean * V(-1.6, 7, 0), lean * V(-3, 13, 0), 0.4, CHROME, STEEL)
	pen.bar(lean * V(1.6, 7, 0), lean * V(3, 13, 0), 0.4, CHROME, STEEL)
	local last = V(-3, 13, 0)
	for i = 1, 5 do
		local point = V(-3 + i * 1.2, if i == 5 then 13 elseif i % 2 == 0 then 13 else 15.6, 0)
		pen.bar(lean * last, lean * point, 0.7, tint, Enum.Material.Neon)
		last = point
	end
	local glow = pen.glow(V(1.2, 1.2, 1.2), lean * C(0, 14.4, 0), WHITE)
	Kit.light(glow, tint, 42, 2)
	for i = 1, 5 do
		local slab = turn(0, i * 1.3, 0) * C(0, 0.5, -5.6) * turn(0.6, i, 0)
		pen.block(V(3.6, 1.4, 2.6), slab, IRON:Lerp(DARK, 0.4), Enum.Material.Slate)
	end
end

-- Plug that never reached its socket; sparks jump between them.
local function buildPlug(pen: Pen)
	local socket = C(-5.4, 0, 0)
	pen.solid(V(3, 11, 11), socket * C(0, 5.5, 0), WHITE, SMOOTH)
	pen.block(V(0.6, 8.6, 8.6), socket * C(1.4, 5.5, 0), DARK, SMOOTH)
	pen.block(V(0.8, 9.6, 1), socket * C(1.5, 5.5, 4.8), ARC, Enum.Material.Neon)
	pen.block(V(0.8, 9.6, 1), socket * C(1.5, 5.5, -4.8), ARC, Enum.Material.Neon)
	local plug = C(3.6, 5.5, 0)
	local lying = plug * turn(0, 0, math.pi / 2)
	pen.drum(3.6, 4, lying, VIOLET, SMOOTH).CanCollide = true
	pen.drum(2.6, 2.4, plug * C(3, 0, 0) * turn(0, 0, math.pi / 2), DARK, SMOOTH)
	pen.solid(V(3, 3.4, 3), C(3.6, 1.7, 0), IRON, STEEL)
	for _, side in { -1, 1 } do
		pen.block(V(3.6, 0.9, 1), plug * C(-3.6, 0, side * 1.5), BRASS, STEEL)
		pen.glow(V(0.5, 1.6, 1.6), socket * C(1.7, 5.5, side * 1.5), PINK)
	end
	-- Its cable snakes away over the ground.
	local points = {
		V(7.6, 5.5, 0),
		V(9.6, 3, 1),
		V(10, 0.7, 4),
		V(6, 0.7, 7),
		V(1, 0.7, 6),
		V(-3, 0.7, 9),
		V(-9, 0.7, 9),
	}
	for i = 2, #points do
		local tint = if i % 2 == 0 then DARK else VIOLET
		pen.bar(points[i - 1], points[i], 1.2, tint, SMOOTH)
	end
	local spark = pen.glow(V(0.6, 0.6, 2.4), C(-1, 5.5, 0), WHITE)
	DetailKit.sparkle(spark, WHITE, ARC, 1.1, 12, 12, 14, 180)
	Kit.light(spark, ARC, 26, 1.8)
end

-- Switchboard with a huge lever, dials and rows of lamps.
local function buildSwitch(pen: Pen)
	pen.solid(V(13, 1, 6), C(0, 0.5, 0), DARK, PLATE)
	pen.solid(V(11, 13, 3), C(0, 7.5, 0.4), IRON, STEEL)
	pen.block(V(12, 1, 4), C(0, 14.4, 0.2), BRASS, STEEL)
	pen.block(V(5, 3.4, 0.4), C(-2.4, 11.2, -1.2), DARK, SMOOTH)
	-- Curve on the screen.
	local curve =
		{ V(-4.6, 10.6, -1.5), V(-3.6, 12.2, -1.5), V(-2.4, 10.2, -1.5), V(-0.4, 12, -1.5) }
	for i = 2, #curve do
		pen.bar(curve[i - 1], curve[i], 0.3, LIME, Enum.Material.Neon)
	end
	for i = 0, 1 do
		local dial = C(2.2 + i * 2.2, 11.2, -1.2)
		pen.wheel(1, 0.4, dial, WHITE, SMOOTH)
		pen.block(V(0.2, 0.9, 0.2), dial * turn(0, 0, 0.6 - i) * C(0, 0.35, -0.3), RED, SMOOTH)
	end
	for i = 0, 5 do
		local tint = if i % 3 == 0 then LIME elseif i % 3 == 1 then AMBER else RED
		pen.glow(V(0.8, 0.8, 0.4), C(-4.2 + i % 3 * 1.5, 8 - i // 3 * 1.5, -1.2), tint)
	end
	pen.block(V(1, 6, 0.6), C(3, 5.6, -1.2), DARK, STEEL)
	pen.bar(V(3, 5, -1.4), V(3, 8.4, -4.6), 0.7, CHROME, STEEL)
	pen.ball(V(1.8, 1.8, 1.8), C(3, 8.8, -5), RED, SMOOTH)
	for _, side in { -1, 1 } do
		pen.drum(0.5, 2.6, C(side * 4, 16, 0.4), WHITE, SMOOTH)
		pen.glow(V(1.2, 1.2, 1.2), C(side * 4, 17.8, 0.4) * turn(0.7, 0, 0.7), ARC)
	end
end

-- Dark towers with lit windows and red beacons far outside.
local function buildSkyline(root: Instance)
	for i = 1, 9 do
		-- None behind the giant.
		local angle = math.rad(26 + (i - 1) * 38.5)
		local out = ElectroMap.RADIUS + 90 + i % 3 * 46
		local at = turn(0, angle, 0) * C(0, 0, -out)
		local tall, wide = 120 + i * 53 % 90, 34 + i * 7 % 16
		local foot = C(ElectroMap.ORIGIN) * at * turn(0, math.pi, 0)
		local size = V(wide / 40, tall / 150, wide / 40)
		local house = Kit.look(root, `electro_city{i % 2 + 1}`, foot, size)
		local pen = DetailKit.pen(house, foot)
		local tint = DARK:Lerp(IRON, i % 3 * 0.3)
		pen.block(V(wide, tall, wide), C(0, tall / 2 - 10, 0), tint, STEEL)
		pen.block(V(wide * 0.6, 36, wide * 0.6), C(0, tall + 6, 0), IRON, STEEL)
		local glow = if i % 3 == 0 then PINK elseif i % 3 == 1 then ARC else VIOLET
		pen.glow(V(wide + 1, 2.4, wide + 1), C(0, tall - 12, 0), glow)
		pen.glow(
			V(3, tall * 0.6, 1),
			C(wide * 0.24 * (i % 2 * 2 - 1), tall * 0.52, -wide / 2),
			glow
		)
		pen.glow(V(4, 4, 4), C(0, tall + 26, 0), RED)
	end
end

-- Pipes with glowing joints along the foot of the rim.
local function buildPipes(root: Instance)
	local pieces = 22 -- the finished one is 78 long
	local radius = ElectroMap.RADIUS - 13
	local long = 2 * radius * math.tan(math.pi / pieces)
	for i = 1, pieces do
		local at = C(ElectroMap.ORIGIN) * turn(0, i / pieces * math.pi * 2, 0) * C(0, 5, -radius)
		local pen = DetailKit.pen(Kit.look(root, "electro_pipe", at), at)
		pen.drum(1.6, long, turn(0, 0, math.pi / 2), if i % 4 == 0 then BRASS else COPPER, STEEL)
		if i % 2 == 0 then
			local joint = C(long / 2, 0, 0) * turn(0, 0, math.pi / 2)
			pen.drum(2.3, 2.4, joint, if i % 4 == 0 then ARC else VIOLET, Enum.Material.Neon)
		end
	end
end

function ElectroGadgets.build(root: Instance)
	buildSkyline(root)
	buildPipes(root)
	for index, gadget in ElectroMap.GADGETS do
		local at = C(ElectroMap.ORIGIN + gadget.at) * turn(0, math.rad(gadget.turn), 0)
		local size = Vector3.one * (gadget.scale or 1)
		local pen = DetailKit.pen(Kit.look(root, `electro_{gadget.kind}`, at, size), at)
		if gadget.kind == "globe" then
			buildGlobe(pen)
		elseif gadget.kind == "battery" then
			buildBatteries(pen, index)
		elseif gadget.kind == "magnet" then
			buildMagnet(pen)
		elseif gadget.kind == "bulb" then
			buildBulb(pen, index)
		elseif gadget.kind == "plug" then
			buildPlug(pen)
		elseif gadget.kind == "switch" then
			buildSwitch(pen)
		else
			ElectroWonders.build(pen, gadget)
		end
	end
end

return table.freeze(ElectroGadgets)
