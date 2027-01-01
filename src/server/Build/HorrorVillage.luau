--!strict
-- The buildings of the horror planet: crooked houses, an old church, a crypt, a well, and the
-- abandoned carnival with its ferris wheel. All look along -Z of their frame, nothing is straight.

local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local HorrorShapes = require(script.Parent.HorrorShapes)
local Kit = require(script.Parent.Kit)

local HorrorVillage = {}

local NIGHT, IRON = HorrorShapes.NIGHT, HorrorShapes.IRON
local PLANK, PLANK_DARK, ROOF = HorrorShapes.PLANK, HorrorShapes.PLANK_DARK, HorrorShapes.ROOF
local STONE, STONE_DARK = HorrorShapes.STONE, HorrorShapes.STONE_DARK
local BONE, MOSS = HorrorShapes.BONE, HorrorShapes.MOSS
local PUMPKIN, PUMPKIN_DARK = HorrorShapes.PUMPKIN, HorrorShapes.PUMPKIN_DARK
local GLOW, WINDOW, EMBER = HorrorShapes.GLOW, HorrorShapes.WINDOW, HorrorShapes.EMBER

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local TIMBER = Enum.Material.Wood
local PLANKS = Enum.Material.WoodPlanks
local COBBLE = Enum.Material.Cobblestone
local CLOTH = Enum.Material.Fabric

local V = Vector3.new
local part, trim, disc, beam = Kit.part, Kit.trim, Kit.disc, Kit.beam
local ghost, pyramid = DesertShapes.ghost, DesertShapes.pyramid
local gable, window, plate = HorrorShapes.gable, HorrorShapes.window, HorrorShapes.plate

-- The upper floor leans over the lower one, and the roof leans the other way.
function HorrorVillage.house(parent: Instance, frame: CFrame, height: number, index: number)
	local name = if index % 2 == 0 then "horror_house1" else "horror_house2"
	local root = Kit.look(parent, name, frame, Vector3.one * height / 45)
	local h = height
	local side = if index % 2 == 0 then 1 else -1
	local wide = h * 0.5
	local wood = if index % 2 == 0 then PLANK else PLANK_DARK:Lerp(MOSS, 0.4)
	part(root, V(wide, h * 0.36, wide * 0.9), frame * CFrame.new(0, h * 0.18, 0), STONE, COBBLE)
	local floor = frame * CFrame.new(side * 0.8, h * 0.36, 0) * CFrame.Angles(0.03, 0, -side * 0.07)
	local upper = floor * CFrame.new(0, h * 0.17, 0)
	part(root, V(wide * 1.16, h * 0.34, wide), upper, wood, PLANKS)
	trim(root, V(wide * 1.22, 1.4, wide * 1.06), floor, NIGHT, TIMBER)
	local top = upper * CFrame.new(0, h * 0.165, 0) * CFrame.Angles(0, 0, side * 0.12)
	gable(root, top, V(wide * 1.36, h * 0.36, wide * 1.4), ROOF, PLANKS)
	local chimney = top * CFrame.new(-side * wide * 0.42, h * 0.27, wide * 0.24)
	part(root, V(3.4, h * 0.3, 3.4), chimney, STONE_DARK, COBBLE)

	local front = -wide * 0.45
	local door = frame * CFrame.new(-side * wide * 0.2, h * 0.13, front) * CFrame.Angles(0, 0, 0.05)
	trim(root, V(wide * 0.3, h * 0.27, 0.8), door, NIGHT, PLANKS)
	trim(root, V(0.8, 0.8, 0.6), door * CFrame.new(wide * 0.1, 0, -0.6), GLOW, NEON)
	local low = frame * CFrame.new(side * wide * 0.24, h * 0.2, front)
	window(root, low, wide * 0.24, h * 0.12, WINDOW)
	for i = -1, 1, 2 do
		local pane = upper
			* CFrame.new(i * wide * 0.3, 0, -wide * 0.5)
			* CFrame.Angles(0, 0, -i * 0.1)
		window(root, pane, wide * 0.26, h * 0.17, if i == side then WINDOW else GLOW)
	end
	-- A small dormer with a round window looks out of the roof like a third eye.
	local dormer = top * CFrame.new(0, h * 0.09, -wide * 0.44)
	trim(root, V(wide * 0.32, h * 0.15, wide * 0.4), dormer, wood, PLANKS)
	plate(root, dormer * CFrame.new(0, 0, -wide * 0.21), wide * 0.1, 1, 6, EMBER, NEON)
	HorrorShapes.lamp(parent, frame * CFrame.new(side * wide * 0.36, 0, front - 2.4), 1.9)
	if index % 2 == 0 then
		HorrorShapes.crow(parent, top * CFrame.new(side * wide * 0.4, h * 0.355, 0), 1.4)
	end
