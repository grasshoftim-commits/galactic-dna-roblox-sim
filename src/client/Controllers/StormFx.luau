--!strict
-- Thunderstorm on the electric planet: arcs between the Tesla coils, energy rings around the giant
-- one, a mark on the ground two seconds before lightning strikes, the bolt itself and a warning
-- for whoever stands below.
-- Only draws; the server decides where lightning strikes and who is hurt.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Bolt = require(script.Parent.Parent.Bolt)
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local ElectroMap = require(Shared.Util.ElectroMap)
local Net = require(Shared.Net)
local ShotSound = require(script.Parent.Parent.ShotSound)
local Ui = require(script.Parent.Parent.Ui)

local ARC = Color3.fromRGB(80, 190, 255)
local VIOLET = Color3.fromRGB(170, 100, 255)
local WARNING = Color3.fromRGB(255, 205, 40)
local DANGER = Color3.fromRGB(255, 70, 40)
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local ARC_RANGE = 280
local ARC_PAUSE = 0.16
local SHAKE_RANGE = 70
local BEAM_HEIGHT = 70
local GIANT_PAUSE = 0.2
local GIANT_REACH = 200 -- to the coils that the giant sends arcs to
local RINGS = 3 -- of energy, climbing up the mast of the giant
local RING_PIECES = 20
local RING_SECONDS = 7 -- from the foot to the head
local RING_BOTTOM, RING_TOP = 30, ElectroMap.GIANT_HEAD.y - 28

type Mark = {
	folder: Folder,
	position: Vector3,
	strikeAt: number,
	fill: Part,
	ring: CylinderHandleAdornment,
	beam: Part,
}

local StormFx = {}

local folder: Folder
local marks: { Mark } = {}
local flash: ColorCorrectionEffect
local warning: TextLabel
local overlay: Frame
local coils: { ElectroMap.Coil } = {}
local shake = 0
local shaking: Humanoid? = nil
local ringFolder: Folder
local rings: { BasePart } = {} -- RING_PIECES for every ring
local ringFrames: { CFrame } = {}

local function newPart(parent: Instance, size: Vector3, color: Color3, transparency: number): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	part.Size = size
	part.Color = color
	part.Transparency = transparency
	part.Parent = parent
	return part
end

local UPRIGHT = CFrame.Angles(0, 0, math.rad(90)) -- cylinders lie along X

local function addMark(position: Vector3, strikeAt: number)
	local holder = Instance.new("Folder")
	holder.Name = "LightningMark"
	local radius = Config.LIGHTNING_RADIUS
	local ground = CFrame.new(position + Vector3.new(0, 0.12, 0))
	local base = newPart(holder, Vector3.new(0.1, radius * 2, radius * 2), DANGER, 0.72)
	base.Shape = Enum.PartType.Cylinder
	base.CFrame = ground * UPRIGHT
	local fill = newPart(holder, Vector3.new(0.14, 0.1, 0.1), WARNING, 0.35)
	fill.Shape = Enum.PartType.Cylinder
	fill.CFrame = ground * UPRIGHT
	local beam = newPart(holder, Vector3.new(BEAM_HEIGHT, 0.5, 0.5), WARNING, 0.6)
	beam.Shape = Enum.PartType.Cylinder
	beam.CFrame = CFrame.new(position + Vector3.new(0, BEAM_HEIGHT / 2, 0)) * UPRIGHT

	local ring = Instance.new("CylinderHandleAdornment")
	ring.Adornee = base
	ring.CFrame = CFrame.Angles(0, math.rad(90), 0) -- its axis is Z
	ring.Radius = radius
	ring.InnerRadius = radius - 0.6
	ring.Height = 0.3
	ring.Color3 = WARNING
	ring.Transparency = 0
	ring.Parent = holder
	holder.Parent = folder
	table.insert(marks, {
		folder = holder,
		position = position,
		strikeAt = strikeAt,
		fill = fill,
		ring = ring,
		beam = beam,
	})
end

local function rootOf(): (Humanoid?, Vector3?)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	return humanoid, if root then root.Position else nil
end

