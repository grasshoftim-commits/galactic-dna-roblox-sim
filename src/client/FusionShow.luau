--!strict
-- The reveal after a fusion, seen only by the owner. Every rarity adds a scene, and a number that
-- climbs from scene to scene lets the player hope for more:
--   1  two sparks spiral into each other over the game, then the number
--   2  the screen goes black and the DNA of both parents winds into one
--   3  + their world is struck by a beam from the sky or a meteor
--   4  + the world breaks in two and shoots the creature out
--   5  + the camera dives into the core, where two galaxies collide
--   6  + a black hole is born
--   7  + a clock with gears ticks inside it until time stands still
--   8  + the screen itself cracks like glass
-- Built far away from everything else, the camera is taken there for some seconds.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Types = require(Shared.Types)

local Bolt = require(script.Parent.Bolt)
local Clock = require(script.Parent.Show.Clock)
local Kit = require(script.Parent.Show.Kit)
local ShotSound = require(script.Parent.ShotSound)
local Ui = require(script.Parent.Ui)
local Worlds = require(script.Parent.Show.Worlds)

type CreatureDef = Types.CreatureDef
type Stage = Kit.Stage
type Theme = Kit.Theme
type Rig = Kit.Rig
type Act = Kit.Act

export type Reveal = {
	def: CreatureDef,
	trait: Types.Trait?,
	odds: number, -- the N of "1 in N"
	parents: { CreatureDef }, -- two of them
	quick: boolean, -- without the scenes, e.g. on the treadmill
}

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local INK = Color3.fromRGB(8, 8, 20)
local FIELD_OF_VIEW = 60
local ROOM = 300
local TAU = math.pi * 2
local COUNT_SECONDS = 0.8
local FOLLOW = 7 -- how quickly the camera follows
local KEEP_GUIS = { FusionShow = true, MutationResult = true, Toasts = true }

local FusionShow = {}

local gui: ScreenGui
local stop: (() -> ())? = nil

function FusionShow.stage(odds: number): number
	local stage = 1
	for index, from in Config.SHOW_STAGES do
		if odds >= from then
			stage = index
		end
	end
	return stage
end

---------------------------------------------------------------------------
-- Scenes

local function buildRoom(folder: Folder)
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local size = Vector3.one * ROOM * 2 - axis * (ROOM * 2 - 1)
			Kit.part(folder, size, BLACK).CFrame = BASE * CFrame.new(axis * ROOM * side)
		end
	end
	local random = Random.new(7)
	for _ = 1, 110 do
		local direction = random:NextUnitVector()
		local at = Vector3.new(direction.X, direction.Y, math.abs(direction.Z) + 0.2).Unit * 230
		local bright = random:NextNumber(0.25, 1)
		local star = Kit.part(folder, Vector3.one * bright * 1.1, BLACK:Lerp(WHITE, bright), true)
		star.CFrame = BASE * CFrame.new(at)
	end
end

