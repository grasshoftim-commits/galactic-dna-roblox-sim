--!strict
-- Turns the jungle into a thicket: tall grass, ferns and broad leaves on the ground and hundreds of
-- leaves around every crown. Every plant is a single mesh, shaped once at the first visit, so a
-- whole jungle of them costs little. Only for the eye; nobody can touch any of it.

local AssetService = game:GetService("AssetService")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local JungleMap = require(Shared.Util.JungleMap)
local JungleThings = require(Shared.Util.JungleThings)

local TRIES = 3200
local PATH_ROOM = 7 -- studs from the middle of the path
local PER_FRAME = 40
local CROWN_WIDE, CROWN_HIGH = 1.22, 3.5 -- of the crown, compared to the disc inside of it

local V = Vector3.new
local rgb = Color3.fromRGB
local GREENS = {
	rgb(66, 190, 78),
	rgb(34, 150, 92),
	rgb(122, 208, 66),
	rgb(46, 168, 60),
	rgb(24, 128, 104),
}
local BLOOMS = { rgb(255, 96, 170), rgb(255, 150, 60), rgb(180, 110, 255) }

type Shape = "Grass" | "Fern" | "Broad" | "Crown"
type Pen = {
	mesh: EditableMesh,
	shades: { [number]: number }, -- colours by their brightness in tenths
}

local JungleLeaves = {}

local folder: Folder
local shapes: { [Shape]: MeshPart } = {}
local crowns: { [BasePart]: MeshPart } = {}
local begun, ready = false, false

local function shade(pen: Pen, brightness: number): number
	local key = math.round(brightness * 10)
	local known = pen.shades[key]
	if not known then
		-- Darker leaves are bluish, bright tips yellowish.
		local value = key / 10
		known = pen.mesh:AddColor(Color3.new(value * value, value, value * 0.75), 1)
		pen.shades[key] = known
	end
	return known
end

local function face(pen: Pen, a: Vector3, b: Vector3, c: Vector3, dark: number, light: number)
	local mesh = pen.mesh
	local triangle = mesh:AddTriangle(mesh:AddVertex(a), mesh:AddVertex(b), mesh:AddVertex(c))
	local low, high = shade(pen, dark), shade(pen, light)
	mesh:SetFaceColors(triangle, { low, high, high })
end

-- One leaf from `root` over its widest place to the tip, folded along the middle.
local function leaf(
	pen: Pen,
	root: Vector3,
	bend: Vector3,
	tip: Vector3,
	wide: number,
	light: number
)
	local along = (tip - root).Unit
	local side = along:Cross(Vector3.yAxis)
	side = (if side.Magnitude < 0.05 then Vector3.xAxis else side.Unit) * wide / 2
	local lift = V(0, wide * 0.16, 0)
	local left, right = bend - side + lift, bend + side + lift
	face(pen, root, left, bend, light * 0.6, light * 0.9)
	face(pen, root, bend, right, light * 0.55, light * 0.8)
	face(pen, bend, left, tip, light * 0.9, light)
	face(pen, bend, tip, right, light * 0.8, light * 0.95)
end

