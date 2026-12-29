--!strict
-- The brick city that every new creature destroys at the end of the fusion show: a street at night
-- with shops, brick houses, glass towers, cars, trees and lamps. Every storey is a chunk of its own
-- that can be blown away. The street runs along Z, the camera looks towards +Z.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local Ui = require(script.Parent.Parent.Ui)

-- Where a chunk is, `time` seconds after it was hit. The second value: it does not move any more.
export type Path = (time: number) -> (CFrame, boolean)
export type Chunk = {
	parts: { Part },
	offsets: { CFrame }, -- of the parts, seen from the middle
	middle: CFrame,
	size: Vector3,
	hidden: boolean?,
}
export type Block = {
	chunks: { Chunk }, -- from the ground to the roof
	foot: Vector3,
	height: number,
	side: number, -- of the street; 0 stands across its end
	hit: boolean,
}
export type Prop = { chunk: Chunk, at: Vector3, hit: boolean, drives: number? } -- studs per second along the street
export type City = {
	folder: Folder,
	blocks: { Block },
	props: { Prop },
	windows: { Part },
	lamps: { PointLight },
	road: Part,
	ground: Part,
	launch: (chunk: Chunk, path: Path, delay: number?) -> (),
	step: () -> (),
	-- Called where a flying chunk lands.
	landed: ((at: Vector3, size: number) -> ())?,
}

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local SMOOTH, BRICKS, GLASS, METAL, CONCRETE, GRASS, NEON =
	Enum.Material.SmoothPlastic,
	Enum.Material.Brick,
	Enum.Material.Glass,
	Enum.Material.Metal,
	Enum.Material.Concrete,
	Enum.Material.Grass,
	Enum.Material.Neon
local GRAVITY = 70

local CLEAR = 24 -- studs around the camera that stay free of flying pieces

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local WALLS = {
	rgb(196, 78, 62),
	rgb(232, 172, 84),
	rgb(92, 150, 190),
	rgb(176, 162, 142),
	rgb(128, 176, 128),
	rgb(206, 118, 160),
}
local TOWERS = { rgb(52, 74, 112), rgb(66, 62, 104), rgb(44, 88, 98) }
local LIT = { rgb(214, 170, 84), rgb(205, 180, 126), rgb(214, 146, 60), rgb(118, 168, 200) }
local DARK_GLASS = rgb(34, 44, 66)
local SIGNS = {
	{ text = "PIZZA", color = rgb(255, 90, 70) },
	{ text = "HOTEL", color = rgb(90, 200, 255) },
	{ text = "KINO", color = rgb(255, 200, 60) },
	{ text = "DONUTS", color = rgb(255, 120, 210) },
	{ text = "BANK", color = rgb(110, 240, 140) },
	{ text = "SPIELE", color = rgb(190, 130, 255) },
	{ text = "EIS", color = rgb(150, 240, 255) },
	{ text = "TACOS", color = rgb(255, 160, 60) },
}
local CARS = {
	rgb(225, 50, 50),
	rgb(255, 196, 40),
	rgb(60, 130, 235),
	rgb(196, 198, 206),
	rgb(70, 190, 100),
	rgb(255, 130, 40),
}

local City = {}

City.GROUND = -3.5 -- height of the street
City.FAR = 176 -- where the tower at the end of the street stands
City.HALF = 13 -- from the middle of the street to the kerb

---------------------------------------------------------------------------
-- Ways to fly

-- Thrown away with this speed; lies still where it comes down.
function City.thrown(chunk: Chunk, speed: Vector3, spin: Vector3): Path
	local from = chunk.middle
	local rest = City.GROUND + math.min(chunk.size.Y, chunk.size.X, chunk.size.Z) * 0.35
	local drop = math.max(from.Y - rest, 0)
	local lands = (speed.Y + math.sqrt(math.max(speed.Y ^ 2 + 2 * GRAVITY * drop, 0))) / GRAVITY
	return function(time)
		local t = math.min(time, lands)
		local at = from.Position + speed * t - V(0, GRAVITY / 2 * t * t, 0)
		return CFrame.new(at) * CFrame.Angles(spin.X * t, spin.Y * t, spin.Z * t) * from.Rotation,
			time >= lands
	end
end

