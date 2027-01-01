--!strict
-- The giant of the electric planet: a Tesla coil more than 220 studs high opposite the rockets,
-- with a stepped base, copper windings, struts, a huge ring and a glowing ball on top.
-- Clients draw its arcs and the energy rings around the mast, see StormFx; on them it is a robot with
-- a coil for a body and the ring for a hat.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Kit = require(script.Parent.Kit)
local TeslaCoil = require(script.Parent.TeslaCoil)

local ElectroGiant = {}

local IRON = Color3.fromRGB(70, 78, 104)
local COPPER = Color3.fromRGB(214, 122, 62)
local BRASS = Color3.fromRGB(226, 176, 84)
local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local PORCELAIN = Color3.fromRGB(226, 230, 240)
local STEEL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate
local NEON = Enum.Material.Neon

local FOOT = ElectroMap.ORIGIN + ElectroMap.GIANT.at
local HEAD = ElectroMap.GIANT_HEAD
local MAST_BOTTOM, MAST_TOP = 18, HEAD.y

local disc, beam = Kit.disc, Kit.beam

local function ghost(p: BasePart): BasePart
	p.CanCollide = false
	p.CanQuery = false
	p.CastShadow = false
	return p
end

local function up(y: number): Vector3
	return FOOT + Vector3.new(0, y, 0)
end

-- Point around the mast; `turn` counts full turns, 0 is away from the landing zone.
local function around(turn: number, reach: number, y: number): Vector3
	return CFrame.new(FOOT) * CFrame.Angles(0, turn * math.pi * 2, 0) * Vector3.new(0, y, -reach)
end

