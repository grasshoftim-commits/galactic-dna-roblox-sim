--!strict
-- Building blocks of the fusion show: glowing parts on moving hubs, effects over the whole screen,
-- and the types that every scene uses.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local BrickMesh = require(script.Parent.Parent.BrickMesh)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Ui = require(script.Parent.Parent.Ui)

-- Colours of one parent and of the planet it comes from.
export type Theme = {
	planet: string, -- id in Planets
	main: Color3,
	accent: Color3,
	glow: Color3,
	electric: boolean,
}
-- What the effects of the planets react to: a blow, or the creature comes out.
export type Cue = "hit" | "out"
export type Rig = { hub: Part, parts: { Part } } -- everything is welded to the hub
export type Shard = {
	part: Part,
	from: Vector3,
	direction: Vector3,
	speed: number,
	born: number,
}

-- What all scenes share.
export type Stage = {
	home: Folder, -- lives as long as the show
	folder: Folder, -- of the running scene
	root: Frame,
	flash: Frame,
	tone: ColorCorrectionEffect,
	themes: { Theme }, -- of both parents
	color: Color3, -- of the rarity of the result
	shards: { Shard },
	-- The camera follows these smoothly.
	push: number, -- studs closer
	orbit: number, -- radians around the middle
	zoom: number, -- degrees added to the field of view
	lift: number, -- studs higher, still looking at the middle
	roll: number, -- radians, the picture tilts
	sky: Color3, -- of the walls around everything
	glow: number, -- how wide everything bright shines
	-- While `eye` is set the camera stands exactly there instead; all of it seen from BASE.
	eye: Vector3?,
	look: Vector3,
	lens: number, -- field of view
	calm: boolean, -- the effects of the planets pause
	mirror: boolean, -- left and right are swapped, so that two creatures never see the same
	tremble: number, -- shaking as long as it is set
	joltAt: number,
	jolt: number, -- one hit that fades away
	view: CFrame, -- where the camera is now
	ready: boolean, -- everything is told; the next tap closes the show
	hurry: boolean, -- tapped before that: straight to the end
	fresh: boolean, -- nobody has seen the creature in that place yet
	-- Set when the creature stands in a place instead of floating in space.
	ground: number?, -- height of its feet
	backdrop: (() -> ())?, -- moves that place in every frame
	cue: ((cue: Cue, power: number) -> ())?, -- set by Elements
}

export type Act = {
	seconds: number,
	begin: () -> (),
	update: (share: number, time: number) -> (),
	finish: (() -> ())?,
	prepare: (() -> ())?, -- called in every frame of the scenes before, for slow work
}

local Kit = {}

local NEON = Enum.Material.Neon
local TAU = math.pi * 2
local GLOW = 0.8 -- brightness of everything that shines

Kit.BASE = CFrame.new(9000, 4000, 0) -- creatures look to -Z, where the camera is
Kit.EYE = Vector3.new(0, 2, -46)
Kit.UPRIGHT = CFrame.Angles(math.rad(90), 0, 0) -- turns a flat ring towards the camera
Kit.FLOOR = -16 -- height of the ground in scenes that have one
-- Length of the creature; its bricks are ordered for exactly this.
Kit.RESULT_SIZE = 18
Kit.WHITE = Color3.new(1, 1, 1)
Kit.BLACK = Color3.new()
Kit.SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
Kit.SMOKE = "rbxasset://textures/particles/smoke_main.dds"
Kit.FIRE = "rbxasset://textures/particles/fire_main.dds"

local WHITE, BLACK = Kit.WHITE, Kit.BLACK

function Kit.smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

-- Shoots a little over the goal and swings back.
function Kit.overshoot(share: number): number
	local t = math.clamp(share, 0, 1) - 1
	return 1 + 2.7 * t ^ 3 + 1.7 * t ^ 2
end

-- Some rarities are almost white; scenes borrow colour from a parent, else nothing stands out.
function Kit.vivid(color: Color3, theme: Theme): Color3
	local _, saturation = color:ToHSV()
	return if saturation < 0.3 then color:Lerp(theme.glow, 0.7) else color
end

-- Colour of something that shines, a bit calmer than the pure one.
function Kit.dim(color: Color3): Color3
	return color:Lerp(BLACK, 1 - GLOW)
end

