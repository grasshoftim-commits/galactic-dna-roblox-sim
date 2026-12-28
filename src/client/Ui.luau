--!strict
-- Small UI toolkit in the style of a toy: bright colours, thick white and coloured rims, round corners
-- and large round letters with a dark outline, so that children can read everything. Colours, element factory and the few building blocks every screen shares.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local LedChain = require(script.Parent.LedChain)
local Sfx = require(script.Parent.Sfx)

type Props = { [string]: any }

local Ui = {}

Ui.COLORS = table.freeze({
	background = Color3.fromRGB(46, 52, 158),
	surface = Color3.fromRGB(66, 78, 200),
	raised = Color3.fromRGB(92, 112, 245),
	disabled = Color3.fromRGB(118, 124, 170),
	cyan = Color3.fromRGB(45, 232, 255),
	blue = Color3.fromRGB(35, 115, 255),
	orange = Color3.fromRGB(255, 122, 15),
	violet = Color3.fromRGB(170, 75, 255),
	green = Color3.fromRGB(25, 220, 100),
	red = Color3.fromRGB(255, 50, 85),
	gold = Color3.fromRGB(255, 212, 50),
	pink = Color3.fromRGB(255, 88, 190),
	sky = Color3.fromRGB(78, 190, 255),
	text = Color3.fromRGB(245, 248, 255),
	muted = Color3.fromRGB(218, 228, 255),
	dark = Color3.fromRGB(26, 24, 78),
})

Ui.FAST = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
Ui.BOUNCY = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

local COLORS = Ui.COLORS
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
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
		Font = Enum.Font.FredokaOne,
		Text = text,
		TextColor3 = COLORS.text,
		TextScaled = true,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, {
		Ui.new(
			"UITextSizeConstraint",
			{ MaxTextSize = math.round(maxSize * 1.2), MinTextSize = 7 }
		),
		Ui.new("UIStroke", { Name = "TextRim", Color = COLORS.dark, Thickness = 1.6 }),
	})
	for key, value in props do
		if key ~= "Parent" then
			label[key] = value
		end
	end
	label.Parent = props.Parent
	return label
end

-- Thick coloured rim around an element with a white one inside and a soft glow outside.
-- The line is the first UIStroke of the element, the glow follows its colour.
function Ui.neon(target: GuiObject, color: Color3, thickness: number?, glow: number?): UIStroke
	local width = thickness or 4
	local line: UIStroke = Ui.new("UIStroke", {
		Name = "Neon",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		BorderOffset = UDim.new(0, 3),
		Color = color:Lerp(WHITE, 0.15),
		Thickness = width,
		Parent = target,
	})
	Ui.new("UIStroke", {
		Name = "Gap",
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = WHITE,
		Thickness = 3,
		ZIndex = 2,
		Parent = target,
	})
	local blur = glow or 16
	if blur > 0 then
		local shadow = Ui.new("UIShadow", {
			Name = "Glow",
			BlurRadius = UDim.new(0, blur),
			Color = color,
			Spread = UDim2.fromOffset(6, 6),
			Transparency = 0.4,
			Parent = target,
		})
		line:GetPropertyChangedSignal("Color"):Connect(function()
			shadow.Color = line.Color
		end)
	end
	return line
end

-- LEDs with running lights on the neon line; calling it again changes their colour.
function Ui.leds(target: GuiObject, color: Color3)
	LedChain.add(target, color)
end

function Ui.clearLeds(target: GuiObject)
	LedChain.remove(target)
end

local function panelFill(accent: Color3): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, accent:Lerp(COLORS.background, 0.45)),
		ColorSequenceKeypoint.new(0.35, accent:Lerp(COLORS.background, 0.75)),
		ColorSequenceKeypoint.new(1, accent:Lerp(COLORS.background, 0.88)),
	})
end

local function paint(target: GuiObject, color: Color3)
	local line = target:FindFirstChild("Neon")
	if line and line:IsA("UIStroke") then
		line.Color = color:Lerp(WHITE, 0.15)
	end
	local fill = target:FindFirstChild("PanelFill")
	if fill and fill:IsA("UIGradient") then
		fill.Color = panelFill(color)
	end
end

-- New neon colour for a panel, card or button. Buttons keep it when their fill changes.
function Ui.setAccent(target: GuiObject, color: Color3)
	target:SetAttribute("Accent", color)
	paint(target, color)
