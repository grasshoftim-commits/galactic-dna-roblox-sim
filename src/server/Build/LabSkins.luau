--!strict
-- Skins for a whole lab, the reward for a complete planet in the index. The walls, pipes and lights
-- that are already there get new colours and materials, and the front gets decoration of its own.
-- Rocket, machine, treadmill and enclosure keep their look, they have levels.

local Kit = require(script.Parent.Kit)
local Reactor = require(script.Parent.Reactor)

type Target = { folder: Folder, origin: CFrame }
type Skin = {
	dark: Color3, -- of dark and of light walls, everything else lies between them
	light: Color3,
	wall: Enum.Material,
	glow: Color3,
	decorate: (Model, CFrame) -> (), -- in the space of the lab
}
type Original = { color: Color3, material: Enum.Material }

local LabSkins = {}

local HALF, WALL, ROOF = Reactor.HALF_WIDTH, Reactor.WALL_HEIGHT, Reactor.ROOF_HEIGHT
local FRONT = -33.4 -- just before the front wall
local FLAT = 8 -- half width of the flat middle of the roof
local NAME = "Skin"

local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)

local LAVA, EMBER = Color3.fromRGB(255, 96, 12), Color3.fromRGB(255, 190, 50)
local BASALT = Color3.fromRGB(48, 36, 40)
local ARC, BOLT = Color3.fromRGB(70, 210, 255), Color3.fromRGB(255, 226, 70)
local COPPER = Color3.fromRGB(196, 112, 62)
local SNOW, FROST = Color3.fromRGB(240, 250, 255), Color3.fromRGB(130, 215, 255)
local SAND, GOLD = Color3.fromRGB(226, 184, 112), Color3.fromRGB(255, 200, 60)
local RUNE = Color3.fromRGB(40, 235, 215)

local trim = Kit.trim

-- Upper edge of the front wall.
local function roofAt(x: number): number
	return ROOF - (ROOF - WALL) * math.clamp((math.abs(x) - FLAT) / (HALF - FLAT), 0, 1)
end

-- Pointed block; `foot` is the middle of its base, it grows along +Y.
local function spike(
	parent: Instance,
	foot: CFrame,
	width: number,
	height: number,
	color: Color3,
	material: Enum.Material
)
	for i = 0, 2 do
		local size = width * (1 - i * 0.3)
		local at = foot * CFrame.new(0, height * (i + 0.5) / 3, 0) * CFrame.Angles(0, i * 0.5, 0)
		trim(parent, Vector3.new(size, height / 3 + 0.05, size), at, color, material)
	end
end

local function flames(parent: Instance, at: CFrame, size: number)
	local source = trim(parent, Vector3.new(size, 0.2, size), at, LAVA, NEON)
	Kit.emitter(source, {
		Name = "Fire",
		Texture = Kit.FIRE,
		Rate = 14,
		Lifetime = NumberRange.new(0.5, 1),
		Speed = NumberRange.new(4, 7),
		SpreadAngle = Vector2.new(12, 12),
		LightEmission = 0.8,
		Size = NumberSequence.new(size * 0.9, 0),
		Transparency = NumberSequence.new(0.2, 1),
		Color = ColorSequence.new(EMBER, LAVA),
	})
end

-- Stepped pyramid with a glowing tip.
local function pyramid(
	parent: Instance,
	foot: CFrame,
	width: number,
	steps: number,
	color: Color3,
	tip: Color3
)
	for i = 1, steps do
		local size = width * (1 - (i - 1) / steps)
		local tall = width * 0.62 / steps
		local at = foot * CFrame.new(0, (i - 0.5) * tall, 0)
		local last = i == steps
		trim(
			parent,
			Vector3.new(size, tall, size),
			at,
			if last then tip else color:Lerp(WHITE, i % 2 * 0.12),
			if last then NEON else Enum.Material.Sandstone
		)
	end
end

local function magma(model: Model, origin: CFrame)
	-- Lava runs over the edge of the roof.
	for i = -9, 9 do
		local x = i * 2.7
		local tall = 1.4 + math.abs(math.sin(i * 2.3)) * 3.4
		local top = roofAt(x) + 0.5
		local color = if i % 2 == 0 then LAVA else EMBER
		trim(
			model,
			Vector3.new(1.5, tall, 0.7),
			origin * CFrame.new(x, top - tall / 2, FRONT),
			color,
			NEON
		)
		if i % 2 == 0 then
			local rock = origin * CFrame.new(x, top - 0.4, FRONT + 2)
			spike(model, rock, 2.4, 2.6 + math.abs(i) % 4, BASALT, Enum.Material.Basalt)
		end
	end
	-- A volcano on the roof.
	local foot = origin * CFrame.new(0, ROOF, -25)
	for i = 0, 4 do
		local width = 15 - i * 2.4
		trim(
			model,
			Vector3.new(width, 2, width),
			foot * CFrame.new(0, i * 2 + 1, 0) * CFrame.Angles(0, i * 0.35, 0),
			BASALT:Lerp(WHITE, i * 0.03),
			Enum.Material.Basalt
		)
		for side = 0, 3 do
			local at = foot
				* CFrame.Angles(0, side * math.pi / 2 + i * 0.35, 0)
				* CFrame.new(math.sin(i + side) * 1.2, i * 2 + 1, -width / 2 - 0.1)
			trim(model, Vector3.new(1.2, 2.1, 0.4), at, if side % 2 == 0 then LAVA else EMBER, NEON)
		end
	end
	flames(model, foot * CFrame.new(0, 10.1, 0), 4)
	for _, side in { -1, 1 } do
		local at = origin * CFrame.new(side * 24.6, 0, -35)
		spike(model, at, 2.6, 5, BASALT, Enum.Material.Basalt)
		flames(model, at * CFrame.new(0, 5, 0), 1.8)
	end
