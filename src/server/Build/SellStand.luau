--!strict
-- The stand beside the leaderboards where creatures of the inventory are sold: a muscular buyer behind
-- a counter full of coins, below a turning gold coin.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Figure = require(script.Parent.Figure)
local Kit = require(script.Parent.Kit)
local ShopProps = require(script.Parent.ShopProps)

local SellStand = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local PLATE = Enum.Material.SmoothPlastic
local GREEN = Color3.fromRGB(70, 255, 130)
local GOLD, DARK = Kit.GOLD, Kit.DARK
local WIDTH, DEPTH, HEIGHT = 16, 10, 8.4
local FLOOR = 0.3

local function buildHouse(folder: Instance, skin: Instance, at: CFrame)
	Kit.part(skin, Vector3.new(WIDTH, FLOOR, DEPTH), at * CFrame.new(0, 0.15, 0), Kit.METAL, PLATE)
	local rim = Vector3.new(WIDTH + 0.3, 0.16, DEPTH + 0.3)
	Kit.neon(folder, rim, at * CFrame.new(0, 0.14, 0), GREEN)
	local back = at * CFrame.new(0, HEIGHT / 2, DEPTH / 2 - 0.4)
	Kit.part(skin, Vector3.new(WIDTH, HEIGHT, 0.8), back, DARK, METAL)
	for _, side in { -1, 1 } do
		local wall = at * CFrame.new(side * (WIDTH / 2 - 0.4), HEIGHT / 2, 1.6)
		Kit.part(skin, Vector3.new(0.8, HEIGHT, DEPTH - 3.2), wall, DARK, METAL)
		local pillar = at * CFrame.new(side * (WIDTH / 2 - 0.6), HEIGHT / 2, -DEPTH / 2 + 0.7)
		Kit.part(skin, Vector3.new(1.2, HEIGHT, 1.2), pillar, Kit.METAL, METAL)
		Kit.neon(folder, Vector3.new(0.4, HEIGHT - 1, 0.2), pillar * CFrame.new(0, 0, -0.65), GREEN)
	end
	local roof = at * CFrame.new(0, HEIGHT + 0.4, 0)
	Kit.part(skin, Vector3.new(WIDTH + 1, 0.8, DEPTH + 1), roof, DARK, METAL)
	Kit.neon(folder, Vector3.new(WIDTH + 1.2, 0.25, DEPTH + 1.2), roof, GOLD)

	-- Striped awning in front, lower at its edge.
	for i = 1, 8 do
		local x = (i - 4.5) * WIDTH / 8
		local strip = at
			* CFrame.new(x, HEIGHT - 0.5, -DEPTH / 2 - 1.1)
			* CFrame.Angles(math.rad(-22), 0, 0)
		local color = if i % 2 == 0 then Kit.PANEL else Color3.fromRGB(30, 170, 80)
		Kit.trim(folder, Vector3.new(WIDTH / 8, 0.25, 2.8), strip, color, Enum.Material.Fabric)
	end

	-- Shelves with crystals and coins on the wall behind the buyer.
	for row = 0, 1 do
		local shelf = at * CFrame.new(0, 3.6 + row * 2.3, DEPTH / 2 - 1.4)
		Kit.part(folder, Vector3.new(WIDTH - 2, 0.25, 1.3), shelf, Kit.METAL, METAL)
		for i = 1, 6 do
			local spot = shelf * CFrame.new((i - 3.5) * 2.3, 0, 0)
			if (i + row) % 2 == 0 then
				for tall = 1, 2 + i % 3 do
					local coin = (spot * CFrame.new(0, tall * 0.28, 0)).Position
					Kit.disc(folder, 0.5, 0.2, coin, GOLD, METAL).CanCollide = false
				end
			else
				local gem = spot * CFrame.new(0, 0.75, 0) * CFrame.Angles(0, i, math.rad(12))
				local color = if row == 0 then Kit.CYAN else Kit.VIOLET
				Kit.trim(folder, Vector3.new(0.5, 1.2, 0.5), gem, color, NEON)
			end
		end
	end
	local lamp = Kit.neon(
		folder,
		Vector3.new(WIDTH - 4, 0.2, 0.5),
		at * CFrame.new(0, HEIGHT - 0.2, -DEPTH / 2 + 1),
		Kit.PANEL
	)
	Kit.light(lamp, Color3.fromRGB(255, 246, 225), 18, 1.6) -- from the front, on the face of the buyer
end

