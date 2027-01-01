--!strict
-- Pieces all guns are made of. The barrel points to -Z, its axis lies at AXIS above the grip.
-- Blocks get cut edges in lighter and darker tones, so that they look bevelled from every side.
-- Guns are seen from the side most of the time: emblems and strips go through the whole hull,
-- one part shows on both sides.

export type Builder = {
	glow: Color3,
	body: Color3,
	tip: number, -- Z of the muzzle
	-- All of them return the new part.
	block: (Vector3, CFrame, Color3, Enum.Material?) -> Part,
	wedge: (Vector3, CFrame, Color3, Enum.Material?) -> Part,
	ball: (number, CFrame, Color3, Enum.Material?) -> Part,
	-- Cylinder of a width and a thickness; its axis is the X axis of the CFrame.
	disc: (number, number, CFrame, Color3, Enum.Material?) -> Part,
	-- Cylinder along the barrel from one Z to another; x and y are relative to the axis.
	tube: (number, number, number, Color3, Enum.Material?, number?, number?) -> Part,
	-- Bar between two points.
	bar: (Vector3, Vector3, number, Color3, Enum.Material?) -> Part,
}

local Kit = {}

local AXIS = 0.7
local NEON = Enum.Material.Neon

Kit.AXIS = AXIS
Kit.INK = Color3.fromRGB(26, 29, 48)
Kit.NAVY = Color3.fromRGB(46, 56, 98)
Kit.STEEL = Color3.fromRGB(128, 140, 170)
Kit.SILVER = Color3.fromRGB(205, 213, 232)
Kit.GOLD = Color3.fromRGB(255, 190, 60)
Kit.COPPER = Color3.fromRGB(222, 122, 58)
Kit.WHITE = Color3.new(1, 1, 1)
-- Turns the XY plane of a shape to the side of the gun: X then points to the muzzle.
Kit.SIDE = CFrame.Angles(0, math.rad(90), 0)

local BLACK = Color3.new(0, 0, 0)

function Kit.light(color: Color3, share: number?): Color3
	return color:Lerp(Kit.WHITE, share or 0.22)
end

function Kit.dark(color: Color3, share: number?): Color3
	return color:Lerp(BLACK, share or 0.28)
end

function Kit.turned(x: number, y: number, z: number, rx: number, ry: number, rz: number): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(math.rad(rx), math.rad(ry), math.rad(rz))
end

-- Turned around the barrel: `angle` 0 is up.
function Kit.around(angle: number, radius: number, z: number): CFrame
	return CFrame.new(0, AXIS, z) * CFrame.Angles(0, 0, angle) * CFrame.new(0, radius, 0)
end

