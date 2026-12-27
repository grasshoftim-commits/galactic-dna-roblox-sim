--!strict
-- Everything flat on the news monitor: sky, logo, clock, headline, spoken line and the red bar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local NewsStories = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("NewsStories"))
local Ui = require(script.Parent.Parent.Ui)

export type Screen = {
	gui: SurfaceGui,
	view: ViewportFrame,
	camera: Camera,
	setStory: (story: NewsStories.Story, number: number) -> (),
	setSky: (sky: { Color3 }) -> (),
	setLine: (text: string) -> (),
	setIntro: (time: number) -> (), -- seconds since the story started
	moveTicker: (time: number) -> (),
	setClock: () -> (),
	setNear: (near: boolean) -> (), -- shows the pixels of the LED wall
	setFlash: (share: number) -> (),
}

local Screen = {}

local WIDTH, HEIGHT = 1280, 720
local TICKER_SPEED = 150 -- pixels per second
local BAR = 92 -- height of the red bar
local PIXEL = 10 -- size of one LED

local rgb = Color3.fromRGB
local RED, DEEP_RED = rgb(225, 16, 44), rgb(130, 0, 26)
local NAVY, BLUE = rgb(8, 18, 62), rgb(22, 66, 190)
local WHITE, CYAN, GOLD = Color3.new(1, 1, 1), rgb(80, 230, 255), rgb(255, 215, 70)
local BOLD, HEAVY = Enum.Font.GothamBold, Enum.Font.GothamBlack
local LEFT, CENTER = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center

local function box(
	parent: Instance,
	x: number,
	y: number,
	width: number,
	height: number,
	color: Color3,
	layer: number,
	other: Color3? -- turns it into a gradient from left to right
): Frame
	local frame = Ui.new("Frame", {
		Position = UDim2.fromOffset(x, y),
		Size = UDim2.fromOffset(width, height),
		BackgroundColor3 = if other then WHITE else color,
		ZIndex = layer,
		Parent = parent,
	})
	if other then
		Ui.new("UIGradient", { Color = ColorSequence.new(color, other), Parent = frame })
	end
	return frame
end

local function label(
	parent: Instance,
	place: { number }, -- x, y, width, height
	text: string,
	size: number,
	color: Color3,
	layer: number,
	font: Enum.Font,
	align: Enum.TextXAlignment?
): TextLabel
	return Ui.new("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(place[1], place[2]),
		Size = UDim2.fromOffset(place[3], place[4]),
		Font = font,
		Text = text,
		TextSize = size,
		TextColor3 = color,
		TextXAlignment = align or LEFT,
		ZIndex = layer,
		Parent = parent,
	})
end

-- Shrinks long texts instead of cutting them off.
local function fit(target: TextLabel, largest: number)
	target.TextScaled = true
	Ui.new("UITextSizeConstraint", { MaxTextSize = largest, MinTextSize = 12, Parent = target })
end

