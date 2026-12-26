--!strict
-- Treadmill with the upgrade button on the floor beside it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local TreadmillSkins = require(script.Parent.TreadmillSkins)
local UpgradeButton = require(script.Parent.UpgradeButton)

export type Treadmill = {
	model: Model,
	floor: CFrame, -- below the middle of the belt
	stand: CFrame, -- on the belt, looking in running direction
	prompt: ProximityPrompt,
	upgrade: UpgradeButton.Button,
}

local Treadmill = {}

local METAL = Enum.Material.Metal
local GREEN = Color3.fromRGB(70, 230, 100)

-- Shows the look of a level, and the next price on the sign. Clients read the level to run the
-- belt faster and to celebrate an upgrade.
function Treadmill.showLevel(treadmill: Treadmill, level: number)
	local model = treadmill.model
	if model:GetAttribute("Level") ~= level then
		local old = model:FindFirstChild("Skin")
		if old then
			old:Destroy()
		end
		TreadmillSkins.build(level, treadmill.floor).Parent = model
		local glow = Kit.neonColor(TreadmillSkins.LIST[level].color)
		for _, piece in model:GetChildren() do
			if piece:IsA("BasePart") and piece.Material == Enum.Material.Neon then
				piece.Color = glow
			end
		end
	end
	model:SetAttribute("Level", level)
	local cost = Balance.treadmillCost(level)
	local title = if cost then `UPGRADEN\nStufe {level + 1}` else `STUFE {level}`
	UpgradeButton.show(treadmill.upgrade, title, cost)
end

-- Running direction is -Z, out of the open lab front. The belt stripes are moved by clients.
function Treadmill.build(folder: Folder, at: CFrame, buttonAt: CFrame): Treadmill
	local model = Kit.taggedModel(folder, "Treadmill", Contract.TAG_TREADMILL)
	model:SetAttribute("Active", false)
	local base =
		Kit.part(model, Vector3.new(6, 1, 11), at * CFrame.new(0, 0.5, 0), Kit.METAL, METAL)
	model.PrimaryPart = base
	local belt = Kit.part(model, Vector3.new(4.2, 0.2, 10), at * CFrame.new(0, 1.1, 0), Kit.DARK)
	belt.Material = Enum.Material.Rubber
	for i = 0, 4 do
		local stripe =
			Kit.neon(model, Vector3.new(4, 0.06, 0.3), at * CFrame.new(0, 1.22, -4 + i * 2), GREEN)
		stripe.CanCollide = false
		stripe.Name = "Stripe"
	end
	for _, side in { -1, 1 } do
		Kit.neon(model, Vector3.new(0.3, 0.2, 10.6), at * CFrame.new(side * 2.5, 1.1, 0), GREEN)
	end
	local prompt = Kit.ownedPrompt(base, "Laufband starten", "Tempo-Training")
	prompt.HoldDuration = 0.4

	local treadmill: Treadmill = {
		model = model,
		floor = at,
		stand = at * CFrame.new(0, 1.2, 0.5),
		prompt = prompt,
		upgrade = UpgradeButton.build(folder, buttonAt, "Laufband", Vector2.new(5, 2.2)),
	}
	Treadmill.showLevel(treadmill, 1)
	return treadmill
end

return Treadmill