end

-- Surface with a tint of the accent on top.
function Ui.panel(props: Props, accent: Color3): Frame
	local panel = Ui.new("Frame", {
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0,
	}, {
		Ui.corner(20),
		Ui.new("UIGradient", { Name = "PanelFill", Color = panelFill(accent), Rotation = 90 }),
	})
	Ui.neon(panel, accent)
	for key, value in props do
		if key ~= "Parent" then
			panel[key] = value
		end
	end
	panel.Parent = props.Parent
	return panel
end

-- Row in a list: like a panel, but calmer.
function Ui.card(props: Props, accent: Color3): Frame
	local card = Ui.panel(props, accent)
	card.BackgroundTransparency = 0
	local glow: any = card:FindFirstChild("Glow")
	if glow then
		glow.BlurRadius = UDim.new(0, 7)
		glow.Transparency = 0.62
		glow.Spread = UDim2.fromOffset(4, 4)
	end
	return card
end

-- Number like on a large LED display: pixel digits that glow in their colour.
function Ui.digits(maxSize: number, color: Color3, props: Props): TextLabel
	local label = Ui.label("0", maxSize, props)
	label.Font = Enum.Font.FredokaOne
	label.TextColor3 = color:Lerp(WHITE, 0.25)
	Ui.new("UIStroke", {
		Name = "DigitGlow",
		Color = color,
		Thickness = 2.5,
		Transparency = 0.72,
		Parent = label,
	})
	return label
end

local FLASH = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Short flash of an LED number, for example when it rises.
function Ui.flash(label: TextLabel, color: Color3)
	label.TextColor3 = WHITE
	TweenService:Create(label, FLASH, { TextColor3 = color:Lerp(WHITE, 0.25) }):Play()
	local glow = label:FindFirstChild("DigitGlow")
	if glow and glow:IsA("UIStroke") then
		glow.Thickness, glow.Transparency = 5, 0.3
		TweenService:Create(glow, FLASH, { Thickness = 2.5, Transparency = 0.72 }):Play()
	end
end

-- Lets a label vanish together with its outline.
function Ui.fadeText(label: TextLabel, info: TweenInfo)
	TweenService:Create(label, info, { TextTransparency = 1 }):Play()
	local rim = label:FindFirstChild("TextRim")
	if rim then
		TweenService:Create(rim, info, { Transparency = 1 }):Play()
	end
end

-- Row of LEDs that shows a share from 0 to 1. The returned function changes it.
function Ui.ledBar(
	cells: number,
	color: Color3,
	props: Props
): (share: number, color: Color3?) -> ()
	local track = Ui.new("Frame", {
		BackgroundColor3 = COLORS.dark,
	}, { Ui.corner(4) })
	for key, value in props do
		if key ~= "Parent" then
			track[key] = value
		end
	end
	local lamps: { Frame } = {}
	for index = 1, cells do
		lamps[index] = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			BackgroundColor3 = color,
			Position = UDim2.new((index - 1) / cells, 2, 0.5, 0),
			Size = UDim2.new(1 / cells, -3, 1, -4),
			Parent = track,
		}, { Ui.corner(2) })
	end
	track.Parent = props.Parent
	local lit = color
	return function(share: number, newColor: Color3?)
		lit = newColor or lit
		for index, lamp in lamps do
			-- The last lamp glows weaker when it is only partly reached.
			local power = math.clamp(share * cells - index + 1, 0, 1)
			lamp.BackgroundColor3 = lit:Lerp(WHITE, 0.3 * power * index / cells)
			lamp.BackgroundTransparency = if power > 0 then 0.55 * (1 - power) else 0.84
		end
	end
end

local PRESS = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

