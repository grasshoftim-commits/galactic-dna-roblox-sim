--!strict
-- What the people of the medieval planet have built around the village and the castle: a water mill,
-- places where goods are unloaded, boats, a pasture, outposts, a ruined abbey and a stone circle.
-- What looks somewhere looks along -Z of its frame; every frame stands on the ground.
-- The simple parts are only bumped into: players see the things of Shared.WorldPlates instead.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local DetailKit = require(script.Parent.DetailKit)
local Kit = require(script.Parent.Kit)
local MedievalShapes = require(script.Parent.MedievalShapes)
local MedievalWonders = require(script.Parent.MedievalWonders)

local MedievalQuarters = {}

local STONE, STONE_DARK = MedievalShapes.STONE, MedievalShapes.STONE_DARK
local STONE_PALE = MedievalShapes.STONE_PALE
local WOOD, WOOD_DARK = MedievalShapes.WOOD, MedievalShapes.WOOD_DARK
local RED, BLUE, GOLD = MedievalShapes.RED, MedievalShapes.BLUE, MedievalShapes.GOLD
local STRAW, MAGIC, LEAF = MedievalShapes.STRAW, MedievalShapes.MAGIC, MedievalShapes.LEAF
local WHITE = Color3.fromRGB(255, 250, 238)

local COBBLE = Enum.Material.Cobblestone
local PLANKS = Enum.Material.WoodPlanks
local TIMBER = Enum.Material.Wood
local GRASS = Enum.Material.Grass

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = MedievalShapes.ghost, MedievalShapes.up

local function turned(x: number, z: number, angle: number): CFrame
	return CFrame.new(x, 0, z) * CFrame.Angles(0, angle, 0)
end

function MedievalQuarters.cart(root: Instance, frame: CFrame)
	local group = Kit.look(root, "medieval_cart", frame)
	part(group, V(7, 1, 11), frame * CFrame.new(0, 3.4, 0), WOOD, PLANKS)
	for _, x in { -1, 1 } do
		trim(group, V(0.7, 2.4, 11), frame * CFrame.new(x * 3.4, 4.8, 0), WOOD_DARK, PLANKS)
		Kit.tube(group, 1, 2.6, frame * CFrame.new(x * 4.2, 2.6, 1.6), WOOD_DARK, PLANKS)
		trim(group, V(0.6, 0.6, 8), frame * CFrame.new(x * 2.4, 3, -9), WOOD_DARK, TIMBER)
	end
	trim(group, V(6, 3, 9), frame * CFrame.new(0, 5.2, 0), STRAW, GRASS)
end

function MedievalQuarters.barrels(root: Instance, frame: CFrame)
	local group = Kit.look(root, "medieval_barrels", frame)
	for i = 0, 2 do
		local at = frame * CFrame.Angles(0, i * 2.1, 0) * V(0, 0, -2.3)
		disc(group, 1.8, 4.2, up(at, 2.1), WOOD, PLANKS)
	end
end

-- House whose right side stands at the river; the clients keep its wheel turning.
function MedievalQuarters.watermill(root: Instance, frame: CFrame, height: number)
	MedievalShapes.house(root, frame, height, 1)
	MedievalWonders.chimney(root, frame, height)
	local holder = Kit.taggedModel(root, "WaterWheel", Contract.TAG_SPINNER)
	holder:SetAttribute("Range", 420)
	holder:SetAttribute("Speed", 0.7)
	local model = Instance.new("Model")
	model.Name = "WaterWheel"
	local hub = frame * CFrame.new(15.6, 5.2, 2)
	trim(model, V(11, 1.3, 1.3), hub * CFrame.new(-1.6, 0, 0), WOOD_DARK)
	for i = 0, 7 do
		local spoke = hub * CFrame.Angles(i * math.pi / 4, 0, 0)
		trim(model, V(4.6, 2.4, 0.5), spoke * CFrame.new(0, 6.2, 0), WOOD)
		for _, x in { -1.9, 1.9 } do
			trim(model, V(0.6, 1, 4.9), spoke * CFrame.new(x, 5.6, 0), WOOD_DARK)
			if i < 4 then
				trim(model, V(0.5, 11, 0.7), spoke * CFrame.new(x, 0, 0), WOOD)
			end
		end
	end
	-- It turns around the Y axis of its pivot.
	model.WorldPivot = hub * CFrame.Angles(0, 0, math.pi / 2)
	model.Parent = holder
	MedievalQuarters.barrels(root, frame * turned(-5.5, -16, 0.6))
end

-- Six sides of wooden fence, open at the front, and sheep around their hay.
function MedievalQuarters.pasture(root: Instance, frame: CFrame)
	for i = 1, 5 do
		local foot = frame * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.new(0, 0, -9.6)
		local rail = Kit.look(root, "medieval_rail", foot)
		part(rail, V(1, 4.6, 1), foot * CFrame.new(0, 2.3, 0), WOOD_DARK, TIMBER)
		part(rail, V(11, 3, 0.6), foot * CFrame.new(0, 2.4, -0.5), WOOD, TIMBER)
	end
	MedievalShapes.hay(root, frame * turned(2, 3, 1), 6)
	for i, spot in { V(-4, 0, 1), V(0, 0, -5), V(6, 0, -3), V(-3, 0, 6) } do
		MedievalWonders.sheep(root, frame * turned(spot.X, spot.Z, i * 2.3), i)
	end
end