function Screen.new(part: BasePart, parent: Instance): Screen
	local gui: SurfaceGui = Ui.new("SurfaceGui", {
		Name = "News",
		Adornee = part,
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.FixedSize,
		CanvasSize = Vector2.new(WIDTH, HEIGHT),
		LightInfluence = 0,
		Brightness = 1.1,
		MaxDistance = 0,
		ClipsDescendants = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	local sky = box(gui, 0, 0, WIDTH, HEIGHT, WHITE, 0)
	local skyColors: UIGradient = Ui.new("UIGradient", { Rotation = 90, Parent = sky })
	local view: ViewportFrame = Ui.new("ViewportFrame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Ambient = rgb(140, 140, 165),
		LightColor = rgb(255, 250, 240),
		LightDirection = Vector3.new(-0.6, -1, -0.9),
		ZIndex = 1,
		Parent = gui,
	})
	local camera = Instance.new("Camera")
	camera.FieldOfView = 40
	camera.Parent = view
	view.CurrentCamera = camera
	local flash = box(gui, 0, 0, WIDTH, HEIGHT, rgb(225, 250, 255), 2)
	flash.BackgroundTransparency = 1

	-- Top left: live sign and place. Top right: logo of the show and the time.
	local live = box(gui, 24, 22, 118, 46, RED, 5)
	Ui.corner(8).Parent = live
	local dot = box(live, 12, 15, 16, 16, WHITE, 6)
	Ui.round().Parent = dot
	label(live, { 36, 0, 80, 46 }, "LIVE", 30, WHITE, 6, HEAVY)
	local placePlate = box(gui, 150, 22, 340, 46, NAVY, 5)
	placePlate.BackgroundTransparency = 0.1
	Ui.corner(8).Parent = placePlate
	local place = label(placePlate, { 16, 6, 310, 34 }, "", 28, WHITE, 6, BOLD)
	fit(place, 28)

	local logo = box(gui, 800, 18, 456, 66, NAVY, 5, BLUE)
	Ui.corner(12).Parent = logo
	Ui.stroke(CYAN, 3).Parent = logo
	local planet = box(logo, 16, 13, 40, 40, CYAN, 6)
	Ui.round().Parent = planet
	local orbit = box(logo, 4, 28, 64, 9, GOLD, 7)
	orbit.Rotation = -22
	Ui.round().Parent = orbit
	label(logo, { 80, 0, 250, 66 }, NewsStories.SHOW, 30, WHITE, 6, HEAVY)
	local clock = label(logo, { 344, 0, 104, 66 }, "", 30, GOLD, 6, Enum.Font.Arcade, CENTER)

	-- Lower third.
	local bottom = HEIGHT - BAR
	local lower = box(gui, 0, bottom - 186, WIDTH, 186, NAVY, 4)
	lower.BackgroundTransparency = 1
	local name = box(lower, 24, 0, 400, 42, BLUE, 5)
	label(name, { 14, 0, 210, 42 }, NewsStories.REPORTER, 27, WHITE, 6, HEAVY)
	label(name, { 226, 0, 170, 42 }, "vor Ort", 25, CYAN, 6, BOLD)
	box(lower, 0, 42, 14, 144, RED, 6)
	box(lower, 14, 42, WIDTH - 14, 72, WHITE, 5, rgb(205, 222, 255))
	local headline = label(lower, { 34, 46, WIDTH - 60, 64 }, "", 54, NAVY, 6, HEAVY)
	fit(headline, 54)
	local speech = box(lower, 14, 114, WIDTH - 14, 72, NAVY, 5, rgb(18, 44, 130))
	local line = label(speech, { 20, 6, WIDTH - 54, 60 }, "", 32, WHITE, 6, BOLD)
	fit(line, 32)

	-- The red bar with the running text.
	local bar = box(gui, 0, bottom, WIDTH, BAR, RED, 8)
	Ui.new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(RED, DEEP_RED),
		Parent = bar,
	})
	bar.BackgroundColor3 = WHITE
	bar.ClipsDescendants = true
	box(bar, 0, 0, WIDTH, 5, rgb(255, 130, 140), 9)
	local tickers: { TextLabel } = {}
	for _ = 1, 2 do
		table.insert(tickers, label(bar, { 0, 4, 100, BAR - 4 }, "", 50, WHITE, 9, HEAVY))
	end
	local sign = box(bar, 0, 0, 356, BAR, WHITE, 10)
	label(sign, { 0, 8, 356, 44 }, "BREAKING", 48, RED, 11, HEAVY, CENTER)
	local news = box(sign, 14, 52, 328, 32, RED, 11)
	label(news, { 0, 0, 328, 32 }, "N E W S", 29, WHITE, 12, HEAVY, CENTER)

	-- Opening: titles on bars that sweep over the picture.
	local intro = box(gui, 0, 0, WIDTH, bottom, NAVY, 7)
	intro.BackgroundTransparency = 1
	intro.ClipsDescendants = true
	local sweep = box(intro, 0, 96, 900, 126, RED, 7, DEEP_RED)
	label(sweep, { 0, 0, 860, 126 }, NewsStories.SHOW, 100, WHITE, 8, HEAVY, CENTER)
	local second = box(intro, 0, 228, 900, 56, NAVY, 7, BLUE)
	label(
		second,
		{ 0, 0, 860, 56 },
		"Nachrichten aus dem ganzen Weltall",
		36,
		WHITE,
		8,
		BOLD,
		CENTER
	)
	local topic = box(intro, 0, 484, WIDTH, 114, WHITE, 7, rgb(205, 222, 255))
	label(topic, { 40, 6, 600, 34 }, "UNSER THEMA", 28, RED, 8, HEAVY)
	local theme = label(topic, { 40, 40, WIDTH - 80, 66 }, "", 60, NAVY, 8, HEAVY)
	fit(theme, 60)

	-- Dark joints between the LEDs.
	local pixels = box(gui, 0, 0, WIDTH, HEIGHT, NAVY, 20)
	pixels.BackgroundTransparency = 1
	pixels.Visible = false
	for x = PIXEL, WIDTH - 1, PIXEL do
		box(pixels, x, 0, 1, HEIGHT, Color3.new(), 20).BackgroundTransparency = 0.84
	end
	for y = PIXEL, HEIGHT - 1, PIXEL do
		box(pixels, 0, y, WIDTH, 1, Color3.new(), 20).BackgroundTransparency = 0.84
	end

	gui.Parent = parent
	local tickerWidth = WIDTH
	return {
		gui = gui,
		view = view,
		camera = camera,
		setStory = function(story, number)
			headline.Text = story.headline
			theme.Text = story.headline
			place.Text = story.place
			local text = NewsStories.tickerText(story, number) .. "   +++   "
			for _, ticker in tickers do
				ticker.Text = text
			end
			-- Wide enough for the text, so that the second copy follows without a gap.
			tickerWidth = math.max(tickers[1].TextBounds.X, WIDTH)
			for _, ticker in tickers do
				ticker.Size = UDim2.fromOffset(tickerWidth, BAR - 4)
			end
		end,
		setSky = function(colors)
			skyColors.Color = ColorSequence.new(colors[1], colors[2])
		end,
		setLine = function(text)
			line.Text = text
		end,
		setIntro = function(time)
			local left = NewsStories.INTRO_SECONDS - time
			intro.Visible = left > 0
			lower.Visible = left <= 0
			if left > 0 then
				local function slide(from: number): number
					local come = 1 - math.clamp((time - from) / 0.6, 0, 1)
					local go = math.clamp(1 - left / 0.5, 0, 1)
					return come ^ 3 + go ^ 3
				end
				sweep.Position = UDim2.fromOffset(380 + slide(0.3) * 950, 96)
				second.Position = UDim2.fromOffset(380 + slide(0.7) * 950, 228)
				topic.Position = UDim2.fromOffset(0, 514 + slide(1.8) * 150)
			end
			dot.Visible = time % 1 < 0.6
		end,
		moveTicker = function(time)
			-- The bounds are only right after the text was laid out once.
			local wanted = math.max(tickers[1].TextBounds.X, WIDTH)
			if wanted ~= tickerWidth then
				tickerWidth = wanted
				for _, ticker in tickers do
					ticker.Size = UDim2.fromOffset(tickerWidth, BAR - 4)
				end
			end
			local x = -(time * TICKER_SPEED % tickerWidth)
			for index, ticker in tickers do
				ticker.Position = UDim2.fromOffset(x + (index - 1) * tickerWidth, 4)
			end
		end,
		setClock = function()
			clock.Text = os.date("%H:%M") :: string
		end,
		setNear = function(near)
			pixels.Visible = near
		end,
		setFlash = function(share)
			flash.BackgroundTransparency = 1 - math.clamp(share, 0, 1) * 0.75
		end,
	}
end

return Screen