-- Lends a colour that has nothing to do with the parents the one of a planet. With two planets
-- chance decides, because mixed they would only be grey.
function Kit.tinted(stage: Stage, color: Color3, share: number): Color3
	return color:Lerp(stage.themes[math.random(#stage.themes)].glow, share)
end

-- The same for flashes and waves, but only if they are more or less white.
local function tintPlain(stage: Stage, color: Color3, share: number): Color3
	local _, saturation = color:ToHSV()
	return if saturation < 0.25 then Kit.tinted(stage, color, share) else color
end

function Kit.themeOf(def: Types.CreatureDef): Theme
	local planet = Planets.find(def.planet)
	return {
		planet = def.planet,
		main = def.main:Lerp(def.accent, 0.35),
		accent = def.accent,
		glow = if planet then planet.accent else def.accent,
		electric = def.planet == "electro",
	}
end

---------------------------------------------------------------------------
-- Parts

-- It shines. Whoever gives it another material afterwards sets the colour again as well.
function Kit.part(parent: Instance, size: Vector3, color: Color3, ball: boolean?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = Kit.dim(color)
	part.Material = NEON
	if ball then
		part.Shape = Enum.PartType.Ball
	end
	part.Parent = parent
	return part
end

function Kit.rig(parent: Instance): Rig
	local hub = Kit.part(parent, Vector3.one * 0.2, BLACK)
	hub.Transparency = 1
	hub.CFrame = Kit.BASE
	return { hub = hub, parts = {} }
end

function Kit.attach(rig: Rig, size: Vector3, place: CFrame, color: Color3, ball: boolean?): Part
	local part = Kit.part(rig.hub, size, color, ball)
	part.CFrame = rig.hub.CFrame * place
	part.Massless = true
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = rig.hub, part
	weld.C0 = place
	weld.Parent = part
	part.Anchored = false
	table.insert(rig.parts, part)
	return part
end

-- Like attach, but of a material that does not shine.
function Kit.solid(
	rig: Rig,
	size: Vector3,
	place: CFrame,
	color: Color3,
	material: Enum.Material?,
	shape: Enum.PartType?
): Part
	local part = Kit.attach(rig, size, place, color)
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	if shape then
		part.Shape = shape
	end
	return part
end

function Kit.lamp(
	parent: Instance,
	at: Vector3,
	color: Color3,
	range: number,
	power: number
): PointLight
	local lamp = Kit.part(parent, Vector3.one, BLACK)
	lamp.Transparency = 1
	lamp.CFrame = Kit.BASE * CFrame.new(at)
	local light = Instance.new("PointLight")
	light.Range = range
	light.Brightness = power
	light.Color = color
	light.Parent = lamp
	return light
end

function Kit.bar(rig: Rig, a: Vector3, b: Vector3, width: number, color: Color3): Part
	local size = Vector3.new(width, width, (b - a).Magnitude + width * 0.4)
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	return Kit.attach(rig, size, CFrame.lookAt((a + b) / 2, b, up), color)
end

-- Ring in the XZ plane of `place` that fades from one colour to the other and back.
function Kit.ring(
	rig: Rig,
	place: CFrame,
	radius: number,
	width: number,
	colors: { Color3 },
	pieceCount: number?
)
	local pieces = pieceCount or 48
	local length = TAU * (radius + width / 2) / pieces + 0.08
	for i = 1, pieces do
		local spot = place * CFrame.Angles(0, i / pieces * TAU, 0) * CFrame.new(0, 0, -radius)
		local blend = 0.5 + 0.5 * math.cos(i / pieces * TAU)
		Kit.attach(rig, Vector3.new(length, 0.14, width), spot, colors[1]:Lerp(colors[2], blend))
	end
end

function Kit.fade(rig: Rig, transparency: number)
	for _, part in rig.parts do
		part.Transparency = transparency
	end
end

function Kit.emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local created = Instance.new("ParticleEmitter")
	created.LightEmission = 1
	created.LightInfluence = 0
	created.Brightness = GLOW
	for key, value in props do
		(created :: any)[key] = value
	end
	created.Parent = parent
	return created
end

-- Scale of a creature that shall be `size` studs long.
local function scaleFor(def: Types.CreatureDef, size: number): number
	return size / math.max(def.size.X, def.size.Y, def.size.Z)
end

-- Creature that is `size` studs long, whatever it measures in the game.
function Kit.creature(
	parent: Instance?,
	def: Types.CreatureDef,
	trait: Types.Trait?,
	size: number,
	ufo: boolean?
): (Model, { CreatureModel.Sculpt }, { CreatureModel.Limb })
	local model, limbs, skins, sculpts = CreatureModel.build(def, scaleFor(def, size), trait)
	if ufo then
		CreatureModel.addUfoGlow(model, model.PrimaryPart :: BasePart, sculpts, skins)
	end
	model:PivotTo(Kit.BASE)
	model.Parent = parent
	return model, sculpts, limbs
end

-- Makes a creature small enough for the screen. Returns its scale, and the height of its centre and
-- of its feet above its pivot.
function Kit.fit(model: Model): (number, number, number)
	local full = model:GetScale() * math.min(1, 13 / model:GetExtentsSize().Y)
	model:ScaleTo(full)
	local box, size = model:GetBoundingBox()
	local middle = box.Position.Y - model:GetPivot().Position.Y
	return full, middle, middle - size.Y / 2
end

-- Names of the brick pieces of a creature.
function Kit.pieces(def: Types.CreatureDef, trait: Types.Trait?): { string }
	local names: { string } = {}
	for _, name in CreatureModel.pieces(def, trait) do
		if not BrickMesh.isMissing(name) then
			table.insert(names, name)
		end
	end
	return names
end

-- Turns a creature into bricks as soon as all of its pieces are ready. Only for pinned pieces.
-- Returns whether there is nothing left to wait for.
function Kit.brickUp(sculpts: { CreatureModel.Sculpt }): boolean
	local ready = true
	for _, sculpt in sculpts do
		if not BrickMesh.get(sculpt.mesh) and not BrickMesh.isMissing(sculpt.mesh) then
			ready = false
		end
	end
	if ready then
		for _, sculpt in sculpts do
			CreatureModel.setBricks(sculpt, not BrickMesh.isMissing(sculpt.mesh))
		end
	end
	return ready
end

---------------------------------------------------------------------------
-- Effects

function Kit.flash(stage: Stage, color: Color3, seconds: number)
	stage.flash.BackgroundColor3 = tintPlain(stage, color, 0.3)
	stage.flash.BackgroundTransparency = 0
	TweenService:Create(
		stage.flash,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	):Play()
end

function Kit.cue(stage: Stage, cue: Cue, power: number)
	if stage.cue then
		stage.cue(cue, power)
	end
end

function Kit.hit(stage: Stage, power: number)
	stage.jolt = power
	stage.joltAt = os.clock()
	Kit.cue(stage, "hit", power)
end

-- Lines that rush from the middle to the edge of the screen.
function Kit.speedLines(root: Frame, color: Color3)
	local size = root.AbsoluteSize
	local reach = math.max(size.X, size.Y)
	local holder = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		Parent = root,
	})
	local count = 36
	for i = 1, count do
		local angle = (i + math.random() * 0.8) / count * TAU
		local direction = Vector2.new(math.cos(angle), math.sin(angle))
		local length = reach * (0.12 + math.random() * 0.22)
		local from = reach * (0.2 + math.random() * 0.12)
		local line = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color:Lerp(WHITE, 0.6),
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, direction.X * from, 0.5, direction.Y * from),
			Rotation = math.deg(angle),
			Size = UDim2.fromOffset(length * 0.3, size.Y * (0.002 + math.random() * 0.005)),
			ZIndex = 2,
			Parent = holder,
		})
		local far = from + reach * 0.45
		TweenService:Create(
			line,
			TweenInfo.new(
				0.35 + math.random() * 0.25,
				Enum.EasingStyle.Quad,
				Enum.EasingDirection.Out
			),
			{
				BackgroundTransparency = 1,
				Position = UDim2.new(0.5, direction.X * far, 0.5, direction.Y * far),
				Size = UDim2.fromOffset(length, line.Size.Y.Offset),
			}
		):Play()
	end
	task.delay(0.7, holder.Destroy, holder)