end

local function electro(model: Model, origin: CFrame)
	local tips: { Vector3 } = {}
	for _, x in { -21, -9, 9, 21 } do
		local foot = origin * Vector3.new(x, roofAt(x), FRONT + 3)
		local rings = if math.abs(x) < 10 then 7 else 5
		Kit.disc(model, 1.7, 1, foot + Vector3.new(0, 0.5, 0), Kit.DARK, Enum.Material.Metal)
		for i = 1, rings do
			local at = foot + Vector3.new(0, 0.6 + i * 1.1, 0)
			local color = if i % 2 == 0 then COPPER else ARC
			local material = if i % 2 == 0 then Enum.Material.Metal else NEON
			local ring = Kit.disc(model, 1.25 - i * 0.07, 0.7, at, color, material)
			ring.CanCollide = false
			ring.CastShadow = false
		end
		local tip = foot + Vector3.new(0, 2.6 + rings * 1.1, 0)
		Kit.ellipsoid(model, Vector3.new(3, 2, 3), CFrame.new(tip), BOLT, NEON)
		table.insert(tips, tip)
	end
	-- Bolts that stand still between the coils.
	for i = 1, #tips - 1 do
		local last = tips[i]
		for step = 1, 7 do
			local jump = if step == 7 then 0 else math.sin(step * 2.6 + i) * 1.2
			local point = tips[i]:Lerp(tips[i + 1], step / 7) + Vector3.new(0, jump, 0)
			local bolt = Kit.beam(model, last, point, 0.3, if i == 2 then BOLT else ARC, NEON)
			bolt.CanCollide = false
			bolt.CastShadow = false
			last = point
		end
	end
	-- A big flash on both sides of the entrance.
	for _, side in { -1, 1 } do
		for i, turn in { 28, -52, 28 } do
			local at = origin
				* CFrame.new(side * 20.5, 13.2 - i * 2.4, FRONT)
				* CFrame.Angles(0, 0, math.rad(turn * side))
			trim(model, Vector3.new(1, 3.8, 0.5), at, BOLT, NEON)
		end
	end
end

local function ice(model: Model, origin: CFrame)
	for i = -11, 11 do
		local x = i * 2.25
		local top = roofAt(x)
		local tall = 1.6 + math.abs(math.sin(i * 1.9)) * 3.6
		local foot = origin * CFrame.new(x, top + 0.2, FRONT) * CFrame.Angles(math.pi, 0, 0)
		spike(model, foot, 0.95, tall, FROST, Enum.Material.Ice)
		local heap = Vector3.new(2.6, 1.1 + math.abs(math.sin(i * 1.3)), 4)
		trim(model, heap, origin * CFrame.new(x, top + 0.5, FRONT + 1.6), SNOW, Enum.Material.Snow)
	end
	-- Crystals on the roof and beside the entrance.
	local function crystals(foot: CFrame, size: number)
		for i = 0, 6 do
			local lean = if i == 0 then 0 else 0.42
			local at = foot * CFrame.Angles(0, i * math.pi / 3, 0) * CFrame.Angles(lean, 0, 0)
			local glowing = i % 3 == 0
			spike(
				model,
				at,
				size * (if i == 0 then 0.32 else 0.2),
				size * (if i == 0 then 1.3 else 0.75),
				if glowing then FROST else FROST:Lerp(WHITE, 0.4),
				if glowing then NEON else Enum.Material.Ice
			)
		end
	end
	crystals(origin * CFrame.new(0, ROOF, -25), 10)
	for _, side in { -1, 1 } do
		crystals(origin * CFrame.new(side * 24.6, 0, -35), 4.6)
	end
end

