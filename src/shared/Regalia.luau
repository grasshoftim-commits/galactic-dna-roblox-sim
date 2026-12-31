--!strict
-- What an ultra creature wears: a large fan behind the back in the style of the planet its body comes
-- from, and two big pieces hovering at its sides in the style of the other parent. The slots take the
-- colours of the parents, see CreatureModel.

local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

type Style = {
	spokes: number, -- of the fan
	grow: number, -- of the fan, slim shapes have to be larger
	-- One spoke that points along +Y, `side` is -1 on the left, 0 in the middle and 1 on the right.
	spoke: (index: number, side: number) -> { BodyPart },
	-- Joins two neighbours of the fan.
	link: { slot: string, width: number, depth: number }?,
	floater: { BodyPart },
}

local V = Vector3.new
local SPREAD = math.rad(80) -- outermost spokes, seen from the top
local LEAN = CFrame.Angles(math.rad(14), 0, 0) -- backwards

local function turned(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end

-- Block from one point to another one in the plane of the fan.
local function bar(from: Vector3, to: Vector3, width: number, depth: number, slot: string): BodyPart
	local way = to - from
	local turn = CFrame.Angles(0, 0, -math.atan2(way.X, way.Y))
	return { "Block", V(width, way.Magnitude, depth), (from + to) / 2, slot, turn }
end

local STYLES: { [string]: Style } = {
	-- Horns of black rock with lava in their joints, burning at the tips.
	magma = {
		spokes = 5,
		grow = 1.45,
		spoke = function(index, side)
			local bend = side * 26
			local knee = V(0, 2.1, 0)
			local upper = CFrame.new(knee) * turned(0, 0, bend)
			local tip = upper * CFrame.new(0, 1.7, 0) * turned(0, 0, bend)
			return {
				{ "Block", V(1.3, 2.3, 1.2), V(0, 0.9, 0), "dark", turned(0, 12, 0) },
				{ "Block", V(0.45, 1.7, 1.45), V(0, 0.9, 0), "lava", turned(0, 12, 0) },
				{ "Block", V(1.15, 0.45, 1.05), knee, "lava", turned(0, 0, bend / 2) },
				{ "Block", V(0.9, 1.7, 0.85), upper * V(0, 0.9, 0), "dark", upper.Rotation },
				{
					"Block",
					V(0.5, 1.3, 0.5),
					tip * V(0, 0.5, 0),
					if index % 2 == 1 then "flame" else "lava",
					tip.Rotation,
				},
			}
		end,
		floater = {
			{ "Block", V(1.9, 1.5, 1.7), V(0, 0, 0), "dark2", turned(20, 35, 10) },
			{ "Block", V(1.3, 1.9, 1.3), V(0.1, 0, 0), "lava2", turned(-15, 10, 30) },
			{ "Block", V(0.9, 0.8, 0.9), V(-0.7, 0.8, 0.4), "dark2", turned(40, 0, 25) },
		},
	},
	-- Lightning bolts that shoot out of steel sockets.
	electro = {
		spokes = 5,
		grow = 1.4,
		spoke = function(_, side)
			local flip = if side < 0 then -1 else 1
			local a, b = V(0, 0.4, 0), V(0.75 * flip, 2, 0)
			local c, d = V(-0.45 * flip, 1.8, 0), V(0.35 * flip, 4.4, 0)
			return {
				{ "Block", V(1.5, 0.7, 1.3), V(0, 0, 0), "steel" },
				bar(a, b, 0.75, 0.5, "accent"),
				bar(b, c, 0.5, 0.5, "accent"),
				bar(c, d, 0.5, 0.42, "accent"),
			}
		end,
		link = { slot = "steel", width = 0.35, depth = 0.35 },
		floater = {
			{ "Block", V(1.3, 1.3, 1.3), V(0, 0, 0), "accent2", turned(45, 0, 35) },
			bar(V(-1.4, -1.4, 0), V(1.4, -1.4, 0), 0.4, 0.5, "steel"),
			bar(V(1.4, -1.4, 0), V(1.4, 1.4, 0), 0.4, 0.5, "steel"),
			bar(V(1.4, 1.4, 0), V(-1.4, 1.4, 0), 0.4, 0.5, "steel"),
			bar(V(-1.4, 1.4, 0), V(-1.4, -1.4, 0), 0.4, 0.5, "steel"),
		},
	},
	-- Fan of ice crystals with a glowing core, long and short ones in turn.
	ice = {
		spokes = 7,
		grow = 1.1,
		spoke = function(index)
			local long = if index % 2 == 0 then 3.6 else 2.4
			return {
				{ "Block", V(1, long, 1), V(0, long / 2 - 0.4, 0), "crystal", turned(0, 45, 0) },
				{ "Block", V(0.55, long + 1, 0.55), V(0, long / 2, 0), "accent", turned(0, 45, 0) },
				{ "Block", V(0.6, 1.6, 0.6), V(0.7, 0.5, 0.1), "crystal", turned(0, 30, -28) },
			}
		end,
		floater = {
			{ "Block", V(1.2, 2.1, 1.2), V(0, 0, 0), "crystal2", turned(0, 45, 12) },
			{ "Block", V(0.65, 3.2, 0.65), V(0, 0, 0), "accent2", turned(0, 45, 12) },
			{ "Block", V(0.6, 1.2, 0.6), V(0.9, -0.3, 0), "crystal2", turned(0, 20, -20) },
		},
	},
	-- Sun disc of a pharaoh: golden rays with a jewel at every root.
	desert = {
		spokes = 7,
		grow = 1.1,
		spoke = function(index)
			local long = if index % 2 == 0 then 3 else 1.9
			return {
				{ "Block", V(0.95, long, 0.4), V(0, long / 2, 0), "metal" },
				{ "Block", V(0.5, 1.1, 0.35), V(0, long + 0.35, 0), "metal", turned(0, 0, 45) },
				{ "Block", V(0.75, 0.75, 0.75), V(0, 0.1, -0.1), "accent", turned(0, 0, 45) },
			}
		end,
		link = { slot = "metal", width = 0.8, depth = 0.45 },
		floater = {
			{ "Block", V(2.3, 0.55, 2.3), V(0, -0.8, 0), "metal" },
			{ "Block", V(1.6, 0.55, 1.6), V(0, -0.25, 0), "metal" },
			{ "Block", V(0.95, 0.55, 0.95), V(0, 0.3, 0), "metal" },
			{ "Block", V(0.6, 0.6, 0.6), V(0, 1.1, 0), "accent2", turned(45, 0, 35) },
		},
	},
	-- Huge leaves with a glowing rib, a blossom sits at every second root.
	jungle = {
		spokes = 7,
		grow = 1.2,
		spoke = function(index)
			local long = if index % 2 == 0 then 3.4 else 2.5
			local parts: { BodyPart } = {
				{ "Block", V(0.55, 1.4, 0.4), V(0, 0.3, 0), "dark" },
				{ "Block", V(1.15, 1.15, 0.3), V(0, long * 0.42, 0), "skin", turned(0, 0, 45) },
				{ "Block", V(1.45, 1.45, 0.3), V(0, long * 0.66, 0), "skin", turned(0, 0, 45) },
				{ "Block", V(0.8, 0.8, 0.3), V(0, long, 0), "accent", turned(0, 0, 45) },
				{ "Block", V(0.28, long, 0.45), V(0, long / 2, 0), "accent" },
			}
			if index % 2 == 1 then
				table.insert(parts, { "Block", V(1, 1, 0.6), V(0, 0.1, -0.2), "flame" })
				table.insert(
					parts,
					{ "Block", V(1, 1, 0.55), V(0, 0.1, -0.2), "accent", turned(0, 0, 45) }
				)
			end
			return parts
		end,
		floater = {
			{ "Block", V(1.5, 1.5, 1.5), V(0, 0, 0), "accent2", turned(45, 0, 35) },
			{ "Block", V(2.9, 0.35, 0.9), V(0, -0.7, 0), "dark2", turned(0, 30, 0) },
			{ "Block", V(2.9, 0.35, 0.9), V(0, -0.7, 0), "dark2", turned(0, 90, 0) },
			{ "Block", V(2.9, 0.35, 0.9), V(0, -0.7, 0), "dark2", turned(0, 150, 0) },
		},
	},
	-- Ribs of a giant that bend outwards and end in glowing claws.
	dino = {
		spokes = 6,
		grow = 1.35,
		spoke = function(_, side)
			local bend = side * -24
			local upper = CFrame.new(0, 1.8, 0) * turned(0, 0, bend)
			local tip = upper * CFrame.new(0, 1.5, 0) * turned(0, 0, bend)
			return {
				{ "Block", V(1.5, 0.8, 1.2), V(0, 0, 0), "dark", turned(0, 0, 45) },
				{ "Block", V(0.85, 2, 0.8), V(0, 0.9, 0), "bone" },
				{ "Block", V(1.1, 0.5, 1), V(0, 1.8, 0), "bone", turned(0, 0, bend / 2) },
				{ "Block", V(0.7, 1.6, 0.65), upper * V(0, 0.8, 0), "bone", upper.Rotation },
				{ "Block", V(0.45, 1.4, 0.45), tip * V(0, 0.6, 0), "flame", tip.Rotation },
			}
		end,
		link = { slot = "dark", width = 0.5, depth = 0.5 },
		floater = {
			{ "Block", V(1.7, 1.7, 1.7), V(0, 0, 0), "dark2", turned(30, 20, 40) },
			{ "Block", V(1.35, 1.35, 2.1), V(0, 0, 0), "lava2", turned(30, 20, 40) },
			{ "Block", V(0.6, 0.6, 1.5), V(0.3, 0.6, 1.5), "lava2", turned(-20, 10, 0) },
		},
	},
	-- Haunted fence: crooked bones with green candle flames, carved pumpkins hover beside it.
	horror = {
		spokes = 7,
		grow = 1.2,
		spoke = function(index)
			local bend = if index % 2 == 0 then 22 else -22
			local tip = CFrame.new(0, 1.7, 0) * turned(0, 0, bend)
			return {
				{ "Block", V(1.1, 0.7, 0.9), V(0, 0, 0), "dark", turned(0, 0, 45) },
				{ "Block", V(0.6, 1.8, 0.55), V(0, 0.9, 0), "bone" },
				{ "Block", V(1.2, 0.4, 0.6), V(0, 1.75, 0), "bone", turned(0, 0, bend) },
				{ "Block", V(0.7, 1.2, 0.65), tip * V(0, 0.7, 0), "bone", tip.Rotation },
				{
					"Block",
					V(0.6, 0.6, 0.6),
					tip * V(0, 1.55, 0),
					"flame",
					tip.Rotation * turned(0, 0, 45),
				},
				{ "Block", V(0.3, 1, 0.3), tip * V(0, 2, 0), "flame", tip.Rotation },
			}
		end,
		link = { slot = "dark", width = 0.45, depth = 0.45 },
		floater = {
			{ "Block", V(1.9, 1.4, 1.5), V(0, 0, 0), "main2" },
			{ "Block", V(1.4, 1.6, 1.9), V(0, 0, 0), "dark2" },
			{ "Block", V(0.4, 0.7, 0.4), V(0.1, 1, 0), "dark2", turned(0, 0, -20) },
			{ "Block", V(0.4, 0.4, 0.2), V(-0.42, 0.25, -0.95), "accent2", turned(0, 0, 45) },
			{ "Block", V(0.4, 0.4, 0.2), V(0.42, 0.25, -0.95), "accent2", turned(0, 0, 45) },
			{ "Block", V(1, 0.25, 0.2), V(0, -0.4, -0.95), "accent2" },
		},
	},
	-- Fan of swords with glowing blades, shields hover beside it.
	medieval = {
		spokes = 7,
		grow = 1.15,
		spoke = function(index)
			local long = if index % 2 == 0 then 3.4 else 2.5
			return {
				{ "Block", V(0.4, 0.9, 0.4), V(0, -0.2, 0), "dark" },
				{ "Block", V(1.5, 0.4, 0.5), V(0, 0.4, 0), "metal" },
				{ "Block", V(0.7, long, 0.25), V(0, 0.5 + long / 2, 0), "steel" },
				{ "Block", V(0.5, 0.5, 0.25), V(0, 0.5 + long, 0), "steel", turned(0, 0, 45) },
				{ "Block", V(0.26, long * 0.85, 0.36), V(0, 0.5 + long / 2, 0), "accent" },
			}
		end,
		link = { slot = "dark", width = 0.6, depth = 0.4 },
		floater = {
			{ "Block", V(2.3, 1.5, 0.45), V(0, 0.6, 0), "metal" },
			{ "Block", V(1.63, 1.63, 0.45), V(0, -0.15, 0), "metal", turned(0, 0, 45) },
			{ "Block", V(1.9, 1.2, 0.6), V(0, 0.6, 0), "dark2" },
			{ "Block", V(1.3, 1.3, 0.6), V(0, -0.15, 0), "dark2", turned(0, 0, 45) },
			{ "Block", V(0.35, 2, 0.75), V(0, 0.2, 0), "accent2" },
			{ "Block", V(1.5, 0.35, 0.75), V(0, 0.55, 0), "accent2" },
		},
	},
	-- Marble columns with golden capitals and flashes of lightning between them.
	olympus = {
		spokes = 5,
		grow = 1.3,
		spoke = function(index, side)
			local flip = if side < 0 then -1 else 1
			local parts: { BodyPart } = {
				{ "Block", V(1.3, 0.4, 1.1), V(0, 0, 0), "metal" },
				{ "Block", V(0.85, 2.5, 0.8), V(0, 1.4, 0), "bone" },
				{ "Block", V(0.25, 2.3, 0.95), V(0, 1.4, 0), "metal" },
				{ "Block", V(1.5, 0.45, 1.1), V(0, 2.8, 0), "metal" },
			}
			if index % 2 == 1 then
				table.insert(
					parts,
					{ "Block", V(0.9, 0.9, 0.7), V(0, 3.6, 0), "flame", turned(0, 0, 45) }
				)
			else
				table.insert(parts, bar(V(0, 3, 0), V(0.6 * flip, 3.9, 0), 0.5, 0.4, "accent"))
				table.insert(
					parts,
					bar(V(0.6 * flip, 3.9, 0), V(-0.3 * flip, 3.8, 0), 0.4, 0.4, "accent")
				)
				table.insert(
					parts,
					bar(V(-0.3 * flip, 3.8, 0), V(0.3 * flip, 5.2, 0), 0.4, 0.35, "accent")
				)
			end
			return parts
		end,
		link = { slot = "metal", width = 0.45, depth = 0.45 },
		floater = {
			{ "Block", V(2.6, 0.4, 1.8), V(0, -1, 0), "bone" },
			{ "Block", V(0.5, 1.4, 0.5), V(-0.85, -0.1, 0), "bone" },
			{ "Block", V(0.5, 1.4, 0.5), V(0.85, -0.1, 0), "bone" },
			{ "Block", V(0.8, 0.8, 0.8), V(0, -0.2, 0), "accent2", turned(45, 0, 35) },
			{ "Block", V(2.6, 0.4, 1.8), V(0, 0.75, 0), "metal" },
			bar(V(-1.3, 0.95, 0), V(0, 1.7, 0), 0.4, 1.5, "metal"),
			bar(V(1.3, 0.95, 0), V(0, 1.7, 0), 0.4, 1.5, "metal"),
		},
	},
	-- Claws of darkness that close around a violet glow; every second one has burst.
	shadow = {
		spokes = 7,
		grow = 1.25,
		spoke = function(index, side)
			local bend = side * -30
			local upper = CFrame.new(0, 1.9, 0) * turned(0, 0, bend)
			local tip = upper * CFrame.new(0, 1.7, 0) * turned(0, 0, bend)
			local gap = if index % 2 == 0 then 0.6 else 0
			return {
				{ "Block", V(1, 1, 1), V(0, 0, 0), "accent", turned(45, 0, 35) },
				{ "Block", V(0.95, 2, 0.8), V(0, 0.95, 0), "dark" },
				{ "Block", V(0.3, 1.6, 0.95), V(0, 0.95, 0), "accent" },
				{ "Block", V(0.75, 1.7, 0.65), upper * V(0, 0.8 + gap, 0), "dark", upper.Rotation },
				{ "Block", V(0.4, 1.2, 0.4), tip * V(0, 0.5 + gap, 0), "accent", tip.Rotation },
			}
		end,
		floater = {
			{ "Block", V(1.1, 1.1, 1.1), V(0, 0, 0), "accent2", turned(45, 0, 35) },
			{ "Block", V(0.7, 2.4, 0.5), V(-1, 0.2, 0), "dark2", turned(0, 0, 14) },
			{ "Block", V(0.7, 1.9, 0.5), V(1, -0.2, 0), "dark2", turned(0, 0, 18) },
			{ "Block", V(1.7, 0.5, 0.5), V(0.1, -1.5, 0), "dark2", turned(0, 0, -12) },
			{ "Block", V(1.2, 0.5, 0.5), V(0, 1.6, 0), "dark2", turned(0, 0, 10) },
		},
	},
}

local Regalia = {}

local function place(
	body: { BodyPart },
	parts: { BodyPart },
	frame: CFrame,
	scale: number,
	motion: string?
)
	for _, part in parts do
		local turn = part[5] :: CFrame? or CFrame.identity
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			frame * ((part[3] :: Vector3) * scale),
			part[4],
			frame.Rotation * turn,
			motion,
			if motion then Vector3.zero else nil,
		})
	end
