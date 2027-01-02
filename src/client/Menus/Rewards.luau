--!strict
-- The gifts: one page for the time in the game, one for every day. Amounts are previews; the server
-- works them out again when a gift is taken.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Fancy = require(script.Parent.Parent.Fancy)
local MutationLogic = require(Shared.Util.MutationLogic)
local Net = require(Shared.Net)
local Panel = require(script.Parent.Panel)
local Picture = require(script.Parent.Picture)
local Gifts = require(Shared.Rewards)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)
local UiIcons = require(script.Parent.Parent.UiIcons)

type Snapshot = Types.Snapshot
type Kind = "Play" | "Day"
type State = "Taken" | "Open" | "Closed"
type Card = {
	tile: Frame,
	color: Color3,
	reward: Gifts.Reward,
	hero: boolean, -- the best one of its page, four times as large
	name: TextLabel,
	note: TextLabel,
	button: TextButton,
	lights: CanvasGroup, -- rays and sparks behind the picture
	stage: Frame,
	tick: Frame,
	picture: Picture.Picture?,
	state: State?,
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local TABS = 54 -- pixels of the two buttons at the top
local GAP = 10
local LEAST_CARD = Vector2.new(100, 138) -- smaller ones cannot be read on a phone; then the page scrolls
local COLUMNS, HERO = 5, 2 -- the best gift takes two columns and two rows
local SECONDS_A_DAY = 86400
local KIND_COLORS: { [string]: Color3 } = {
	Money = Color3.fromRGB(255, 150, 10),
	Speed = Color3.fromRGB(20, 190, 90),
	Luck = Color3.fromRGB(140, 50, 255),
	Creature = Color3.fromRGB(20, 120, 255),
}
local OP_COLOR = Color3.fromRGB(235, 20, 110)
local TAKEN_COLOR = Color3.fromRGB(70, 84, 120)

local Rewards = {}

local function clock(seconds: number): string
	local left = math.max(math.ceil(seconds), 0)
	if left >= 3600 then
		return string.format("%d:%02d:%02d", left // 3600, left // 60 % 60, left % 60)
	end
	return string.format("%d:%02d", left // 60, left % 60)
end

local function timePlayed(snapshot: Snapshot): number
	return Workspace:GetServerTimeNow() - snapshot.visitSince
end

-- How many gifts can be taken right now, and the seconds until the next one of this visit.
function Rewards.waiting(snapshot: Snapshot): (number, number?)
	local count = 0
	local nearest: number? = nil
	local played = timePlayed(snapshot)
	for index, entry in Gifts.PLAY do
		if not snapshot.playTaken[index] then
			local left = entry.minutes * 60 - played
			if left <= 0 then
				count += 1
			else
				nearest = math.min(nearest or math.huge, left)
			end
		end
	end
	if snapshot.visit and snapshot.visit.dayOpen then
		count += 1
	end
	return count, nearest
end

Rewards.clock = clock

-- Name and small text below it.
local function describe(reward: Gifts.Reward, snapshot: Snapshot): (string, string)
	if reward.kind == "Money" then
		return `{Ui.money(Gifts.moneyOf(reward, snapshot.income))} $`, "Geld"
	elseif reward.kind == "Speed" then
		return `+{Ui.money(Gifts.speedOf(reward, snapshot.speed))}`, "Tempo"
	elseif reward.kind == "Luck" then
		return `{reward.count}x {Config.SUPER_NAME}`, "Garantiert ULTRA!"
	end
	local def = Creatures.get(Gifts.creatureOf(reward, snapshot.knownRocket))
	local extras = { Creatures.RARITY_NAMES[def.tier] }
	local trait, size = MutationLogic.traitInfo(reward.trait), MutationLogic.sizeInfo(reward.size)
	if trait then
		table.insert(extras, trait.name)
	end
	if size.scale > 1 then
		table.insert(extras, size.name)
	end
	return def.name, table.concat(extras, " · ")
end

-- How spectacular the light behind a picture is, from 1 to 4.
local function splendour(reward: Gifts.Reward, hero: boolean): number
	if hero then
		return 4
	elseif reward.kind == "Luck" then
		return 3
	elseif reward.kind == "Creature" then
		return if reward.trait ~= "None" then 3 else 2
	end
	return 1
end

-- The more money, the larger the heap.
local function iconOf(reward: Gifts.Reward): UiIcons.Kind
	if reward.kind == "Luck" then
		return "Clover"
	elseif reward.kind == "Money" then
		return if reward.seconds >= 180
			then "Hoard"
			elseif reward.seconds >= 60 then "Coins"
			else "Coin"
	end
	return "Speed"
end

local function buildCard(
	parent: Instance,
	heading: string,
	reward: Gifts.Reward,
	hero: boolean,
	onTake: () -> ()
): Card
	local color = if hero then OP_COLOR else KIND_COLORS[reward.kind]
	local wild = splendour(reward, hero)
	local tile = Ui.tile({ Parent = parent }, color)
	local lights = Fancy.window(tile, 14)
	lights.Size = UDim2.fromScale(1, 0.86)
	local glow = Fancy.light(lights, "glow", WHITE, 1.5)
	glow.Position = UDim2.fromScale(0.5, 0.48)
	glow.ImageTransparency = 0.35
	local rays = Fancy.rays(lights, color:Lerp(WHITE, 0.6), 2.1, 8 + wild * 7)
	rays.Position = glow.Position
	rays.ImageTransparency = 0.45 - wild * 0.08
	if wild >= 3 then
		local second = Fancy.rays(lights, COLORS.gold, 1.7, -22)
		second.Position = glow.Position
		second.ImageTransparency = 0.2
		Fancy.sparkles(lights, COLORS.gold, if hero then 12 else 4, if hero then 46 else 24)
	end

	local stage = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.96, 0.62),
		ZIndex = 2,
		Parent = tile,
	})
	local picture: Picture.Picture? = nil
	if reward.kind == "Creature" then
		picture = Picture.create({ Size = UDim2.fromScale(1, 1), Parent = stage })
	else
		UiIcons.build(iconOf(reward), stage)
	end
	local function label(text: string, size: number, y: number, height: number): TextLabel
		return Ui.tileLabel(text, if hero then size * 1.7 else size, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, y),
			Size = UDim2.new(1, -10, height, 0),
			TextXAlignment = CENTER,
			ZIndex = 4,
			Parent = tile,
		})
	end
	label(heading, 18, 0.02, if hero then 0.1 else 0.13)
	local name = label("", 24, 0.57, 0.14)
	local note = label("", 15, 0.7, 0.085)
	if reward.kind == "Luck" then
		Fancy.rainbow(name, 0.55)
		note.TextColor3 = COLORS.gold
	elseif hero then
		Fancy.rainbow(name, 0.5)
	elseif wild >= 2 then
		Fancy.shine(name, COLORS.gold)
	end
	if hero then
		-- Everything about the best gift shouts: letters, colours and a running border.
		local badge = Ui.tileLabel("OP!", 120, {
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(0.83, 0.25),
			Rotation = 14,
			Size = UDim2.fromScale(0.42, 0.24),
			TextXAlignment = CENTER,
			ZIndex = 6,
			Parent = tile,
		})
		local rim = badge:FindFirstChild("TextRim")
		if rim and rim:IsA("UIStroke") then
			rim.Thickness = 5
		end
		Fancy.rainbow(badge, 0.75)
		Fancy.breathe(badge, 0.13, 5, 9)
		local border = tile:FindFirstChild("Rim")
		if border and border:IsA("UIStroke") then
			border.Name = "RunningRim"
			border.Color, border.Thickness = WHITE, 5
			local run = Ui.new("UIGradient", { Parent = border })
			Fancy.animate(tile, function(time)
				run.Color = Fancy.rainbowAt(time * 1.4, 0.7)
				run.Rotation = time * 70 % 360
			end)
		end
	end
	local card: Card = {
		tile = tile,
		color = color,
		reward = reward,
		hero = hero,
		name = name,
		note = note,
		lights = lights,
		stage = stage,
		button = Ui.button("", COLORS.green, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.fromScale(0.5, 0.97),
			Size = UDim2.new(1, -14, if hero then 0.14 else 0.18, 0),
			ZIndex = 4,
			Parent = tile,
		}, onTake),
		tick = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = COLORS.green,
			Position = UDim2.fromScale(0.5, 0.34),
			Size = UDim2.fromScale(0.42, 0.42),
			SizeConstraint = Enum.SizeConstraint.RelativeYY,
			Visible = false,
			ZIndex = 7,
			Parent = tile,
		}, { Ui.round(), Ui.stroke(Color3.fromRGB(10, 96, 46), 4) }),
		picture = picture,
	}
	-- What can be taken jumps up and down.
	Fancy.animate(stage, function(time)
		local open = card.state == "Open"
		local jump = if open
			then math.abs(math.sin(time * 4.5)) * 0.05
			else math.sin(time * 1.6 + heading:len()) * 0.012
		stage.Position = UDim2.fromScale(0.5, 0.4 - jump)
	end)
	-- The tick is drawn with two bars, because a letter would look different on every device.
	for _, bar in
		{
			{ x = 0.36, y = 0.58, long = 0.3, turn = 45 },
			{ x = 0.58, y = 0.48, long = 0.52, turn = -52 },
		}
	do
		Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = WHITE,
			Position = UDim2.fromScale(bar.x, bar.y),
			Rotation = bar.turn,
			Size = UDim2.fromScale(bar.long, 0.14),
			ZIndex = 8,
			Parent = card.tick,
		}, { Ui.corner(4) })
	end
	return card
