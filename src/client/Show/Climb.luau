--!strict
-- How rare it is: the core shoots up through the dark, faster with every rarity. Each one flashes over
-- the whole screen, gives the core its colour and more power, and the number below it races up. At
-- the end the camera dives into the light of the core.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local MutationLogic = require(Shared.Util.MutationLogic)

local Core = require(script.Parent.Core)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local INK = Color3.fromRGB(8, 8, 20)
local TAU = math.pi * 2
local SMOOTH = Enum.Material.SmoothPlastic
local smooth = Kit.smooth

local FIRST, STEP, HOLD, DIVE =
	Timing.CLIMB.first, Timing.CLIMB.step, Timing.CLIMB.hold, Timing.CLIMB.dive
local RAYS_FROM, CRACKS_FROM = 6, 8 -- rarities
local RAIN = 54
local PLACE = V(0, 7, 0) -- where the core flies, above the number
local ENTER = 0.35 -- seconds until it is there
local NUMBER_AT = 0.7 -- height of the number on the screen

local Climb = {}

-- Lines as if the screen was broken.
local function crackScreen(root: Frame)
	local holder = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Name = Title.NAME, -- goes away with everything else when the scenes are skipped
		Size = UDim2.fromScale(1, 1),
		ZIndex = 5,
		Parent = root,
	})
	local reach = root.AbsoluteSize.Magnitude / 2
	for arm = 1, 11 do
		local angle = (arm + math.random() * 0.7) / 11 * TAU
		local from = Vector2.new(math.cos(angle), math.sin(angle)) * reach * 0.16
		for piece = 1, 4 do
			local bend = angle + (math.random() - 0.5) * 0.9
			local to = from
				+ Vector2.new(math.cos(bend), math.sin(bend))
					* reach
					* (0.1 + math.random() * 0.14)
			local middle, way = (from + to) / 2, to - from
			Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.1 + piece * 0.1,
				BorderSizePixel = 0,
				Position = UDim2.new(0.5, middle.X, 0.5, middle.Y),
				Rotation = math.deg(math.atan2(way.Y, way.X)),
				Size = UDim2.fromOffset(way.Magnitude + 1, math.max(5 - piece, 1)),
				ZIndex = 5,
				Parent = holder,
			})
			from = to
		end
	end
	return holder
end

-- The rarities on the way: those that every planet has, then the one that is only found where this
-- creature comes from.
local function ladder(tier: number): { number }
	local rungs: { number } = {}
	for step = 1, math.min(tier, Hybrids.COMMON_TIERS) do
		rungs[step] = step
	end
	if tier > Hybrids.COMMON_TIERS then
		table.insert(rungs, tier)
	end
	return rungs
end

-- What the number passes at the end of a rarity, as exact as the result.
local function goal(tier: number?): number
	return if tier then MutationLogic.exact(Config.SHOW_ODDS[tier], `rung {tier}`) else 1
end

