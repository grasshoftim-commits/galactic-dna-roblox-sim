--!strict
-- Floors made of single plates with real grooves between them, instead of one flat slab.
-- Every plate gets a material, a shade and sometimes bolts or a glowing vent.

local Kit = require(script.Parent.Kit)

local Paving = {}

export type Style = {
	tile: number, -- wished length of a plate; adjusted so that whole plates fit
	depth: number, -- of the grooves
	mix: { { material: Enum.Material, color: Color3, weight: number } },
	vents: number, -- share of plates that are glowing vents
	bolts: boolean, -- on diamond plates
	glow: Color3?, -- inside the vents
}

local GAP = 0.16
local DARK = Kit.DARK
local STEEL = Enum.Material.Metal
local DIAMOND = Enum.Material.DiamondPlate
local PLAIN = Enum.Material.SmoothPlastic

Paving.LAB = {
	tile = 5.5,
	depth = 0.18,
	mix = {
		{ material = PLAIN, color = Color3.fromRGB(88, 102, 168), weight = 5 },
		{ material = PLAIN, color = Color3.fromRGB(106, 120, 184), weight = 4 },
		{ material = PLAIN, color = Color3.fromRGB(104, 96, 184), weight = 2 },
	},
	vents = 0.1,
	bolts = true,
} :: Style

Paving.AVENUE = {
	tile = 6.5,
	depth = 0.08,
	mix = {
		{ material = Enum.Material.Granite, color = Color3.fromRGB(88, 92, 128), weight = 5 },
		{ material = Enum.Material.Slate, color = Color3.fromRGB(78, 80, 116), weight = 3 },
		{ material = DIAMOND, color = Color3.fromRGB(84, 88, 122), weight = 2 },
	},
	vents = 0.05,
	bolts = true,
} :: Style

-- Large plates of the station deck and the terraces.
Paving.DECK = {
	tile = 13,
	depth = 0.3,
	mix = {
		{ material = PLAIN, color = Color3.fromRGB(76, 90, 156), weight = 4 },
		{ material = PLAIN, color = Color3.fromRGB(68, 80, 142), weight = 3 },
		{ material = PLAIN, color = Color3.fromRGB(92, 92, 176), weight = 3 },
	},
	vents = 0,
	bolts = false,
} :: Style

local function bolt(parent: Instance, at: Vector3)
	local p = Kit.disc(parent, 0.16, 0.06, at, Color3.fromRGB(130, 136, 170), STEEL)
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
end

-- Grate with light shining up through it.
local function vent(
	parent: Instance,
	at: CFrame,
	width: number,
	depth: number,
	length: number,
	glow: Color3
)
	local floor = at * CFrame.new(0, -depth * 0.4, 0)
	Kit.neon(parent, Vector3.new(width - 0.8, 0.02, length - 0.8), floor, glow)
	local middle = at * CFrame.new(0, -depth / 2, 0)
	for _, side in { -1, 1 } do
		local long = middle * CFrame.new(side * (width / 2 - 0.2), 0, 0)
		Kit.part(parent, Vector3.new(0.4, depth, length), long, DARK, STEEL)
		local short = middle * CFrame.new(0, 0, side * (length / 2 - 0.2))
		Kit.part(parent, Vector3.new(width - 0.8, depth, 0.4), short, DARK, STEEL)
	end
	local count = math.max(3, math.round((length - 0.8) / 0.65))
	for i = 1, count - 1 do
		local z = -length / 2 + 0.4 + i * (length - 0.8) / count
		local slat = Vector3.new(width - 0.8, depth, 0.32)
		Kit.part(parent, slat, middle * CFrame.new(0, 0, z), DARK, STEEL).CastShadow = false
	end
end

-- Covers a rectangle whose top centre line starts at `at` and runs to +Z. `skip` gets the centre of
-- a plate in the space of `at` and leaves out what nobody can see, `grate` makes it a vent.
function Paving.lay(
	parent: Instance,
	at: CFrame,
	width: number,
	length: number,
	style: Style,
	seed: number,
	skip: ((x: number, z: number) -> boolean)?,
	grate: ((x: number, z: number) -> boolean)?,
	grates: Instance? -- holds the vents instead of `parent`
)
	local random = Random.new(seed)
	local total = 0
	for _, entry in style.mix do
		total += entry.weight
	end
	local columns = math.max(1, math.round(width / style.tile))
	local rows = math.max(1, math.round(length / style.tile))
	local stepX, stepZ = width / columns, length / rows
	local plateWidth, plateLength = stepX - GAP, stepZ - GAP
	local size = Vector3.new(plateWidth, style.depth, plateLength)

	for row = 1, rows do
		-- Both halves of a row are mirrored: that looks designed instead of patched.
		local drawn: { { pick: number, shade: number, special: number } } = {}
		for column = 1, math.ceil(columns / 2) do
			drawn[column] = {
				pick = random:NextNumber(0, total),
				shade = random:NextNumber(-0.14, 0.14),
				special = random:NextNumber(),
			}
		end
		for column = 1, columns do
			local x, z = -width / 2 + (column - 0.5) * stepX, (row - 0.5) * stepZ
			local plate = drawn[math.min(column, columns + 1 - column)]
			local pick, shade, special = plate.pick, plate.shade, plate.special
			if skip and skip(x, z) then
				continue
			end
			local top = at * CFrame.new(x, 0, z)
			if style.glow and (special < style.vents or (grate and grate(x, z))) then
				vent(grates or parent, top, plateWidth, style.depth, plateLength, style.glow)
				continue
			end
			local chosen = style.mix[1]
			for _, entry in style.mix do
				chosen = entry
				pick -= entry.weight
				if pick <= 0 then
					break
				end
			end
			local color = if shade < 0
				then chosen.color:Lerp(Color3.new(), -shade)
				else chosen.color:Lerp(Color3.new(1, 1, 1), shade * 0.6)
			local middle = top * CFrame.new(0, -style.depth / 2, 0)
			Kit.part(parent, size, middle, color, chosen.material).CastShadow = false
			if style.bolts and chosen.material == DIAMOND then
				for _, sideX in { -1, 1 } do
					for _, sideZ in { -1, 1 } do
						local corner = Vector3.new(
							sideX * (plateWidth / 2 - 0.5),
							0.02,
							sideZ * (plateLength / 2 - 0.5)
						)
						bolt(parent, top * corner)
					end
				end
			end
		end
	end
end

-- The same style with another light in the vents.
function Paving.glowing(style: Style, glow: Color3): Style
	local copy = table.clone(style)
	copy.glow = glow
	return copy
end

return Paving
