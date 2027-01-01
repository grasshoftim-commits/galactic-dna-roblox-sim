--!strict
-- Neon sign of the gun trader: letters bent from light tubes that clients switch on one by one.

local Kit = require(script.Parent.Kit)
local ShopProps = require(script.Parent.ShopProps)

local ShopSign = {}

ShopSign.WIDTH = 27
ShopSign.HEIGHT = 5

local TEXT = "WAFFEN"
local LETTER = Vector2.new(2.9, 3.3)
local STEP = 4.2
local TUBE = 0.45

type Stroke = { number } -- x and y of both ends, from 0 at the lower left to 1

local STROKES: { [string]: { Stroke } } = {
	W = { { 0, 1, 0.25, 0 }, { 0.25, 0, 0.5, 0.75 }, { 0.5, 0.75, 0.75, 0 }, { 0.75, 0, 1, 1 } },
	A = { { 0, 0, 0.5, 1 }, { 0.5, 1, 1, 0 }, { 0.22, 0.36, 0.78, 0.36 } },
	F = { { 0, 0, 0, 1 }, { 0, 1, 1, 1 }, { 0, 0.52, 0.75, 0.52 } },
	E = { { 0, 0, 0, 1 }, { 0, 1, 1, 1 }, { 0, 0.52, 0.75, 0.52 }, { 0, 0, 1, 0 } },
	N = { { 0, 0, 0, 1 }, { 0, 1, 1, 0 }, { 1, 0, 1, 1 } },
}

-- `at` is the middle of the sign, which is read from its -Z side.
function ShopSign.build(parent: Instance, at: CFrame, color: Color3, border: Color3)
	local size = Vector3.new(ShopSign.WIDTH, ShopSign.HEIGHT, 0.6)
	Kit.part(parent, size, at, Kit.DARK, Enum.Material.SmoothPlastic)

	for index = 1, #TEXT do
		local centre = (index - (#TEXT + 1) / 2) * STEP
		-- Whoever reads the sign has its +X side on the left.
		local function point(x: number, y: number): Vector3
			return at
				* Vector3.new(-centre - (x - 0.5) * LETTER.X, (y - 0.5) * LETTER.Y, -0.3 - TUBE / 2)
		end
		for _, stroke in STROKES[string.sub(TEXT, index, index)] do
			local a, b = point(stroke[1], stroke[2]), point(stroke[3], stroke[4])
			local overlap = (b - a).Unit * TUBE / 2 -- closes the corners
			local tube = Kit.beam(parent, a - overlap, b + overlap, TUBE, color, Enum.Material.Neon)
			ShopProps.animate(tube, "Letter", index)
		end
	end

	-- Frame of eight pieces with a light that runs around it.
	local halfX, halfY = ShopSign.WIDTH / 2, ShopSign.HEIGHT / 2
	local function piece(x: number, y: number, width: number, height: number, index: number)
		local tube =
			Kit.neon(parent, Vector3.new(width, height, 0.9), at * CFrame.new(x, y, 0), border)
		ShopProps.animate(tube, "Chase", index)
	end
	local third = ShopSign.WIDTH / 3
	for i = 0, 2 do
		piece((i - 1) * third, halfY, third - 0.3, 0.35, i)
		piece((1 - i) * third, -halfY, third - 0.3, 0.35, i + 4)
	end
	piece(halfX, 0, 0.35, ShopSign.HEIGHT - 0.6, 3)
	piece(-halfX, 0, 0.35, ShopSign.HEIGHT - 0.6, 7)
end

return ShopSign
