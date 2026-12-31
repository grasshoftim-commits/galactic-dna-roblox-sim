--!strict
-- Level 6: a haunted house on bent legs under a giant witch's hat. Coffins burn as boosters, bat
-- wings stand out on both sides, and a grinning pumpkin sits at the controls.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard

local out, disc, engine, fang = Parts.out, Parts.disc, Parts.engine, Parts.fang
local rgb = Color3.fromRGB

local PLANK = rgb(108, 84, 128)
local DARK = rgb(48, 36, 62)
local HAT = rgb(62, 40, 92)
local COFFIN = rgb(98, 58, 42)
local IRON = rgb(72, 74, 88)
local GOLD = rgb(235, 180, 70)
local SKIN = rgb(92, 48, 122)
local PUMPKIN = rgb(240, 118, 28)
local FIRE = rgb(255, 178, 50)
local GHOST = rgb(100, 255, 150)
local WOOD = Enum.Material.WoodPlanks
local CLOTH = Enum.Material.Fabric
local PLAIN = Enum.Material.SmoothPlastic
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

-- Brim, band with a buckle and a crooked tip with a lantern.
local function hat(yard: Yard)
	local model, frame = yard.model, yard.frame
	disc(yard, 20.2, 5.7, 0.5, HAT, CLOTH)
	disc(yard, 19.9, 5.8, 0.2, yard.color, NEON)
	disc(yard, 21.2, 4, 1.6, PUMPKIN, CLOTH)
	local buckle = frame * CFrame.new(0, 21.2, -4)
	Kit.part(model, Vector3.new(2.4, 2, 0.4), buckle, GOLD, METAL)
	Kit.part(model, Vector3.new(1.4, 1, 0.5), buckle, DARK, CLOTH)
	local at = frame * CFrame.new(0, 21.9, 0)
	for i = 0, 10 do
		local wide = 3.75 * (1 - i / 11.5)
		at *= CFrame.new(0, 0.62, 0)
		Kit.tube(
			model,
			1.36,
			wide,
			at * CFrame.Angles(0, 0, math.rad(90)),
			if i % 2 == 0 then HAT else HAT:Lerp(DARK, 0.45),
			CLOTH
		)
		at *= CFrame.Angles(0, 0, math.rad(if i < 5 then 5 else -14)) * CFrame.new(0, 0.62, 0)
	end
	-- The lantern hangs straight down from the tip.
	local tip = at.Position
	Kit.beam(model, tip, tip - Vector3.new(0, 1.2, 0), 0.14, IRON, METAL)
	local lamp = CFrame.new(tip - Vector3.new(0, 1.9, 0)) * frame.Rotation
	Kit.light(Kit.neon(model, Vector3.new(1.1, 1.4, 1.1), lamp, GHOST), GHOST, 28, 1.8)
	Kit.part(model, Vector3.new(1.4, 0.25, 1.4), lamp * CFrame.new(0, 0.8, 0), IRON, METAL)
	-- A patch, and stars on the cloth.
	for i, turn in { 100, 180, 250 } do
		local star = out(yard, turn, 3.35, 23.2) * CFrame.Angles(math.rad(14), 0, math.rad(45))
		Kit.neon(model, Vector3.new(0.7, 0.7, 0.3), star, if i == 2 then GHOST else FIRE)
	end
end

-- Lit window with a cross and a crooked gable.
local function window(yard: Yard, turn: number, y: number, lean: number, light: Color3)
	local at = out(yard, turn, 3.4, y) * CFrame.Angles(0, 0, math.rad(lean))
	Kit.part(yard.model, Vector3.new(2.3, 3.1, 0.6), at, DARK, WOOD)
	Kit.neon(yard.model, Vector3.new(1.6, 2.4, 0.7), at, light)
	Kit.part(yard.model, Vector3.new(0.22, 2.4, 0.8), at, DARK, WOOD)
	Kit.part(yard.model, Vector3.new(1.6, 0.22, 0.8), at, DARK, WOOD)
	local gable = at * CFrame.new(0, 1.5, -0.1) * CFrame.Angles(0, math.rad(90), 0)
	fang(yard, gable, 1, 3, 1.3, PLANK, WOOD)
end

local function coffin(yard: Yard, turn: number)
	local axis = out(yard, turn, 4.5, 0)
	local function piece(size: Vector3, y: number, z: number, color: Color3, stuff: Enum.Material)
		return Kit.part(yard.model, size, axis * CFrame.new(0, y, -z), color, stuff)
	end
	piece(Vector3.new(2, 5.4, 1.8), 5, 0, COFFIN, WOOD).Name = Parts.SOLID
	piece(Vector3.new(2.6, 2.6, 1.8), 8.9, 0, COFFIN, WOOD)
	piece(Vector3.new(1.9, 1.5, 1.8), 10.9, 0, COFFIN, WOOD)
	piece(Vector3.new(2.7, 0.3, 1.9), 7.7, 0, GOLD, METAL)
	piece(Vector3.new(2.1, 0.3, 1.9), 3.2, 0, GOLD, METAL)
	piece(Vector3.new(0.4, 3.4, 0.2), 8.1, 0.95, GHOST, NEON)
	piece(Vector3.new(1.5, 0.4, 0.2), 8.9, 0.95, GHOST, NEON)
	-- A ghost light on top.
	local flame = axis * CFrame.new(0, 11.6, 0)
	Parts.fang(yard, flame, 0.9, 1.1, 1.9, GHOST, NEON)
	engine(yard, axis * Vector3.new(0, 1.1, 0), 1.05, 0.5, 2)
end

