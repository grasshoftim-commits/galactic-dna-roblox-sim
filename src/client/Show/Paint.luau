--!strict
-- Pictures that the fusion show paints itself, pixel by pixel: the veins of a sun, rays of light. They are painted bit by bit
-- in the background, and whoever asks for one gets it as soon as it is dry.

local AssetService = game:GetService("AssetService")

local Kit = require(script.Parent.Kit)

type Dress = MeshPart | ImageLabel
type Painter = (u: number, v: number) -> (number, number, number, number) -- 0 to 1, red to alpha

local V = Vector3.new
local TAU = math.pi * 2
local WHITE = Kit.WHITE
local BUDGET = 0.0025 -- seconds of painting in one frame
local clamp, noise = math.clamp, math.noise

local Paint = {}

local ready: { [string]: Content } = {}
local waiting: { [string]: { Dress } } = {}
local order: { string } = {}
local working = false
local ball: MeshPart? = nil

---------------------------------------------------------------------------
-- What the pictures look like

-- Runs through a list of colours.
local function ramp(colors: { Vector3 }, t: number): (number, number, number)
	local at = clamp(t, 0, 0.9999) * (#colors - 1)
	local index = math.floor(at)
	local color = colors[index + 1]:Lerp(colors[index + 2], at - index)
	return color.X, color.Y, color.Z
end

-- The place on a ball that a pixel lands on, so that there is no seam.
local function onBall(u: number, v: number): (number, number, number)
	local a, b = u * TAU, v * math.pi
	return math.cos(a) * math.sin(b), math.cos(b), math.sin(a) * math.sin(b)
end

local MAGMA = { V(0.2, 0.01, 0), V(0.62, 0.05, 0), V(1, 0.3, 0.02), V(1, 0.78, 0.25), V(1, 1, 0.8) }
local PLASMA =
	{ V(0, 0.01, 0.16), V(0.02, 0.1, 0.62), V(0.08, 0.4, 1), V(0.5, 0.85, 1), V(1, 1, 1) }
local FROST = {
	V(0.02, 0.12, 0.3),
	V(0.12, 0.42, 0.72),
	V(0.45, 0.78, 0.95),
	V(0.85, 0.97, 1),
	V(1, 1, 1),
}
local GOLD =
	{ V(0.24, 0.1, 0.02), V(0.62, 0.32, 0.08), V(0.95, 0.62, 0.2), V(1, 0.86, 0.5), V(1, 1, 0.85) }

local LEAVES =
	{ V(0.01, 0.1, 0.02), V(0.05, 0.36, 0.08), V(0.24, 0.72, 0.14), V(0.75, 1, 0.35), V(1, 1, 0.8) }
local RIND = {
	V(0.14, 0.02, 0.01),
	V(0.5, 0.11, 0.02),
	V(0.92, 0.32, 0.04),
	V(1, 0.56, 0.12),
	V(1, 0.85, 0.4),
}
local HEAVEN = {
	V(0.5, 0.32, 0.06),
	V(0.95, 0.68, 0.2),
	V(1, 0.88, 0.5),
	V(1, 0.97, 0.82),
	V(1, 1, 1),
}
local FORGE =
	{ V(0.1, 0.09, 0.12), V(0.3, 0.27, 0.32), V(0.8, 0.2, 0.08), V(1, 0.62, 0.2), V(1, 1, 0.8) }
local VOID =
	{ V(0.02, 0, 0.05), V(0.12, 0.02, 0.28), V(0.42, 0.08, 0.85), V(0.8, 0.45, 1), V(1, 0.92, 1) }
local FOSSIL =
	{ V(0.12, 0.05, 0.02), V(0.4, 0.2, 0.08), V(0.85, 0.42, 0.1), V(1, 0.75, 0.3), V(1, 1, 0.85) }

-- The face that is cut into the haunted moon. `x`, `y`: angles from its middle, `rim` makes it
-- larger.
local function isCut(x: number, y: number, rim: number): boolean
	local side = math.abs(x)
	local eye = (y - 0.12 - side * 0.2 + rim) / (0.46 + rim * 2)
	if eye > 0 and eye < 1 and math.abs(side - 0.42) < (0.27 + rim) * (1 - eye) then
		return true
	end
	local nose = (y + 0.1 + rim) / (0.2 + rim * 2)
	if nose > 0 and nose < 1 and side < (0.1 + rim) * (1 - nose) then
		return true
	end
	-- A wide grin with pointed teeth from above and below.
	local curve = -0.5 + x * x * 0.62
	local tooth = math.abs(x * 4.4 % 1 - 0.5) * 0.24
	return side < 0.74 + rim and y < curve + 0.17 - tooth + rim and y > curve - 0.21 + tooth - rim
end

local STARS: { [string]: Painter } = {
	-- Glowing veins that meander over dark rock.
	magma = function(u, v)
		local x, y, z = onBall(u, v)
		local bend = noise(x * 2, y * 2, z * 2) * 1.2
		local wide = clamp(1 - math.abs(noise(x * 3 + bend, y * 3 + bend, z * 3)) * 2.4, 0, 1)
		local fine = clamp(1 - math.abs(noise(x * 7 + bend * 2, y * 7, z * 7 + 9)) * 2.6, 0, 1)
		local r, g, b = ramp(MAGMA, wide ^ 3 * 0.9 + fine ^ 5 * 0.45)
		return r, g, b, 1
	end,
	-- Threads of lightning, much finer.
	electro = function(u, v)
		local x, y, z = onBall(u, v)
		local bend = noise(x * 3, y * 3, z * 3) * 1.6
		local a = clamp(1 - math.abs(noise(x * 5 + bend, y * 5 - bend, z * 5)) * 3.4, 0, 1)
		local b = clamp(1 - math.abs(noise(x * 9 - bend, y * 9 + bend, z * 9 + 4)) * 4, 0, 1)
		local red, green, blue = ramp(PLASMA, a ^ 3 * 0.85 + b ^ 3 * 0.55 + 0.05)
		return red, green, blue, 1
	end,
	-- Plates of ice with bright cracks between them.
	ice = function(u, v)
		local x, y, z = onBall(u, v)
		local plate = noise(x * 2.4, y * 2.4, z * 2.4) + 0.5 * noise(x * 6, y * 6, z * 6)
		local crack = clamp(1 - math.abs(noise(x * 4.3, y * 4.3 + 7, z * 4.3)) * 9, 0, 1)
		local hair = clamp(1 - math.abs(noise(x * 11, y * 11, z * 11 + 3)) * 9, 0, 1)
		local r, g, b = ramp(FROST, 0.3 + plate * 0.45 + crack ^ 2 * 0.7 + hair ^ 2 * 0.25)
		return r, g, b, 1
	end,
	-- Bands of storms around a golden giant.
	desert = function(u, v)
		local x, y, z = onBall(u, v)
		local bend = noise(x * 2.5, y * 6, z * 2.5) * 0.22 + noise(x * 7, y * 14, z * 7) * 0.07
		local band = 0.5 + 0.5 * math.sin((y + bend) * 17)
		local grain = noise(x * 14, y * 30, z * 14) * 0.22
		local r, g, b = ramp(GOLD, band * 0.75 + grain + 0.08)
		return r, g, b, 1
	end,
	-- Leaves over leaves, light in the gaps.
	jungle = function(u, v)
		local x, y, z = onBall(u, v)
		local bend = noise(x * 3, y * 3, z * 3)
		local leaf = math.abs(math.sin((x + bend * 0.4) * 13) * math.sin((y - z + bend * 0.4) * 11))
		local vein = clamp(1 - math.abs(noise(x * 6, y * 6 + 3, z * 6)) * 6, 0, 1)
		local r, g, b = ramp(LEAVES, 0.15 + leaf * 0.5 + vein ^ 3 * 0.55)
		return r, g, b, 1
	end,
	-- A blood-orange moon with ribs like a pumpkin; a carved face glows on three sides.
	horror = function(u, v)
		local across, up = (u * 3 % 1 - 0.5) * 2.1, (0.5 - v) * math.pi
		if isCut(across, up, 0) then
			local flicker = noise(u * 20, v * 14) * 0.25
			return 0.78 + flicker, 1, 0.26 + flicker, 1
		elseif isCut(across, up, 0.045) then
			return 0.12, 0.03, 0, 1
		end
		local x, y, z = onBall(u, v)
		local rib = math.abs(math.sin(u * TAU * 7.5)) ^ 0.5
		local spots = noise(x * 5, y * 5, z * 5) * 0.32 + noise(x * 13, y * 13, z * 13) * 0.14
		local r, g, b = ramp(RIND, 0.12 + rib * 0.44 + spots)
		return r, g, b, 1
	end,
	-- Soft golden clouds.
	olympus = function(u, v)
		local x, y, z = onBall(u, v)
		local cloud = noise(x * 2, y * 4, z * 2) + 0.5 * noise(x * 5, y * 9, z * 5)
		local fine = noise(x * 12, y * 18, z * 12) * 0.25
		local r, g, b = ramp(HEAVEN, 0.45 + cloud * 0.6 + fine)
		return r, g, b, 1
	end,
	-- Plates of iron, white-hot at the seams.
	medieval = function(u, v)
		local fx, fy = math.abs(u * 12 % 1 - 0.5) * 2, math.abs(v * 7 % 1 - 0.5) * 2
		local seam = clamp((math.max(fx, fy) - 0.8) * 5, 0, 1)
		local plate = noise(math.floor(u * 12) * 3.7 + 0.5, math.floor(v * 7) * 5.1 + 0.5) * 0.3
		local r, g, b = ramp(FORGE, 0.16 + plate + seam ^ 2 * 0.8)
		return r, g, b, 1
	end,
	-- Violet eddies in the dark.
	shadow = function(u, v)
		local x, y, z = onBall(u, v)
		local bend = noise(x * 2, y * 2, z * 2) * 2.4
		local eddy = 0.5 + 0.5 * math.sin((x + y) * 6 + bend * 5)
		local rim = clamp(1 - math.abs(noise(x * 4 + bend, y * 4, z * 4)) * 4, 0, 1)
		local r, g, b = ramp(VOID, eddy ^ 3 * 0.45 + rim ^ 4 * 0.75)
		return r, g, b, 1
	end,
	-- Scales, like the back of a giant.
	dino = function(u, v)
		local row = math.floor(v * 22)
		local fx, fy = (u * 34 + row % 2 * 0.5) % 1 - 0.5, v * 22 % 1
		local scale = clamp(1 - math.sqrt(fx * fx * 3 + fy * fy) * 0.95, 0, 1)
		local x, y, z = onBall(u, v)
		local heat = noise(x * 2.5, y * 2.5, z * 2.5) * 0.5
		local r, g, b = ramp(FOSSIL, 0.16 + scale * 0.5 + heat)
		return r, g, b, 1
	end,
}

-- Flat pictures. All of them are white, so that they can take any colour.
local function flat(alpha: (r: number, a: number, x: number, y: number) -> number): Painter
	return function(u, v)
		local x, y = u * 2 - 1, v * 2 - 1
		return 1, 1, 1, clamp(alpha(math.sqrt(x * x + y * y), math.atan2(y, x), x, y), 0, 1)
	end
end

local FLATS: { [string]: Painter } = {
	rays = flat(function(r, a)
		local cx, cy = math.cos(a), math.sin(a)
		local beam = noise(cx * 9, cy * 9, 0.5) + 0.6 * noise(cx * 24, cy * 24, 4)
		return (0.25 + beam * 1.5) * clamp(1 - r, 0, 1) ^ 1.5 + clamp(1 - r * 3.2, 0, 1) ^ 2
	end),
	glow = flat(function(r)
		return clamp(1 - r, 0, 1) ^ 2.2
	end),
}

---------------------------------------------------------------------------
-- The painter

local jobs: { [string]: { width: number, height: number, paint: Painter } } = {}
local function define(key: string, width: number, height: number, paint: Painter)
	jobs[key] = { width = width, height = height, paint = paint }
end
for id, paint in STARS do
	define(`star {id}`, 256, 128, paint)
end
for id, paint in FLATS do
	define(id, 256, 256, paint)
end

local function put(target: Dress, content: Content)
	if target:IsA("MeshPart") then
		target.TextureContent = content
	else
		target.ImageContent = content
	end
end

local function paintOne(key: string)
	local job = jobs[key]
	local width, height = job.width, job.height
	local data = buffer.create(width * height * 4)
	local started = os.clock()
	for y = 0, height - 1 do
		for x = 0, width - 1 do
			local r, g, b, a = job.paint((x + 0.5) / width, (y + 0.5) / height)
			local at = (y * width + x) * 4
			buffer.writeu8(data, at, clamp(r, 0, 1) * 255)
			buffer.writeu8(data, at + 1, clamp(g, 0, 1) * 255)
			buffer.writeu8(data, at + 2, clamp(b, 0, 1) * 255)
			buffer.writeu8(data, at + 3, clamp(a, 0, 1) * 255)
		end
		if os.clock() - started > BUDGET then
			task.wait()
			started = os.clock()
		end
	end
	local size = Vector2.new(width, height)
	local image = AssetService:CreateEditableImage({ Size = size })
	if not image then
		return -- no memory left: everything keeps its plain colour
	end
	image:WritePixelsBuffer(Vector2.zero, size, data)
	local content = Content.fromObject(image)
	ready[key] = content
	for _, target in waiting[key] or {} do
		put(target, content)
	end
end

local function work()
	if working then
		return
	end
	working = true
	task.spawn(function()
		while #order > 0 do
			local key = table.remove(order, 1) :: string
			local ok, problem = pcall(paintOne, key)
			if not ok then
				warn(`[Paint] {key}: {problem}`)
			end
			waiting[key] = nil
		end
		working = false
	end)
end

-- Makes sure that these pictures are painted, the first one first.
function Paint.order(keys: { string })
	for _, key in keys do
		if not ready[key] and not waiting[key] then
			waiting[key] = {}
			table.insert(order, key)
		end
	end
	work()
end

-- Puts a picture on something, now or as soon as it is finished.
function Paint.wear(target: Instance, key: string)
	if not (target:IsA("MeshPart") or target:IsA("ImageLabel")) then
		return
	end
	local content = ready[key]
	if content then
		put(target, content)
		return
	end
	Paint.order({ key })
	local list = waiting[key]
	if list then
		table.insert(list, target)
	end
end

function Paint.star(planetId: string): string
	return `star {if STARS[planetId] then planetId else "electro"}`
end

---------------------------------------------------------------------------
-- Things that wear them

local function newMesh(): EditableMesh?
	for _ = 1, 40 do
		local ok, mesh = pcall(function()
			return AssetService:CreateEditableMesh()
		end)
		if ok and mesh then
			return mesh
		end
		task.wait(0.5) -- bricks are being built, they need all the memory for a moment
	end
	return nil
end

local function finishMesh(mesh: EditableMesh): MeshPart
	-- A mesh that can still grow takes all the room that the bricks of the creatures need.
	local ok, compact =
		pcall(AssetService.CreateEditableMeshAsync, AssetService, Content.fromObject(mesh))
	mesh:Destroy()
	assert(ok and compact, "no memory for a shape")
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(compact))
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Color = WHITE
	return part