-- Both parents float inside their own DNA, then the strands wind into each other.
local function dnaAct(stage: Stage, parents: { CreatureDef }, seconds: number): Act
	local strands: { Rig } = {}
	local models: { Model } = {}
	local scales: { number } = {}
	return {
		seconds = seconds,
		goal = Config.SHOW_STAGES[2],
		begin = function()
			for index, def in parents do
				local theme = stage.themes[index]
				local rig = Kit.rig(stage.folder)
				local steps, height, radius = 30, 46, 5
				local function point(i: number, side: number): Vector3
					local angle = i * 0.38
					return Vector3.new(
						math.cos(angle) * radius * side,
						(i / steps - 0.5) * height,
						math.sin(angle) * radius * side
					)
				end
				for i = 0, steps do
					for _, side in { -1, 1 } do
						local tint = if side < 0 then theme.accent else theme.glow
						Kit.attach(rig, Vector3.one, CFrame.new(point(i, side)), tint, true)
						if i > 0 then
							Kit.bar(rig, point(i - 1, side), point(i, side), 0.4, tint)
						end
					end
					if i % 3 == 0 then
						local rung = theme.main:Lerp(WHITE, 0.3)
						Kit.bar(rig, point(i, 1), point(i, -1), 0.18, rung)
					end
				end
				local model = Kit.creature(stage.folder, def, nil, 7.5)
				table.insert(strands, rig)
				table.insert(models, model)
				table.insert(scales, model:GetScale())
			end
			Kit.boom("charge", 0.8)
		end,
		update = function(share, time)
			local near = Kit.smooth(0.15, 1, share) ^ 2
			local spin = time * 1.8 + share ^ 3 * 15
			for index, rig in strands do
				local side = if index == 1 then -1 else 1
				local place = BASE * CFrame.new(side * 13 * (1 - near), 0, 0)
				-- Both turn the same way at the end, a quarter apart, so they interlock.
				rig.hub.CFrame = place
					* CFrame.Angles(0, 0, side * 0.16 * (1 - near))
					* CFrame.Angles(0, spin + index * math.pi / 2, 0)
				local left = 1 - Kit.smooth(0.5, 0.9, share)
				local model = models[index]
				if left > 0.03 then
					model:ScaleTo(scales[index] * left)
					model:PivotTo(place * CFrame.Angles(0, side * (time * 0.4 - 0.5), 0))
				elseif model.Parent then
					model.Parent = nil
				end
			end
			stage.tremble = share ^ 5 * 0.3
			stage.push = share ^ 2 * 14
		end,
		finish = function()
			for index, model in models do
				model:Destroy()
				local theme = stage.themes[index]
				Kit.wave(stage, Vector3.zero, theme.glow, 60 + index * 30, 0.5 + index * 0.2)
			end
			Kit.flash(stage, WHITE, 0.55)
			Kit.boom("thunder", 0.8)
			Kit.hit(stage, 0.8)
		end,
	}
end

local function buildGalaxy(folder: Folder, theme: Theme, random: Random): Rig
	local rig = Kit.rig(folder)
	local hot = theme.glow:Lerp(WHITE, 0.6)
	Kit.attach(rig, Vector3.one * 4.5, CFrame.identity, hot, true)
	for i = 1, 3 do
		local halo = Kit.attach(rig, Vector3.one * (4.5 + i * 2), CFrame.identity, theme.glow, true)
		halo.Transparency = 0.66 + i * 0.09
	end
	for arm = 0, 1 do
		for i = 1, 95 do
			local share = i / 95
			local loose = 0.25 + share * 0.9
			local angle = arm * math.pi + share * 5.4 + random:NextNumber(-0.14, 0.14)
			local radius = 3 + share * 15 + random:NextNumber(-loose, loose)
			local lift = random:NextNumber(-0.7, 0.7) * (1.2 - share)
			local at = Vector3.new(math.cos(angle) * radius, lift, math.sin(angle) * radius)
			local tint = hot:Lerp(theme.accent, math.min(share * 1.6, 1))
			local size = random:NextNumber(0.3, 1.05) * (1.25 - share * 0.6)
			Kit.attach(rig, Vector3.one * size, CFrame.new(at), tint, true)
		end
	end
	local disc = Kit.attach(rig, Vector3.new(30, 0.5, 30), CFrame.identity, BLACK)
	disc.Transparency = 1
	Kit.emitter(disc, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(theme.accent:Lerp(theme.glow, 0.5)),
		Rate = 40,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(0, 0.5),
		LockedToPart = true,
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(7, 9),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.76),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	return rig
end

local function bang(stage: Stage)
	Kit.flash(stage, WHITE, 0.9)
	Kit.impact(stage, 0.3)
	Kit.speedLines(stage.root, stage.themes[1].glow)
	Kit.boom("bang", 1)
	Kit.boom("thunder", 1.2)
	Kit.hit(stage, 3)
	for index, theme in stage.themes do
		Kit.wave(stage, Vector3.zero, theme.glow, 190, 0.8 + index * 0.4)
	end
	local random = Random.new()
	Kit.burst(stage, Vector3.zero, 110, 115, function(i)
		local theme = stage.themes[i % 2 + 1]
		local tint = if i % 3 == 0 then theme.glow:Lerp(WHITE, 0.5) else theme.accent
		return Vector3.new(0.3, 0.3, random:NextNumber(1.5, 5)), tint
	end)
