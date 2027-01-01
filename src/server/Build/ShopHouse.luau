--!strict
-- House of the gun trader: armoured on all sides, open towards -Z where the counter is. Display
-- windows on both flanks, a workshop with ramp and generator at the back. ShopRoof has the rest.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local ShopProps = require(script.Parent.ShopProps)
local Types = require(ReplicatedStorage.Shared.Types)

local ShopHouse = {}

ShopHouse.WALL_GUNS = 4 -- behind the counter
ShopHouse.WINDOW_GUNS = 4 -- two on each flank

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local PLATE = Enum.Material.SmoothPlastic
local ORANGE = Color3.fromRGB(255, 140, 40)
local AMBER = Color3.fromRGB(255, 190, 90)
local COPPER = Color3.fromRGB(190, 95, 30) -- behind the guns
local SIDEWAYS = CFrame.Angles(0, math.rad(90), 0) -- barrels point along the wall

local function buildShell(folder: Folder, skin: Instance, at: CFrame)
	Kit.part(skin, Vector3.new(30, 0.3, 16), at * CFrame.new(0, 0.1, 0), Kit.METAL, METAL)
	Kit.neon(folder, Vector3.new(30.4, 0.2, 0.4), at * CFrame.new(0, 0.2, -8), ORANGE)
	Kit.part(skin, Vector3.new(30, 14, 1), at * CFrame.new(0, 7, 7.5), Kit.DARK, METAL)
	Kit.part(skin, Vector3.new(32, 1.4, 17), at * CFrame.new(0, 14.4, 0), Kit.DARK, METAL)
	Kit.neon(folder, Vector3.new(32.2, 0.3, 17.2), at * CFrame.new(0, 13.9, 0), ORANGE)
	for _, side in { -1, 1 } do
		local wall = at * CFrame.new(side * 14.5, 7, 0)
		Kit.part(skin, Vector3.new(1, 14, 15), wall, Kit.DARK, METAL)
		local pillar = at * CFrame.new(side * 13.2, 0, -6.6)
		Kit.part(skin, Vector3.new(4, 14, 3), pillar * CFrame.new(0, 7, 0), Kit.DARK, METAL)
		Kit.part(skin, Vector3.new(4.5, 1.7, 3.6), pillar * CFrame.new(0, 1, 0), Kit.METAL, PLATE)
		for i = 0, 4 do
			local bar = pillar * CFrame.new(0, 2.9 + i * 2, -1.55)
			Kit.neon(folder, Vector3.new(2.2, 1.2, 0.2), bar, ORANGE)
		end
	end

	-- Striped awning above the counter, lower in front.
	local slope = at * CFrame.new(0, 13.1, -9.4) * CFrame.Angles(math.rad(-16), 0, 0)
	local count, width = 7, 26 / 7
	for i = 1, count do
		local slat = slope * CFrame.new((i - (count + 1) / 2) * width, 0, 0)
		local color = if i % 2 == 0 then ORANGE else Kit.METAL
		Kit.trim(folder, Vector3.new(width, 0.25, 2.8), slat, color, METAL)
	end
	Kit.trim(folder, Vector3.new(26, 0.3, 0.2), slope * CFrame.new(0, 0, -1.45), AMBER, NEON)
	local lamp = Kit.neon(folder, Vector3.new(16, 0.3, 1), at * CFrame.new(0, 13.4, 1), AMBER)
	Kit.light(lamp, AMBER, 30, 1)

	-- Crates and ammunition at the front corners, clear of the gun stands.
	local left, right = at * CFrame.new(16.9, 0, -6.1), at * CFrame.new(-16.6, 0, -6)
	ShopProps.crate(folder, left, 2.3, Kit.CYAN)
	ShopProps.crate(folder, left * CFrame.new(0, 2.3, 0) * CFrame.Angles(0, 0.5, 0), 1.5, ORANGE)
	ShopProps.canister(folder, right)
	ShopProps.canister(folder, right * CFrame.new(0, 1.8, 0) * CFrame.Angles(0, 0.3, 0))
end

local function buildCounter(folder: Folder, skin: Instance, at: CFrame)
	-- Bent ends with a screen each.
	for side = -1, 1 do
		local piece = at
			* CFrame.new(side * 7.6, 0, -4 + math.abs(side) * 1)
			* CFrame.Angles(0, math.rad(side * -28), 0)
		local width = if side == 0 then 9.4 else 6.4
		local top = Vector3.new(width + 0.3, 0.35, 2.3)
		Kit.part(skin, Vector3.new(width, 2.6, 1.6), piece * CFrame.new(0, 1.4, 0), Kit.DARK, METAL)
		Kit.part(skin, top, piece * CFrame.new(0, 2.85, 0), Kit.PANEL)
		local strip = piece * CFrame.new(0, 0.6, -0.85)
		Kit.neon(folder, Vector3.new(width - 0.6, 0.25, 0.2), strip, ORANGE)
		if side ~= 0 then
			local screen = piece * CFrame.new(0, 3.8, 0) * CFrame.Angles(math.rad(-12), 0, 0)
			Kit.part(folder, Vector3.new(1.9, 1.3, 0.2), screen, Kit.DARK, METAL)
			Kit.neon(folder, Vector3.new(1.6, 1, 0.1), screen * CFrame.new(0, 0, 0.1), Kit.CYAN)
		end
	end
