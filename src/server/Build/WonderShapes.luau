--!strict
-- What the great set pieces of several planets share: far mountains behind the rim. Nobody ever touches them.

local DesertShapes = require(script.Parent.DesertShapes)

local WonderShapes = {}

local ghost = DesertShapes.ghost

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