end

local function setState(card: Card, state: State, waitText: string)
	if state ~= card.state then
		card.state = state
		card.tick.Visible = state == "Taken"
		card.lights.Visible = state ~= "Taken"
		Ui.tintTile(card.tile, if state == "Taken" then TAKEN_COLOR else card.color)
	end
	if state == "Taken" then
		Ui.setButton(card.button, false, "Abgeholt", COLORS.green)
	elseif state == "Open" then
		Ui.setButton(card.button, true, "ABHOLEN!", COLORS.green)
	else
		Ui.setButton(card.button, false, waitText, COLORS.green)
	end
end

local function buildPage(content: Frame): ScrollingFrame
	return Ui.new("ScrollingFrame", {
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		Position = UDim2.fromOffset(0, TABS + 32),
		ScrollBarImageColor3 = COLORS.cyan,
		ScrollBarThickness = 8,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Size = UDim2.new(1, 0, 1, -TABS - 32),
		Parent = content,
	}, { Ui.padding(5) })
end

-- The best gift fills two columns and two rows at the top right; the others flow around it.
local function place(cards: { Card }, columns: number, cell: Vector2)
	local column, row = 0, 0
	for _, card in cards do
		local at, size: Vector2
		if card.hero then
			at, size = Vector2.new(columns - HERO, 0), cell * HERO + Vector2.one * GAP
		else
			if row < HERO and column >= columns - HERO then
				column, row = 0, row + 1
				-- Without any room beside it they begin below it.
				if columns == HERO then
					row = math.max(row, HERO)
				end
			end
			at, size = Vector2.new(column, row), cell
			column += 1
			if column >= columns then
				column, row = 0, row + 1
			end
		end
		local spot = at * (cell + Vector2.one * GAP)
		card.tile.Position = UDim2.fromOffset(spot.X, spot.Y)
		card.tile.Size = UDim2.fromOffset(size.X, size.Y)
	end