end

local function buildBall(): MeshPart?
	local mesh = newMesh()
	if not mesh then
		return nil
	end
	local around, down = 36, 22
	local corners: { number }, spots: { number } = {}, {}
	for j = 0, down do
		for i = 0, around do
			local x, y, z = onBall(i / around, j / down)
			table.insert(corners, mesh:AddVertex(V(x, y, z) / 2))
			table.insert(spots, mesh:AddUV(Vector2.new(i / around, j / down)))
		end
	end
	local function face(a: number, b: number, c: number)
		local id = mesh:AddTriangle(corners[a], corners[b], corners[c])
		mesh:SetFaceUVs(id, { spots[a], spots[b], spots[c] })
	end
	for j = 0, down - 1 do
		for i = 1, around do
			local a = j * (around + 1) + i
			local b = a + around + 1
			-- At the poles one of the two triangles has no area.
			if j > 0 then
				face(a, a + 1, b)
			end
			if j < down - 1 then
				face(a + 1, b + 1, b)
			end
		end
	end
	return finishMesh(mesh)
end

-- Once at the start of the game, while there is still plenty of memory.
function Paint.start()
	task.spawn(function()
		local ok, problem = pcall(function()
			ball = buildBall()
		end)
		if not ok then
			warn(`[Paint] shapes: {problem}`)
		end
		local keys = { "rays", "glow" }
		for id in STARS do
			table.insert(keys, `star {id}`)
		end
		Paint.order(keys)
	end)
