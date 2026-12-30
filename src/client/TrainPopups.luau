--!strict
-- The words that pop up on the treadmill. Gains hop up at the sides, PERFEKT bounces in letter by
-- letter with stars and gets wilder with every hit in a row, DANEBEN shakes and falls to pieces.
-- All labels come from one pool, and the loop only runs while something is on the screen.

local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")

local Ui = require(script.Parent.Ui)

type Sprite = {
	label: TextLabel,
	rim: UIStroke,
	fill: UIGradient,
	scale: UIScale,
	square: boolean, -- a little block instead of letters
	verdict: boolean,
	born: number,
	life: number,
	step: (sprite: Sprite, age: number) -> (),
}
type Palette = { Color3 } -- top and bottom

local FONT = Enum.Font.FredokaOne
local WHITE = Color3.new(1, 1, 1)
local MAX_SPRITES = 90
local RAINBOW_FROM = 5 -- hits in a row

local GAINS: { Palette } = {
	{ Color3.fromRGB(225, 255, 255), Color3.fromRGB(45, 215, 255) },
	{ Color3.fromRGB(215, 240, 255), Color3.fromRGB(70, 150, 255) },
	{ Color3.fromRGB(220, 255, 235), Color3.fromRGB(35, 230, 190) },
}
local HITS: { Palette } = {
	{ Color3.fromRGB(225, 255, 170), Color3.fromRGB(25, 215, 95) },
	{ Color3.fromRGB(215, 255, 255), Color3.fromRGB(30, 190, 255) },
	{ Color3.fromRGB(255, 250, 170), Color3.fromRGB(255, 180, 20) },
	{ Color3.fromRGB(255, 215, 130), Color3.fromRGB(255, 70, 150) },
}
local GOLD: Palette = { Color3.fromRGB(255, 252, 190), Color3.fromRGB(255, 195, 35) }
local MISS: Palette = { Color3.fromRGB(255, 165, 130), Color3.fromRGB(235, 30, 65) }

local TrainPopups = {}

local gui: ScreenGui
local floorY: () -> number -- upper edge of the controls below
local free: { Sprite } = {}
local live: { Sprite } = {}
local connection: RBXScriptConnection? = nil
local combo = 0
local side = 1
local widths: { [string]: number } = {}

local function between(low: number, high: number): number
	return low + math.random() * (high - low)
end

-- From 0 to 1 with a clear overshoot, like a spring.
local function spring(age: number): number
	return 1 - math.exp(-7 * age) * math.cos(15 * age)
end

local function widthOf(letter: string): number
	local known = widths[letter]
	if not known then
		known = TextService:GetTextSize(letter, 100, FONT, Vector2.new(1000, 1000)).X / 100
		widths[letter] = known
	end
	return known
end

local function setAlpha(sprite: Sprite, alpha: number)
	sprite.label.TextTransparency = alpha
	sprite.rim.Transparency = alpha
	sprite.label.BackgroundTransparency = if sprite.square then alpha else 1
end