end

-- A galaxy for each parent; they circle each other and crash.
local function galaxyAct(stage: Stage, seconds: number): Act
	local galaxies: { Rig } = {}
	local nextArc = 0
	return {
		seconds = seconds,
		goal = Config.SHOW_STAGES[5],
		begin = function()
			local random = Random.new()
			for _, theme in stage.themes do
				table.insert(galaxies, buildGalaxy(stage.folder, theme, random))
			end
			Kit.boom("charge", 1)
		end,
		update = function(share, time)
			local fall = share ^ 2.6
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
					* CFrame.Angles(0, -(time * 1.4 + share ^ 3 * 9), 0)
			end
			if time >= nextArc then
				nextArc = time + 0.1
				for index, theme in stage.themes do
					if theme.electric then
						local parts = galaxies[index].parts
						local a, b = parts[math.random(#parts)], parts[math.random(#parts)]
						Bolt.draw(a.Position, b.Position, {
							width = 0.25,
							color = theme.glow,
							seconds = 0.25,
							halo = true,
						})
					end
				end
			end
			stage.tremble = share ^ 6 * 0.7
			stage.push = share * 6
			stage.orbit = (share - 1) * 0.25
		end,
		finish = function()
			bang(stage)
		end,
	}
end

-- Nothing but the debris of the bang for a moment.
local function pauseAct(stage: Stage, seconds: number): Act
	return {
		seconds = seconds,
		begin = function()
			stage.tremble, stage.orbit, stage.push = 0, 0, 0
		end,
		update = function() end,
	}
end

-- What is left of both galaxies falls together into a black hole. It stays for the reveal.
local function holeAct(stage: Stage, seconds: number): Act
	local radius = 8
	return {
		seconds = seconds,
		goal = Config.SHOW_STAGES[6],
		keep = true,
		begin = function()
			local a, b = stage.themes[1], stage.themes[2]
			local hole = Kit.part(stage.folder, Vector3.one, BLACK, true)
			hole.CFrame = BASE
			local rings: { Rig } = {}
			for i = 1, 6 do
				local rig = Kit.rig(stage.folder)
				local heat = 1 - (i - 1) / 5 -- the innermost ring is white hot
				Kit.ring(rig, CFrame.identity, radius + 0.6 + i * 1.75, 1.35, {
					a.accent:Lerp(a.glow, heat):Lerp(BLACK, 0.55 * (1 - heat)),
					b.accent:Lerp(b.glow, heat):Lerp(BLACK, 0.55 * (1 - heat)),
				})
				table.insert(rings, rig)
			end
			-- Light bent around the hole, always facing the camera.
			local halo = Kit.rig(stage.folder)
			Kit.ring(halo, Kit.UPRIGHT, radius + 0.5, 0.4, { WHITE, WHITE }, 60)
			Kit.ring(halo, Kit.UPRIGHT, radius + 1.2, 0.7, { a.glow, b.glow }, 60)
			local cloud = Kit.part(stage.folder, Vector3.one * 56, BLACK, true)
			cloud.Transparency = 1
			cloud.CFrame = BASE
			for _, theme in stage.themes do
				Kit.emitter(cloud, {
					Texture = Kit.SPARKLE,
					Color = ColorSequence.new(theme.glow, WHITE),
					Rate = 45,
					Lifetime = NumberRange.new(0.8, 1.1),
					Speed = NumberRange.new(24, 28),
					Shape = Enum.ParticleEmitterShape.Sphere,
					ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
					ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
					Size = NumberSequence.new(1.1, 0.1),
				})
			end
			Kit.boom("collapse", 1)
			local since = os.clock()
			table.insert(stage.movers, function(now, flowed)
				local age = now - since
				local grown = Kit.smooth(0, 1, age)
				hole.Size = Vector3.one * math.max(radius * 2 * grown, 0.05)
				for i, rig in rings do
					local shown = Kit.smooth(0.2 + i * 0.11, 0.7 + i * 0.11, age)
					rig.hub.CFrame = BASE
						* CFrame.Angles(
							math.rad(-15 - 75 * stage.tilt),
							0,
							math.rad(11) * (1 - stage.tilt)
						)
						* CFrame.Angles(0, flowed * (3.4 - i * 0.42), 0)
					if shown < 1 or rig.parts[1].Transparency > 0 then
						Kit.fade(rig, 1 - shown)
					end
				end
				halo.hub.CFrame = BASE * CFrame.Angles(0, 0, flowed * 1.2)
				local dark = 1 - Kit.smooth(0.6, 1.1, age)
				if dark > 0 or halo.parts[1].Transparency > 0 then
					Kit.fade(halo, dark)
				end
			end)
		end,
		update = function(share)
			stage.tremble = share ^ 3 * 0.2
			stage.push = share * 4
			stage.orbit = (1 - share) * -0.2
		end,
	}
end

---------------------------------------------------------------------------
-- Numbers

local function between(from: number, to: number, share: number): number
	return math.round(from ^ (1 - share) * to ^ share)
end

local function numberLabel(parent: Instance, color: Color3, maxSize: number): TextLabel
	local label = Ui.label("1 in 1", maxSize, {
		Font = Enum.Font.GothamBlack,
		Size = UDim2.fromScale(1, 1),
		TextColor3 = WHITE,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = parent,
	})
	Ui.new("UIStroke", { Color = INK, Thickness = 4, Parent = label })
	Ui.new("UIGradient", {
		Color = ColorSequence.new(color:Lerp(WHITE, 0.75), color),
		Rotation = 90,
		Parent = label,
	})
	return label
end

type Climb = { goTo: (goal: number, seconds: number) -> (), step: () -> (), reached: () -> number }

-- The number below the scenes. It climbs during a scene and jumps when it lands.
local function buildClimb(root: Frame): Climb
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.83),
		Size = UDim2.fromScale(0.9, 0.1),
		ZIndex = 4,
		Parent = root,
	})
	local scale = Ui.new("UIScale", { Parent = holder })
	local label = numberLabel(holder, Color3.fromRGB(190, 200, 255), 64)
	local from, to, startedAt, length = 1, 1, 0, 1
	return {
		goTo = function(goal, seconds)
			from, to = to, goal
			startedAt, length = os.clock(), seconds
		end,
		step = function()
			local time = os.clock() - startedAt
			local share = math.clamp(time / (length * 0.8), 0, 1)
			label.Text = `1 in {Ui.dots(between(from, to, share ^ 1.5))}`
			local landed = math.max(time - length * 0.8, 0)
			scale.Scale = 1 + (if share >= 1 then 0.35 * math.exp(-9 * landed) else 0)
		end,
		reached = function()
			holder:Destroy()
			return to
		end,
	}
