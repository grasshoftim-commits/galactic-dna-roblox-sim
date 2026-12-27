--!strict
-- The reveal after a fusion, seen only by the owner. The rarer the result, the longer the show:
--   1  only the big number in the middle of the screen
--   2  + the screen goes black and the DNA of both parents winds into one
--   3  + two galaxies in the colours of the parents collide with a huge bang
--   4  + a black hole is born, and the creature comes out of it
-- Built far away from everything else, the camera is taken there for some seconds.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Creatures = require(Shared.Creatures)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local Bolt = require(script.Parent.Bolt)
local CreatureModel = require(script.Parent.CreatureModel)
local ShotSound = require(script.Parent.ShotSound)
local Ui = require(script.Parent.Ui)

type CreatureDef = Types.CreatureDef

export type Reveal = {
	def: CreatureDef,
	trait: Types.Trait?,
	odds: number, -- the N of "1 in N"
	parents: { CreatureDef }, -- two of them
	quick: boolean, -- without the scenes, e.g. on the treadmill
}

-- Colours of one parent and of the planet it comes from.
type Theme = { main: Color3, accent: Color3, glow: Color3, electric: boolean }
type Rig = { hub: Part, parts: { Part } } -- everything is welded to the hub
type Shard = { part: Part, direction: Vector3, speed: number, spin: CFrame }
type Act = { seconds: number, begin: () -> (), update: (share: number, time: number) -> () }

local BASE = CFrame.new(9000, 4000, 0) -- creatures look to -Z, where the camera is
local EYE = Vector3.new(0, 2, -46)
local FIELD_OF_VIEW = 60
local ROOM = 300
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new()
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local NEON = Enum.Material.Neon
local TAU = math.pi * 2

local STAGE_FROM = { 0, 30, 500, 500000 } -- smallest number of every stage
local COUNT_SECONDS = 0.8
local KEEP_GUIS = { FusionShow = true, MutationResult = true, Toasts = true }

local FusionShow = {}

local gui: ScreenGui
local stop: (() -> ())? = nil

function FusionShow.stage(odds: number): number
	local stage = 1
	for index, from in STAGE_FROM do
		if odds >= from then
			stage = index
		end
	end
	return stage
end

local function smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

local function themeOf(def: CreatureDef): Theme
	local planet = Planets.find(def.planet)
	return {
		main = def.main:Lerp(def.accent, 0.35),
		accent = def.accent,
		glow = if planet then planet.accent else def.accent,
		electric = def.planet == "electro",
	}
end

---------------------------------------------------------------------------
-- Building blocks

local function newPart(parent: Instance, size: Vector3, color: Color3, ball: boolean?): Part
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

local function newRig(parent: Instance): Rig
	local hub = newPart(parent, Vector3.one * 0.2, BLACK)
	hub.Transparency = 1
	hub.CFrame = BASE
	return { hub = hub, parts = {} }
end

local function attach(rig: Rig, size: Vector3, place: CFrame, color: Color3, ball: boolean?): Part
	local part = newPart(rig.hub, size, color, ball)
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

local function attachBar(rig: Rig, a: Vector3, b: Vector3, width: number, color: Color3)
	local size = Vector3.new(width, width, (b - a).Magnitude + width * 0.4)
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	attach(rig, size, CFrame.lookAt((a + b) / 2, b, up), color)
end

-- Ring in the XZ plane of `place`.
local function attachRing(
	rig: Rig,
	place: CFrame,
	radius: number,
	width: number,
	colors: { Color3 }
)
	local pieces = 36
	local length = TAU * (radius + width / 2) / pieces + 0.12
	for i = 1, pieces do
		local spot = place * CFrame.Angles(0, i / pieces * TAU, 0) * CFrame.new(0, 0, -radius)
		-- Fades from one colour to the other and back again.
		local blend = 0.5 + 0.5 * math.cos(i / pieces * TAU)
		attach(rig, Vector3.new(length, 0.14, width), spot, colors[1]:Lerp(colors[2], blend))
	end
end

local function emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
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
local function newCreature(
	parent: Instance,
	def: CreatureDef,
	trait: Types.Trait?,
	size: number
): Model
	local longest = math.max(def.size.X, def.size.Y, def.size.Z)
	local model = CreatureModel.build(def, size / longest, trait)
	model:PivotTo(BASE)
	model.Parent = parent
	return model
