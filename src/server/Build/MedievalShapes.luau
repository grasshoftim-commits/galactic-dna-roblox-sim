--!strict
-- Shapes for the medieval planet: towers, half-timbered houses, tents, archers, siege engines and
-- trees. What looks somewhere looks along -Z of its frame; every frame stands on the ground.
-- The simple parts are only bumped into: players see the things of Shared.WorldPlates instead.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local DesertShapes = require(script.Parent.DesertShapes) -- has the smooth pyramid
local Kit = require(script.Parent.Kit)
local MedievalMap = require(ReplicatedStorage.Shared.Util.MedievalMap)

local MedievalShapes = {}

local rgb = Color3.fromRGB
local STONE = rgb(178, 174, 170)
local STONE_DARK = rgb(128, 126, 134)
local STONE_PALE = rgb(214, 208, 198)
local WOOD = rgb(126, 80, 46)
local WOOD_DARK = rgb(84, 52, 34)
local PLASTER = rgb(250, 234, 200)
local STRAW = rgb(244, 200, 84)
local RED = rgb(214, 44, 52)
local BLUE = rgb(38, 86, 214)
local GOLD = rgb(255, 196, 50)
local GREEN = rgb(66, 150, 62)
local LEAF = rgb(96, 180, 66)
local PINE = rgb(36, 112, 70)
local IRON = rgb(78, 82, 98)
local WARM = rgb(255, 176, 70)
local MAGIC = rgb(90, 220, 255)
local BONE = rgb(244, 236, 212)

MedievalShapes.STONE = STONE
MedievalShapes.STONE_DARK = STONE_DARK
MedievalShapes.STONE_PALE = STONE_PALE
MedievalShapes.WOOD = WOOD
MedievalShapes.WOOD_DARK = WOOD_DARK
MedievalShapes.STRAW = STRAW
MedievalShapes.RED = RED
MedievalShapes.BLUE = BLUE
MedievalShapes.GOLD = GOLD
MedievalShapes.GREEN = GREEN
MedievalShapes.LEAF = LEAF
MedievalShapes.IRON = IRON
MedievalShapes.WARM = WARM
MedievalShapes.MAGIC = MAGIC

local COBBLE = Enum.Material.Cobblestone
local PLANKS = Enum.Material.WoodPlanks
local TIMBER = Enum.Material.Wood
local CLOTH = Enum.Material.Fabric
local SHINGLES = Enum.Material.ClayRoofTiles
local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local GRASS = Enum.Material.Grass

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up
MedievalShapes.ghost = ghost
MedievalShapes.up = up

-- Pointed roof; `frame` is the middle of its bottom. A second one, turned, gives it eight sides.
function MedievalShapes.spire(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	color: Color3,
	eight: boolean?
)
	local turns = if eight then { 0, math.pi / 4 } else { 0 }
	for i, turn in turns do
		local tint = if i == 1 then color else color:Lerp(Color3.new(), 0.14)
		local at = frame * CFrame.Angles(0, turn, 0)
		for _, p in DesertShapes.pyramid(root, at, width, height, tint, SHINGLES) do
			p.CanCollide = false
		end
	end
	local tip = frame * CFrame.new(0, height, 0)
	trim(root, V(1.8, 1.8, 1.8), tip * CFrame.Angles(0.8, 0.6, 0), GOLD, METAL)
end

-- Cloth on a pole; the pole stands on the frame.
function MedievalShapes.flag(root: Instance, frame: CFrame, height: number, color: Color3)
	local look = if color.B > color.R then "medieval_flag2" else "medieval_flag1"
	root = Kit.look(root, look, frame, Vector3.one * (height / 20))
	trim(root, V(0.7, height, 0.7), frame * CFrame.new(0, height / 2, 0), WOOD_DARK, TIMBER)
	local long = height * 0.62
	local cloth = frame * CFrame.new(long / 2 + 0.3, height * 0.78, 0)
	trim(root, V(long, height * 0.36, 0.4), cloth, color, CLOTH)
end

-- Hanging banner with a simple coat of arms; `frame` is its middle.
function MedievalShapes.banner(
	root: Instance,
	frame: CFrame,
	width: number,
	height: number,
	color: Color3
)
	trim(root, V(width, height, 0.4), frame, color, CLOTH)
	trim(root, V(width + 1.4, 0.8, 0.8), frame * CFrame.new(0, height / 2, 0), GOLD, METAL)
	local mark = frame * CFrame.new(0, height * 0.1, -0.25)
	trim(root, V(width * 0.22, width * 0.9, 0.3), mark, GOLD)
	trim(root, V(width * 0.72, width * 0.22, 0.3), mark * CFrame.new(0, width * 0.12, 0), GOLD)
	local tail = frame * CFrame.new(0, -height / 2, 0) * CFrame.Angles(0, 0, math.pi / 4)
	trim(root, V(width * 0.7, width * 0.7, 0.36), tail, color, CLOTH)
end