local function buildCounter(folder: Instance, skin: Instance, at: CFrame)
	local counter = at * CFrame.new(0, FLOOR, -DEPTH / 2 + 1.4)
	Kit.part(skin, Vector3.new(12.6, 2.5, 1.8), counter * CFrame.new(0, 1.25, 0), DARK, METAL)
	Kit.part(skin, Vector3.new(13.2, 0.3, 2.4), counter * CFrame.new(0, 2.65, 0), Kit.METAL, METAL)
	Kit.neon(folder, Vector3.new(13.3, 0.14, 2.5), counter * CFrame.new(0, 2.55, 0), GOLD)
	for i = 0, 4 do
		local bar = counter * CFrame.new((i - 2) * 2.4, 1.2, -0.95)
		local lit = Kit.trim(folder, Vector3.new(1.6, 0.5, 0.12), bar, GREEN, NEON)
		ShopProps.animate(lit, "Chase", i)
	end
	-- Coins in piles, highest at the sides.
	for index, pile in { { -5.6, 6 }, { -4.6, 3 }, { 4.6, 4 }, { 5.6, 7 } } do
		for i = 1, pile[2] do
			local shift = if i % 2 == 0 then 0.06 else -0.04
			local spot = counter * CFrame.new(pile[1] + shift, 2.7 + i * 0.2, (index % 2) * 0.3)
			Kit.disc(folder, 0.45, 0.17, spot.Position, GOLD, METAL).CanCollide = false
		end
	end
end

local function buildSign(folder: Instance, at: CFrame)
	local sign = at * CFrame.new(0, HEIGHT + 2.2, -DEPTH / 2 + 0.4)
	local board = Kit.part(folder, Vector3.new(14, 2.6, 0.5), sign, DARK, METAL)
	Kit.text(board, "VERKAUFSSTAND", GREEN)
	for _, side in { -1, 1 } do
		Kit.neon(folder, Vector3.new(14.4, 0.25, 0.6), sign * CFrame.new(0, side * 1.4, 0), GOLD)
		Kit.neon(folder, Vector3.new(0.25, 3, 0.6), sign * CFrame.new(side * 7.1, 0, 0), GOLD)
	end

	-- The coin turns above the roof.
	local foot = at * CFrame.new(0, HEIGHT + 0.8, 1)
	Kit.disc(folder, 1.6, 0.6, foot.Position + Vector3.new(0, 0.3, 0), Kit.METAL, METAL)
	local spinner = Kit.taggedModel(folder, "Coin", Contract.TAG_SPINNER)
	local middle = foot * CFrame.new(0, 5.4, 0)
	local coin = Instance.new("Model")
	coin.Name = "Figure"
	coin.WorldPivot = middle
	local flat = CFrame.Angles(0, math.rad(90), 0)
	Kit.tube(coin, 0.7, 2.3, middle * flat, GOLD, METAL)
	Kit.tube(coin, 0.74, 1.9, middle * flat, Color3.fromRGB(190, 125, 25), METAL)
	-- A dollar sign made of bars, on both sides.
	for _, bar in
		{
			{ 0, 1, 1.5, 0.34 },
			{ 0, 0, 1.5, 0.34 },
			{ 0, -1, 1.5, 0.34 },
			{ -0.58, 0.5, 0.34, 1.2 },
			{ 0.58, -0.5, 0.34, 1.2 },
			{ 0, 0, 0.26, 2.9 },
		}
	do
		Kit.neon(
			coin,
			Vector3.new(bar[3], bar[4], 0.86),
			middle * CFrame.new(-bar[1], bar[2], 0),
			GOLD
		)
	end
	coin.Parent = spinner
end

-- Taller than the counter.
local function buildSeller(parent: Instance, at: CFrame): BasePart
	local root = Figure.build(parent, "Buyer", at, {
		tag = Contract.TAG_SELLER,
		look = "buyer",
		scale = 0.75,
		skin = Color3.fromRGB(234, 180, 138),
		hair = Color3.fromRGB(217, 164, 65),
		shirt = Color3.fromRGB(122, 69, 204),
		trousers = Color3.fromRGB(46, 42, 74),
	})
	Figure.prompt(root, "Glibb, der Aufkäufer", "Kreaturen und DNA verkaufen", "Sell")
	return root
end

-- `at` is the floor below the middle of the stand, which looks to the -Z side of it. Returns where
-- the buyer stands.
function SellStand.build(root: Instance, at: CFrame): Vector3
	local folder = Instance.new("Folder")
	folder.Name = "SellStand"
	folder.Parent = root
	local skin = Kit.skin(folder, "stand", at)
	buildHouse(folder, skin, at)
	buildCounter(folder, skin, at)
	buildSign(folder, at)
	ShopProps.crate(folder, at * CFrame.new(-WIDTH / 2 - 1.8, 0, 0.5), 2.6, GREEN)
	ShopProps.crate(folder, at * CFrame.new(WIDTH / 2 + 1.7, 0, 1.5), 2.2, GOLD)
	return buildSeller(folder, at * CFrame.new(0, FLOOR, -1)).Position
end

return SellStand
