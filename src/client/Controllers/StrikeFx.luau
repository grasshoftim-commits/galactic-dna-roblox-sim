--!strict
-- Coconuts, arrows, the lightning of Zeus and meteorites: the mark on the ground, whoever throws
-- them, their way through the air and the impact. Only draws; the server decides who gets hurt.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bolt = require(script.Parent.Parent.Bolt)
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Hazards = require(Shared.Hazards)
local Net = require(Shared.Net)
local ShotSound = require(script.Parent.Parent.ShotSound)
local Ui = require(script.Parent.Parent.Ui)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local WHITE = Color3.new(1, 1, 1)
local DANGER = Color3.fromRGB(255, 45, 35)
local NEON, WOOD = Enum.Material.Neon, Enum.Material.Wood
local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cylinders lie along X
local THROWER_RANGE = 40 -- between the start of the throw and the pivot of the thrower
local SHAKE_RANGE = 75
local VOLLEY = 6 -- arrows per strike

type Flyer = {
	parts: { BasePart },
	place: (share: number) -> (), -- 0 at the start, 1 at the impact
}
type Mark = {
	style: string,
	spec: Hazards.Strike,
	spot: Vector3,
	from: Vector3,
	strikeAt: number,
	folder: Folder,
	fill: Part,
	ring: CylinderHandleAdornment,
	arm: PVInstance?,
	rest: CFrame?, -- of the arm
	flyer: Flyer?,
}
type Style = {
	flight: number, -- seconds in the air
	swing: number, -- of the arm, in radians
	launch: ((mark: Mark) -> Flyer)?,
	land: (mark: Mark) -> (),
}

local StrikeFx = {}

local folder: Folder
local marks: { Mark } = {}
local rests: { [PVInstance]: CFrame } = {}
local warning: TextLabel
local overlay: Frame
local shake = 0
local shaking: Humanoid? = nil