end

-- Ball of light that grows and fades.
function Kit.wave(stage: Stage, at: Vector3, color: Color3, size: number, seconds: number)
	local tint = tintPlain(stage, color, 0.6)
	local wave = Kit.part(stage.home, Vector3.one * 2, tint, true)
	wave.CFrame = Kit.BASE * CFrame.new(at)
	wave.Transparency = 0.72
	local tween = TweenService:Create(
		wave,
		TweenInfo.new(seconds, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
		{ Size = Vector3.one * size, Transparency = 1 }
	)
	tween.Completed:Once(function()
		wave:Destroy()
	end)
	tween:Play()
end

-- Throws glowing splinters in all directions. They outlive the scene.
function Kit.burst(
	stage: Stage,
	at: Vector3,
	count: number,
	speed: number,
	pick: (i: number) -> (Vector3, Color3, Enum.Material?)
)
	local random = Random.new()
	local now = os.clock()
	for i = 1, count do
		local size, color, material = pick(i)
		local part = Kit.part(stage.home, size, color)
		if material then
			part.Material = material
			part.Color = color
		end
		part.CFrame = Kit.BASE * CFrame.new(at)
		table.insert(stage.shards, {
			part = part,
			from = at,
			direction = random:NextUnitVector(),
			speed = speed * random:NextNumber(0.25, 1),
			born = now,
		})
	end
end

-- Splinters slow down but never stop, and get smaller by leaving the light.
function Kit.moveShards(stage: Stage, now: number)
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for index = #stage.shards, 1, -1 do
		local shard = stage.shards[index]
		local age = now - shard.born
		if age > 4 then
			shard.part:Destroy()
			stage.shards[index] = stage.shards[#stage.shards]
			stage.shards[#stage.shards] = nil
			continue
		end
		if age > 2.5 then
			shard.part.Transparency = (age - 2.5) / 1.5
		end
		local travelled = (1 - math.exp(-1.6 * age)) / 1.6 + age * 0.12
		local at = shard.from + shard.direction * shard.speed * travelled
		table.insert(parts, shard.part)
		table.insert(
			places,
			Kit.BASE * CFrame.lookAt(at, at + shard.direction, Vector3.new(0.6, 0.8, 0))
		)
	end
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Kit
