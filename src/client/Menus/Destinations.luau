--!strict
-- Where to fly: a map of the galaxy. Every planet turns on its card, a dotted route leads from one
-- to the next, and a small rocket follows it to the farthest planet the own rocket can reach.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Creatures = require(Shared.Creatures)
local Globe = require(script.Parent.Parent.Space.Globe)
local Net = require(Shared.Net)
local Panel = require(script.Parent.Panel)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

type Snapshot = Types.Snapshot
type Stop = {
	planet: Planets.Planet,
	card: Frame,
	fill: UIGradient,
	line: UIStroke,
	stage: Frame,
	glow: Frame,
	picture: ViewportFrame,
	camera: Camera,
	lock: TextLabel,
	name: TextLabel,
	description: TextLabel,
	danger: TextLabel,
	rarity: TextLabel,
	button: TextButton,
	left: boolean, -- the side of the planet
	open: boolean?, -- nil until the first refresh
}
type Dot = { frame: Frame, order: number, goal: number, share: number }
type Star = { frame: Frame, phase: number, speed: number }
type Layout = {
	height: number, -- of a card
	gap: number,
	stage: number, -- side of the picture, larger than the planet
	inset: number, -- of the middle of the planet from the edge of the card
}

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local SPACE = Color3.fromRGB(13, 11, 40)
local DIM = Color3.fromRGB(88, 88, 122)
local WARNING = Color3.fromRGB(255, 176, 150)
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center

local REQUEST_TIMEOUT = 2 -- seconds until an unanswered request may be repeated
local STARS = 70
local DOTS = 13 -- between two planets
local TOP = 14
local TURN_SPEED = 0.35 -- radians per second
local RADIUS = 5
local FIELD_OF_VIEW = 34
local VIEW = CFrame.lookAt(Vector3.new(0, 7, 26), Vector3.zero)
local LIGHT = Vector3.new(-0.8, -0.8, -0.9)
local LANDSCAPE: Layout = { height = 184, gap = 46, stage = 224, inset = 104 }
local PORTRAIT: Layout = { height = 268, gap = 46, stage = 166, inset = 76 }

local Destinations = {}

local function round(props: { [string]: any }): Frame
	props.AnchorPoint = MIDDLE
	return Ui.new("Frame", props, { Ui.round() })
end

---------------------------------------------------------------------------
-- Space behind the map

local function buildSpace(content: Frame): { Star }
	local space = Ui.new("Frame", {
		BackgroundColor3 = WHITE,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		Parent = content,
	}, {
		Ui.corner(16),
		Ui.new("UIGradient", {
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 16, 74)),
				ColorSequenceKeypoint.new(0.5, SPACE),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 26, 66)),
			}),
			Rotation = 60,
		}),
	})
	-- Clouds of gas: circles that get weaker towards the outside.
	for _, cloud in
		{
			{ x = 0.18, y = 0.25, size = 0.75, color = Color3.fromRGB(170, 60, 255) },
			{ x = 0.85, y = 0.5, size = 0.9, color = Color3.fromRGB(255, 60, 170) },
			{ x = 0.35, y = 0.95, size = 0.8, color = Color3.fromRGB(40, 140, 255) },
		}
	do
		for step = 1, 5 do
			local size = cloud.size * step / 5
			round({
				BackgroundColor3 = cloud.color,
				BackgroundTransparency = 0.955,
				Position = UDim2.fromScale(cloud.x, cloud.y),
				Size = UDim2.fromScale(size, size),
				SizeConstraint = Enum.SizeConstraint.RelativeXX,
				Parent = space,
			})
		end
	end
	local random = Random.new(4)
	local stars: { Star } = {}
	local tints = { WHITE, Color3.fromRGB(160, 215, 255), Color3.fromRGB(255, 215, 160) }
	for index = 1, STARS do
		local size = random:NextInteger(1, 3) + (if index % 12 == 0 then 2 else 0)
		stars[index] = {
			frame = round({
				BackgroundColor3 = tints[index % #tints + 1],
				Position = UDim2.fromScale(random:NextNumber(), random:NextNumber()),
				Size = UDim2.fromOffset(size, size),
				Parent = space,
			}),
			phase = random:NextNumber(0, math.pi * 2),
			speed = random:NextNumber(0.8, 2.6),
		}
	end
	return stars
end

---------------------------------------------------------------------------
-- Planets

local function buildPicture(planet: Planets.Planet, stage: Frame): (ViewportFrame, Camera)
	local viewport: ViewportFrame = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(120, 120, 155),
		BackgroundTransparency = 1,
		LightColor = WHITE,
		LightDirection = LIGHT,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
		Parent = stage,
	})
	Globe.build(planet.id, planet.color, planet.accent, {
		radius = RADIUS,
		detail = 1,
		ring = true,
		world = false,
	}).Parent =
		viewport
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	camera.CFrame = VIEW
	camera.Parent = viewport
	viewport.CurrentCamera = camera
	return viewport, camera