local function newPart(
	parent: Instance,
	size: Vector3,
	color: Color3,
	stuff: Enum.Material,
	shape: Enum.PartType?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Shape = shape or Enum.PartType.Block
	part.Material = stuff
	part.Size = size
	part.Color = color
	part.Parent = parent
	return part
end

local function particles(
	parent: BasePart,
	texture: string,
	colors: ColorSequence,
	size: NumberSequence,
	speed: NumberRange,
	seconds: NumberRange
): ParticleEmitter
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = texture
	emitter.Enabled = false
	emitter.Color = colors
	emitter.Size = size
	emitter.Speed = speed
	emitter.Lifetime = seconds
	emitter.SpreadAngle = Vector2.new(75, 75)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Rotation = NumberRange.new(0, 360)
	emitter.Transparency = NumberSequence.new(0.1, 1)
	emitter.Parent = parent
	return emitter
end

-- Invisible block for particles that lives as long as they do.
local function burst(position: Vector3): Part
	local part = newPart(folder, Vector3.one, WHITE, NEON)
	part.Transparency = 1
	part.CFrame = CFrame.new(position)
	task.delay(3, function()
		part:Destroy()
	end)
	return part
end

-- Pieces that fly apart and fall down.
local function shatter(position: Vector3, count: number, size: number, colors: { Color3 })
	for i = 1, count do
		local angle = i / count * math.pi * 2 + math.random()
		local wide = size * (0.5 + math.random())
		local tint = colors[i % #colors + 1]
		local piece = newPart(folder, Vector3.new(wide, wide * 0.5, wide * 0.8), tint, WOOD)
		piece.CFrame = CFrame.new(position)
		piece.Anchored = false
		piece.AssemblyLinearVelocity =
			Vector3.new(math.cos(angle) * 16, 18 + math.random() * 16, math.sin(angle) * 16)
		piece.AssemblyAngularVelocity = Vector3.new(math.random(), math.random(), 0) * 18
		task.delay(0.75, function()
			piece:Destroy()
		end)
	end
end

-- A ring of light runs over the ground.
local function wave(spot: Vector3, radius: number, color: Color3, seconds: number)
	local disc = newPart(folder, Vector3.new(0.2, 2, 2), color, NEON, Enum.PartType.Cylinder)
	disc.CFrame = CFrame.new(spot + Vector3.new(0, 0.2, 0)) * UPRIGHT
	disc.Transparency = 0.2
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local goal = { Size = Vector3.new(0.2, radius * 2, radius * 2), Transparency = 1 }
	TweenService:Create(disc, info, goal):Play()
	task.delay(seconds, function()
		disc:Destroy()
	end)
end

local function rootOf(): (Humanoid?, Vector3?)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	return humanoid, if root then root.Position else nil
end

local function rumble(spot: Vector3, strength: number)
	local _, own = rootOf()
	local distance = if own then (own - spot).Magnitude else 1000
	shake = math.max(shake, strength * math.clamp(1 - distance / SHAKE_RANGE, 0, 1))
end

-- Thrown in an arc that is `high` studs above the straight line in the middle.
local function arc(from: Vector3, to: Vector3, high: number, share: number): Vector3
	return from:Lerp(to, share) + Vector3.new(0, high * 4 * share * (1 - share), 0)
end

---------------------------------------------------------------------------
-- The four kinds

local BROWN, HUSK = Color3.fromRGB(104, 66, 36), Color3.fromRGB(140, 96, 52)

local function launchCoconut(mark: Mark): Flyer
	local nut = newPart(mark.folder, Vector3.one * 2.6, BROWN, WOOD, Enum.PartType.Ball)
	local tuft = newPart(mark.folder, Vector3.new(0.9, 0.7, 0.9), HUSK, WOOD)
	return {
		parts = { nut, tuft },
		place = function(share)
			local at = CFrame.new(arc(mark.from, mark.spot + Vector3.new(0, 1, 0), 6, share))
				* CFrame.Angles(share * 14, share * 5, 0)
			nut.CFrame = at
			tuft.CFrame = at * CFrame.new(0, 1.3, 0)
		end,
	}
end

local function landCoconut(mark: Mark)
	local spot = mark.spot + Vector3.new(0, 1, 0)
	shatter(spot, 9, 1.3, { BROWN, WHITE, HUSK })
	local splash = particles(
		burst(mark.spot + Vector3.new(0, 0.5, 0)),
		SPARKLE,
		ColorSequence.new(WHITE),
		NumberSequence.new(0.9, 0.1),
		NumberRange.new(12, 26),
		NumberRange.new(0.3, 0.7)
	)
	splash.Acceleration = Vector3.new(0, -60, 0)
	splash:Emit(26)
	wave(mark.spot, mark.spec.radius, WHITE, 0.45)
	rumble(mark.spot, 0.25)
	ShotSound.boom(spot, "coconut", 1)
end

local SHAFT, FEATHER, STEEL =
	Color3.fromRGB(126, 86, 48), Color3.fromRGB(235, 60, 50), Color3.fromRGB(190, 200, 215)

local function launchArrows(mark: Mark): Flyer
	local parts: { BasePart } = {}
	local goals: { Vector3 }, delays: { number } = {}, {}
	for i = 1, VOLLEY do
		local angle = i * 2.4
		local out = if i == 1 then 0 else mark.spec.radius * 0.82 * math.sqrt(i / VOLLEY)
		table.insert(
			goals,
			mark.spot + Vector3.new(math.cos(angle) * out, 0, math.sin(angle) * out)
		)
		table.insert(delays, if i == 1 then 0 else math.random() * 0.12)
		table.insert(parts, newPart(mark.folder, Vector3.new(0.22, 0.22, 4.6), SHAFT, WOOD))
		table.insert(parts, newPart(mark.folder, Vector3.new(0.9, 0.16, 1.1), FEATHER, NEON))
		table.insert(parts, newPart(mark.folder, Vector3.new(0.45, 0.45, 0.8), STEEL, NEON))
	end
	local high = (mark.spot - mark.from).Magnitude * 0.16
	return {
		parts = parts,
		place = function(share)
			for i = 1, VOLLEY do
				local own = math.clamp((share - delays[i]) / (1 - delays[i]), 0, 1)
				local at = arc(mark.from, goals[i], high, own)
				local ahead = arc(mark.from, goals[i], high, own + 0.02)
				local frame = CFrame.lookAt(at, ahead)
				parts[i * 3 - 2].CFrame = frame * CFrame.new(0, 0, 2)
				parts[i * 3 - 1].CFrame = frame * CFrame.new(0, 0, 4)
				parts[i * 3].CFrame = frame
			end
		end,
	}
end

local function landArrows(mark: Mark)
	local flyer = mark.flyer
	if flyer then
		-- They stay in the ground for a moment.
		flyer.place(1)
		for _, part in flyer.parts do
			part.Parent = folder
			local info =
				TweenInfo.new(0.5, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, 0, false, 1.4)
			TweenService:Create(part, info, { Transparency = 1 }):Play()
			task.delay(2, function()
				part:Destroy()
			end)
		end
	end
	local dust = particles(
		burst(mark.spot),
		SMOKE,
		ColorSequence.new(Color3.fromRGB(196, 176, 140)),
		NumberSequence.new(1.5, 4),
		NumberRange.new(4, 9),
		NumberRange.new(0.4, 0.9)
	)
	dust:Emit(12)
	ShotSound.boom(mark.spot + Vector3.new(0, 1, 0), "arrow", 1)
end

local GOLD, PALE = Color3.fromRGB(255, 205, 60), Color3.fromRGB(255, 246, 200)

local function landZeus(mark: Mark)
	Bolt.draw(mark.from, mark.spot, {
		width = 2.6,
		color = GOLD,
		seconds = 0.6,
		pieces = 18,
		branches = 4,
		halo = true,
		jitter = 0.35,
	})
	for i = 1, 6 do
		local angle = i / 6 * math.pi * 2 + math.random()
		local out = Vector3.new(math.cos(angle), 0.05, math.sin(angle)) * mark.spec.radius
		Bolt.draw(mark.spot + Vector3.new(0, 0.6, 0), mark.spot + out, {
			width = 0.4,
			color = GOLD,
			seconds = 0.5,
		})
	end
	local sparks = particles(
		burst(mark.spot + Vector3.new(0, 1, 0)),
		SPARKLE,
		ColorSequence.new(PALE, GOLD),
		NumberSequence.new(1.3, 0),
		NumberRange.new(16, 44),
		NumberRange.new(0.4, 1.1)
	)
	sparks.LightEmission = 1
	sparks.Acceleration = Vector3.new(0, -50, 0)
	sparks:Emit(45)
	wave(mark.spot, mark.spec.radius * 1.5, PALE, 0.7)
	rumble(mark.spot, 1)
	ShotSound.boom(mark.spot + Vector3.new(0, 6, 0), "thunder", 1)
end

local ROCK, HOT = Color3.fromRGB(70, 46, 42), Color3.fromRGB(255, 120, 30)
local BLAZE = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 240, 170)),
	ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 140, 30)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 20, 10)),
})