local DRAW: { [Shape]: (Pen, Random) -> () } = {
	Grass = function(pen, rng)
		for i = 1, 22 do
			local angle = i * 2.4
			local out = V(math.cos(angle), 0, math.sin(angle))
			local root = out * rng:NextNumber(0, 0.34)
			local high, far = rng:NextNumber(0.55, 1), rng:NextNumber(0.12, 0.4)
			local bend = root + out * far * 0.35 + V(0, high * 0.6, 0)
			local tip = root + out * far + V(0, high, 0)
			leaf(pen, root, bend, tip, 0.13, rng:NextNumber(0.75, 1))
		end
	end,
	Fern = function(pen, rng)
		for i = 1, 9 do
			local angle = i / 9 * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
			local out = V(math.cos(angle), 0, math.sin(angle))
			local side = V(-out.Z, 0, out.X)
			local high = rng:NextNumber(0.5, 0.85)
			local light = rng:NextNumber(0.75, 1)
			-- Leaflets on both sides of a stalk that bends over.
			local function stalk(share: number): Vector3
				return out * share * 0.95 + V(0, high * math.sin(share * 2.5) * 1.1, 0)
			end
			for k = 1, 7 do
				local share = k / 8
				local from, reach = stalk(share), 0.27 * (1.15 - share)
				for _, sign in { -1, 1 } do
					local tip = from + side * sign * reach + out * 0.12 - V(0, 0.05, 0)
					leaf(pen, from, from:Lerp(tip, 0.45), tip, 0.13, light * (0.7 + share * 0.3))
				end
			end
			leaf(pen, V(0, 0, 0), stalk(0.5), stalk(1), 0.05, light * 0.7)
		end
	end,
	Broad = function(pen, rng)
		for i = 1, 8 do
			local angle = i / 8 * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
			local out = V(math.cos(angle), 0, math.sin(angle))
			local high = if i % 2 == 0 then rng:NextNumber(0.7, 0.9) else rng:NextNumber(0.35, 0.55)
			local neck = out * 0.22 + V(0, high * 0.75, 0)
			local light = rng:NextNumber(0.75, 1)
			leaf(pen, V(0, 0, 0), neck * 0.5, neck, 0.05, 0.6)
			local bend = out * 0.55 + V(0, high, 0)
			leaf(pen, neck, bend, out * 1 + V(0, high * 0.62, 0), 0.42, light)
		end
	end,
	-- Leaves in rings, the outer ones hang over the edge.
	Crown = function(pen, rng)
		for ring = 1, 5 do
			local share = ring / 5
			local count = 8 + ring * 7
			for i = 1, count do
				local angle = (i + ring * 0.37) / count * math.pi * 2 + rng:NextNumber(-0.1, 0.1)
				local out = V(math.cos(angle), 0, math.sin(angle))
				local radius = (share - 0.18) * 0.92
				local root = out * radius + V(0, 1 - radius ^ 2 * 0.95, 0)
				local long = rng:NextNumber(0.24, 0.36)
				local down = -share * share * rng:NextNumber(0.5, 0.95)
				local bend = root + out * long * 0.55 + V(0, 0.16 - share * 0.1, 0)
				local tip = root + out * long + V(0, down, 0)
				leaf(pen, root, bend, tip, rng:NextNumber(0.17, 0.26), rng:NextNumber(0.65, 1))
			end
		end
	end,
}