-- Smooth ring of cylinders that lie along its circle.
local function torus(root: Instance, y: number, radius: number, thick: number, pieces: number)
	local length = 2 * (radius + thick / 2) * math.tan(math.pi / pieces) + 0.1
	for i = 1, pieces do
		local at = CFrame.new(up(y))
			* CFrame.Angles(0, i / pieces * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
		local piece = Kit.part(root, Vector3.new(length, thick, thick), at, PORCELAIN, STEEL)
		piece.Shape = Enum.PartType.Cylinder
		piece.Reflectance = 0.25
		piece.CanCollide = false
	end
end

local function buildBase(root: Instance)
	local radius = ElectroMap.GIANT.radius
	local steps = {
		{ share = 1, bottom = 0, height = 4, color = IRON, glow = ARC },
		{ share = 0.84, bottom = 4, height = 4, color = Kit.DARK, glow = VIOLET },
		{ share = 0.68, bottom = 8, height = 5, color = IRON, glow = ARC },
		{ share = 0.52, bottom = 13, height = 5, color = Kit.DARK, glow = VIOLET },
	}
	for index, step in steps do
		local wide = radius * step.share
		local middle = up(step.bottom + step.height / 2)
		disc(root, wide, step.height, middle, step.color, if index % 2 == 1 then PLATE else STEEL)
		ghost(disc(root, wide + 0.12, 0.8, up(step.bottom + step.height - 1.2), step.glow, NEON))
	end
	-- Flat primary winding, a cone of thick copper turns.
	for i = 0, 5 do
		ghost(disc(root, 20 - i * 1.4, 1.5, up(19.5 + i * 2.4), COPPER, STEEL))
	end
	-- Porcelain insulators that carry the struts, and glowing capacitors between them.
	for i = 1, 8 do
		for ring = 0, 3 do
			local at = around(i / 8, radius * 0.92, 4.8 + ring * 1.6)
			ghost(disc(root, 2.6 - ring * 0.35, 1.1, at, PORCELAIN))
		end
		local foot = around((i + 0.5) / 8, radius * 0.76, 8)
		disc(root, 2.4, 9, foot + Vector3.new(0, 4.5, 0), IRON, STEEL)
		ghost(
			disc(
				root,
				2.5,
				5,
				foot + Vector3.new(0, 5, 0),
				if i % 2 == 0 then VIOLET else ARC,
				NEON
			)
		)
		disc(root, 2.8, 1, foot + Vector3.new(0, 9.4, 0), BRASS, STEEL)
	end
end

local function buildMast(root: Instance)
	local length = MAST_TOP - MAST_BOTTOM
	disc(root, 8, length, up(MAST_BOTTOM + length / 2), Kit.DARK, STEEL)
	-- Copper windings, every fifth one glows.
	local turns = 27
	for i = 1, turns do
		local y = MAST_BOTTOM + 15 + (length - 22) * i / turns
		local lit = i % 5 == 0
		local tint = if not lit then COPPER elseif i % 10 == 0 then VIOLET else ARC
		ghost(disc(root, if lit then 10.6 else 10, 3.4, up(y), tint, if lit then NEON else STEEL))
	end

	-- Eight curved struts like buttresses, joined by rings.
	local radius = ElectroMap.GIANT.radius
	local knees = {
		{ reach = radius * 0.92, y = 11 },
		{ reach = 26, y = 52 },
		{ reach = 17, y = 100 },
		{ reach = 14, y = 150 },
		{ reach = 24, y = HEAD.y - 8 },
	}
	for i = 1, 8 do
		for index = 2, #knees do
			local a, b = knees[index - 1], knees[index]
			local from, to = around(i / 8, a.reach, a.y), around(i / 8, b.reach, b.y)
			beam(root, from, to, if index == 2 then 3.4 else 2.4, IRON, STEEL).CanCollide = false
			if index < 5 then
				local lit = index == 3
				local neighbour = around((i + 1) / 8, b.reach, b.y)
				ghost(
					beam(
						root,
						to,
						neighbour,
						1.3,
						if lit then ARC else BRASS,
						if lit then NEON else STEEL
					)
				)
			end
			if index == 2 or index == 3 then
				ghost(beam(root, from, around((i + 1) / 8, b.reach, b.y), 0.9, BRASS, STEEL))
			end
		end
	end
end

local function buildHead(root: Instance)
	local y, radius, thick = HEAD.y, HEAD.radius, HEAD.thick
	torus(root, y - 20, 20, 8, 18)
	disc(root, 20, 3, up(y - 20), IRON, STEEL).CanCollide = false
	torus(root, y, radius, thick, 28)
	disc(root, radius, thick * 0.5, up(y), Kit.DARK, STEEL).CanCollide = false
	-- Glowing line around the outside of the ring.
	Kit.ring(root, up(y), radius + thick / 2 + 0.2, 28, 1.2, 0.9, ARC, NEON)
	-- Pedestal of the ball.
	local ballY = ElectroMap.GIANT.height
	for i = 0, 2 do
		local tint = if i == 1 then COPPER else IRON
		disc(root, 15 - i * 4, 5, up(y + 6.5 + i * 5), tint, STEEL).CanCollide = false
		ghost(disc(root, 15.2 - i * 4, 0.8, up(y + 8 + i * 5), ARC, NEON))
	end
	for i = 1, 6 do
		local a, b = around(i / 6, 13, y + 9), around(i / 6, 16.5, ballY - 4)
		ghost(beam(root, a, b, 1.2, BRASS, STEEL))
		ghost(beam(root, b, around(i / 6, 14, ballY + 11), 0.9, BRASS, STEEL))
	end
	local ball = Kit.ellipsoid(root, Vector3.one * 24, CFrame.new(up(ballY)), ARC, NEON)
	ghost(ball)
	local halo = Kit.ellipsoid(root, Vector3.one * 31, CFrame.new(up(ballY)), VIOLET, NEON)
	halo.Transparency = 0.75
	ghost(halo)
	TeslaCoil.sparks(ball, 40, 5, 60)
	Kit.light(ball, ARC, 60, 5)
end

function ElectroGiant.build(parent: Instance)
	local model = Instance.new("Model")
	model.Name = "Giant"
	-- Must be there right after the landing, however far away it stands.
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	local front = CFrame.new(FOOT) * CFrame.Angles(0, math.pi, 0)
	local simple = Kit.look(model, "electro_giant", front)
	buildBase(simple)
	buildMast(simple)
	buildHead(simple)
	for i = 1, 4 do
		local lamp = ghost(disc(simple, 1, 0.4, around(i / 4, 27, 13.4), ARC, NEON))
		Kit.light(lamp, ARC, 60, 3)
	end
	model.Parent = parent
end

return ElectroGiant
