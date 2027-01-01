--!strict
-- The large surprises of the ice age planet: the hall of the vikings with a fire inside and
-- a shrine of the northern lights. IceMap says where they are.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DetailKit = require(script.Parent.DetailKit)
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local IceShapes = require(script.Parent.IceShapes)
local Kit = require(script.Parent.Kit)

local IceWonders = {}

type Pen = DetailKit.Pen

local PALE, DEEP, VIOLET = IceShapes.PALE, IceShapes.DEEP, IceShapes.VIOLET
local ROCK = IceShapes.ROCK
local OAK = Color3.fromRGB(142, 88, 54)
local OAK_DARK = Color3.fromRGB(98, 58, 42)
local RED = Color3.fromRGB(214, 52, 62)
local GOLD = Color3.fromRGB(255, 196, 70)
local FIRE = Color3.fromRGB(255, 130, 40)
local AURORA = Color3.fromRGB(110, 255, 190)

local PLANKS = Enum.Material.WoodPlanks
local SLATE = Enum.Material.Slate

local V, C, turn = Vector3.new, CFrame.new, CFrame.Angles

-- The door is open: 6 wide, 8 high.
local function buildHall(pen: Pen)
	pen.solid(V(21, 0.9, 31), C(0, 0.2, 0), ROCK, SLATE)
	for _, side in { -1, 1 } do
		pen.solid(V(1.6, 8.2, 29.6), C(side * 9.2, 4.6, 0), OAK, PLANKS)
		pen.solid(V(6.4, 8.2, 1.5), C(side * 6.2, 4.6, -14.6), OAK, PLANKS)
		local roof = C(side * 5.4, 13.6, 0) * turn(0, 0, math.rad(side * 46))
		pen.solid(V(1.6, 15.4, 32.4), roof, OAK_DARK, PLANKS)
		pen.solid(V(1.6, 1.2, 15), C(side * 5.4, 1.6, 0), OAK, PLANKS)
	end
	pen.solid(V(18, 8.2, 1.5), C(0, 4.6, 14.6), OAK, PLANKS)
	for _, z in { -14.4, 14.4 } do
		pen.solid(V(11, 7, 1.3), C(0, 12, z), OAK, PLANKS)
	end
	pen.solid(V(5, 2.6, 3.4), C(0, 1.8, 12), OAK_DARK, PLANKS)
	pen.solid(V(5, 7.6, 1), C(0, 5, 13.5), RED, Enum.Material.Fabric)
	for _, z in { -3, 3 } do
		local fire = pen.glow(V(2, 0.5, 2), C(0, 1.4, z), FIRE)
		DetailKit.flame(fire, GOLD, FIRE, 2.4, 12)
		Kit.light(fire, FIRE, 26, 1.8)
	end
	local smoke = pen.block(V(1, 0.5, 1), C(6.4, 19.6, 7), ROCK, SLATE)
	DetailKit.smoke(smoke, PALE, ROCK, 2.4, 2, 7, 5)
end

-- Six stones with signs around a crystal that floats.
local function buildShrine(pen: Pen)
	pen.drum(15.2, 0.8, C(0, 0.3, 0), PALE, Enum.Material.Glacier).CanCollide = true
	pen.drum(7, 1.6, C(0, 1.4, 0), DEEP, Enum.Material.Glacier).CanCollide = true
	pen.drum(5, 1.4, C(0, 2.8, 0), PALE, Enum.Material.Glacier).CanCollide = true
	for i = 0, 5 do
		local stone = turn(0, -math.rad(i * 60 + 30), 0) * C(0, 5.4, -12.6)
		pen.solid(V(4, 10.4, 2.2), stone, ROCK, SLATE)
	end
	local heart = pen.glow(V(4, 12, 4), C(0, 16, 0), AURORA)
	DetailKit.sparkle(heart, AURORA, VIOLET, 1.2, 12, 9, -2, 180)
	Kit.light(heart, AURORA, 50, 2.4)
end

-- Returns whether it knows this kind of thing.
function IceWonders.thing(root: Instance, frame: CFrame, thing: IceMap.Thing): boolean
	local build = if thing.kind == "longhall"
		then buildHall
		elseif thing.kind == "boreal" then buildShrine
		else nil
	if not build then
		return false
	end
	build(DetailKit.pen(Kit.look(root, `ice_{thing.kind}`, frame), frame))
	return true
end

return table.freeze(IceWonders)