-- What has just been unloaded: carts, barrels and hay around a stall.
function MedievalQuarters.goods(root: Instance, frame: CFrame, index: number)
	MedievalShapes.tent(root, frame * turned(0, -4, 0), 16, index)
	MedievalQuarters.cart(root, frame * turned(-5, 7, 2))
	MedievalQuarters.barrels(root, frame * turned(5.4, 5.4, 0.4))
	MedievalQuarters.barrels(root, frame * turned(10, -1, 1.5))
end

-- Boat on the water with a jetty at one of its sides.
function MedievalQuarters.boat(root: Instance, frame: CFrame, bank: number)
	local boat = Kit.look(root, "medieval_boat", frame * CFrame.new(0, 0.25, 0))
	trim(boat, V(4.4, 1.8, 11), frame * CFrame.new(0, 1, 0), WOOD, PLANKS)
	trim(boat, V(0.6, 10, 0.6), frame * CFrame.new(0, 6, -0.6), WOOD_DARK, TIMBER)
	trim(boat, V(6, 5.8, 0.3), frame * CFrame.new(0, 7.2, -1.4), RED)
	local foot = frame * turned(bank * 9, 1.5, bank * math.pi / 2)
	local jetty = Kit.look(root, "medieval_jetty", foot)
	part(jetty, V(5, 1.2, 11.8), foot * CFrame.new(0, 0.6, 0), WOOD, PLANKS)
end

-- Low wall behind which the army waits; its battlements look along -Z.
function MedievalQuarters.rampart(root: Instance, frame: CFrame, height: number)
	local from, to = frame * V(-11, 0, 0), frame * V(11, 0, 0)
	MedievalShapes.wall(root, from, to, height, 5, { RED, BLUE })
	MedievalQuarters.barrels(root, frame * turned(6, 6.6, 0))
end

-- Little tower with a flag, nobody stands on it.
function MedievalQuarters.bastion(root: Instance, frame: CFrame, height: number, tint: Color3)
	local _, turn = frame:ToEulerAnglesYXZ()
	MedievalShapes.tower(root, frame.Position, 6, height, turn, nil)
	MedievalShapes.flag(root, frame * CFrame.new(0, height, 0), 16, tint)
end

-- One can walk through below it.
local function arch(root: Instance, frame: CFrame)
	local group = Kit.look(root, "medieval_arch", frame)
	for _, x in { -7, 7 } do
		part(group, V(4.4, 15, 4.4), frame * CFrame.new(x, 7.5, 0), STONE, COBBLE)
	end
	trim(group, V(12, 3, 3), frame * CFrame.new(0, 24, 0), STONE_PALE, COBBLE)
end

-- Three arches are left of the nave; at its end a cross still stands between two flames.
function MedievalQuarters.abbey(root: Instance, frame: CFrame)
	trim(root, V(11, 0.2, 40), frame * CFrame.new(0, 0.02, 0), STONE_DARK, COBBLE)
	for i, z in { -15, 0, 14 } do
		arch(root, frame * turned(0, z, if i == 2 then math.pi else 0))
	end
	local altar = frame * CFrame.new(0, 0, 18.6)
	local step = Kit.look(root, "medieval_step", altar, V(0.25, 1.4, 0.25))
	disc(step, 5, 1.68, altar * V(0, 0.84, 0), STONE_PALE, COBBLE)
	local foot = altar * CFrame.new(0, 1.6, 0)
	local cross = Kit.look(root, "medieval_cross", foot, Vector3.one * 1.5)
	trim(cross, V(1.8, 10.5, 1.5), foot * CFrame.new(0, 5.2, 0), STONE_PALE, COBBLE)
	local glow = trim(root, Vector3.one, foot * CFrame.new(0, 7.5, -1), MAGIC)
	glow.Transparency = 1
	Kit.light(glow, MAGIC, 30, 1.6)
	DetailKit.sparkle(glow, MAGIC, WHITE, 1.2, 6, 4, -1, 180)
	for i, x in { -1, 1 } do
		MedievalShapes.torch(root, altar * CFrame.new(x * 6.5, 0, -1), 5, true)
		-- Graves along the walls.
		for k = 0, 1 do
			local grave = frame * turned(x * 13, k * 15 - 7.5, -x * math.pi / 2)
			MedievalShapes.tomb(root, grave, i + k * 2)
		end
	end
	local tree = frame * turned(-15, 13, 1)
	local dead = Kit.look(root, "medieval_deadtree", tree)
	ghost(Kit.beam(dead, tree.Position, tree * V(1, 11, 0), 2, WOOD_DARK, TIMBER))
end

-- Stones of the druids with runes that still glow.
function MedievalQuarters.stones(root: Instance, frame: CFrame)
	for i = 0, 6 do
		local foot = frame * CFrame.Angles(0, i * math.pi * 2 / 7, 0) * CFrame.new(0, 0, -7)
		local size = 1.35 + i % 3 * 0.3
		local stone = Kit.look(root, "medieval_menhir", foot, Vector3.one * size)
		local block = V(2.6, 6, 1.6) * size
		part(stone, block, foot * CFrame.new(0, block.Y / 2, 0), STONE_DARK, COBBLE)
	end
	local mound = Kit.look(root, "medieval_step", frame, V(0.17, 1, 0.17))
	disc(mound, 3.4, 1.2, frame * V(0, 0.6, 0), LEAF, GRASS)
	local glow = trim(root, Vector3.one, frame * CFrame.new(0, 3, 0), MAGIC)
	glow.Transparency = 1
	Kit.light(glow, MAGIC, 24, 1.6)
	DetailKit.sparkle(glow, MAGIC, GOLD, 1.2, 6, 5, -1, 60)
end

return table.freeze(MedievalQuarters)