local function strike(position: Vector3)
	local sky = Vector3.new(
		position.X + math.random(-40, 40),
		ElectroMap.ORIGIN.Y + ElectroMap.CLOUD_HEIGHT,
		position.Z + math.random(-40, 40)
	)
	local look = {
		width = 1.3,
		color = ARC,
		seconds = 0.55,
		pieces = 15,
		branches = 4,
		halo = true,
	}
	Bolt.draw(sky, position, look)
	for i = 1, 5 do
		-- The charge runs over the ground.
		local angle = i / 5 * math.pi * 2 + math.random()
		local out = Vector3.new(math.cos(angle), 0.06, math.sin(angle)) * Config.LIGHTNING_RADIUS
		Bolt.draw(position + Vector3.new(0, 0.6, 0), position + out, {
			width = 0.35,
			color = VIOLET,
			seconds = 0.5,
		})
	end

	local spot = newPart(folder, Vector3.new(0.2, 3, 3), Color3.new(1, 1, 1), 0)
	spot.Shape = Enum.PartType.Cylinder
	spot.CFrame = CFrame.new(position + Vector3.new(0, 0.2, 0)) * UPRIGHT
	local light = Instance.new("PointLight")
	light.Color = ARC
	light.Range = 60
	light.Brightness = 12
	light.Parent = spot
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARKLE
	sparks.Enabled = false
	sparks.Lifetime = NumberRange.new(0.4, 1.1)
	sparks.Speed = NumberRange.new(14, 42)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Acceleration = Vector3.new(0, -50, 0)
	sparks.LightEmission = 1
	sparks.Size = NumberSequence.new(1.1, 0)
	sparks.Color = ColorSequence.new(Color3.new(1, 1, 1), ARC)
	sparks.Parent = spot
	sparks:Emit(45)
	local wide = Config.LIGHTNING_RADIUS * 2.6
	local info = TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(spot, info, { Size = Vector3.new(0.2, wide, wide), Transparency = 1 })
		:Play()
	TweenService:Create(light, info, { Brightness = 0 }):Play()
	task.delay(1.3, function()
		spot:Destroy()
	end)

	local _, own = rootOf()
	local distance = if own then (own - position).Magnitude else 1000
	local near = math.clamp(1 - distance / 220, 0, 1)
	if near > 0 then
		flash.Brightness = math.max(flash.Brightness, 0.35 * near * near)
		TweenService:Create(flash, TweenInfo.new(0.4), { Brightness = 0 }):Play()
	end
	shake = math.max(shake, math.clamp(1 - distance / SHAKE_RANGE, 0, 1))
	ShotSound.boom(position + Vector3.new(0, 6, 0), "thunder", 1)
end

local function tipOf(coil: ElectroMap.Coil): Vector3
	return ElectroMap.ORIGIN + coil.at + Vector3.new(0, coil.height, 0)
end

