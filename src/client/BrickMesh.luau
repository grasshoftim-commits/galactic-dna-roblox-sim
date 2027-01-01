--!strict
-- Builds creature pieces out of bevelled blocks, spikes and plates, like the parts of a model kit.
-- The shapes are in Shared.Plates, the workshop made them.
-- Every piece is built once and then cloned.
-- Needs the setting "Allow Mesh / Image APIs" of the experience; without it there are only blocks.
-- The engine has little memory for built meshes. So whoever uses them says with BrickMesh.want which
-- pieces matter now; the others make room when it gets tight.
-- A piece is called "mesh@", see BrickMesh.named; an axis behind it means that there are bones
-- along this axis, so that the piece can bend.
--
-- A piece in Shared.Plates is one line of text: "numbers!colours!corners!triangles!bones".
--   numbers: size of the piece, lowest and highest corner, triangles in the end, skin unless Hides has one,
--     where the piece begins and ends within the creature (0 at the feet, 1 at the top), the
--     width of the picture of the skin, and the rig: how many bones, which style (see Rig), points
--   colours: "hex height plates extras rim", * behind the hex: it shines. The plates of a colour stand
--     out by the height and get a rim all around, in their own colour or in that with the number `rim`;
--     the extras are finished already. Eyes, teeth and the like do without the picture of the skin.
--   corners: five characters each, a place in a grid of 1800 steps along every side
--   triangles: three corners each, counted back from the newest corner; 0 is the next new one
--   bones: "12a5b": the first 12 corners hang on bone 1, the next 5 on bone 2. Every block is stiff.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plates = Shared:WaitForChild("Plates")
local BrickPaint = require(script.Parent.BrickPaint)
local Hides = require(script.Parent.Hides)

-- One mesh of a piece; size and offset are shares of the size of the smooth mesh.
export type Block = {
	part: MeshPart,
	size: Vector3,
	offset: Vector3,
	color: Color3?, -- of a shining part
}

local MAX_TRIANGLES = 19000 -- of one mesh, the engine allows 20000
local DARK, BRIGHT = 0.66, 1.06 -- shade at the feet and at the top of a creature
local SHADES = 24 -- steps between black and white
local BLACK = Color3.new()
local FLAT = 0.94 -- cosine; neighbours that differ less belong to the same plate
local MOST_FAILURES = 6
local BUDGET = 0.007 -- seconds of work per frame

local AXES: { [string]: Vector3 } = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis }

local BrickMesh = {}

-- How a piece bends. Styles: "-" evenly spaced bones along the axis. Long bodies with one bone for every
-- block: "s" winds over the ground, "w" is a worm with humps, "f" swims, "d" flies like a ribbon.
-- "t" is a tentacle with a joint at every point, "i" a leg with a knee (first point) and a foot (second).
export type Rig = { bones: number, style: string, points: { Vector3 } } -- points as shares of the size

-- Where a bone is, as shares of the size of the piece.
function BrickMesh.boneSpot(rig: Rig, axis: Vector3, index: number): Vector3
	if rig.style == "t" then
		return rig.points[index]
	elseif rig.style == "i" then
		return if index == 1 then Vector3.zero else rig.points[1]
	end
	return axis * ((index - 0.5) / rig.bones - 0.5)
end

-- The bone before a place, and how far it is on the way to the next one.
function BrickMesh.boneAt(share: number, bones: number): (number, number)
	local along = math.clamp(share * bones - 0.5, 0, bones - 1)
	local index = math.min(math.floor(along), bones - 2)
	return index + 1, along - index
end

-- Triangles that fit; shrinks when a device has less room. In Studio 138000 fit, and the unfinished
-- mesh takes the room of 20000.
local MOST = 108000
local RECOVERY = 1.25 -- with every new planet or show, as the room may have been short only for a moment
local limit = MOST
local reserved = 0 -- triangles of it that the planet needs, see BrickMesh.reserve
local settledAt = 0 -- until then the planet builds its things, so a failure says nothing
local SETTLE = 12 -- seconds
local PICTURES = 0.65 -- share of it that pictures in the menus may use