-- Round tower with battlements; with `roof` it gets a pointed one. Returns its parts, `plain` ones
-- belong to a larger thing.
function MedievalShapes.tower(
	root: Instance,
	foot: Vector3,
	radius: number,
	height: number,
	look: number,
	roof: Color3?,
	plain: boolean?
): Instance
	local frame = CFrame.new(foot) * CFrame.Angles(0, look, 0)
	if not plain then
		local wide, high = radius / 13, height / 66
		if roof then
			wide, high = radius / 10, height / 80
		end
		local name = if roof then "medieval_spire" else "medieval_tower"
		root = Kit.look(root, name, frame, V(wide, high, wide))
	end
	disc(root, radius, height, up(foot, height / 2), STONE, COBBLE)
	disc(root, radius * 1.14, height * 0.1, up(foot, height * 0.05), STONE_DARK, COBBLE)
	disc(root, radius * 1.18, 5, up(foot, height - 2.6), STONE_PALE, COBBLE)
	ghost(disc(root, radius * 1.06, 2.4, up(foot, height * 0.55), STONE_DARK, COBBLE))
	-- A roof hides most of them.
	local count = if roof then 7 elseif radius > 11 then 10 else 8
	for i = 1, count do
		local at = frame
			* CFrame.Angles(0, i / count * math.pi * 2, 0)
			* CFrame.new(0, height + 1.9, -radius * 1.1)
		part(root, V(radius * 0.4, 4, 2), at, STONE_PALE, COBBLE)
	end
	for i = -1, 1 do
		local slit = frame
			* CFrame.Angles(0, i * 0.7, 0)
			* CFrame.new(0, height * (0.38 + math.abs(i) * 0.3), -radius)
		trim(root, V(1.8, 6, 0.8), slit, WARM, NEON)
	end
	if roof then
		disc(root, radius * 0.86, 9, up(foot, height + 4), STONE, COBBLE)
		local at = CFrame.new(up(foot, height + 8))
		MedievalShapes.spire(root, at, radius * 2.1, radius * 2.7, roof, true)
	end
	return root
end