-- Block on the middle line from one Z to another, `y` is its middle.
function Kit.slab(
	b: Builder,
	width: number,
	height: number,
	y: number,
	from: number,
	to: number,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(width, height, math.abs(to - from))
	return b.block(size, CFrame.new(0, y, (from + to) / 2), color, material)
end

-- Wedge on the middle line that gets flat towards the muzzle or towards the stock. It stands on
-- `y`, or hangs from it.
function Kit.ramp(
	b: Builder,
	width: number,
	height: number,
	y: number,
	from: number,
	to: number,
	flat: "front" | "back",
	hangs: boolean,
	color: Color3,
	material: Enum.Material?
): Part
	local size = Vector3.new(width, height, math.abs(to - from))
	local middle = y + (if hangs then -height / 2 else height / 2)
	local at = CFrame.new(0, middle, (from + to) / 2)
	if flat == "back" then
		at *= CFrame.Angles(0, math.pi, 0)
	end
	if hangs then
		at *= CFrame.Angles(0, 0, math.pi)
	end
	return b.wedge(size, at, color, material)
end

-- Hull along the barrel with four cut edges: light ones on top, dark ones below.
function Kit.hull(
	b: Builder,
	width: number,
	height: number,
	y: number,
	from: number,
	to: number,
	color: Color3,
	cut: number
)
	local length = math.abs(to - from)
	local middle = CFrame.new(0, y, (from + to) / 2)
	b.block(Vector3.new(width, height - cut * 2, length), middle, color)
	b.block(Vector3.new(width - cut * 2, height, length - 0.02), middle, Kit.light(color, 0.1))
	for quarter = 0, 3 do
		local x = if quarter == 0 or quarter == 3 then 1 else -1
		local up = if quarter < 2 then 1 else -1
		local corner = middle
			* CFrame.new(x * (width - cut) / 2, up * (height - cut) / 2, 0)
			* CFrame.Angles(0, 0, quarter * math.pi / 2)
			* CFrame.Angles(0, -math.pi / 2, 0)
		local tone = if up > 0 then Kit.light(color, 0.3) else Kit.dark(color, 0.35)
		b.wedge(Vector3.new(length - 0.01, cut, cut), corner, tone)
	end
end

export type Layer = { width: number, color: Color3, material: Enum.Material? }

-- Round emblem through the hull; every layer sticks out a little more than the one before.
function Kit.medal(b: Builder, thick: number, y: number, z: number, layers: { Layer })
	for i, layer in layers do
		local at = CFrame.new(0, y, z)
		b.disc(layer.width, thick + (i - 1) * 0.07, at, layer.color, layer.material)
	end
end

-- Upright cylinder.
function Kit.pole(
	b: Builder,
	x: number,
	z: number,
	from: number,
	to: number,
	width: number,
	color: Color3,
	material: Enum.Material?
): Part
	local at = Kit.turned(x, (from + to) / 2, z, 0, 0, 90)
	return b.disc(width, math.abs(to - from), at, color, material)
end

-- Pointed blade growing out of `base` along its Y axis, widest along Z.
function Kit.spike(
	b: Builder,
	base: CFrame,
	thick: number,
	length: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
)
	for half = 0, 1 do
		local at = base
			* CFrame.Angles(0, half * math.pi, 0)
			* CFrame.new(0, length / 2, -depth / 4)
		b.wedge(Vector3.new(thick, length, depth / 2), at, color, material)
	end
end

-- Spike on the middle line, flat to the side. `lean` 0 is up, 90 to the stock, -90 to the muzzle.
function Kit.blade(
	b: Builder,
	y: number,
	z: number,
	lean: number,
	thick: number,
	length: number,
	depth: number,
	color: Color3,
	material: Enum.Material?
)
	Kit.spike(b, Kit.turned(0, y, z, lean, 0, 0), thick, length, depth, color, material)
end

-- Closed ring of blocks in the XY plane of `at`; `height` is its width, seen from the front.
function Kit.hoop(
	b: Builder,
	at: CFrame,
	radius: number,
	height: number,
	depth: number,
	pieces: number,
	color: Color3,
	material: Enum.Material?
)
	local side = 2 * (radius + height / 2) * math.tan(math.pi / pieces)
	for i = 1, pieces do
		local piece = at * CFrame.Angles(0, 0, i / pieces * math.pi * 2) * CFrame.new(0, radius, 0)
		b.block(Vector3.new(side, height, depth), piece, color, material)
	end
end

-- Chain of bars through all points, its width changes from `first` to `last`.
function Kit.curve(
	b: Builder,
	points: { Vector3 },
	first: number,
	last: number,
	color: Color3,
	material: Enum.Material?
)
	local steps = #points - 1
	for i = 1, steps do
		local share = if steps > 1 then (i - 1) / (steps - 1) else 0
		b.bar(points[i], points[i + 1], first + (last - first) * share, color, material)
	end
end

-- Zigzag of a lightning bolt as an emblem through the hull.
function Kit.boltSign(b: Builder, thick: number, y: number, z: number, size: number, color: Color3)
	local long, wide = size * 0.56, size * 0.2
	b.block(
		Vector3.new(thick, long, wide),
		Kit.turned(0, y + size * 0.24, z + size * 0.02, -28, 0, 0),
		color,
		NEON
	)
	b.block(
		Vector3.new(thick + 0.02, size * 0.17, size * 0.5),
		Kit.turned(0, y, z, 12, 0, 0),
		color,
		NEON
	)
	b.block(
		Vector3.new(thick, long, wide),
		Kit.turned(0, y - size * 0.24, z - size * 0.02, -28, 0, 0),
		color,
		NEON
	)
end

-- Trigger with guard and a grip with grooves; every gun has them.
function Kit.grip(b: Builder, accent: Color3)
	local bow = Kit.STEEL
	b.block(Vector3.new(0.14, 0.11, 0.66), CFrame.new(0, -0.02, -0.46), bow)
	b.block(Vector3.new(0.13, 0.42, 0.12), Kit.turned(0, 0.17, -0.8, -14, 0, 0), Kit.light(bow))
	b.block(Vector3.new(0.1, 0.3, 0.12), Kit.turned(0, 0.2, -0.42, 20, 0, 0), accent)
	for i = 0, 1 do
		local groove = Kit.turned(0, -0.24 + i * 0.24, -0.02, -8, 0, 0)
		b.block(Vector3.new(0.39, 0.1, 0.46), groove, Kit.NAVY)
	end
	b.block(Vector3.new(0.42, 0.14, 0.54), CFrame.new(0, -0.47, 0.01), accent)
	b.block(Vector3.new(0.3, 0.07, 0.4), CFrame.new(0, -0.55, 0.01), Kit.dark(accent))
end

return Kit
