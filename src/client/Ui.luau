--!strict
-- Small UI toolkit: colours, element factory and the few building blocks every screen shares.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)

type Props = { [string]: any }

local Ui = {}

Ui.COLORS = table.freeze({
	background = Color3.fromRGB(14, 18, 42),
	surface = Color3.fromRGB(27, 33, 70),
	raised = Color3.fromRGB(42, 50, 100),
	disabled = Color3.fromRGB(58, 62, 84),
	cyan = Color3.fromRGB(60, 225, 255),
	violet = Color3.fromRGB(165, 95, 255),
	green = Color3.fromRGB(60, 200, 115),
	red = Color3.fromRGB(235, 65, 90),
	gold = Color3.fromRGB(255, 205, 70),
	text = Color3.fromRGB(245, 248, 255),
	muted = Color3.fromRGB(170, 180, 215),
	dark = Color3.fromRGB(10, 12, 28),
})

Ui.FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.BOUNCY = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local COLORS = Ui.COLORS
local CHAT_HEIGHT = 0.4 -- share of the screen height the open chat window needs

-- Returns any on purpose: callers get the concrete class back without a cast.
function Ui.new(className: string, props: Props, children: { Instance }?): any
	local instance: any = Instance.new(className :: any)
	if instance:IsA("GuiObject") then
		instance.BorderSizePixel = 0
	end
	for key, value in props do
		if key ~= "Parent" then
			instance[key] = value
		end
	end
	if children then
		for _, child in children do
			child.Parent = instance
		end
	end
	if props.Parent then
		instance.Parent = props.Parent
	end
	return instance
end

function Ui.corner(radius: number): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(0, radius) })
end

function Ui.round(): UICorner
	return Ui.new("UICorner", { CornerRadius = UDim.new(1, 0) })
end

function Ui.stroke(color: Color3, thickness: number?, transparency: number?): UIStroke
	return Ui.new("UIStroke", {
		Color = color,
		Thickness = thickness or 2,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	})
end

function Ui.padding(pixels: number): UIPadding
	local side = UDim.new(0, pixels)
	return Ui.new("UIPadding", {
		PaddingTop = side,
		PaddingBottom = side,
		PaddingLeft = side,
		PaddingRight = side,
	})
end

function Ui.sizeLimit(minimum: Vector2, maximum: Vector2): UISizeConstraint
	return Ui.new("UISizeConstraint", { MinSize = minimum, MaxSize = maximum })
end

function Ui.screen(name: string, displayOrder: number): ScreenGui
	return Ui.new("ScreenGui", {
		Name = name,
		DisplayOrder = displayOrder,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	})
end

-- Calls back now and whenever the screen changes between landscape and portrait.
function Ui.onOrientation(gui: ScreenGui, callback: (portrait: boolean) -> ())
	local last: boolean? = nil
	local function update()
		local size = gui.AbsoluteSize
		local portrait = size.X < size.Y
		if portrait ~= last then
			last = portrait
			callback(portrait)
		end
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
end

-- Pins an element to the left edge. With a keyboard the chat window covers the top left corner,
-- so everything moves below it; on phones and consoles the chat is closed by default.
function Ui.pinLeft(target: GuiObject, offsetY: number)
	local function update()
		local belowChat = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
		target.Position = UDim2.new(0, 12, if belowChat then CHAT_HEIGHT else 0, offsetY)
	end
	UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(update)
	update()
end

-- Text that shrinks to fit its box but never grows beyond maxSize.
function Ui.label(text: string, maxSize: number, props: Props): TextLabel
	local label = Ui.new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = text,
		TextColor3 = COLORS.text,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, { Ui.new("UITextSizeConstraint", { MaxTextSize = maxSize, MinTextSize = 7 }) })
	for key, value in props do
		if key ~= "Parent" then
			label[key] = value
		end
	end
	label.Parent = props.Parent
	return label
end

function Ui.panel(props: Props, accent: Color3): Frame
	local panel = Ui.new("Frame", {
		BackgroundColor3 = COLORS.background,
		BackgroundTransparency = 0.08,
	}, { Ui.corner(14), Ui.stroke(accent, 2, 0.15) })
	for key, value in props do
		if key ~= "Parent" then
			panel[key] = value
		end
	end
	panel.Parent = props.Parent
	return panel
end

function Ui.button(text: string, color: Color3, props: Props, onActivated: (() -> ())?): TextButton
	local button = Ui.new("TextButton", {
		BackgroundColor3 = color,
		AutoButtonColor = true,
		Font = Enum.Font.GothamBold,
		Text = text,
		TextColor3 = COLORS.text,
		TextScaled = true,
		TextWrapped = true,
	}, {
		Ui.corner(10),
		Ui.stroke(Color3.new(1, 1, 1), 1.5, 0.65),
		Ui.new("UITextSizeConstraint", { MaxTextSize = 18, MinTextSize = 7 }),
	})
	for key, value in props do
		if key ~= "Parent" then
			button[key] = value
		end
	end
	if onActivated then
		button.Activated:Connect(function()
			onActivated()
		end)
	end
	button.Parent = props.Parent
	return button
end

function Ui.setButton(button: TextButton, enabled: boolean, text: string, color: Color3)
	button.Interactable = enabled
	button.AutoButtonColor = enabled
	button.Text = text
	button.BackgroundColor3 = if enabled then color else COLORS.disabled
	button.TextColor3 = if enabled then COLORS.text else COLORS.muted
end

-- Vertical scrolling list; rows are ordered by LayoutOrder.
function Ui.list(props: Props): ScrollingFrame
	local list = Ui.new("ScrollingFrame", {
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 6,
		ScrollBarImageColor3 = COLORS.cyan,
	}, {
		Ui.new("UIListLayout", {
			Padding = UDim.new(0, 6),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		-- Leaves room for row strokes and the scroll bar.
		Ui.new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 10),
		}),
	})
	for key, value in props do
		if key ~= "Parent" then
			list[key] = value
		end
	end
	list.Parent = props.Parent
	return list
end

-- Scales an element up from slightly smaller; it must not contain another UIScale.
function Ui.popIn(target: GuiObject, from: number)
	local scale = target:FindFirstChildOfClass("UIScale")
	if not scale then
		local created: UIScale = Ui.new("UIScale", {})
		created.Parent = target
		scale = created
	end
	local uiScale = scale :: UIScale
	uiScale.Scale = from
	TweenService:Create(uiScale, Ui.BOUNCY, { Scale = 1 }):Play()
end

-- German decimal comma.
local function comma(text: string): string
	return (string.gsub(text, "%.", ","))
end

function Ui.money(amount: number): string
	return comma(Balance.formatMoney(amount))
end

-- Whole number with German separators: 1.000.000
function Ui.dots(number: number): string
	local text = string.format("%d", number)
	local result = text:reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
	return result
end

-- Like money, but keeps one decimal for small amounts (a beetle earns 1.6 per second).
function Ui.income(amount: number): string
	if amount >= 1000 or amount % 1 < 0.05 then
		return Ui.money(amount)
	end
	return comma(string.format("%.1f", amount))
end

function Ui.percent(fraction: number): string
	local percent = fraction * 100
	if math.abs(percent - math.round(percent)) < 0.05 then
		return `{math.round(percent)} %`
	end
	return comma(string.format("%.1f %%", percent))
end

return Ui
