--!strict
-- Builds creature pieces out of many small bricks with studs, like a set of building bricks.
-- The grids are in Shared.Bricks, see BrickGrid there. Every piece is built once and then cloned.
-- Needs the setting "Allow Mesh / Image APIs" of the experience; without it the smooth meshes stay.
-- The engine has little memory for built meshes, enough for a handful of creatures. So whoever uses
-- them says with BrickMesh.want which pieces matter now; the others make room when it gets tight.
-- A name with FAR in front means the same piece out of few large bricks, for creatures far away.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickGrid = require(Shared.BrickGrid)

-- One mesh of a piece; size and offset are shares of the size of the smooth mesh.
export type Block = {
	part: MeshPart,
	size: Vector3,
	offset: Vector3,
	color: Color3?, -- of a shining part
}

local MAX_TRIANGLES = 19000 -- of one mesh, the engine allows 20000
local SHADES = { 1, 0.86, 0.94 } -- neighbouring bricks differ a little, that shows the joints
local STUD_SIDES, STUD_RADIUS, STUD_HEIGHT = 5, 0.32, 0.22
local BUDGET = 0.007 -- seconds of work per frame

local FAR = "~"
local GUESS_FAR = 3

local BrickMesh = {}

-- Triangles that fit; shrinks when a device has less room. In Studio 138000 fit, and the unfinished
-- mesh takes the room of 20000.
local limit = 108000
local GUESS = 5 -- triangles for every cell on the sides of the box around a piece

type Entry = { blocks: { Block }, meshes: { EditableMesh }, triangles: number }

local cache: { [string]: Entry } = {}
local used = 0 -- triangles in the cache
local made: { EditableMesh } = {} -- by the current build, to clean up after a failure
local wanted: { [string]: boolean } = {}
local pinned: { [string]: boolean } = {}
local guesses: { [string]: number } = {}
local queue: { string } = {}
local queued: { [string]: boolean } = {}
local working = false
local frameStart = 0
local broken = false -- the experience or the device does not allow it at all

-- Name of the mesh and whether the coarse version is meant.
local function parse(name: string): (string, boolean)
	if name:sub(1, 1) == FAR then
		return name:sub(2), true
	end
	return name, false
end

local function isNeeded(name: string): boolean
	return wanted[name] or pinned[name] or false
end

local function pause()
	if os.clock() - frameStart > BUDGET then
		task.wait()
		frameStart = os.clock()
	end
end

-- Vertex colours count as linear, the palette is not.
local function gamma(color: Color3): Color3
	return Color3.new(color.R ^ 0.8, color.G ^ 0.8, color.B ^ 0.8)
end

-- Faces of one future mesh. They are collected first and written in one go, because every
-- unfinished mesh takes the room of a full one.
type Face = { at: { Vector3 }, normal: Vector3, color: number, shade: number, foot: boolean }
type Sink = {
	faces: { Face },
	triangles: number,
	glowing: boolean,
	hue: number, -- colour of the first brick
	low: Vector3,
	high: Vector3,
}

local FOOT = 0 -- shade of the foot of the studs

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

-- Corners in the order that points outside. With `foot` the first and the last one are darker.
local function face(
	sink: Sink,
	at: { Vector3 },
	normal: Vector3,
	color: number,
	shade: number,
	foot: boolean?
)
	for _, corner in at do
		sink.low, sink.high = sink.low:Min(corner), sink.high:Max(corner)
	end
	table.insert(sink.faces, {
		at = at,
		normal = normal,
		color = color,
		shade = shade,
		foot = foot == true,
	})
	sink.triangles += #at - 2
end

-- Rectangle around `middle`; a x b points outside.
local function quad(
	sink: Sink,
	middle: Vector3,
	a: Vector3,
	b: Vector3,
	normal: Vector3,
	color: number,
	shade: number
)
	local corners = { middle - a - b, middle + a - b, middle + a + b, middle - a + b }
	face(sink, corners, normal, color, shade)
end