local function shapeOf(name: Shape): MeshPart
	local mesh: EditableMesh? = nil
	for _ = 1, 60 do
		local ok, fresh = pcall(function()
			return AssetService:CreateEditableMesh()
		end)
		if ok and fresh then
			mesh = fresh
			break
		end
		task.wait(0.5) -- the creatures are being built, they need all the memory for a moment
	end
	assert(mesh, "no memory for leaves")
	DRAW[name]({ mesh = mesh, shades = {} }, Random.new(#name * 7))
	-- The finished copy needs much less memory.
	local ok, compact =
		pcall(AssetService.CreateEditableMeshAsync, AssetService, Content.fromObject(mesh))
	mesh:Destroy()
	assert(ok and compact, "no memory for leaves")
	local part = AssetService:CreateMeshPartAsync(Content.fromObject(compact), {
		CollisionFidelity = Enum.CollisionFidelity.Box,
	})
	part.Name = name
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.DoubleSided = true
	part.Material = Enum.Material.SmoothPlastic
	return part
end

local function dress(disc: Instance)
	if not ready or not disc:IsA("BasePart") or crowns[disc] then
		return
	end
	local crown = shapes.Crown:Clone()
	local wide, thick = disc.Size.Y, disc.Size.X -- the axis of a cylinder is X
	crown.Size = V(wide * CROWN_WIDE, thick * CROWN_HIGH, wide * CROWN_WIDE)
	crown.CFrame = CFrame.new(disc.Position + V(0, -thick * 0.25, 0))
		* CFrame.Angles(0, disc.Position.X * 1.3 + disc.Position.Y, 0)
	crown.Color = disc.Color:Lerp(Color3.new(1, 1, 1), 0.12)
	crown.Parent = folder
	crowns[disc] = crown
end

local function nearPath(spot: Vector3): boolean
	for i = 2, #JungleThings.PATH do
		local from, to = JungleThings.PATH[i - 1], JungleThings.PATH[i]
		local way = to - from
		local share = math.clamp((spot - from):Dot(way) / way:Dot(way), 0, 1)
		if (from + way * share - spot).Magnitude < PATH_ROOM then
			return true
		end
	end
	return false
end

-- Thick in some places, open in others, so that everybody still finds a way.
local function plant()
	local rng = Random.new(77)
	local planted = 0
	for _ = 1, TRIES do
		local angle = rng:NextNumber(0, math.pi * 2)
		local far = math.sqrt(rng:NextNumber()) * (JungleMap.RADIUS - 14)
		local spot = V(math.cos(angle) * far, 0, math.sin(angle) * far)
		local dense = math.noise(spot.X / 46, 3.7, spot.Z / 46) + rng:NextNumber(-0.25, 0.25)
		if dense < 0.02 or not JungleMap.isFree(spot, 1) or nearPath(spot) then
			continue
		end
		local roll = rng:NextNumber()
		local name: Shape = if dense > 0.3 and roll < 0.45
			then "Broad"
			elseif roll < 0.4 then "Fern"
			else "Grass"
		local wide = if name == "Grass"
			then rng:NextNumber(3, 5.5)
			elseif name == "Fern" then rng:NextNumber(6, 10)
			else rng:NextNumber(7, 12)
		local high = if name == "Grass"
			then rng:NextNumber(2.4, 4.4)
			elseif name == "Fern" then wide * 0.45
			else wide * rng:NextNumber(0.45, 0.6)
		local part = shapes[name]:Clone()
		part.Size = V(wide, high, wide)
		part.CFrame = CFrame.new(JungleMap.ORIGIN + spot + V(0, high / 2 - 0.1, 0))
			* CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0)
		part.Color = if name ~= "Grass" and rng:NextNumber() < 0.09
			then BLOOMS[rng:NextInteger(1, #BLOOMS)]
			else GREENS[rng:NextInteger(1, #GREENS)]
		part.Parent = folder
		planted += 1
		if planted % PER_FRAME == 0 then
			task.wait()
		end
	end
end

local function grow()
	for _, name in { "Grass", "Fern", "Broad", "Crown" } :: { Shape } do
		shapes[name] = shapeOf(name)
		task.wait()
	end
	ready = true
	for index, disc in CollectionService:GetTagged(Contract.TAG_CROWN) do
		dress(disc)
		if index % PER_FRAME == 0 then
			task.wait()
		end
	end
	plant()
end

local function update()
	local snapshot = ClientState.get()
	local here = snapshot ~= nil and snapshot.planet == "jungle"
	folder.Parent = if here then Workspace else nil
	if here and not begun then
		begun = true
		task.spawn(function()
			local ok, message = pcall(grow)
			if not ok then
				warn(`[JungleLeaves] {message}`) -- the jungle stays as the server built it
			end
		end)
	end
end

function JungleLeaves.init()
	folder = Instance.new("Folder")
	folder.Name = "JungleLeaves"
end

function JungleLeaves.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_CROWN):Connect(dress)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_CROWN):Connect(function(disc)
		local crown = crowns[disc :: BasePart]
		if crown then
			crown:Destroy()
			crowns[disc :: BasePart] = nil
		end
	end)
	ClientState.observe(update)
	update()
end

return JungleLeaves
