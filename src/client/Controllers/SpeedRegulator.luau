--!strict
-- The throttle below the money: a lever over glowing cells that says how much of the own speed is
-- used, so that nobody shoots past everything on the weaker planets. The server has the last word.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Net = require(Shared.Net)
local Research = require(Shared.Research)
local Types = require(Shared.Types)

local ClientState = require(script.Parent.Parent.ClientState)
local Ui = require(script.Parent.Parent.Ui)

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local STEPS = 10
local SEND_INTERVAL = 0.12

local SpeedRegulator = {}

local track: TextButton
local knob: Frame
local knobStroke: UIStroke
local cells: { Frame } = {}
local number: TextLabel
local note: TextLabel

local pace = 1
local dragging = false
local sentAt, sentPace = 0, 1

-- From calm green over yellow to red.
local function heat(share: number): Color3
	return Color3.fromHSV(0.38 * (1 - share), 0.85, 1)
end

local function render()
	local color = heat((pace - Config.PACE_MIN) / (1 - Config.PACE_MIN))
	for index, cell in cells do
		local lit = index / STEPS <= pace + 0.001
		cell.BackgroundColor3 = heat((index - 1) / (STEPS - 1))
		cell.BackgroundTransparency = if lit then 0.12 else 0.82
	end
	knob.Position = UDim2.fromScale((pace * STEPS - 0.5) / STEPS, 0.5)
	knobStroke.Color = color
	number.TextColor3 = color:Lerp(WHITE, 0.25)
	local snapshot = ClientState.get()
	if not snapshot then
		return
	end
	local own = Balance.walkSpeed(snapshot.speed, Research.speed(snapshot.research))
	local lobby = snapshot.location == "Lab"
	local free = Balance.limitSpeed(own, pace, false)
	number.Text = tostring(math.round(Balance.limitSpeed(own, pace, lobby)))
	note.Text = if lobby and free > Config.LOBBY_SPEED_MAX
		then `LOBBY-LIMIT {Config.LOBBY_SPEED_MAX}`
		else `REGLER {math.round(pace * 100)} %`
	note.TextColor3 = if lobby and free > Config.LOBBY_SPEED_MAX then COLORS.gold else COLORS.muted
end

local function send()
	if sentPace ~= pace and os.clock() - sentAt >= SEND_INTERVAL then
		sentPace, sentAt = pace, os.clock()
		Net.event("SetPace"):FireServer(pace)
	end
end

local function drag(x: number)
	local share = (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1)
	local wanted = math.clamp(math.ceil(share * STEPS) / STEPS, Config.PACE_MIN, 1)
	if wanted ~= pace then
		pace = wanted
		render()
	end
	send()
end

function SpeedRegulator.init()
	local gui = Ui.screen("SpeedRegulator", 11)
	local holder = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(0.22, 0, 0, 52),
		Parent = gui,
	}, { Ui.sizeLimit(Vector2.new(166, 52), Vector2.new(250, 52)) })
	Ui.pinLeft(holder, 164)
	-- The music button sits in front of it.
	local panel = Ui.panel({
		Active = true, -- taps must not fire the stun gun
		Position = UDim2.fromOffset(56, 0),
		Size = UDim2.new(1, -56, 1, 0),
		Parent = holder,
	}, COLORS.green)
	note = Ui.label("REGLER", 10, {
		Position = UDim2.fromOffset(10, 5),
		Size = UDim2.new(0.66, -10, 0, 11),
		Parent = panel,
	})
	number = Ui.digits(20, COLORS.green, {
		Position = UDim2.new(0.66, 0, 0, 2),
		Size = UDim2.new(0.34, -9, 0, 18),
		TextXAlignment = Enum.TextXAlignment.Right,
		Parent = panel,
	})
	-- Taller than it looks, for thumbs.
	track = Ui.new("TextButton", {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(9, 16),
		Size = UDim2.new(1, -18, 1, -14),
		Text = "",
		Parent = panel,
	})
	local groove = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = Color3.fromRGB(4, 5, 14),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(1, 0, 0, 20),
		Parent = track,
	}, { Ui.corner(7), Ui.stroke(COLORS.raised, 1.5) })
	for index = 1, STEPS do
		-- The cells grow like the bars of an engine display.
		cells[index] = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new((index - 0.5) / STEPS, 0, 1, -3),
			Size = UDim2.new(1 / STEPS, -3, 0.3 + 0.045 * index, 0),
			Parent = groove,
		}, { Ui.corner(2) })
	end
	knobStroke = Ui.stroke(COLORS.green, 2.5)
	knob = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		Size = UDim2.fromOffset(13, 28),
		ZIndex = 3,
		Parent = track,
	}, {
		Ui.corner(5),
		knobStroke,
		Ui.new("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new(Color3.fromRGB(250, 252, 255), Color3.fromRGB(120, 128, 165)),
		}),
	})
	for _, x in { 0.36, 0.64 } do -- grip
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(70, 76, 110),
			Position = UDim2.fromScale(x, 0.5),
			Size = UDim2.new(0, 1, 0.45, 0),
			ZIndex = 4,
			Parent = knob,
		})
	end
	render()

	local function presses(input: InputObject): boolean
		return input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
	end
	local finger: InputObject? = nil
	track.InputBegan:Connect(function(input)
		if presses(input) then
			dragging, finger = true, input
			drag(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		local moves = input.UserInputType == Enum.UserInputType.MouseMovement or input == finger
		if dragging and moves then
			drag(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if dragging and (input == finger or input.UserInputType ~= Enum.UserInputType.Touch) then
			if presses(input) then
				dragging, finger = false, nil
			end
		end
	end)
end

function SpeedRegulator.start()
	ClientState.observe(function(snapshot: Types.Snapshot)
		-- While the lever is still, the server decides where it stands.
		if not dragging and pace == sentPace and os.clock() - sentAt > 1 then
			pace, sentPace = snapshot.pace, snapshot.pace
		end
		render()
	end)
	while true do
		task.wait(SEND_INTERVAL)
		send() -- the last position of a fast movement
	end
end

return SpeedRegulator