end

-- Nave and a tower whose spire has bent; its clock stands still at midnight.
function HorrorVillage.church(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_church", frame)
	local h = height
	local nave = frame * CFrame.new(0, 0, 9)
	part(root, V(24, h * 0.24, 25), nave * CFrame.new(0, h * 0.12, 0), STONE_DARK, COBBLE)
	local cover = nave * CFrame.new(0, h * 0.24, 0) * CFrame.Angles(0, math.pi / 2, 0.03)
	gable(root, cover, V(27, h * 0.17, 28), ROOF, PLANKS)
	for _, side in { -1, 1 } do
		for i = 0, 1 do
			local wall = nave
				* CFrame.new(side * 12, h * 0.13, i * 11 - 3)
				* CFrame.Angles(0, -side * math.pi / 2, 0)
			window(root, wall, 4, h * 0.13, GLOW)
		end
	end

	local tower = frame * CFrame.new(0, 0, -8) * CFrame.Angles(0.02, 0, 0.05)
	part(root, V(17, h * 0.46, 17), tower * CFrame.new(0, h * 0.23, 0), STONE, COBBLE)
	local belfry = tower * CFrame.new(0.6, h * 0.46, 0) * CFrame.Angles(0, 0, -0.09)
	trim(root, V(21, 2.4, 21), belfry, STONE_DARK, COBBLE)
	trim(root, V(11, h * 0.13, 11), belfry * CFrame.new(0, h * 0.075, 0), EMBER, NEON)
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local post = belfry * CFrame.new(x * 7.2, h * 0.075, z * 7.2)
			part(root, V(3.4, h * 0.15, 3.4), post, STONE, COBBLE)
		end
	end
	local eaves = belfry * CFrame.new(0, h * 0.15, 0) * CFrame.Angles(0, 0, 0.12)
	trim(root, V(23, 2, 23), eaves, NIGHT, PLANKS)
	pyramid(root, eaves, 24, h * 0.26, ROOF, PLANKS)
	local bent = eaves * CFrame.new(0, h * 0.17, 0) * CFrame.Angles(0.05, 0, 0.16)
	pyramid(root, bent, 9.6, h * 0.2, NIGHT, PLANKS)
	HorrorShapes.crow(parent, bent * CFrame.new(0, h * 0.195, 0), 1.7)

	local face = tower * CFrame.new(0, h * 0.345, -8.8)
	plate(root, face, 6.4, 0.8, 8, NIGHT, METAL)
	plate(root, face, 5.4, 1.4, 8, BONE)
	trim(root, V(0.9, 5, 0.6), face * CFrame.new(-0.3, 2, -1), NIGHT)
	trim(root, V(0.9, 3.6, 0.6), face * CFrame.new(0.5, 1.3, -1) * CFrame.Angles(0, 0, -0.3), NIGHT)
	local door = tower * CFrame.new(0, h * 0.075, -8.6)
	trim(root, V(8.6, h * 0.15, 1), door, NIGHT, PLANKS)
	trim(root, V(1, h * 0.13, 0.6), door * CFrame.new(0, -0.4, -0.6), GLOW, NEON)
	window(root, tower * CFrame.new(0, h * 0.22, -8.6), 4.4, h * 0.1, GLOW)
end

-- Little house of stone in the graveyard; it glows through the gap of its door.
function HorrorVillage.crypt(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_crypt", frame)
	local h = height
	part(root, V(28, 2, 24), frame * CFrame.new(0, 1, 0), STONE_DARK, COBBLE)
	part(root, V(21, h * 0.62, 17), frame * CFrame.new(0, h * 0.31 + 2, 2), STONE, COBBLE)
	local top = frame * CFrame.new(0, h * 0.62 + 2, 0) * CFrame.Angles(0, 0, 0.04)
	trim(root, V(26, 2.4, 23), top, STONE_DARK, COBBLE)
	local roof = top * CFrame.new(0, 1, 0) * CFrame.Angles(0, math.pi / 2, 0)
	gable(root, roof, V(22, h * 0.28, 25), STONE, COBBLE)
	for _, side in { -1, 1 } do
		local column = frame
			* CFrame.new(side * 9.6, h * 0.31 + 2, -8.6)
			* CFrame.Angles(0, 0, side * 0.04)
		part(root, V(3.2, h * 0.62, 3.2), column, BONE:Lerp(STONE, 0.5), COBBLE)
		local wing = frame * CFrame.new(side * 3.4, h * 0.25 + 2, -7.4)
		local open = wing * CFrame.Angles(0, -side * 0.5, 0)
		trim(root, V(5.4, h * 0.48, 1), open, NIGHT, METAL)
		HorrorShapes.lamp(parent, frame * CFrame.new(side * 13, 0, -13), 1.8)
	end
	trim(root, V(9.4, h * 0.48, 0.6), frame * CFrame.new(0, h * 0.25 + 2, -6.5), GLOW, NEON)
	local gem = top * CFrame.new(0, h * 0.11, -11.8)
	trim(root, V(3.4, 3.4, 1), gem * CFrame.Angles(0, 0, math.pi / 4), GLOW, NEON)
	HorrorShapes.crow(parent, top * CFrame.new(0, h * 0.28 + 1, -4), 1.6)
end

function HorrorVillage.well(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_well", frame)
	for i = 0, 7 do
		local turn = frame * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 0, -7.4)
		local block = turn * CFrame.new(0, 2.6, 0) * CFrame.Angles(0.08, 0, i % 3 * 0.04 - 0.04)
		part(
			root,
			V(7, 6 + i % 3 * 0.6, 3),
			block,
			if i % 2 == 0 then STONE else STONE_DARK,
			COBBLE
		)
	end
	local brew = ghost(disc(root, 6.6, 0.6, frame * V(0, 4, 0), GLOW, NEON))
	Kit.light(brew, GLOW, 44, 1.8)
	Kit.emitter(brew, {
		Name = "Brew",
		Texture = Kit.SMOKE,
		Rate = 7,
		Lifetime = NumberRange.new(2, 3.4),
		Speed = NumberRange.new(4, 7),
		EmissionDirection = Enum.NormalId.Right,
		SpreadAngle = Vector2.new(14, 14),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(4, 9),
		Transparency = NumberSequence.new(0.6, 1),
		Color = ColorSequence.new(GLOW),
		LightInfluence = 0,
	})
	local top = frame * CFrame.new(0, height * 0.74, 0) * CFrame.Angles(0, 0, 0.12)
	for _, side in { -1, 1 } do
		beam(root, frame * V(side * 7.6, 0, 0), top * V(side * 6.6, 0, 0), 1.8, NIGHT, TIMBER)
	end
	gable(root, top, V(19, height * 0.28, 14), ROOF, PLANKS)
	local axle = frame * CFrame.new(0, height * 0.58, 0)
	trim(root, V(15, 1.4, 1.4), axle, PLANK_DARK, TIMBER)
	ghost(beam(root, axle.Position, axle * V(0, -4.6, 0), 0.4, BONE))
	trim(
		root,
		V(3, 3, 3),
		axle * CFrame.new(0, -6, 0) * CFrame.Angles(0.1, 0.3, 0.14),
		PLANK,
		PLANKS
	)
	HorrorShapes.crow(parent, top * CFrame.new(-6, height * 0.275, 0), 1.4)
end

-- Kettle over a fire, somebody has just left it.
function HorrorVillage.kettle(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_kettle", frame)
	for i = 0, 2 do
		local log = frame * CFrame.Angles(0, i * 1.05, 0) * CFrame.new(0, 0.6, 0)
		trim(root, V(1.3, 1.3, 9), log, PLANK_DARK, TIMBER)
	end
	trim(
		root,
		V(3.4, 2.6, 3.4),
		frame * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0.7, 0),
		EMBER,
		NEON
	)
	local mid = height * 0.56
	disc(root, 4.2, height * 0.56, frame * V(0, mid, 0), NIGHT, METAL)
	ghost(disc(root, 4.8, 1, frame * V(0, height * 0.84, 0), IRON, METAL))
	ghost(disc(root, 3.9, 0.4, frame * V(0, height * 0.9, 0), GLOW, NEON))
	for i = 1, 3 do
		local at = frame * CFrame.Angles(0, i * 2.2, 0) * CFrame.new(0, height * 0.92, -1.9)
		trim(root, Vector3.one * (0.8 + i * 0.35), at * CFrame.Angles(0.6, i, 0.6), GLOW, NEON)
	end
	local spoon = CFrame.new(1.4, height * 1.15, 1) * CFrame.Angles(0.2, 0, -0.4)
	trim(root, V(0.7, 8, 0.7), frame * spoon, PLANK, TIMBER)
end

function HorrorVillage.signpost(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_signpost", frame)
	local lean = frame * CFrame.Angles(0.04, 0, -0.07)
	part(root, V(1.7, height, 1.7), lean * CFrame.new(0, height / 2 - 0.4, 0), NIGHT, TIMBER)
	-- Seen from the rockets the graveyard is on the left and the carnival on the right.
	local boards = {
		{ text = "VILLA", y = 0.88, x = 0, tilt = 0.05 },
		{ text = "FRIEDHOF", y = 0.67, x = 2.4, tilt = -0.09 },
		{ text = "KIRMES", y = 0.46, x = -2.4, tilt = 0.12 },
	}
	for _, board in boards do
		local at = lean
			* CFrame.new(board.x, height * board.y, -1.3)
			* CFrame.Angles(0, 0, board.tilt)
		HorrorShapes.sign(root, V(12, 3.4, 0.7), at, board.text)
		if board.x ~= 0 then
			local tip = at * CFrame.new(math.sign(board.x) * 7.2, 0, 0)
			HorrorShapes.spike(root, tip, V(2.4, 3.2, 0.6), -math.sign(board.x), GLOW)
		end
	end
	HorrorShapes.crow(parent, lean * CFrame.new(0, height - 0.4, 0), 1.3)
end

-- Striped tent out of two pyramids; its entrance is the mouth of a grinning face.
function HorrorVillage.tent(parent: Instance, frame: CFrame, radius: number, height: number)
	local root = Kit.look(parent, "horror_tent", frame, V(radius / 30, height / 62, radius / 30))
	local wall = height * 0.3
	local side = radius * 0.94 * 0.83
	for i = 0, 7 do
		local turn = frame * CFrame.Angles(0, i * math.pi / 4, 0) * CFrame.new(0, 0, -radius * 0.9)
		local panel = turn * CFrame.new(0, wall / 2, 0) * CFrame.Angles(0.06, 0, 0)
		part(root, V(side, wall + 1, 1.6), panel, if i % 2 == 0 then PUMPKIN else BONE, CLOTH)
		if i > 0 then
			local stripe = panel * CFrame.new(0, 0, -0.9)
			local tint = if i % 2 == 0 then BONE else PUMPKIN
			trim(root, V(side * 0.32, wall + 1, 0.4), stripe, tint, CLOTH)
		end
		-- Bulbs around the edge, a few have gone out.
		local bulb = turn * CFrame.new(side * 0.4, wall + 0.6, -2.6)
		trim(
			root,
			V(1.9, 1.9, 1.9),
			bulb,
			if i % 3 == 2 then NIGHT else GLOW,
			if i % 3 == 2 then METAL else NEON
		)
	end
	local top = frame * CFrame.new(0, wall, 0) * CFrame.Angles(0.02, 0, 0.05)
	local span = radius * 1.9
	pyramid(root, top, span, height * 0.66, PUMPKIN_DARK, CLOTH)
	pyramid(root, top * CFrame.Angles(0, math.pi / 4, 0), span, height * 0.65, BONE, CLOTH)
	local tip = top * CFrame.new(0, height * 0.62, 0) * CFrame.Angles(0, 0, 0.16)
	trim(root, V(0.9, height * 0.24, 0.9), tip * CFrame.new(0, height * 0.12, 0), NIGHT, TIMBER)
	trim(root, V(9, 5, 0.5), tip * CFrame.new(4.8, height * 0.2, 0), GLOW, CLOTH)

	local front = frame * CFrame.new(0, 0, -radius * 0.9 - 1.4)
	trim(root, V(side * 0.62, wall * 0.84, 1), front * CFrame.new(0, wall * 0.42, 0), NIGHT, CLOTH)
	for i = -2, 2 do
		-- Teeth hang into the entrance.
		local tooth = front * CFrame.new(i * side * 0.115, wall * 0.74, -0.7)
		local size = V(side * 0.1, wall * 0.17, 0.5)
		local hanging = tooth * CFrame.Angles(0, 0, math.pi)
		HorrorShapes.spike(root, hanging, size, if i < 0 then 1 else -1, BONE)
	end
	for _, x in { -1, 1 } do
		local eye = front * CFrame.new(x * side * 0.27, wall * 1.34, 3.4)
		plate(root, eye, 3.6, 3, 6, NIGHT)
		HorrorShapes.spike(root, eye * CFrame.new(0, 0, -1.8), V(4.4, 3.4, 0.8), x, GLOW)
	end
	local board = front * CFrame.new(0, wall * 1.04, -0.8) * CFrame.Angles(0, 0, -0.05)
	HorrorShapes.sign(root, V(side * 0.96, wall * 0.26, 0.8), board, "GRUSEL-ZIRKUS")
end

local WHEEL_SPEED = 0.14 -- radians per second

-- The wheel hangs crooked between its legs, some of the gondolas are lost.
function HorrorVillage.ferris(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_ferris", frame)
	local hub = frame * CFrame.new(0, height * 0.54, 0) * CFrame.Angles(0, 0.05, 0.07)
	-- The clients let the wheel turn and the gondolas ride with it.
	local wheel = Kit.look(parent, "horror_wheel", hub)
	wheel:SetAttribute("Hub", hub)
	wheel:SetAttribute("Turn", WHEEL_SPEED)
	local radius = height * 0.4
	for _, z in { -7, 7 } do
		for _, x in { -1, 1 } do
			local foot = frame * V(x * 20, 0, z * 1.5)
			beam(root, foot, hub * V(0, 0, z), 3, PLANK_DARK, METAL)
			part(root, V(7, 3, 7), CFrame.new(foot) * frame.Rotation, STONE_DARK, COBBLE)
		end
		local brace = frame * CFrame.new(0, height * 0.22, z * 1.28)
		trim(root, V(24, 1.8, 1.8), brace * CFrame.Angles(0, 0, z * 0.012), IRON, METAL)
	end
	local axle = hub * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(wheel, 19, 2.6, axle, IRON, METAL))
	for _, z in { -1, 1 } do
		plate(wheel, hub * CFrame.new(0, 0, z * 5), 6, 1.6, 6, PUMPKIN)
		HorrorShapes.spike(wheel, hub * CFrame.new(-2, 1, z * 6), V(2.6, 2, 1), -1, GLOW)
		HorrorShapes.spike(wheel, hub * CFrame.new(2, 1, z * 6), V(2.6, 2, 1), 1, GLOW)
		trim(wheel, V(5.4, 1.2, 1), hub * CFrame.new(0, -2.4, z * 6), GLOW, NEON)
	end
	local count = 12
	local edge = 2 * radius * math.tan(math.pi / count) + 1
	for i = 0, count - 1 do
		local turn = hub * CFrame.Angles(0, 0, i * math.pi * 2 / count)
		for _, z in { -3.6, 3.6 } do
			-- One piece of the rim has slipped.
			local slip = if i == 4 and z > 0 then CFrame.Angles(0, 0, 0.28) else CFrame.identity
			local rim = turn * CFrame.new(0, radius, z) * slip
			trim(wheel, V(edge, 2.2, 1.6), rim, if i % 2 == 0 then PUMPKIN_DARK else PLANK, METAL)
		end
		trim(wheel, V(1.3, radius, 1.3), turn * CFrame.new(0, radius / 2, 0), IRON, METAL)
		local lit = i % 5 ~= 3
		local bulb = turn * CFrame.new(edge / 2, radius + 1, -4.2)
		trim(
			wheel,
			V(2.2, 2.2, 2.2),
			bulb,
			if lit then EMBER else NIGHT,
			if lit then NEON else METAL
		)
		if i % 2 == 0 and i ~= 10 then
			-- Gondolas hang down, whatever the wheel does.
			local pin = (turn * CFrame.new(0, radius, 0)).Position
			local sway = if i % 4 == 0 then 0.16 else -0.1
			local box = CFrame.new(pin) * frame.Rotation * CFrame.Angles(0, 0, sway)
			local tint = if i % 4 == 0 then PUMPKIN else MOSS
			local cabin = Kit.look(parent, "horror_gondola", box)
			cabin:SetAttribute("Hub", hub)
			cabin:SetAttribute("Turn", WHEEL_SPEED)
			cabin:SetAttribute("Upright", true)
			trim(cabin, V(10, 4.4, 7), box * CFrame.new(0, -9, 0), tint, METAL)
			trim(cabin, V(11, 1.4, 8), box * CFrame.new(0, -1.6, 0), NIGHT, METAL)
			for _, x in { -1, 1 } do
				trim(cabin, V(0.6, 7, 0.6), box * CFrame.new(x * 4.4, -4.6, 0), IRON, METAL)
			end
			trim(cabin, V(4.6, 1, 0.5), box * CFrame.new(0, -8.4, -3.7), GLOW, NEON)
		end
	end
	local lamp = trim(root, Vector3.one, hub * CFrame.new(0, 0, -9), EMBER)
	lamp.Transparency = 1
	Kit.light(lamp, EMBER, 60, 2)
end

function HorrorVillage.booth(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_booth", frame)
	local lean = frame * CFrame.Angles(0, 0, 0.06)
	part(root, V(10, height * 0.4, 9), lean * CFrame.new(0, height * 0.2, 0), PLANK, PLANKS)
	part(
		root,
		V(10, height * 0.36, 2),
		lean * CFrame.new(0, height * 0.58, 3.5),
		PLANK_DARK,
		PLANKS
	)
	for i = -2, 2 do
		local cloth = lean
			* CFrame.new(i * 2.6, height * 0.78, -1.4)
			* CFrame.Angles(-0.24, 0, i * 0.02)
		trim(root, V(2.6, 0.8, 13), cloth, if i % 2 == 0 then PUMPKIN else BONE, CLOTH)
	end
	for _, x in { -4.6, 4.6 } do
		trim(
			root,
			V(0.9, height * 0.4, 0.9),
			lean * CFrame.new(x, height * 0.56, -4),
			NIGHT,
			TIMBER
		)
	end
	local board = lean * CFrame.new(0, height * 0.24, -4.9) * CFrame.Angles(0, 0, -0.08)
	HorrorShapes.sign(root, V(9, 3.6, 0.6), board, "KASSE")
	HorrorShapes.lamp(parent, lean * CFrame.new(-2.6, height * 0.4, -2.4), 1.7)
	HorrorShapes.crow(parent, lean * CFrame.new(2.4, height * 0.4, -2), 1.1)
end

-- Cage on wheels, something looks out of the dark.
function HorrorVillage.wagon(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_wagon", frame)
	local bed = frame * CFrame.new(0, height * 0.24, 0) * CFrame.Angles(0, 0, 0.05)
	part(root, V(19, 1.6, 10), bed, PLANK_DARK, PLANKS)
	part(root, V(18, height * 0.5, 1), bed * CFrame.new(0, height * 0.27, 4), NIGHT, PLANKS)
	gable(
		root,
		bed * CFrame.new(0, height * 0.52, 0),
		V(20, height * 0.26, 13),
		PUMPKIN_DARK,
		CLOTH
	)
	trim(root, V(20, 1.2, 0.6), bed * CFrame.new(0, height * 0.52, -6), BONE, CLOTH)
	for i = -4, 4 do
		local bar = bed * CFrame.new(i * 2.1, height * 0.27, -4.2)
		trim(root, V(0.5, height * 0.5, 0.5), bar * CFrame.Angles(0, 0, i % 3 * 0.05), IRON, METAL)
	end
	for _, side in { -1, 1 } do
		local eye = bed * CFrame.new(side * 1.5 - 2, height * 0.34, 3.2)
		HorrorShapes.spike(root, eye, V(1.9, 1.3, 0.6), side, GLOW)
		for _, z in { -5.8, 5.8 } do
			local wheel = frame * CFrame.new(side * 6.4, 2.6, z)
			plate(root, wheel, 2.8, 0.9, 6, PUMPKIN, TIMBER)
		end
	end
	local board = bed * CFrame.new(5, height * 0.05, -5.3)
	HorrorShapes.sign(root, V(7, 2.4, 0.5), board, "BISSIG!")
end

return HorrorVillage
