--!strict
-- The moment of suspense before a creature is shown: everything is black, only white outlines of
-- creatures can be seen. One rarity after the other flashes over the whole screen, the number in the
-- middle races up and grows, more and more flies around and the picture shakes. It ends with a big
-- question mark and darkness: it is clear how rare the creature is, but not which one it will be.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local MutationLogic = require(Shared.Util.MutationLogic)
local Types = require(Shared.Types)

local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local INK = Color3.fromRGB(8, 8, 20)
local TAU = math.pi * 2
local SMOOTH = Enum.Material.SmoothPlastic
local smooth = Kit.smooth

local FIRST, STEP = 0.75, 0.42 -- seconds of the first and of every other rarity
local HOLD = { 0.45, 0.45, 0.5, 0.8, 0.9, 1.1, 1.2, 1.3, 1.4, 1.5, 1.6 } -- of the question mark
local DARK = { 0.25, 0.25, 0.3, 0.7, 0.8, 1, 1.1, 1.2, 1.3, 1.3, 1.4 } -- seconds of black at the end
local RAIN_FROM, RAYS_FROM, CRACKS_FROM = 3, 6, 8 -- rarities
local RAIN = 54

local Climb = {}

-- A creature of this rarity as a black shape with a white line around it.
local function outline(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("ParticleEmitter") or item:IsA("Light") or item:IsA("BillboardGui") then
			item:Destroy()
		end
	end
	local line = Instance.new("Highlight")
	line.DepthMode = Enum.HighlightDepthMode.Occluded
	line.FillColor, line.FillTransparency = BLACK, 0
	line.OutlineColor, line.OutlineTransparency = WHITE, 0
	line.Parent = model
end

-- Question mark out of blocks with studs.
local MARK = { " XXX ", "X   X", "    X", "   X ", "  X  ", "     ", "  X  " }
local function buildMark(parent: Instance): Model
	local model = Instance.new("Model")
	local size = 2.7
	for row, line in MARK do
		for column = 1, #line do
			if line:sub(column, column) == "X" then
				local block = Kit.part(model, Vector3.one * size, BLACK)
				block.Material = SMOOTH
				-- +X is on the left of the screen.
				local at = V((3 - column) * size, (4 - row) * size, 0)
				block.CFrame = BASE * CFrame.new(at)
				local stud = Kit.part(model, V(size * 0.55, 0.5, size * 0.55), BLACK)
				stud.Material = SMOOTH
				stud.CFrame = BASE * CFrame.new(at + V(0, size / 2 + 0.25, 0))
			end
		end
	end
	model.WorldPivot = BASE
	model.Parent = parent
	return model
end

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
function Climb.act(stage: Stage, tier: number, target: number): Kit.Act
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.6 else 1
	local rungs = ladder(tier)
	local last = #rungs
	local climbing = FIRST + (last - 1) * STEP
	local might = if tier == Hybrids.ULTRA_TIER then #HOLD else last -- how wild it gets
	local hold, dark = HOLD[might], DARK[might]
	local seconds = climbing + hold + dark
	-- One shape for each rarity, from all planets, never one of the parents.
	local shapes: { Types.CreatureDef } = {}
	for step, rarity in rungs do
		local choice: { Types.CreatureDef } = {}
		for _, def in Creatures.LIST do
			if def.tier == math.min(rarity, Hybrids.SECRET_TIER) then
				table.insert(choice, def)
			end
		end
		shapes[step] = choice[random:NextInteger(1, math.max(#choice, 1))] or Creatures.LIST[1]
	end

	local wall: Part
	local shape: Model?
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
	local cover: Frame?
	local step, stepAt = 0, 0
	local color = WHITE
	local asked = false
	local beats = 0

	local function kick(time: number, power: number)
		stepAt = time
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
		if shape then
			shape:Destroy()
		end
		local model, sculpts = Kit.creature(stage.folder, shapes[step], nil, 15 + step * 0.5)
		CreatureModel.chunky(sculpts)
		outline(model)
		model:PivotTo(BASE * CFrame.Angles(0, 0.75 * (if step % 2 == 0 then -1 else 1), 0))
		shape = model
		local power = step / 11
		kick(time, power)
		Score.play("hit", 0.35 + power * 0.5, 0.85 + step * 0.05)
		Score.play("bell", 0.5, 0.7 + step * 0.09)
		if step >= 6 then
			Score.play("slam", 0.25 + power * 0.4)
		end
	end

	local function ask(time: number)
		asked = true
		if shape then
			shape:Destroy()
		end
		local mark = buildMark(stage.folder)
		outline(mark)
		shape = mark
		kick(time, might / 11)
		Score.play("slam", 0.4 + might * 0.05)
		if might >= RAIN_FROM + 1 then
			Score.play("nova", 0.3 + might * 0.05)
			Kit.wave(stage, Vector3.zero, color, 110, 0.7)
		end
		if might >= CRACKS_FROM then
			cracks = crackScreen(stage.root)
			Score.play("glass")
		end
	end

	local function goDark()
		Score.hush(0.08)
		Score.play("drop", 0.5)
		if cracks then
			cracks:Destroy()
		end
		local black = Ui.new("Frame", {
			BackgroundColor3 = BLACK,
			BorderSizePixel = 0,
			Name = Title.NAME,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 6,
			Parent = stage.root,
		})
		cover = black
		if might >= 4 then
			-- One small ring of light that opens: something is coming.
			local circle = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(4, 4),
				ZIndex = 7,
				Parent = black,
			}, { Ui.round(), Ui.stroke(color:Lerp(WHITE, 0.6), 3) })
			local wide = stage.root.AbsoluteSize.Y
			TweenService:Create(
				circle,
				TweenInfo.new(dark, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
				{ Size = UDim2.fromOffset(wide * 2.4, wide * 2.4) }
			):Play()
		end
	end

	return {
		seconds = seconds,
		begin = function()
			stage.calm = true
			stage.sky = BLACK
			stage.glow = 0.7
			stage.tone.TintColor = WHITE
			Score.bed("space")
			Score.rise(if might >= 6 then "riseHuge" else "riseWild", climbing + hold, 0.9)
			wall = Kit.part(stage.folder, V(900, 700, 1), BLACK)
			wall.CFrame = BASE * CFrame.new(0, 0, 90)
			local heart = Kit.part(stage.folder, V(10, 10, 1), BLACK)
			heart.Transparency = 1
			heart.CFrame = BASE * CFrame.new(0, 0, 10)
			sparks = Kit.emitter(heart, {
				Enabled = false,
				Texture = Kit.SPARKLE,
				Lifetime = NumberRange.new(0.6, 1.5),
				Speed = NumberRange.new(16, 60),
				Drag = 2,
				SpreadAngle = Vector2.new(180, 180),
				Size = NumberSequence.new(2.6, 0),
			})
			smoke = Kit.emitter(heart, {
				Enabled = false,
				Texture = Kit.SMOKE,
				Lifetime = NumberRange.new(0.6, 1.1),
				Speed = NumberRange.new(4, 18),
				SpreadAngle = Vector2.new(180, 180),
				Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(9, 20),
				Transparency = NumberSequence.new(0.55, 1),
			})
			-- Falling bricks in the colours of both parents.
			for i = 1, math.round(RAIN * thrift) do
				local theme = stage.themes[i % 2 + 1]
				local size = random:NextNumber(0.8, 2)
				local brick = Kit.part(stage.folder, V(size * 1.4, size * 0.7, size), theme.glow)
				if i % 3 ~= 0 then
					brick.Material, brick.Color = SMOOTH, theme.accent
				end
				brick.CFrame = BASE * CFrame.new(0, -400, 0)
				rain[i] = brick
				rainAt[i] = V(
					random:NextNumber(-52, 52),
					random:NextNumber(0, 90),
					random:NextNumber(-22, 40)
				)
				rainFast[i] = random:NextNumber(18, 42)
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
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.4, 0.1),
				ZIndex = 5,
				Parent = stage.root,
			})
			scale = Ui.new("UIScale", { Parent = holder })
			label = Ui.label("1 zu 1", 230, {
				Font = Enum.Font.FredokaOne,
				Size = UDim2.fromScale(1, 1),
				TextColor3 = WHITE,
				TextXAlignment = Enum.TextXAlignment.Center,
				ZIndex = 5,
				Parent = holder,
			})
			Ui.new("UIStroke", { Color = INK, Thickness = 5, Parent = label })
			stage.lens, stage.look = 60, Vector3.zero
		end,
		update = function(_, time)
			while step < last and time >= (if step == 0 then 0 else FIRST + (step - 1) * STEP) do
				nextStep(time)
			end
			if not asked and time >= climbing then
				ask(time)
			end
			local since = time - stepAt
			if not cover and time >= climbing + hold then
				goDark()
			end
			if cover then
				-- A heart beats in the dark.
				local left = time - climbing - hold
				if might >= 4 and beats < 2 and left >= 0.12 + beats * 0.42 then
					beats += 1
					Score.play("beat", 2, 0.8)
				end
				return
			end

			local build = math.clamp(time / (climbing + hold), 0, 1)
			local power = build * might / 11
			-- The whole screen in the colour of the rarity, then black again.
			local lit = math.exp(-5.5 * since) * 0.85 + (if asked then 0.1 else 0)
			wall.Color = BLACK:Lerp(Kit.dim(color), lit)

			-- The number climbs through every rarity to its goal and swells at the end.
			local from, to =
				goal(rungs[step - 1]), if step == last then target else goal(rungs[step])
			local long = if step == 1 then FIRST else STEP
			local value = if asked
				then target
				else Title.between(from, to, math.clamp(since / long, 0, 1))
			label.Text = `1 zu {Ui.dots(value)}`
			label.TextColor3 = color:Lerp(WHITE, 0.35 + 0.65 * math.exp(-4 * since))
			local final = if asked then smooth(0, 0.25, time - climbing) else 0
			local wide = 0.3 + build * 0.3 + final * (0.12 + might * 0.022)
			-- Letters cannot be larger than 100 pixels, the scale makes them really big.
			local big = 1 + final * 0.8
			local high = 0.08 + build * 0.07 + final * (0.03 + might * 0.012)
			holder.Size = UDim2.fromScale(wide / big, high / big)
			scale.Scale = big * (1 + 0.45 * math.exp(-9 * since))
			local rattle = power * 14 + final * might
			holder.Position = UDim2.new(
				0.5,
				math.noise(time * 23, 1) * rattle,
				0.5,
				math.noise(time * 23, 7) * rattle
			)
			holder.Rotation = math.noise(time * 17, 3) * (power * 6 + final * 3)

			local places: { CFrame } = {}
			local shown = if step >= RAIN_FROM
				then #rain * math.clamp((step - RAIN_FROM + 1) / 6, 0.15, 1)
				else 0
			for i, at in rainAt do
				local y = if i <= shown then 45 - (at.Y + time * rainFast[i]) % 90 else -400
				places[i] = BASE
					* CFrame.new(at.X, y, at.Z)
					* CFrame.Angles(time * 2 + i, time * 1.4 + i, i)
			end
			Workspace:BulkMoveTo(rain, places, Enum.BulkMoveMode.FireCFrameChanged)

			if step >= RAYS_FROM then
				rays.hub.CFrame = BASE * CFrame.new(0, 0, 70) * CFrame.Angles(0, 0, time * 0.5)
				Kit.fade(rays, 0.93 - 0.35 * math.exp(-3 * since))
				for _, ray in rays.parts do
					ray.Color = Kit.dim(color)
				end
			end

			-- Every step throws the camera back; it creeps closer all the time.
			local side = if stage.mirror then -1 else 1
			local lean = if step % 2 == 0 then -1 else 1
			local far = 50 - build * 8 - 15 * math.exp(-7 * since)
			local turn = asked and 0.16 or 0.22
			stage.eye =
				V(math.sin(time * 1.3) * turn * far * side, 2 + math.sin(time * 0.9) * 4, -far)
			stage.look = Vector3.zero
			stage.lens = 60 + 14 * math.exp(-6 * since)
			stage.roll = lean * (0.03 + power * 0.14) * math.exp(-3 * since)
			stage.tremble = power * 1.5 + final * 0.4
		end,
		finish = function()
			for _, item in { holder :: GuiObject?, cover, cracks } do
				if item then
					item:Destroy()
				end
			end
			stage.calm = false
			stage.eye = nil
			stage.tremble, stage.roll, stage.zoom = 0, 0, 0
			stage.push, stage.orbit, stage.lift = 0, 0, 0
			if might >= 4 then
				Kit.flash(stage, color, 0.4)
			end
		end,
	}
end

return Climb
