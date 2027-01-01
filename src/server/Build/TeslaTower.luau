--!strict
-- The big Tesla towers on the ridge around the lobby, in seven designs. The tip of every tower is
-- exactly `height` above its foot: there the clients attach the lightning, see LobbyFx.

local Kit = require(script.Parent.Kit)
local TeslaCoil = require(script.Parent.TeslaCoil)

type Site = {
	model: Model,
	at: CFrame, -- foot, looking to the middle of the island
	radius: number,
	height: number,
	glow: Color3,
}

local TeslaTower = {}

local IRON = Color3.fromRGB(98, 108, 146)
local COPPER = Color3.fromRGB(222, 128, 62)
local GOLD = Color3.fromRGB(240, 186, 74)
local SILVER = Color3.fromRGB(212, 220, 238)
local DARK = Kit.DARK
local STEEL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate
local NEON = Enum.Material.Neon

-- One light per design, so that neighbours differ from far away too.
local GLOWS = {
	Color3.fromRGB(90, 210, 255),
	Color3.fromRGB(255, 90, 200),
	Color3.fromRGB(90, 255, 190),
	Color3.fromRGB(165, 95, 255),
	Color3.fromRGB(70, 130, 255),
	Color3.fromRGB(255, 170, 60),
	Color3.fromRGB(190, 120, 255),
}

local function box(site: Site, size: Vector3, offset: CFrame, color: Color3): Part
	return Kit.part(site.model, size, site.at * offset, color, STEEL)
end

local function lit(site: Site, size: Vector3, offset: CFrame): Part
	return Kit.neon(site.model, size, site.at * offset, site.glow)
end

local function disc(site: Site, radius: number, height: number, y: number, color: Color3): Part
	return Kit.disc(site.model, radius, height, site.at * Vector3.new(0, y, 0), color, STEEL)
end

local function litDisc(site: Site, radius: number, height: number, y: number)
	local middle = site.at * Vector3.new(0, y, 0)
	local p = Kit.disc(site.model, radius, height, middle, site.glow, NEON)
	p.CanCollide = false
	p.CastShadow = false
end

local function bar(site: Site, a: Vector3, b: Vector3, thick: number, color: Color3, glows: boolean)
	local material = if glows then NEON else STEEL
	Kit.beam(site.model, site.at * a, site.at * b, thick, color, material)
end

local function tip(site: Site, size: number)
	local middle = site.at * CFrame.new(0, site.height, 0)
	local ball = Kit.ellipsoid(site.model, Vector3.one * size, middle, site.glow, NEON)
	ball.Name = "Tip"
	ball:SetAttribute("Keep", true)
	ball.CastShadow = false
	TeslaCoil.sparks(ball, 8, 1.4, 14)
	Kit.light(ball, site.glow, 56, 1.8)
end

-- Two square steps with a line of light between them.
local function squareBase(site: Site)
	local r = site.radius
	box(site, Vector3.new(r * 1.8, 2.4, r * 1.8), CFrame.new(0, 1.2, 0), IRON).Material = PLATE
	lit(site, Vector3.new(r * 1.5, 0.6, r * 1.5), CFrame.new(0, 2.7, 0))
	box(site, Vector3.new(r * 1.4, 2.4, r * 1.4), CFrame.new(0, 4.2, 0), DARK)
end

local function roundBase(site: Site)
	local r = site.radius
	disc(site, r, 2.4, 1.2, IRON).Material = PLATE
	litDisc(site, r * 0.84, 0.6, 2.7)
	disc(site, r * 0.76, 2.4, 4.2, DARK)
end

-- Ring of bars around `centre`; it lies in the plane of the X and Y axis.
local function hoop(
	site: Site,
	centre: CFrame,
	radius: number,
	pieces: number,
	thick: number,
	color: Color3,
	glows: boolean
)
	local width = 2 * math.pi * radius / pieces * 1.12
	for i = 1, pieces do
		local place = centre * CFrame.Angles(0, 0, i / pieces * math.pi * 2)
		local size = Vector3.new(width, thick, thick)
		local offset = place * CFrame.new(0, radius, 0)
		local p = if glows then lit(site, size, offset) else box(site, size, offset, color)
		p.CastShadow = false
	end
end

