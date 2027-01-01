--!strict
-- The three leaderboards at the southern end of the avenue, opposite the gun trader: the income in
-- the middle, speed and time a little behind it on both sides, turned towards the avenue.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local ShopProps = require(script.Parent.ShopProps)

export type Row = { name: string, score: string, userId: number }
export type Board = {
	show: (rows: { Row }) -> (),
	note: (text: string) -> (),
}
export type Boards = { income: Board, speed: Board, time: Board }

type Look = {
	name: string,
	title: string,
	subtitle: string,
	color: Color3,
	ornament: (folder: Folder, at: Vector3) -> (),
}

local Board = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GOLD = Kit.GOLD
local WIDTH, HEIGHT = 34, 24
local FLOOR = 3 -- lower edge of the screen
local LAMPS = 13 -- running lights along the upper and lower edge
local ASIDE, BEHIND, TURN = 42, 8.5, math.rad(20) -- place of the outer boards
local RANK_COLORS = {
	Color3.fromRGB(255, 205, 60),
	Color3.fromRGB(210, 220, 235),
	Color3.fromRGB(230, 145, 80),
}
local PLAIN = Color3.fromRGB(150, 160, 200)

type Line = { frame: Frame, picture: ImageLabel, name: TextLabel, score: TextLabel }

local function label(
	parent: Instance,
	x: number,
	width: number,
	align: Enum.TextXAlignment
): TextLabel
	local text = Instance.new("TextLabel")
	text.BackgroundTransparency = 1
	text.Position = UDim2.fromScale(x, 0.14)
	text.Size = UDim2.fromScale(width, 0.72)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.TextColor3 = Color3.new(1, 1, 1)
	text.TextXAlignment = align
	text.Text = ""
	text.Parent = parent
	return text
end

local function buildLine(parent: Instance, rank: number, count: number): Line
	local color = RANK_COLORS[rank] or PLAIN
	local top, bottom = 0.15, 0.06
	local step = (1 - top - bottom) / count
	local frame = Instance.new("Frame")
	frame.Name = `Rank{rank}`
	frame.Position = UDim2.fromScale(0.03, top + (rank - 1) * step)
	frame.Size = UDim2.fromScale(0.94, step * 0.88)
	frame.BackgroundColor3 =
		color:Lerp(Color3.fromRGB(14, 16, 34), if rank <= 3 then 0.72 else 0.88)
	frame.BorderSizePixel = 0
	frame.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.2, 0)
	corner.Parent = frame

	local number = label(frame, 0.01, 0.07, Enum.TextXAlignment.Center)
	number.Text = tostring(rank)
	number.TextColor3 = color
	local picture = Instance.new("ImageLabel")
	picture.BackgroundTransparency = 1
	picture.Position = UDim2.fromScale(0.095, 0.04)
	picture.Size = UDim2.fromScale(0.92, 0.92)
	picture.SizeConstraint = Enum.SizeConstraint.RelativeYY
	picture.Parent = frame
	return {
		frame = frame,
		picture = picture,
		name = label(frame, 0.17, 0.5, Enum.TextXAlignment.Left),
		score = label(frame, 0.68, 0.3, Enum.TextXAlignment.Right),
	}
end

-- Round base with a figure on it that clients turn. `draw` gets the space above the base.
local function buildOrnament(
	folder: Folder,
	at: Vector3,
	color: Color3,
	draw: (model: Model, base: CFrame) -> ()
)
	Kit.disc(folder, 2.6, 0.8, at + Vector3.new(0, 0.4, 0), Kit.DARK, METAL)
	Kit.disc(folder, 2.7, 0.2, at + Vector3.new(0, 0.5, 0), color, NEON)
	local spinner = Kit.taggedModel(folder, "Ornament", Contract.TAG_SPINNER)
	local figure = Instance.new("Model")
	figure.Name = "Figure"
	figure.WorldPivot = CFrame.new(at + Vector3.new(0, 3, 0))
	draw(figure, CFrame.new(at))
	figure.Parent = spinner
end