local function launchMeteor(mark: Mark): Flyer
	local rock = newPart(mark.folder, Vector3.new(4.2, 3.6, 4), ROCK, Enum.Material.Slate)
	local second = newPart(mark.folder, Vector3.new(3.4, 4.2, 3), ROCK, Enum.Material.CrackedLava)
	local glow = newPart(mark.folder, Vector3.one * 3.9, HOT, NEON)
	local tail = particles(
		glow,
		FIRE,
		BLAZE,
		NumberSequence.new(6, 1),
		NumberRange.new(2, 6),
		NumberRange.new(0.35, 0.7)
	)
	tail.Rate = 90
	tail.LightEmission = 0.8
	tail.Enabled = true
	local smoke = particles(
		glow,
		SMOKE,
		ColorSequence.new(Color3.fromRGB(70, 55, 55)),
		NumberSequence.new(3, 8),
		NumberRange.new(1, 3),
		NumberRange.new(0.8, 1.4)
	)
	smoke.Rate = 24
	smoke.Transparency = NumberSequence.new(0.5, 1)
	smoke.Enabled = true
	local light = Instance.new("PointLight")
	light.Color = HOT
	light.Range = 40
	light.Brightness = 4
	light.Parent = glow
	return {
		parts = { rock, second, glow },
		place = function(share)
			-- Falls faster and faster.
			local at = mark.from:Lerp(mark.spot + Vector3.new(0, 1, 0), share ^ 1.25)
			local frame = CFrame.new(at) * CFrame.Angles(share * 9, share * 6, 0)
			rock.CFrame = frame
			second.CFrame = frame * CFrame.Angles(0.7, 0.8, 0)
			glow.CFrame = frame * CFrame.Angles(0.8, 0, 0.8)
		end,
	}
