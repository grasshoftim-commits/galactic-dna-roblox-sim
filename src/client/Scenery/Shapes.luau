--!strict
-- Draws everything the scenery consists of. All feet stand at the origin, the front looks along -Z.

local Blocks = require(script.Parent.Blocks)
local Themes = require(script.Parent.Themes)

type Pen = Blocks.Pen
type Theme = Themes.Theme

local Shapes = {}

local V, rad, pi = Vector3.new, math.rad, math.pi
local box = Blocks.box
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

-- Size of a piece of cliff before it is stretched to the height of its wall.
Shapes.CLIFF_WIDTH, Shapes.CLIFF_HEIGHT = 28, 30

-- The first ones are the usual ones.
local function pick(rng: Random, colors: { Color3 }): Color3
	local index = math.floor(rng:NextNumber() ^ 1.5 * #colors) + 1
	return colors[math.min(index, #colors)]
end

local function crooked(rng: Random, most: number): CFrame
	return CFrame.Angles(
		rng:NextNumber(-most, most),
		rng:NextNumber(-most, most),
		rng:NextNumber(-most, most)
	)
end

local function vary(rng: Random, color: Color3, most: number): Color3
	local by = rng:NextNumber(-most, most)
	return if by > 0 then color:Lerp(WHITE, by) else color:Lerp(BLACK, -by)
end

-- What hangs down from an edge at `at`: strips of different length, some with a second piece.
local function drape(pen: Pen, rng: Random, theme: Theme, from: Vector3, wide: number, long: number)
	local x = -wide / 2
	while x < wide / 2 do
		local w = rng:NextNumber(0.7, 1.7)
		local length = long * rng:NextNumber(0.25, 1) ^ 1.4
		local color = vary(rng, pick(rng, theme.lip), 0.08)
		local at = CFrame.new(from + V(x + w / 2, -length / 2, rng:NextNumber(-0.25, 0.25)))
		box(pen, V(w * 0.86, length, 0.5), at * crooked(rng, 0.05), color)
		if length > long * 0.55 then
			box(
				pen,
				V(w * 0.5, length * 0.5, 0.4),
				at * CFrame.new(0, -length * 0.65, 0),
				color:Lerp(WHITE, 0.12)
			)
		end
		x += w + rng:NextNumber(0, 0.7)
	end
end

function Shapes.cliff(theme: Theme, seed: number): (Pen) -> ()
	return function(pen)
		local rng = Random.new(seed)
		local wide, high = Shapes.CLIFF_WIDTH, Shapes.CLIFF_HEIGHT
		local x = -wide / 2
		while x < wide / 2 do
			local w = rng:NextNumber(3, 6.4)
			local y = -1
			while y < high - 2 do
				local h = math.min(rng:NextNumber(3.4, 9), high - y)
				local out = rng:NextNumber(1.6, 4)
				-- Darker towards the ground, lighter where it sticks out.
				local color = pick(rng, theme.rock):Lerp(BLACK, 0.2 * (1 - y / high))
				color = vary(rng, color:Lerp(WHITE, (out - 1.6) * 0.05), 0.07)
				box(
					pen,
					V(w + 0.5, h + 0.4, out + 1),
					CFrame.new(x + w / 2, y + h / 2, 0.5 - out / 2) * crooked(rng, 0.045),
					color,
					nil,
					true
				)
				if rng:NextNumber() < 0.4 then
					-- A smaller stone in front.
					local size =
						V(w * rng:NextNumber(0.35, 0.7), h * rng:NextNumber(0.25, 0.6), 1.6)
					local shift = V(
						(w - size.X) * rng:NextNumber(-0.4, 0.4),
						h * rng:NextNumber(-0.2, 0.2),
						0
					)
					box(
						pen,
						size,
						CFrame.new(V(x + w / 2, y + h / 2, -out - 0.2) + shift) * crooked(rng, 0.09),
						vary(rng, pick(rng, theme.rock), 0.12),
						nil,
						true
					)
				end
				y += h
			end
			x += w
		end
		-- The edge on top reaches over the stones.
		x = -wide / 2
		while x < wide / 2 do
			local w = rng:NextNumber(3.4, 7)
			local deep = rng:NextNumber(5, 7.4)
			box(
				pen,
				V(w + 0.4, rng:NextNumber(1.2, 2.2), deep),
				CFrame.new(x + w / 2, high, 1 - deep / 2) * crooked(rng, 0.035),
				vary(rng, theme.lip[1], 0.08)
			)
			drape(pen, rng, theme, V(x + w / 2, high - 0.2, 1.1 - deep), w, 7 * theme.drape)
			x += w
		end
	end
end

-- A shelf in the cliff, overgrown.
function Shapes.ledge(theme: Theme, seed: number): (Pen) -> ()
	return function(pen)
		local rng = Random.new(seed)
		for i = -2, 2 do
			local deep = 7.5 - math.abs(i) * 1.5
			local under = vary(rng, pick(rng, theme.rock), 0.08)
			box(
				pen,
				V(3.4, 1.2, deep),
				CFrame.new(i * 3, -0.6, -deep / 2) * crooked(rng, 0.03),
				theme.lip[1]
			)
			box(
				pen,
				V(3, rng:NextNumber(2, 4.4), deep * 0.72),
				CFrame.new(i * 3, -2.6, -deep * 0.36) * crooked(rng, 0.08),
				under
			)
			drape(pen, rng, theme, V(i * 3, -0.4, -deep), 3, 5 * theme.drape)
		end
	end
end

-- Flat plates that lie on the ground like loose paving; painted in shades of the ground.
function Shapes.patch(seed: number): (Pen) -> ()
	return function(pen)
		local rng = Random.new(seed)
		for i = 1, 17 do
			local angle, far = i * 2.4, 1.5 * math.sqrt(i) * 1.15
			local size = V(rng:NextNumber(1.8, 4.2), 0.4, rng:NextNumber(1.6, 3.4))
			local at = CFrame.new(
				math.cos(angle) * far,
				rng:NextNumber(-0.09, 0.06),
				math.sin(angle) * far
			) * CFrame.Angles(0, rng:NextNumber(-0.35, 0.35), 0) * CFrame.Angles(
				rng:NextNumber(-0.02, 0.02),
				0,
				rng:NextNumber(-0.02, 0.02)
			)
			local value = rng:NextNumber(0.74, 1)
			box(pen, size, at, Color3.new(value, value, value))
		end
	end
end

-- Blade by blade, thick at the foot.
local function tuft(pen: Pen, rng: Random, colors: { Color3 })
	for i = 1, 11 do
		local angle = i * 2.4
		local lean = rng:NextNumber(0.1, 0.55)
		local long = rng:NextNumber(1.1, 2.6)
		local foot = CFrame.new(math.cos(angle) * 0.45, 0, math.sin(angle) * 0.45)
			* CFrame.Angles(0, -angle + pi / 2, 0)
			* CFrame.Angles(lean, 0, 0)
		box(
			pen,
			V(0.42, long, 0.16),
			foot * CFrame.new(0, long / 2 - 0.1, 0),
			colors[i % #colors + 1],
			0.35
		)
	end
end

local PLANTS: { [string]: (Pen, Random, { Color3 }) -> () } = {
	Tuft = tuft,
	Flower = function(pen, rng, colors)
		for i = 1, 4 do
			local angle = i * 1.9
			local out = if i == 1 then 0 else rng:NextNumber(0.7, 1.3)
			local high = rng:NextNumber(1.1, 2.4)
			local foot = CFrame.new(math.cos(angle) * out, 0, math.sin(angle) * out)
				* CFrame.Angles(rng:NextNumber(-0.16, 0.16), angle, rng:NextNumber(-0.16, 0.16))
			box(pen, V(0.16, high, 0.16), foot * CFrame.new(0, high / 2, 0), colors[1])
			box(
				pen,
				V(0.9, 0.12, 0.34),
				foot * CFrame.new(0.4, high * 0.35, 0) * CFrame.Angles(0, 0, 0.4),
				colors[1]
			)
			for petal = 1, 5 do
				local at = foot
					* CFrame.new(0, high, 0)
					* CFrame.Angles(0, petal / 5 * pi * 2, 0)
					* CFrame.Angles(0.45, 0, 0)
				box(
					pen,
					V(0.42, 0.14, 0.62),
					at * CFrame.new(0, 0, 0.42),
					if i % 2 == 0 then colors[2] else colors[2]:Lerp(WHITE, 0.35)
				)
			end
			box(pen, V(0.42, 0.34, 0.42), foot * CFrame.new(0, high + 0.06, 0), colors[3])
		end
	end,
	Bush = function(pen, rng, colors)
		for i = 1, 11 do
			local angle = i * 2.4
			local far, high = 1.25 * math.sqrt(i / 11), rng:NextNumber(0.6, 1.9)
			local size = rng:NextNumber(1, 1.7)
			box(
				pen,
				Vector3.one * size,
				CFrame.new(math.cos(angle) * far, high - far * 0.35, math.sin(angle) * far)
					* crooked(rng, 0.5),
				vary(rng, colors[i % 2 + 1], 0.1)
			)
		end
		for i = 1, 5 do
			local angle = i * 1.7
			box(
				pen,
				Vector3.one * 0.36,
				CFrame.new(math.cos(angle) * 1.5, 1 + i * 0.24, math.sin(angle) * 1.5)
					* crooked(rng, 0.6),
				colors[3]
			)
		end
	end,
	Mushroom = function(pen, rng, colors)
		for i = 1, 3 do
			local angle, size = i * 2.2, 1.25 - i * 0.25
			local out = if i == 1 then 0 else 1
			local high = 1.7 * size
			local foot = CFrame.new(math.cos(angle) * out, 0, math.sin(angle) * out)
				* crooked(rng, 0.13)
			box(
				pen,
				V(0.55, high, 0.55) * V(size, 1, size),
				foot * CFrame.new(0, high / 2, 0),
				colors[1],
				0.75
			)
			for turn = 0, 1 do
				box(
					pen,
					V(2, 0.45, 2) * size,
					foot * CFrame.new(0, high, 0) * CFrame.Angles(0, turn * pi / 4, 0),
					colors[2],
					0.9
				)
				box(
					pen,
					V(1.7, 0.6, 1.7) * size,
					foot * CFrame.new(0, high + 0.48 * size, 0) * CFrame.Angles(0, turn * pi / 4, 0),
					colors[2],
					0.5
				)
			end
			for dot = 1, 4 do
				local at = foot
					* CFrame.new(0, high + 0.46 * size, 0)
					* CFrame.Angles(0, dot * pi / 2 + 0.3, 0)
				box(
					pen,
					V(0.34, 0.3, 0.2) * size,
					at * CFrame.new(0, 0, -0.76 * size) * CFrame.Angles(0.6, 0, 0),
					colors[3]
				)
			end
		end
	end,
	Crystal = function(pen, rng, colors)
		for i = 1, 6 do
			local angle = i * 2.4
			local lean = if i == 1 then 0.06 else rng:NextNumber(0.25, 0.6)
			local long = if i == 1 then 4 else rng:NextNumber(1.3, 2.8)
			local w = 0.35 + long * 0.13
			local foot = CFrame.Angles(0, angle, 0) * CFrame.Angles(lean, 0, 0)
			local color = colors[i % #colors + 1]
			box(pen, V(w, long * 0.75, w), foot * CFrame.new(0, long * 0.33, 0), color)
			box(
				pen,
				V(w, long * 0.3, w),
				foot * CFrame.new(0, long * 0.85, 0),
				color:Lerp(WHITE, 0.35),
				0
			)
		end
	end,
	Pebbles = function(pen, rng, colors)
		for i = 1, 6 do
			local angle, far = i * 2.4, i * 0.42
			local size = rng:NextNumber(0.5, 1.5)
			box(
				pen,
				V(size * 1.3, size * 0.8, size),
				CFrame.new(math.cos(angle) * far, size * 0.2, math.sin(angle) * far)
					* crooked(rng, 0.35),
				colors[i % #colors + 1],
				0.75
			)
		end
	end,
	Cactus = function(pen, rng, colors)
		box(pen, V(1.1, 4.2, 1.1), CFrame.new(0, 2, 0) * crooked(rng, 0.04), colors[1], 0.85)
		for _, side in { -1, 1 } do
			local y = 1.6 + (side + 1) * 0.4
			box(pen, V(1.3, 0.7, 0.7), CFrame.new(side * 1, y, 0), colors[1])
			box(
				pen,
				V(0.75, 1.7, 0.75),
				CFrame.new(side * 1.55, y + 0.85, 0) * crooked(rng, 0.05),
				colors[2],
				0.85
			)
			box(pen, V(0.5, 0.3, 0.5), CFrame.new(side * 1.55, y + 1.8, 0), colors[3])
		end
		for i = 0, 3 do
			box(
				pen,
				V(0.14, 3.6, 0.14),
				CFrame.Angles(0, i * pi / 2, 0) * CFrame.new(0, 2, -0.55),
				colors[2]
			)
		end
		box(pen, V(0.8, 0.4, 0.8), CFrame.new(0, 4.2, 0) * CFrame.Angles(0, 0.6, 0), colors[3], 0.6)
	end,
	Fern = function(pen, rng, colors)
		for i = 1, 8 do
			local angle = i / 8 * pi * 2 + rng:NextNumber(-0.2, 0.2)
			local at = CFrame.Angles(0, angle, 0) * CFrame.Angles(0.35, 0, 0)
			local color = colors[i % #colors + 1]
			for piece = 1, 4 do
				at *= CFrame.new(0, 0.42, 0)
				box(
					pen,
					V(1.05 - piece * 0.18, 0.9, 0.12),
					at,
					color:Lerp(WHITE, piece * 0.05),
					0.8
				)
				at *= CFrame.new(0, 0.42, 0) * CFrame.Angles(0.36, 0, 0)
			end
		end
	end,
}

function Shapes.plant(kind: string, colors: { Color3 }, seed: number): (Pen) -> ()
	return function(pen)
		PLANTS[kind](pen, Random.new(seed), colors)
	end
end

-- Basket full of flowers that hangs on a chain; the origin is where the chain is fixed.
function Shapes.basket(theme: Theme): (Pen) -> ()
	return function(pen)
		local rng = Random.new(5)
		box(pen, V(0.12, 4, 0.12), CFrame.new(0, -2, 0), theme.post)
		for i = 1, 9 do
			local angle, far = i * 2.4, math.sqrt(i / 9) * 1.2
			local at = CFrame.new(math.cos(angle) * far, -4.4 - far * 0.3, math.sin(angle) * far)
			box(
				pen,
				Vector3.one * rng:NextNumber(0.9, 1.4),
				at * crooked(rng, 0.5),
				theme.leaf[i % #theme.leaf + 1]
			)
			box(
				pen,
				Vector3.one * 0.5,
				at
					* CFrame.new(math.cos(angle) * 0.6, 0.3, math.sin(angle) * 0.6)
					* crooked(rng, 0.5),
				theme.bloom[i % #theme.bloom + 1]
			)
			box(
				pen,
				V(0.4, rng:NextNumber(1, 3.2), 0.4),
				at * CFrame.new(0, -1.5, 0),
				theme.leaf[(i + 1) % #theme.leaf + 1]:Lerp(BLACK, 0.12)
			)
		end
	end
end

-- Where the lantern hangs, seen from the foot of its post.
Shapes.HOOK = V(0, 8.1, -2)

function Shapes.post(theme: Theme): (Pen) -> ()
	return function(pen)
		local dark = theme.post:Lerp(BLACK, 0.2)
		box(pen, V(2, 0.8, 2), CFrame.new(0, 0.3, 0), theme.rock[1], 0.8)
		box(
			pen,
			V(1.4, 0.7, 1.4),
			CFrame.new(0, 0.95, 0) * CFrame.Angles(0, 0.3, 0),
			theme.rock[2],
			0.85
		)
		box(
			pen,
			V(0.75, 8, 0.75),
			CFrame.new(0, 4.8, 0) * CFrame.Angles(0.02, 0, 0.015),
			theme.post,
			0.85
		)
		box(pen, V(0.95, 0.4, 0.95), CFrame.new(0, 6.8, 0), dark)
		box(pen, V(0.5, 0.5, 3.4), CFrame.new(0, 8.4, -1.1), theme.post)
		box(pen, V(0.35, 0.35, 1.9), CFrame.new(0, 7.6, -0.8) * CFrame.Angles(rad(-42), 0, 0), dark)
		box(pen, V(1.1, 0.5, 1.1), CFrame.new(0, 8.9, 0), dark, 0.4)
	end
end

-- Frame of a lantern around its light; the origin is the hook.
function Shapes.lantern(theme: Theme): (Pen) -> ()
	return function(pen)
		box(pen, V(0.14, 0.6, 0.14), CFrame.new(0, -0.3, 0), theme.post)
		box(pen, V(1.7, 0.6, 1.7), CFrame.new(0, -0.8, 0), theme.post, 0.35)
		box(pen, V(1.5, 0.24, 1.5), CFrame.new(0, -2.7, 0), theme.post)
		for i = 0, 3 do
			local at = CFrame.Angles(0, i * pi / 2 + pi / 4, 0) * CFrame.new(0, -1.8, -0.85)
			box(pen, V(0.16, 1.7, 0.16), at, theme.post)
		end
	end
end

-- Falling water: strips of different brightness; one stud high, it is stretched to the wall.
Shapes.FALL_WIDTH = 9
function Shapes.fall(theme: Theme): (Pen) -> ()
	return function(pen)
		local rng = Random.new(11)
		local x = -Shapes.FALL_WIDTH / 2
		local index = 0
		while x < Shapes.FALL_WIDTH / 2 do
			index += 1
			local w = rng:NextNumber(0.8, 1.8)
			box(
				pen,
				V(w, 1, 0.7),
				CFrame.new(x + w / 2, 0.5, -rng:NextNumber(0, 0.7)),
				theme.water[index % 2 + 1]:Lerp(theme.water[3], rng:NextNumber(0, 0.25))
			)
			x += w
		end
	end
end

-- Where it lands: stones around a pool with foam.
function Shapes.pool(theme: Theme): (Pen) -> ()
	return function(pen)
		local rng = Random.new(13)
		for i = 1, 12 do
			local angle = i / 12 * pi * 2
			local size = V(rng:NextNumber(5, 7), 0.5, rng:NextNumber(3, 4.4))
			box(
				pen,
				size,
				CFrame.Angles(0, angle, 0) * CFrame.new(0, 0.04 + i % 3 * 0.03, -4.4),
				theme.water[i % 2 + 1]
			)
			box(
				pen,
				V(rng:NextNumber(2.2, 3.8), rng:NextNumber(1, 2), 1.8),
				CFrame.Angles(0, angle + 0.2, 0) * CFrame.new(0, 0.3, -7.1) * crooked(rng, 0.15),
				vary(rng, pick(rng, theme.rock), 0.08),
				0.8
			)
		end
		for i = 1, 9 do
			local at = CFrame.new(-4.4 + i * 0.9, 0.5, rng:NextNumber(-0.4, 1.8))
				* crooked(rng, 0.4)
			box(pen, Vector3.one * rng:NextNumber(0.7, 1.5), at, theme.water[3])
		end
	end
end

return table.freeze(Shapes)