end

-- The final "1 in N" with name and rarity below. Returns what moves it.
local function buildNumber(
	reveal: Reveal,
	root: Frame,
	color: Color3,
	from: number,
	low: boolean
): (time: number) -> ()
	local def, trait = reveal.def, reveal.trait
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, if low then 0.79 else 0.5),
		Size = UDim2.fromScale(0.94, 0.24),
		ZIndex = 4,
		Parent = root,
	})
	local scale = Ui.new("UIScale", { Parent = holder })
	local box = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0.62),
		Parent = holder,
	})
	local label = numberLabel(box, color, 120)
	local gradient = label:FindFirstChildOfClass("UIGradient")
	local names = Creatures.RARITY_NAMES[def.tier]
	if trait then
		names = `{trait.name} {names}`
	end
	local nameLabel = Ui.label(`{names}: {def.name}`, 36, {
		Position = UDim2.fromScale(0, 0.66),
		Size = UDim2.fromScale(1, 0.3),
		TextColor3 = color:Lerp(WHITE, 0.35),
		TextTransparency = 1,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = holder,
	})
	local nameStroke = Ui.new("UIStroke", {
		Color = INK,
		Thickness = 3,
		Transparency = 1,
		Parent = nameLabel,
	})
	local colorful = FusionShow.stage(reveal.odds) >= 7
	return function(time)
		local share = math.clamp(time / COUNT_SECONDS, 0, 1)
		label.Text = `1 in {Ui.dots(between(from, reveal.odds, share))}`
		local landed = math.max(time - COUNT_SECONDS, 0)
		scale.Scale = 0.6 + 0.4 * share + 0.28 * math.exp(-7 * landed) * share ^ 6
		if colorful and gradient then
			-- The rarest numbers shine in all colours.
			local hue = time * 0.25
			gradient.Rotation = 0
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(hue % 1, 0.55, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.fromHSV((hue + 0.25) % 1, 0.55, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + 0.5) % 1, 0.55, 1)),
			})
		end
		local hidden = 1 - Kit.smooth(COUNT_SECONDS, COUNT_SECONDS + 0.25, time)
		nameLabel.TextTransparency = hidden
		nameStroke.Transparency = hidden
	end