-- Classic coil with a copper winding and a fat ring.
local function toroid(site: Site)
	local r, h = site.radius, site.height
	roundBase(site)
	disc(site, r * 0.34, h - 8, 5 + (h - 8) / 2, IRON)
	local turns = 11
	for i = 1, turns do
		local y = 7 + (i - 0.5) * (h - 20) / turns
		if i % 4 == 0 then
			litDisc(site, r * 0.44, 2, y)
		else
			disc(site, r * 0.44, 2.4, y, COPPER)
		end
	end
	local flat = CFrame.new(0, h - 5, 0) * CFrame.Angles(math.rad(90), 0, 0)
	hoop(site, flat, r * 0.95, 14, r * 0.42, SILVER, false)
	disc(site, r * 0.9, 1.4, h - 5, IRON)
	tip(site, r * 0.6)
end

-- Two curved horns that bend towards each other around the ball.
local function horns(site: Site)
	local r, h = site.radius, site.height
	squareBase(site)
	local neck = h * 0.46
	box(site, Vector3.new(r * 0.7, neck - 5, r * 0.7), CFrame.new(0, 5 + (neck - 5) / 2, 0), DARK)
	for i = 1, 4 do
		local y = 5 + i * (neck - 5) / 5
		lit(site, Vector3.new(r * 0.76, 0.8, r * 0.76), CFrame.new(0, y, 0))
	end
	box(site, Vector3.new(r * 1.5, 4, r * 0.9), CFrame.new(0, neck, 0), IRON)
	local shape = {
		{ 0.55, 0 },
		{ 1.05, 0.14 },
		{ 1.3, 0.36 },
		{ 1.25, 0.6 },
		{ 0.98, 0.84 },
		{ 0.62, 1.06 },
	}
	for _, side in { -1, 1 } do
		for i = 2, #shape do
			local a, b = shape[i - 1], shape[i]
			local from = Vector3.new(side * a[1] * r, neck + a[2] * (h - neck), 0)
			local to = Vector3.new(side * b[1] * r, neck + b[2] * (h - neck), 0)
			local thick = r * (0.52 - i * 0.06)
			bar(site, from, to, thick, if i % 2 == 0 then SILVER else GOLD, false)
			if i == #shape then
				bar(
					site,
					to,
					to + Vector3.new(-side * r * 0.14, 2.4, 0),
					thick * 0.7,
					site.glow,
					true
				)
			end
		end
	end
	box(site, Vector3.new(r * 0.24, h - neck, r * 0.24), CFrame.new(0, (h + neck) / 2, 0), IRON)
	tip(site, r * 0.6)
end

-- Plates that get smaller towards the top, with light between them.
local function stack(site: Site)
	local r, h = site.radius, site.height
	roundBase(site)
	disc(site, r * 0.3, h - 5, 4 + (h - 5) / 2, IRON)
	local count = 7
	for i = 1, count do
		local share = (i - 1) / (count - 1)
		local y = 10 + share * (h - 17)
		local wide = r * (1.05 - share * 0.62)
		disc(site, wide, 2.2, y, if i % 2 == 0 then SILVER else DARK)
		litDisc(site, wide * 0.86, 1, y + 1.6)
	end
	tip(site, r * 0.5)
end

-- A giant crystal held by four claws.
local function crystal(site: Site)
	local r, h = site.radius, site.height
	squareBase(site)
	local pale = site.glow:Lerp(Color3.new(1, 1, 1), 0.45)
	-- Widest in the lower third, pointed at both ends.
	local shape = {
		{ 0.36, 0.1 },
		{ 0.72, 0.24 },
		{ 0.92, 0.4 },
		{ 0.72, 0.58 },
		{ 0.5, 0.75 },
		{ 0.26, 0.9 },
	}
	for i, step in shape do
		local tall = h * 0.2
		local place = CFrame.new(0, step[2] * h, 0) * CFrame.Angles(0, math.rad(45 + i * 9), 0)
		local size = Vector3.new(step[1] * r, tall, step[1] * r)
		if i % 2 == 0 then
			lit(site, size, place)
		else
			box(site, size, place, pale).Material = Enum.Material.SmoothPlastic
		end
	end
	for i = 1, 4 do
		local turn = CFrame.Angles(0, math.rad(45 + i * 90), 0)
		local a = turn * Vector3.new(0, 3, -r * 0.8)
		local b = turn * Vector3.new(0, h * 0.3, -r * 1.05)
		local c = turn * Vector3.new(0, h * 0.5, -r * 0.62)
		bar(site, a, b, r * 0.24, IRON, false)
		bar(site, b, c, r * 0.18, GOLD, false)
	end
	tip(site, r * 0.45)