end

local function buildStop(map: Frame, planet: Planets.Planet, order: number, launch: () -> ()): Stop
	local fill: UIGradient = Ui.new("UIGradient", { Rotation = 90 })
	local card = Ui.new("Frame", {
		Name = planet.id,
		BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.12,
		ZIndex = 2,
		Parent = map,
	}, { Ui.corner(24), fill })
	local line = Ui.neon(card, planet.accent, 3, 12)

	local stage = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = card,
	})
	-- Light behind the planet, which is about 0.63 of the picture.
	local glow = round({
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Parent = stage,
	})
	for step = 1, 5 do
		local size = 0.62 + step * 0.075
		round({
			BackgroundColor3 = planet.accent,
			BackgroundTransparency = 0.7 + step * 0.045,
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(size, size),
			Parent = glow,
		})
	end
	local picture, camera = buildPicture(planet, stage)
	local lock = Ui.label("🔒", 60, {
		AnchorPoint = MIDDLE,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.36, 0.36),
		TextXAlignment = CENTER,
		Visible = false,
		ZIndex = 4,
		Parent = stage,
	})

	local function text(words: string, size: number, color: Color3): TextLabel
		return Ui.label(words, size, { TextColor3 = color, ZIndex = 4, Parent = card })
	end
	local tier = planet.bestTier
	local tint = Creatures.RARITY_COLORS[tier] or COLORS.gold
	local rarity = Ui.label(`⭐ Bis zu: {Creatures.RARITY_NAMES[tier] or "???"}`, 19, {
		BackgroundColor3 = tint:Lerp(SPACE, 0.72),
		BackgroundTransparency = 0,
		TextColor3 = tint:Lerp(WHITE, 0.25),
		TextXAlignment = CENTER,
		ZIndex = 4,
		Parent = card,
	})
	Ui.corner(9).Parent = rarity
	Ui.stroke(tint, 2).Parent = rarity
	Ui.new("UIPadding", {
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 8),
		PaddingTop = UDim.new(0, 2),
		PaddingBottom = UDim.new(0, 2),
		Parent = rarity,
	})
	local button = Ui.button("", COLORS.green, {
		Name = planet.id,
		ZIndex = 4,
		Parent = card,
	}, launch)

	return {
		planet = planet,
		card = card,
		fill = fill,
		line = line,
		stage = stage,
		glow = glow,
		picture = picture,
		camera = camera,
		lock = lock,
		name = text(planet.name, 29, planet.accent),
		description = text(planet.description, 19, COLORS.text),
		danger = text(`⚠️ {planet.danger}`, 18, WARNING),
		rarity = rarity,
		button = button,
		left = order % 2 == 1,
		open = nil,
	}
end

