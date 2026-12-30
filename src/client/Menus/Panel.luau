--!strict
-- The frame that all menus share: title, close button and the area for the content.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

-- Lights up the button of the open menu. The shop has none: it only opens at the trader.
export type Tab = (active: boolean) -> ()
export type Menu = {
	frame: Frame,
	tab: Tab?,
	refresh: (Types.Snapshot) -> (),
	onOpen: (() -> ())?,
	onClose: (() -> ())?,
}
-- What a menu needs from the module that opens and closes all of them.
export type Host = {
	gui: ScreenGui,
	close: () -> (),
	refresh: () -> (), -- draws this menu again if it is open
}

local COLORS = Ui.COLORS
local SIDE = 172 -- pixels for the menu buttons

local Panel = {}

-- Returns the panel and the area below the title. `large` is for menus that show a lot.
function Panel.build(
	host: Host,
	title: string,
	accent: Color3,
	large: boolean?,
	icon: UiIcons.Kind?
): (Frame, Frame)
	local frame = Ui.panel({
		Name = title,
		Active = true, -- taps on the panel must not fire the stun gun
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false,
		Parent = host.gui,
	}, accent)
	local largest = if large then Vector2.new(920, 610) else Vector2.new(740, 560)
	Ui.sizeLimit(Vector2.zero, largest).Parent = frame
	Ui.fitScreen(host.gui, frame, largest * Vector2.new(1.3, 1.12), 1.7)
	Ui.onOrientation(host.gui, function(portrait)
		-- In landscape the menu buttons at the right edge stay free.
		local beside = UDim2.new(0.5, -SIDE / 2, 0.48, 0)
		if large then
			frame.Position = if portrait then UDim2.fromScale(0.5, 0.55) else beside
			frame.Size = if portrait
				then UDim2.fromScale(0.95, 0.82)
				else UDim2.new(1, -SIDE - 24, 0.94, 0)
		else
			frame.Position = if portrait then UDim2.fromScale(0.5, 0.58) else beside
			frame.Size = if portrait
				then UDim2.fromScale(0.94, 0.62)
				else UDim2.fromScale(0.68, 0.92)
		end
	end)

	-- Bright bar behind the title.
	Ui.new("Frame", {
		BackgroundColor3 = accent,
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -78, 0, 42),
		Parent = frame,
	}, {
		Ui.corner(15),
		Ui.new("UIGradient", {
			Color = ColorSequence.new(accent:Lerp(Color3.new(1, 1, 1), 0.3), accent),
			Rotation = 90,
		}),
	})
	Ui.label(title, 28, {
		Font = Enum.Font.FredokaOne,
		Position = UDim2.fromOffset(if icon then 64 else 18, 8),
		Size = UDim2.new(1, if icon then -148 else -102, 0, 38),
		Parent = frame,
	})
	if icon then
		-- A little larger than the bar.
		local socket = Ui.new("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(8, 0),
			Size = UDim2.fromOffset(52, 52),
			Parent = frame,
		})
		UiIcons.build(icon, socket)
	end
	Ui.button("X", COLORS.red, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -9, 0, 8),
		Size = UDim2.fromOffset(46, 44),
		Parent = frame,
	}, host.close)

	local content = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(12, 58),
		Size = UDim2.new(1, -24, 1, -70),
		Parent = frame,
	})
	return frame, content
end

return Panel