end

-- Weapon wall behind the trader, lit from the shelves.
local function buildGunWall(folder: Folder, at: CFrame, guns: { Types.GunDef })
	local wall = at * CFrame.new(0, 7.6, 6.9)
	Kit.part(folder, Vector3.new(22, 9.5, 0.2), wall, COPPER, METAL)
	for i = -1, 1 do
		Kit.neon(folder, Vector3.new(22, 0.2, 0.7), wall * CFrame.new(0, i * 4.6, -0.4), AMBER)
	end
	for index, gun in guns do
		local column, row = (index - 1) % 2, (index - 1) // 2
		local spot = CFrame.new(-5.3 + column * 10.6, 2.3 - row * 4.6, -1.1)
		ShopProps.exhibit(
			ShopProps.gun(folder, gun, wall * spot * SIDEWAYS, Vector2.new(9.4, 3.4)),
			gun
		)
	end
end

-- Side wall with armour and a display window. `face` is the foot of the wall, -Z looks outside.
local function buildFlank(folder: Folder, skin: Instance, face: CFrame, guns: { Types.GunDef })
	Kit.part(skin, Vector3.new(15.2, 1.6, 0.7), face * CFrame.new(0, 1, -0.35), Kit.METAL, PLATE)
	Kit.trim(folder, Vector3.new(15.2, 0.2, 0.2), face * CFrame.new(0, 1.95, -0.65), ORANGE, NEON)
	for _, side in { -1, 1 } do
		local plate = face * CFrame.new(side * 5.9, 7.2, -0.25)
		Kit.part(skin, Vector3.new(2.9, 9.8, 0.5), plate, Kit.METAL, METAL)
		local stripe = plate * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, math.rad(side * 24))
		Kit.trim(folder, Vector3.new(0.35, 4.6, 0.15), stripe, Kit.CYAN, NEON)
	end

	local window = face * CFrame.new(0, 7.2, 0)
	Kit.trim(folder, Vector3.new(8.2, 6.4, 0.15), window * CFrame.new(0, 0, -0.1), COPPER, METAL)
	for _, side in { -1, 1 } do
		local bar = window * CFrame.new(0, side * 3.4, -0.9)
		Kit.part(skin, Vector3.new(8.9, 0.45, 1.8), bar, Kit.DARK, METAL)
		local post = window * CFrame.new(side * 4.2, 0, -0.9)
		Kit.part(skin, Vector3.new(0.45, 6.4, 1.8), post, Kit.DARK, METAL)
	end
	local pane = window * CFrame.new(0, 0, -1.7)
	Kit.trim(
		folder,
		Vector3.new(8, 6.4, 0.1),
		pane,
		Color3.fromRGB(190, 235, 255),
		Enum.Material.Glass
	).Transparency =
		0.85
	local strip = window * CFrame.new(0, 3.1, -0.9)
	Kit.light(Kit.trim(folder, Vector3.new(7.8, 0.15, 0.4), strip, AMBER, NEON), AMBER, 13, 1.2)
	for index, gun in guns do
		local spot = window * CFrame.new(0, if index == 1 then 1.4 else -1.6, -0.9)
		ShopProps.exhibit(ShopProps.gun(folder, gun, spot * SIDEWAYS, Vector2.new(7.2, 2.5)), gun)
	end

	local roof = face * CFrame.new(0, 11.5, -1.2) * CFrame.Angles(math.rad(-16), 0, 0)
	Kit.trim(folder, Vector3.new(9.6, 0.3, 2.6), roof, Kit.DARK, METAL)
	Kit.trim(folder, Vector3.new(9.6, 0.35, 0.2), roof * CFrame.new(0, 0, -1.35), ORANGE, NEON)
	local pipe = Kit.tube(folder, 15, 0.3, face * CFrame.new(0, 13, -0.3), Kit.METAL, METAL)
	pipe.CanCollide = false
	pipe.CastShadow = false
end