local function release(index: number)
	local sprite = live[index]
	live[index] = live[#live]
	live[#live] = nil
	sprite.label.Visible = false
	table.insert(free, sprite)
end

local function update()
	local now = os.clock()
	for index = #live, 1, -1 do
		local sprite = live[index]
		local age = now - sprite.born
		if age >= sprite.life then
			release(index)
		elseif age >= 0 then
			sprite.step(sprite, age)
			sprite.label.Visible = true
		end
	end
	if #live == 0 and connection then
		connection:Disconnect()
		connection = nil
	end
end

local function create(): Sprite
	local rim = Ui.new("UIStroke", { Color = Ui.COLORS.dark })
	local fill = Ui.new("UIGradient", { Rotation = 90 })
	local scale = Ui.new("UIScale", {})
	local label = Ui.new("TextLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = WHITE,
		Font = FONT,
		TextColor3 = WHITE,
		Parent = gui,
	}, { rim, fill, scale })
	return {
		label = label,
		rim = rim,
		fill = fill,
		scale = scale,
		square = false,
		verdict = false,
		born = 0,
		life = 0,
		step = function() end,
	}
end

-- An empty text gives a little block. `delay` in seconds until it shows up.
local function spawn(
	text: string,
	size: number,
	colors: Palette,
	life: number,
	delay: number,
	step: (sprite: Sprite, age: number) -> ()
): Sprite?
	if #live >= MAX_SPRITES then
		return nil
	end
	local sprite = table.remove(free) or create()
	local label = sprite.label
	sprite.square = text == ""
	sprite.verdict = false
	sprite.born, sprite.life, sprite.step = os.clock() + delay, life, step
	label.Text = text
	label.TextSize = math.clamp(size, 8, 100)
	label.Size = if sprite.square
		then UDim2.fromOffset(size, size)
		else UDim2.fromOffset(size * math.max(1.2, utf8.len(text) or 1), size * 1.3)
	label.Rotation = 0
	label.Visible = false
	label.ZIndex = 2
	sprite.rim.Thickness = math.clamp(size * 0.07, 1, 5)
	sprite.scale.Scale = 1
	sprite.fill.Color = ColorSequence.new(colors[1], colors[2])
	setAlpha(sprite, 0)
	table.insert(live, sprite)
	if not connection then
		connection = RunService.PreRender:Connect(update)
	end
	return sprite
end

-- Stars or blocks that fly apart and fall down again.
local function burst(
	text: string,
	count: number,
	x: number,
	y: number,
	size: number,
	speed: number,
	palettes: { Palette }
)
	if GuiService.ReducedMotionEnabled then
		return
	end
	for index = 1, count do
		local angle = (index + math.random()) / count * math.pi * 2
		local fast = speed * between(0.6, 1.15)
		local vx, vy = math.cos(angle) * fast * 1.3, math.sin(angle) * fast - speed * 0.35
		local spin, life = between(-420, 420), between(0.6, 1.05)
		local sprite = spawn(
			text,
			size * between(0.6, 1.2),
			palettes[index % #palettes + 1],
			life,
			0,
			function(self, age)
				local slow = age * (1 - 0.3 * age / life)
				self.label.Position =
					UDim2.fromOffset(x + vx * slow, y + vy * slow + speed * 1.7 * age * age)
				self.label.Rotation = spin * age
				setAlpha(self, math.max(0, age / life * 2.5 - 1.5))
			end
		)
		if sprite then
			sprite.label.ZIndex = 1
		end
	end
end

local function lengthOf(word: string): number
	local length = 0
	for index = 1, #word do
		length += widthOf(word:sub(index, index))
	end
	return length
end

-- Calls back for every letter with its distance from the middle of the word.
local function letters(
	word: string,
	size: number,
	each: (letter: string, index: number, x: number) -> ()
)
	local x = -lengthOf(word) * size / 2
	for index = 1, #word do
		local letter = word:sub(index, index)
		local width = widthOf(letter) * size
		each(letter, index, x + width / 2)
		x += width
	end
end

-- Middle of the free room above the controls, and the size of a big word there.
local function stage(): (number, number, number)
	local screen, floor = gui.AbsoluteSize, floorY()
	local size = math.clamp(math.min(screen.X * 0.14, floor * 0.3), 30, 92)
	return screen.X / 2, floor, size
end

local function clearVerdict()
	for index = #live, 1, -1 do
		if live[index].verdict then
			release(index)
		end
	end
end

-- "+N" that hops up in turn on the left and on the right.
function TrainPopups.gain(text: string)
	local middle, floor, big = stage()
	side = -side
	local still = GuiService.ReducedMotionEnabled
	local size = big * between(0.68, 0.84)
	local x = middle + side * math.min(big * between(2.5, 3.3), middle - size * 1.4)
	local y = floor * 0.86
	local drift = side * big * between(0.1, 0.8)
	local tilt = if still then 0 else side * between(3, 13)
	local palette = GAINS[math.random(#GAINS)]
	local life = 1.5
	spawn(text, size, palette, life, 0, function(self, age)
		local along = age / life
		local rise = floor * 0.5 * (1 - (1 - along) ^ 2.4)
		self.label.Position = UDim2.fromOffset(x + drift * along, y - rise)
		self.label.Rotation = tilt * math.cos(age * 7) * (1 - along * 0.6)
		self.scale.Scale = math.max(0.05, spring(age)) * (1 - 0.25 * along)
		setAlpha(self, math.max(0, along * 3.4 - 2.4))
	end)
	burst("", 5, x, y - size * 0.3, size * 0.2, size * 3.2, GAINS)
end

function TrainPopups.perfect(text: string)
	clearVerdict()
	combo += 1
	local still = GuiService.ReducedMotionEnabled
	local middle, floor, size = stage()
	local wild = math.min(combo - 1, 6)
	local word = "PERFEKT" .. string.rep("!", math.min(combo, 3))
	size = math.min(size * (1 + wild * 0.07), middle * 1.75 / lengthOf(word), 100)
	local y = math.min(floor * 0.6, floor - size * 1.4) -- the line below needs its room
	local tilt = if still then 0 else between(-7, 7)
	local drift = if still then 0 else between(-0.35, 0.35) * size
	local turn = math.rad(tilt)
	local palette = HITS[math.min(combo, #HITS)]
	local life, leave = 1.8, 1.4
	letters(word, size, function(letter, index, offset)
		local delay = (index - 1) * 0.035
		local colors = palette
		if combo >= RAINBOW_FROM then
			local hue = (index / #word + combo * 0.13) % 1
			colors = { Color3.fromHSV(hue, 0.3, 1), Color3.fromHSV(hue, 0.85, 1) }
		end
		local sprite = spawn(letter, size, colors, life - delay, delay, function(self, age)
			local clock = age + delay
			local out = math.max(0, clock - leave) / (life - leave)
			local wave = if still
				then 0
				else math.sin(clock * 9 - index * 0.7) * size * (0.05 + wild * 0.012)
			local hop = math.exp(-5 * age) * size * 0.9
			self.label.Position = UDim2.fromOffset(
				middle + offset * math.cos(turn) + drift * clock,
				y + offset * math.sin(turn) + wave + hop - out * out * size * 1.3
			)
			self.label.Rotation = tilt
				+ (if still then 0 else math.sin(clock * 8 + index) * (3 + wild))
			self.scale.Scale = math.max(0.05, spring(age)) * (1 + out * 0.25)
			setAlpha(self, out)
		end)
		if sprite then
			sprite.verdict = true
		end
	end)

	local below = if combo > 1 then `{text}  ·  {combo} in Folge!` else text
	local line = spawn(below, size * 0.5, GOLD, life - 0.2, 0.2, function(self, age)
		local out = math.max(0, age + 0.2 - leave) / (life - leave)
		self.label.Position =
			UDim2.fromOffset(middle + drift * age, y + size * 0.98 - out * out * size * 0.8)
		self.label.Rotation = -tilt * 0.4
		local pulse = if still then 0 else math.sin(age * 10) * 0.04
		self.scale.Scale = math.max(0.05, spring(age)) + pulse
		setAlpha(self, out)
	end)
	if line then
		line.verdict = true
	end
	burst("★", 10 + wild * 2, middle, y, size * 0.45, size * 4.6, { GOLD, palette, HITS[2] })
end

function TrainPopups.miss()
	clearVerdict()
	combo = 0
	local still = GuiService.ReducedMotionEnabled
	local middle, floor, size = stage()
	size *= 0.92
	local y = floor * 0.6
	local life = 1.7
	letters("DANEBEN!", size, function(letter, _, offset)
		-- After the shaking every letter comes loose on its own.
		local loose = 0.55 + math.random() * 0.3
		local vx, spin = between(-1.2, 1.2) * size, between(-260, 260)
		local lean = if still then 0 else between(-9, 9)
		local sprite = spawn(letter, size, MISS, life, 0, function(self, age)
			local shake = if still
				then 0
				else math.sin(age * 58) * size * 0.16 * math.exp(-4.5 * age)
			local fall = if still then 0 else math.max(0, age - loose)
			self.label.Position = UDim2.fromOffset(
				middle + offset + shake + vx * fall,
				y - size * 1.6 * fall + size * 9 * fall * fall
			)
			self.label.Rotation = lean + spin * fall
			-- Slams onto the screen from the front.
			self.scale.Scale = 1 + 1.1 * math.max(0, 1 - age / 0.12)
			setAlpha(
				self,
				if still then math.max(0, age * 2 - 2.4) else math.clamp(fall * 2.4 - 0.7, 0, 1)
			)
		end)
		if sprite then
			sprite.verdict = true
		end
	end)
	burst(
		"",
		9,
		middle,
		y + size * 0.3,
		size * 0.22,
		size * 3.4,
		{ MISS, { MISS[2], Ui.COLORS.dark } }
	)
end

-- Leaving the treadmill ends the row of hits.
function TrainPopups.reset()
	combo = 0
end

function TrainPopups.init(floor: () -> number)
	gui = Ui.screen("TrainingShouts", 19)
	floorY = floor
end

return TrainPopups