end

---------------------------------------------------------------------------
-- The creature comes out

local function revealAct(
	stage: Stage,
	reveal: Reveal,
	climb: Climb,
	color: Color3,
	level: number,
	seconds: number
): Act
	local model: Model
	local full = 1
	local middle = 0 -- height of its centre above its pivot
	local moveNumber: (time: number) -> ()
	local halo: Rig
	local rays: Rig?
	local shot = level >= 4 -- thrown at the camera instead of floating out
	local START = 0.35
	local out = false
	return {
		seconds = seconds,
		begin = function()
			moveNumber = buildNumber(reveal, stage.root, color, climb.reached(), true)
			model = Kit.creature(stage.folder, reveal.def, reveal.trait, 15)
			-- Tall creatures must fit on the screen as well.
			full = model:GetScale() * math.min(1, 11.5 / model:GetExtentsSize().Y)
			model:ScaleTo(full)
			middle = model:GetBoundingBox().Position.Y - model:GetPivot().Position.Y
			model:ScaleTo(full * 0.02)
			halo = Kit.rig(stage.folder)
			if level < 6 then
				-- Rings of light in the colours of both parents.
				local a, b = stage.themes[1], stage.themes[2]
				Kit.ring(halo, Kit.UPRIGHT, 11, 0.6, { a.glow, b.glow }, 60)
				Kit.ring(halo, Kit.UPRIGHT, 12.6, 0.25, { b.accent, a.accent }, 60)
				Kit.fade(halo, 1)
			end
			if level >= 5 then
				-- Beams of light that turn slowly behind it.
				local fan = Kit.rig(stage.folder)
				local count = 8 + level * 2
				for i = 1, count do
					local tint = if level >= 8 then Color3.fromHSV(i / count, 0.6, 1) else color
					local turn = CFrame.Angles(0, 0, i / count * TAU)
					local size = Vector3.new(if i % 2 == 0 then 3.4 else 1.5, 120, 0.1)
					Kit.attach(fan, size, turn * CFrame.new(0, 66, 0), tint)
				end
				Kit.fade(fan, 1)
				rays = fan
			end
			local lamp = Kit.part(stage.folder, Vector3.one, BLACK)
			lamp.Transparency = 1
			lamp.CFrame = BASE * CFrame.new(-6, 14, -32)
			local light = Instance.new("PointLight")
			light.Range = 50
			light.Brightness = 1.6
			light.Color = color:Lerp(WHITE, 0.7)
			light.Parent = lamp
			stage.tremble, stage.orbit, stage.zoom = 0, 0, 0
			stage.push = 0
		end,
		update = function(_, time)
			moveNumber(time)
			if not out and time >= START then
				out = true
				if shot then
					Kit.speedLines(stage.root, color)
					Kit.hit(stage, 0.6 + level * 0.15)
					Kit.boom("bang", 0.6)
					Kit.wave(stage, Vector3.zero, color, 70, 0.7)
				else
					Kit.boom("charge", 0.5)
				end
			end
			local since = time - START
			local grown, z, turn
			if shot then
				-- Up to the lens in a flash, slow motion there, then back to its place.
				local rush = 1 - (1 - math.clamp(since / 0.28, 0, 1)) ^ 3
				local settle = Kit.smooth(0.65, 1.35, since)
				grown = rush
				z = 6 - rush * 28 + settle * 7
				turn = (1 - rush) * 5 + 0.15 + settle * 0.35
			else
				grown = math.max(Kit.overshoot(since / 0.6), 0)
				z = -16
				turn = (1 - Kit.smooth(0, 0.7, since)) * 4 + 0.5
			end
			if since <= 0 then
				grown = 0
			end
			if since < 1.6 then
				model:ScaleTo(full * math.max(grown, 0.02))
			end
			model:PivotTo(
				BASE
					* CFrame.new(
						0,
						2.8 - middle * math.min(grown, 1) + math.sin(time * 1.8) * 0.3,
						z
					)
					* CFrame.Angles(0, turn + math.sin(time * 0.8) * 0.2, 0)
			)
			local shown = Kit.smooth(0.1, 0.7, since)
			halo.hub.CFrame = BASE
				* CFrame.new(0, 3, -8)
				* CFrame.Angles(0, 0, time * 0.6)
				* CFrame.new(0, 0, (1 - shown) * 20)
			if shown < 1 or (halo.parts[1] and halo.parts[1].Transparency > 0) then
				Kit.fade(halo, 1 - shown)
			end
			if rays then
				rays.hub.CFrame = BASE * CFrame.new(0, 2, 34) * CFrame.Angles(0, 0, time * 0.16)
				if since < 1 then
					Kit.fade(rays, 1 - shown * 0.24)
				end
			end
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

-- The ships and comets of the real sky would fly through the show.
local function hideSky(): () -> ()
	local sky = Workspace:FindFirstChild("SkyFx")
	if sky then
		sky.Parent = nil
	end
	return function()
		if sky then
			sky.Parent = Workspace
		end
	end
end

-- Remembers the camera; returns what gives it back.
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

-- Black bars above and below, as in the cinema.
local function buildBars(root: Frame)
	for _, edge in { 0, 1 } do
		local bar = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, edge),
			BackgroundColor3 = BLACK,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, edge),
			Size = UDim2.fromScale(1, 0),
			ZIndex = 4,
			Parent = root,
		})
		TweenService:Create(
			bar,
			TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 0.075) }
		):Play()
	end
