--!strict
-- What the great set pieces of several planets share: wings and sails out of triangles, and far
-- mountains behind the rim. Nobody ever touches them.

local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)

local WonderShapes = {}

local ghost = DesertShapes.ghost

-- Flat triangle between three points, out of two wedges.
function WonderShapes.triangle(
	root: Instance,
	a: Vector3,
	b: Vector3,
	c: Vector3,
	thick: number,
	color: Color3,
	material: Enum.Material?
): { BasePart }
	-- The longest side has to lie opposite `a`.
	local ab, ac, bc = (b - a).Magnitude, (c - a).Magnitude, (c - b).Magnitude
	if ab > ac and ab > bc then
		a, c = c, a
	elseif ac > bc then
		a, b = b, a
	end
	local along = (c - b).Unit
	local right = (c - a):Cross(b - a).Unit
	local up = along:Cross(right).Unit
	local high = math.abs((b - a):Dot(up))
	local parts: { BasePart } = {}
	local function half(corner: Vector3, side: number)
		local long = math.abs((corner - a):Dot(along))
		local size = Vector3.new(thick, high, math.max(long, 0.05))
		local at = CFrame.fromMatrix((a + corner) / 2, right * side, up, along * side)
		table.insert(parts, ghost(Kit.wedge(root, size, at, color, material)))
	end
	half(b, 1)
	half(c, -1)
	return parts
end

-- Far mountain; `at` is the middle of its foot.
function WonderShapes.peak(
	root: Instance,
	at: CFrame,
	width: number,
	height: number,
	color: Color3,
	material: Enum.Material
)
	for _, piece in DesertShapes.pyramid(root, at, width, height, color, material) do
		ghost(piece)
	end
end

-- Frame on the ground outside the rim that looks to the middle of the planet. Degrees as in the
-- maps: 0 is the far end, 90 is to the left of whoever comes from the rockets.
function WonderShapes.outside(origin: Vector3, degrees: number, distance: number): CFrame
	return CFrame.new(origin)
		* CFrame.Angles(0, math.rad(degrees) + math.pi, 0)
		* CFrame.new(0, 0, distance)
end

return table.freeze(WonderShapes)
