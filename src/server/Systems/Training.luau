--!strict
-- Treadmill in the lab: running raises the training value, well-timed presses raise it faster.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local TrainingLogic = require(ReplicatedStorage.Shared.Util.TrainingLogic)
local World = require(script.Parent.World)

local MOUNT_RANGE = 18 -- prompt distance plus some tolerance for latency
local MAX_DELAY = 0.7 -- a press may arrive this many seconds late
local CLOCK_TOLERANCE = 0.15

type Session = { character: Model, root: BasePart, lab: World.Lab, lastSweep: number }

local Training = {}

local sessions: { [Player]: Session } = {}

function Training.applySpeed(player: Player)
	local profile = PlayerState.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if profile and humanoid then
		humanoid.WalkSpeed = Balance.walkSpeed(profile.speed)
	end
end

function Training.stop(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	session.lab.treadmill:SetAttribute("Active", false)
	if session.root.Parent then
		session.root.Anchored = false
	end
	local profile = PlayerState.get(player)
	if profile then
		profile.trainingSince = nil
		Training.applySpeed(player)
		PlayerState.push(player)
	end
end

local function begin(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or profile.location ~= "Lab" or sessions[player] then
		return
	end
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - lab.treadmillStand.Position).Magnitude > MOUNT_RANGE then
		return
	end

	local height = humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(lab.treadmillStand * CFrame.new(0, height, 0))
	root.Anchored = true
	sessions[player] = { character = character, root = root, lab = lab, lastSweep = -1 }
	profile.trainingSince = Workspace:GetServerTimeNow()
	lab.treadmill:SetAttribute("Active", true)
	PlayerState.push(player)
end

local function onPress(player: Player, seconds: unknown)
	local profile = PlayerState.get(player)
	local session = sessions[player]
	if typeof(seconds) ~= "number" or seconds ~= seconds or not profile or not session then
		return
	end
	local since = profile.trainingSince
	if not since then
		return
	end
	-- The client says when it pressed, but only within the usual network delay.
	local elapsed = Workspace:GetServerTimeNow() - since
	if seconds < 0 or seconds > elapsed + CLOCK_TOLERANCE or seconds < elapsed - MAX_DELAY then
		return
	end
	-- One attempt per sweep, hit or miss, so hammering the button does not help.
	local sweep = TrainingLogic.sweep(seconds)
	if sweep <= session.lastSweep then
		return
	end
	session.lastSweep = sweep
	if TrainingLogic.isHit(seconds) then
		profile.speed += Config.TRAIN_HIT_BONUS
		PlayerState.push(player)
	end
end

function Training.start()
	for _, lab in World.labs do
		lab.treadmillPrompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				begin(player, lab)
			end
		end)
	end
	Net.handle("TrainPress", 4, 6, onPress)
	Net.handle("TrainStop", 4, 4, function(player)
		Training.stop(player)
	end)

	local last = os.clock()
	while true do
		task.wait(0.5)
		local now = os.clock()
		local elapsed = now - last
		last = now
		for player, session in table.clone(sessions) do
			local profile = PlayerState.get(player)
			local humanoid = session.character:FindFirstChildOfClass("Humanoid")
			if
				not profile
				or not humanoid
				or humanoid.Health <= 0
				or player.Character ~= session.character
			then
				Training.stop(player)
			else
				profile.speed += Config.TRAIN_PER_SECOND * elapsed
			end
		end
	end
end

return Training