end

-- Ball lightning locked up in a round cage.
local function cage(site: Site)
	local r, h = site.radius, site.height
	roundBase(site)
	local round = r * 1.05
	local neck = h - round
	for i = 1, 3 do
		local turn = CFrame.Angles(0, math.rad(i * 120), 0)
		local a = turn * Vector3.new(0, 4, -r * 0.62)
		local b = turn * Vector3.new(0, neck, -r * 0.2)
		bar(site, a, b, r * 0.24, IRON, false)
	end
	for i = 1, 4 do
		litDisc(site, r * (0.62 - i * 0.08), 0.9, 4 + i * (neck - 6) / 5)
	end
	disc(site, r * 0.5, 3, neck, DARK)
	local centre = CFrame.new(0, h, 0)
	for i = 0, 2 do
		hoop(site, centre * CFrame.Angles(0, math.rad(i * 60), 0), round, 12, 0.9, SILVER, false)
	end
	hoop(site, centre * CFrame.Angles(math.rad(90), 0, 0), round, 14, 1.2, GOLD, true)
	tip(site, r * 0.95)
end

-- Upright ring like a portal, the ball sits on top of it.
local function portal(site: Site)
	local r, h = site.radius, site.height
	squareBase(site)
	local round = r * 1.15
	local middle = h - round - 3
	for _, side in { -1, 1 } do
		local a = Vector3.new(side * r * 0.6, 4, 0)
		local b = Vector3.new(side * r * 0.35, middle - round, 0)
		bar(site, a, b, r * 0.3, IRON, false)
	end
	for i = 1, 4 do
		local y = 6 + i * (middle - round - 6) / 5
		box(site, Vector3.new(r * 1.1, 1.4, r * 0.5), CFrame.new(0, y, 0), COPPER)
	end
	hoop(site, CFrame.new(0, middle, 0), round, 16, r * 0.3, GOLD, false)
	hoop(site, CFrame.new(0, middle, 0), round * 0.8, 16, r * 0.1, site.glow, true)
	lit(site, Vector3.new(r * 0.16, round * 1.6, r * 0.16), CFrame.new(0, middle, 0))
	lit(site, Vector3.new(round * 1.6, r * 0.16, r * 0.16), CFrame.new(0, middle, 0))
	tip(site, r * 0.6)
end

-- Three prongs that lean to the ball between them.
local function trident(site: Site)
	local r, h = site.radius, site.height
	roundBase(site)
	local neck = h * 0.4
	disc(site, r * 0.42, neck - 5, 5 + (neck - 5) / 2, IRON)
	for i = 1, 3 do
		disc(site, r * 0.56, 1.8, 5 + i * (neck - 6) / 4, COPPER)
	end
	disc(site, r * 0.95, 2.6, neck, DARK)
	litDisc(site, r * 0.8, 0.8, neck + 1.6)
	for i = 1, 3 do
		local turn = CFrame.Angles(0, math.rad(i * 120), 0)
		local a = turn * Vector3.new(0, neck, -r * 0.75)
		local b = turn * Vector3.new(0, neck + (h - neck) * 0.6, -r * 1.1)
		local c = turn * Vector3.new(0, h + 4, -r * 0.6)
		bar(site, a, b, r * 0.3, SILVER, false)
		bar(site, b, c, r * 0.22, GOLD, false)
		bar(site, c, c + Vector3.new(0, 4, 0), r * 0.2, site.glow, true)
	end
	litDisc(site, r * 0.12, h - neck, (h + neck) / 2)
	tip(site, r * 0.65)
end

local DESIGNS = { toroid, horns, stack, crystal, cage, portal, trident }

function TeslaTower.build(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	index: number
)
	local design = (index - 1) % #DESIGNS + 1
	local at = CFrame.lookAt(foot, Vector3.new(0, foot.Y, 0))
	-- As the towers in tools/worlds/lobby.py: radius 10, height 60.
	local scale = Vector3.new(radius / 10, height / 60, radius / 10)
	DESIGNS[design]({
		model = Kit.look(root, `lobby_tesla{design}`, at, scale),
		at = at,
		radius = radius,
		height = height,
		glow = GLOWS[design],
	})
end

return TeslaTower
