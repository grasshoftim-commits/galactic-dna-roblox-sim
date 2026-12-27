--!strict
-- Arrows that run along the speed lanes, and speed lines with a wider view while the player is on
-- one. Pure decoration, the server decides who is faster.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local ClientState = require(script.Parent.Parent.ClientState)
local LobbyMap = require(ReplicatedStorage:WaitForChild("Shared").Util.LobbyMap)

local VISIBLE_DISTANCE = 330 -- of the camera from the middle of the lanes
local SPACING = 9
local ARROW_SPEED = 22
local FADE = 5 -- arrows appear and vanish over this length
local FIELD_OF_VIEW = 70
local KICK = 8 -- degrees
local MOVING = 10 -- slower players get no speed lines
local LINES = 14
local LINE_FAR, LINE_NEAR = -48, 4 -- Z in front of the camera
local LINE_SPEED = 150

type Lane = { at: CFrame, from: number, span: number, count: number }
type Line = { x: number, y: number, z: number }

local PadFx = {}

local lanes: { Lane } = {}
local arms: { CFrame } = {} -- both halves of an arrow whose tip points to -Z
local arrowParts: { BasePart } = {}
local arrowFrames: { CFrame } = {}
local arrowFade: { number } = {}

local lineFolder = Instance.new("Folder")
local lineParts: { BasePart } = {}
local lineFrames: { CFrame } = {}
local lines: { Line } = {}

local random = Random.new()
local lastOn = -math.huge
local kick = 0 -- 0 to 1
local viewChanged = false

local function glow(parent: Instance, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.Neon
	-- Like Kit.neonColor on the server, neon parts shine brighter than their colour.
	part.Color = Color3.new(color.R ^ 1.6 * 0.6, color.G ^ 1.6 * 0.6, color.B ^ 1.6 * 0.6)
	part.Size = size
	part.Parent = parent
	return part
end

local function buildArrows()
	local folder = Instance.new("Folder")
	folder.Name = "PadFx"
	folder.Parent = Workspace
	local tip = Vector3.new(0, 0, -0.9)
	local length = 0
	for _, side in { -1, 1 } do
		local wing = Vector3.new(side * 1.6, 0, 0.9)
		length = (tip - wing).Magnitude + 0.3
		table.insert(arms, CFrame.lookAt((tip + wing) / 2, tip))
	end
	for _, pad in LobbyMap.PADS do
		local whole = (pad.to - pad.from).Magnitude
		local from = LobbyMap.PAD_LABEL + 2
		local count = (whole - from - 2) // SPACING
		table.insert(lanes, {
			at = CFrame.lookAt(pad.from, pad.to) * CFrame.new(0, LobbyMap.PAD_TOP + 0.05, 0),
			from = from,
			span = count * SPACING,
			count = count,
		})
		for _ = 1, count * #arms do
			table.insert(arrowParts, glow(folder, Vector3.new(0.6, 0.1, length), pad.color))
			table.insert(arrowFrames, CFrame.identity)
			table.insert(arrowFade, 0)
		end
	end
end

local function moveArrows(time: number)
	local index = 0
	for _, lane in lanes do
		for i = 1, lane.count do
			local way = (i * SPACING + time * ARROW_SPEED) % lane.span
			local edge = math.min(way, lane.span - way) / FADE
			local fade = 1 - math.min(edge, 1)
			local spot = lane.at * CFrame.new(0, 0, -lane.from - way)
			for _, arm in arms do
				index += 1
				arrowFrames[index] = spot * arm
				if arrowFade[index] ~= fade then
					arrowFade[index] = fade
					arrowParts[index].Transparency = fade
				end
			end
		end
	end
	Workspace:BulkMoveTo(arrowParts, arrowFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Lines keep to the edge of the view, the middle stays clear.
local function scatter(line: Line)
	local angle, radius = random:NextNumber(0, math.pi * 2), random:NextNumber(6, 13)
	line.x, line.y = math.cos(angle) * radius * 1.4, math.sin(angle) * radius
end

local function buildLines()
	lineFolder.Name = "SpeedLines"
	for i = 1, LINES do
		local line = { x = 0, y = 0, z = random:NextNumber(LINE_FAR, LINE_NEAR) }
		scatter(line)
		lines[i] = line
		lineParts[i] = glow(lineFolder, Vector3.new(0.06, 0.06, 7), Color3.fromRGB(170, 235, 255))
		lineFrames[i] = CFrame.identity
	end
end

local function moveLines(camera: Camera, dt: number)
	for i, line in lines do
		line.z += LINE_SPEED * dt
		if line.z > LINE_NEAR then
			line.z = LINE_FAR
			scatter(line)
		end
		lineFrames[i] = camera.CFrame * CFrame.new(line.x, line.y, line.z)
		lineParts[i].Transparency = 1 - 0.55 * kick
	end
	Workspace:BulkMoveTo(lineParts, lineFrames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function isRunningOnPad(): boolean
	local state = ClientState.get()
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not state or state.location ~= "Lab" or state.trainingSince or state.atComputer then
		return false
	end
	if not root or not root:IsA("BasePart") then
		return false
	end
	local velocity = root.AssemblyLinearVelocity
	return Vector3.new(velocity.X, 0, velocity.Z).Magnitude > MOVING
		and LobbyMap.onSpeedPad(root.Position)
end

local function update(dt: number)
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end
	local time = os.clock()
	local first = LobbyMap.PADS[1]
	local middle = (first.from + first.to) / 2
	if (camera.CFrame.Position - middle).Magnitude < VISIBLE_DISTANCE then
		moveArrows(time)
	end

	-- Shows and flights control the camera on their own.
	local free = camera.CameraType == Enum.CameraType.Custom
	if free and isRunningOnPad() then
		lastOn = time
	end
	local goal = if free and time - lastOn < LobbyMap.PAD_HOLD then 1 else 0
	kick += (goal - kick) * (1 - math.exp(-7 * dt))
	if goal == 0 and kick < 0.02 then
		kick = 0
	end
	if free and (kick > 0 or viewChanged) then
		camera.FieldOfView = FIELD_OF_VIEW + KICK * kick
		viewChanged = kick > 0
	end
	local visible = free and kick > 0
	if visible then
		moveLines(camera, dt)
	end
	local parent = if visible then Workspace else nil
	if lineFolder.Parent ~= parent then
		lineFolder.Parent = parent
	end
end

function PadFx.start()
	buildArrows()
	buildLines()
	-- After the camera has moved, otherwise the lines would tremble.
	RunService:BindToRenderStep("PadFx", Enum.RenderPriority.Camera.Value + 1, update)
end

return PadFx
