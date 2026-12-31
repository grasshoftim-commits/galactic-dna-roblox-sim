--!strict
-- Rolling pumpkins and sand tornados. Everybody sees them at the place that RoverPaths gives for the
-- server time; the server uses the same places to see who gets hit. Also throws the own character
-- when the server says so.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Hazards = require(Shared.Hazards)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local RoverPaths = require(Shared.Util.RoverPaths)
local ShotSound = require(script.Parent.Parent.ShotSound)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local RANGE = 420 -- farther ones stand still
local PIECES = 46 -- of a tornado
local HEIGHT = 30
local DAZED_SECONDS = 0.8
local UP = Vector3.new(0, 1, 0)
local WHITE = Color3.new(1, 1, 1)
local SAND, DUST = Color3.fromRGB(244, 200, 124), Color3.fromRGB(200, 142, 78)
local STEM = Color3.fromRGB(92, 128, 54)
local SMOOTH = Enum.Material.SmoothPlastic

type Rover = {
	kind: string,
	radius: number,
	parts: { BasePart },
	rests: { CFrame }, -- relative to the middle of a pumpkin
	dust: { ParticleEmitter },
	turn: CFrame, -- how far a pumpkin has rolled
	last: Vector3?,
	shown: boolean,
}
type Scene = { id: string, origin: Vector3, folder: Folder, rovers: { Rover } }

local RoverFx = {}

local scenes: { [string]: Scene } = {}

local function newPart(parent: Instance, size: Vector3, color: Color3, stuff: Enum.Material): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = stuff
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

local function addDust(part: BasePart, rate: number, size: number, color: Color3): ParticleEmitter
	local dust = Instance.new("ParticleEmitter")
	dust.Texture = SMOKE
	dust.Rate = rate
	dust.Lifetime = NumberRange.new(0.9, 1.8)
	dust.Speed = NumberRange.new(4, 11)
	dust.SpreadAngle = Vector2.new(70, 70)
	dust.EmissionDirection = Enum.NormalId.Top
	dust.Rotation = NumberRange.new(0, 360)
	dust.RotSpeed = NumberRange.new(60, 160)
	dust.Size = NumberSequence.new(size, size * 2.4)
	dust.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.55),
		NumberSequenceKeypoint.new(1, 1),
	})
	dust.Color = ColorSequence.new(color)
	dust.LightInfluence = 0.7
	dust.Enabled = false
	dust.Parent = part
	return dust
end

local function buildTornado(parent: Instance, radius: number): Rover
	local parts: { BasePart } = {}
	local foot = newPart(parent, Vector3.new(radius, 0.4, radius), DUST, Enum.Material.Sand)
	foot.Transparency = 1
	table.insert(parts, foot)
	for i = 1, PIECES do
		local size = 1 + i / PIECES * 3.4
		local tint = if i % 3 == 0 then DUST elseif i % 3 == 1 then SAND else SAND:Lerp(WHITE, 0.3)
		local piece = newPart(
			parent,
			Vector3.new(size * 2.3, size * 0.3, size * 0.8),
			tint,
			Enum.Material.Sand
		)
		piece.Transparency = 0.12 + i % 3 * 0.12
		table.insert(parts, piece)
	end
	-- Dust all the way up fills the gaps between the pieces.
	local haze = addDust(foot, 22, 4, SAND)
	haze.Speed = NumberRange.new(13, 18)
	haze.Lifetime = NumberRange.new(1.5, 2)
	haze.SpreadAngle = Vector2.new(9, 9)
	return {
		kind = "tornado",
		radius = radius,
		parts = parts,
		rests = {},
		dust = { addDust(foot, 26, 3.4, DUST), haze },
		turn = CFrame.identity,
		last = nil,
		shown = false,
	}
end

-- By kind: two colours of the ribs, and the glow of the face.
local PUMPKINS: { [string]: { Color3 } } = {
	pumpkin = {
		Color3.fromRGB(255, 126, 26),
		Color3.fromRGB(222, 92, 16),
		Color3.fromRGB(230, 130, 30),
	},
	cursed = {
		Color3.fromRGB(62, 104, 98),
		Color3.fromRGB(42, 74, 78),
		Color3.fromRGB(90, 200, 40),
	},
}

-- Ribs of three sizes make it round enough to roll; a face glows on both sides.
local function buildPumpkin(parent: Instance, kind: string, radius: number): Rover
	local parts: { BasePart }, rests: { CFrame } = {}, {}
	local colors = PUMPKINS[kind] or PUMPKINS.pumpkin
	local neon = Enum.Material.Neon
	local function add(size: Vector3, at: Vector3, turn: number, tint: Color3, glows: boolean?)
		local rest = CFrame.Angles(0, turn, 0) * CFrame.new(at * radius)
		table.insert(parts, newPart(parent, size * radius, tint, if glows then neon else SMOOTH))
		table.insert(rests, rest)
	end
	for i = 0, 3 do
		local turn = i * math.pi / 4
		add(Vector3.new(0.8, 1.1, 1.96), Vector3.zero, turn, colors[i % 2 + 1])
		local inner = Vector3.new(0.66, 1.7 + i * 0.02, 1.4)
		add(inner, Vector3.zero, turn + math.pi / 8, colors[(i + 1) % 2 + 1])
	end
	add(Vector3.new(0.26, 0.4, 0.26), Vector3.new(0.04, 0.96, 0), 0, STEM)
	for side = 0, 1 do
		local turn = side * math.pi
		for _, x in { -0.22, 0.22 } do
			add(Vector3.new(0.26, 0.24, 0.1), Vector3.new(x, 0.24, -0.97), turn, colors[3], true)
		end
		add(Vector3.new(0.66, 0.18, 0.1), Vector3.new(0, -0.2, -0.97), turn, colors[3], true)
	end
	parts[1].CastShadow = true
	return {
		kind = kind,
		radius = radius,
		parts = parts,
		rests = rests,
		dust = { addDust(parts[1], 9, 2, WHITE) },
		turn = CFrame.identity,
		last = nil,
		shown = false,
	}