local function desert(model: Model, origin: CFrame)
	pyramid(model, origin * CFrame.new(0, ROOF, -23), 17, 8, SAND, RUNE)
	for _, side in { -1, 1 } do
		pyramid(model, origin * CFrame.new(side * 17, roofAt(17) - 1, -26), 8, 5, SAND, GOLD)
		-- Obelisks with glowing signs.
		local foot = origin * CFrame.new(side * 24.6, 0, -35)
		for i = 0, 3 do
			local width = 2.4 - i * 0.3
			trim(
				model,
				Vector3.new(width, 3, width),
				foot * CFrame.new(0, 1.5 + i * 3, 0),
				SAND:Lerp(GOLD, i * 0.1),
				Enum.Material.Sandstone
			)
			for row = 0, 1 do
				local sign = foot
					* CFrame.new((row - 0.5) * 0.5, 0.9 + i * 3 + row * 1.2, -width / 2)
				trim(model, Vector3.new(0.8, 0.35, 0.16), sign, RUNE, NEON)
			end
		end
		pyramid(model, foot * CFrame.new(0, 12, 0), 1.6, 3, GOLD, RUNE)
	end
	-- Golden band with signs along the edge of the roof.
	for i = -8, 8 do
		local x = i * 3
		local at = origin * CFrame.new(x, roofAt(x) - 0.4, FRONT)
		trim(model, Vector3.new(3.1, 1.5, 0.6), at, GOLD, Enum.Material.Metal)
		local wide = if i % 2 == 0 then 1.4 else 0.5
		trim(model, Vector3.new(wide, 0.6, 0.3), at * CFrame.new(0, 0, -0.35), RUNE, NEON)
	end
end

local SKINS: { [string]: Skin } = {
	magma = {
		dark = Color3.fromRGB(26, 16, 18),
		light = Color3.fromRGB(150, 74, 52),
		wall = Enum.Material.Basalt,
		glow = LAVA,
		decorate = magma,
	},
	electro = {
		dark = Color3.fromRGB(16, 20, 44),
		light = Color3.fromRGB(104, 128, 190),
		wall = Enum.Material.DiamondPlate,
		glow = ARC,
		decorate = electro,
	},
	ice = {
		dark = Color3.fromRGB(52, 98, 146),
		light = SNOW,
		wall = Enum.Material.Ice,
		glow = FROST,
		decorate = ice,
	},
	desert = {
		dark = Color3.fromRGB(116, 76, 42),
		light = Color3.fromRGB(250, 220, 160),
		wall = Enum.Material.Sandstone,
		glow = RUNE,
		decorate = desert,
	},
}
LabSkins.SKINS = SKINS

-- Colours of the texts on the signs.
local texts: { [Folder]: { [TextLabel]: Color3 } } = {}
local originals: { [Folder]: { [BasePart]: Original } } = {}

-- Everything that belongs to the building itself.
local function survey(folder: Folder): { [BasePart]: Original }
	local found: { [BasePart]: Original } = {}
	local function add(instance: Instance)
		if instance:IsA("BasePart") and instance.Transparency < 1 then
			found[instance] = { color = instance.Color, material = instance.Material }
		end
	end
	for _, child in folder:GetChildren() do
		add(child)
		if child.Name == "Hall" or child.Name == "Back" then
			for _, piece in child:GetDescendants() do
				add(piece)
			end
		end
	end
	return found
end

local function repaint(part: BasePart, original: Original, skin: Skin)
	local _, saturation, value = original.color:ToHSV()
	local material = original.material
	if material == NEON or material == Enum.Material.Glass then
		if saturation > 0.3 then
			local hue, strong = skin.glow:ToHSV()
			-- The brightness stays, so that the shades of the lab can still be told apart.
			part.Color = Color3.fromHSV(hue, math.min(strong, saturation), value)
		end
		return
	end
	if saturation > 0.6 then
		return -- warning stripes
	end
	part.Color = skin.dark:Lerp(skin.light, value)
	if material == Enum.Material.Metal or material == Enum.Material.DiamondPlate then
		part.Material = skin.wall
	end
end

-- nil brings back how the lab was built.
function LabSkins.show(lab: Target, id: string?)
	local folder = lab.folder
	local skin = if id then SKINS[id] else nil
	local old = folder:FindFirstChild(NAME)
	if old then
		old:Destroy()
	end
	local parts = originals[folder]
	if not parts then
		if not skin then
			return -- never had one
		end
		parts = survey(folder)
		originals[folder] = parts
		local labels: { [TextLabel]: Color3 } = {}
		for part in parts do
			for _, label in part:GetDescendants() do
				if label:IsA("TextLabel") then
					labels[label] = label.TextColor3
				end
			end
		end
		texts[folder] = labels
	end
	for label, color in texts[folder] do
		label.TextColor3 = if skin then skin.glow:Lerp(WHITE, 0.45) else color
	end
	for part, original in parts do
		part.Color, part.Material = original.color, original.material
		if skin then
			repaint(part, original, skin)
		end
	end
	if skin then
		local model = Instance.new("Model")
		model.Name = NAME
		skin.decorate(model, lab.origin)
		model.Parent = folder
	end
end

return LabSkins
