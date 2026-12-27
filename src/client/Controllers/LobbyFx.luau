--!strict
-- Electricity in the lobby: arcs jump between the Tesla coils on the ridge around the labs.
-- Pure decoration.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local LobbyMap = require(ReplicatedStorage:WaitForChild("Shared").Util.LobbyMap)

local ARC = Color3.fromRGB(80, 190, 255)
local VIOLET = Color3.fromRGB(170, 100, 255)
local RANGE = 420 -- from the camera
local PAUSE = 0.28
local JUMP = 125 -- longest way from coil to coil
local JUMP_CHANCE = 0.4

type Tip = { at: Vector3, radius: number }

local LobbyFx = {}

local tips: { Tip } = {}

local function drawArc(eye: Vector3)
	local tip = tips[math.random(#tips)]
	if (tip.at - eye).Magnitude > RANGE then
		return
	end
	local color = if math.random() < 0.3 then VIOLET else ARC
	if math.random() < JUMP_CHANCE then
		local other = tips[math.random(#tips)]
		if other ~= tip and (other.at - tip.at).Magnitude < JUMP then
			Bolt.draw(tip.at, other.at, {
				width = 0.6,
				color = color,
				seconds = 0.4,
				halo = true,
				jitter = 0.7,
			})
			return
		end
	end
	local angle = math.random() * math.pi * 2
	local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * tip.radius * 1.6
	Bolt.draw(tip.at, tip.at + out - Vector3.new(0, math.random(3, 16), 0), {
		width = 0.35,
		color = color,
		seconds = 0.3,
		branches = 1,
		jitter = 0.6,
	})
end

function LobbyFx.start()
	for _, coil in LobbyMap.COILS do
		local at = LobbyMap.footOf(coil) + Vector3.new(0, coil.height, 0)
		table.insert(tips, { at = at, radius = coil.radius })
	end
	local nextArc = 0
	RunService.PreRender:Connect(function()
		local camera = Workspace.CurrentCamera
		local time = os.clock()
		if camera and time >= nextArc then
			nextArc = time + PAUSE * (0.5 + math.random())
			drawArc(camera.CFrame.Position)
		end
	end)
end

return LobbyFx