-- Arcade button: bright fill, gloss on top, neon line and glow in its own colour.
-- Every button clicks, grows and lights up under the mouse and gives way when it is pressed.
-- With AutoButtonColor = false it stays a plain surface, e.g. for cards.
function Ui.button(text: string, color: Color3, props: Props, onActivated: (() -> ())?): TextButton
	local plain = props.AutoButtonColor == false
	local button: TextButton = Ui.new("TextButton", {
		BackgroundColor3 = color,
		AutoButtonColor = false,
		Font = Enum.Font.FredokaOne,
		Text = text,
		TextColor3 = COLORS.text,
		TextScaled = true,
		TextWrapped = true,
	}, {
		Ui.corner(16),
		Ui.new("UITextSizeConstraint", { MaxTextSize = 34, MinTextSize = 7 }),
	})
	local line: UIStroke? = nil
	if plain then
		Ui.stroke(color:Lerp(BLACK, 0.55), 3).Parent = button
	else
		line = Ui.neon(button, color, 3, 8)
		Ui.new("UIPadding", {
			PaddingLeft = UDim.new(0, 5),
			PaddingRight = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			Parent = button,
		})
		Ui.new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, WHITE),
				ColorSequenceKeypoint.new(0.84, Color3.fromRGB(238, 238, 244)),
				-- The lower edge is darker, like on a thick toy button.
				ColorSequenceKeypoint.new(0.86, Color3.fromRGB(160, 155, 190)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 145, 180)),
			}),
			Parent = button,
		})
		Ui.new("UIStroke", {
			Name = "TextRim",
			Color = COLORS.dark,
			Thickness = 2.4,
			Parent = button,
		})
		Ui.new("Frame", {
			Name = "Shine",
			BackgroundColor3 = WHITE,
			BackgroundTransparency = 0.45,
			Position = UDim2.fromOffset(1, 0),
			Size = UDim2.new(1, -2, 0.42, 0),
			ZIndex = 0,
			Parent = button,
		}, {
			Ui.corner(8),
			Ui.new("UIGradient", {
				Rotation = 90,
				Transparency = NumberSequence.new(0.1, 1),
			}),
		})
		local glow: any = button:FindFirstChild("Glow")
		button:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
			local accent = button:GetAttribute("Accent")
			paint(button, if typeof(accent) == "Color3" then accent else button.BackgroundColor3)
			glow.Enabled = button.BackgroundColor3 ~= COLORS.disabled
		end)
	end
	for key, value in props do
		if key ~= "Parent" then
			(button :: any)[key] = value
		end
	end
	if line then
		local scale: UIScale = Ui.new("UIScale", { Parent = button })
		local function react(to: number, thickness: number)
			return function()
				if button.Interactable or to == 1 then
					TweenService:Create(scale, PRESS, { Scale = to }):Play()
					TweenService:Create(line, PRESS, { Thickness = thickness }):Play()
				end
			end
		end
		button.MouseEnter:Connect(react(1.06, 5))
		button.MouseLeave:Connect(react(1, 3))
		button.MouseButton1Down:Connect(react(0.9, 6))
		button.MouseButton1Up:Connect(react(1, 3))
	end
	button.Activated:Connect(function()
		Sfx.play("click")
		if onActivated then
			onActivated()
		end
	end)
	button.Parent = props.Parent
	return button
end

function Ui.setButton(button: TextButton, enabled: boolean, text: string, color: Color3)
	button.Interactable = enabled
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
		ScrollBarThickness = 10,
		ScrollBarImageColor3 = COLORS.cyan,
	}, {
		Ui.new("UIListLayout", {
			Padding = UDim.new(0, 14),
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		-- Leaves room for the neon lines of the rows and the scroll bar.
		Ui.new("UIPadding", {
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 16),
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

-- Makes an element larger on large screens, where its size limit would leave it tiny.
function Ui.fitScreen(gui: ScreenGui, target: GuiObject, wanted: Vector2, most: number)
	local scale: UIScale = Ui.new("UIScale", { Parent = target })
	local function update()
		local room = gui.AbsoluteSize / wanted
		scale.Scale = math.clamp(math.min(room.X, room.Y), 1, most)
		target:SetAttribute("Scale", scale.Scale)
	end
	gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)
	update()
end

-- Scales an element up from slightly smaller; it must not contain another UIScale than that of
-- fitScreen.
function Ui.popIn(target: GuiObject, from: number)
	local scale = target:FindFirstChildOfClass("UIScale")
	if not scale then
		local created: UIScale = Ui.new("UIScale", {})
		created.Parent = target
		scale = created
	end
	local uiScale = scale :: UIScale
	local goal = target:GetAttribute("Scale")
	local full = if typeof(goal) == "number" then goal else 1
	uiScale.Scale = from * full
	TweenService:Create(uiScale, Ui.BOUNCY, { Scale = full }):Play()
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
