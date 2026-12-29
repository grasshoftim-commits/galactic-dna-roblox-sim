--!strict
-- The brick city that every new creature destroys at the end of the fusion show: a street at night
-- with shops, brick houses, glass towers, cars, trees and lamps. Every storey is a chunk of its own
-- that can be blown away. The street runs along Z, the camera looks towards +Z.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Cosmos = require(script.Parent.Cosmos)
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
	bridge: boolean?, -- the elevated railway
}
export type Prop = {
	chunk: Chunk,
	at: Vector3,
	hit: boolean,
	drives: Vector3?, -- studs per second
	person: boolean?, -- runs away as soon as there is an alarm
}
export type City = {
	folder: Folder,
	blocks: { Block },
	props: { Prop },
	windows: { Part },
	lamps: { PointLight },
	road: Part,
	ground: Part,
	gloss: { Part }, -- light that the wet street reflects
	alarm: boolean, -- everybody runs
	-- Brings the finished city to its place; it is built where nobody sees it.
	show: () -> (),
	raze: () -> (), -- the houses behind the street, once Show.Metro stands there
	launch: (chunk: Chunk, path: Path, delay: number?) -> (),
	step: () -> (),
	-- Called where a flying chunk lands.
	landed: ((at: Vector3, size: number) -> ())?,
}

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local SMOOTH, BRICKS, GLASS, METAL, CONCRETE, NEON =
	Enum.Material.SmoothPlastic,
	Enum.Material.Brick,
	Enum.Material.Glass,
	Enum.Material.Metal,
	Enum.Material.Concrete,
	Enum.Material.Neon
local GRAVITY = 70

local CLEAR = 24 -- studs around the camera that stay free of flying pieces

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local WALLS = {
	rgb(150, 62, 46),
	rgb(124, 52, 44),
	rgb(168, 148, 128),
	rgb(122, 118, 126),
	rgb(94, 92, 112),
	rgb(150, 104, 74),
}
local TOWERS = { rgb(48, 56, 92), rgb(58, 50, 92), rgb(40, 62, 86), rgb(66, 62, 84) }
local LIT = { rgb(176, 122, 44), rgb(168, 134, 74), rgb(172, 104, 36), rgb(182, 146, 88) }
local STRIPS = { rgb(24, 140, 210), rgb(170, 44, 200), rgb(204, 50, 120), rgb(86, 76, 206) }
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

local SHIRTS = {
	rgb(200, 40, 40),
	rgb(60, 110, 200),
	rgb(240, 200, 60),
	rgb(90, 170, 90),
	rgb(150, 80, 200),
	rgb(230, 230, 235),
}
local SKINS = { rgb(245, 205, 150), rgb(204, 142, 105), rgb(255, 224, 180), rgb(124, 84, 60) }
local HAIR = { rgb(40, 28, 24), rgb(120, 70, 40), rgb(140, 90, 210), rgb(230, 190, 90) }
local AWAY = Vector3.new(0, -2600, 0) -- where the city is built

local City = {}