end

-- A ball with a picture around it; a plain one if the engine could not build it.
function Paint.ball(parent: Instance, key: string, plain: Color3): BasePart
	local shape = ball
	if not shape then
		return Kit.part(parent, Vector3.one, plain, true)
	end
	local part = shape:Clone()
	part.Color = plain
	Paint.wear(part, key)
	part.Parent = parent
	return part
end

-- A flat picture of light in space, looking along Y.
export type Disc = {
	part: Part,
	-- `clear`: 0 can be seen fully, 1 not at all.
	step: (place: CFrame, size: number, clear: number) -> (),
	tint: (color: Color3) -> (),
}
function Paint.disc(
	parent: Instance,
	key: string,
	color: Color3,
	power: number?,
	oneSided: boolean?
): Disc
	local part = Kit.part(parent, V(1, 0.05, 1), color)
	part.Transparency = 1
	local labels: { ImageLabel } = {}
	local screens: { SurfaceGui } = {}
	for index, face in { Enum.NormalId.Top, Enum.NormalId.Bottom } do
		if oneSided and index == 2 then
			break
		end
		local screen = Instance.new("SurfaceGui")
		screen.Face = face
		screen.LightInfluence = 0
		screen.Brightness = power or 2
		screen.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
		screen.CanvasSize = Vector2.new(256, 256)
		screen.Enabled = false
		screen.Parent = part
		local label = Instance.new("ImageLabel")
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.ImageColor3 = color
		label.Parent = screen
		Paint.wear(label, key)
		labels[index], screens[index] = label, screen
	end
	local shown = false
	return {
		part = part,
		step = function(place, size, clear)
			local seen = clear < 0.995 and size > 0.1
			if seen ~= shown then
				shown = seen
				for _, screen in screens do
					screen.Enabled = seen
				end
			end
			if seen then
				part.Size = V(math.min(size, 2000), 0.05, math.min(size, 2000))
				part.CFrame = Kit.BASE * place
				for _, label in labels do
					label.ImageTransparency = clear
				end
			end
		end,
		tint = function(tint)
			for _, label in labels do
				label.ImageColor3 = tint
			end
		end,
	}
end

-- Turns a flat picture at `at` towards the eye.
function Paint.facing(at: Vector3, eye: Vector3, roll: number?): CFrame
	if (eye - at).Magnitude < 0.01 then
		return CFrame.new(at)
	end
	return CFrame.lookAt(at, eye)
		* CFrame.Angles(0, 0, roll or 0)
		* CFrame.Angles(-math.pi / 2, 0, 0)
end

return Paint
