--!strict
-- Bigger labs: the sign in front of the lab sells another row of pens at its back.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Lab = require(script.Parent.Parent.Build.Lab)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local World = require(script.Parent.World)

local BUY_RANGE = 14 -- prompt distance plus some tolerance for latency

local Expansion = {}

local function expand(player: Player, lab: World.Lab)
	local profile = PlayerState.get(player)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not profile or profile.location ~= "Lab" or not root or not root:IsA("BasePart") then
		return
	end
	-- Never trust the prompt alone: exploiters can trigger it from anywhere.
	if (root.Position - lab.upgrade.spot).Magnitude > BUY_RANGE then
		return
	end
	local cost = Balance.labCost(profile.labLevel)
	if not cost then
		PlayerState.notify(player, "Dein Labor ist schon so groß wie möglich.", "Info")
		return
	end
	if profile.money < cost then
		PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
		return
	end
	profile.money -= cost
	profile.labLevel += 1
	Lab.setLevel(lab, profile.labLevel)
	PlayerState.push(player)
	local pens = Balance.penCount(profile.labLevel)
	PlayerState.notify(
		player,
		`Dein Labor ist gewachsen! Hinten sind zwei neue Gehege, jetzt hast du {pens}.`,
		"Good"
	)
end

function Expansion.start()
	for _, lab in World.labs do
		lab.upgrade.prompt.Triggered:Connect(function(player)
			if Plots.labOf(player) == lab then
				expand(player, lab)
			end
		end)
	end
end

return Expansion