end

-- Common results: two sparks spiral into each other above the running game.
local function playSpark(root: Frame, reveal: Reveal, color: Color3, finish: () -> ()): () -> ()
	local MEET = 0.75
	local themes = { Kit.themeOf(reveal.parents[1]), Kit.themeOf(reveal.parents[2]) }
	root.BackgroundColor3 = Color3.fromRGB(6, 6, 18)
	root.BackgroundTransparency = 1
	TweenService:Create(root, TweenInfo.new(0.25), { BackgroundTransparency = 0.4 }):Play()
	local trails: { { Frame } } = {}
	local tail = 14
	for index, theme in themes do
		trails[index] = {}
		for i = 1, tail do
			local fade = (i - 1) / tail
			trails[index][i] = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = theme.glow:Lerp(if i == 1 then WHITE else theme.accent, 0.6),
				BackgroundTransparency = fade * 0.8,
				BorderSizePixel = 0,
				ZIndex = 3,
				Parent = root,
			}, { Ui.round() })
		end
	end
	local moveNumber: ((time: number) -> ())? = nil
	local startedAt = os.clock()
	local camera = Workspace.CurrentCamera
	ShotSound.boom(camera.CFrame.Position, "charge", 0.35)
	return function()
		local time = os.clock() - startedAt
		if time < MEET then
			local unit = math.min(root.AbsoluteSize.X, root.AbsoluteSize.Y)
			for index, trail in trails do
				for i, dot in trail do
					local share = math.clamp((time - (i - 1) * 0.014) / MEET, 0, 1)
					local angle = (index - 1) * math.pi + share ^ 1.6 * 9
					local radius = unit * 0.34 * (1 - share ^ 2.2)
					local size = unit * 0.045 * (1 - (i - 1) / tail * 0.75)
					dot.Position = UDim2.new(
						0.5,
						math.cos(angle) * radius,
						0.5,
						math.sin(angle) * radius * 0.8
					)
					dot.Size = UDim2.fromOffset(size, size)
				end
			end
			return
		end
		local move = moveNumber
		if not move then
			for _, trail in trails do
				for _, dot in trail do
					dot:Destroy()
				end
			end
			for index, theme in themes do
				local ring = Ui.new("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Position = UDim2.fromScale(0.5, 0.5),
					ZIndex = 3,
					Parent = root,
				}, { Ui.round() })
				local line =
					Ui.new("UIStroke", { Color = theme.glow, Thickness = 9, Parent = ring })
				local reach = root.AbsoluteSize.Y * (0.5 + index * 0.35)
				local info = TweenInfo.new(
					0.45 + index * 0.12,
					Enum.EasingStyle.Quart,
					Enum.EasingDirection.Out
				)
				TweenService:Create(ring, info, { Size = UDim2.fromOffset(reach, reach) }):Play()
				TweenService:Create(line, info, { Thickness = 0, Transparency = 1 }):Play()
			end
			Kit.speedLines(root, themes[1].glow:Lerp(themes[2].glow, 0.5))
			ShotSound.boom(Workspace.CurrentCamera.CFrame.Position, "bang", 0.3)
			move = buildNumber(reveal, root, color, 1, false)
			moveNumber = move
		end
		(move :: (number) -> ())(time - MEET)
		if time > MEET + COUNT_SECONDS + 0.9 then
			finish()
		end
	end