-- Straight wall with battlements on its outer side (-Z); `from` and `to` lie on the ground.
function MedievalShapes.wall(
	root: Instance,
	from: Vector3,
	to: Vector3,
	height: number,
	thick: number,
	banners: { Color3 }
)
	local long = (to - from).Magnitude
	local frame = CFrame.lookAt((from + to) / 2, to) * CFrame.Angles(0, math.pi / 2, 0)
	root = Kit.look(root, "medieval_wall", frame, V(long / 62, height / 42, thick / 12))
	part(root, V(long, height, thick), frame * CFrame.new(0, height / 2, 0), STONE, COBBLE)
	local foot = frame * CFrame.new(0, height * 0.07, 0)
	part(root, V(long, height * 0.14, thick + 3), foot, STONE_DARK, COBBLE)
	local ledge = frame * CFrame.new(0, height - 1.4, -1)
	part(root, V(long, 2.4, thick + 1.6), ledge, STONE_PALE, COBBLE)
	local count = math.floor(long / 8)
	for i = 1, count do
		local x = (i - (count + 1) / 2) * long / count
		local at = frame * CFrame.new(x, height + 1.6, -thick / 2)
		part(root, V(4.2, 3.6, 2), at, STONE_PALE, COBBLE)
	end
	for i, color in banners do
		local x = (i - (#banners + 1) / 2) * long / #banners
		local at = frame * CFrame.new(x, height * 0.56, -thick / 2 - 0.5)
		MedievalShapes.banner(root, at, 8, height * 0.46, color)
	end
end

-- Flames and light around a part.
function MedievalShapes.fire(flame: BasePart)
	Kit.emitter(flame, {
		Name = "Flame",
		Texture = Kit.FIRE,
		Rate = 12,
		Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(4, 7),
		SpreadAngle = Vector2.new(10, 10),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(2.6, 0.3),
		Color = ColorSequence.new(rgb(255, 210, 120), rgb(255, 90, 30)),
	})
	Kit.light(flame, WARM, 28, 1.4)
end

-- Torch on a post, or on a wall without one.
function MedievalShapes.torch(root: Instance, frame: CFrame, height: number, fire: boolean)
	if height > 0 then
		part(root, V(1.2, height, 1.2), frame * CFrame.new(0, height / 2, 0), WOOD_DARK, TIMBER)
	end
	root = Kit.look(root, "medieval_torch", frame * CFrame.new(0, height, 0))
	local bowl = frame * CFrame.new(0, height + 0.6, 0)
	trim(root, V(2.6, 1.4, 2.6), bowl, IRON, METAL)
	local flame = trim(root, V(1.6, 2.4, 1.6), bowl * CFrame.new(0, 1.6, 0), WARM, NEON)
	if fire then
		MedievalShapes.fire(flame)
	end
end

-- One of the throwers: clients swing the model "Arm", see StrikeFx.
function MedievalShapes.archer(root: Instance, frame: CFrame, index: number)
	local figure = Kit.taggedModel(root, "Archer", Contract.TAG_THROWER)
	local tunic = if index % 2 == 0 then RED else BLUE
	local skin = rgb(255, 208, 160)
	local function block(size: Vector3, x: number, y: number, z: number, color: Color3): Part
		return trim(figure, size, frame * CFrame.new(x, y, z), color)
	end
	block(V(2.9, 2.4, 1.5), 0, 1.2, 0, WOOD_DARK)
	block(V(3.2, 3.2, 2), 0, 4, 0, tunic)
	block(V(3.4, 0.5, 2.2), 0, 2.9, 0, GOLD)
	block(V(2.2, 2, 2), 0, 6.6, 0, skin)
	-- Hood, eyes and quiver.
	block(V(2.6, 1, 2.6), 0, 7.6, 0.1, tunic)
	block(V(1.5, 0.4, 0.2), 0, 6.7, -1.05, Kit.DARK)
	trim(
		figure,
		V(1.2, 3.4, 1.2),
		frame * CFrame.new(-0.6, 4.8, 1.5) * CFrame.Angles(0, 0, 0.4),
		WOOD
	)
	-- The left arm draws the string.
	local elbow = frame * CFrame.new(-1.6, 5, -0.8) * CFrame.Angles(0.9, -0.5, 0)
	trim(figure, V(1, 2.6, 1), elbow, tunic)

	local arm = Instance.new("Model")
	arm.Name = "Arm"
	local shoulder = frame * CFrame.new(MedievalMap.SHOULDER)
	local function limb(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
		return trim(arm, size, shoulder * at, color, material)
	end
	local reach = (MedievalMap.BOW - MedievalMap.SHOULDER).Magnitude
	local sleeve = limb(V(1.1, 1.1, 2.6), CFrame.new(0, 0, -1), tunic)
	limb(V(1, 1, 1), CFrame.new(0, 0, -reach + 0.6), skin)
	limb(V(0.6, 2.6, 0.6), CFrame.new(0, 0, -reach), WOOD, TIMBER)
	for _, side in { -1, 1 } do
		local tip = CFrame.new(0, side * 2.3, -reach + 0.6) * CFrame.Angles(side * 0.55, 0, 0)
		limb(V(0.5, 2.6, 0.5), tip, WOOD, TIMBER)
	end
	limb(V(0.15, 6.4, 0.15), CFrame.new(0, 0, -reach + 1.5), rgb(255, 250, 230))
	limb(V(0.25, 0.25, 3.8), CFrame.new(0, 0.3, -reach + 0.4), STRAW)
	limb(V(0.6, 0.6, 0.8), CFrame.new(0, 0.3, -reach - 1.7), WARM, NEON)
	arm.PrimaryPart = sleeve
	sleeve.PivotOffset = sleeve.CFrame:ToObjectSpace(shoulder)
	arm.Parent = figure
	figure.WorldPivot = frame
end

-- Wooden tower of the archers: four long posts with braces, a cabin below and a roof on top. Only
-- its foot is stone.
function MedievalShapes.watchTower(root: Instance, frame: CFrame, height: number, color: Color3)
	root = Kit.look(root, "medieval_watch", frame, V(1, height / 44, 1))
	local cabin = height * 0.34
	part(root, V(13, 2.4, 13), frame * CFrame.new(0, 1.2, 0), STONE_DARK, COBBLE)
	part(root, V(9.6, cabin, 9.6), frame * CFrame.new(0, cabin / 2 + 2, 0), WOOD, PLANKS)
	trim(root, V(11.6, 1, 11.6), frame * CFrame.new(0, cabin + 2, 0), WOOD_DARK, TIMBER)
	trim(root, V(3.6, 6, 0.6), frame * CFrame.new(0, 5.4, -4.8), WOOD_DARK, PLANKS)
	trim(root, V(2, 2.4, 0.6), frame * CFrame.new(0, cabin - 1, -4.8), WARM, NEON)
	local top = height + 12.8
	for _, x in { -1, 1 } do
		for _, z in { -1, 1 } do
			local foot = frame * V(x * 5.4, 0, z * 5.4)
			Kit.beam(root, foot, frame * V(x * 7, top, z * 7), 1.5, WOOD_DARK, TIMBER)
		end
	end
	part(root, V(16, 1.4, 16), frame * CFrame.new(0, height - 0.7, 0), WOOD, PLANKS)
	for i = 0, 3 do
		local face = frame * CFrame.Angles(0, i * math.pi / 2, 0)
		local rail = face * CFrame.new(0, height + 1.5, -7.4)
		part(root, V(15, 2.8, 0.8), rail, if i % 2 == 0 then WOOD else WOOD_DARK, PLANKS)
		local low, high = face * V(-5.8, cabin + 3, -6), face * V(6.2, height - 2, -6.6)
		ghost(Kit.beam(root, low, high, 1, WOOD_DARK, TIMBER))
	end
	MedievalShapes.spire(root, frame * CFrame.new(0, height + 12.6, 0), 19, 13, color)
	local cloth = frame * CFrame.new(0, height - 7, -7.8)
	trim(root, V(6, 12, 0.4), cloth, color, CLOTH)
	trim(root, V(3.4, 3.4, 0.6), cloth * CFrame.Angles(0, 0, math.pi / 4), GOLD)
	-- The ladder leans at the back.
	local ladder = frame * CFrame.new(3, height / 2, 7.6) * CFrame.Angles(-0.05, 0, 0)
	trim(root, V(2.6, height, 0.5), ladder, WOOD, PLANKS)
end

-- Half-timbered house with a steep roof.
function MedievalShapes.house(root: Instance, frame: CFrame, height: number, index: number)
	local look = if index % 2 == 0 then "medieval_house1" else "medieval_house2"
	root = Kit.look(root, look, frame, V(1, height / 28, 1))
	local roofs = { rgb(190, 70, 50), rgb(70, 96, 168), rgb(150, 60, 110), rgb(206, 128, 48) }
	local roof = roofs[index % #roofs + 1]
	local wide, deep, wall = 18, 21, height * 0.56
	part(root, V(wide, 3, deep), frame * CFrame.new(0, 1.5, 0), STONE_DARK, COBBLE)
	part(root, V(wide - 1, wall, deep - 1), frame * CFrame.new(0, wall / 2, 0), PLASTER)
	-- The upper floor sticks out.
	local floor = frame * CFrame.new(0, wall * 0.78, 0)
	part(root, V(wide + 1.6, wall * 0.5, deep + 1.6), floor, PLASTER)
	trim(root, V(wide + 2.2, 1, deep + 2.2), frame * CFrame.new(0, wall * 0.53, 0), WOOD_DARK)
	trim(root, V(wide + 2.2, 1, deep + 2.2), frame * CFrame.new(0, wall * 1.02, 0), WOOD_DARK)
	for _, z in { -1, 1 } do
		local face = frame * CFrame.new(0, wall * 0.78, z * (deep / 2 + 0.95))
		for x = -2, if z < 0 then 2 else -3 do -- only the front
			trim(root, V(0.9, wall * 0.5, 0.5), face * CFrame.new(x * wide * 0.25, 0, 0), WOOD_DARK)
		end
		for _, x in if z < 0 then { -1, 1 } else {} do
			local brace = face * CFrame.new(x * wide * 0.375, 0, 0) * CFrame.Angles(0, 0, x * 0.6)
			trim(root, V(0.8, wall * 0.54, 0.4), brace, WOOD_DARK)
		end
		local window = face * CFrame.new(0, 0, z * 0.2)
		trim(root, V(3, 3.4, 0.6), window * CFrame.new(-wide * 0.125, 0, 0), WARM, NEON)
		trim(root, V(3, 3.4, 0.6), window * CFrame.new(wide * 0.125, 0, 0), WARM, NEON)
	end
	-- Roof out of two wedges; its ridge runs along Z.
	local high = height - wall
	for _, side in { -1, 1 } do
		local at = frame
			* CFrame.new(side * (wide + 5) / 4, wall + high / 2, 0)
			* CFrame.Angles(0, -side * math.pi / 2, 0)
		Kit.wedge(root, V(deep + 5, high, (wide + 5) / 2), at, roof, SHINGLES)
	end
	trim(root, V(1.4, 1.2, deep + 6), frame * CFrame.new(0, height, 0), WOOD_DARK, TIMBER)
	part(root, V(3.4, high + 5, 3.4), frame * CFrame.new(5, wall + high / 2 + 2, 5), STONE, COBBLE)
	local door = frame * CFrame.new(0, 4.4, -deep / 2)
	trim(root, V(5.4, 7.4, 0.8), door, WOOD, PLANKS)
	trim(root, V(6.6, 0.9, 1.2), door * CFrame.new(0, 4, 0), WOOD_DARK)
	-- Flowers below one side, barrels at the other one.
	trim(root, V(1.6, 1.8, 8), frame * CFrame.new(-wide / 2 - 0.8, 1, 0), LEAF, GRASS)
	trim(
		root,
		V(1.8, 0.7, 7),
		frame * CFrame.new(-wide / 2 - 0.8, 2, 0),
		if index % 2 == 0 then RED else GOLD
	)
	disc(root, 1.6, 4, frame * V(wide / 2 + 1.8, 2, -5), WOOD, PLANKS)
end

function MedievalShapes.forge(root: Instance, frame: CFrame, height: number)
	MedievalShapes.house(root, frame * CFrame.new(0, 0, 4), height, 3)
	local yard = frame * CFrame.new(0, 0, -11)
	root = Kit.look(root, "medieval_forge", yard)
	trim(
		root,
		V(22, 0.8, 8),
		yard * CFrame.new(0, 10, 0) * CFrame.Angles(-0.22, 0, 0),
		WOOD,
		PLANKS
	)
	part(root, V(5, 4, 4), yard * CFrame.new(-6, 2, 0), STONE_DARK, COBBLE)
	trim(root, V(4, 0.8, 3), yard * CFrame.new(-6, 4.3, 0), WARM, NEON)
	part(root, V(2.2, 2.4, 2.2), yard * CFrame.new(3, 1.2, 0), WOOD_DARK, TIMBER)
	part(root, V(5.4, 1.6, 2.4), yard * CFrame.new(3, 3.2, 0), IRON, METAL)
	trim(root, V(0.6, 0.3, 5), yard * CFrame.new(3.6, 4.2, 0), MAGIC, NEON)
end

function MedievalShapes.mill(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_mill", frame, V(1, height / 56, 1))
	for i = 0, 4 do
		local y = height * 0.76 * (i + 0.5) / 5
		local tint = if i == 0 then STONE_DARK else PLASTER
		disc(
			root,
			11.5 - i * 1.1,
			height * 0.76 / 5,
			frame * V(0, y, 0),
			tint,
			if i == 0 then COBBLE else nil
		)
		ghost(
			disc(root, 11.6 - i * 1.1, 0.9, frame * V(0, y + height * 0.07, 0), WOOD_DARK, TIMBER)
		)
	end
	MedievalShapes.spire(root, frame * CFrame.new(0, height * 0.76, 0), 17, height * 0.3, RED, true)
	trim(root, V(5, 9, 1), frame * CFrame.new(0, 4.5, -11.3), WOOD, PLANKS)
	trim(root, V(3, 4, 1), frame * CFrame.new(0, height * 0.42, -9.2), WARM, NEON)
end

-- The sails of the mill, which the clients keep turning around its axle.
function MedievalShapes.sails(root: Instance, frame: CFrame, height: number)
	local holder = Kit.taggedModel(root, "Sails", Contract.TAG_SPINNER)
	holder:SetAttribute("Range", 420)
	holder:SetAttribute("Speed", 0.45)
	local model = Instance.new("Model")
	model.Name = "Sails"
	local hub = frame * CFrame.new(0, height * 0.72, -15.4)
	local long = height * 0.5
	trim(model, V(2.4, 2.4, 7), hub * CFrame.new(0, 0, 3), WOOD_DARK)
	trim(model, V(3.8, 3.8, 2), hub * CFrame.Angles(0, 0, math.pi / 4), WOOD)
	trim(model, V(1.8, 1.8, 2.8), hub, GOLD)
	for i = 0, 3 do
		local sail = hub * CFrame.Angles(0, 0, i * math.pi / 2)
		trim(model, V(1.1, long, 1), sail * CFrame.new(0, long / 2, 0), WOOD_DARK)
		local cloth = sail * CFrame.new(2.9, long * 0.6, 0.1)
		local tint = if i % 2 == 0 then RED else rgb(255, 246, 226)
		trim(model, V(4.8, long * 0.74, 0.35), cloth, tint)
		trim(model, V(0.6, long * 0.78, 0.7), cloth * CFrame.new(2.5, 0, 0), WOOD)
		for k = -1, 1 do
			trim(model, V(5.6, 0.6, 0.8), cloth * CFrame.new(-0.1, k * long * 0.36, 0), WOOD)
		end
	end
	-- It turns around the Y axis of its pivot.
	model.WorldPivot = hub * CFrame.Angles(math.pi / 2, 0, 0)
	model.Parent = holder
end

function MedievalShapes.well(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_well", frame, V(1, height / 13, 1))
	disc(root, 4.4, 4, frame * V(0, 2, 0), STONE, COBBLE)
	ghost(disc(root, 3.4, 0.2, frame * V(0, 4.05, 0), rgb(40, 130, 220)))
	for _, x in { -3.6, 3.6 } do
		part(root, V(0.9, height, 0.9), frame * CFrame.new(x, height / 2, 0), WOOD_DARK, TIMBER)
	end
	ghost(Kit.tube(root, 8, 0.6, frame * CFrame.new(0, height * 0.7, 0), WOOD, TIMBER))
	trim(root, V(1.8, 2, 1.8), frame * CFrame.new(0, height * 0.46, 0), WOOD, PLANKS)
	MedievalShapes.spire(root, frame * CFrame.new(0, height, 0), 11, 6, RED)
end

-- Stall of the market with a striped awning and its goods.
function MedievalShapes.tent(root: Instance, frame: CFrame, height: number, index: number)
	root = Kit.look(root, "medieval_stall", frame, V(1, height / 16, 1))
	local tints = { RED, BLUE, rgb(60, 170, 90), rgb(240, 130, 40), rgb(150, 70, 210) }
	local tint = tints[index % #tints + 1]
	for _, x in { -6, 6 } do
		for _, z in { -4, 4 } do
			local high = height * (if z < 0 then 0.62 else 0.8)
			part(root, V(0.8, high, 0.8), frame * CFrame.new(x, high / 2, z), WOOD_DARK, TIMBER)
		end
	end
	local awning = frame * CFrame.new(0, height * 0.74, 0) * CFrame.Angles(-0.3, 0, 0)
	for i = -2, 2 do
		local stripe = if i % 2 == 0 then tint else rgb(255, 250, 238)
		trim(root, V(3, 0.6, 12), awning * CFrame.new(i * 3, 0, 0), stripe, CLOTH)
	end
	trim(root, V(15, 2, 0.4), awning * CFrame.new(0, -1, -6), tint, CLOTH)
	part(root, V(13, 3.4, 4), frame * CFrame.new(0, 1.7, -3), WOOD, PLANKS)
	local goods = { rgb(230, 50, 50), rgb(255, 170, 40), rgb(120, 210, 70), rgb(255, 220, 110) }
	for i = 0, 3 do
		local basket = frame * CFrame.new(i * 3.2 - 4.8, 4, -3)
		trim(root, V(2.4, 1.6, 2.6), basket, goods[(i + index) % 4 + 1])
	end
end

-- Round tent of a knight.
function MedievalShapes.pavilion(root: Instance, frame: CFrame, height: number, tint: Color3)
	root = Kit.look(root, "medieval_pavilion", frame, V(1, height / 24, 1))
	disc(root, 8, height * 0.5, frame * V(0, height * 0.25, 0), rgb(255, 248, 234), CLOTH)
	for i = 0, 3 do
		local face = frame * CFrame.Angles(0, (i + 0.5) * math.pi / 2, 0)
		trim(
			root,
			V(4.4, height * 0.5, 1.2),
			face * CFrame.new(0, height * 0.25, -7.6),
			tint,
			CLOTH
		)
	end
	trim(root, V(4, height * 0.4, 1), frame * CFrame.new(0, height * 0.2, -7.8), WOOD_DARK, CLOTH)
	MedievalShapes.spire(root, frame * CFrame.new(0, height * 0.5, 0), 17, height * 0.5, tint, true)
end

-- A knight on his pedestal, with a sword that glows.
function MedievalShapes.statue(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_statue", frame, V(1, height / 40, 1))
	disc(root, 14, 1.6, frame * V(0, 0.8, 0), STONE_DARK, COBBLE)
	local pool =
		ghost(disc(root, 12.6, 0.3, frame * V(0, 1.7, 0), rgb(60, 170, 235), Enum.Material.Glass))
	pool.Reflectance = 0.2
	part(root, V(11, 10, 11), frame * CFrame.new(0, 5, 0), STONE_PALE, COBBLE)
	part(root, V(12.6, 1.4, 12.6), frame * CFrame.new(0, 10.4, 0), STONE, COBBLE)
	local s = (height - 11) / 24
	local function block(size: Vector3, at: Vector3, color: Color3, material: Enum.Material?)
		part(root, size * s, frame * CFrame.new(at * s + V(0, 11, 0)), color, material)
	end
	for _, x in { -2.4, 2.4 } do
		block(V(3.6, 7, 4), V(x, 3.5, 0), IRON, METAL)
	end
	block(V(9, 8.4, 5), V(0, 11, 0), STONE_PALE, METAL)
	block(V(4, 8.6, 5.4), V(0, 10.6, 0), BLUE, CLOTH)
	block(V(5.4, 5.4, 5.4), V(0, 18, 0), IRON, METAL)
	block(V(5.6, 0.9, 5.8), V(0, 18.4, 0), WARM, NEON)
	block(V(1.4, 3.4, 5), V(0, 21.6, 0.6), RED, CLOTH)
	block(V(3.4, 7, 3.4), V(-6, 11, 0), IRON, METAL)
	block(V(7, 9, 1.2), V(-6, 9, -3), RED)
	block(V(1.4, 7, 1.4), V(-6, 9, -3.2), GOLD)
	block(V(3.4, 3.4, 7), V(6, 13, -3), IRON, METAL)
	block(V(2, 5, 2), V(6, 13, -7.4), WOOD_DARK)
	block(V(6, 1.2, 2), V(6, 15.8, -7.4), GOLD, METAL)
	trim(
		root,
		V(2.2, 14, 1) * s,
		frame * CFrame.new(V(6, 23.4, -7.4) * s + V(0, 11, 0)),
		MAGIC,
		NEON
	)
end

function MedievalShapes.pine(root: Instance, foot: Vector3, height: number, turn: number)
	local stand = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	root = Kit.look(root, "medieval_pine", stand, Vector3.one * (height / 40))
	disc(root, height * 0.035, height * 0.24, up(foot, height * 0.12), WOOD_DARK, TIMBER)
	for i = 0, 2 do
		local frame = CFrame.new(up(foot, height * (0.33 + i * 0.25)))
			* CFrame.Angles(0, turn + i * 0.6, 0)
		local wide = height * (0.46 - i * 0.14)
		trim(root, V(wide, height * 0.27, wide), frame, PINE:Lerp(LEAF, i * 0.2), GRASS)
	end
end

-- Old tree with a crown out of large blocks.
function MedievalShapes.oak(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_oak", frame, Vector3.one * (height / 46))
	part(root, V(6, height * 0.56, 6), frame * CFrame.new(0, height * 0.28, 0), WOOD, TIMBER)
	for i = 0, 3 do
		local out = frame * CFrame.Angles(0, i * math.pi / 2 + 0.4, 0)
		Kit.beam(root, out * V(0, 4, 0), out * V(0, 0, -8), 2.6, WOOD, TIMBER)
		Kit.beam(
			root,
			out * V(0, height * 0.42, 0),
			out * V(0, height * 0.66, -9),
			2.4,
			WOOD,
			TIMBER
		)
		local crown = out
			* CFrame.new(0, height * (0.7 + i % 2 * 0.08), -9)
			* CFrame.Angles(0.1, i, 0.1)
		trim(root, V(15, 11, 14), crown, if i % 2 == 0 then GREEN else LEAF, GRASS).CastShadow =
			true
	end
	trim(root, V(18, 13, 18), frame * CFrame.new(0, height * 0.9, 0), LEAF, GRASS).CastShadow = true
end

function MedievalShapes.catapult(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_catapult", frame, V(1, height / 24, 1))
	for _, x in { -5, 5 } do
		part(root, V(1.8, 2.4, 24), frame * CFrame.new(x, 4, 0), WOOD, TIMBER)
		Kit.beam(root, frame * V(x, 4, 7), frame * V(x, height * 0.62, -1), 1.8, WOOD_DARK, TIMBER)
		Kit.beam(root, frame * V(x, 4, -9), frame * V(x, height * 0.62, -1), 1.8, WOOD_DARK, TIMBER)
		for _, z in { -8, 8 } do
			local wheel = frame * CFrame.new(x * 1.4, 3.6, z)
			Kit.tube(root, 1.6, 3.6, wheel, WOOD_DARK, PLANKS)
		end
	end
	for _, z in { -9, 9 } do
		part(root, V(10, 1.6, 1.6), frame * CFrame.new(0, 4.4, z), WOOD_DARK, TIMBER)
	end
	part(root, V(13, 1.8, 1.8), frame * CFrame.new(0, height * 0.62, -1), IRON, METAL)
	local a, b = frame * V(0, 5, -5), frame * V(0, height, 8)
	Kit.beam(root, a, b, 1.8, WOOD, TIMBER)
	local spoon = CFrame.lookAt(b, b + (b - a))
	part(root, V(6, 2, 5), spoon * CFrame.new(0, -0.4, -2), WOOD_DARK, PLANKS)
	part(
		root,
		V(4.4, 4.4, 4.4),
		spoon * CFrame.new(0, 2, -2) * CFrame.Angles(0.4, 0.5, 0),
		STONE_DARK,
		COBBLE
	)
	trim(
		root,
		V(4.7, 1, 4.7),
		spoon * CFrame.new(0, 2, -2) * CFrame.Angles(0.4, 0.5, 0),
		WARM,
		NEON
	)
end

-- Rolling tower for storming a wall.
function MedievalShapes.siegeTower(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_siege", frame, V(1, height / 52, 1))
	for i = 0, 2 do
		local size = 19 - i * 2.4
		local y = 3 + (i + 0.5) * height * 0.3
		part(
			root,
			V(size, height * 0.3, size),
			frame * CFrame.new(0, y, 0),
			if i % 2 == 0 then WOOD else WOOD_DARK,
			PLANKS
		)
		local edge = frame * CFrame.new(0, y + height * 0.15, 0)
		trim(root, V(size + 1.4, 1.2, size + 1.4), edge, IRON, METAL)
		trim(root, V(3.4, 5, size + 0.6), frame * CFrame.new(0, y, 0), Kit.DARK)
	end
	local top = height * 0.9 + 3
	for i = 0, 3 do
		local side = frame * CFrame.Angles(0, i * math.pi / 2, 0) * CFrame.new(0, top + 2, -6.8)
		part(root, V(5, 4, 1.4), side * CFrame.new(-4, 0, 0), WOOD, PLANKS)
		part(root, V(5, 4, 1.4), side * CFrame.new(4, 0, 0), WOOD, PLANKS)
	end
	local ramp = frame * CFrame.new(0, height * 0.66 + 8, -13) * CFrame.Angles(0.5, 0, 0)
	trim(root, V(10, 1, 14), ramp, WOOD, PLANKS)
	MedievalShapes.flag(root, frame * CFrame.new(0, top, 0), 17, RED)
	for _, x in { -1, 1 } do
		for _, z in { -6, 6 } do
			Kit.tube(root, 2, 4, frame * CFrame.new(x * 10, 4, z), WOOD_DARK, PLANKS)
		end
	end
end

-- The sword that nobody could pull out so far.
function MedievalShapes.swordInStone(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_sword", frame, V(1, height / 42, 1))
	part(
		root,
		V(17, 9, 15),
		frame * CFrame.new(0, 3, 0) * CFrame.Angles(0.08, 0.4, 0.06),
		STONE_DARK,
		Enum.Material.Slate
	)
	part(
		root,
		V(11, 8, 10),
		frame * CFrame.new(1, 8, 0) * CFrame.Angles(-0.1, 1, 0.1),
		STONE,
		Enum.Material.Slate
	)
	local blade = frame * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, 0.1)
	local steel = height * 0.62
	part(
		root,
		V(4.6, steel, 1.2),
		blade * CFrame.new(0, 9 + steel / 2, 0),
		rgb(206, 222, 240),
		METAL
	)
	trim(root, V(1.2, steel, 1.5), blade * CFrame.new(0, 9 + steel / 2, 0), MAGIC, NEON)
	local guard = blade * CFrame.new(0, 9 + steel, 0)
	part(root, V(14, 2.2, 2.6), guard, GOLD, METAL)
	trim(root, V(2.6, 2.6, 3), guard * CFrame.Angles(0, 0, math.pi / 4), RED, NEON)
	part(root, V(2.2, 8, 2.2), guard * CFrame.new(0, 5, 0), WOOD_DARK, CLOTH)
	part(
		root,
		V(3.6, 3.6, 3.6),
		guard * CFrame.new(0, 10, 0) * CFrame.Angles(0.7, 0.6, 0),
		GOLD,
		METAL
	)
	local glow = trim(root, V(1, 1, 1), frame * CFrame.new(0, 14, 0), MAGIC)
	glow.Transparency = 1
	Kit.light(glow, MAGIC, 34, 2)
	Kit.emitter(glow, {
		Name = "Magic",
		Texture = Kit.SPARKLE,
		Rate = 8,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(3, 7),
		SpreadAngle = Vector2.new(60, 60),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(1.6, 0),
		Color = ColorSequence.new(MAGIC),
	})
end

-- What is left of a dragon.
function MedievalShapes.dragonBones(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_skeleton", frame, V(1, height / 22, 1))
	local chalk = Enum.Material.Limestone
	local function bone(a: Vector3, b: Vector3, thick: number)
		Kit.beam(root, frame * a, frame * b, thick, BONE, chalk)
	end
	part(root, V(8, 6, 8), frame * CFrame.new(0, 5, -11), BONE, chalk)
	part(root, V(6, 3, 9), frame * CFrame.new(0, 4.6, -18), BONE, chalk)
	part(root, V(5.4, 1.4, 9), frame * CFrame.new(0, 1, -17.4), BONE, chalk)
	for _, x in { -1, 1 } do
		bone(V(x * 2.8, 7, -9), V(x * 6, 14, -3), 1.8)
		trim(root, V(1.8, 1.8, 0.6), frame * CFrame.new(x * 2.3, 5.6, -15.1), RED, NEON)
		for i = 0, 2 do
			local tooth = frame * CFrame.new(x * 2.4, 2.6, -15.4 - i * 2.8)
			trim(root, V(0.8, 2, 0.8), tooth, rgb(255, 255, 255))
		end
	end
	local last = V(0, 5, -7)
	for i = 0, 4 do
		local top = V(0, height * (0.62 - i * 0.07), -2 + i * 5)
		bone(last, top, 2)
		last = top
		if i < 4 then
			for _, x in { -1, 1 } do
				local elbow = V(x * (8 - i), top.Y * 0.6, top.Z)
				bone(top, elbow, 1.2)
				bone(elbow, V(x * (6 - i), 0, top.Z + 1), 1.1)
			end
		end
	end
	bone(last, V(4, 0.6, 26), 1.4)
	for _, x in { -1, 1 } do
		-- Bones of the wings.
		local knee = V(x * 14, height * 0.95, 2)
		bone(V(0, height * 0.6, 0), knee, 1.4)
		for i = 0, 2 do
			bone(knee, V(x * (17 - i * 4), 1 + i * 2, 4 + i * 6), 0.9)
		end
	end
end

function MedievalShapes.crypt(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_crypt", frame, V(1, height / 20, 1))
	part(root, V(17, 2, 19), frame * CFrame.new(0, 1, 0), STONE_DARK, COBBLE)
	part(root, V(13, height * 0.6, 15), frame * CFrame.new(0, height * 0.3 + 1, 1), STONE, COBBLE)
	for _, x in { -5.6, 5.6 } do
		disc(root, 1.2, height * 0.56, frame * V(x, height * 0.3 + 1, -8), STONE_PALE, COBBLE)
	end
	for _, side in { -1, 1 } do
		local at = frame
			* CFrame.new(side * 4, height * 0.78, -0.5)
			* CFrame.Angles(0, -side * math.pi / 2, 0)
		Kit.wedge(root, V(19, height * 0.34, 8), at, STONE_DARK, COBBLE)
	end
	trim(root, V(5, 8, 1), frame * CFrame.new(0, 6, -6.6), Kit.DARK)
	trim(root, V(1, 7, 1.2), frame * CFrame.new(0, 6, -6.7), rgb(120, 255, 170), NEON)
end

function MedievalShapes.tomb(root: Instance, frame: CFrame, index: number)
	local lean = frame * CFrame.Angles(0.06, 0, index % 3 * 0.09 - 0.09)
	root = Kit.look(root, if index % 3 == 0 then "medieval_cross" else "medieval_tomb", lean)
	if index % 3 == 0 then
		trim(root, V(1.2, 7, 1), lean * CFrame.new(0, 3.5, 0), STONE_PALE, COBBLE)
		trim(root, V(4.4, 1.2, 1), lean * CFrame.new(0, 5, 0), STONE_PALE, COBBLE)
	else
		trim(root, V(4, 4.4, 1.2), lean * CFrame.new(0, 2.2, 0), STONE, COBBLE)
		trim(root, V(2.8, 1.4, 1.2), lean * CFrame.new(0, 5, 0), STONE, COBBLE)
	end
end

function MedievalShapes.ruin(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_ruin", frame, V(1, height / 34, 1))
	for i = 0, 8 do
		-- A round wall that has fallen down on one side.
		local high = height * (0.25 + 0.75 * math.abs(math.cos(i / 9 * math.pi * 0.96)))
		local at = frame * CFrame.Angles(0, i / 9 * math.pi * 2, 0) * CFrame.new(0, high / 2, -10.6)
		part(root, V(8, high, 3.4), at, if i % 3 == 0 then STONE_DARK else STONE, COBBLE)
		if i % 2 == 0 then
			trim(root, V(4, high * 0.6, 0.6), at * CFrame.new(1, -high * 0.12, -1.8), GREEN, GRASS)
		end
	end
	for i = 0, 2 do
		local rubble = frame
			* CFrame.Angles(0, 2.6 + i * 0.5, 0)
			* CFrame.new(0, 1.2, -7 + i)
			* CFrame.Angles(0.4, i, 0.3)
		part(root, V(4, 3, 3), rubble, STONE, COBBLE)
	end
end

function MedievalShapes.hay(root: Instance, frame: CFrame, height: number)
	root = Kit.look(root, "medieval_hay", frame, V(1, height / 8.5, 1))
	disc(root, 4.8, height * 0.5, frame * V(0, height * 0.25, 0), STRAW, GRASS)
	disc(root, 3.9, height * 0.26, frame * V(0, height * 0.62, 0), STRAW:Lerp(WOOD, 0.15), GRASS)
	disc(root, 2.5, height * 0.25, frame * V(0, height * 0.86, 0), STRAW, GRASS)
	local fork = frame * CFrame.new(3.4, height * 0.7, -2) * CFrame.Angles(0.3, 0, -0.5)
	trim(root, V(0.5, 9, 0.5), fork, WOOD_DARK, TIMBER)
end

-- Stone bridge along Z: a flat way between two low walls with a lamp at each end.
function MedievalShapes.bridge(root: Instance, frame: CFrame, width: number, length: number)
	root = Kit.look(root, "medieval_bridge", frame, V(width / 20, 1, length / 34))
	trim(root, V(width, 0.5, length), frame * CFrame.new(0, 0.1, 0), STONE_PALE, COBBLE)
	for _, x in { -1, 1 } do
		local side = frame * CFrame.new(x * width / 2, 0, 0)
		part(root, V(2.4, 4, length - 8), side * CFrame.new(0, 2, 0), STONE, COBBLE)
		trim(root, V(3, 0.9, length - 6), side * CFrame.new(0, 4.3, 0), STONE_PALE, COBBLE)
		for _, z in { -1, 1 } do
			local post = side * CFrame.new(0, 0, z * (length / 2 - 4))
			part(root, V(4, 7.6, 4), post * CFrame.new(0, 3.8, 0), STONE_DARK, COBBLE)
			MedievalShapes.torch(root, post * CFrame.new(0, 7.6, 0), 0, false)
		end
	end
end

return MedievalShapes
