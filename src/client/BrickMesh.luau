--!strict
-- Builds creature pieces out of many small bricks, like a set of building bricks: about the same
-- size on every creature, a huge one simply consists of more of them.
-- The grids are in Shared.Bricks, see BrickGrid there. Every piece is built once and then cloned.
-- The joints and the studs are painted, see BrickPaint; a cell of the grid can be several bricks wide.
-- Needs the setting "Allow Mesh / Image APIs" of the experience; without it the smooth meshes stay.
-- The engine has little memory for built meshes, enough for a handful of creatures. So whoever uses
-- them says with BrickMesh.want which pieces matter now; the others make room when it gets tight.
-- A piece is called "mesh@bricks", see BrickMesh.sized; an axis behind it means that there are bones
-- along this axis, so that the piece can bend. With FAR in front it means the same piece
-- out of cells that are twice as large, for creatures far away.

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickGrid = require(Shared.BrickGrid)
local BrickPaint = require(script.Parent.BrickPaint)

-- One mesh of a piece; size and offset are shares of the size of the smooth mesh.
export type Block = {
	part: MeshPart,
	size: Vector3,
	offset: Vector3,
	color: Color3?, -- of a shining part
}

local MAX_TRIANGLES = 19000 -- of one mesh, the engine allows 20000
local BRICK = 0.22 -- studs, about, everywhere in the world
local MOST = 6 -- bricks along a cell
local BUDGET = 0.007 -- seconds of work per frame

local FAR = "~"
local AXES: { [string]: Vector3 } = { x = Vector3.xAxis, y = Vector3.yAxis, z = Vector3.zAxis }

local BrickMesh = {}

BrickMesh.BONES = 5

-- Where a bone is, as a share of the length of the piece.
function BrickMesh.boneShare(index: number): number
	return (index - 0.5) / BrickMesh.BONES
end

-- The bone before a place, and how far it is on the way to the next one.
function BrickMesh.boneAt(share: number): (number, number)
	local along = math.clamp(share * BrickMesh.BONES - 0.5, 0, BrickMesh.BONES - 1)
	local index = math.min(math.floor(along), BrickMesh.BONES - 2)
	return index + 1, along - index
end

-- Triangles that fit; shrinks when a device has less room. In Studio 138000 fit, and the unfinished
-- mesh takes the room of 20000.
local limit = 108000
local GUESS = 1.8 -- triangles for every cell on the sides of the box around a piece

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

type Piece = {
	mesh: string,
	cell: number, -- width of the cells in units of the smooth mesh
	bricks: number, -- along the width of a cell
	far: boolean,
	axis: Vector3?, -- of the bones
}

local pieces: { [string]: Piece } = {}

local function parse(name: string): Piece
	local known = pieces[name]
	if known then
		return known
	end
	local far = name:sub(1, 1) == FAR
	local mesh, count, axis = (if far then name:sub(2) else name):match("^(.-)@(%d+)([xyz]?)$")
	assert(mesh and count and axis, `no brick size in {name}`)
	local bricks = tonumber(count) :: number
	local cell = BrickGrid.measures(mesh)
	if far then
		cell *= 2
		bricks *= 2
	end
	local piece = { mesh = mesh, cell = cell, bricks = bricks, far = far, axis = AXES[axis] }
	pieces[name] = piece
	return piece
end

-- Name of a piece of this size in studs. `axis`: x, y or z, when it shall bend.
function BrickMesh.sized(mesh: string, size: Vector3, axis: string?): string
	local width, own = BrickGrid.measures(mesh)
	local scale = (size.X * size.Y * size.Z / (own.X * own.Y * own.Z)) ^ (1 / 3)
	return `{mesh}@{math.clamp(math.round(width * scale / BRICK), 1, MOST)}{axis or ""}`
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
type Face = {
	at: { Vector3 },
	uv: { Vector2 },
	normal: Vector3,
	color: number,
	shade: number,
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
	shade: number
)
	for _, corner in at do
		sink.low, sink.high = sink.low:Min(corner), sink.high:Max(corner)
	end
	table.insert(sink.faces, { at = at, uv = uv, normal = normal, color = color, shade = shade })
	sink.triangles += #at - 2
