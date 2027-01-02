--!strict
-- "Skip" sign in the lower right corner. While it is visible, any key, a click or a tap skips.

local TextChatService = game:GetService("TextChatService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Ui = require(script.Parent.Ui)

local MARGIN = 24
local PULSE_SECONDS = 0.7
-- They belong to Roblox or to the system.
local RESERVED: { [Enum.KeyCode]: boolean } = {
	[Enum.KeyCode.None] = true,
	[Enum.KeyCode.Escape] = true,
	[Enum.KeyCode.LeftAlt] = true,
	[Enum.KeyCode.RightAlt] = true,
	[Enum.KeyCode.LeftSuper] = true,
	[Enum.KeyCode.RightSuper] = true,
	[Enum.KeyCode.Print] = true,
	[Enum.KeyCode.ButtonStart] = true,
}

local SkipHint = {}

local gui: ScreenGui

local function isTyping(): boolean
	local chat = TextChatService:FindFirstChildOfClass("ChatInputBarConfiguration")
	return UserInputService:GetFocusedTextBox() ~= nil or (chat ~= nil and chat.IsFocused)
end

local function isPress(input: InputObject, processed: boolean): boolean
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch then
		return not processed -- on another button it means that button
	end
	if kind == Enum.UserInputType.Keyboard or kind.Name:match("^Gamepad") then
		-- Walking counts as processed, too, but nobody walks inside the rocket.
		return not RESERVED[input.KeyCode] and not isTyping()
	end
	return false
end

function SkipHint.init(onSkip: () -> ())
	gui = Ui.screen("FlightSkip", 900)
	gui.Enabled = false
	local sign: TextButton = Ui.new("TextButton", {
		Name = "Skip",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -MARGIN, 1, -MARGIN),
		Size = UDim2.fromOffset(330, 50),
		BackgroundColor3 = Color3.fromRGB(16, 14, 44),
		BackgroundTransparency = 0.25,
		Font = Enum.Font.FredokaOne,
		TextColor3 = Color3.new(1, 1, 1),
		TextScaled = true,
		Parent = gui,
	}, { Ui.corner(16), Ui.padding(12) })
	local line = Ui.stroke(Color3.fromRGB(80, 225, 255), 3)
	line.Parent = sign
	TweenService:Create(
		line,
		TweenInfo.new(PULSE_SECONDS, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ Transparency = 0.7 }
	):Play()

	local function updateText()
		sign.Text = if UserInputService.PreferredInput == Enum.PreferredInput.Touch
			then "⏩ Tippen zum Überspringen"
			else "⏩ Beliebige Taste: Überspringen"
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateText)
	updateText()

	sign.Activated:Connect(function()
		if gui.Enabled then
			onSkip()
		end
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if gui.Enabled and isPress(input, processed) then
			onSkip()
		end
	end)
end

function SkipHint.show(visible: boolean)
	if gui.Enabled ~= visible then
		gui.Enabled = visible
	end
end

return SkipHint
