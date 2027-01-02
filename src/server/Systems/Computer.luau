--!strict
-- The computer in the lab: sitting down at it, getting up again and buying upgrades of the tree.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Research = require(ReplicatedStorage.Shared.Research)
local Training = require(script.Parent.Training)
local World = require(script.Parent.World)

local SIT_RANGE = 16 -- prompt distance plus some tolerance for latency
local LEAVE_SECONDS = 0.2

local Computer = {}

-- Called by the seat, whatever made the player get up: button, jump, death or a teleport.
local function onLeft(player: Player)
	local profile = PlayerState.get(player)
	if profile and profile.atComputer then
		profile.atComputer = false
		PlayerState.push(player)
	end
end

-- Gets up. Safe to call at any time.
function Computer.leave(player: Player)
	local lab = Plots.labOf(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not lab or not character or not humanoid or lab.computer.seat.Occupant ~= humanoid then
		onLeft(player)
		return
	end
	local weld = lab.computer.seat:FindFirstChild("SeatWeld")
	if weld then
		weld:Destroy()
	end
	humanoid.Sit = false
	onLeft(player)
end

local function sit(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or profile.location ~= "Lab" or profile.trainingSince or profile.atComputer then
		return
	end
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return
	end
	-- Never trust the prompt alone: exploiters can trigger it from anywhere.
	local seat = lab.computer.seat
	if seat.Occupant or (root.Position - seat.Position).Magnitude > SIT_RANGE then
		return
	end
	seat:Sit(humanoid)
end

-- Gets up and steps behind the chair.
local function standUp(player: Player)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	if not profile or not profile.atComputer or not lab then
		return
	end
	Computer.leave(player)
	-- The client moves the character and has to notice first that it no longer sits.
	task.wait(LEAVE_SECONDS)
	local character = player.Character
	if not character or profile.location ~= "Lab" or profile.atComputer then
		return
	end
	if (character:GetPivot().Position - lab.computer.seat.Position).Magnitude < 6 then
		character:PivotTo(lab.computer.exit * CFrame.new(0, 3.2, 0))
	end
end

local function onBuy(player: Player, id: unknown)
	local profile = PlayerState.get(player)
	if typeof(id) ~= "string" or not profile or not profile.atComputer then
		return
	end
	local node = Research.find(id)
	if
		not node
		or Research.state(node, profile.research) ~= "Open"
		or profile.money < node.cost
	then
		return
	end
	profile.money -= node.cost
	profile.research[node.id] = true
	if node.branch == "Speed" then
		Training.applySpeed(player)
	end
	PlayerState.push(player)
end

function Computer.start()
	for _, lab in World.labs do
		local seat = lab.computer.seat
		lab.computer.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				sit(player, lab)
			end
		end)
		local sitting: Player? = nil
		seat:GetPropertyChangedSignal("Occupant"):Connect(function()
			local occupant = seat.Occupant
			local player = if occupant and occupant.Parent
				then Players:GetPlayerFromCharacter(occupant.Parent)
				else nil
			local before = sitting
			sitting = player
			if before and before ~= player then
				onLeft(before)
			end
			local profile = player and PlayerState.get(player)
			if player and profile then
				profile.atComputer = true
				PlayerState.push(player)
			end
		end)
	end
	Net.handle("BuyResearch", 5, 8, onBuy)
	Net.handle("LeaveComputer", 2, 4, standUp)
end

return Computer