type Entry = { blocks: { Block }, meshes: { EditableMesh }, triangles: number }

local cache: { [string]: Entry } = {}
local used = 0 -- triangles in the cache
local made: { EditableMesh } = {} -- by the current build, to clean up after a failure
local wanted: { [string]: boolean } = {}
local pinned: { [string]: boolean } = {}
local pictured: { [string]: number } = {} -- how many pictures in the menus show a piece
local queue: { string } = {}
local queued: { [string]: boolean } = {}
local working = false
local frameStart = 0
local failures = 0 -- in a row, with nothing in the cache
local broken = false -- the experience or the device does not allow it at all

type Piece = {
	mesh: string,
	axis: Vector3?, -- of the bones
	pale: boolean, -- nearly white, for a colour on top
}

local pieces: { [string]: Piece } = {}

type Measures = {
	size: Vector3,
	low: Vector3,
	high: Vector3,
	triangles: number,
	skin: string,
	from: number, -- height within the creature
	to: number,
	tile: number, -- width of the picture
	rig: Rig,
}

local texts: { [string]: string }? = nil
local measured: { [string]: Measures } = {}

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

local function measures(mesh: string): Measures
	local known = measured[mesh]
	if known then
		return known
	end
	local text = index()[mesh]
	assert(text, `no plates for {mesh}`)
	local words = ((text:match("^[^!]+") or "") :: string):split(" ")
	local numbers: { number } = {}
	for place, word in words do
		numbers[place] = tonumber(word) or 0
	end
	local size = Vector3.new(numbers[1], numbers[2], numbers[3])
	local points: { Vector3 } = {}
	for at = 17, #numbers - 2, 3 do
		table.insert(points, Vector3.new(numbers[at], numbers[at + 1], numbers[at + 2]) / size)
	end
	local result = {
		size = size,
		low = Vector3.new(numbers[4], numbers[5], numbers[6]),
		high = Vector3.new(numbers[7], numbers[8], numbers[9]),
		triangles = numbers[10],
		skin = Hides.of(mesh) or words[11],
		from = numbers[12],
		to = numbers[13],
		tile = numbers[14],
		rig = { bones = numbers[15] or 5, style = words[16] or "-", points = points },
	}
	measured[mesh] = result
	return result
end

local function parse(name: string): Piece
	local known = pieces[name]
	if known then
		return known
	end
	local mesh, axis, pale = name:match("^(.-)@([xyz]?)(%+?)$")
	assert(mesh and axis, `{name} is no piece`)
	local piece = {
		mesh = mesh,
		axis = AXES[axis],
		pale = pale == "+",
	}
	pieces[name] = piece
	return piece
end

-- Name of a piece. `axis`: x, y or z, when it shall bend. `pale`: for a mutation that colours the
-- whole body; on dark skin its colour would be black.
function BrickMesh.named(mesh: string, axis: string?, pale: boolean?): string
	return `{mesh}@{axis or ""}{if pale then "+" else ""}`
end

local function isNeeded(name: string): boolean
	return wanted[name] or pinned[name] or pictured[name] ~= nil
end

local function pause()
	if os.clock() - frameStart > BUDGET then
		task.wait()
		frameStart = os.clock()
	end
end

-- A little darker than the palette, so that bright pieces keep their colour under the lamps of the lab.
local function gamma(color: Color3): Color3
	return Color3.new(color.R ^ 1.1 * 0.8, color.G ^ 1.1 * 0.8, color.B ^ 1.1 * 0.8)
end

-- Faces of one future mesh. They are collected first and written in one go, because every
-- unfinished mesh takes the room of a full one.
type Face = {
	at: { Vector3 },
	uv: { Vector2 },
	normal: Vector3,
	color: number,
	shades: { number },
	bone: number,
}
type Sink = {
	faces: { Face },
	triangles: number,
	glowing: boolean,
	hue: number, -- colour of the first brick
	low: Vector3,
	high: Vector3,
}