-- Falls down on the spot and leans, as deep as `to`.
function City.sinking(chunk: Chunk, to: number, lean: Vector3, seconds: number): Path
	local from = chunk.middle
	return function(time)
		local share = math.clamp(time / seconds, 0, 1)
		local fall = share * share
		local y = from.Y + (to - from.Y) * fall
		return CFrame.new(from.X, y, from.Z) * CFrame.Angles(
			lean.X * fall,
			lean.Y * fall,
			lean.Z * fall
		) * from.Rotation,
			share >= 1
	end
end

---------------------------------------------------------------------------

-- `grain`: 1 is a city for the largest creatures; in larger ones the creature looks small.
-- `pause` is called again and again, so that the work can be spread over many frames.
function City.build(grain: number, pause: () -> ()): City
	local random = Random.new()
	local folder = Instance.new("Folder")
	folder.Name = "City"
	local windows: { Part } = {}
	local lamps: { PointLight } = {}
	local blocks: { Block } = {}
	local props: { Prop } = {}
	local thrifty = UserInputService.TouchEnabled
	local ground = City.GROUND

	local function pick<T>(list: { T }): T
		return list[random:NextInteger(1, #list)]
	end
	local function still(size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		local part = Kit.part(folder, size, color)
		part.Material = material
		part.Color = if material == NEON then Kit.dim(color) else color
		part.CFrame = BASE * at
		return part
	end
	local function newChunk(middle: CFrame, size: Vector3): Chunk
		return { parts = {}, offsets = {}, middle = middle, size = size }
	end
	local function add(
		chunk: Chunk,
		size: Vector3,
		at: CFrame,
		color: Color3,
		material: Enum.Material
	): Part
		local part = still(size, chunk.middle * at, color, material)
		table.insert(chunk.parts, part)
		table.insert(chunk.offsets, at)
		return part
	end
	local function addWindow(chunk: Chunk, size: Vector3, at: CFrame, lit: number)
		local on = random:NextNumber() < lit
		local part =
			add(chunk, size, at, if on then pick(LIT) else DARK_GLASS, if on then NEON else GLASS)
		if on then
			table.insert(windows, part)
		end
	end
	local function write(part: Part, face: Enum.NormalId, text: string, color: Color3)
		local screen = Ui.new("SurfaceGui", {
			Face = face,
			LightInfluence = 0,
			PixelsPerStud = 14,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			Parent = part,
		})
		Ui.label(text, 90, {
			Size = UDim2.fromScale(1, 1),
			TextColor3 = color:Lerp(WHITE, 0.55),
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = screen,
		})
	end

	-- A house: `wide` along the street, `deep` away from it. side 0 looks down the street.
	local signs = random:NextInteger(0, #SIGNS - 1)
	local function house(
		x: number,
		z: number,
		side: number,
		wide: number,
		deep: number,
		floors: number,
		glassy: boolean
	)
		local storey = 6.4 * grain
		local wall = if glassy then pick(TOWERS) else pick(WALLS)
		local material = if glassy
			then METAL
			elseif random:NextNumber() < 0.6 then BRICKS
			else SMOOTH
		local trim = if glassy then wall:Lerp(WHITE, 0.25) else wall:Lerp(WHITE, 0.6)
		local chunks: { Chunk } = {}
		-- Seen from a chunk: X is towards or away from the street, Z along it.
		local sizeX, sizeZ = if side == 0 then wide else deep, if side == 0 then deep else wide
		local front = CFrame.new(-side * (sizeX / 2 + 0.1), 0, 0)
		local rows = if thrifty then 2 else 3
		for floor = 1, floors do
			local body = V(sizeX, storey, sizeZ)
			local chunk = newChunk(CFrame.new(x, ground + (floor - 0.5) * storey, z), body)
			add(chunk, body, CFrame.identity, wall, material)
			-- A ledge around every storey.
			local ledge = CFrame.new(0, storey / 2 - 0.3, 0)
			add(chunk, V(sizeX + 0.8, 0.6, sizeZ + 0.8), ledge, trim, SMOOTH)
			local tall = storey * (if glassy then 0.72 else 0.5)
			if floor == 1 and side ~= 0 then
				-- A shop with a big window, a striped awning and a neon sign.
				local pane = V(0.2, storey * 0.6, sizeZ * 0.72)
				local shop = pick(LIT)
				table.insert(
					windows,
					add(chunk, pane, front * CFrame.new(0, -storey * 0.12, 0), shop, NEON)
				)
				signs = signs % #SIGNS + 1
				local sign = SIGNS[signs]
				local stripes = 5
				for i = 1, stripes do
					local long = sizeZ * 0.8 / stripes
					local at = front
						* CFrame.new(-side * 1.4, storey * 0.24, (i - (stripes + 1) / 2) * long)
						* CFrame.Angles(0, 0, side * 0.35)
					add(
						chunk,
						V(3, 0.3, long),
						at,
						if i % 2 == 0 then WHITE else sign.color,
						SMOOTH
					)
				end
				-- The sign sticks out over the pavement, so that it can be read from the street.
				local board = add(
					chunk,
					V(sizeZ * 0.42, storey * 0.42, 0.6),
					front * CFrame.new(-side * sizeZ * 0.21, storey * 0.62, -sizeZ * 0.3),
					sign.color:Lerp(BLACK, 0.72),
					SMOOTH
				)
				write(board, Enum.NormalId.Front, sign.text, sign.color)
				local tube = add(
					chunk,
					V(sizeZ * 0.42 + 0.5, 0.35, 0.8),
					front * CFrame.new(-side * sizeZ * 0.21, storey * 0.39, -sizeZ * 0.3),
					sign.color,
					NEON
				)
				table.insert(windows, tube)
			elseif side ~= 0 then
				for i = 1, rows do
					local along = (i - (rows + 1) / 2) * sizeZ / rows
					local size = V(0.25, tall, sizeZ / rows * (if glassy then 0.84 else 0.56))
					addWindow(chunk, size, front * CFrame.new(0, -0.2, along), 0.55)
				end
			end
			-- The side that looks at the camera.
			local across = if side == 0 then 5 else 2
			for i = 1, across do
				local along = (i - (across + 1) / 2) * sizeX / across
				local size = V(sizeX / across * (if glassy then 0.84 else 0.5), tall, 0.25)
				addWindow(chunk, size, CFrame.new(along, -0.2, -sizeZ / 2 - 0.1), 0.5)
			end
			table.insert(chunks, chunk)
			pause()
		end
		-- The roof, with something on it.
		local top = ground + floors * storey
		local roof = newChunk(CFrame.new(x, top + 0.6, z), V(sizeX, 3, sizeZ))
		add(roof, V(sizeX + 1.2, 1.2, sizeZ + 1.2), CFrame.identity, trim, SMOOTH)
		add(
			roof,
			V(sizeX - 1, 0.4, sizeZ - 1),
			CFrame.new(0, 0.5, 0),
			wall:Lerp(BLACK, 0.5),
			CONCRETE
		)
		if glassy then
			local mast = V(0.6, 9, 0.6) * grain
			add(roof, V(sizeX * 0.5, 3, sizeZ * 0.5), CFrame.new(0, 2, 0), wall, METAL)
			add(roof, mast, CFrame.new(0, 3.5 + mast.Y / 2, 0), trim, METAL)
			local light = CFrame.new(0, 3.8 + mast.Y, 0)
			table.insert(windows, add(roof, Vector3.one * 1.3, light, rgb(255, 50, 50), NEON))
		elseif random:NextNumber() < 0.5 then
			-- Water tank on legs.
			local tank = add(
				roof,
				V(4.4, 4.6, 4.6),
				CFrame.new(0, 5, 0) * CFrame.Angles(0, 0, math.rad(90)),
				rgb(150, 98, 60),
				Enum.Material.WoodPlanks
			)
			tank.Shape = Enum.PartType.Cylinder
			for i = 0, 3 do
				local at = CFrame.Angles(0, i / 4 * TAU, 0) * CFrame.new(1.4, 1.8, 1.4)
				add(roof, V(0.4, 2.6, 0.4), at, rgb(60, 60, 70), METAL)
			end
		else
			for i = -1, 1, 2 do
				add(roof, V(3, 2, 3), CFrame.new(i * 2.6, 1.6, i * 2), rgb(170, 175, 185), METAL)
			end
		end
		table.insert(chunks, roof)
		table.insert(blocks, {
			chunks = chunks,
			foot = V(x, ground, z),
			height = floors * storey,
			side = side,
			hit = false,
		})
		pause()
	end

	-- The ground.
	local meadow = still(V(900, 2, 620), CFrame.new(0, ground - 1.6, 200), rgb(58, 92, 62), GRASS)
	local half = City.HALF
	local road = still(
		V(half * 2, 1, 300),
		CFrame.new(0, ground - 0.5, 90),
		rgb(52, 54, 62),
		Enum.Material.Asphalt
	)
	for _, side in { -1, 1 } do
		still(
			V(30, 1, 300),
			CFrame.new(side * (half + 15), ground - 0.3, 90),
			rgb(150, 152, 160),
			Enum.Material.Pavement
		)
		still(V(0.7, 0.5, 300), CFrame.new(side * half, ground, 90), rgb(150, 152, 160), CONCRETE)
		still(
			V(0.35, 0.1, 300),
			CFrame.new(side * (half - 1.4), ground + 0.03, 90),
			rgb(206, 160, 44),
			SMOOTH
		)
	end
	for i = 0, 17 do
		still(V(0.8, 0.1, 6), CFrame.new(0, ground + 0.03, -36 + i * 13), WHITE, SMOOTH)
	end
	for i = 1, 8 do
		still(
			V(1.7, 0.12, 7),
			CFrame.new((i - 4.5) * 3, ground + 0.04, 24),
			rgb(196, 198, 206),
			SMOOTH
		)
	end
	pause()

	-- Both rows of houses. Farther back they get taller.
	local lot = 20
	for i = 0, 8 do
		for _, side in { -1, 1 } do
			local z = -4 + i * lot + (if side == 1 then 6 else 0)
			local glassy = random:NextNumber() < 0.2 + i * 0.06
			local floors = if glassy
				then random:NextInteger(5, 7) + i // 3
				else random:NextInteger(2, 4) + i // 3
			local wide, deep = lot - random:NextNumber(2.5, 4.5), random:NextNumber(14, 18)
			house(side * (half + 6 + deep / 2), z, side, wide, deep, floors, glassy)
		end
	end
	-- The tower that closes the street.
	house(0, City.FAR + 12, 0, 40, 20, 8, true)

	-- Simple towers behind them, as a skyline.
	for i = 1, 14 do
		local side = if i % 2 == 0 then 1 else -1
		local tall = random:NextNumber(50, 105) * grain
		local wide = random:NextNumber(16, 26)
		local x = side * (62 + (i % 5) * 17)
		local z = 40 + i * 14
		local tint = pick(TOWERS):Lerp(BLACK, 0.3)
		still(V(wide, tall, wide), CFrame.new(x, ground + tall / 2, z), tint, METAL)
		for k = 1, if thrifty then 3 else 6 do
			local size = V(wide * random:NextNumber(0.3, 0.8), 1.4, 0.3)
			local high = tall * (k / 7 + random:NextNumber(-0.03, 0.03))
			local at = CFrame.new(x, ground + high, z - wide / 2 - 0.1)
			table.insert(windows, still(size, at, pick(LIT), NEON))
		end
		pause()
	end

	local function prop(at: Vector3, size: Vector3, turn: number?): Chunk
		local chunk = newChunk(CFrame.new(at) * CFrame.Angles(0, turn or 0, 0), size)
		table.insert(props, { chunk = chunk, at = at, hit = false })
		return chunk
	end
	-- Lamps and trees by turns.
	for i = 0, 7 do
		for _, side in { -1, 1 } do
			local x, z = side * (half + 2.4), 4 + i * 21 + side * 3
			if (i + (side + 1) // 2) % 2 == 0 then
				local lamp = prop(V(x, ground + 5.5, z), V(2, 11, 2))
				add(lamp, V(0.7, 11, 0.7), CFrame.identity, rgb(48, 52, 66), METAL)
				local arm = CFrame.new(-side * 1.8, 5.4, 0)
				add(lamp, V(4, 0.5, 0.5), arm, rgb(48, 52, 66), METAL)
				local head = CFrame.new(-side * 3.4, 5, 0)
				local bulb = add(lamp, V(2, 0.5, 1.2), head, rgb(255, 226, 160), NEON)
				table.insert(windows, bulb)
				if i < 6 then
					local light = Instance.new("PointLight")
					light.Color, light.Range, light.Brightness = rgb(255, 210, 140), 28, 0.9
					light.Parent = bulb
					table.insert(lamps, light)
				end
			else
				local tree = prop(V(x, ground + 5, z), V(6, 9, 6), random:NextNumber(0, TAU))
				local bark, leaf = rgb(112, 74, 48), rgb(74, 160, 76)
				add(tree, V(1.2, 5, 1.2), CFrame.new(0, -2.4, 0), bark, Enum.Material.Wood)
				add(tree, V(6, 3, 6), CFrame.new(0, 1.2, 0), leaf, GRASS)
				add(tree, V(4.4, 2.6, 4.4), CFrame.new(0, 3.8, 0), leaf:Lerp(WHITE, 0.12), GRASS)
				add(tree, V(2.4, 1.8, 2.4), CFrame.new(0, 5.8, 0), leaf:Lerp(WHITE, 0.24), GRASS)
			end
		end
		pause()
	end
	-- Cars on both lanes.
	for i = 1, 8 do
		local side = if i % 2 == 0 then 1 else -1
		local chunk = prop(V(side * 6.4, ground + 1.7, 8 + i * 17), V(4.6, 3.4, 9), 0)
		props[#props].drives = side * -random:NextNumber(5, 9)
		local paint = CARS[(i - 1) % #CARS + 1]
		-- Left and right lane drive in different directions.
		local nose = if side == 1 then -1 else 1
		add(chunk, V(4.6, 1.5, 9), CFrame.new(0, -0.2, 0), paint, SMOOTH)
		add(chunk, V(4, 1.5, 4.6), CFrame.new(0, 1.2, -nose * 0.4), DARK_GLASS, GLASS)
		add(chunk, V(4.2, 0.3, 4.4), CFrame.new(0, 2, -nose * 0.4), paint, SMOOTH)
		for z = -1, 1, 2 do
			local axle = CFrame.new(0, -1, z * 2.8)
			local wheel = add(chunk, V(5, 1.7, 1.7), axle, rgb(26, 26, 32), SMOOTH)
			wheel.Shape = Enum.PartType.Cylinder
			local front = z == nose
			local bar = CFrame.new(0, 0, z * 4.52)
			local tint = if front then rgb(255, 246, 210) else rgb(255, 40, 40)
			table.insert(windows, add(chunk, V(3.8, 0.5, 0.15), bar, tint, NEON))
		end
		pause()
	end

	-- Everything that flies.
	type Flight = { chunk: Chunk, path: Path, from: number }
	local flights: { Flight } = {}
	local city: City
	local steppedAt = os.clock()
	local function launch(chunk: Chunk, path: Path, delay: number?)
		for index = #flights, 1, -1 do
			if flights[index].chunk == chunk then
				table.remove(flights, index)
			end
		end
		table.insert(flights, { chunk = chunk, path = path, from = os.clock() + (delay or 0) })
	end
	local function step()
		local now = os.clock()
		local parts: { BasePart }, places: { CFrame } = {}, {}
		local passed = math.min(now - steppedAt, 0.1)
		steppedAt = now
		local eye = Workspace.CurrentCamera.CFrame.Position
		for _, car in props do
			if not car.drives or car.hit then
				continue
			end
			local chunk = car.chunk
			chunk.middle += V(0, 0, car.drives * passed)
			car.at = chunk.middle.Position
			local place = BASE * chunk.middle
			for i, part in chunk.parts do
				table.insert(parts, part)
				table.insert(places, place * chunk.offsets[i])
			end
		end
		for index = #flights, 1, -1 do
			local flight = flights[index]
			local time = now - flight.from
			if time < 0 then
				continue
			end
			local chunk = flight.chunk
			local middle, over = flight.path(time)
			chunk.middle = middle
			local place = BASE * middle
			-- Nothing large may fly right in front of the camera.
			local near = chunk.size.Magnitude / 2 + CLEAR
			local hidden = (place.Position - eye).Magnitude < near
			if hidden ~= (chunk.hidden == true) then
				chunk.hidden = hidden
				for _, part in chunk.parts do
					part.LocalTransparencyModifier = if hidden then 1 else 0
				end
			end
			for i, part in chunk.parts do
				table.insert(parts, part)
				table.insert(places, place * chunk.offsets[i])
			end
			if over then
				flights[index] = flights[#flights]
				flights[#flights] = nil
				if city.landed then
					city.landed(middle.Position, chunk.size.X)
				end
			end
		end
		if #parts > 0 then
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end
	city = {
		folder = folder,
		blocks = blocks,
		props = props,
		windows = windows,
		lamps = lamps,
		road = road,
		ground = meadow,
		launch = launch,
		step = step,
		landed = nil,
	}
	return city
end

return City