end

-- `size` is that of the body, `own` and `other` are the planets of the parents.
function Regalia.add(body: { BodyPart }, size: Vector3, own: string, other: string)
	local style = STYLES[own] or STYLES.magma
	local scale = (size.X + size.Y + size.Z) / 30
	-- Wide wings do not count, the fan belongs to the trunk.
	local wide = math.min(size.X * 0.5, size.Y * 0.62)
	local high = size.Y * 0.46
	local behind = size.Z * 0.14
	local last: Vector3? = nil
	for index = 1, style.spokes do
		local share = (index - 1) / (style.spokes - 1) * 2 - 1
		local angle = share * SPREAD
		local root = V(math.sin(angle) * wide, math.cos(angle) * high, behind)
		local frame = CFrame.new(root) * CFrame.Angles(0, 0, -angle) * LEAN
		place(body, style.spoke(index, math.sign(share)), frame, scale * style.grow)
		local link = style.link
		if link and last then
			table.insert(body, bar(last, root, link.width * scale, link.depth * scale, link.slot))
		end
		last = root
	end

	local floater = (STYLES[other] or style).floater
	-- They go up and down like wings, so that they never cover the face.
	local reach = size.X / 2 + 1.6 * scale
	for _, side in { -1, 1 } do
		local frame = CFrame.new(side * reach, size.Y * 0.2, behind)
			* CFrame.Angles(0, side * 0.3, 0)
		place(body, floater, frame, scale * 0.85, if side < 0 then "wingL" else "wingR")
	end
end

return Regalia