end

function Rewards.build(host: Panel.Host, tab: Panel.Tab): Panel.Menu
	local frame, content = Panel.build(host, "Belohnungen", COLORS.gold, true, "Gift")
	local shown: Kind = "Play"
	local pendingUntil = 0

	local function take(kind: Kind, index: number)
		-- One request per answer, so a double tap cannot ask twice.
		if os.clock() >= pendingUntil then
			pendingUntil = os.clock() + REQUEST_TIMEOUT
			Net.event("ClaimReward"):FireServer(kind, index)
		end
	end

	local buttons: { [Kind]: TextButton } = {}
	for index, entry in
		{
			{ kind = "Play" :: Kind, text = "⏱️ Spielzeit" },
			{ kind = "Day" :: Kind, text = "📅 Täglich" },
		}
	do
		buttons[entry.kind] = Ui.button(entry.text, COLORS.blue, {
			Position = UDim2.new((index - 1) * 0.5, 5, 0, 4),
			Size = UDim2.new(0.5, -10, 0, TABS - 8),
			Parent = content,
		}, function()
			shown = entry.kind
			host.refresh()
		end)
	end
	local hint = Ui.label("", 19, {
		Position = UDim2.fromOffset(6, TABS + 2),
		Size = UDim2.new(1, -12, 0, 26),
		TextColor3 = COLORS.muted,
		TextXAlignment = CENTER,
		Parent = content,
	})

	local pages: { [Kind]: ScrollingFrame } =
		{ Play = buildPage(content), Day = buildPage(content) }
	local cards: { [Kind]: { Card } } = { Play = {}, Day = {} }
	for index, entry in Gifts.PLAY do
		local minutes = if entry.minutes == 1 then "1 Minute" else `{entry.minutes} Minuten`
		cards.Play[index] = buildCard(
			pages.Play,
			minutes,
			entry.reward,
			index == #Gifts.PLAY,
			function()
				take("Play", index)
			end
		)
	end
	for index, reward in Gifts.DAYS do
		cards.Day[index] = buildCard(
			pages.Day,
			`Tag {index}`,
			reward,
			index == #Gifts.DAYS,
			function()
				take("Day", index)
			end
		)
	end

	local function arrange()
		for kind, list in pages do
			-- The whole panel is scaled up on large screens; the offsets are those before that.
			local scale = frame:FindFirstChildOfClass("UIScale")
			local size = list.AbsoluteSize / (if scale then scale.Scale else 1)
			if size.X < 10 then
				continue
			end
			local portrait = size.X < size.Y
			local room = size.X - 22
			local columns = if portrait then (if kind == "Day" then 2 else 3) else COLUMNS
			while columns > HERO and (room - GAP * (columns - 1)) / columns < LEAST_CARD.X do
				columns -= 1
			end
			local rows = math.ceil((#cards[kind] - 1 + HERO * HERO) / columns)
			local wide = (room - GAP * (columns - 1)) / columns
			local high = (size.Y - 14 - GAP * (rows - 1)) / rows
			high = math.max(LEAST_CARD.Y, math.min(high, wide * 1.5))
			place(cards[kind], columns, Vector2.new(wide, high))
		end
	end
	content:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	arrange()

	local known: Snapshot? = nil
	local function refresh(snapshot: Snapshot)
		if known and known ~= snapshot then
			pendingUntil = 0
		end
		known = snapshot
		for kind, page in pages do
			page.Visible = kind == shown
			buttons[kind].BackgroundColor3 = if kind == shown then COLORS.orange else COLORS.blue
			for _, card in cards[kind] do
				local name, note = describe(card.reward, snapshot)
				card.name.Text, card.note.Text = name, note
				local picture, reward = card.picture, card.reward
				if picture and reward.kind == "Creature" then
					local def = Creatures.get(Gifts.creatureOf(reward, snapshot.knownRocket))
					Picture.show(picture, if kind == shown then def else nil)
				end
			end
		end
		local played = timePlayed(snapshot)
		for index, card in cards.Play do
			local left = Gifts.PLAY[index].minutes * 60 - played
			setState(
				card,
				if snapshot.playTaken[index] then "Taken" elseif left <= 0 then "Open" else "Closed",
				`⏱️ {clock(left)}`
			)
		end
		local visit = snapshot.visit
		local nextDay = Gifts.nextDay(if visit then visit.daysTaken else 0)
		-- After the last gift the whole week stays ticked until the next day.
		local done = nextDay - 1
		if visit and not visit.dayOpen and nextDay == 1 and visit.daysTaken > 0 then
			done = #Gifts.DAYS
		end
		for index, card in cards.Day do
			local isNext = visit ~= nil and index == done % #Gifts.DAYS + 1
			setState(
				card,
				if index <= done
					then "Taken"
					elseif isNext and visit and visit.dayOpen then "Open"
					else "Closed",
				if isNext
					then `⏱️ {clock(
						SECONDS_A_DAY - Workspace:GetServerTimeNow() % SECONDS_A_DAY
					)}`
					else "🔒"
			)
		end
		if shown == "Play" then
			hint.Text = if snapshot.superLuck > 0
				then `⭐ {Config.SUPER_NAME} bereit: {snapshot.superLuck}x garantiert ein ULTRA beim Mixen!`
				else `Bleib im Spiel und hol dir alle 12 Geschenke! {Config.SUPER_NAME} = garantiert ULTRA!`
		else
			hint.Text = if not visit
				then "Die täglichen Geschenke laden noch ..."
				elseif visit.dayOpen then "Dein Geschenk für heute wartet!"
				else "Morgen gibt es das nächste Geschenk. Komm wieder!"
		end
	end

	return {
		frame = frame,
		tab = tab,
		refresh = refresh,
		onOpen = function()
			arrange()
			-- Opens where there is something to take.
			local snapshot = ClientState.get()
			if snapshot then
				local played = timePlayed(snapshot)
				local open = false
				for index, entry in Gifts.PLAY do
					open = open or (not snapshot.playTaken[index] and entry.minutes * 60 <= played)
				end
				shown = if not open
						and snapshot.visit
						and snapshot.visit.dayOpen
					then "Day"
					else "Play"
				host.refresh()
			end
		end,
		onClose = function()
			for _, list in cards do
				for _, card in list do
					if card.picture then
						Picture.show(card.picture, nil)
					end
				end
			end
		end,
	}
end

return Rewards