-- Planets stand on the left and on the right in turn, the text fills the rest of the card.
local function arrange(stop: Stop, index: number, layout: Layout, portrait: boolean)
	stop.card.Position = UDim2.fromOffset(0, TOP + (index - 1) * (layout.height + layout.gap))
	stop.card.Size = UDim2.new(1, 0, 0, layout.height)
	local x = if stop.left then UDim.new(0, layout.inset) else UDim.new(1, -layout.inset)
	local y = if portrait then 80 else layout.height / 2
	stop.stage.Position = UDim2.new(x, UDim.new(0, y))
	stop.stage.Size = UDim2.fromOffset(layout.stage, layout.stage)

	local beside = layout.inset * 2 + 4 -- where the text beside the planet begins
	local function place(target: GuiObject, top: number, height: number, full: boolean?)
		local offset = if stop.left and not full then beside else 14
		target.Position = UDim2.fromOffset(offset, top)
		target.Size = UDim2.new(1, if full then -28 else -beside - 14, 0, height)
	end
	if portrait then
		place(stop.name, 10, 34)
		place(stop.description, 46, 48)
		place(stop.danger, 97, 44)
		place(stop.rarity, 156, 30, true)
		place(stop.button, 198, 56, true)
	else
		place(stop.name, 7, 34)
		place(stop.description, 42, 24)
		place(stop.danger, 67, 23)
		place(stop.rarity, 95, 28)
		place(stop.button, 131, 46)
	end
end

local function setOpen(stop: Stop, open: boolean)
	stop.open = open
	local planet = stop.planet
	local tint = if open then planet.accent else DIM
	stop.fill.Color = if open
		then ColorSequence.new(planet.color:Lerp(SPACE, 0.45), planet.color:Lerp(SPACE, 0.82))
		else ColorSequence.new(DIM:Lerp(SPACE, 0.72), SPACE)
	stop.line.Color = tint
	stop.glow.Visible = open
	stop.lock.Visible = not open
	-- Of a locked planet only the dark shape is visible.
	stop.picture.ImageColor3 = if open then WHITE else Color3.fromRGB(72, 70, 104)
	stop.name.TextColor3 = if open then planet.accent:Lerp(WHITE, 0.15) else COLORS.muted
	stop.description.TextColor3 = if open then COLORS.text else COLORS.disabled
	stop.danger.TextColor3 = if open then WARNING else COLORS.disabled
	local locked = `🔒 Rakete Stufe {planet.rocketLevel} nötig`
	Ui.setButton(stop.button, open, if open then "🚀 START" else locked, COLORS.green)
	if open then
		Ui.leds(stop.button, planet.accent)
	else
		Ui.clearLeds(stop.button)
	end
end

---------------------------------------------------------------------------
-- Route

-- A place on the way from planet `goal - 1` to planet `goal`; the way swings across the gap
-- between the two cards.
local function wayPoint(stops: { Stop }, layout: Layout, goal: number, share: number): UDim2
	local from, to = stops[goal - 1], stops[goal]
	local swing = share * share * (3 - 2 * share)
	local function edge(stop: Stop): (number, number)
		if stop.left then
			return 0, layout.inset
		end
		return 1, -layout.inset
	end
	local scaleA, offsetA = edge(from)
	local scaleB, offsetB = edge(to)
	local bottom = TOP + (goal - 2) * (layout.height + layout.gap) + layout.height
	return UDim2.new(
		scaleA + (scaleB - scaleA) * swing,
		offsetA + (offsetB - offsetA) * swing,
		0,
		bottom + 7 + (layout.gap - 14) * share
	)
end