end

-- Writes the faces into a mesh around the origin: a part does not move its mesh to the middle.
local function write(
	sink: Sink,
	palette: { Color3 },
	middle: Vector3,
	bend: Vector3? -- length of the piece along its bones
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
	local corners: { [Vector3]: number } = {} -- shared by all faces that meet there
	local bones: { number } = {}
	if bend then
		for i = 1, BrickMesh.BONES do
			bones[i] = mesh:AddBone({
				Name = `Bone{i}`,
				CFrame = CFrame.new(bend * (BrickMesh.boneShare(i) - 0.5) - middle),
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
		for i, at in entry.at do
			local id = corners[at]
			if not id then
				id = mesh:AddVertex(at - middle)
				corners[at] = id
				if bend then
					local share = at:Dot(bend) / bend:Dot(bend) + 0.5
					local bone, weight = BrickMesh.boneAt(share)
					mesh:SetVertexBones(id, { bones[bone], bones[bone + 1] })
					mesh:SetVertexBoneWeights(id, { 1 - weight, weight })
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
		local color = colorOf(entry.color, entry.shade)
		for i = 2, #ids - 1 do
			local triangle = mesh:AddTriangle(ids[1], ids[i], ids[i + 1])
			mesh:SetFaceColors(triangle, { color, color, color })
			mesh:SetFaceNormals(triangle, { normal, normal, normal })
			mesh:SetFaceUVs(triangle, { uvs[1], uvs[i], uvs[i + 1] })
		end
	end
	return mesh
end

-- `bricks`: along the width of a cell.
local function build(grid: BrickGrid.Grid, bricks: number, along: Vector3?): Entry
	-- One free layer all around, so that everything outside is connected.
	local nx, ny, nz = grid.x + 2, grid.y + 2, grid.z + 2
	local stepY, stepZ = nx, nx * ny
	local total = nx * ny * nz
	local cells = table.create(total, 0)
	for z = 1, grid.z do
		pause()
		for y = 1, grid.y do
			for x = 1, grid.x do
				local color = grid.cells[(z - 1) * grid.y * grid.x + (y - 1) * grid.x + x]
				if color > 0 then
					local at = 1 + x + y * stepY + z * stepZ
					cells[at] = color
				end
			end
		end
	end
	pause()

	local outside = table.create(total, false)
	local stack = { 1 }
	local visited = 0
	outside[1] = true
	while #stack > 0 do
		visited += 1
		if visited % 1000 == 0 then
			pause()
		end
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
	local bend = if along then along * grid.size else nil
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
		local mesh = write(sink, grid.palette, middle, bend)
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
			part.TextureContent = BrickPaint.get(Color3.new(1, 1, 1))
		end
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

	-- The visible sides, as large as possible; the paint shows the bricks in them. A rectangle must
	-- not be wider than the picture, but as long as it likes.
	local widest = BrickPaint.WIDTH // bricks
	local sizes = { nx, ny, nz }
	local steps = { 1, stepY, stepZ }
	local units = { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis }
	-- Large sides end where a bone is, else they could not bend.
	local function borders(axis: number): { boolean }?
		if not bend or bend:Dot(units[axis]) == 0 then
			return nil
		end
		local list: { boolean } = {}
		local last = 0
		for i = 0, sizes[axis] - 1 do
			local at = place(i, i, i):Dot(units[axis])
			local part = math.floor((at / bend.Magnitude + 0.5) * BrickMesh.BONES * 2)
			list[i + 1] = part ~= last
			last = part
		end
		return list
	end
	local function sideOf(axis: number, sign: number)
		-- `a` runs along the joints between the layers, `b` across them.
		local a = if axis == 1 then 3 else 1
		local b = if axis == 2 then 3 else 2
		local endsA, endsB = borders(a), borders(b)
		local toward = steps[axis] * sign
		local normal = units[axis] * sign
		local flip = units[a]:Cross(units[b]):Dot(normal) < 0
		local lit = 1
		if axis == 2 and sign < 0 then
			lit = 0.8
		end
		local mask: { number } = {}
		for layer = 1, sizes[axis] - 2 do
			pause()
			local na, nb = sizes[a], sizes[b]
			local any = false
			for j = 0, nb - 1 do
				for i = 0, na - 1 do
					local at = 1 + layer * steps[axis] + i * steps[a] + j * steps[b]
					local color = cells[at]
					local seen = color > 0 and outside[at + toward]
					mask[j * na + i + 1] = if seen then color else 0
					any = any or seen
				end
			end
			if not any then
				continue
			end
			for j = 0, nb - 1 do
				for i = 0, na - 1 do
					local color = mask[j * na + i + 1]
					if color == 0 then
						continue
					end
					local long, tall = 1, 1
					while
						long < widest
						and i + long < na
						and not (endsA and endsA[i + long + 1])
						and mask[j * na + i + long + 1] == color
					do
						long += 1
					end
					while j + tall < nb and not (endsB and endsB[j + tall + 1]) do
						local same = true
						for k = 0, long - 1 do
							same = same and mask[(j + tall) * na + i + k + 1] == color
						end
						if not same then
							break
						end
						tall += 1
					end
					for l = 0, tall - 1 do
						for k = 0, long - 1 do
							mask[(j + l) * na + i + k + 1] = 0
						end
					end

					local corner = units[axis] * (layer + sign / 2)
						+ units[a] * (i - 0.5)
						+ units[b] * (j - 0.5)
					local function point(k: number, l: number): Vector3
						local spot = corner + units[a] * k + units[b] * l
						return place(spot.X, spot.Y, spot.Z)
					end
					local free = BrickPaint.WIDTH - long * bricks
					local u0 = if free > 0 then (i * bricks + j) % (free + 1) else 0
					local v0 = j * bricks % BrickPaint.ROWS
					local function paint(k: number, l: number): Vector2
						return BrickPaint.at(axis == 2, u0 + k * bricks, v0 + l * bricks)
					end
					local at = { point(0, 0), point(long, 0), point(long, tall), point(0, tall) }
					local uv = { paint(0, 0), paint(long, 0), paint(long, tall), paint(0, tall) }
					if flip then
						at[2], at[4] = at[4], at[2]
						uv[2], uv[4] = uv[4], uv[2]
					end
					face(sinkFor(color), at, uv, normal, color, lit)
				end
			end
		end
	end
	for axis = 1, 3 do
		sideOf(axis, 1)
		sideOf(axis, -1)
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

-- Cells on three sides of the box around the piece.
local function sidesOf(piece: Piece): number
	return BrickGrid.sides(piece.mesh) * (BrickGrid.measures(piece.mesh) / piece.cell) ^ 2
end

local function work()
	working = true
	frameStart = os.clock()
	while #queue > 0 do
		local name = table.remove(queue, 1) :: string
		local piece = parse(name)
		local needed = isNeeded(name) and not broken
		local grid = if needed
			then BrickGrid.get(piece.mesh, if piece.far then piece.cell else nil, pause)
			else nil
		if grid and makeRoom(BrickMesh.triangles(name)) then
			local before = used
			table.clear(made)
			local ok, result =
				pcall(build, grid, piece.bricks, if piece.far then nil else piece.axis)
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
		guesses[name] = sidesOf(parse(name)) * GUESS
	end
	return guesses[name]
end

-- The axis of the bones of a piece.
function BrickMesh.axisOf(name: string): Vector3?
	return parse(name).axis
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
	return broken or not BrickGrid.has(parse(name).mesh)
end

return BrickMesh
