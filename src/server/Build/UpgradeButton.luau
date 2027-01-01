--!strict
-- Glowing floor button with an LED sign behind it: stand on it, hold E, pay with money. The server
-- builds the housing and says what is for sale; clients draw the screen, see UpgradeSigns.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

export type Button = {
	model: Model,
	prompt: ProximityPrompt,
	spot: Vector3,
}

local UpgradeButton = {}

local METAL = Enum.Material.SmoothPlastic
local GREEN = Color3.fromRGB(70, 255, 100)
local WHITE = Color3.new(1, 1, 1)
local LEG = 2.7 -- free height below the sign
local DEPTH = 1

-- Shows what the next level costs; without a cost the maximum is reached. `coming` is the name of
-- the next look.
function UpgradeButton.show(button: Button, level: number, cost: number?, coming: string?)
	local model = button.model
	model:SetAttribute("Level", level)
	model:SetAttribute("Cost", cost)
	model:SetAttribute("Next", coming)
	if cost then
		local price = string.gsub(string.gsub(Balance.formatMoney(cost), "%.0", ""), "%.", ",")
		button.prompt.ActionText = `Upgraden für {price} $`
	else
		button.prompt.ActionText = "Maximum erreicht"
	end
end

-- `at` is the floor below the button; the sign stands behind it (+Z) and is readable from both
-- sides.
function UpgradeButton.build(folder: Folder, at: CFrame, object: string, signSize: Vector2): Button
	local floor = at.Position
	local model = Kit.taggedModel(folder, "Upgrade", Contract.TAG_UPGRADE)
	model:SetAttribute("Title", object)

	Kit.disc(model, 2.5, 0.3, floor + Vector3.new(0, 0.15, 0), Kit.DARK, METAL)
	local plate =
		Kit.disc(model, 2.1, 0.3, floor + Vector3.new(0, 0.25, 0), GREEN, Enum.Material.Neon)
	-- White arrow on the button, pointing at the sign.
	local function stroke(from: Vector3, to: Vector3)
		local a, b = at:PointToWorldSpace(from), at:PointToWorldSpace(to)
		Kit.beam(model, a, b, 0.4, WHITE, Enum.Material.Neon)
	end
	stroke(Vector3.new(0, 0.3, -1.2), Vector3.new(0, 0.3, 1.1))
	stroke(Vector3.new(-0.95, 0.3, 0.25), Vector3.new(0, 0.3, 1.25))
	stroke(Vector3.new(0.95, 0.3, 0.25), Vector3.new(0, 0.3, 1.25))

	-- Thick housing on two legs. Its bezel stands out around the screen.
	local width, height = signSize.X, signSize.Y
	local middle = at * CFrame.new(0, LEG + height / 2, 3.2)
	local screen =
		Kit.part(model, Vector3.new(width, height, DEPTH), middle, Color3.fromRGB(8, 9, 14), METAL)
	screen.Name = "Screen"
	local rim = 0.35
	for _, side in { -1, 1 } do
		local flat = Vector3.new(width + rim * 2, rim, DEPTH + 0.4)
		local tall = Vector3.new(rim, height, DEPTH + 0.4)
		local y, x = side * (height + rim) / 2, side * (width + rim) / 2
		Kit.part(model, flat, middle * CFrame.new(0, y, 0), Kit.DARK, METAL)
		Kit.part(model, tall, middle * CFrame.new(x, 0, 0), Kit.DARK, METAL)
		local tube = Vector3.new(0.16, height + rim * 2, 0.5)
		local tubeAt = middle * CFrame.new(side * (width / 2 + rim + 0.06), 0, 0)
		Kit.trim(model, tube, tubeAt, GREEN, Enum.Material.Neon).Name = "Status"
		local leg = at * CFrame.new(side * (width / 2 - 0.4), LEG / 2, 3.2)
		Kit.part(model, Vector3.new(0.5, LEG, 0.6), leg, Kit.METAL, METAL)
	end
	local crest = Vector3.new(width * 0.4, 0.25, 0.7)
	local crestAt = middle * CFrame.new(0, height / 2 + rim + 0.1, 0)
	Kit.trim(model, crest, crestAt, GREEN, Enum.Material.Neon).Name = "Status"

	-- Three chevrons lead from the sign down to the button.
	for i = 1, 3 do
		for _, side in { -1, 1 } do
			local tip = Vector3.new(0, LEG - 0.75 * i - 0.1, 3.2 - i * 0.28)
			local a = at * (tip + Vector3.new(side * 0.75, 0.5, 0))
			local arrow = Kit.beam(model, a, at * tip, 0.26, GREEN, Enum.Material.Neon)
			arrow.Name = `Arrow{i}`
			arrow.CanTouch = false
			arrow.CanQuery = false
		end
	end

	plate.Name = "Status"
	local prompt = Kit.ownedPrompt(plate, "Upgraden", object)
	prompt.HoldDuration = 1
	prompt.MaxActivationDistance = 7
	return { model = model, prompt = prompt, spot = floor }
end

return UpgradeButton
