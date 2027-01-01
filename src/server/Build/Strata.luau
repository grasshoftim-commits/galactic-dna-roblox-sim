--!strict
-- Gives plain cliffs a structure: every large upright block of rock gets layers that stick out a
-- little, and slabs on the side that players look at. Only for the eye, nobody can bump into them.

local Kit = require(script.Parent.Kit)

local Strata = {}

local ROCKS: { [Enum.Material]: boolean } = {
	[Enum.Material.Basalt] = true,
	[Enum.Material.Glacier] = true,
	[Enum.Material.Rock] = true,
	[Enum.Material.Sandstone] = true,
	[Enum.Material.Slate] = true,
}
local LEAST_HEIGHT, LEAST_WIDTH = 9, 6
local LAYER_EVERY = 11 -- studs of height
local MOST_LAYERS = 4
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local function isCliff(p: Instance): boolean
	return p:IsA("Part")
		and p.Shape == Enum.PartType.Block
		and ROCKS[p.Material] == true
		and p.Transparency == 0
		and p.CFrame.UpVector.Y > 0.99
		and p.Size.Y >= LEAST_HEIGHT
		and math.min(p.Size.X, p.Size.Z) >= LEAST_WIDTH
end

local function layers(parent: Instance, cliff: BasePart, random: Random)
	local size = cliff.Size
	local count = math.clamp(math.round(size.Y / LAYER_EVERY), 1, MOST_LAYERS)
	for i = 1, count do
		-- The top edge stays free, there is often grass or snow.
		local share = (i - random:NextNumber(0.25, 0.75)) / count
		local y = (share - 0.5) * (size.Y - 4)
		local out = random:NextNumber(0.9, 2.4)
		local tint = if (i + count) % 2 == 0
			then cliff.Color:Lerp(WHITE, random:NextNumber(0.12, 0.26))
			else cliff.Color:Lerp(BLACK, random:NextNumber(0.16, 0.34))
		Kit.trim(
			parent,
			Vector3.new(size.X + out, random:NextNumber(1.2, 3), size.Z + out),
			cliff.CFrame * CFrame.new(0, y, 0),
			tint,
			cliff.Material
		)
	end
end

-- Slabs on the side that points to `centre`.
local function slabs(parent: Instance, cliff: BasePart, centre: Vector3, random: Random)
	local size = cliff.Size
	local toCentre = cliff.CFrame:PointToObjectSpace(centre)
	local alongX = math.abs(toCentre.X) / size.X > math.abs(toCentre.Z) / size.Z
	local side = math.sign(if alongX then toCentre.X else toCentre.Z)
	local wide = if alongX then size.Z else size.X
	for i = 1, if wide > 20 then 2 else 1 do
		local width = wide * random:NextNumber(0.2, 0.38)
		local height = size.Y * random:NextNumber(0.18, 0.4)
		local deep = random:NextNumber(1.6, 3.2) -- half of it is inside the cliff
		local across = (wide - width) / 2 * random:NextNumber(-0.9, 0.9)
		local y = (size.Y - height - 5) / 2 * random:NextNumber(-0.9, 0.9)
		local tint =
			cliff.Color:Lerp(if i == 1 then WHITE else BLACK, random:NextNumber(0.05, 0.14))
		local slab = if alongX
			then Vector3.new(deep, height, width)
			else Vector3.new(width, height, deep)
		local place = if alongX
			then Vector3.new(side * size.X / 2, y, across)
			else Vector3.new(across, y, side * size.Z / 2)
		Kit.trim(parent, slab, cliff.CFrame * CFrame.new(place), tint, cliff.Material)
	end
end

-- For everything that stands in `folder` right now; `centre` is where the players are. The layers
-- go into `target` if there is one.
function Strata.add(folder: Instance, centre: Vector3, seed: number, target: Instance?)
	local random = Random.new(seed)
	for _, descendant in folder:GetDescendants() do
		if isCliff(descendant) then
			local cliff = descendant :: BasePart
			layers(target or folder, cliff, random)
			slabs(target or folder, cliff, centre, random)
		end
	end
end

return Strata