end

local function landMeteor(mark: Mark)
	local spot = mark.spot
	local centre = burst(spot + Vector3.new(0, 1, 0))
	local flames = particles(
		centre,
		FIRE,
		BLAZE,
		NumberSequence.new(5, 11),
		NumberRange.new(10, 30),
		NumberRange.new(0.3, 0.8)
	)
	flames.LightEmission = 0.8
	flames:Emit(34)
	local smoke = particles(
		centre,
		SMOKE,
		ColorSequence.new(Color3.fromRGB(80, 62, 58)),
		NumberSequence.new(5, 13),
		NumberRange.new(5, 14),
		NumberRange.new(1, 2)
	)
	smoke.Transparency = NumberSequence.new(0.35, 1)
	smoke:Emit(12)
	shatter(spot + Vector3.new(0, 1, 0), 10, 1.8, { ROCK, HOT, ROCK })
	wave(spot, mark.spec.radius * 1.4, HOT, 0.6)
	-- The ground glows for a moment.
	local scar = newPart(folder, Vector3.new(0.16, 7, 7), HOT, NEON, Enum.PartType.Cylinder)
	scar.CFrame = CFrame.new(spot + Vector3.new(0, 0.1, 0)) * UPRIGHT
	TweenService:Create(scar, TweenInfo.new(2.2), { Transparency = 1, Color = ROCK }):Play()
	task.delay(2.3, function()
		scar:Destroy()
	end)
	rumble(spot, 1)
	ShotSound.boom(spot + Vector3.new(0, 3, 0), "meteor", 1)
end

-- By planet id.
local STYLES: { [string]: Style } = {
	jungle = { flight = 0.75, swing = 2.2, launch = launchCoconut, land = landCoconut },
	medieval = { flight = 1, swing = 0.35, launch = launchArrows, land = landArrows },
	olympus = { flight = 0.12, swing = 1.1, launch = nil, land = landZeus },
	dino = { flight = 1.25, swing = 0, launch = launchMeteor, land = landMeteor },
}

---------------------------------------------------------------------------

-- The arm of whoever stands where the throw starts.
local function armAt(from: Vector3): PVInstance?
	local best: PVInstance?, nearest = nil, THROWER_RANGE
	for _, thrower in CollectionService:GetTagged(Contract.TAG_THROWER) do
		local arm = thrower:FindFirstChild("Arm")
		if arm and arm:IsA("PVInstance") then
			local gap = ((rests[arm] or arm:GetPivot()).Position - from).Magnitude
			if gap < nearest then
				best, nearest = arm, gap
			end
		end
	end
	return best
end

local function addMark(planetId: string, spot: Vector3, from: Vector3, strikeAt: number)
	local spec, style = Hazards.STRIKES[planetId], STYLES[planetId]
	if not spec or not style then
		return
	end
	local holder = Instance.new("Folder")
	holder.Name = "StrikeMark"
	local ground = CFrame.new(spot + Vector3.new(0, 0.14, 0)) * UPRIGHT
	local width = spec.radius * 2
	local cylinder = Enum.PartType.Cylinder
	local base = newPart(holder, Vector3.new(0.1, width, width), DANGER, NEON, cylinder)
	base.Transparency = 0.7
	base.CFrame = ground
	local fill = newPart(holder, Vector3.new(0.14, 0.1, 0.1), spec.color, NEON, cylinder)
	fill.Transparency = 0.35
	fill.CFrame = ground
	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = base
	ring.CFrame = CFrame.Angles(0, math.rad(90), 0) -- its axis is Z
	ring.Radius = spec.radius
	ring.InnerRadius = spec.radius - 0.5
	ring.Height = 0.3
	ring.Color3 = spec.color
	ring.Transparency = 0
	ring.Parent = holder
	holder.Parent = folder

	local arm = if style.swing > 0 then armAt(from) else nil
	if arm and not rests[arm] then
		rests[arm] = arm:GetPivot()
		arm.Destroying:Once(function()
			rests[arm] = nil
		end)
	end
	table.insert(marks, {
		style = planetId,
		spec = spec,
		spot = spot,
		from = from,
		strikeAt = strikeAt,
		folder = holder,
		fill = fill,
		ring = ring,
		arm = arm,
		rest = if arm then rests[arm] else nil,
		flyer = nil,
	})
