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
local ShotSound = require(script.Parent.Parent.ShotSound)
local Ui = require(script.Parent.Parent.Ui)

-- Colours of one parent and of the planet it comes from.
export type Theme = { main: Color3, accent: Color3, glow: Color3, electric: boolean }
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
	hole: boolean, -- a black hole stays behind the result
	shards: { Shard },
	-- The camera follows these smoothly.
	push: number, -- studs closer
	orbit: number, -- radians around the middle
	zoom: number, -- degrees added to the field of view
	tremble: number, -- shaking as long as it is set
	joltAt: number,
	jolt: number, -- one hit that fades away
	view: CFrame, -- where the camera is now
	flow: number, -- how fast time runs for the black hole; negative is backwards
	tilt: number, -- 0: its disc lies flat, 1: it faces the camera
	movers: { (now: number, flowed: number) -> () }, -- go on after their scene
}

export type Act = {
	seconds: number,
	goal: number?, -- the climbing "1 in N" reaches this during the scene
	keep: boolean?, -- what was built stays when the scene is over
	begin: () -> (),
	update: (share: number, time: number) -> (),
	finish: (() -> ())?,
}

local Kit = {}

local NEON = Enum.Material.Neon
local TAU = math.pi * 2

Kit.BASE = CFrame.new(9000, 4000, 0) -- creatures look to -Z, where the camera is
Kit.EYE = Vector3.new(0, 2, -46)
Kit.UPRIGHT = CFrame.Angles(math.rad(90), 0, 0) -- turns a flat ring towards the camera
Kit.FLOOR = -16 -- height of the ground in scenes that have one
Kit.WHITE = Color3.new(1, 1, 1)
Kit.BLACK = Color3.new()
Kit.SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
Kit.SMOKE = "rbxasset://textures/particles/smoke_main.dds"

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

function Kit.themeOf(def: Types.CreatureDef): Theme
	local planet = Planets.find(def.planet)
	return {
		main = def.main:Lerp(def.accent, 0.35),
		accent = def.accent,
		glow = if planet then planet.accent else def.accent,
		electric = def.planet == "electro",
	}
end

---------------------------------------------------------------------------
-- Parts

function Kit.part(parent: Instance, size: Vector3, color: Color3, ball: boolean?): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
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
	if shape then
		part.Shape = shape
	end
	return part
end

-- Moves a part of a rig, seen from its hub.
function Kit.place(part: Part, place: CFrame)
	local weld = part:FindFirstChildOfClass("Weld")
	if weld then
		weld.C0 = place
	end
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

-- Dark floor of a lab with a glowing grid.
function Kit.floor(stage: Stage, color: Color3)
	local rig = Kit.rig(stage.folder)
	local dim = color:Lerp(BLACK, 0.5)
	Kit.solid(
		rig,
		Vector3.new(150, 1, 90),
		CFrame.new(0, Kit.FLOOR - 1, 10),
		Color3.fromRGB(16, 18, 30)
	)
	for i = -7, 7 do
		local line = CFrame.new(i * 10, Kit.FLOOR - 0.45, 10)
		Kit.attach(rig, Vector3.new(0.3, 0.1, 90), line, dim)
	end
	for i = -3, 5 do
		local line = CFrame.new(0, Kit.FLOOR - 0.45, i * 10)
		Kit.attach(rig, Vector3.new(150, 0.1, 0.3), line, dim)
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
	for key, value in props do
		(created :: any)[key] = value
	end
	created.Parent = parent
	return created
end

-- Creature that is `size` studs long, whatever it measures in the game.
function Kit.creature(
	parent: Instance,
	def: Types.CreatureDef,
	trait: Types.Trait?,
	size: number
): (Model, { CreatureModel.Sculpt })
	local longest = math.max(def.size.X, def.size.Y, def.size.Z)
	local model, _, _, sculpts = CreatureModel.build(def, size / longest, trait)
	model:PivotTo(Kit.BASE)
	model.Parent = parent
	return model, sculpts
end

-- Names of the brick pieces of a creature.
function Kit.pieces(def: Types.CreatureDef): { string }
	local names: { string } = {}
	for _, entry in def.body do
		local name = (entry[1] :: string):match("^Mesh:(.+)$")
		if name and not table.find(names, name) and not BrickMesh.isMissing(name) then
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
			if not BrickMesh.isMissing(sculpt.mesh) then
				CreatureModel.setBricks(sculpt, true)
			end
		end
	end
	return ready
end

---------------------------------------------------------------------------
-- Effects

function Kit.boom(effect: string, volume: number)
	ShotSound.boom((Kit.BASE * CFrame.new(Kit.EYE)).Position, effect, volume)
end

function Kit.flash(stage: Stage, color: Color3, seconds: number)
	stage.flash.BackgroundColor3 = color
	stage.flash.BackgroundTransparency = 0
	TweenService:Create(
		stage.flash,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	):Play()
end

function Kit.hit(stage: Stage, power: number)
	stage.jolt = power
	stage.joltAt = os.clock()
end

-- Impact frame of a fighting game: for a moment everything is hard black and white.
-- A single one, never a flicker, because flicker can hurt people.
function Kit.impact(stage: Stage, seconds: number)
	local tone = stage.tone
	tone.Saturation, tone.Contrast, tone.Brightness = -1, 1.4, 0.05
	TweenService:Create(
		tone,
		TweenInfo.new(seconds, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
		{ Saturation = 0, Contrast = 0, Brightness = 0 }
	):Play()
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
	local wave = Kit.part(stage.home, Vector3.one * 2, color, true)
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