local function buildTrophy(folder: Folder, at: Vector3)
	buildOrnament(folder, at, GOLD, function(cup, base)
		local function up(y: number): Vector3
			return base * Vector3.new(0, y, 0)
		end
		Kit.disc(cup, 1.3, 0.5, up(1.05), GOLD, METAL)
		Kit.disc(cup, 0.4, 1.4, up(1.9), GOLD, METAL)
		for i = 0, 4 do
			Kit.disc(cup, 1 + i * 0.22, 0.52, up(2.7 + i * 0.5), GOLD, METAL)
		end
		for _, side in { -1, 1 } do
			local function edge(x: number, y: number): Vector3
				return base * Vector3.new(side * x, y, 0)
			end
			Kit.beam(cup, edge(1.6, 4.5), edge(2.7, 4.3), 0.3, GOLD, METAL)
			Kit.beam(cup, edge(2.7, 4.4), edge(2.4, 3.2), 0.3, GOLD, METAL)
			Kit.beam(cup, edge(2.4, 3.3), edge(1.2, 2.9), 0.3, GOLD, METAL)
		end
	end)
end

local function buildBolt(folder: Folder, at: Vector3)
	buildOrnament(folder, at, Kit.CYAN, function(bolt, base)
		local corners = {
			Vector3.new(1.1, 6.2, 0),
			Vector3.new(-0.9, 3.7, 0),
			Vector3.new(0.9, 3.5, 0),
			Vector3.new(-0.7, 1.1, 0),
		}
		for i = 2, #corners do
			local from, to = base * corners[i - 1], base * corners[i]
			Kit.beam(bolt, from, to, 1.1, Kit.DARK, METAL)
			local core = Kit.beam(bolt, from, to, 0.7, Kit.CYAN, NEON)
			core.Size = Vector3.new(1.3, 0.7, core.Size.Z + 0.2)
		end
	end)
end

local function buildClock(folder: Folder, at: Vector3)
	buildOrnament(folder, at, Kit.VIOLET, function(clock, base)
		local middle = base * CFrame.new(0, 3.8, 0)
		local flat = CFrame.Angles(0, math.rad(90), 0)
		Kit.tube(clock, 0.9, 2.5, middle * flat, Kit.DARK, METAL)
		Kit.tube(clock, 1, 2.2, middle * flat, Kit.VIOLET, NEON)
		Kit.tube(clock, 1.1, 1.9, middle * flat, Color3.fromRGB(16, 18, 40))
		for i = 1, 12 do
			local tick = middle * CFrame.Angles(0, 0, i / 12 * math.pi * 2) * CFrame.new(0, 1.6, 0)
			Kit.neon(clock, Vector3.new(0.18, 0.4, 1.2), tick, Kit.PANEL)
		end
		for _, hand in { { 1.3, 0 }, { 0.95, -110 } } do
			local turn = middle * CFrame.Angles(0, 0, math.rad(hand[2]))
			local place = turn * CFrame.new(0, hand[1] / 2, 0)
			Kit.neon(clock, Vector3.new(0.25, hand[1], 1.25), place, Kit.CYAN)
		end
	end)
end