local function newSink(glowing: boolean, hue: number): Sink
	return {
		faces = {},
		triangles = 0,
		glowing = glowing,
		hue = hue,
		low = Vector3.one * math.huge,
		high = Vector3.one * -math.huge,
	}
end

-- Corners in the order that points outside.
local function face(
	sink: Sink,
	at: { Vector3 },
	uv: { Vector2 },
	normal: Vector3,
	color: number,
	shades: { number },
	bone: number
)
	for _, corner in at do
		sink.low, sink.high = sink.low:Min(corner), sink.high:Max(corner)
	end
	table.insert(
		sink.faces,
		{ at = at, uv = uv, normal = normal, color = color, shades = shades, bone = bone }
	)
	sink.triangles += #at - 2
end

-- Writes the faces into a mesh around the origin: a part does not move its mesh to the middle.
local function write(
	sink: Sink,
	palette: { Color3 },
	middle: Vector3,
	size: Vector3,
	rig: Rig,
	axis: Vector3? -- without it there are no bones
): EditableMesh
	local mesh = AssetService:CreateEditableMesh()
	assert(mesh, "no memory for another mesh")
	table.insert(made, mesh)
	local colors: { [string]: number } = {}
	local function colorOf(color: number, shade: number): number
		local key = `{color} {shade}`
		if not colors[key] then
			-- Neon does not show vertex colours, there the part has the colour.
			local own = if sink.glowing then Color3.new(1, 1, 1) else palette[color]
			colors[key] = mesh:AddColor(gamma(Color3.new():Lerp(own, shade)), 1)
		end
		return colors[key]
	end
	local spots: { [Vector2]: number } = {}
	local normals: { [Vector3]: number } = {}
	local corners: { { [Vector3]: number } } = {} -- of every bone, shared by all faces that meet there
	local bones: { number } = {}
	for i = 1, rig.bones do
		corners[i] = {}
		if axis then
			bones[i] = mesh:AddBone({
				Name = `Bone{i}`,
				CFrame = CFrame.new(BrickMesh.boneSpot(rig, axis, i) * size - middle),
				Virtual = false,
			})
		end
	end
	for number, entry in sink.faces do
		if number % 60 == 0 then
			pause()
		end
		local normal = normals[entry.normal]
		if not normal then
			normal = mesh:AddNormal(entry.normal)
			normals[entry.normal] = normal
		end
		local ids: { number }, uvs: { number } = {}, {}
		local known = corners[entry.bone]
		for i, at in entry.at do
			local id = known[at]
			if not id then
				id = mesh:AddVertex(at - middle)
				known[at] = id
				if axis then
					mesh:SetVertexBones(id, { bones[entry.bone] })
					mesh:SetVertexBoneWeights(id, { 1 })
				end
			end
			ids[i] = id
			local uv = entry.uv[i]
			local spot = spots[uv]
			if not spot then
				spot = mesh:AddUV(uv)
				spots[uv] = spot
			end
			uvs[i] = spot
		end
		local shades: { number } = {}
		for i, shade in entry.shades do
			shades[i] = colorOf(entry.color, shade)
		end
		for i = 2, #ids - 1 do
			local triangle = mesh:AddTriangle(ids[1], ids[i], ids[i + 1])
			mesh:SetFaceColors(triangle, { shades[1], shades[i], shades[i + 1] })
			mesh:SetFaceNormals(triangle, { normal, normal, normal })
			mesh:SetFaceUVs(triangle, { uvs[1], uvs[i], uvs[i + 1] })
		end
	end
	return mesh
end

-- What Shared.Plates says about a character.
local function digit(text: string, at: number): number
	local code = string.byte(text, at)
	return if code > 92 then code - 36 else code - 35
end

type Corner = Vector3
type Triangle = {
	a: Corner,
	b: Corner,
	c: Corner,
	color: number,
	normal: Vector3,
	plate: number,
	bare: boolean, -- without the picture of the skin
	bone: number,
}