end

-- Winds up before the throw, swings forward with it and comes back slowly.
local function swingArm(mark: Mark, style: Style, untilThrow: number)
	local arm, rest = mark.arm, mark.rest
	if not arm or not rest then
		return
	end
	local turn: number
	if untilThrow > 0 then
		turn = -style.swing * 0.5 * (1 - math.clamp(untilThrow / 0.6, 0, 1))
	else
		local after = -untilThrow
		turn = if after < 0.15
			then style.swing * (after / 0.15 * 1.5 - 0.5)
			else style.swing * math.max(0, 1 - (after - 0.15) / 0.5)
	end
	arm:PivotTo(rest * CFrame.Angles(-turn, 0, 0))
end

local function drop(mark: Mark)
	if mark.arm and mark.rest then
		mark.arm:PivotTo(mark.rest)
	end
	mark.folder:Destroy()
end

local function updateMarks(time: number)
	local _, own = rootOf()
	local alarm: Hazards.Strike? = nil
	for index = #marks, 1, -1 do
		local mark = marks[index]
		local style = STYLES[mark.style]
		local left = mark.strikeAt - time
		if left <= 0 then
			table.remove(marks, index)
			if left > -1 then
				style.land(mark)
			end
			drop(mark)
			continue
		end
		local share = 1 - math.clamp(left / mark.spec.warning, 0, 1)
		local width = math.max(mark.spec.radius * 2 * share, 0.1)
		mark.fill.Size = Vector3.new(0.14, width, width)
		-- Blinks faster and faster.
		mark.ring.Color3 = if math.sin(share * share * 34) > 0 then DANGER else mark.spec.color

		swingArm(mark, style, left - style.flight)
		if left <= style.flight and style.launch then
			local flyer = mark.flyer or style.launch(mark)
			mark.flyer = flyer
			flyer.place(1 - left / style.flight)
		end
		if own then
			local gap = own - mark.spot
			if Vector3.new(gap.X, 0, gap.Z).Magnitude <= mark.spec.radius + 0.5 then
				alarm = mark.spec
			end
		end
	end
	warning.Visible = alarm ~= nil
	if alarm then
		warning.Text = alarm.alarm
		warning.TextColor3 = alarm.color
		overlay.BackgroundColor3 = alarm.color
	end
	overlay.BackgroundTransparency = if alarm then 0.85 + 0.06 * math.sin(time * 18 % 6.283) else 1
end

local function updateShake(dt: number)
	local humanoid = rootOf()
	if shake > 0.01 and humanoid then
		shaking = humanoid
		shake *= math.exp(-5 * dt)
		local offset = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0)
		humanoid.CameraOffset = offset * shake * 1.5
	elseif shaking then
		shaking.CameraOffset = Vector3.zero
		shaking = nil
		shake = 0
	end
end

function StrikeFx.init()
	folder = Instance.new("Folder")
	folder.Name = "StrikeFx"
	folder.Parent = Workspace

	local gui = Ui.screen("StrikeWarning", 5)
	gui.IgnoreGuiInset = true
	overlay = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	warning = Ui.label("", 34, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(0.8, 0, 0, 48),
		TextStrokeTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
end

function StrikeFx.start()
	Net.event("Strike").OnClientEvent:Connect(addMark)
	RunService.PreRender:Connect(function(dt)
		updateShake(dt)
		if #marks == 0 and not warning.Visible then
			return
		end
		local snapshot = ClientState.get()
		if snapshot and snapshot.location == "Planet" then
			updateMarks(Workspace:GetServerTimeNow())
		else
			for _, mark in marks do
				drop(mark)
			end
			table.clear(marks)
			warning.Visible = false
			overlay.BackgroundTransparency = 1
		end
	end)
end

return StrikeFx