-- Bat wing: an arm, three fingers and the skin between them.
local function wing(yard: Yard, turn: number)
	local function at(radius: number, y: number): Vector3
		return out(yard, turn, radius, y).Position
	end
	local root, elbow = at(3.2, 13.4), at(6.2, 19)
	local tips = { at(9.2, 16.6), at(8.6, 12.4), at(6.4, 10.4), at(3.4, 10.2) }
	Kit.beam(yard.model, root, elbow, 0.65, DARK, PLAIN)
	for i, tip in tips do
		if i < 4 then
			Kit.beam(yard.model, elbow, tip, 0.4, DARK, PLAIN)
			Parts.web(yard, elbow, tip, tips[i + 1], 0.2, SKIN, CLOTH)
		end
	end
	Parts.web(yard, elbow, tips[4], root, 0.2, SKIN, CLOTH)
	local claw = CFrame.new(elbow) * yard.frame.Rotation
	fang(yard, claw, 0.4, 0.7, 1.5, GOLD, METAL)
	Kit.beam(yard.model, elbow, tips[1], 0.2, GHOST, NEON)
end

local function pumpkin(yard: Yard)
	local model = yard.model
	local at = out(yard, 0, 3.9, 15.4)
	for _, x in { -1.25, 1.25, 0 } do
		local width = if x == 0 then 2.6 else 2.3
		local size = Vector3.new(width, if x == 0 then 4 else 3.7, 3.6)
		Kit.ellipsoid(model, size, at * CFrame.new(x, 0, 0), PUMPKIN, PLAIN)
	end
	local stalk = at * CFrame.new(0.2, 2.1, 0) * CFrame.Angles(0, 0, math.rad(-18))
	Kit.part(model, Vector3.new(0.6, 1, 0.6), stalk, rgb(88, 130, 58), PLAIN)
	local front = at * CFrame.new(0, 0, -1.72)
	for _, side in { -1, 1 } do
		local eye = front * CFrame.new(side * 0.85, 0.35, 0.15)
		local slant = CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(side * 16), 0, 0)
		fang(yard, eye * slant, 0.4, 1, 1, FIRE, NEON)
	end
	-- Grin of light with two teeth.
	for i = -2, 2 do
		local y = -0.95 + math.abs(i) * 0.22
		local bit = front * CFrame.new(i * 0.55, y, 0.05 + math.abs(i) * 0.12)
		if math.abs(i) ~= 1 then
			Kit.neon(model, Vector3.new(0.6, 0.65, 0.4), bit, FIRE)
		else
			Kit.neon(model, Vector3.new(0.6, 0.3, 0.4), bit * CFrame.new(0, -0.2, 0), FIRE)
		end
	end
	-- Planks around it, nailed on in a hurry.
	for i, place in { Vector3.new(-2.3, 18, 24), Vector3.new(2.2, 12.6, -20) } do
		local plank = yard.frame
			* CFrame.new(place.X, place.Y, -3)
			* CFrame.Angles(0, math.rad(if i == 1 then 32 else -32), math.rad(place.Z))
		Kit.part(model, Vector3.new(2.8, 0.7, 0.4), plank, PLANK, WOOD)
	end
end

return function(yard: Yard)
	local model = yard.model
	Parts.skirt(yard, DARK, GHOST, WOOD)
	hat(yard)
	pumpkin(yard)
	window(yard, 62, 16.6, 7, FIRE)
	window(yard, 300, 17, -8, GHOST)
	window(yard, 128, 17.2, -6, GHOST)
	window(yard, 232, 16.4, 9, FIRE)
	wing(yard, 90)
	wing(yard, 270)
	for i = 0, 3 do
		coffin(yard, 45 + 90 * i)
	end
	engine(yard, yard.frame * Vector3.new(0, 1.7, 0), 2.3, 1, 4)

	-- Attic room with a chimney on the back.
	local attic = out(yard, 180, 4.4, 11.2) * CFrame.Angles(0, 0, math.rad(-4))
	Kit.part(model, Vector3.new(3.4, 4.6, 2.6), attic, PLANK, WOOD)
	Kit.neon(model, Vector3.new(1.3, 1.7, 2.8), attic * CFrame.new(0, 0.2, 0), FIRE)
	Kit.part(model, Vector3.new(0.2, 1.7, 2.9), attic * CFrame.new(0, 0.2, 0), DARK, WOOD)
	local roof = attic * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, math.rad(90), 0)
	fang(yard, roof, 3.2, 4.6, 2.4, DARK, WOOD)
	local chimney = attic * CFrame.new(1.2, 4, -0.5)
	Kit.part(model, Vector3.new(0.9, 3, 0.9), chimney, rgb(122, 72, 70), Enum.Material.Brick)

	-- Legs like those of a spider.
	for turn = 90, 270, 90 do
		Parts.horn(yard, {
			out(yard, turn, 3.2, 5.6).Position,
			out(yard, turn, 6.8, 7.4).Position,
			out(yard, turn, 8.5, 3.6).Position,
			out(yard, turn, 7.9, 0.6).Position,
		}, 1.1, 0.7, IRON, METAL)
		Kit.neon(model, Vector3.one * 1.1, out(yard, turn, 6.8, 7.4), GHOST)
		Kit.disc(model, 0.95, 0.45, out(yard, turn, 7.9, 0.65).Position, DARK, METAL)
	end
	-- Lanterns under the brim.
	for _, turn in { 28, 90, 180, 270, 332 } do
		local top = out(yard, turn, 5.1, 20)
		Kit.beam(model, top.Position, top * Vector3.new(0, -1, 0), 0.12, IRON, METAL)
		Kit.neon(model, Vector3.new(0.7, 1, 0.7), top * CFrame.new(0, -1.5, 0), FIRE)
	end
end