-- The corner itself, moved out to the height of its colour.
local function raise(at: Vector3, out: Vector3, height: number): Vector3
	return if height == 0 or out.Magnitude < 1e-6 then at else at + out.Unit * height
end

local function edgeKey(a: number, b: number): number
	return math.min(a, b) * 65536 + math.max(a, b)
end

type Colour = {
	color: Color3,
	glows: boolean,
	height: number,
	plates: number,
	extras: number,
	rim: number,
	plain: boolean, -- without the picture of the skin
}

-- Edges would vanish on dark skin, so it gets a little lighter; real black, like pupils, stays.
local function visible(color: Color3): Color3
	local bright = math.max(color.R, color.G, color.B)
	if bright < 0.1 or bright > 0.28 then
		return color
	end
	local more = (0.28 - bright) * 0.7
	return Color3.new(color.R + more, color.G + more, color.B + more)
end

-- Only the shades are left, real black stays.
local function faded(color: Color3): Color3
	if math.max(color.R, color.G, color.B) < 0.13 then
		return color
	end
	local light = color.R * 0.3 + color.G * 0.59 + color.B * 0.11
	local value = 0.5 + 0.5 * light ^ 0.7
	return Color3.new(value, value, value):Lerp(color, 0.12)
end

-- Reads the text and gives every colour its height.
local function read(mesh: string): ({ Triangle }, { Colour })
	local own = measures(mesh)
	local fields = index()[mesh]:split("!")
	local colours: { Colour } = {}
	for _, entry in fields[2]:split(",") do
		local words = entry:split(" ")
		local hex = words[1]:gsub("%*", "")
		local color, glows = Color3.fromHex(hex), hex ~= words[1]
		table.insert(colours, {
			color = if glows then color:Lerp(BLACK, 0.14) else visible(color),
			glows = glows,
			height = tonumber(words[2]) or 0,
			plates = tonumber(words[3]) or 0,
			extras = tonumber(words[4]) or 0,
			rim = tonumber(words[5]) or 0,
			plain = glows or Hides.isPlain(hex),
		})
	end
	local corners: { Vector3 } = table.create(#fields[3] // 5)
	local step = (own.high - own.low) / 1799
	for at = 1, #fields[3], 5 do
		local value = 0
		for i = at, at + 4 do
			value = value * 90 + digit(fields[3], i)
		end
		local place = Vector3.new(value // 3240000, value // 1800 % 1800, value % 1800)
		table.insert(corners, own.low + place * step)
	end
	pause()

	local boneOf: { number } = table.create(#corners, 1)
	local filled = 0
	for count, letter in (fields[5] or ""):gmatch("(%d+)(%a)") do
		for _ = 1, tonumber(count) or 0 do
			filled += 1
			boneOf[filled] = letter:byte() - 96
		end
	end

	local text, spot, newest = fields[4], 1, 0
	local function nextCorner(): number
		local back = digit(text, spot)
		spot += 1
		if back == 90 then
			back = digit(text, spot) * 90 + digit(text, spot + 1)
			spot += 2
		end
		if back == 0 then
			newest += 1
			return newest
		end
		return newest + 1 - back
	end

	local triangles: { Triangle } = {}
	local function add(
		a: Vector3,
		b: Vector3,
		c: Vector3,
		color: number,
		bare: boolean,
		bone: number
	)
		local normal = (b - a):Cross(c - a)
		if normal.Magnitude > 1e-9 then
			table.insert(triangles, {
				a = a,
				b = b,
				c = c,
				color = color,
				normal = normal,
				plate = 0,
				bare = bare,
				bone = bone,
			})
		end
	end
	-- The plates first need all their neighbours.
	local flat: { { number } } = {} -- three corners and the colour
	for number, colour in colours do
		for i = 1, colour.plates + colour.extras do
			local a, b, c = nextCorner(), nextCorner(), nextCorner()
			if i <= colour.plates then
				table.insert(flat, { a, b, c, number })
			else
				add(corners[a], corners[b], corners[c], number, colour.plain, boneOf[a])
			end
		end
	end
	pause()
	local outward = table.create(#corners, Vector3.zero)
	local edges: { [number]: { { number } } } = {}
	for _, entry in flat do
		local a, b, c = corners[entry[1]], corners[entry[2]], corners[entry[3]]
		local normal = (b - a):Cross(c - a)
		if normal.Magnitude > 1e-9 then
			normal = normal.Unit
			outward[entry[1]] += normal * (b - a):Angle(c - a)
			outward[entry[2]] += normal * (c - b):Angle(a - b)
			outward[entry[3]] += normal * (a - c):Angle(b - c)
		end
		for i = 1, 3 do
			local key = edgeKey(entry[i], entry[i % 3 + 1])
			local list = edges[key]
			if list then
				table.insert(list, entry)
			else
				edges[key] = { entry }
			end
		end
	end
	pause()
	for number, entry in flat do
		if number % 100 == 0 then
			pause()
		end
		local height = colours[entry[4]].height
		local up = {}
		for i = 1, 3 do
			up[i] = raise(corners[entry[i]], outward[entry[i]], height)
		end
		local bone = boneOf[entry[1]]
		add(up[1], up[2], up[3], entry[4], false, bone)
		-- The rim, down to a lower neighbour.
		for i = 1, 3 do
			local j = i % 3 + 1
			local pair = edges[edgeKey(entry[i], entry[j])]
			local other = if pair[1] == entry then pair[2] else pair[1]
			local low = if other and #pair == 2 then colours[other[4]].height else height
			if low < height then
				local a = raise(corners[entry[i]], outward[entry[i]], low)
				local b = raise(corners[entry[j]], outward[entry[j]], low)
				local rim = colours[entry[4]].rim
				local color = if rim > 0 then rim else entry[4]
				add(up[j], up[i], a, color, rim > 0, bone)
				add(up[j], a, b, color, rim > 0, bone)
			end
		end
	end
	return triangles, colours
end

-- Puts neighbours that look nearly the same way on one plate, so that the picture runs on across them.
local function findPlates(triangles: { Triangle }): { Vector3 }
	local around: { [Vector3]: { Triangle } } = {}
	for _, triangle in triangles do
		for _, corner in { triangle.a, triangle.b, triangle.c } do
			local list = around[corner]
			if list then
				table.insert(list, triangle)
			else
				around[corner] = { triangle }
			end
		end
	end
	pause()
	local order = table.clone(triangles)
	table.sort(order, function(a, b)
		return a.normal.Magnitude > b.normal.Magnitude
	end)
	local normals: { Vector3 } = {}
	for number, first in order do
		if number % 60 == 0 then
			pause()
		end
		if first.plate > 0 then
			continue
		end
		local plate = #normals + 1
		local sum, own = first.normal, first.normal.Unit
		first.plate = plate
		local open = { first }
		while #open > 0 do
			local triangle = table.remove(open) :: Triangle
			for _, corner in { triangle.a, triangle.b, triangle.c } do
				for _, other in around[corner] do
					if
						other.plate == 0
						and other.color == triangle.color
						and other.bare == triangle.bare
						and other.bone == triangle.bone
					then
						local way = other.normal.Unit
						if way:Dot(own) > FLAT and way:Dot(sum.Unit) > FLAT then
							other.plate = plate
							sum += other.normal
							table.insert(open, other)
						end
					end
				end
			end
		end
		normals[plate] = sum.Unit
	end
	return normals
end

local function build(piece: Piece): Entry
	local own = measures(piece.mesh)
	local triangles, colours = read(piece.mesh)
	pause()
	BrickPaint.prepare(own.skin)
	frameStart = os.clock()
	local normals = findPlates(triangles)
	pause()
	local size = own.size
	local tile = own.tile
	local spot = BrickPaint.bare(own.skin)
	local bare = { spot, spot, spot }
	local palette: { Color3 } = {}
	for i, colour in colours do
		palette[i] = if piece.pale and not colour.glows then faded(colour.color) else colour.color
	end

	local entry: Entry = { blocks = {}, meshes = {}, triangles = own.triangles }
	-- The finished copy cannot grow any more and needs much less memory.
	local function finish(sink: Sink)
		local middle = (sink.high + sink.low) / 2
		local mesh = write(sink, palette, middle, size, own.rig, piece.axis)
		local ok, compact =
			pcall(AssetService.CreateEditableMeshAsync, AssetService, Content.fromObject(mesh))
		mesh:Destroy()
		assert(ok and compact, "no memory for another mesh")
		table.insert(entry.meshes, compact)
		table.insert(made, compact)
		local part = AssetService:CreateMeshPartAsync(Content.fromObject(compact), {
			CollisionFidelity = Enum.CollisionFidelity.Box,
		})
		if not sink.glowing then
			part.TextureContent = BrickPaint.get(own.skin, Color3.new(1, 1, 1))
		end
		frameStart = os.clock()
		table.insert(entry.blocks, {
			part = part,
			size = (sink.high - sink.low) / size,
			offset = middle / size,
			color = if sink.glowing then palette[sink.hue] else nil,
		})
	end

	-- All plain plates share a mesh, every shining colour has its own.
	local open: { [number]: Sink } = {}
	for number, triangle in triangles do
		if number % 200 == 0 then
			pause()
		end
		local color = triangle.color
		local glowing = colours[color].glows
		local key = if glowing then color else 0
		local sink = open[key]
		if not sink or sink.triangles > MAX_TRIANGLES then
			if sink then
				finish(sink)
			end
			sink = newSink(glowing, color)
			open[key] = sink
		end
		local normal = normals[triangle.plate]
		local right = if math.abs(normal.Y) > 0.93
			then Vector3.xAxis
			else Vector3.new(normal.Z, 0, -normal.X).Unit
		local up = normal:Cross(right)
		local function paint(at: Vector3): Vector2
			return Vector2.new(at:Dot(right), -at:Dot(up)) / tile
		end
		local at = { triangle.a, triangle.b, triangle.c }
		local uv = if triangle.bare then bare else { paint(at[1]), paint(at[2]), paint(at[3]) }
		-- Dark at the feet and below, bright at the top.
		local under = if normal.Y < -0.5 then 0.8 else 1
		local shades: { number } = {}
		for i, corner in at do
			local height = own.from + (own.to - own.from) * (corner.Y / size.Y + 0.5)
			local shade = (DARK + (BRIGHT - DARK) * math.clamp(height, 0, 1)) * under
			shades[i] = if glowing then 1 else math.min(math.round(shade * SHADES) / SHADES, 1)
		end
		face(sink, at, uv, normal, color, shades, triangle.bone)
	end
	for _, sink in open do
		finish(sink)
	end
	return entry
end

local function drop(name: string)
	local entry = cache[name]
	cache[name] = nil
	used -= entry.triangles
	for _, block in entry.blocks do
		block.part:Destroy()
	end
	for _, mesh in entry.meshes do
		mesh:Destroy()
	end
end

-- Throws away pieces that nobody wants until there is room for so many triangles.
local function makeRoom(triangles: number): boolean
	for name in cache do
		if used + triangles <= BrickMesh.limit() then
			break
		end
		if not isNeeded(name) then
			drop(name)
		end
	end
	return used + triangles <= BrickMesh.limit()
end

-- After a failure: is there anything left that only takes up room?
local function dropUnwanted(): boolean
	local any = false
	for name in cache do
		if not isNeeded(name) then
			drop(name)
			any = true
		end
	end
	return any
end

local function work()
	working = true
	frameStart = os.clock()
	while #queue > 0 do
		local name = table.remove(queue, 1) :: string
		local piece = parse(name)
		if isNeeded(name) and not broken and makeRoom(BrickMesh.triangles(name)) then
			local before = used
			table.clear(made)
			local ok, result = pcall(build, piece)
			if not ok then
				for _, unfinished in made do
					unfinished:Destroy()
				end
			end
			if ok then
				cache[name] = result
				used += result.triangles
				failures = 0
			elseif not dropUnwanted() then
				if os.clock() < settledAt then
					task.wait(0.5)
				elseif before > 0 then
					limit = math.min(limit, before) * 0.9 -- this device has less room
				else
					-- The scenery of a planet may take the room for a moment, so it tries again.
					failures += 1
					if failures >= MOST_FAILURES then
						broken = true
						warn(`Creatures stay smooth, bricks are not possible here: {result}`)
					end
					task.wait(0.5)
				end
			end
		end
		queued[name] = nil
		pause()
	end
	working = false
end

-- Triangles of a piece, none if there will never be one.
function BrickMesh.triangles(name: string): number
	if BrickMesh.isMissing(name) then
		return 0
	end
	return measures(parse(name).mesh).triangles
end

-- The axis of the bones of a piece.
function BrickMesh.axisOf(name: string): Vector3?
	return parse(name).axis
end

-- How the piece with this mesh bends, nil if there is none.
function BrickMesh.rig(mesh: string): Rig?
	return if index()[mesh] then measures(mesh).rig else nil
end

-- The picture on a piece, see BrickPaint.
function BrickMesh.skinOf(name: string): string
	return measures(parse(name).mesh).skin
end

function BrickMesh.limit(): number
	return limit - reserved
end

-- Keeps room free for the things of a planet; makes it at once, as far as nobody needs the pieces.
function BrickMesh.reserve(triangles: number)
	limit = math.min(limit * RECOVERY, MOST)
	reserved = math.min(triangles, limit // 2)
	settledAt = os.clock() + SETTLE
	makeRoom(0)
end

-- Have the creatures given back the reserved room?
function BrickMesh.hasRoom(): boolean
	return makeRoom(0)
end

-- Names of all pieces that are needed now. Only the others may be thrown away, so nothing may
-- show a clone of them any more.
function BrickMesh.want(names: { [string]: boolean })
	wanted = names
end

-- Pieces that a show in the foreground needs on top of the wanted ones; nil when it is over.
function BrickMesh.pin(names: { [string]: boolean }?)
	pinned = names or {}
end

local function picturedTriangles(): number
	local sum = 0
	for name in pictured do
		sum += BrickMesh.triangles(name)
	end
	return sum
end

-- Room that the pinned pieces and those in the menus take up.
function BrickMesh.pinnedTriangles(): number
	local sum = picturedTriangles()
	for name in pinned do
		if not pictured[name] then
			sum += BrickMesh.triangles(name)
		end
	end
	return sum
end

-- Keeps pieces for a picture in a menu until they are released. Returns false when the pictures
-- take up enough room already; the world needs some, too.
function BrickMesh.keep(names: { string }): boolean
	local cost = picturedTriangles()
	for _, name in names do
		if not pictured[name] then
			cost += BrickMesh.triangles(name)
		end
	end
	if cost > BrickMesh.limit() * PICTURES then
		return false
	end
	for _, name in names do
		pictured[name] = (pictured[name] or 0) + 1
	end
	return true
end

-- Nothing may show a clone of these pieces any more.
function BrickMesh.release(names: { string })
	for _, name in names do
		local count = (pictured[name] or 1) - 1
		pictured[name] = if count > 0 then count else nil
	end
end

-- The bricks of a wanted piece, or nil until they are ready; asking for them starts the work.
function BrickMesh.get(name: string): { Block }?
	local entry = cache[name]
	if entry then
		return entry.blocks
	end
	if not queued[name] and not BrickMesh.isMissing(name) then
		queued[name] = true
		table.insert(queue, name)
		if not working then
			task.spawn(work)
		end
	end
	return nil
end

-- Will there never be bricks for this mesh?
function BrickMesh.isMissing(name: string): boolean
	return broken or index()[parse(name).mesh] == nil
end

return BrickMesh