-- `at` is the floor below the middle of the board, which looks to the -Z side of it.
local function build(root: Instance, at: CFrame, count: number, look: Look): Board
	local color = look.color
	local folder = Instance.new("Folder")
	folder.Name = look.name
	folder.Parent = root

	-- Two flat steps that everybody can walk up.
	local skin = Kit.skin(folder, "board", at)
	Kit.part(skin, Vector3.new(WIDTH + 8, 0.5, 9), at * CFrame.new(0, 0.25, 0), Kit.METAL, METAL)
	Kit.neon(folder, Vector3.new(WIDTH + 8.2, 0.2, 9.2), at * CFrame.new(0, 0.2, 0), color)
	Kit.part(skin, Vector3.new(WIDTH + 4, 2.4, 3), at * CFrame.new(0, 1.6, 0), Kit.DARK, METAL)

	local middle = at * CFrame.new(0, FLOOR + HEIGHT / 2, 0)
	Kit.part(skin, Vector3.new(WIDTH + 1.6, HEIGHT + 1.6, 1.4), middle, Kit.DARK, METAL)
	for _, side in { -1, 1 } do
		local x = side * (WIDTH / 2 + 1.7)
		local pillar = at * CFrame.new(x, (FLOOR + HEIGHT + 2) / 2, 0)
		Kit.part(skin, Vector3.new(2.6, FLOOR + HEIGHT + 2, 3), pillar, Kit.DARK, METAL)
		Kit.neon(folder, Vector3.new(0.6, HEIGHT, 0.3), pillar * CFrame.new(0, 1, -1.6), color)
		local y = side * (HEIGHT / 2 + 0.4)
		local bar = middle * CFrame.new(0, y, -0.7)
		Kit.neon(folder, Vector3.new(WIDTH + 0.8, 0.4, 0.4), bar, color)
		for i = 1, LAMPS do
			local offset = (i - (LAMPS + 1) / 2) * WIDTH / LAMPS
			local spot = middle * CFrame.new(offset, side * (HEIGHT / 2 + 1), -0.9)
			local lamp = Kit.trim(folder, Vector3.new(0.7, 0.7, 0.5), spot, Kit.PANEL, NEON)
			ShopProps.animate(lamp, "Chase", side * i)
		end
	end
	look.ornament(folder, (at * CFrame.new(0, FLOOR + HEIGHT + 0.8, 0)).Position)

	local screen = Kit.part(
		folder,
		Vector3.new(WIDTH, HEIGHT, 0.2),
		middle * CFrame.new(0, 0, -0.8),
		Color3.fromRGB(10, 12, 28)
	)
	screen.Name = "Screen"
	Kit.light(screen, color, 24, 0.6)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 30
	surface.LightInfluence = 0
	surface.Parent = screen

	local title = label(surface, 0.03, 0.94, Enum.TextXAlignment.Center)
	title.Position = UDim2.fromScale(0.03, 0.015)
	title.Size = UDim2.fromScale(0.94, 0.075)
	title.Text = look.title
	title.TextColor3 = color
	local subtitle = label(surface, 0.03, 0.94, Enum.TextXAlignment.Center)
	subtitle.Position = UDim2.fromScale(0.03, 0.095)
	subtitle.Size = UDim2.fromScale(0.94, 0.04)
	subtitle.Text = look.subtitle
	subtitle.TextColor3 = PLAIN
	local note = label(surface, 0.03, 0.94, Enum.TextXAlignment.Center)
	note.Position = UDim2.fromScale(0.03, 0.95)
	note.Size = UDim2.fromScale(0.94, 0.035)
	note.TextColor3 = PLAIN

	local lines: { Line } = {}
	for rank = 1, count do
		table.insert(lines, buildLine(surface, rank, count))
	end

	return {
		show = function(rows)
			for rank, line in lines do
				local row = rows[rank]
				line.name.Text = if row then row.name else "Noch frei"
				line.name.TextTransparency = if row then 0 else 0.6
				line.score.Text = if row then row.score else ""
				-- Test players in Studio have negative ids and no picture.
				line.picture.Image = if row and row.userId > 0
					then `rbxthumb://type=AvatarHeadShot&id={row.userId}&w=150&h=150`
					else ""
			end
		end,
		note = function(text)
			note.Text = text
		end,
	}
end

-- `stage` is the floor below the middle board. The outer ones stand on their own bases, which
-- reach down to the ground.
function Board.buildAll(root: Instance, stage: CFrame, count: number): Boards
	local function outer(side: number, color: Color3): CFrame
		local at = stage * CFrame.new(side * ASIDE, 0, BEHIND) * CFrame.Angles(0, side * TURN, 0)
		local height = stage.Y + 3
		local base = at * CFrame.new(0, -height / 2 + 0.05, 0)
		local skin = Kit.skin(root, "boardbase", at * CFrame.new(0, 0.05 - height, 0))
		Kit.part(skin, Vector3.new(WIDTH + 6, height, 8), base, Kit.DARK, METAL)
		Kit.neon(root, Vector3.new(WIDTH + 6.2, 0.3, 8.2), at * CFrame.new(0, -2, 0), color)
		return at
	end
	return {
		income = build(root, stage, count, {
			name = "Leaderboard",
			title = "BESTENLISTE",
			subtitle = "Höchster Verdienst pro Sekunde im ganzen Spiel",
			color = GOLD,
			ornament = buildTrophy,
		}),
		speed = build(root, outer(-1, Kit.CYAN), count, {
			name = "SpeedBoard",
			title = "HÖCHSTES TEMPO",
			subtitle = "Das höchste Tempo, das je erreicht wurde",
			color = Kit.CYAN,
			ornament = buildBolt,
		}),
		time = build(root, outer(1, Kit.VIOLET), count, {
			name = "TimeBoard",
			title = "MEISTE SPIELZEIT",
			subtitle = "Alle Besuche in diesem Spiel zusammengezählt",
			color = Kit.VIOLET,
			ornament = buildClock,
		}),
	}
end

return Board