end

local function sceneOf(id: string): Scene?
	local known = scenes[id]
	if known then
		return known
	end
	local spec, planet = Hazards.ROVERS[id], Planets.find(id)
	if not spec or not planet then
		return nil
	end
	local folder = Instance.new("Folder")
	folder.Name = "RoverFx"
	local rovers: { Rover } = {}
	for index = 1, spec.count do
		local kind = spec.kinds[(index - 1) % #spec.kinds + 1]
		table.insert(
			rovers,
			if kind == "tornado"
				then buildTornado(folder, spec.radius)
				else buildPumpkin(folder, kind, spec.radius)
		)
	end
	local scene: Scene = { id = id, origin = planet.origin, folder = folder, rovers = rovers }
	scenes[id] = scene
	return scene
end

local function placeTornado(rover: Rover, foot: Vector3, time: number, add: (CFrame) -> ())
	add(CFrame.new(foot))
	for i = 1, PIECES do
		-- Climbs up and starts again at the ground; wider and slower at the top.
		local share = (i / PIECES + time * 0.35) % 1
		local spin = i * 2.4 + time * (11 - share * 5)
		local bend =
			Vector3.new(math.sin(time * 1.9 + share * 4), 0, math.cos(time * 1.4 + share * 3))
		local middle = foot + bend * share * 3.4 + Vector3.new(0, 0.4 + share * HEIGHT, 0)
		local out = 1 + share ^ 1.4 * (rover.radius * 1.25)
		add(
			CFrame.new(middle)
				* CFrame.Angles(0, spin, 0)
				* CFrame.new(0, 0, -out)
				* CFrame.Angles(0.2, 0, 0.12)
		)
	end
end

local function placePumpkin(rover: Rover, foot: Vector3, add: (CFrame) -> ())
	local centre = foot + Vector3.new(0, rover.radius, 0)
	local last = rover.last
	if last then
		local step = (centre - last) * Vector3.new(1, 0, 1)
		if step.Magnitude > 0.001 and step.Magnitude < rover.radius * 4 then
			local axis = UP:Cross(step.Unit)
			local rolled = CFrame.fromAxisAngle(axis, step.Magnitude / rover.radius)
			rover.turn = (rolled * rover.turn):Orthonormalize()
		end
	end
	rover.last = centre
	local at = CFrame.new(centre) * rover.turn
	for _, rest in rover.rests do
		add(at * rest)
	end
end

local function animate(scene: Scene, eye: Vector3)
	local now, time = Workspace:GetServerTimeNow(), os.clock()
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	for index, rover in scene.rovers do
		local offset = RoverPaths.at(scene.id, index, now)
		local foot = scene.origin + offset
		local near = (foot - eye).Magnitude < RANGE
		if near ~= rover.shown then
			rover.shown = near
			for _, dust in rover.dust do
				dust.Enabled = near
			end
		end
		if near or not rover.last then
			table.move(rover.parts, 1, #rover.parts, #parts + 1, parts)
			local function add(frame: CFrame)
				table.insert(frames, frame)
			end
			if rover.kind == "tornado" then
				rover.last = foot
				placeTornado(rover, foot, time, add)
			else
				placePumpkin(rover, foot, add)
			end
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- A humanoid would stop the flight at once, so it lets go for a moment.
local function onKnock(velocity: Vector3)
	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not humanoid or not root or root.Anchored then
		return
	end
	ShotSound.boom(root.Position, "bump", 1)
	humanoid.PlatformStand = true
	root.AssemblyLinearVelocity = velocity
	root.AssemblyAngularVelocity = UP:Cross(velocity.Unit) * 7
	task.delay(DAZED_SECONDS, function()
		humanoid.PlatformStand = false
		root.AssemblyAngularVelocity = Vector3.zero
		if humanoid.Health > 0 then
			humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
		end
	end)
end

function RoverFx.start()
	Net.event("Knock").OnClientEvent:Connect(onKnock)
	local current: Scene? = nil
	RunService.PreRender:Connect(function()
		local snapshot = ClientState.get()
		local id = if snapshot and snapshot.location == "Planet" then snapshot.planet else nil
		local scene = if id then sceneOf(id) else nil
		if scene ~= current then
			if current then
				current.folder.Parent = nil
			end
			current = scene
			if scene then
				scene.folder.Parent = Workspace
			end
		end
		local camera = Workspace.CurrentCamera
		if scene and camera then
			animate(scene, camera.CFrame.Position)
		end
	end)
end

return RoverFx
