--!strict
-- Statues and ruins of the pyramid planet: the sphinx, stone heads in the sand, the jackals in
-- front of the great pyramid and the broken temple. All of them look along -Z of their frame.

local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)

local DesertStatues = {}

local SANDSTONE = DesertShapes.SANDSTONE
local PALE = DesertShapes.PALE
local TERRACOTTA = DesertShapes.TERRACOTTA
local GOLD = DesertShapes.GOLD
local TURQUOISE = DesertShapes.TURQUOISE
local LAPIS = Color3.fromRGB(38, 92, 176)
local NIGHT = Color3.fromRGB(52, 46, 70)

local STONE = Enum.Material.Sandstone
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local part, ghost = Kit.part, DesertShapes.ghost

-- Head of a pharaoh with a striped headcloth; `frame` is the middle of the chin, `s` its scale.
local function pharaoh(root: Instance, frame: CFrame, s: number)
	local function block(
		x: number,
		y: number,
		z: number,
		at: CFrame,
		tint: Color3,
		m: Enum.Material?
	)
		return part(root, Vector3.new(x, y, z) * s, frame * at, tint, m or STONE)
	end
	local function at(x: number, y: number, z: number): CFrame
		return CFrame.new(Vector3.new(x, y, z) * s)
	end
	block(9, 11, 9, at(0, 5.5, 0), PALE)
	block(12.4, 4.4, 11, at(0, 12.4, 1), LAPIS)
	block(10, 2, 9, at(0, 15.2, 1.4), GOLD, STEEL)
	block(12, 14, 5, at(0, 5, 4), LAPIS)
	-- The cloth gets wider towards the shoulders.
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			local tint = if i % 2 == 0 then GOLD else LAPIS
			local width = 2.2 + i * 0.5
			ghost(block(width, 2.6, 6, at(side * (4.6 + width / 2), 9.2 - i * 2.5, 1.2), tint))
		end
		ghost(block(2.4, 0.9, 0.5, at(side * 2.2, 7.4, -4.6), TURQUOISE, NEON))
		ghost(block(3, 0.5, 0.6, at(side * 2.2, 8.7, -4.6), NIGHT))
	end
	ghost(block(1.7, 3.4, 1.7, at(0, 5.6, -4.9), SANDSTONE))
	ghost(block(3.6, 0.7, 0.6, at(0, 2.7, -4.6), TERRACOTTA))
	ghost(block(1.8, 5, 1.8, at(0, -1.8, -3.8), GOLD, STEEL))
	-- Cobra on the forehead.
	ghost(block(1.3, 3.6, 1.3, at(0, 13.6, -5), GOLD, STEEL))
	ghost(block(0.9, 0.9, 0.5, at(0, 14.6, -5.8), TURQUOISE, NEON))
end

