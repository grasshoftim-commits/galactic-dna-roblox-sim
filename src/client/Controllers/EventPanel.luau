--!strict
-- One small line at the bottom right: how long the UFO event still runs, or when the next one comes.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

local COLORS = Ui.COLORS
local WIDTH, HEIGHT = 200, 20
local ICON, ICON_GAP = 30, 6
local MARGIN = 14
local SKIP_HEIGHT = 74 -- during a flight the corner belongs to the hint how to skip it
local SMALL_SCREEN = 500 -- up to this height the jump button is a small one
local JUMP_SMALL, JUMP_LARGE = 98, 182 -- space the jump button needs at the right edge
local HOTBAR = 74 -- in portrait the gun lies in the middle below

local EventPanel = {}

local gui: ScreenGui
local line: TextLabel
local icon: Frame -- a small UFO in front of the text
local wasRunning = false

local function place(flying: boolean)
	local screen = gui.AbsoluteSize
	local right, bottom = MARGIN, MARGIN
	if UserInputService.PreferredInput == Enum.PreferredInput.Touch then
		local small = math.min(screen.X, screen.Y) <= SMALL_SCREEN
		right = if small then JUMP_SMALL else JUMP_LARGE
		if screen.X < screen.Y then
			bottom += HOTBAR
		end
	end
	if flying then
		bottom += SKIP_HEIGHT
	end
	line.Position = UDim2.new(1, -right, 1, -bottom)
end

local function update()
	local snapshot = ClientState.get()
	local started, left = ClientState.ufoEvent()
	-- The controls of the treadmill need the lower part of the screen.
	line.Visible = snapshot ~= nil and left > 0 and snapshot.trainingSince == nil
	if not snapshot or not line.Visible then
		return
	end
	place(snapshot.location == "Flying")
	local seconds = math.floor(left)
	local clock = string.format("%d:%02d", seconds // 60, seconds % 60)
	local running = started ~= nil
	line.Text = if running then `UFO-Event läuft: {clock}` else `UFO-Event in {clock}`
	icon.Position = UDim2.new(1, -line.TextBounds.X - ICON_GAP, 0.5, 0)
	if running ~= wasRunning then
		wasRunning = running
		line.TextColor3 = if running then Config.UFO_COLOR:Lerp(COLORS.text, 0.3) else COLORS.text
	end
end

function EventPanel.init()
	gui = Ui.screen("Events", 9)
	line = Ui.label("", 14, {
		Name = "Event",
		AnchorPoint = Vector2.new(1, 1),
		Size = UDim2.fromOffset(WIDTH, HEIGHT),
		TextXAlignment = Enum.TextXAlignment.Right,
		Visible = false,
		Parent = gui,
	})
	icon = Ui.new("Frame", {
		Name = "Icon",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(ICON, ICON),
		Parent = line,
	})
	UiIcons.build("Ufo", icon)
end

function EventPanel.start()
	while true do
		update()
		task.wait(0.2)
	end
end

return EventPanel
