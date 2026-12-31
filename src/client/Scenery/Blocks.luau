--!strict
-- Shapes out of many slightly crooked blocks, each written into a single mesh with coloured corners.
-- A whole cliff is only one part that way, so a planet can have thousands of blocks and still run well.

local AssetService = game:GetService("AssetService")

export type Shape = { part: MeshPart, middle: Vector3 } -- `middle`: of the mesh, seen from its foot
type Quad = { at: { Vector3 }, normal: Vector3, color: Color3 }
export type Pen = { quads: { Quad } }

local TRIES, PAUSE = 60, 0.5 -- the creatures may need all the memory for a moment
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local made: { Instance | EditableMesh } = {} -- all patterns and their meshes, see Blocks.release

local Blocks = {}

-- Vertex colours count as linear, so they are lifted to look like the colour of a part.
local function gamma(color: Color3): Color3
	local light = math.max(color.R, color.G, color.B, 0.01)
	local more = light ^ 0.6 / light
	return Color3.new(color.R * more, color.G * more, color.B * more)
end

local FACES = {
	{ normal = Vector3.yAxis, a = Vector3.zAxis, b = Vector3.xAxis, light = 0.12 },
	{ normal = -Vector3.yAxis, a = Vector3.xAxis, b = Vector3.zAxis, light = -0.3 },
	{ normal = Vector3.xAxis, a = Vector3.yAxis, b = Vector3.zAxis, light = -0.08 },
	{ normal = -Vector3.xAxis, a = Vector3.zAxis, b = Vector3.yAxis, light = -0.08 },
	{ normal = Vector3.zAxis, a = Vector3.xAxis, b = Vector3.yAxis, light = -0.05 },
	{ normal = -Vector3.zAxis, a = Vector3.yAxis, b = Vector3.xAxis, light = 0 },
}

-- `top` is the size of the upper end compared to the lower one. `open` leaves out the back.
function Blocks.box(
	pen: Pen,
	size: Vector3,
	at: CFrame,
	color: Color3,
	top: number?,
	open: boolean?
)
	local half, slim = size / 2, top or 1
	local function corner(way: Vector3): Vector3
		local share = if way.Y > 0 then slim else 1
		return at * (way * half * Vector3.new(share, 1, share))
	end
	for i, face in FACES do
		if open and i == 5 then
			continue
		end
		local n, a, b = face.normal, face.a, face.b
		local corners =
			{ corner(n - a - b), corner(n + a - b), corner(n + a + b), corner(n - a + b) }
		local normal = (corners[2] - corners[1]):Cross(corners[3] - corners[1])
		if normal.Magnitude < 1e-6 then
			normal = (corners[3] - corners[1]):Cross(corners[4] - corners[1])
		end
		if normal.Magnitude < 1e-6 then
			continue -- a pyramid has no upper side
		end
		local shade = if face.light > 0
			then color:Lerp(WHITE, face.light)
			else color:Lerp(BLACK, -face.light)
		table.insert(pen.quads, { at = corners, normal = normal.Unit, color = shade })
	end
end

local function retry<T>(create: () -> T?): T
	for _ = 1, TRIES do
		local ok, result = pcall(create)
		if ok and result then
			return result
		end
		task.wait(PAUSE)
	end
	error("no memory for the scenery")
end

local function write(mesh: EditableMesh, pen: Pen, middle: Vector3)
	local colors: { [string]: number } = {}
	for _, quad in pen.quads do
		local key = quad.color:ToHex()
		local color = colors[key]
		if not color then
			color = mesh:AddColor(gamma(quad.color), 1)
			colors[key] = color
		end
		local normal = mesh:AddNormal(quad.normal)
		local ids = {}
		for i, at in quad.at do
			ids[i] = mesh:AddVertex(at - middle)
		end
		for i = 2, 3 do
			local triangle = mesh:AddTriangle(ids[1], ids[i], ids[i + 1])
			mesh:SetFaceColors(triangle, { color, color, color })
			mesh:SetFaceNormals(triangle, { normal, normal, normal })
		end
	end
end

-- Yields. The finished part is only a pattern: clone it with Blocks.place.
function Blocks.shape(draw: (pen: Pen) -> ()): Shape
	local pen: Pen = { quads = {} }
	draw(pen)
	local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
	for _, quad in pen.quads do
		for _, at in quad.at do
			low, high = low:Min(at), high:Max(at)
		end
	end
	local middle = (low + high) / 2
	local compact = retry(function()
		local mesh = AssetService:CreateEditableMesh()
		if not mesh then
			return nil
		end
		local ok, finished = pcall(function()
			write(mesh, pen, middle)
			-- The finished copy needs much less memory.
			return AssetService:CreateEditableMeshAsync(Content.fromObject(mesh))
		end)
		mesh:Destroy()
		return if ok then finished else nil
	end)
	table.insert(made, compact)
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(compact), {
		CollisionFidelity = Enum.CollisionFidelity.Box,
	})
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	table.insert(made, part)
	return { part = part, middle = middle }
end

-- The place of a part for a foot at `foot`.
function Blocks.stand(shape: Shape, foot: CFrame, scale: Vector3): CFrame
	return foot * CFrame.new(shape.middle * scale)
end

function Blocks.place(shape: Shape, parent: Instance, foot: CFrame, scale: Vector3): MeshPart
	local part = shape.part:Clone()
	part.Size = shape.part.Size * scale
	part.CFrame = Blocks.stand(shape, foot, scale)
	part.Parent = parent
	return part
end

-- Gives the memory back. Nothing may show a clone of the patterns any more.
function Blocks.release()
	for _, thing in made do
		thing:Destroy()
	end
	table.clear(made)
end

return table.freeze(Blocks)
