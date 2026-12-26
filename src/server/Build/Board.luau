--!strict
-- The leaderboard at the southern end of the avenue, opposite the gun trader.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

export type Row = { name: string, score: string, userId: number }
export type Board = {
	show: (rows: { Row }) -> (),
	note: (text: string) -> (),
}

local Board = {}

local METAL = Enum.Material.Metal
local GOLD = Kit.GOLD
local WIDTH, HEIGHT = 34, 24
local FLOOR = 3 -- lower edge of the screen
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

local function buildTrophy(folder: Folder, at: Vector3)
	Kit.disc(folder, 2.6, 0.8, at + Vector3.new(0, 0.4, 0), Kit.DARK, METAL)
	Kit.disc(folder, 2.7, 0.2, at + Vector3.new(0, 0.5, 0), GOLD, Enum.Material.Neon)
	local spinner = Kit.taggedModel(folder, "Trophy", Contract.TAG_SPINNER)
	local cup = Instance.new("Model")
	cup.Name = "Cup"
	cup.WorldPivot = CFrame.new(at + Vector3.new(0, 3, 0))
	local function up(y: number): Vector3
		return at + Vector3.new(0, y, 0)
	end
	Kit.disc(cup, 1.3, 0.5, up(1.05), GOLD, METAL)
	Kit.disc(cup, 0.4, 1.4, up(1.9), GOLD, METAL)
	for i = 0, 4 do
		Kit.disc(cup, 1 + i * 0.22, 0.52, up(2.7 + i * 0.5), GOLD, METAL)
	end
	for _, side in { -1, 1 } do
		local function edge(x: number, y: number): Vector3
			return at + Vector3.new(side * x, y, 0)
		end
		Kit.beam(cup, edge(1.6, 4.5), edge(2.7, 4.3), 0.3, GOLD, METAL)
		Kit.beam(cup, edge(2.7, 4.4), edge(2.4, 3.2), 0.3, GOLD, METAL)
		Kit.beam(cup, edge(2.4, 3.3), edge(1.2, 2.9), 0.3, GOLD, METAL)
	end
	cup.Parent = spinner
end

-- `at` is the floor below the middle of the board, which looks to the -Z side of it.
function Board.build(root: Instance, at: CFrame, count: number): Board
	local folder = Instance.new("Folder")
	folder.Name = "Leaderboard"
	folder.Parent = root

	-- Two flat steps that everybody can walk up.
	Kit.part(folder, Vector3.new(WIDTH + 8, 0.5, 9), at * CFrame.new(0, 0.25, 0), Kit.METAL, METAL)
	Kit.neon(folder, Vector3.new(WIDTH + 8.2, 0.2, 9.2), at * CFrame.new(0, 0.2, 0), GOLD)
	Kit.part(folder, Vector3.new(WIDTH + 4, 2.4, 3), at * CFrame.new(0, 1.6, 0), Kit.DARK, METAL)

	local middle = at * CFrame.new(0, FLOOR + HEIGHT / 2, 0)
	Kit.part(folder, Vector3.new(WIDTH + 1.6, HEIGHT + 1.6, 1.4), middle, Kit.DARK, METAL)
	for _, side in { -1, 1 } do
		local x = side * (WIDTH / 2 + 1.7)
		local pillar = at * CFrame.new(x, (FLOOR + HEIGHT + 2) / 2, 0)
		Kit.part(folder, Vector3.new(2.6, FLOOR + HEIGHT + 2, 3), pillar, Kit.DARK, METAL)
		Kit.neon(folder, Vector3.new(0.6, HEIGHT, 0.3), pillar * CFrame.new(0, 1, -1.6), GOLD)
		local y = side * (HEIGHT / 2 + 0.4)
		local bar = middle * CFrame.new(0, y, -0.7)
		Kit.neon(folder, Vector3.new(WIDTH + 0.8, 0.4, 0.4), bar, GOLD)
	end
	buildTrophy(folder, (at * CFrame.new(0, FLOOR + HEIGHT + 0.8, 0)).Position)

	local screen = Kit.part(
		folder,
		Vector3.new(WIDTH, HEIGHT, 0.2),
		middle * CFrame.new(0, 0, -0.8),
		Color3.fromRGB(10, 12, 28)
	)
	screen.Name = "Screen"
	Kit.light(screen, GOLD, 24, 0.6)
	local surface = Instance.new("SurfaceGui")
	surface.Face = Enum.NormalId.Front
	surface.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	surface.PixelsPerStud = 30
	surface.LightInfluence = 0
	surface.Parent = screen

	local title = label(surface, 0.03, 0.94, Enum.TextXAlignment.Center)
	title.Position = UDim2.fromScale(0.03, 0.015)
	title.Size = UDim2.fromScale(0.94, 0.075)
	title.Text = "BESTENLISTE"
	title.TextColor3 = GOLD
	local subtitle = label(surface, 0.03, 0.94, Enum.TextXAlignment.Center)
	subtitle.Position = UDim2.fromScale(0.03, 0.095)
	subtitle.Size = UDim2.fromScale(0.94, 0.04)
	subtitle.Text = "Höchster Verdienst pro Sekunde im ganzen Spiel"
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

return Board