-- Arc from a coil to another one nearby or down to the ground.
local function drawArc(eye: Vector3)
	local close: { ElectroMap.Coil } = {}
	for _, coil in coils do
		if (tipOf(coil) - eye).Magnitude < ARC_RANGE then
			table.insert(close, coil)
		end
	end
	if #close == 0 then
		return
	end
	local coil = close[math.random(#close)]
	local from = tipOf(coil)
	local big = coil == ElectroMap.TOWER
	if math.random() < (if big then 0.75 else 0.35) then
		local other = coils[math.random(#coils)]
		if other ~= coil and (other.at - coil.at).Magnitude < (if big then 130 else 95) then
			Bolt.draw(from, tipOf(other), {
				width = if big then 0.6 else 0.35,
				color = if big then VIOLET else ARC,
				seconds = 0.4,
				halo = true,
				jitter = 0.7,
			})
			return
		end
	end
	local angle = math.random() * math.pi * 2
	local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * coil.radius * (1 + math.random())
	local foot = ElectroMap.ORIGIN + coil.at + out
	local target = if big
		then from + out * 0.9 - Vector3.new(0, math.random(4, 26), 0)
		else foot + Vector3.new(0, math.random() * coil.height * 0.5, 0)
	Bolt.draw(from, target, {
		width = if big then 0.5 else 0.25,
		color = if math.random() < 0.3 then VIOLET else ARC,
		seconds = 0.3,
		branches = 1,
		jitter = 0.6,
	})
end

-- The giant is seen from everywhere: arcs from its ring and ball, to coils and out of the clouds.
local function drawGiant()
	local giant, head = ElectroMap.GIANT, ElectroMap.GIANT_HEAD
	local foot = ElectroMap.ORIGIN + giant.at
	local ball = tipOf(giant)
	local angle = math.random() * math.pi * 2
	local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
	local edge = foot + Vector3.new(0, head.y, 0) + out * (head.radius + head.thick / 2)
	local color = if math.random() < 0.4 then VIOLET else ARC
	local roll = math.random()
	if roll < 0.03 then
		local sky = foot
			+ Vector3.new(math.random(-70, 70), ElectroMap.CLOUD_HEIGHT + 20, math.random(-70, 70))
		Bolt.draw(sky, ball, {
			width = 2.4,
			color = color,
			seconds = 0.6,
			pieces = 10,
			branches = 3,
			halo = true,
		})
		ShotSound.boom(ball, "thunder", 0.6)
	elseif roll < 0.25 then
		local coil = coils[math.random(#coils)]
		if (coil.at - giant.at).Magnitude < GIANT_REACH then
			Bolt.draw(edge, tipOf(coil), {
				width = 1.3,
				color = VIOLET,
				seconds = 0.5,
				halo = true,
				jitter = 0.7,
			})
		end
	elseif roll < 0.5 then
		-- Down to the stepped base.
		local target = foot + out * giant.radius * 0.8 + Vector3.new(0, 9, 0)
		Bolt.draw(edge, target, { width = 1.1, color = color, seconds = 0.4, halo = true })
	elseif roll < 0.75 then
		local target = edge + out * math.random(20, 50) + Vector3.new(0, math.random(-45, 25), 0)
		Bolt.draw(edge, target, { width = 1, color = color, seconds = 0.35, branches = 2 })
	else
		Bolt.draw(ball, edge, { width = 0.9, color = color, seconds = 0.35, halo = true })
	end
end

local function buildRings()
	ringFolder = Instance.new("Folder")
	ringFolder.Name = "EnergyRings"
	for ring = 1, RINGS do
		for _ = 1, RING_PIECES do
			local piece = newPart(ringFolder, Vector3.one, if ring == 2 then VIOLET else ARC, 0)
			table.insert(rings, piece)
			table.insert(ringFrames, CFrame.identity)
		end
	end
end

-- The rings climb up around the mast, turn and fade at both ends.
local function updateRings(time: number)
	local foot = ElectroMap.ORIGIN + ElectroMap.GIANT.at
	for ring = 1, RINGS do
		local share = (time / RING_SECONDS + ring / RINGS) % 1
		local radius = 30 - 8 * math.sin(share * math.pi)
		local y = RING_BOTTOM + (RING_TOP - RING_BOTTOM) * share
		local spin = time * (if ring % 2 == 0 then -0.8 else 0.8)
		local centre = CFrame.new(foot + Vector3.new(0, y, 0))
			* CFrame.Angles(0.12 * math.sin(time + ring), 0, 0.12 * math.cos(time + ring))
		local size = Vector3.new(2 * math.pi * radius / RING_PIECES * 0.8, 1.6, 1.2)
		local transparency = 1 - math.min(1, math.sin(share * math.pi) * 3) * 0.9
		for i = 1, RING_PIECES do
			local index = (ring - 1) * RING_PIECES + i
			ringFrames[index] = centre
				* CFrame.Angles(0, spin + i / RING_PIECES * math.pi * 2, 0)
				* CFrame.new(0, 0, -radius)
			rings[index].Size = size
			rings[index].Transparency = transparency
		end
	end
	Workspace:BulkMoveTo(rings, ringFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Lightning far behind the rim.
local function drawDistant()
	local angle = math.random() * math.pi * 2
	local distance = ElectroMap.RADIUS + 60 + math.random() * 120
	local foot = ElectroMap.ORIGIN + Vector3.new(math.cos(angle), 0, math.sin(angle)) * distance
	local sky = foot
		+ Vector3.new(math.random(-60, 60), ElectroMap.CLOUD_HEIGHT, math.random(-60, 60))
	Bolt.draw(sky, foot, {
		width = 1.8,
		color = if math.random() < 0.5 then VIOLET else ARC,
		seconds = 0.5,
		branches = 3,
		pieces = 11,
	})
	ShotSound.boom(foot, "thunder", 0.5)
end

local function updateMarks(time: number)
	local _, own = rootOf()
	local inside = false
	for index = #marks, 1, -1 do
		local mark = marks[index]
		local left = mark.strikeAt - time
		if left <= 0 then
			table.remove(marks, index)
			mark.folder:Destroy()
			if left > -1 then
				strike(mark.position)
			end
			continue
		end
		local share = 1 - math.clamp(left / Config.LIGHTNING_WARNING_SECONDS, 0, 1)
		local width = math.max(Config.LIGHTNING_RADIUS * 2 * share, 0.1)
		mark.fill.Size = Vector3.new(0.14, width, width)
		-- Blinks faster and faster.
		local blink = math.sin(share * share * 38) > 0
		mark.ring.Color3 = if blink then DANGER else WARNING
		mark.beam.Transparency = if blink then 0.35 else 0.7
		mark.beam.Size = Vector3.new(BEAM_HEIGHT, 0.4 + share, 0.4 + share)
		if own then
			local gap = own - mark.position
			if Vector3.new(gap.X, 0, gap.Z).Magnitude <= Config.LIGHTNING_RADIUS + 0.5 then
				inside = true
			end
		end
	end
	warning.Visible = inside
	overlay.BackgroundTransparency = if inside then 0.84 + 0.06 * math.sin(time * 18) else 1
end

local function clearMarks()
	for _, mark in marks do
		mark.folder:Destroy()
	end
	table.clear(marks)
	warning.Visible = false
	overlay.BackgroundTransparency = 1
end

local function updateShake(dt: number)
	local humanoid = rootOf()
	if shaking and shaking ~= humanoid then
		shaking = nil
	end
	if shake > 0.01 and humanoid then
		shaking = humanoid
		shake *= math.exp(-5 * dt)
		humanoid.CameraOffset = Vector3.new(math.random() - 0.5, math.random() - 0.5, 0)
			* shake
			* 1.6
	elseif shaking then
		shaking.CameraOffset = Vector3.zero
		shaking = nil
		shake = 0
	end
end

function StormFx.init()
	folder = Instance.new("Folder")
	folder.Name = "StormFx"
	folder.Parent = Workspace
	coils = table.clone(ElectroMap.COILS)
	table.insert(coils, ElectroMap.TOWER)
	table.insert(coils, ElectroMap.TOWER) -- crackles twice as often
	buildRings()

	flash = Instance.new("ColorCorrectionEffect")
	flash.Name = "LightningFlash"
	flash.TintColor = Color3.fromRGB(244, 248, 255)
	flash.Parent = Lighting

	local gui = Ui.screen("LightningWarning", 5)
	gui.IgnoreGuiInset = true
	overlay = Ui.new("Frame", {
		BackgroundColor3 = WARNING,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	warning = Ui.label("BLITZ! Weg hier!", 34, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(0.8, 0, 0, 48),
		TextColor3 = WARNING,
		TextStrokeTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
end

function StormFx.start()
	Net.event("Lightning").OnClientEvent:Connect(addMark)
	local nextArc, nextGiant, nextDistant = 0, 0, 0
	local active = false
	RunService.PreRender:Connect(function(dt)
		updateShake(dt)
		local snapshot = ClientState.get()
		local here = snapshot ~= nil
			and snapshot.location == "Planet"
			and snapshot.planet == "electro"
		if not here then
			if active then
				active = false
				ringFolder.Parent = nil
				clearMarks()
			end
			return
		end
		if not active then
			active = true
			ringFolder.Parent = folder
		end
		updateMarks(Workspace:GetServerTimeNow())
		local time = os.clock()
		local camera = Workspace.CurrentCamera
		if camera and time >= nextArc then
			nextArc = time + ARC_PAUSE * (0.5 + math.random())
			drawArc(camera.CFrame.Position)
		end
		updateRings(time)
		if time >= nextGiant then
			nextGiant = time + GIANT_PAUSE * (0.5 + math.random())
			drawGiant()
		end
		if time >= nextDistant then
			nextDistant = time + 2 + math.random() * 4
			drawDistant()
		end
	end)
end

return StormFx