function DesertStatues.sphinx(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "desert_sphinx", frame)
	local function block(size: Vector3, x: number, y: number, z: number, tint: Color3): Part
		return part(root, size, frame * CFrame.new(x, y, z), tint, STONE)
	end
	block(Vector3.new(28, 2, 64), 0, 1, 0, TERRACOTTA)
	local seam = Vector3.new(28.2, 0.4, 64.2)
	ghost(part(root, seam, frame * CFrame.new(0, 1.5, 0), TURQUOISE, NEON))
	block(Vector3.new(18, 13, 40), 0, 8.5, 9, SANDSTONE)
	block(Vector3.new(15, 3, 36), 0, 16.2, 10, PALE)
	block(Vector3.new(17, 19, 9), 0, 11.5, -13, SANDSTONE)
	block(Vector3.new(12, 4, 9), 0, 22, -11, PALE)
	for _, side in { -1, 1 } do
		block(Vector3.new(5.6, 5, 24), side * 7.4, 4.5, -19, PALE)
		for toe = -1, 1 do
			local claw = block(Vector3.new(1.4, 1.8, 1.6), side * 7.4 + toe * 1.8, 2.9, -31.2, GOLD)
			ghost(claw)
		end
		local thigh = frame * CFrame.new(side * 9, 8, 20) * CFrame.Angles(math.rad(12), 0, 0)
		Kit.ellipsoid(root, Vector3.new(8, 14, 20), thigh, SANDSTONE, STONE)
		block(Vector3.new(4.6, 4, 15), side * 11, 4, 19, PALE)
	end
	-- Broad collar.
	for i = 0, 2 do
		local tint = if i == 1 then TURQUOISE else GOLD
		local band = Vector3.new(15 - i * 2.4, 1.3, 0.8)
		local at = frame * CFrame.new(0, 19 - i * 2.2, -17.6)
		ghost(part(root, band, at, tint, if i == 1 then NEON else STEEL))
	end
	-- Weathered courses along the body.
	for i = 1, 3 do
		ghost(block(Vector3.new(18.5, 0.6, 40.5), 0, 3 + i * 3.4, 9, TERRACOTTA))
	end
	Kit.beam(
		root,
		frame * Vector3.new(6, 6, 29),
		frame * Vector3.new(11, 3.4, 12),
		1.8,
		PALE,
		STONE
	)
	pharaoh(root, frame * CFrame.new(0, 24, -13), 1.1)
	local heart = ghost(part(root, Vector3.one, frame * CFrame.new(0, 12, -22), TURQUOISE, NEON))
	heart.Transparency = 1
	Kit.light(heart, TURQUOISE, 34, 1.5)
end

-- A giant statue sank into the sand, only its tilted head is left.
function DesertStatues.head(parent: Instance, frame: CFrame, height: number, sand: Color3)
	local s = height / 19
	local root = Kit.look(parent, "desert_head", frame, Vector3.one * s)
	local tilt = CFrame.Angles(math.rad(-12), 0, math.rad(11))
	pharaoh(root, frame * CFrame.new(0, 2.4 * s, 0) * tilt, s)
	for i = 1, 3 do
		local size = Vector3.new(17 - i * 2, 4.5 - i * 0.6, 12) * s
		local at = frame * CFrame.Angles(0, i * 2.1, 0) * CFrame.new(0, 0, 2.4 * s)
		ghost(Kit.ellipsoid(root, size, at, sand, Enum.Material.Sand))
	end
end

-- Sitting jackal of dark stone on a pedestal.
function DesertStatues.guardian(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "desert_guardian", frame)
	local function block(size: Vector3, x: number, y: number, z: number, tint: Color3): Part
		return part(root, size, frame * CFrame.new(x, y, z), tint, Enum.Material.Slate)
	end
	part(root, Vector3.new(13, 4, 13), frame * CFrame.new(0, 2, 0), PALE, STONE)
	ghost(part(root, Vector3.new(13.2, 0.5, 13.2), frame * CFrame.new(0, 3.3, 0), TURQUOISE, NEON))
	local back = frame * CFrame.new(0, 11.5, 1) * CFrame.Angles(math.rad(10), 0, 0)
	part(root, Vector3.new(7, 16, 6), back, NIGHT, Enum.Material.Slate)
	block(Vector3.new(6, 4, 5), 0, 20.5, -1, NIGHT)
	block(Vector3.new(5.4, 5.4, 6), 0, 25, -1.4, NIGHT)
	block(Vector3.new(2.6, 2.6, 5), 0, 24, -6.4, NIGHT)
	ghost(block(Vector3.new(1.4, 1, 0.8), 0, 25, -9, GOLD))
	for _, side in { -1, 1 } do
		block(Vector3.new(2.2, 13, 2.4), side * 2.5, 10.5, -4.2, NIGHT)
		block(Vector3.new(2.6, 1.8, 4), side * 2.5, 4.9, -4.8, GOLD)
		block(Vector3.new(3, 6, 8), side * 4.4, 7, 2, NIGHT)
		local ear = frame * CFrame.new(side * 1.7, 27.4, -0.4) * CFrame.Angles(0, 0, side * -0.12)
		DesertShapes.pyramid(root, ear, 2.4, 8, NIGHT, Enum.Material.Slate)
		local eye = frame * CFrame.new(side * 1.5, 26, -4.5)
		ghost(part(root, Vector3.new(1.3, 0.7, 0.4), eye, TURQUOISE, NEON))
	end
	ghost(part(root, Vector3.new(7.4, 1.6, 6.6), frame * CFrame.new(0, 19, -0.4), GOLD, STEEL))
