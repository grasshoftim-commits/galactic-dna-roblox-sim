--!strict
-- The things of the planets that were made in Blender: bevelled blocks, spikes and crystals in the
-- style of the creatures. The shapes are text in Shared.WorldPlates, see tools/worlds; every one is
-- built once and then cloned.
--
-- A thing is one line: "numbers!colours!corners!faces".
--   numbers: lowest and highest corner in studs, triangles
--   colours: "hex quads triangles", * behind the hex: it shines
--   corners: five characters each, a place in a grid of 1800 steps along every side
--   faces: for every corner its shade and the corner, counted back from the newest; 0 is the next

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plates = Shared:WaitForChild("WorldPlates")
local Blocks = require(script.Parent.Blocks)
local Contract = require(Shared.Contract)

local BUDGET = 0.006 -- seconds of work per frame
local DARKEST, SHADE_STEP = 0.3, 0.025 -- as in tools/worlds/kit.py
local NEON_SHADE = 0.14 -- neon is drawn brighter than its colour

local BRIGHT: { [Enum.Material]: boolean } = {
	[Enum.Material.Neon] = true,
	[Enum.Material.Glass] = true,
	[Enum.Material.ForceField] = true,
}

local Models = {}

local texts: { [string]: string }? = nil
local built: { [string]: Blocks.Shape } = {}
local frameStart = 0

local function index(): { [string]: string }
	local known = texts
	if known then
		return known
	end
	local map: { [string]: string } = {}
	for _, module in Plates:GetChildren() do
		if module:IsA("ModuleScript") then
			for name, text in (require :: any)(module) :: { [string]: string } do
				map[name] = text
			end
		end
	end
	texts = map
	return map
end

function Models.has(name: string): boolean
	return index()[name] ~= nil
end