end

---------------------------------------------------------------------------
-- The show

-- Everything the acts share.
type Stage = {
	folder: Folder,
	flash: Frame,
	shake: number,
	push: number, -- how much closer the camera is
	themes: { Theme },
	shards: { Shard },
	bangAt: number?,
}

local function flash(stage: Stage, color: Color3, seconds: number)
	stage.flash.BackgroundColor3 = color
	stage.flash.BackgroundTransparency = 0
	TweenService:Create(
		stage.flash,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ BackgroundTransparency = 1 }
	):Play()
end

local function boom(effect: string, volume: number)
	ShotSound.boom((BASE * CFrame.new(EYE)).Position, effect, volume)
end

local function buildRoom(folder: Folder)
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local size = Vector3.one * ROOM * 2 - axis * (ROOM * 2 - 1)
			newPart(folder, size, BLACK).CFrame = BASE * CFrame.new(axis * ROOM * side)
		end
	end
	local random = Random.new(7)
	for _ = 1, 90 do
		local direction = random:NextUnitVector()
		local at = Vector3.new(direction.X, direction.Y, math.abs(direction.Z) + 0.2).Unit * 230
		local star = newPart(folder, Vector3.one * random:NextNumber(0.4, 1.3), WHITE, true)
		star.CFrame = BASE * CFrame.new(at)
	end
end

-- Act: both parents float inside their own DNA, then the strands wind into each other.
local function dnaAct(stage: Stage, parents: { CreatureDef }, seconds: number): Act
	local strands: { Rig } = {}
	local models: { Model } = {}
	local scales: { number } = {}
	return {
		seconds = seconds,
		begin = function()
			for index, def in parents do
				local theme = stage.themes[index]
				local rig = newRig(stage.folder)
				local steps, height, radius = 26, 42, 5
				local function point(i: number, side: number): Vector3
					local angle = i * 0.42
					return Vector3.new(
						math.cos(angle) * radius * side,
						(i / steps - 0.5) * height,
						math.sin(angle) * radius * side
					)
				end
				for i = 0, steps do
					for _, side in { -1, 1 } do
						local tint = if side < 0 then theme.accent else theme.glow
						attach(rig, Vector3.one * 1.15, CFrame.new(point(i, side)), tint, true)
						if i > 0 then
							attachBar(rig, point(i - 1, side), point(i, side), 0.45, tint)
						end
					end
					if i % 3 == 0 then
						attachBar(rig, point(i, 1), point(i, -1), 0.22, theme.main:Lerp(WHITE, 0.3))
					end
				end
				emitter(rig.hub, {
					Texture = SPARKLE,
					Color = ColorSequence.new(theme.accent, theme.glow),
					Rate = 60,
					Lifetime = NumberRange.new(0.5, 1),
					Speed = NumberRange.new(4, 14),
					SpreadAngle = Vector2.new(180, 180),
					Size = NumberSequence.new(1, 0),
				})
				local model = newCreature(stage.folder, def, nil, 7.5)
				table.insert(strands, rig)
				table.insert(models, model)
				table.insert(scales, model:GetScale())
			end
			boom("charge", 0.8)
		end,
		update = function(share, time)
			local near = share * share * (0.4 + 0.6 * share)
			local spin = time * 2.4 + share ^ 3 * 14
			for index, rig in strands do
				local side = if index == 1 then -1 else 1
				local x = side * 13 * (1 - near)
				local bob = math.sin(time * 2 + index) * 0.6 * (1 - share)
				local place = BASE * CFrame.new(x, bob, 0)
				-- Both turn the same way at the end, a quarter apart, so they interlock.
				rig.hub.CFrame = place
					* CFrame.Angles(0, 0, side * 0.16 * (1 - near))
					* CFrame.Angles(0, spin + index * math.pi / 2, 0)
				local left = 1 - smooth(0.55, 0.95, share)
				local model = models[index]
				if left > 0.03 then
					model:ScaleTo(scales[index] * left)
					model:PivotTo(place * CFrame.Angles(0, side * -0.5 + time * 0.4 * side, 0))
				elseif model.Parent then
					model.Parent = nil
				end
			end
			stage.shake = share ^ 4 * 0.6
			stage.push = share * 10
		end,
	}
end

