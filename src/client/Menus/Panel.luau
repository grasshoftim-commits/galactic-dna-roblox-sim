--!strict
-- The frame that all menus share: title, close button and the area for the content.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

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

local Panel = {}

-- Returns the panel and the area below the title. `large` is for menus that show a lot.
function Panel.build(host: Host, title: string, accent: Color3, large: boolean?): (Frame, Frame)
	local frame = Ui.panel({
		Name = title,
		Active = true, -- taps on the panel must not fire the stun gun
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false,
		Parent = host.gui,
	}, accent)
	Ui.sizeLimit(Vector2.zero, if large then Vector2.new(920, 610) else Vector2.new(740, 560)).Parent =
		frame
	Ui.onOrientation(host.gui, function(portrait)
		if large then
			frame.Position =
				UDim2.fromScale(if portrait then 0.5 else 0.42, if portrait then 0.55 else 0.48)
			frame.Size = if portrait
				then UDim2.fromScale(0.95, 0.82)
				else UDim2.fromScale(0.77, 0.94)
		else
			frame.Position =
				UDim2.fromScale(if portrait then 0.5 else 0.46, if portrait then 0.58 else 0.48)
			frame.Size = if portrait
				then UDim2.fromScale(0.94, 0.62)
				else UDim2.fromScale(0.68, 0.92)
		end
	end)

	Ui.leds(frame, accent)
	-- Glowing strip behind the title that fades out to the right.
	Ui.new("Frame", {
		BackgroundColor3 = accent,
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -66, 0, 42),
		Parent = frame,
	}, {
		Ui.corner(9),
		Ui.new("UIGradient", { Transparency = NumberSequence.new(0.35, 1) }),
	})
	local heading = Ui.label(title, 26, {
		Font = Enum.Font.GothamBlack,
		Position = UDim2.fromOffset(18, 11),
		Size = UDim2.new(1, -90, 0, 32),
		Parent = frame,
	})
	Ui.new("UIStroke", { Color = COLORS.dark, Thickness = 2, Parent = heading })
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