-- `target`: the N of "1 in N" where the number ends.
function Climb.act(stage: Stage, core: Core.Core, tier: number, target: number): Kit.Act
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.6 else 1
	local rungs = ladder(tier)
	local last = #rungs
	local climbing = FIRST + (last - 1) * STEP
	local might = if tier == Hybrids.ULTRA_TIER then #HOLD else last -- how wild it gets
	local told = climbing + HOLD[might]
	local seconds = told + DIVE

	local wall: Part
	local rain: { BasePart } = {}
	local rainAt: { Vector3 } = {}
	local rainFast: { number } = {}
	local rays: Kit.Rig
	local sparks: ParticleEmitter
	local smoke: ParticleEmitter
	local holder: Frame
	local scale: UIScale
	local label: TextLabel
	local cracks: Frame?
	local step, stepAt = 0, 0
	local color = WHITE
	local landed, diving = false, false
	local fallen, movedAt = 0, 0 -- how far everything has rushed past

	local function kick(time: number, power: number)
		stepAt = time
		core.glow(color)
		Kit.hit(stage, 0.5 + power * 1.6)
		sparks.Color = ColorSequence.new(WHITE, color)
		smoke.Color = ColorSequence.new(color:Lerp(WHITE, 0.5), color)
		sparks:Emit(math.round((14 + power * 40) * thrift))
		smoke:Emit(math.round((3 + power * 8) * thrift))
		Kit.speedLines(stage.root, color)
	end

	local function nextStep(time: number)
		step += 1
		color = Creatures.RARITY_COLORS[rungs[step]]
		local power = step / 11
		kick(time, power)
		Score.play("hit", 0.35 + power * 0.5, 0.85 + step * 0.05)
		Score.play("bell", 0.5, 0.7 + step * 0.09)
	end

	-- The number stands.
	local function land(time: number)
		landed = true
		color = stage.color
		kick(time, might / 11)
		core.feed(true)
		Score.play("slam", 0.4 + might * 0.05)
		if might >= 4 then
			Kit.wave(stage, PLACE, color, 110, 0.7)
		end
		if might >= CRACKS_FROM then
			cracks = crackScreen(stage.root)
			Score.play("glass")
		end
	end

	return {
		seconds = seconds,
		begin = function()
			stage.calm = true
			stage.sky = BLACK
			stage.glow = 0.7
			core.tail(true)
			Score.bed("space")
			Score.rise(if might >= 6 then "riseHuge" else "riseWild", seconds, 0.9)
			wall = Kit.part(stage.folder, V(900, 700, 1), BLACK)
			wall.CFrame = BASE * CFrame.new(0, 0, 90)
			local heart = Kit.part(stage.folder, V(6, 6, 1), BLACK)
			heart.Transparency = 1
			heart.CFrame = BASE * CFrame.new(PLACE)
			-- Both are left behind, because the core flies up.
			sparks = Kit.emitter(heart, {
				Enabled = false,
				Acceleration = V(0, -90, 0),
				Texture = Kit.SPARKLE,
				Lifetime = NumberRange.new(0.5, 1.1),
				Speed = NumberRange.new(16, 60),
				Drag = 1,
				SpreadAngle = Vector2.new(180, 180),
				Size = NumberSequence.new(2.6, 0),
			})
			smoke = Kit.emitter(heart, {
				Enabled = false,
				Acceleration = V(0, -120, 0),
				Texture = Kit.SMOKE,
				Lifetime = NumberRange.new(0.5, 0.9),
				Speed = NumberRange.new(4, 18),
				SpreadAngle = Vector2.new(180, 180),
				Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(5, 16),
				Transparency = NumberSequence.new(0.55, 1),
			})
			-- Bricks in the colours of both parents rush past.
			for i = 1, math.round(RAIN * thrift) do
				local theme = stage.themes[i % 2 + 1]
				local size = random:NextNumber(0.8, 2)
				local brick =
					Kit.part(stage.folder, V(size * 0.8, size * 2.4, size * 0.8), theme.glow)
				if i % 3 ~= 0 then
					brick.Material, brick.Color = SMOOTH, theme.accent
				end
				rain[i] = brick
				local side = if i % 2 == 0 then 1 else -1
				rainAt[i] = V(
					side * random:NextNumber(10, 52),
					random:NextNumber(0, 90),
					random:NextNumber(-20, 40)
				)
				rainFast[i] = random:NextNumber(0.7, 1.3)
			end
			rays = Kit.rig(stage.folder)
			for i = 1, 16 do
				local turn = CFrame.Angles(0, 0, i / 16 * TAU)
				local size = V(if i % 2 == 0 then 5 else 2, 150, 0.1)
				Kit.attach(rays, size, turn * CFrame.new(0, 84, 0), WHITE)
			end
			Kit.fade(rays, 1)

			holder = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Name = Title.NAME,
				Position = UDim2.fromScale(0.5, NUMBER_AT),
				Size = UDim2.fromScale(0.4, 0.1),
				ZIndex = 2,
				Parent = stage.root,
			})
			scale = Ui.new("UIScale", { Parent = holder })
			label = Ui.label("1 zu 1", 230, {
				Font = Enum.Font.FredokaOne,
				Size = UDim2.fromScale(1, 1),
				TextColor3 = WHITE,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 2,
				Parent = holder,
			})
			Ui.new("UIStroke", { Color = INK, Thickness = 5, Parent = label })
			stage.lens, stage.look = 60, Vector3.zero
		end,
		update = function(_, time)
			while step < last and time >= (if step == 0 then 0 else FIRST + (step - 1) * STEP) do
				nextStep(time)
			end
			if not landed and time >= climbing then
				land(time)
			end
			local since = time - stepAt
			local build = math.clamp(time / told, 0, 1)
			local power = build * might / 11
			-- The whole screen in the colour of the rarity, then black again.
			local lit = math.exp(-5.5 * since) * 0.7 + (if landed then 0.1 else 0)
			wall.Color = BLACK:Lerp(Kit.dim(color), lit)

			-- The number climbs through every rarity to its goal and swells at the end.
			local from, to =
				goal(rungs[step - 1]), if step == last then target else goal(rungs[step])
			local long = if step == 1 then FIRST else STEP
			local value = if landed
				then target
				else Title.between(from, to, math.clamp(since / long, 0, 1))
			label.Text = `1 zu {Ui.dots(value)}`
			label.TextColor3 = color:Lerp(WHITE, 0.35 + 0.65 * math.exp(-4 * since))
			local final = if landed then smooth(0, 0.2, time - climbing) else 0
			local wide = 0.3 + build * 0.3 + final * (0.12 + might * 0.022)
			-- Letters cannot be larger than 100 pixels, the scale makes them really big.
			local big = 1 + final * 0.8
			local high = 0.08 + build * 0.07 + final * (0.03 + might * 0.008)
			holder.Size = UDim2.fromScale(wide / big, high / big)
			scale.Scale = big * (1 + 0.3 * math.exp(-9 * since))
			local rattle = power * 12 + final * might * 0.6
			holder.Position = UDim2.new(
				0.5,
				math.noise(time * 23, 1) * rattle,
				NUMBER_AT,
				math.noise(time * 23, 7) * rattle
			)
			holder.Rotation = math.noise(time * 17, 3) * (power * 5 + final * 2)

			-- It comes in from below as fast as it left the scene before, and swells with every step.
			local enter = math.clamp(time / ENTER, 0, 1)
			local at = V(
				math.noise(time * 3, 2) * 1.6,
				PLACE.Y - 46 * (1 - enter) ^ 3 + math.noise(time * 3, 8) * 1.4,
				0
			)
			local size = 3 + build * 1.6 + might * 0.06 + 2.2 * math.exp(-8 * since)
			core.step(at, size)

			local passed = math.max(time - movedAt, 0)
			movedAt = time
			fallen += passed * (70 + step * 22)
			local places: { CFrame } = {}
			local shown = #rain * math.clamp((step + 2) / 9, 0, 1)
			for i, spot in rainAt do
				local y = if i <= shown then 45 - (spot.Y + fallen * rainFast[i]) % 90 else -400
				places[i] = BASE * CFrame.new(spot.X, y, spot.Z) * CFrame.Angles(0, i, 0)
			end
			Workspace:BulkMoveTo(rain, places, Enum.BulkMoveMode.FireCFrameChanged)

			if step >= RAYS_FROM then
				rays.hub.CFrame = BASE
					* CFrame.new(at.X, at.Y, 70)
					* CFrame.Angles(0, 0, time * 0.5)
				Kit.fade(rays, 0.93 - 0.35 * math.exp(-3 * since))
				for _, ray in rays.parts do
					ray.Color = Kit.dim(color)
				end
			end

			-- Every step throws the camera back; it creeps closer all the time, and dives in at last.
			local dive = math.clamp((time - told) / DIVE, 0, 1) ^ 2
			local side = if stage.mirror then -1 else 1
			local lean = if step % 2 == 0 then -1 else 1
			local far = 50 - build * 8 - 15 * math.exp(-7 * since)
			local turn = math.sin(time * 1.3) * 0.2 * side
			local eye = V(math.sin(turn) * far, 2 + math.sin(time * 0.9) * 4, -math.cos(turn) * far)
			stage.eye = eye:Lerp(at + V(0, 0, -size - 2), dive)
			stage.look = at * smooth(0, 0.5, dive)
			stage.lens = 60 + 14 * math.exp(-6 * since) + dive * 30
			stage.roll = lean * (0.03 + power * 0.14) * math.exp(-3 * since)
			stage.tremble = power * 1.3 + dive * 0.5
			if time >= told and not diving then
				diving = true
				Core.flood(stage, color, DIVE)
				Score.rise("whoosh", DIVE, 0.7)
				local broken = cracks
				if broken then
					broken:Destroy()
				end
			end
		end,
		finish = function()
			for _, item in { holder :: GuiObject?, cracks } do
				if item then
					item:Destroy()
				end
			end
			core.feed(false)
			core.tail(false)
			stage.calm = false
			stage.eye = nil
			stage.tremble, stage.roll, stage.zoom = 0, 0, 0
			stage.push, stage.orbit, stage.lift = 0, 0, 0
		end,
	}
end

return Climb
