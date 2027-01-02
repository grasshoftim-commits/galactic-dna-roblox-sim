--!strict
-- Treadmill in the lab: running raises the training value, well-timed presses raise it faster.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Research = require(ReplicatedStorage.Shared.Research)
local Treadmill = require(script.Parent.Parent.Build.Treadmill)
local TrainingLogic = require(ReplicatedStorage.Shared.Util.TrainingLogic)
local World = require(script.Parent.World)

local MOUNT_RANGE = 18 -- prompt distance plus some tolerance for latency
local MAX_DELAY = 0.7 -- a press may arrive this many seconds late
local CLOCK_TOLERANCE = 0.15

type Session = {
	character: Model,
	root: BasePart,
	lab: World.Lab,
	lastSweep: number,
	nextGain: number,
}

local Training = {}

local sessions: { [Player]: Session } = {}

-- Treadmill and upgrade tree together.
local function gainOf(profile: PlayerState.Profile): number
	return Balance.trainGain(profile.treadmillLevel, Research.speed(profile.research))
end

-- Factors of the speed pads.
local boosts: { [Player]: number } = {}

function Training.applySpeed(player: Player)
	local profile = PlayerState.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if profile and humanoid then
		humanoid.WalkSpeed = PlayerState.walkSpeed(profile) * (boosts[player] or 1)
	end
end

function Training.setBoost(player: Player, factor: number)
	boosts[player] = if factor ~= 1 then factor else nil
	Training.applySpeed(player)
end

function Training.stop(player: Player)
	local session = sessions[player]
	if not session then
		return
	end
	sessions[player] = nil
	session.lab.treadmill.model:SetAttribute("Active", false)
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
	if not profile or profile.location ~= "Lab" or profile.atComputer or sessions[player] then
		return
	end
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end
	if not root or not root:IsA("BasePart") then
		return
	end
	if (root.Position - lab.treadmill.stand.Position).Magnitude > MOUNT_RANGE then
		return
	end

	local height = humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(lab.treadmill.stand * CFrame.new(0, height, 0))
	root.Anchored = true
	sessions[player] = {
		character = character,
		root = root,
		lab = lab,
		lastSweep = -1,
		nextGain = os.clock() + Config.TRAIN_TICK_SECONDS,
	}
	profile.trainingSince = Workspace:GetServerTimeNow()
	lab.treadmill.model:SetAttribute("Active", true)
	PlayerState.push(player)
end

local function upgrade(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or profile.location ~= "Lab" or not root or not root:IsA("BasePart") then
		return
	end
	-- Never trust the prompt alone: exploiters can trigger it from anywhere.
	if (root.Position - lab.treadmill.upgrade.spot).Magnitude > MOUNT_RANGE then
		return
	end
	local cost = Balance.treadmillCost(profile.treadmillLevel)
	if not cost then
		PlayerState.notify(player, "Dein Laufband hat schon die höchste Stufe.", "Info")
		return
	end
	if profile.money < cost then
		PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
		return
	end
	profile.money -= cost
	profile.treadmillLevel += 1
	Treadmill.showLevel(lab.treadmill, profile.treadmillLevel)
	PlayerState.push(player)
	PlayerState.notify(
		player,
		`Laufband auf Stufe {profile.treadmillLevel}! Du trainierst jetzt schneller.`,
		"Good"
	)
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
		profile.speed += Config.TRAIN_HIT_BONUS * gainOf(profile)
		PlayerState.push(player)
	end
end

local function onPace(player: Player, share: unknown)
	local profile = PlayerState.get(player)
	if typeof(share) ~= "number" or share ~= share or not profile then
		return
	end
	profile.pace = math.clamp(share, Config.PACE_MIN, 1)
	Training.applySpeed(player)
	PlayerState.push(player)
end

function Training.start()
	Net.handle("SetPace", 10, 15, onPace)
	for _, lab in World.labs do
		lab.treadmill.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				begin(player, lab)
			end
		end)
		lab.treadmill.upgrade.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				upgrade(player, lab)
			end
		end)
	end
	Net.handle("TrainPress", 4, 6, onPress)
	Net.handle("TrainStop", 4, 4, function(player)
		Training.stop(player)
	end)

	Players.PlayerRemoving:Connect(function(player)
		boosts[player] = nil
	end)

	while true do
		task.wait(0.05)
		local now = os.clock()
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
			elseif now >= session.nextGain then
				session.nextGain = math.max(session.nextGain + Config.TRAIN_TICK_SECONDS, now)
				local gain = gainOf(profile)
				profile.speed += gain
				Net.event("TrainGain"):FireClient(player, gain)
			end
		end
	end
end

return Training
