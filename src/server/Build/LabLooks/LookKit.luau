--!strict
-- What the looks of the labs in this folder are made of. A look builds in the space of the lab with a
-- brush (see Workshop): the front wall is at FRONT and looks to -Z, the entrance is GATE wide on
-- both sides, the roof covers the front half up to ROOF_END. Behind it is the open enclosure: nothing
-- may hang above it or stick into it. Nothing here is solid.
-- The looks are drawn for an enclosure of 42 studs; LabSkins moves what stands beside and behind it
-- to where the walls really are.

local Kit = require(script.Parent.Parent.Kit)
local Reactor = require(script.Parent.Parent.Reactor)
local Workshop = require(script.Parent.Parent.Workshop)

export type Brush = Workshop.Brush
export type Look = {
	dark: Color3, -- of dark and of light walls, everything else lies between them
	light: Color3,
	wall: Enum.Material,
	plate: Enum.Material, -- of the panels on the walls
	glow: Color3,
	accent: Color3, -- of the paler lights
	theme: Workshop.Theme,
	build: (Brush) -> (),
}

local LookKit = {}

local W = Workshop
local NEON = Enum.Material.Neon

LookKit.HALF, LookKit.WALL, LookKit.ROOF =
	Reactor.HALF_WIDTH, Reactor.WALL_HEIGHT, Reactor.ROOF_HEIGHT
LookKit.FRONT = -33 -- cladding of the front wall
LookKit.GATE = 14
LookKit.ROOF_END = 13.5
LookKit.BACK = 61 -- inside of the back wall, as the looks are drawn
LookKit.PEN_LENGTH = 42
LookKit.MAX_PARTS = 360

local HALF, WALL, ROOF = LookKit.HALF, LookKit.WALL, LookKit.ROOF
local FLAT = 8 -- half width of the flat middle of the roof
local PANELS = 7 -- on each side in front, and as many beside the enclosure; there every other one is used

local rgb = Color3.fromRGB
LookKit.WHITE = Color3.new(1, 1, 1)
LookKit.BLACK = rgb(18, 16, 22)

function LookKit.theme(
	metal: Color3,
	second: Color3,
	color: Color3,
	accent: Color3,
	material: Enum.Material
): Workshop.Theme
	return { metal = metal, second = second, color = color, accent = accent, material = material }
end

function LookKit.v(x: number, y: number, z: number): Vector3
	return Vector3.new(x, y, z)
end
function LookKit.c(x: number, y: number, z: number): CFrame
	return CFrame.new(x, y, z)
end
function LookKit.turn(x: number, y: number, z: number): CFrame
	return CFrame.Angles(math.rad(x), math.rad(y), math.rad(z))
end
local v, c, turn = LookKit.v, LookKit.c, LookKit.turn

-- Upper edge of the front wall.
function LookKit.roofAt(x: number): number
	return ROOF - (ROOF - WALL) * math.clamp((math.abs(x) - FLAT) / (HALF - FLAT), 0, 1)
end

function LookKit.both(draw: (side: number) -> ())
	draw(-1)
	draw(1)
end