-- Workshop. `face` is the foot of the back wall, -Z looks outside.
local function buildBack(folder: Folder, skin: Instance, face: CFrame)
	for _, side in { -1, 1 } do
		local base = face * CFrame.new(side * 10.2, 1, -0.35)
		Kit.part(skin, Vector3.new(9.4, 1.6, 0.7), base, Kit.METAL, PLATE)
		local line = base * CFrame.new(0, 0.95, -0.3)
		Kit.trim(folder, Vector3.new(9.4, 0.2, 0.2), line, ORANGE, NEON)
		local plate = face * CFrame.new(side * 10.2, 7.6, -0.25)
		Kit.part(skin, Vector3.new(7.8, 9.4, 0.5), plate, Kit.METAL, METAL)
		local stripe = plate * CFrame.new(0, 1.2, -0.3) * CFrame.Angles(0, 0, math.rad(side * 50))
		Kit.trim(folder, Vector3.new(0.4, 6, 0.15), stripe, Kit.CYAN, NEON)
		local post = face * CFrame.new(side * 5, 5.2, -0.6)
		Kit.part(skin, Vector3.new(1, 8.6, 1.2), post, Kit.DARK, METAL)
	end

	-- Shutter, half open: warm light comes out below it.
	Kit.part(skin, Vector3.new(11, 1.1, 1.4), face * CFrame.new(0, 9.9, -0.7), Kit.DARK, METAL)
	local glow = face * CFrame.new(0, 3, -0.06)
	Kit.light(Kit.trim(folder, Vector3.new(9, 3.8, 0.1), glow, ORANGE, NEON), ORANGE, 18, 1)
	for i = 0, 3 do
		local slat = face * CFrame.new(0, 5.3 + i * 1.18, -0.3)
		local color = if i == 0 then ORANGE else Kit.METAL
		Kit.trim(folder, Vector3.new(9, 1.05, 0.4), slat, color, METAL)
	end
	local plate = face * CFrame.new(0, 11.5, -0.2)
	local sign = Kit.part(folder, Vector3.new(9, 1.6, 0.3), plate, Kit.DARK, METAL)
	Kit.text(sign, "WERKSTATT", AMBER)

	-- Loading ramp.
	Kit.part(folder, Vector3.new(10, 1.2, 2.4), face * CFrame.new(0, 0.6, -1.2), Kit.METAL, PLATE)
	Kit.wedge(folder, Vector3.new(10, 1.2, 5), face * CFrame.new(0, 0.6, -4.9), Kit.METAL, PLATE)
	for _, x in { -4.8, 4.8 } do
		local top, foot = face * Vector3.new(x, 1.22, -2.4), face * Vector3.new(x, 0.08, -7.3)
		Kit.beam(folder, top, foot, 0.25, ORANGE, NEON)
	end

	local power = face * CFrame.new(10, 0, -3.2)
	ShopProps.generator(folder, power)
	for i, x in { -2.8, 2.8 } do
		local from = power * Vector3.new(x, 3.9, 0)
		local to = face * Vector3.new(8 + i * 2.6, 12.9, -0.3)
		Kit.cable(folder, from, to, 1.6, 0.28, 3, if i == 1 then ORANGE else Kit.CYAN)
	end
	for _, spot in { Vector2.new(-7.4, -2), Vector2.new(-9.6, -2.1), Vector2.new(-8.6, -4.1) } do
		ShopProps.barrel(folder, face * CFrame.new(spot.X, 0, spot.Y))
	end
	local stack = face * CFrame.new(-12.8, 0, -2.4)
	ShopProps.crate(folder, stack, 2.8, ORANGE)
	ShopProps.crate(folder, stack * CFrame.new(0.1, 2.8, 0) * CFrame.Angles(0, 0.4, 0), 2, Kit.CYAN)
	ShopProps.crate(
		folder,
		stack * CFrame.new(0.6, 0, -2.8) * CFrame.Angles(0, -0.3, 0),
		1.8,
		ORANGE
	)
end

-- `at` is the middle of the floor. `windowGuns` are split between both flanks.
function ShopHouse.build(
	folder: Folder,
	at: CFrame,
	wallGuns: { Types.GunDef },
	windowGuns: { Types.GunDef }
)
	local skin = Kit.skin(folder, "shop", at)
	buildShell(folder, skin, at)
	buildCounter(folder, skin, at)
	buildGunWall(folder, at, wallGuns)
	local half = ShopHouse.WINDOW_GUNS / 2
	for index, side in { -1, 1 } do
		local guns: { Types.GunDef } = {}
		for i = 1, half do
			local gun = windowGuns[(index - 1) * half + i]
			if gun then
				table.insert(guns, gun)
			end
		end
		local face = at * CFrame.new(side * 15, 0, 0) * CFrame.Angles(0, math.rad(side * -90), 0)
		buildFlank(folder, skin, face, guns)
	end
	buildBack(folder, skin, at * CFrame.new(0, 0, 8) * CFrame.Angles(0, math.pi, 0))
end

return ShopHouse
