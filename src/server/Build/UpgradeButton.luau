--!strict
-- Glowing floor button with a price sign behind it: stand on it, hold E, pay with money.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Kit = require(script.Parent.Kit)

export type Button = {
	prompt: ProximityPrompt,
	label: TextLabel,
	spot: Vector3,
}

local UpgradeButton = {}

local METAL = Enum.Material.Metal
local GREEN = Color3.fromRGB(70, 230, 100)

-- Shows what the next level costs; without a cost the maximum is reached. With `short` the sign
-- shows only the title, and the price appears just at the prompt.
function UpgradeButton.show(button: Button, title: string, cost: number?, short: boolean?)
	button.label.Text = title
	if cost then
		local price = string.gsub(string.gsub(Balance.formatMoney(cost), "%.0", ""), "%.", ",")
		if not short then
			button.label.Text = `{title}: {price} $`
		end
		button.prompt.ActionText = `Upgraden für {price} $`
	else
		if not short then
			button.label.Text = `{title}\nMaximum erreicht`
		end
		button.prompt.ActionText = "Maximum erreicht"
	end
end

-- `at` is the floor below the button; the sign stands behind it (+Z) and is readable from both
-- sides.
function UpgradeButton.build(folder: Folder, at: CFrame, object: string, signSize: Vector2): Button
	local floor = at.Position
	Kit.disc(folder, 2.4, 0.3, floor + Vector3.new(0, 0.15, 0), Kit.DARK, METAL)
	local plate =
		Kit.disc(folder, 2, 0.3, floor + Vector3.new(0, 0.25, 0), GREEN, Enum.Material.Neon)
	plate.Name = "UpgradeButton"
	-- White arrow on the button, pointing at the sign.
	local function stroke(from: Vector3, to: Vector3)
		local a, b = at:PointToWorldSpace(from), at:PointToWorldSpace(to)
		Kit.beam(folder, a, b, 0.4, Color3.new(1, 1, 1), Enum.Material.Neon)
	end
	stroke(Vector3.new(0, 0.3, -1.2), Vector3.new(0, 0.3, 1.1))
	stroke(Vector3.new(-0.95, 0.3, 0.25), Vector3.new(0, 0.3, 1.25))
	stroke(Vector3.new(0.95, 0.3, 0.25), Vector3.new(0, 0.3, 1.25))

	local post = at * CFrame.new(0, 0, 3)
	Kit.part(folder, Vector3.new(0.5, 3, 0.4), post * CFrame.new(0, 1.5, 0.2), Kit.METAL, METAL)
	local sign = Kit.part(
		folder,
		Vector3.new(signSize.X, signSize.Y, 0.3),
		post * CFrame.new(0, 2.8 + signSize.Y / 2, 0),
		Kit.DARK,
		METAL
	)
	for _, side in { -1, 1 } do
		local edge = sign.CFrame * CFrame.new(0, side * (signSize.Y / 2 + 0.05), 0)
		Kit.neon(folder, Vector3.new(signSize.X + 0.2, 0.15, 0.4), edge, GREEN)
	end

	local prompt = Kit.ownedPrompt(plate, "Upgraden", object)
	prompt.HoldDuration = 1
	prompt.MaxActivationDistance = 7
	return { prompt = prompt, label = Kit.text(sign, "", GREEN, true), spot = floor }
end

return UpgradeButton