-- Big blocks of stone, ice or wood on the front wall, left and right of the entrance.
function LookKit.clad(b: Brush, tints: { Color3 }, material: Enum.Material, rows: number)
	local from, to = LookKit.GATE + 1.7, HALF + 0.6
	local tall = WALL / rows
	LookKit.both(function(side)
		for row = 1, rows do
			local count = if row % 2 == 0 then 2 else 3
			local wide = (to - from) / count
			for i = 1, count do
				local tint = tints[(row * 2 + i) % #tints + 1]
				local thick = 0.7 + (row * 3 + i * 2) % 3 * 0.2
				local x = side * (from + (i - 0.5) * wide)
				W.box(
					b,
					v(wide - 0.18, tall - 0.18, thick),
					c(x, (row - 0.5) * tall, LookKit.FRONT),
					tint,
					material
				)
			end
		end
	end)
end

-- Runs `draw` for every panel on the inside of the walls, with a brush in its middle that looks into
-- the room. A panel is 4.6 wide and 4 high.
function LookKit.panels(b: Brush, draw: (Brush, index: number, pen: boolean) -> ())
	local index = 0
	for part = 0, 1 do
		local start = if part == 0 then -33 else LookKit.ROOF_END
		local step = (if part == 0 then 46.5 else 47.5) / PANELS
		for i = 1, PANELS, 1 + part do
			index += 1
			local z = start + (i - 0.5) * step + 0.5
			LookKit.both(function(side)
				local place = c(side * 25.3, 11.4, z) * turn(0, side * 90, 0)
				draw(W.move(b, place), index, part == 1)
			end)
		end
	end
end

-- Glowing stream along points; the pieces change between two colours.
function LookKit.stream(b: Brush, points: { Vector3 }, width: number, one: Color3?, two: Color3?)
	for i = 1, #points - 1 do
		local tint = if i % 2 == 1 then one or b.theme.color else two or b.theme.accent
		W.bar(b, points[i], points[i + 1], width, tint, NEON)
	end
end

-- Row of battlements between two points.
function LookKit.crenels(
	b: Brush,
	from: Vector3,
	to: Vector3,
	count: number,
	size: Vector3,
	tint: Color3?,
	material: Enum.Material?
)
	local facing = CFrame.lookAt(from, to)
	for i = 0, count - 1 do
		local at = from:Lerp(to, if count == 1 then 0.5 else i / (count - 1))
		W.box(b, size, CFrame.new(at) * facing.Rotation * turn(0, 90, 0), tint, material)
	end
end

-- Round roof that gets thinner towards its tip.
function LookKit.cone(
	b: Brush,
	foot: CFrame,
	radius: number,
	height: number,
	steps: number,
	tint: Color3?,
	material: Enum.Material?
)
	for i = 1, steps do
		local share = (i - 1) / steps
		W.drum(
			b,
			radius * (1 - share) ^ 1.1,
			height / steps + 0.05,
			foot * c(0, height * (i - 0.5) / steps, 0),
			if tint and i % 2 == 0 then tint:Lerp(LookKit.BLACK, 0.14) else tint,
			material
		)
	end
end

-- Stepped pyramid.
function LookKit.pyramid(
	b: Brush,
	foot: CFrame,
	width: number,
	height: number,
	steps: number,
	tint: Color3,
	material: Enum.Material
)
	for i = 1, steps do
		local size = width * (1 - (i - 1) / steps)
		local place = foot * c(0, height * (i - 0.5) / steps, 0)
		W.box(
			b,
			v(size, height / steps, size),
			place,
			tint:Lerp(LookKit.WHITE, i % 2 * 0.14),
			material
		)
	end
end

function LookKit.flame(b: Brush, at: Vector3, size: number, tint: Color3?)
	W.glow(b, v(size * 0.6, 0.3, size * 0.6), CFrame.new(at), tint)
	W.particles(b, at, Kit.FIRE, 14, size, size * 2.6, tint)
end

-- Particles with all values of their own.
function LookKit.emit(b: Brush, at: Vector3, props: { [string]: any })
	local source = Instance.new("Attachment")
	source.Parent = b.skin:FindFirstChild("Anchor")
	source.WorldCFrame = CFrame.new(b.at * at)
	Kit.emitter(source, props)
end

function LookKit.light(b: Brush, at: Vector3, range: number, brightness: number, tint: Color3?)
	local bulb = W.glow(b, Vector3.one * 0.2, CFrame.new(at), tint)
	bulb.Transparency = 1
	Kit.light(bulb, tint or b.theme.color, range, brightness)
end

-- Cloth that hangs down from `top`, with a pointed end and a glowing stripe.
function LookKit.banner(
	b: Brush,
	top: CFrame,
	width: number,
	height: number,
	tint: Color3,
	stripe: Color3
)
	local cloth = Enum.Material.Fabric
	W.box(b, v(width, height, 0.15), top * c(0, -height / 2, 0), tint, cloth)
	W.box(
		b,
		v(width * 0.7, width * 0.7, 0.14),
		top * c(0, -height, 0) * turn(0, 0, 45),
		tint,
		cloth
	)
	W.box(b, v(width * 0.26, height, 0.2), top * c(0, -height / 2, 0), stripe, cloth)
	W.box(b, v(width * 1.2, 0.3, 0.4), top, b.theme.accent, Enum.Material.Metal)
end

return LookKit