function Destinations.build(host: Panel.Host): Panel.Menu
	local frame, content = Panel.build(host, "Wohin fliegst du?", COLORS.cyan, true, "Rocket")
	local stars = buildSpace(content)
	local list = Ui.list({
		Position = UDim2.fromOffset(6, 4),
		Size = UDim2.new(1, -8, 1, -8),
		Parent = content,
	})
	local map: Frame = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Parent = list,
	})

	local stops: { Stop } = {}
	local pendingUntil = 0
	for order, planet in Planets.LIST do
		stops[order] = buildStop(map, planet, order, function()
			-- One request per answer, so a double tap cannot start twice.
			if os.clock() >= pendingUntil then
				pendingUntil = os.clock() + REQUEST_TIMEOUT
				Net.event("Launch"):FireServer(planet.id)
			end
		end)
	end
	local dots: { Dot } = {}
	for goal = 2, #stops do
		for index = 1, DOTS do
			table.insert(dots, {
				frame = round({ ZIndex = 1, Parent = map }),
				order = (goal - 2) * DOTS + index,
				goal = goal,
				share = (index - 0.5) / DOTS,
			})
		end
	end
	local rocket = Ui.label("🚀", 30, {
		AnchorPoint = MIDDLE,
		Size = UDim2.fromOffset(32, 32),
		TextXAlignment = CENTER,
		Visible = false,
		ZIndex = 5,
		Parent = map,
	})

	local layout = LANDSCAPE
	Ui.onOrientation(host.gui, function(portrait)
		layout = if portrait then PORTRAIT else LANDSCAPE
		map.Size = UDim2.new(1, 0, 0, TOP * 2 + #stops * (layout.height + layout.gap) - layout.gap)
		for index, stop in stops do
			arrange(stop, index, layout, portrait)
		end
		for _, dot in dots do
			dot.frame.Position = wayPoint(stops, layout, dot.goal, dot.share)
		end
	end)

	local reached = 1 -- the farthest planet that is open
	local function refresh(snapshot: Snapshot)
		reached = 1
		for index, stop in stops do
			local open = snapshot.rocketLevel >= stop.planet.rocketLevel
			if open then
				reached = index
			end
			if stop.open ~= open then
				setOpen(stop, open)
			end
		end
		for _, dot in dots do
			local open = dot.goal <= reached
			dot.frame.BackgroundColor3 = if open then stops[dot.goal].planet.accent else DIM
		end
		rocket.Visible = reached > 1
	end

	local function animate()
		local clock = os.clock()
		for index, stop in stops do
			-- The camera flies around the planet, that is cheaper than turning all its parts. The
			-- light goes with it, so that the bright side stays in front.
			local turn = CFrame.Angles(0, -clock * TURN_SPEED - index, 0)
			stop.camera.CFrame = turn * VIEW
			stop.picture.LightDirection = turn * LIGHT
			local breath = 1 + math.sin(clock * 1.8 + index) * 0.03
			stop.glow.Size = UDim2.fromScale(breath, breath)
		end
		for _, star in stars do
			star.frame.BackgroundTransparency = 0.45
				+ 0.4 * math.sin(clock * star.speed + star.phase)
		end
		-- A wave of light runs along the open route.
		local wave = clock * 9 % (math.max(reached - 1, 1) * DOTS + 6)
		for _, dot in dots do
			local open = dot.goal <= reached
			local near = if open then math.max(0, 1 - math.abs(dot.order - wave) / 4) else 0
			local size = 7 + near * 5
			dot.frame.Size = UDim2.fromOffset(size, size)
			dot.frame.BackgroundTransparency = if open then 0.35 - near * 0.35 else 0.5
		end
		if reached > 1 then
			local along = clock * 0.35 % (reached - 1)
			local goal, share = math.floor(along) + 2, along % 1
			rocket.Position = wayPoint(stops, layout, goal, share)
			-- The picture of the rocket points to the upper right.
			rocket.Rotation = if stops[goal].left then 210 else 60
			local fading = math.max(0, 1 - math.min(share, 1 - share) * 10)
			local size = 32 * (1 - fading)
			rocket.Size = UDim2.fromOffset(size, size)
		end
	end

	local moving: RBXScriptConnection? = nil
	local function onClose()
		if moving then
			moving:Disconnect()
			moving = nil
		end
	end
	local function onOpen()
		onClose()
		moving = RunService.PreRender:Connect(animate)
	end

	return { frame = frame, refresh = refresh, onOpen = onOpen, onClose = onClose }
end

return Destinations