local function ringOf(sides: number): { Vector3 }
	local ring: { Vector3 } = {}
	for index = 1, sides do
		local angle = (index + 0.5) / sides * math.pi * 2
		ring[index] = Vector3.new(math.cos(angle), 0, math.sin(angle))
	end
	return ring
end
local RING, RING_FAR = ringOf(STUD_SIDES), ringOf(4)

local function stud(
	sink: Sink,
	foot: Vector3,
	width: number,
	height: number,
	color: number,
	shade: number,
	ring: { Vector3 }
)
	local up = Vector3.new(0, STUD_HEIGHT * height, 0)
	local lid: { Vector3 } = {}
	for i, direction in ring do
		local nextOne = ring[i % #ring + 1]
		local a = foot + direction * STUD_RADIUS * width
		local b = foot + nextOne * STUD_RADIUS * width
		local normal = (direction + nextOne).Unit
		face(sink, { a, a + up, b + up, b }, normal, color, shade, true)
		lid[#ring + 1 - i] = a + up
	end
	face(sink, lid, Vector3.yAxis, color, shade)
end

-- Writes the faces into a mesh around the origin: a part does not move its mesh to the middle.
local function write(sink: Sink, palette: { Color3 }, middle: Vector3): EditableMesh
	local mesh = AssetService:CreateEditableMesh()
	assert(mesh, "no memory for another mesh")
	table.insert(made, mesh)
	local colors: { [number]: number } = {}
	local function colorOf(color: number, shade: number): number
		local key = color * 10 + shade
		if not colors[key] then
			-- Neon does not show vertex colours, there the part has the colour.
			local own = if sink.glowing then Color3.new(1, 1, 1) else palette[color]
			local share = if shade == FOOT then 0.5 else SHADES[shade]
			colors[key] = mesh:AddColor(gamma(Color3.new():Lerp(own, share)), 1)
		end
		return colors[key]
	end
	local normals: { [Vector3]: number } = {}
	local corners: { [Vector3]: number } = {} -- shared by all faces that meet there
	for number, entry in sink.faces do
		if number % 60 == 0 then
			pause()
		end
		local normal = normals[entry.normal]
		if not normal then
			normal = mesh:AddNormal(entry.normal)
			normals[entry.normal] = normal
		end
		local ids: { number } = {}
		for i, at in entry.at do
			local id = corners[at]
			if not id then
				id = mesh:AddVertex(at - middle)
				corners[at] = id
			end
			ids[i] = id
		end
		local color = colorOf(entry.color, entry.shade)
		local first = if entry.foot then colorOf(entry.color, FOOT) else color
		for i = 2, #ids - 1 do
			local triangle = mesh:AddTriangle(ids[1], ids[i], ids[i + 1])
			local last = if i + 1 == #ids then first else color
			mesh:SetFaceColors(triangle, { first, color, last })
			mesh:SetFaceNormals(triangle, { normal, normal, normal })
		end
	end
	return mesh
end

local X, Y, Z = Vector3.xAxis, Vector3.yAxis, Vector3.zAxis
-- Normal and the two axes of the face: a x b = normal.
local FACES = {
	{ n = X, a = -Z, b = Y },
	{ n = -X, a = Z, b = Y },
	{ n = Y, a = X, b = -Z },
	{ n = -Y, a = X, b = Z },
	{ n = Z, a = X, b = Y },
	{ n = -Z, a = -X, b = Y },
}

-- `coarse`: whole rows instead of single bricks, half of the studs and nothing underneath.
local function build(grid: BrickGrid.Grid, coarse: boolean): Entry
	-- One free layer all around, so that everything outside is connected.
	local nx, ny, nz = grid.x + 2, grid.y + 2, grid.z + 2
	local stepY, stepZ = nx, nx * ny
	local total = nx * ny * nz
	local cells = table.create(total, 0)
	local solid: { number } = {}
	for z = 1, grid.z do
		for y = 1, grid.y do
			for x = 1, grid.x do
				local color = grid.cells[(z - 1) * grid.y * grid.x + (y - 1) * grid.x + x]
				if color > 0 then
					local at = 1 + x + y * stepY + z * stepZ
					cells[at] = color
					table.insert(solid, at)
				end
			end
		end
	end
	pause()

	local outside = table.create(total, false)
	local stack = { 1 }
	outside[1] = true
	while #stack > 0 do
		local at = table.remove(stack) :: number
		local index = at - 1
		local x, y, z = index % nx, index // stepY % ny, index // stepZ
		local function visit(free: boolean, to: number)
			if free and not outside[to] and cells[to] == 0 then
				outside[to] = true
				table.insert(stack, to)
			end
		end
		visit(x > 0, at - 1)
		visit(x < nx - 1, at + 1)
		visit(y > 0, at - stepY)
		visit(y < ny - 1, at + stepY)
		visit(z > 0, at - stepZ)
		visit(z < nz - 1, at + stepZ)
	end
	pause()

	local width, height = grid.width, grid.height
	local scale = Vector3.new(width, height, width)
	local first = grid.corner - Vector3.one -- cell of index 1
	local function place(x: number, y: number, z: number): Vector3
		return (first + Vector3.new(x, y, z)) * scale
	end

	local entry: Entry = { blocks = {}, meshes = {}, triangles = 0 }
	-- The finished copy cannot grow any more and needs much less memory.
	local function finish(sink: Sink)
		if sink.triangles == 0 then
			return -- bricks inside the body, nobody sees them
		end
		local middle = (sink.high + sink.low) / 2
		local mesh = write(sink, grid.palette, middle)
		local ok, compact =
			pcall(AssetService.CreateEditableMeshAsync, AssetService, Content.fromObject(mesh))
		mesh:Destroy()
		assert(ok and compact, "no memory for another mesh")
		table.insert(entry.meshes, compact)
		table.insert(made, compact)
		local part = AssetService:CreateMeshPartAsync(Content.fromObject(compact), {
			CollisionFidelity = Enum.CollisionFidelity.Box,
		})
		frameStart = os.clock()
		entry.triangles += sink.triangles
		table.insert(entry.blocks, {
			part = part,
			size = (sink.high - sink.low) / grid.size,
			offset = middle / grid.size,
			color = if sink.glowing then grid.palette[sink.hue] else nil,
		})
	end

	-- All plain bricks share a mesh, every shining colour has its own.
	local open: { [number]: Sink } = {}
	local function sinkFor(color: number): Sink
		local glowing = grid.glow[color] == true
		local key = if glowing then color else 0
		local sink = open[key]
		if not sink or sink.triangles > MAX_TRIANGLES - 100 then
			if sink then
				open[key] = nil
				finish(sink)
			end
			sink = newSink(glowing, color)
			open[key] = sink
		end
		return sink
	end

	-- The bricks: up to four long and two wide, their direction changes with every layer.
	local taken: { [number]: boolean } = {}
	table.sort(solid, function(a, b)
		local ya, yb = (a - 1) // stepY % ny, (b - 1) // stepY % ny
		if ya ~= yb then
			return ya < yb
		end
		return a < b
	end)
	for number, at in solid do
		if taken[at] then
			continue
		end
		if number % 50 == 0 then
			pause()
		end
		local color = cells[at]
		local index = at - 1
		local x, y, z = index % nx, index // stepY % ny, index // stepZ
		local lengthwise = y % 2 == 0
		if coarse then
			-- Along the longer row of the two.
			local i, k = 1, 1
			while cells[at + i] == color and not taken[at + i] do
				i += 1
			end
			while cells[at + stepZ * k] == color and not taken[at + stepZ * k] do
				k += 1
			end
			lengthwise = i >= k
		end
		local along, across = if lengthwise then 1 else stepZ, if lengthwise then stepZ else 1
		local longest = if coarse then nx + nz else 2 + (x * 7 + y * 13 + z * 5) % 3
		local long, wide = 1, if coarse then 1 else 2
		while
			long < longest
			and cells[at + along * long] == color
			and not taken[at + along * long]
		do
			long += 1
		end
		for i = 0, long - 1 do
			local beside = at + along * i + across
			if cells[beside] ~= color or taken[beside] then
				wide = 1
			end
		end
		for i = 0, long - 1 do
			for j = 0, wide - 1 do
				taken[at + along * i + across * j] = true
			end
		end
		local countX, countZ = if along == 1 then long else wide, if along == 1 then wide else long
		local sink = sinkFor(color)
		local shade = 1 + (x * 5 + y * 7 + z * 11) % #SHADES

		-- A side of the brick, only where it is visible.
		local function side(
			plane: any,
			start: number,
			step: number,
			count: number,
			from: Vector3,
			axis: Vector3
		)
			local toward = plane.n.X + plane.n.Y * stepY + plane.n.Z * stepZ
			local begun: number? = nil
			for i = 0, count do
				local visible = i < count and outside[start + step * i + toward]
				if visible and not begun then
					begun = i
				elseif not visible and begun then
					local middle = from + axis * (begun + i - 1) / 2 + plane.n / 2
					local a, b = plane.a * scale / 2, plane.b * scale / 2
					if plane.a:Abs() == axis then
						a *= i - begun
					else
						b *= i - begun
					end
					quad(sink, place(middle.X, middle.Y, middle.Z), a, b, plane.n, color, shade)
					begun = nil
				end
			end
		end
		local corner = Vector3.new(x, y, z)
		side(FACES[1], at + countX - 1, stepZ, countZ, corner + X * (countX - 1), Z)
		side(FACES[2], at, stepZ, countZ, corner, Z)
		side(FACES[5], at + (countZ - 1) * stepZ, 1, countX, corner + Z * (countZ - 1), X)
		side(FACES[6], at, 1, countX, corner, X)
		for j = 0, countZ - 1 do
			side(FACES[3], at + j * stepZ, 1, countX, corner + Z * j, X)
			if not coarse then
				side(FACES[4], at + j * stepZ, 1, countX, corner + Z * j, X)
			end
			for i = 0, countX - 1 do
				if coarse and (x + i + z + j) % 2 == 1 then
					continue
				end
				if outside[at + i + j * stepZ + stepY] then
					local foot = place(x + i, y + 0.5, z + j)
					local ring = if coarse then RING_FAR else RING
					stud(sink, foot, width, height, color, shade, ring)
				end
			end
		end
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
		if used + triangles <= limit then
			break
		end
		if not isNeeded(name) then
			drop(name)
		end
	end
	return used + triangles <= limit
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
		local mesh, coarse = parse(name)
		local grid = if isNeeded(name) and not broken then BrickGrid.get(mesh, coarse) else nil
		if grid and makeRoom(BrickMesh.triangles(name)) then
			local before = used
			table.clear(made)
			local ok, result = pcall(build, grid, coarse)
			if not ok then
				for _, unfinished in made do
					unfinished:Destroy()
				end
			end
			if ok then
				cache[name] = result
				used += result.triangles
			elseif not dropUnwanted() then
				if before > 0 then
					limit = math.min(limit, before) * 0.9 -- this device has less room
				else
					broken = true
					warn(`Creatures stay smooth, bricks are not possible here: {result}`)
				end
			end
		end
		queued[name] = nil
		pause()
	end
	working = false
end

-- Triangles of a piece, a guess until it was built once.
function BrickMesh.triangles(name: string): number
	local entry = cache[name]
	if entry then
		guesses[name] = entry.triangles
	elseif not guesses[name] then
		local mesh, far = parse(name)
		guesses[name] = BrickGrid.sides(mesh) * (if far then GUESS_FAR else GUESS)
	end
	return guesses[name]
end

function BrickMesh.far(name: string): string
	return FAR .. name
end

function BrickMesh.limit(): number
	return limit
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

-- Room that the pinned pieces take up.
function BrickMesh.pinnedTriangles(): number
	local sum = 0
	for name in pinned do
		sum += BrickMesh.triangles(name)
	end
	return sum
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
	return broken or not BrickGrid.has((parse(name)))
end

return BrickMesh
