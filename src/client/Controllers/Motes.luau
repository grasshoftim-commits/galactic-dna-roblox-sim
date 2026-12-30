--!strict
-- Small lights that drift through the air around the player, in the colour of the place.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Air = require(script.Parent.Parent.Air)

local REACH = Vector3.new(110, 46, 110) -- of the box in which they appear
local AHEAD = 34 -- the box lies in front of the camera, where they can be seen
local WHITE = Color3.new(1, 1, 1)

local Motes = {}

local box: Part
local emitter: ParticleEmitter
local color: Color3? = nil

function Motes.init()
	box = Instance.new("Part")
	box.Name = "Motes"
	box.Anchored = true
	box.CanCollide = false
	box.CanQuery = false
	box.CanTouch = false
	box.CastShadow = false
	box.Transparency = 1
	box.Size = REACH

	emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	emitter.Enabled = false
	emitter.Rate = 16
	emitter.Lifetime = NumberRange.new(4, 7)
	emitter.Speed = NumberRange.new(0.6, 2)
	emitter.SpreadAngle = Vector2.new(180, 180)
	emitter.Acceleration = Vector3.new(0, 0.35, 0)
	emitter.Shape = Enum.ParticleEmitterShape.Box
	emitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
	emitter.LightEmission = 1
	emitter.LightInfluence = 0
	emitter.Brightness = 2
	emitter.Size = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.55, 0.25),
		NumberSequenceKeypoint.new(0.6, 0.3, 0.1),
		NumberSequenceKeypoint.new(0.8, 0.5, 0.2),
		NumberSequenceKeypoint.new(1, 0),
	})
	emitter.Parent = box
end

function Motes.start()
	box.Parent = Workspace
	RunService.PreRender:Connect(function()
		local wanted = Air.mote()
		if wanted ~= color then
			color = wanted
			emitter.Enabled = wanted ~= nil
			emitter:Clear()
			if wanted then
				emitter.Color = ColorSequence.new(wanted:Lerp(WHITE, 0.4), wanted)
			end
		end
		local camera = Workspace.CurrentCamera
		if wanted and camera then
			box.CFrame = CFrame.new(camera.CFrame * Vector3.new(0, 0, -AHEAD))
		end
	end)
end

return Motes