end

-- Runs the scenes one after the other and moves the camera.
local function runActs(stage: Stage, acts: { Act }, climb: Climb, finish: () -> ()): () -> ()
	local current, startedAt = 0, 0
	local last = os.clock()
	local flowed = 0
	local push, orbit, zoom = 0, 0, 0
	return function()
		local now = os.clock()
		local passed = math.min(now - last, 0.1)
		last = now
		if current == 0 or now - startedAt >= acts[current].seconds then
			local old = acts[current]
			if old then
				old.update(1, old.seconds)
				if old.finish then
					old.finish()
				end
				if not old.keep then
					stage.folder:Destroy()
				end
			end
			current += 1
			startedAt = now
			local new = acts[current]
			if not new then
				finish()
				return
			end
			local folder = Instance.new("Folder")
			folder.Parent = stage.home
			stage.folder = folder
			if new.goal then
				climb.goTo(new.goal, new.seconds)
			end
			new.begin()
		end
		local act = acts[current]
		local time = now - startedAt
		act.update(math.clamp(time / math.max(act.seconds, 0.01), 0, 1), time)
		if current < #acts then
			climb.step()
		end
		flowed += passed * stage.flow
		for _, move in stage.movers do
			move(now, flowed)
		end
		Kit.moveShards(stage, now)

		local follow = 1 - math.exp(-FOLLOW * passed)
		push += (stage.push - push) * follow
		orbit += (stage.orbit - orbit) * follow
		zoom += (stage.zoom - zoom) * follow
		local shake = stage.tremble + stage.jolt * math.exp(-5 * (now - stage.joltAt))
		local wobble = Vector3.new(math.noise(now * 13, 1), math.noise(now * 13, 2), 0) * shake * 2
		local camera = Workspace.CurrentCamera
		-- Portrait screens are narrow, so the camera stands farther back.
		local shape = camera.ViewportSize
		local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
		local eye = CFrame.Angles(0, orbit, 0)
			* Vector3.new(Kit.EYE.X, Kit.EYE.Y, Kit.EYE.Z * back + push)
		stage.view = CFrame.lookAt(BASE * (eye + wobble), BASE * (wobble * 1.4))
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FIELD_OF_VIEW + zoom
		camera.CFrame = stage.view
		camera.Focus = BASE
	end