local function buildGalaxy(folder: Folder, theme: Theme, random: Random): Rig
	local rig = newRig(folder)
	local hot = theme.glow:Lerp(WHITE, 0.6)
	attach(rig, Vector3.one * 5, CFrame.identity, hot, true)
	for i = 1, 3 do
		local halo = attach(rig, Vector3.one * (5 + i * 2.2), CFrame.identity, theme.glow, true)
		halo.Transparency = 0.62 + i * 0.1
	end
	for arm = 0, 1 do
		for i = 1, 85 do
			local share = i / 85
			local angle = arm * math.pi + share * 5 + random:NextNumber(-0.22, 0.22)
			local radius = 3 + share * 15 + random:NextNumber(-1, 1)
			local lift = random:NextNumber(-1, 1) * (1.4 - share)
			local at = Vector3.new(math.cos(angle) * radius, lift, math.sin(angle) * radius)
			local tint = if i % 4 == 0
				then theme.main:Lerp(WHITE, 0.2)
				else hot:Lerp(theme.accent, math.min(share * 1.8, 1))
			local size = random:NextNumber(0.35, 1.25) * (1.25 - share * 0.5)
			attach(rig, Vector3.one * size, CFrame.new(at), tint, true)
		end
	end
	if not theme.electric then
		-- Lumps of lava between the stars.
		for _ = 1, 10 do
			local angle, radius = random:NextNumber(0, TAU), random:NextNumber(7, 17)
			local at = CFrame.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
			local spin = CFrame.Angles(angle, radius, 0)
			local rock = attach(rig, Vector3.one * random:NextNumber(1, 2), at * spin, theme.main)
			rock.Material = Enum.Material.CrackedLava
		end
	end
	local disc = attach(rig, Vector3.new(30, 0.5, 30), CFrame.identity, BLACK)
	disc.Transparency = 1
	emitter(disc, {
		Texture = SMOKE,
		Color = ColorSequence.new(theme.accent:Lerp(theme.glow, 0.5)),
		Rate = 45,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(0, 0.5),
		LockedToPart = true,
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(7, 9),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	return rig
end

local function bang(stage: Stage, now: number)
	stage.bangAt = now
	flash(stage, WHITE, 1.1)
	boom("bang", 1)
	boom("thunder", 1.2)
	local centre = newPart(stage.folder, Vector3.one * 2, BLACK)
	centre.Transparency = 1
	centre.CFrame = BASE
	for index, theme in stage.themes do
		for _, texture in { SPARKLE, SMOKE } do
			local smoky = texture == SMOKE
			emitter(centre, {
				Enabled = false,
				Texture = texture,
				Color = ColorSequence.new(WHITE, if smoky then theme.accent else theme.glow),
				Lifetime = NumberRange.new(1, 2.4),
				Speed = if smoky then NumberRange.new(8, 32) else NumberRange.new(30, 95),
				Drag = 1.4,
				Rotation = NumberRange.new(0, 360),
				SpreadAngle = Vector2.new(180, 180),
				Size = if smoky then NumberSequence.new(5, 16) else NumberSequence.new(2.4, 0),
				Transparency = NumberSequence.new(if smoky then 0.55 else 0, 1),
			}):Emit(if smoky then 40 else 110)
		end
		-- Two shock waves, one in the colour of each parent.
		local wave = newPart(stage.folder, Vector3.one * 4, theme.glow, true)
		wave.CFrame = BASE
		wave.Transparency = 0.35
		local info =
			TweenInfo.new(0.7 + index * 0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		TweenService:Create(wave, info, { Size = Vector3.one * 190, Transparency = 1 }):Play()
	end
	local random = Random.new()
	for i = 1, 80 do
		local theme = stage.themes[i % 2 + 1]
		local long = random:NextNumber(1.5, 5)
		local tint = if i % 3 == 0 then theme.glow:Lerp(WHITE, 0.5) else theme.accent
		table.insert(stage.shards, {
			part = newPart(stage.folder, Vector3.new(0.35, 0.35, long), tint),
			direction = random:NextUnitVector(),
			speed = random:NextNumber(26, 110),
			spin = CFrame.identity,
		})
	end
end

-- Moves what the bang has thrown away; it slows down but never stops.
local function moveShards(stage: Stage, now: number)
	local bangAt = stage.bangAt
	if not bangAt then
		return
	end
	local age = now - bangAt
	local travelled = (1 - math.exp(-1.6 * age)) / 1.6 + age * 0.12
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for index, shard in stage.shards do
		local at = shard.direction * shard.speed * travelled
		parts[index] = shard.part
		places[index] = BASE * CFrame.lookAt(at, at + shard.direction, Vector3.xAxis)
	end
	Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	stage.shake = math.max(stage.shake, 3 * math.exp(-2.6 * age))
end

-- Act: a galaxy for each parent; they circle each other and crash.
local function galaxyAct(stage: Stage, seconds: number): Act
	local galaxies: { Rig } = {}
	local nextArc = 0
	return {
		seconds = seconds,
		begin = function()
			local random = Random.new()
			for _, theme in stage.themes do
				table.insert(galaxies, buildGalaxy(stage.folder, theme, random))
			end
			boom("charge", 1)
		end,
		update = function(share, time)
			local fall = share ^ 2.4
			local radius = 38 * (1 - fall)
			local turn = fall * 4 + share * 0.7
			for index, rig in galaxies do
				local side = if index == 1 then -1 else 1
				local at = Vector3.new(
					math.cos(turn) * radius * side,
					math.sin(turn) * radius * 0.45 * side,
					math.sin(turn) * radius * 0.5 * side + 12 * (1 - share)
				)
				rig.hub.CFrame = BASE
					* CFrame.new(at)
					* CFrame.Angles(math.rad(-52 + index * 14), 0, side * math.rad(24))
					* CFrame.Angles(0, -(time * 1.6 + share ^ 3 * 9), 0)
			end
			if time >= nextArc then
				nextArc = time + 0.08
				for index, theme in stage.themes do
					if theme.electric then
						local parts = galaxies[index].parts
						local a, b = parts[math.random(#parts)], parts[math.random(#parts)]
						Bolt.draw(a.Position, b.Position, {
							width = 0.3,
							color = theme.glow,
							seconds = 0.25,
							halo = true,
						})
					end
				end
			end
			stage.shake = share ^ 5 * 1.4
			stage.push = share * 6
		end,
	}
end

-- Act: the rest of both galaxies falls together into a black hole. It stays for the reveal.
local function holeAct(stage: Stage, seconds: number, keep: { (time: number) -> () }): Act
	local radius = 8
	local hole: Part
	local rings: { Rig } = {}
	local halo: Rig
	return {
		seconds = seconds,
		begin = function()
			local a, b = stage.themes[1], stage.themes[2]
			hole = newPart(stage.folder, Vector3.one, BLACK, true)
			hole.CFrame = BASE
			for i = 1, 6 do
				local rig = newRig(stage.folder)
				local heat = 1 - (i - 1) / 5 -- the innermost ring is white hot
				attachRing(rig, CFrame.identity, radius + 0.6 + i * 1.75, 1.35, {
					a.glow:Lerp(a.accent, 1 - heat):Lerp(WHITE, heat * 0.6),
					b.glow:Lerp(b.accent, 1 - heat):Lerp(WHITE, heat * 0.6),
				})
				table.insert(rings, rig)
			end
			-- Light bent around the hole, always facing the camera.
			halo = newRig(stage.folder)
			local upright = CFrame.Angles(math.rad(90), 0, 0)
			attachRing(halo, upright, radius + 0.5, 0.5, { WHITE, WHITE })
			attachRing(halo, upright, radius + 1.3, 0.8, { a.glow, b.glow })
			local cloud = newPart(stage.folder, Vector3.one * 56, BLACK, true)
			cloud.Transparency = 1
			cloud.CFrame = BASE
			for _, theme in stage.themes do
				emitter(cloud, {
					Texture = SPARKLE,
					Color = ColorSequence.new(theme.glow, WHITE),
					Rate = 90,
					Lifetime = NumberRange.new(0.8, 1.1),
					Speed = NumberRange.new(24, 28),
					Shape = Enum.ParticleEmitterShape.Sphere,
					ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
					ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
					Size = NumberSequence.new(1.5, 0.2),
				})
			end
			boom("collapse", 1)
			table.insert(keep, function(time)
				local grown = smooth(0, 1.1, time)
				hole.Size = Vector3.one * (radius * 2 * grown + math.sin(time * 5) * 0.25 * grown)
				for i, rig in rings do
					local shown = smooth(0.25 + i * 0.13, 0.75 + i * 0.13, time)
					rig.hub.CFrame = BASE
						* CFrame.Angles(math.rad(-15), 0, math.rad(11))
						* CFrame.Angles(0, time * (3.6 - i * 0.42), 0)
					if shown < 1 or rig.parts[1].Transparency > 0.05 then
						for _, part in rig.parts do
							part.Transparency = 1 - shown
						end
					end
				end
				halo.hub.CFrame = BASE * CFrame.Angles(0, 0, time * 1.4)
				local lit = 1 - smooth(0.7, 1.2, time)
				if lit > 0 or halo.parts[1].Transparency > 0 then
					for _, part in halo.parts do
						part.Transparency = lit
					end
				end
			end)
		end,
		update = function(share)
			stage.shake = math.max(share ^ 3 * 0.8, 0.12)
			stage.push = 6 - share * 4
		end,
	}
end

-- Big "1 in N" in the middle, with name and rarity below. Returns what moves it.
local function buildNumber(
	reveal: Reveal,
	root: Frame,
	color: Color3
): (time: number, slide: boolean) -> ()
	local def, trait = reveal.def, reveal.trait
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.3),
		ZIndex = 4,
		Parent = root,
	})
	local scale = Ui.new("UIScale", { Parent = holder })
	local label = Ui.label("1 in 1", 130, {
		Font = Enum.Font.GothamBlack,
		Size = UDim2.fromScale(1, 0.62),
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = holder,
	})
	Ui.new("UIStroke", { Color = Color3.fromRGB(8, 8, 20), Thickness = 5, Parent = label })
	Ui.new("UIGradient", {
		Color = ColorSequence.new(color:Lerp(WHITE, 0.75), color),
		Rotation = 90,
		Parent = label,
	})
	local names = Creatures.RARITY_NAMES[def.tier]
	if trait then
		names = `{trait.name} {names}`
	end
	local nameLabel = Ui.label(`{names}: {def.name}`, 38, {
		Position = UDim2.fromScale(0, 0.64),
		Size = UDim2.fromScale(1, 0.3),
		TextColor3 = color:Lerp(WHITE, 0.35),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = holder,
	})
	local nameStroke = Ui.new("UIStroke", {
		Color = Color3.fromRGB(8, 8, 20),
		Thickness = 3,
		Transparency = 1,
		Parent = nameLabel,
	})
	return function(time, slide)
		-- Counts faster and faster up to the number, then bounces once.
		local share = math.clamp(time / COUNT_SECONDS, 0, 1)
		label.Text = `1 in {Ui.dots(math.round(reveal.odds ^ share))}`
		local landed = math.max(time - COUNT_SECONDS, 0)
		scale.Scale = 0.55 + 0.45 * share + 0.28 * math.exp(-7 * landed) * share ^ 6
		if slide then
			local down = smooth(COUNT_SECONDS + 0.1, COUNT_SECONDS + 0.5, time)
			holder.Position = UDim2.fromScale(0.5, 0.5 + down * 0.3)
		end
		local shown = 1 - smooth(COUNT_SECONDS, COUNT_SECONDS + 0.25, time)
		nameLabel.TextTransparency = shown
		nameStroke.Transparency = shown
	end
end

-- Act: number, and the creature comes out of the light or the black hole towards the camera.
local function revealAct(
	stage: Stage,
	reveal: Reveal,
	root: Frame,
	color: Color3,
	seconds: number,
	fromHole: boolean
): Act
	local model: Model
	local full = 1
	local moveNumber: (time: number, slide: boolean) -> ()
	local halo: Rig
	return {
		seconds = seconds,
		begin = function()
			moveNumber = buildNumber(reveal, root, color)
			model = newCreature(stage.folder, reveal.def, reveal.trait, 15)
			full = model:GetScale()
			model:ScaleTo(full * 0.02)
			halo = newRig(stage.folder)
			if not fromHole then
				-- Rings of light in the colours of both parents.
				local upright = CFrame.Angles(math.rad(90), 0, 0)
				local a, b = stage.themes[1], stage.themes[2]
				attachRing(halo, upright, 11, 0.7, { a.glow, b.glow })
				attachRing(halo, upright, 13, 0.35, { b.accent, a.accent })
				emitter(halo.hub, {
					Texture = SPARKLE,
					Color = ColorSequence.new(color:Lerp(WHITE, 0.4), color),
					Rate = 70,
					Lifetime = NumberRange.new(0.8, 1.5),
					Speed = NumberRange.new(12, 24),
					SpreadAngle = Vector2.new(180, 180),
					Size = NumberSequence.new(1.6, 0),
				})
			end
			local lamp = newPart(stage.folder, Vector3.one, BLACK)
			lamp.Transparency = 1
			lamp.CFrame = BASE * CFrame.new(-6, 12, -30)
			local light = Instance.new("PointLight")
			light.Range = 50
			light.Brightness = 1.6
			light.Color = color:Lerp(WHITE, 0.7)
			light.Parent = lamp
			if fromHole then
				boom("bang", 0.5)
				flash(stage, color, 0.5)
			end
		end,
		update = function(_, time)
			moveNumber(time, true)
			halo.hub.CFrame = BASE * CFrame.new(0, 3, 6) * CFrame.Angles(0, 0, time * 0.9)
			local out = smooth(COUNT_SECONDS * 0.6, COUNT_SECONDS + 0.7, time)
			local spin = (1 - out) * 7
			model:ScaleTo(full * (0.02 + 0.98 * out))
			model:PivotTo(
				BASE
					* CFrame.new(0, 3.4 * out + math.sin(time * 2) * 0.35 * out, -16 * out)
					* CFrame.Angles(0, spin + 0.45 + math.sin(time * 0.9) * 0.25, 0)
			)
			stage.shake = 0.35 * math.exp(-3 * time) + 0.05
			stage.push = 4
		end,
	}
end

---------------------------------------------------------------------------

local function setControls(enabled: boolean)
	local scripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if module and module:IsA("ModuleScript") then
		local controls = (require :: any)(module):GetControls()
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end

-- Hides every other screen; returns what brings them back.
local function hideScreens(): () -> ()
	local hidden: { ScreenGui } = {}
	for _, screen in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if screen:IsA("ScreenGui") and screen.Enabled and not KEEP_GUIS[screen.Name] then
			screen.Enabled = false
			table.insert(hidden, screen)
		end
	end
	return function()
		for _, screen in hidden do
			screen.Enabled = true
		end
	end
end

-- Takes the camera to the stage; returns what gives it back.
local function takeCamera(): () -> ()
	local camera = Workspace.CurrentCamera
	local kind, frame, focus, view =
		camera.CameraType, camera.CFrame, camera.Focus, camera.FieldOfView
	return function()
		local current = Workspace.CurrentCamera
		current.CFrame, current.Focus = frame, focus
		current.FieldOfView = view
		current.CameraType = kind
	end
end

local function runActs(
	stage: Stage,
	acts: { Act },
	always: { (time: number) -> () },
	finish: () -> ()
)
	local current, startedAt = 0, 0
	local alwaysFrom = 0
	local function step()
		local now = os.clock()
		if current == 0 or now - startedAt >= acts[current].seconds then
			if current > 0 then
				acts[current].update(1, acts[current].seconds)
			end
			current += 1
			startedAt = now
			if current > #acts then
				finish()
				return
			end
			local before = #always
			acts[current].begin()
			if #always > before then
				alwaysFrom = now
			end
		end
		local act = acts[current]
		local time = now - startedAt
		act.update(math.clamp(time / math.max(act.seconds, 0.01), 0, 1), time)
		for _, move in always do
			move(now - alwaysFrom)
		end
		moveShards(stage, now)

		local camera = Workspace.CurrentCamera
		local wobble = Vector3.new(math.noise(now * 14, 1), math.noise(now * 14, 2), 0)
			* stage.shake
			* 2
		-- Portrait screens are narrow, so the camera stands farther back.
		local shape = camera.ViewportSize
		local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
		local eye = Vector3.new(EYE.X, EYE.Y, EYE.Z * back + stage.push)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FIELD_OF_VIEW
		camera.CFrame = CFrame.lookAt(BASE * (eye + wobble), BASE * (wobble * 1.6))
		camera.Focus = BASE
	end
	return step
end

-- Calls `done` when the show is over or skipped.
function FusionShow.play(reveal: Reveal, done: () -> ())
	if stop then
		stop()
	end
	local level = if reveal.quick then 1 else FusionShow.stage(reveal.odds)
	local trait = reveal.trait
	local color = (if trait then trait.color else nil) or Creatures.RARITY_COLORS[reveal.def.tier]

	local root = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	local flashFrame = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 3,
		Parent = root,
	})
	local connection: RBXScriptConnection
	local cleanups: { () -> () } = {}
	local over = false
	-- Ends the show without a result, because the next one is waiting.
	local function cancel()
		if over then
			return
		end
		over = true
		stop = nil
		connection:Disconnect()
		for _, cleanup in cleanups do
			cleanup()
		end
		root:Destroy()
	end
	local function finish()
		if not over then
			cancel()
			done()
		end
	end
	stop = cancel

	if level == 1 then
		-- Just the number over a darker screen; the game goes on behind it.
		root.BackgroundColor3 = Color3.fromRGB(6, 6, 18)
		root.BackgroundTransparency = 0.45
		local moveNumber = buildNumber(reveal, root, color)
		local startedAt = os.clock()
		connection = RunService.PreRender:Connect(function()
			local time = os.clock() - startedAt
			moveNumber(time, false)
			if time > COUNT_SECONDS + 1 then
				finish()
			end
		end)
		return
	end

	local folder = Instance.new("Folder")
	folder.Name = "FusionShow"
	local stage: Stage = {
		folder = folder,
		flash = flashFrame,
		shake = 0,
		push = 0,
		themes = { themeOf(reveal.parents[1]), themeOf(reveal.parents[2]) },
		shards = {},
		bangAt = nil,
	}
	if reveal.parents[1].id == reveal.parents[2].id then
		-- Two of a kind: the second one in brighter colours.
		local twin = stage.themes[2]
		twin.accent = twin.accent:Lerp(WHITE, 0.45)
		twin.glow = twin.glow:Lerp(WHITE, 0.45)
	end
	buildRoom(folder)
	folder.Parent = Workspace

	local always: { (time: number) -> () } = {}
	local acts: { Act } = {}
	-- Clears away what an act has built, except the room and everything that must stay.
	local function after(act: Act, last: (now: number) -> ()): Act
		local begin = act.begin
		local built: { Instance } = {}
		act.begin = function()
			local before = #folder:GetChildren()
			begin()
			built = { table.unpack(folder:GetChildren(), before + 1) }
		end
		table.insert(acts, act)
		return {
			seconds = 0,
			begin = function()
				for _, instance in built do
					instance:Destroy()
				end
				last(os.clock())
			end,
			update = function() end,
		}
	end
	table.insert(
		acts,
		after(dnaAct(stage, reveal.parents, if level == 2 then 2 else 2.3), function()
			flash(stage, WHITE, 0.6)
			boom("thunder", 0.8)
		end)
	)
	if level >= 3 then
		table.insert(
			acts,
			after(galaxyAct(stage, 2.8), function(now)
				bang(stage, now)
			end)
		)
	end
	if level >= 4 then
		-- First only the bang, then the hole grows in the middle of the debris.
		table.insert(acts, {
			seconds = 0.9,
			begin = function() end,
			update = function()
				stage.shake = 0
			end,
		})
		table.insert(acts, holeAct(stage, 2.4, always))
	end
	table.insert(acts, revealAct(stage, reveal, root, color, 2 + level * 0.45, level >= 4))

	Ui.button("", BLACK, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = root,
	}, finish):ClearAllChildren()
	Ui.label("Tippen zum Überspringen", 16, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -10),
		Size = UDim2.new(0.8, 0, 0, 20),
		TextColor3 = Color3.fromRGB(150, 155, 185),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = root,
	})
	table.insert(cleanups, hideScreens())
	table.insert(cleanups, takeCamera())
	table.insert(cleanups, function()
		folder:Destroy()
		ProximityPromptService.Enabled = true
		setControls(true)
	end)
	ProximityPromptService.Enabled = false
	setControls(false)
	local step = runActs(stage, acts, always, finish)
	connection = RunService.PreRender:Connect(function()
		-- A mistake in the show must never leave the player on a black screen.
		local worked, problem = pcall(step)
		if not worked then
			warn(`[FusionShow] {problem}`)
			finish()
		end
	end)
end

function FusionShow.init()
	gui = Ui.screen("FusionShow", 34)
	gui.IgnoreGuiInset = true
end

return FusionShow