end

-- The roof is gone at the back, and so are some of the columns.
function DesertStatues.temple(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "desert_temple", frame, Vector3.new(1, height / 30, 1))
	part(root, Vector3.new(46, 1.2, 52), frame * CFrame.new(0, 0.6, 0), TERRACOTTA, STONE)
	part(root, Vector3.new(42, 1.2, 48), frame * CFrame.new(0, 1.8, 0), PALE, STONE)
	ghost(part(root, Vector3.new(4, 0.1, 40), frame * CFrame.new(0, 2.45, -3), TURQUOISE, NEON))
	local broken = { [4] = 0.45, [9] = 0.3, [10] = 0.62 }
	local column = height - 8
	local index = 0
	for _, side in { -1, 1 } do
		for i = 0, 4 do
			index += 1
			local foot = frame * Vector3.new(side * 16, 2.4, -19 + i * 9.5)
			local share = broken[index]
			DesertShapes.column(root, foot, column * (share or 1), share ~= nil)
		end
		-- Beam on the columns that still stand.
		local length = if side < 0 then 26 else 24
		local beam = frame * CFrame.new(side * 16, column + 6.3, -21.5 + length / 2)
		part(root, Vector3.new(6, 2.6, length), beam, SANDSTONE, STONE)
		ghost(part(root, Vector3.new(6.3, 0.5, length + 0.2), beam, TURQUOISE, NEON))
	end
	-- Front with a gable and a sun in it.
	local top = column + 7.6
	part(root, Vector3.new(40, 3, 7), frame * CFrame.new(0, top + 1.5, -19), PALE, STONE)
	for _, side in { -1, 1 } do
		-- A wedge gets higher towards its back, which must point to the middle.
		local half = frame
			* CFrame.new(side * 10, top + 6.5, -19)
			* CFrame.Angles(0, -side * math.pi / 2, 0)
		Kit.wedge(root, Vector3.new(6, 7, 20), half, SANDSTONE, STONE)
	end
	local sun = frame * CFrame.new(0, top + 5, -22.2) * CFrame.Angles(0, math.pi / 2, 0)
	ghost(Kit.tube(root, 0.6, 2.4, sun, GOLD, NEON))
	-- Back wall with a door that glows.
	part(root, Vector3.new(26, 14, 3), frame * CFrame.new(0, 9.4, 21), SANDSTONE, STONE)
	part(root, Vector3.new(12, 5, 3), frame * CFrame.new(-6, 18.9, 21), SANDSTONE, STONE)
	local door = ghost(
		part(root, Vector3.new(7, 10, 0.4), frame * CFrame.new(0, 7.4, 19.3), TURQUOISE, NEON)
	)
	door.Transparency = 0.25
	Kit.light(door, TURQUOISE, 32, 1.6)
	for i = -1, 1, 2 do
		DesertShapes.glyphs(root, frame * CFrame.new(i * 8, 5, 19.4), 4, 3, 2.6)
	end
	-- Two stone cats keep watch.
	for _, side in { -1, 1 } do
		part(root, Vector3.new(4, 9, 5), frame * CFrame.new(side * 7, 6.8, -22), NIGHT, STONE)
	end
	-- Fallen drums.
	for i, spot in { Vector3.new(8, 4, 12), Vector3.new(-7, 4, 8), Vector3.new(6, 4, 1) } do
		local lying = frame * CFrame.new(spot) * CFrame.Angles(0, i * 1.3, 0)
		Kit.tube(root, 5, 1.7, lying, if i == 2 then TERRACOTTA else SANDSTONE, STONE)
	end
end

return DesertStatues
