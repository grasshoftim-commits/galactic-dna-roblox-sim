--!strict
-- The corner at the bottom right: which event is running and for how long, or when the next one is.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

local COLORS = Ui.COLORS
local WIDTH, LOW, HIGH = 236, 58, 76 -- of the panel, without and with an event
local MARGIN = 12
local SKIP_HEIGHT = 74 -- during a flight the corner belongs to the hint how to skip it
local SMALL_SCREEN = 500 -- up to this height the jump button is a small one
local JUMP_SMALL, JUMP_LARGE = 98, 182 -- space the jump button needs at the right edge
local HOTBAR = 74 -- in portrait the gun lies in the middle below
local SOON = 60 -- seconds before the event

local EventPanel = {}

local gui: ScreenGui
local panel: Frame
local title: TextLabel
local clock: TextLabel
local effect: TextLabel
local shown: string? = nil

local function place(running: boolean, flying: boolean)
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
	panel.Position = UDim2.new(1, -right, 1, -bottom)
	panel.Size = UDim2.fromOffset(WIDTH, if running then HIGH else LOW)
end

local function update()
	local snapshot = ClientState.get()
	local started, left = ClientState.ufoEvent()
	panel.Visible = snapshot ~= nil and left > 0
	if not snapshot or left <= 0 then
		return
	end
	local seconds = math.floor(left)
	place(started ~= nil, snapshot.location == "Flying")
	clock.Text = string.format("%d:%02d", seconds // 60, seconds % 60)
	local state = if started then "Running" elseif left <= SOON then "Soon" else "Waiting"
	if state == shown then
		return
	end
	shown = state
	title.Text = if started then "UFO-EVENT LÄUFT! NOCH" else "NÄCHSTES UFO-EVENT IN"
	effect.Visible = started ~= nil
	local lively = state ~= "Waiting"
	Ui.setAccent(panel, if lively then Config.UFO_COLOR else COLORS.sky)
	clock.TextColor3 = if lively then Config.UFO_COLOR:Lerp(COLORS.text, 0.3) else COLORS.text
	if lively then
		Ui.leds(panel, Config.UFO_COLOR)
		Ui.popIn(panel, 0.7)
	else
		Ui.clearLeds(panel)
	end
end

function EventPanel.init()
	gui = Ui.screen("Events", 9)
	panel = Ui.panel({
		Name = "Event",
		AnchorPoint = Vector2.new(1, 1),
		Visible = false,
		Parent = gui,
	}, COLORS.sky)
	local socket = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(50, 50),
		Parent = panel,
	})
	UiIcons.build("Ufo", socket)
	title = Ui.label("", 13, {
		Position = UDim2.fromOffset(66, 6),
		Size = UDim2.new(1, -76, 0, 17),
		TextColor3 = COLORS.muted,
		Parent = panel,
	})
	clock = Ui.label("", 26, {
		Position = UDim2.fromOffset(66, 23),
		Size = UDim2.new(1, -76, 0, 30),
		Parent = panel,
	})
	local every = math.round(1 / Config.UFO_SPAWN_CHANCE)
	effect = Ui.label(`Jede {every}. Kreatur bringt x{Config.UFO_MULTIPLIER} Geld`, 12, {
		Position = UDim2.fromOffset(66, 54),
		Size = UDim2.new(1, -76, 0, 16),
		TextColor3 = COLORS.gold,
		Visible = false,
		Parent = panel,
	})
end

function EventPanel.start()
	while true do
		update()
		task.wait(0.2)
	end
end

return EventPanel
