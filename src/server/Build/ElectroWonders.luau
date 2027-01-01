--!strict
-- The large surprises of the electric planet: robots that have run out of power, a mainboard as a
-- playground and dishes that listen to the stars. ElectroMap says where they are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local ElectroMap = require(ReplicatedStorage.Shared.Util.ElectroMap)
local Kit = require(script.Parent.Kit)

local ElectroWonders = {}

type Pen = DetailKit.Pen

local IRON = Color3.fromRGB(70, 78, 104)
local DARK = Color3.fromRGB(34, 38, 58)
local CHROME = Color3.fromRGB(206, 214, 232)
local COPPER = Color3.fromRGB(214, 122, 62)
local SHELL = Color3.fromRGB(236, 164, 70)
local BOARD = Color3.fromRGB(28, 124, 116)
local PURPLE = Color3.fromRGB(130, 88, 212)
local ARC = Color3.fromRGB(90, 210, 255)
local VIOLET = Color3.fromRGB(165, 95, 255)
local WHITE = Color3.fromRGB(240, 246, 255)

local STEEL = Enum.Material.Metal

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- It sits with its legs to the front; one eye still shines.
local function buildRobot(pen: Pen, s: number)
	local function solid(size: Vector3, at: Vector3, tint: Color3)
		pen.solid(size * s, C(at * s), tint, STEEL)
	end
	solid(V(13, 5, 9), V(0, 3, 2.6), DARK)
	solid(V(15, 12, 10), V(0, 11, 3), SHELL)
	solid(V(13, 10, 10), V(0, 23, 1.2), SHELL)
	for _, side in { -1, 1 } do
		solid(V(4.4, 4.4, 9), V(side * 4.8, 3.2, -5), SHELL)
		solid(V(5.2, 7, 4), V(side * 5.6, 3.4, -12), SHELL)
		solid(V(3, 12, 4), V(side * 11.6, 9, 2), IRON)
	end
	solid(V(5, 2.2, 7), V(-12.6, 1.1, -5.6), CHROME) -- its open hand
	local heart = pen.glow(V(2, 2, 0.5) * s, C(V(-2, 11.6, -3.4) * s), ARC)
	DetailKit.sparkle(heart, WHITE, ARC, 0.7 * s, 5, 9, 12, 70)
	Kit.light(heart, ARC, 24 * s, 1.6)
end

-- Every capacitor is a little higher than the last one; above the highest floats a light.
local function buildMainboard(pen: Pen)
	pen.solid(V(28, 1.5, 28), C(0, 0.5, 0), BOARD)
	pen.solid(V(13, 3.5, 13), C(0, 3, 0), DARK)
	pen.solid(V(3.4, 9, 13), C(10.4, 5.4, 4), BOARD)
	pen.drum(3.2, 2.2, C(8.4, 2.3, -9.6), COPPER, STEEL).CanCollide = true
	local steps = {
		{ at = V(-10.4, 0, -9.6), radius = 2.5, top = 4.4 },
		{ at = V(-10.6, 0, -3), radius = 2.5, top = 7.6 },
		{ at = V(-10.4, 0, 4), radius = 2.6, top = 10.8 },
		{ at = V(-9.4, 0, 10.4), radius = 2.7, top = 14 },
		{ at = V(-2.6, 0, 11), radius = 2.7, top = 17.2 },
	}
	for i, step in steps do
		local tint = if i % 2 == 0 then COPPER else PURPLE
		local middle = C(step.at + V(0, step.top / 2, 0))
		pen.drum(step.radius, step.top, middle, tint).CanCollide = true
	end
	local prize = pen.glow(V(1.6, 1.6, 1.6), C(-2.6, 20.6, 11), ARC)
	DetailKit.sparkle(prize, WHITE, ARC, 0.9, 10, 7, -1, 180)
	Kit.light(prize, ARC, 30, 2)
end

local function buildDish(pen: Pen)
	pen.drum(8.6, 2.4, C(0, 1.1, 0), DARK, STEEL).CanCollide = true
	pen.solid(V(5, 15, 5), C(0, 9.5, 0), IRON, STEEL)
	pen.solid(V(5, 5, 5), C(0, 18, 1), CHROME, STEEL)
	local bowl = C(0, 20, 0) * turn(math.rad(-58), 0, 0)
	pen.drum(11, 2, bowl * C(0, 2, 0), WHITE)
	pen.bar(bowl * V(0, 2, 0), bowl * V(0, 12, 0), 0.6, COPPER, STEEL)
	local ear = pen.glow(V(2, 2, 2), bowl * C(0, 12.4, 0), VIOLET)
	Kit.light(ear, VIOLET, 30, 1.6)
end

function ElectroWonders.build(pen: Pen, gadget: ElectroMap.Gadget)
	if gadget.kind == "robot" then
		buildRobot(pen, gadget.scale or 1)
	elseif gadget.kind == "mainboard" then
		buildMainboard(pen)
	elseif gadget.kind == "dish" then
		buildDish(pen)
	end
end

return table.freeze(ElectroWonders)