City.GROUND = -3.5 -- height of the street
City.FAR = 176 -- where the tower at the end of the street stands
City.HALF = 13 -- from the middle of the street to the kerb
City.TRACKS = 24 -- height of the elevated railway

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
function City.build(parent: Instance, grain: number, pause: () -> ()): City
	local random = Random.new()
	local folder = Instance.new("Folder")
	folder.Name = "City"
	folder.Parent = parent
	local windows: { Part } = {}
	local lamps: { PointLight } = {}
	local blocks: { Block } = {}
	local props: { Prop } = {}
	local thrifty = UserInputService.TouchEnabled
	local ground = City.GROUND
	local every: { BasePart }, homes: { CFrame } = {}, {}

	local function pick<T>(list: { T }): T
		return list[random:NextInteger(1, #list)]
	end
	local function still(size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		local part = Kit.part(folder, size, color)
		part.Material = material
		part.Color = if material == NEON then Kit.dim(color) else color
		local place = BASE * at
		part.CFrame = place + AWAY
		table.insert(every, part)
		table.insert(homes, place)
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
		local strip = pick(STRIPS)
		local striped = glassy and random:NextNumber() < 0.75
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
					local size = V(0.25, tall, sizeZ / rows * (if glassy then 0.7 else 0.5))
					addWindow(chunk, size, front * CFrame.new(0, -0.2, along), 0.68)
				end
			end
			-- The side that looks at the camera.
			local across = if side == 0 then 5 else 2
			for i = 1, across do
				local along = (i - (across + 1) / 2) * sizeX / across
				local size = V(sizeX / across * (if glassy then 0.84 else 0.5), tall, 0.25)
				addWindow(chunk, size, CFrame.new(along, -0.2, -sizeZ / 2 - 0.1), 0.5)
			end
			if striped then
				-- One line of light from the pavement to the roof.
				local edge = CFrame.new(-side * (sizeX / 2 + 0.2), 0, -sizeZ / 2 - 0.2)
				local thick = if side == 0 then 4 else 0.9
				table.insert(windows, add(chunk, V(thick, storey, 1.5), edge, strip, NEON))
			end
			if not glassy and side ~= 0 then
				-- Pillars at the corners, like stacked bricks.
				for k = -1, 1, 2 do
					local at = front * CFrame.new(-side * 0.15, 0, k * (sizeZ / 2 - 0.7))
					add(chunk, V(0.9, storey - 0.6, 1.5), at, wall:Lerp(BLACK, 0.25), BRICKS)
				end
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
				rgb(92, 84, 86),
				METAL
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
	local meadow = still(V(900, 2, 860), CFrame.new(0, ground - 1.6, 80), rgb(38, 40, 52), CONCRETE)
	local half = City.HALF
	-- It has rained: the street is dark and mirrors the lights.
	local road =
		still(V(half * 2, 1, 460), CFrame.new(0, ground - 0.5, 10), rgb(26, 27, 38), SMOOTH)
	road.Reflectance = 0.06
	local gloss: { Part } = {}
	local function mirrored(x: number, z: number, wide: number, long: number, color: Color3)
		local part = still(V(wide, 0.04, long), CFrame.new(x, ground + 0.05, z), color, NEON)
		part.Transparency = 0.8
		table.insert(gloss, part)
	end
	for _, side in { -1, 1 } do
		still(
			V(30, 1, 460),
			CFrame.new(side * (half + 15), ground - 0.3, 10),
			rgb(96, 94, 112),
			Enum.Material.Pavement
		)
		still(V(0.9, 0.7, 460), CFrame.new(side * half, ground, 10), rgb(120, 118, 136), CONCRETE)
	end
	for i = 0, 17 do
		still(
			V(0.7, 0.1, 6),
			CFrame.new(0, ground + 0.03, -36 + i * 13),
			rgb(214, 210, 200),
			SMOOTH
		)
	end
	for _, z in { 18, 124 } do
		for i = 1, 8 do
			still(
				V(1.8, 0.12, 8),
				CFrame.new((i - 4.5) * 3, ground + 0.04, z),
				rgb(150, 150, 160),
				SMOOTH
			)
		end
	end
	for i = 1, if thrifty then 14 else 30 do
		-- Narrow stripes in the colours of lamps and signs, long towards the camera.
		local color = if i % 3 == 0 then pick(STRIPS) else pick(LIT)
		mirrored(
			random:NextNumber(-half + 1, half - 1),
			-20 + i * 6.4,
			random:NextNumber(0.3, 1.1),
			random:NextNumber(7, 20),
			color
		)
	end
	pause()

	-- Both rows of houses. Farther back they get taller.
	local lot = 20
	for i = 0, 8 do
		if i == 5 then
			continue -- the railway needs the room
		end
		for _, side in { -1, 1 } do
			local z = -4 + i * lot + (if side == 1 then 6 else 0)
			local glassy = random:NextNumber() < 0.25 + i * 0.07
			local floors = if glassy
				then random:NextInteger(6, 8) + i // 2
				else random:NextInteger(2, 4) + i // 3
			local wide, deep = lot - random:NextNumber(2.5, 4.5), random:NextNumber(14, 18)
			house(side * (half + 6 + deep / 2), z, side, wide, deep, floors, glassy)
		end
	end
	-- An elevated railway crosses the street, a train is on its way.
	local tracks = City.TRACKS
	do
		local z = 96
		local stone, steel = rgb(128, 124, 138), rgb(58, 60, 80)
		local pieces: { Chunk } = {}
		for _, side in { -1, 1 } do
			local tall = tracks - 2
			local pillar =
				newChunk(CFrame.new(side * (half + 3), ground + tall / 2, z), V(4, tall, 6))
			add(pillar, V(3.4, tall, 5), CFrame.identity, stone, CONCRETE)
			add(pillar, V(6, 2.4, 8), CFrame.new(0, tall / 2 - 1, 0), stone, CONCRETE)
			table.insert(pieces, pillar)
		end
		for i = -4, 4 do
			local deck = newChunk(CFrame.new(i * 14, ground + tracks - 1, z), V(14, 3, 9))
			add(deck, V(14, 1.6, 9), CFrame.identity, steel, METAL)
			for _, k in { -1, 1 } do
				add(
					deck,
					V(14, 1.4, 0.5),
					CFrame.new(0, 1.4, k * 4.3),
					steel:Lerp(WHITE, 0.12),
					METAL
				)
				add(deck, V(14, 0.3, 0.4), CFrame.new(0, 1, k * 1.5), stone, METAL)
			end
			local lamp =
				add(deck, V(9, 0.4, 0.3), CFrame.new(0, -0.6, -4.6), rgb(60, 150, 255), NEON)
			table.insert(windows, lamp)
			table.insert(pieces, deck)
		end
		table.insert(blocks, {
			chunks = pieces,
			foot = V(0, ground, z),
			height = tracks,
			side = 0,
			hit = false,
			bridge = true,
		})
		for i = 1, 5 do
			local at = V(-24 - i * 15, ground + tracks + 3, z)
			local car = newChunk(CFrame.new(at), V(14, 5, 6))
			add(car, V(14, 2, 6), CFrame.new(0, -1.4, 0), rgb(40, 70, 150), SMOOTH)
			add(car, V(14, 1, 6), CFrame.new(0, 2, 0), rgb(196, 200, 214), SMOOTH)
			local glass =
				add(car, V(13.4, 1.9, 5.8), CFrame.new(0, 0.5, 0), rgb(120, 200, 255), NEON)
			table.insert(windows, glass)
			for k = -2, 2 do
				add(car, V(0.7, 2, 6.1), CFrame.new(k * 3.2, 0.5, 0), rgb(30, 40, 80), SMOOTH)
			end
			table.insert(props, {
				chunk = car,
				at = at,
				hit = false,
				drives = V(20, 0, 0),
			})
			pause()
		end
	end

	-- The tower that closes the street.
	house(0, City.FAR + 12, 0, 40, 20, 8, true)

	local distant = #every + 1
	-- Behind it stands the tallest one of all, in steps, and a skyline that fades into the haze.
	local HAZE = rgb(74, 48, 128)
	do
		local wide, high = 58, ground
		for i = 1, 6 do
			local tall = (46 - i * 4) * grain
			local z = City.FAR + 70
			local tint = TOWERS[1]:Lerp(HAZE, 0.25)
			still(V(wide, tall, wide), CFrame.new(0, high + tall / 2, z), tint, METAL)
			local front = z - wide / 2 - 0.2
			for k = -1, 1 do
				local color = if k == 0 then STRIPS[1] else STRIPS[2]
				local size = V(if k == 0 then wide * 0.14 else 1.6, tall * 0.94, 0.4)
				local at = CFrame.new(k * wide * 0.42, high + tall / 2, front)
				table.insert(windows, still(size, at, color, NEON))
			end
			for k = 1, 5 do
				for _, side in { -1, 1 } do
					local size = V(wide * 0.2, 1.8, 0.4)
					local at = CFrame.new(side * wide * 0.25, high + tall * (k - 0.5) / 5, front)
					table.insert(windows, still(size, at, pick(LIT), NEON))
				end
			end
			high += tall
			wide *= 0.74
			pause()
		end
		local mast = CFrame.new(0, high + 22, City.FAR + 70)
		still(V(2, 44, 2), mast, rgb(120, 124, 150), METAL)
		still(Vector3.one * 4, mast * CFrame.new(0, 23, 0), rgb(255, 60, 60), NEON)
	end
	for i = 1, if thrifty then 14 else 24 do
		local side = if i % 2 == 0 then 1 else -1
		local tall = random:NextNumber(60, 150) * grain
		local wide = random:NextNumber(16, 28)
		local x = side * (58 + (i % 5) * 19)
		local z = 46 + i * 10
		local far = i / 24
		local tint = pick(TOWERS):Lerp(BLACK, 0.25):Lerp(HAZE, far * 0.5)
		still(V(wide, tall, wide), CFrame.new(x, ground + tall / 2, z), tint, METAL)
		local front = z - wide / 2 - 0.1
		if i % 3 ~= 0 then
			local size = V(wide * 0.12, tall * random:NextNumber(0.5, 0.9), 0.4)
			local at = CFrame.new(x - side * wide * 0.36, ground + tall * 0.52, front)
			table.insert(windows, still(size, at, pick(STRIPS), NEON))
		end
		for k = 1, if thrifty then 4 else 9 do
			local size = V(wide * random:NextNumber(0.16, 0.5), 1.5, 0.3)
			local high = tall * (k / 10 + random:NextNumber(-0.02, 0.02))
			local at = CFrame.new(x + random:NextNumber(-0.12, 0.2) * wide, ground + high, front)
			table.insert(windows, still(size, at, pick(LIT), NEON))
		end
		if i % 4 < 2 and i > 8 then
			-- A bridge between two towers.
			local at = CFrame.new(side * 40, ground + 48 + i * 1.6, z)
			still(V(62, 3, 5), at, tint:Lerp(WHITE, 0.08), METAL)
			table.insert(
				windows,
				still(V(60, 0.6, 0.4), at * CFrame.new(0, 0.4, -2.7), LIT[1], NEON)
			)
		end
		pause()
	end

	-- The other end of the street, seen when the camera is behind the creature.
	for i = -4, 4 do
		local tall = (70 + (i * i * 7 + i * 13) % 50 + 40 * (1 - math.abs(i) / 4)) * grain
		local x, z = i * 34, -215 - math.abs(i) % 2 * 24
		local tint = pick(TOWERS):Lerp(HAZE, 0.2)
		still(V(30, tall, 26), CFrame.new(x, ground + tall / 2, z), tint, METAL)
		local size = V(2.4, tall * 0.8, 0.4)
		local strip = CFrame.new(x + 10, ground + tall * 0.5, z + 13.2)
		table.insert(windows, still(size, strip, pick(STRIPS), NEON))
		for k = 1, if thrifty then 4 else 8 do
			local at = CFrame.new(x - 4 + random:NextNumber(-4, 4), ground + tall * k / 9, z + 13.2)
			local wide = random:NextNumber(5, 14)
			table.insert(windows, still(V(wide, 1.8, 0.3), at, pick(LIT), NEON))
		end
		pause()
	end

	local distantEnd = #every
	-- The sky: a galaxy, planets, one of them with rings.
	local sky = Instance.new("Folder")
	sky.Name = "Sky"
	local swirl = Cosmos.galaxy(
		sky,
		230,
		3,
		if thrifty then 90 else 190,
		{ rgb(150, 70, 255), rgb(80, 90, 255), rgb(255, 120, 220) }
	)
	swirl.hub.CFrame = BASE
		* CFrame.new(70, 330, 640)
		* CFrame.Angles(math.rad(-62), 0.3, math.rad(18))
	pause()
	local function planet(at: Vector3, size: number, color: Color3, ringed: boolean)
		local ball = Kit.part(sky, Vector3.one * size, color, true)
		ball.Material, ball.Color = Enum.Material.Slate, color
		ball.CFrame = BASE * CFrame.new(at)
		local shine = Kit.part(sky, Vector3.one * size * 1.08, color:Lerp(WHITE, 0.3), true)
		shine.Transparency = 0.88
		shine.CFrame = ball.CFrame
		if ringed then
			local ring = Kit.rig(sky)
			ring.hub.CFrame = ball.CFrame * CFrame.Angles(0.35, 0, -0.45)
			Kit.ring(ring, CFrame.identity, size * 0.82, size * 0.13, { color, WHITE }, 40)
		end
	end
	planet(V(-270, 250, 520), 120, rgb(112, 84, 170), true)
	planet(V(250, 230, 560), 86, rgb(120, 122, 150), false)
	planet(V(-120, 330, 640), 34, rgb(90, 80, 140), false)
	planet(V(140, 170, 640), 26, rgb(150, 110, 190), false)
	planet(V(190, 210, -560), 100, rgb(150, 90, 90), true)
	pause()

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
				local iron = rgb(26, 26, 36)
				local lamp = prop(V(x, ground + 5.5, z), V(2, 11, 2))
				add(lamp, V(0.6, 9, 0.6), CFrame.new(0, -1, 0), iron, METAL)
				add(lamp, V(1.6, 1.6, 1.6), CFrame.new(0, -4.8, 0), iron, METAL)
				add(lamp, V(2, 0.4, 2), CFrame.new(0, 3.6, 0), iron, METAL)
				add(lamp, V(2.4, 0.5, 2.4), CFrame.new(0, 6.2, 0), iron, METAL)
				add(lamp, V(1.1, 0.6, 1.1), CFrame.new(0, 6.7, 0), iron, METAL)
				local bulb =
					add(lamp, V(1.6, 2.2, 1.6), CFrame.new(0, 4.9, 0), rgb(255, 206, 120), NEON)
				table.insert(windows, bulb)
				mirrored(x - side * 5, z - 5, 1.2, 15, rgb(255, 190, 90))
				if i < 6 then
					local light = Instance.new("PointLight")
					light.Color, light.Range, light.Brightness = rgb(255, 210, 140), 28, 0.9
					light.Parent = bulb
					table.insert(lamps, light)
				end
			else
				local tree = prop(V(x, ground + 5, z), V(6, 9, 6), random:NextNumber(0, TAU))
				local bark, leaf = rgb(112, 66, 40), rgb(48, 140, 50)
				add(tree, V(1.4, 6, 1.4), CFrame.new(0, -2, 0), bark, Enum.Material.WoodPlanks)
				-- The crown is made of big bricks with studs on them.
				for k, spot in
					{
						V(-1.4, 2, -1),
						V(1.6, 2.4, 1.2),
						V(1.2, 1.8, -1.8),
						V(-1.2, 2.8, 1.8),
						V(0, 5, 0),
					}
				do
					local wide = if k == 5 then 4.4 else 4
					local tint = leaf:Lerp(if k % 2 == 0 then WHITE else BLACK, 0.1)
					add(tree, V(wide, 3, wide), CFrame.new(spot), tint, SMOOTH)
					if not thrifty or k == 5 then
						for n = 0, 3 do
							local at = spot
								+ V((n % 2 - 0.5) * wide * 0.5, 1.7, (n // 2 - 0.5) * wide * 0.5)
							local stud = add(
								tree,
								V(0.5, 1.2, 1.2),
								CFrame.new(at) * CFrame.Angles(0, 0, TAU / 4),
								tint,
								SMOOTH
							)
							stud.Shape = Enum.PartType.Cylinder
						end
					end
				end
			end
		end
		pause()
	end
	-- Cars on both lanes.
	for i = 1, 8 do
		local side = if i % 2 == 0 then 1 else -1
		local chunk = prop(V(side * 6.4, ground + 1.7, 8 + i * 17), V(4.6, 3.4, 9), 0)
		props[#props].drives = V(0, 0, side * -random:NextNumber(5, 9))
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

	-- People on both pavements.
	for i = 1, if thrifty then 7 else 16 do
		local side = if i % 2 == 0 then 1 else -1
		local heading = if i % 3 == 0 then 0 else math.pi
		local at = V(side * (half + random:NextNumber(1.6, 5)), ground + 2.7, -6 + i * 7.5)
		local chunk = prop(at, V(4, 5, 2), 0)
		local own = props[#props]
		own.person = true
		own.drives = V(0, 0, if heading == 0 then -3 else 3)
		local shirt, skin = pick(SHIRTS), pick(SKINS)
		local trousers = if i % 2 == 0 then rgb(34, 38, 60) else rgb(70, 90, 140)
		local look = CFrame.Angles(0, heading, 0)
		add(chunk, V(2, 2, 1), look, shirt, SMOOTH)
		add(chunk, V(1.25, 1.25, 1.25), look * CFrame.new(0, 1.65, 0), skin, SMOOTH)
		add(chunk, V(1.45, 0.6, 1.45), look * CFrame.new(0, 2.2, 0.1), pick(HAIR), SMOOTH)
		for _, k in { -1, 1 } do
			local step = CFrame.Angles(k * 0.45, 0, 0)
			local leg = look * CFrame.new(k * 0.5, -1, 0) * step * CFrame.new(0, -0.9, 0)
			local arm = look * CFrame.new(k * 1.5, 0.8, 0) * step:Inverse() * CFrame.new(0, -0.8, 0)
			add(chunk, V(0.95, 1.9, 0.95), leg, trousers, SMOOTH)
			add(chunk, V(0.9, 1.9, 0.9), arm, if i % 4 == 0 then skin else shirt, SMOOTH)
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
			local drives = car.drives
			if not drives or car.hit then
				continue
			end
			local chunk = car.chunk
			if car.person and city.alarm then
				-- Everybody runs towards the camera, away from what is coming, in little leaps.
				local wide = chunk.size.X + car.at.X * 0.01
				local leap = math.abs(math.sin(now * 11 + wide * 40)) * 0.8
				chunk.middle =
					CFrame.new(car.at.X, ground + 2.7 + leap, chunk.middle.Z - 46 * passed)
				if drives.Z > 0 then
					chunk.middle *= CFrame.Angles(0, math.pi, 0)
				end
				if chunk.middle.Z < -190 then
					car.hit = true -- got away
					chunk.middle += V(0, -900, 0)
				end
			else
				chunk.middle += drives * passed
			end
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
		gloss = gloss,
		alarm = false,
		show = function()
			sky.Parent = folder
			Workspace:BulkMoveTo(every, homes, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		raze = function()
			for index = distant, distantEnd do
				every[index]:Destroy()
			end
		end,
		launch = launch,
		step = step,
		landed = nil,
	}
	return city
end

return City
