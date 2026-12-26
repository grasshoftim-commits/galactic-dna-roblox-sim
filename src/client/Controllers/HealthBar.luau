--!strict
-- Own health bar at the bottom of the screen: always shown on the planet, elsewhere only while
-- the player is hurt. Replaces Roblox's small default bar.

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)

local COLORS = Ui.COLORS

local HealthBar = {}

local panel: Frame
local fill: Frame
local label: TextLabel
local humanoid: Humanoid? = nil

local function update()
	local snapshot = ClientState.get()
	local current = humanoid
	if not current or not snapshot then
		panel.Visible = false
		return
	end
	local share = math.clamp(current.Health / math.max(current.MaxHealth, 1), 0, 1)
	panel.Visible = snapshot.location == "Planet" or share < 0.995
	label.Text = `Leben {math.ceil(share * 100)} %`
	TweenService:Create(fill, Ui.FAST, {
		Size = UDim2.fromScale(share, 1),
		BackgroundColor3 = if share > 0.6
			then COLORS.green
			elseif share > 0.3 then COLORS.gold
			else COLORS.red,
	}):Play()
end

local function onCharacter(character: Model)
	local found = character:WaitForChild("Humanoid", 10)
	if found and found:IsA("Humanoid") and character == Players.LocalPlayer.Character then
		humanoid = found
		found.HealthChanged:Connect(update)
		update()
	end
end

function HealthBar.init()
	local gui = Ui.screen("HealthBar", 11)
	panel = Ui.panel({
		Name = "Health",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -76), -- above the hotbar
		Size = UDim2.new(0.5, 0, 0, 28),
		Visible = false,
		Parent = gui,
	}, COLORS.red)
	Ui.sizeLimit(Vector2.new(160, 28), Vector2.new(320, 28)).Parent = panel
	fill = Ui.new("Frame", {
		BackgroundColor3 = COLORS.green,
		Size = UDim2.fromScale(1, 1),
		Parent = panel,
	}, { Ui.corner(12) })
	label = Ui.label("", 16, {
		Size = UDim2.fromScale(1, 1),
		TextStrokeTransparency = 0.4,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 2,
		Parent = panel,
	})
end

function HealthBar.start()
	pcall(function()
		StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
	end)
	ClientState.observe(update)
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(onCharacter)
	if player.Character then
		onCharacter(player.Character)
	end
end

return HealthBar
