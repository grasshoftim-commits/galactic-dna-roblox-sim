--!strict
-- Studio-only test buttons. The server checks for Studio again on its own.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Net = require(Shared.Net)

local FusionShow = require(script.Parent.Parent.FusionShow)
local Ui = require(script.Parent.Parent.Ui)

local COMMANDS = {
	{ command = "Money", text = "Geld" },
	{ command = "Dna", text = "DNA" },
	{ command = "Speed", text = "Tempo" },
	{ command = "ClearCreatures", text = "Kreaturen löschen" },
	{ command = "Fill", text = "+10 Kreaturen" },
	{ command = "Ultra", text = "Ultra-Pet" },
	{ command = "Look", text = "Gold, UFO ..." },
	{ command = "Tier", text = "Fusions-Show" },
	{ command = "Size", text = "Größe +1" },
	{ command = "Ufo", text = "UFO-Event" },
	{ command = "Rare", text = "Kosmisch rufen" },
	{ command = "Title", text = "Titel +1" },
	{ command = "Fusion", text = "Maschine +1" },
	{ command = "Index", text = "Index voll" },
	{ command = "Treadmill", text = "Laufband +1" },
	{ command = "Rocket", text = "Rakete voll" },
	{ command = "Luck", text = "Super-Fuse-Luck" },
	{ command = "Gifts", text = "+5 Minuten" },
	{ command = "Day", text = "Nächster Tag" },
	{ command = "Story", text = "Vorgeschichte" },
}

local CheatPanel = {}

function CheatPanel.init()
	if not RunService:IsStudio() then
		return
	end

	local gui = Ui.screen("CheatPanel", 5)
	local column = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(226, 320),
		Parent = gui,
	}, {
		Ui.new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, 6),
			Wraps = true,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})
	Ui.pinLeft(column, 246 + Ui.GIFT_ROOM) -- below the music button and the regulator

	local commandButtons: { TextButton } = {}
	Ui.button("TEST", Ui.COLORS.raised, {
		LayoutOrder = 0,
		Size = UDim2.fromOffset(64, 36),
		Parent = column,
	}, function()
		for _, button in commandButtons do
			button.Visible = not button.Visible
		end
	end)

	for index, entry in COMMANDS do
		local button = Ui.button(entry.text, Ui.COLORS.violet, {
			LayoutOrder = index,
			Size = UDim2.fromOffset(110, 40),
			Visible = false,
			Parent = column,
		}, function()
			Net.event("Cheat"):FireServer(entry.command)
		end)
		table.insert(commandButtons, button)
	end

	-- Every animation of the fusion show in turn; the button says which one it was.
	local gallery: TextButton
	gallery = Ui.button("Show-Galerie", Ui.COLORS.violet, {
		LayoutOrder = #COMMANDS + 1,
		Size = UDim2.fromOffset(110, 40),
		Visible = false,
		Parent = column,
	}, function()
		gallery.Text = FusionShow.preview()
	end)
	table.insert(commandButtons, gallery)
end

return CheatPanel