end

-- Which scenes belong to a level. The first ones get shorter, so that nobody waits too long.
local function chooseActs(
	stage: Stage,
	reveal: Reveal,
	climb: Climb,
	color: Color3,
	level: number
): { Act }
	local from = Config.SHOW_STAGES
	local acts = { dnaAct(stage, reveal.parents, if level >= 5 then 1.6 else 2) }
	if level == 3 then
		table.insert(acts, Worlds.act(stage, "strike", 2.2, from[3]))
	elseif level == 4 then
		table.insert(acts, Worlds.act(stage, "split", 2.8, from[4]))
	elseif level >= 5 then
		table.insert(acts, Worlds.act(stage, "dive", 2.7, from[4]))
		table.insert(acts, galaxyAct(stage, 2.5))
		table.insert(acts, pauseAct(stage, if level == 5 then 0.35 else 0.7))
	end
	if level >= 6 then
		table.insert(acts, holeAct(stage, if level == 6 then 2 else 1.6))
	end
	if level >= 7 then
		table.insert(acts, Clock.act(stage, 4, from[7]))
	end
	if level >= 8 then
		table.insert(acts, Clock.shatterAct(stage, 1.3, from[8]))
	end
	table.insert(acts, revealAct(stage, reveal, climb, color, level, 2.6 + level * 0.3))
	return acts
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
	local connection: RBXScriptConnection? = nil
	local cleanups: { () -> () } = {}
	local over = false
	-- Ends the show without a result, because the next one is waiting.
	local function cancel()
		if over then
			return
		end
		over = true
		stop = nil
		if connection then
			connection:Disconnect()
		end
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

	-- A mistake in the show must never leave the player on a black screen.
	local function run(step: () -> ())
		connection = RunService.PreRender:Connect(function()
			local worked, problem = pcall(step)
			if not worked then
				warn(`[FusionShow] {problem}`)
				finish()
			end
		end)
	end

	if level == 1 then
		run(playSpark(root, reveal, color, finish))
		return
	end

	local home = Instance.new("Folder")
	home.Name = "FusionShow"
	buildRoom(home)
	home.Parent = Workspace
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "FusionTone"
	tone.Parent = Workspace.CurrentCamera
	local stage: Stage = {
		home = home,
		folder = home,
		root = root,
		flash = Ui.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Parent = root,
		}),
		tone = tone,
		themes = { Kit.themeOf(reveal.parents[1]), Kit.themeOf(reveal.parents[2]) },
		shards = {},
		push = 0,
		orbit = 0,
		zoom = 0,
		tremble = 0,
		joltAt = 0,
		jolt = 0,
		view = BASE,
		flow = 1,
		tilt = 0,
		movers = {},
	}
	if reveal.parents[1].id == reveal.parents[2].id then
		-- Two of a kind: the second one in brighter colours.
		local twin = stage.themes[2]
		twin.accent = twin.accent:Lerp(WHITE, 0.45)
		twin.glow = twin.glow:Lerp(WHITE, 0.45)
	end

	buildBars(root)
	Ui.button("", BLACK, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = root,
	}, finish):ClearAllChildren()
	Ui.label("Tippen zum Überspringen", 14, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.9625),
		Size = UDim2.new(0.8, 0, 0, 18),
		TextColor3 = Color3.fromRGB(120, 125, 150),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
		Parent = root,
	})
	table.insert(cleanups, hideSky())
	table.insert(cleanups, hideScreens())
	table.insert(cleanups, takeCamera())
	table.insert(cleanups, function()
		home:Destroy()
		tone:Destroy()
		ProximityPromptService.Enabled = true
		setControls(true)
	end)
	ProximityPromptService.Enabled = false
	setControls(false)
	local climb = buildClimb(root)
	run(runActs(stage, chooseActs(stage, reveal, climb, color, level), climb, finish))
end

function FusionShow.init()
	gui = Ui.screen("FusionShow", 34)
	gui.IgnoreGuiInset = true
end

return FusionShow