-- Triangles of everything that belongs to a planet.
function Models.triangles(planet: string): number
	local sum = 0
	for name, text in index() do
		if name:sub(1, #planet + 1) == `{planet}_` then
			sum += tonumber((text:match("^[^!]* ([%d.]+)!"))) or 0
		end
	end
	return sum
end

-- Triangles of one thing.
function Models.cost(name: string): number
	local text = index()[name]
	return if text then tonumber((text:match("^[^!]* ([%d.]+)!"))) or 0 else 0
end

local function pause()
	if os.clock() - frameStart > BUDGET then
		task.wait()
		frameStart = os.clock()
	end
end

local function digit(text: string, at: number): number
	local code = string.byte(text, at)
	return if code > 92 then code - 36 else code - 35
end

-- One part for all plain colours and one for every colour that shines.
local function build(text: string): Blocks.Shape
	local fields = text:split("!")
	local numbers: { number } = {}
	for i, word in fields[1]:split(" ") do
		numbers[i] = tonumber(word) or 0
	end
	local low = Vector3.new(numbers[1], numbers[2], numbers[3])
	local step = (Vector3.new(numbers[4], numbers[5], numbers[6]) - low) / 1799
	local corners: { Vector3 } = table.create(#fields[3] // 5)
	for at = 1, #fields[3], 5 do
		local value = 0
		for i = at, at + 4 do
			value = value * 90 + digit(fields[3], i)
		end
		local place = Vector3.new(value // 3240000, value // 1800 % 1800, value % 1800)
		table.insert(corners, low + place * step)
		if at % 500 == 1 then
			pause()
		end
	end

	local faces, spot, newest = fields[4], 1, 0
	local function read(): (number, number)
		local shade, back = digit(faces, spot), digit(faces, spot + 1)
		spot += 2
		if back == 90 then
			back = digit(faces, spot) * 90 + digit(faces, spot + 1)
			spot += 2
		end
		if back == 0 then
			newest += 1
			return newest, shade
		end
		return newest - back + 1, shade
	end

	local plain: Blocks.Pen = { quads = {} }
	local glowing: { { color: Color3, pen: Blocks.Pen } } = {}
	for _, entry in fields[2]:split(",") do
		local words = entry:split(" ")
		local hex = words[1]:gsub("%*", "")
		local color, glows = Color3.fromHex(hex), hex ~= words[1]
		local pen = plain
		if glows then
			pen = { quads = {} }
			table.insert(glowing, { color = color:Lerp(Color3.new(), NEON_SHADE), pen = pen })
		end
		local quads = tonumber(words[2]) or 0
		for i = 1, quads + (tonumber(words[3]) or 0) do
			local at: { Vector3 }, colors: { Color3 } = {}, {}
			for k = 1, if i <= quads then 4 else 3 do
				local corner, shade = read()
				at[k] = corners[corner]
				local value = DARKEST + shade * SHADE_STEP
				colors[k] = Color3.new(
					math.min(color.R * value, 1),
					math.min(color.G * value, 1),
					math.min(color.B * value, 1)
				)
			end
			local normal = (at[2] - at[1]):Cross(at[3] - at[1])
			if normal.Magnitude < 1e-7 then
				normal = (at[3] - at[1]):Cross(at[#at] - at[1])
			end
			if normal.Magnitude >= 1e-7 then
				table.insert(pen.quads, {
					at = at,
					normal = normal.Unit,
					color = colors[1],
					colors = if glows then nil else colors,
				})
			end
			if i % 100 == 0 then
				pause()
			end
		end
	end

	local parts: { Blocks.Shape } = {}
	if #plain.quads > 0 then
		table.insert(parts, Blocks.mesh(plain, pause))
	end
	for _, glow in glowing do
		local shape = Blocks.mesh(glow.pen, pause)
		shape.part.Material = Enum.Material.Neon
		shape.part.Color = glow.color
		table.insert(parts, shape)
	end
	local first = table.remove(parts, 1) :: Blocks.Shape
	first.more = parts
	return first
end

-- Yields at the first call; nil if there is no such thing. Errors when there is no memory for it.
function Models.get(name: string): Blocks.Shape?
	local known = built[name]
	if known then
		return known
	end
	local text = index()[name]
	if not text then
		return nil
	end
	frameStart = os.clock()
	local shape = build(text)
	built[name] = shape
	return shape
end

-- The thing with this name, or else what `draw` draws.
function Models.shape(name: string, draw: (Blocks.Pen) -> ()): Blocks.Shape
	return Models.get(name) or Blocks.shape(draw)
end

-- Gives back one thing. Nothing may show a clone of it any more.
function Models.drop(name: string)
	local shape = built[name]
	if shape then
		built[name] = nil
		Blocks.discard(shape)
	end
end

-- Together with Blocks.release.
function Models.forget()
	table.clear(built)
end

-- With KeepLight everything that shines, glass and signs stay visible.
local function hide(thing: Instance, keepLight: boolean)
	if thing:GetAttribute("Keep") then
		return
	end
	if
		keepLight
		and thing:IsA("BasePart")
		and (BRIGHT[thing.Material] or thing:FindFirstChildWhichIsA("SurfaceGui"))
	then
		return
	end
	if thing:IsA("BasePart") or thing:IsA("Decal") then
		thing.LocalTransparencyModifier = 1
	end
end

-- Things that turn around the Z axis of a hub: the wrapper has the attributes Hub (CFrame) and Turn
-- (radians per second); with Upright it only rides along, like the gondola of a ferris wheel.
type Turning = { parts: { BasePart }, rests: { CFrame }, hub: CFrame, speed: number, pin: Vector3? }
local turning: { [Instance]: Turning } = {}
local worn: { [Instance]: BasePart } = {} -- all that is dressed right now

local function addTurning(wrapper: Instance, part: BasePart, frame: CFrame)
	local hub, speed = wrapper:GetAttribute("Hub"), wrapper:GetAttribute("Turn")
	if typeof(hub) ~= "CFrame" or typeof(speed) ~= "number" then
		return
	end
	local parts, rests = { part }, { part.CFrame }
	for _, thing in part:GetDescendants() do
		if thing:IsA("BasePart") then
			table.insert(parts, thing)
			table.insert(rests, thing.CFrame)
		end
	end
	local pin = if wrapper:GetAttribute("Upright") then frame.Position else nil
	turning[wrapper] = { parts = parts, rests = rests, hub = hub, speed = speed, pin = pin }
end

-- What covers the simple parts of this wrapper, if anything does.
function Models.worn(wrapper: Instance): BasePart?
	return worn[wrapper]
end

-- Call it every frame.
function Models.turn(time: number)
	for _, thing in turning do
		local hub = thing.hub
		local turned = hub * CFrame.Angles(0, 0, time * thing.speed % (math.pi * 2)) * hub:Inverse()
		local pin = thing.pin
		local move = if pin then CFrame.new(turned * pin - pin) else turned
		for i, part in thing.parts do
			part.CFrame = move * thing.rests[i]
		end
	end
end

-- Puts the finished things over the simple parts that the server has built; those stay as the
-- shape that players bump into. Yields. See Contract.TAG_LOOK. `id`: names begin with it.
function Models.dress(landscape: Instance, folder: Instance, id: string, alive: () -> boolean)
	local function isOurs(wrapper: Instance): boolean
		local name = wrapper:GetAttribute("Look")
		return typeof(name) == "string"
			and name:sub(1, #id + 1) == `{id}_`
			and wrapper:IsDescendantOf(landscape)
	end
	local dressed: { [Instance]: BasePart } = {} -- far away things come and go
	local function dress(wrapper: Instance)
		local name = wrapper:GetAttribute("Look")
		local frame, scale = wrapper:GetAttribute("Frame"), wrapper:GetAttribute("Scale")
		if
			typeof(name) ~= "string"
			or typeof(frame) ~= "CFrame"
			or not isOurs(wrapper)
			or dressed[wrapper]
		then
			return
		end
		local ok, shape = pcall(Models.get, name)
		if not ok or not shape or not alive() or dressed[wrapper] then
			return
		end
		local size = if typeof(scale) == "Vector3" then scale else Vector3.one
		local part = Blocks.place(shape, folder, frame, size)
		part.Name = name
		dressed[wrapper] = part
		worn[wrapper] = part
		part.CastShadow = part.Size.Magnitude > 5
		addTurning(wrapper, part, frame)
		local keepLight = wrapper:GetAttribute("KeepLight") == true
		for _, thing in wrapper:GetDescendants() do
			hide(thing, keepLight)
		end
		wrapper.DescendantAdded:Connect(function(thing)
			if alive() and dressed[wrapper] then
				hide(thing, keepLight)
			end
		end)
	end
	local added = CollectionService:GetInstanceAddedSignal(Contract.TAG_LOOK):Connect(dress)
	local removed = CollectionService:GetInstanceRemovedSignal(Contract.TAG_LOOK)
		:Connect(function(wrapper)
			local part = dressed[wrapper]
			if part then
				dressed[wrapper] = nil
				worn[wrapper] = nil
				turning[wrapper] = nil
				part:Destroy()
			end
		end)
	folder.Destroying:Once(function()
		added:Disconnect()
		removed:Disconnect()
		for wrapper in dressed do
			worn[wrapper] = nil
		end
		table.clear(dressed)
		table.clear(turning)
		-- The simple parts are back.
		for _, wrapper in CollectionService:GetTagged(Contract.TAG_LOOK) do
			if isOurs(wrapper) then
				for _, thing in wrapper:GetDescendants() do
					if thing:IsA("BasePart") or thing:IsA("Decal") then
						thing.LocalTransparencyModifier = 0
					end
				end
			end
		end
	end)
	for i, wrapper in CollectionService:GetTagged(Contract.TAG_LOOK) do
		if not alive() then
			return
		end
		dress(wrapper)
		if i % 20 == 0 then
			task.wait()
		end
	end
end

return table.freeze(Models)
