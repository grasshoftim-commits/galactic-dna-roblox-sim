--!strict
-- What rises out of the crater of the metropolis at the end of Show.Doom, for the later planets.
-- All of it is seen from the middle of the crater, about 200 studs tall.

local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)

-- `depth`: how far below the ground it starts. `wait`: seconds.
type Rise = (part: BasePart, to: CFrame, depth: number, wait: number) -> ()
type Site = {
	realm: Realm.Realm,
	home: Instance,
	random: Random,
	rise: Rise,
}

local V = Vector3.new
local WHITE, BLACK = Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local DEPTH = 190

local Monuments = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function block(
	site: Site,
	size: Vector3,
	at: CFrame,
	color: Color3,
	material: Enum.Material?,
	wait: number?
): Part
	local part = Kit.part(site.home, size, color)
	if material then
		part.Material, part.Color = material, color
	end
	site.rise(part, at, DEPTH, wait or 0)
	return part
end

-- A tree as tall as the towers were.
local function jungle(site: Site)
	local wood, grass = Enum.Material.Wood, Enum.Material.Grass
	for level = 0, 7 do
		local wide = 58 - level * 5
		for side = 0, 1 do
			local turn = CFrame.Angles(0, side * math.pi / 4 + level * 0.3, 0)
			local tint = rgb(104, 70, 40):Lerp(BLACK, side * 0.2)
			block(site, V(wide, 19, wide), CFrame.new(0, 8 + level * 18, 0) * turn, tint, wood)
		end
	end
	for i = 1, 22 do
		local turn = i * 2.4
		local out = 24 + i % 4 * 26
		local at = CFrame.new(math.cos(turn) * out, 150 + (i % 5) * 15, math.sin(turn) * out)
		local tint = rgb(46, 150, 50):Lerp(rgb(140, 230, 70), site.random:NextNumber())
		local size = V(66, 24, 58) * site.random:NextNumber(0.8, 1.2)
		block(site, size, at * CFrame.Angles(0, turn, 0.1), tint, grass, 0.25)
		if i % 3 == 0 then
			local flower = at * CFrame.new(0, -18, 0)
			block(site, V(12, 12, 12), flower, rgb(255, 80, 170), nil, 0.35)
		end
	end
	for i = 1, 7 do
		local root = CFrame.Angles(0, i / 7 * TAU, 0)
			* CFrame.new(0, 4, -52)
			* CFrame.Angles(0.35, 0, 0)
		block(site, V(17, 17, 74), root, rgb(92, 62, 36), wood)
	end
end

-- A crooked mansion between a clock tower and a ferris wheel, and a giant pumpkin at its door.
local function horror(site: Site)
	local wood, slate = Enum.Material.WoodPlanks, Enum.Material.Slate
	local CYLINDER = Enum.PartType.Cylinder
	local tiles, candle = rgb(54, 42, 66), rgb(255, 176, 54)
	local glow = site.realm.glow
	-- Pointed roof, a triangle from the front. `size`: wide, high, deep.
	local function roof(foot: CFrame, size: Vector3, wait: number)
		for _, side in { -1, 1 } do
			local at = foot
				* CFrame.new(side * size.X / 4, size.Y / 2, 0)
				* CFrame.Angles(0, -side * math.pi / 2, 0)
			local tint = tiles:Lerp(BLACK, (side + 1) * 0.1)
			block(site, V(size.Z, size.Y, size.X / 2), at, tint, slate, wait).Shape =
				Enum.PartType.Wedge
		end
	end
	-- Floors that lean to and fro, wider and wider.
	local function house(place: CFrame, floors: number, wide: number, high: number, wait: number)
		local at = place
		for i = 1, floors do
			at *= CFrame.Angles(0, 0, if i % 2 == 0 then -0.13 else 0.08)
			local size = wide * (0.85 + i * 0.08)
			local tint = rgb(84, 76, 92):Lerp(BLACK, i % 2 * 0.2)
			local middle = at * CFrame.new(0, high / 2, 0)
			block(site, V(size, high * 1.1, size * 0.8), middle, tint, wood, wait)
			for x = -1, 1 do
				local pane = middle * CFrame.new(x * size * 0.29, 0, -size * 0.4)
				local tone = if (i + x) % 3 == 0 then glow else candle
				block(site, V(size * 0.14, high * 0.54, 3), pane, tone, nil, wait)
			end
			at *= CFrame.new(0, high, 0)
		end
		roof(at, V(wide * 1.6, wide * 0.95, wide * 1.1), wait)
		local attic = at * CFrame.new(0, wide * 0.3, -wide * 0.55) * CFrame.Angles(0, 0, 0.78)
		block(site, V(wide * 0.18, wide * 0.18, 4), attic, glow, nil, wait)
	end
	for i = 0, 2 do
		local hill = CFrame.new(0, 3 + i * 9, 0) * CFrame.Angles(0, 0, math.pi / 2 + (i - 1) * 0.03)
		local tint = rgb(52, 58, 42):Lerp(BLACK, i * 0.12)
		block(site, V(12, 270 - i * 44, 270 - i * 44), hill, tint, slate).Shape = CYLINDER
	end
	house(CFrame.new(0, 24, 18), 3, 72, 36, 0.1)
	house(CFrame.new(46, 24, 30) * CFrame.Angles(0, 0, -0.06), 2, 40, 34, 0.2)

	-- The clock is always at midnight.
	local tower = CFrame.new(-84, 14, 4) * CFrame.Angles(0, 0, 0.09)
	for i = 0, 3 do
		local wide = if i == 3 then 42 else 36 - i * 3
		local at = tower * CFrame.new(0, 18 + i * 36, 0) * CFrame.Angles(0, 0, (i % 2 - 0.5) * 0.05)
		local tint = rgb(104, 108, 112):Lerp(BLACK, i % 2 * 0.16)
		block(site, V(wide, 38, wide), at, tint, Enum.Material.Cobblestone, 0.25)
	end
	local dial = tower * CFrame.new(0, 126, -22)
	local flat = dial * CFrame.Angles(0, math.pi / 2, 0)
	block(site, V(4, 38, 38), flat, rgb(60, 44, 36), wood, 0.25).Shape = CYLINDER
	block(site, V(6, 32, 32), flat, rgb(255, 216, 124), nil, 0.25).Shape = CYLINDER
	for i, long in { 14, 10 } do
		local hand = dial * CFrame.new(0, long / 2, -3 - i) * CFrame.Angles(0, 0, (i - 1) * 0.12)
		block(site, V(3, long, 2), hand, BLACK, Enum.Material.SmoothPlastic, 0.25)
	end
	roof(tower * CFrame.new(0, 144, 0), V(56, 62, 52), 0.3)

	-- The wheel of an old fair, a bit bent, with lanterns instead of cabins.
	local axle = CFrame.new(104, 92, 0) * CFrame.Angles(0, -0.25, 0.06)
	for i = 0, 11 do
		local turn = axle * CFrame.Angles(0, 0, i / 12 * TAU)
		local rust = rgb(110, 62, 46):Lerp(BLACK, i % 3 * 0.12)
		block(
			site,
			V(33, 5, 8),
			turn * CFrame.new(0, 60, 0),
			rust,
			Enum.Material.CorrodedMetal,
			0.35
		)
		if i % 2 == 0 then
			block(site, V(3, 60, 4), turn * CFrame.new(0, 30, 0), rust, slate, 0.35)
		end
		local cabin = CFrame.new((turn * CFrame.new(0, 60, 0)).Position - V(0, 9, 0))
		local tone = if i % 3 == 0 then glow else site.realm.hot
		block(site, V(11, 11, 11), cabin * CFrame.Angles(0, 0.5, 0.15), tone, nil, 0.4)
	end
	for _, side in { -1, 1 } do
		local leg = axle * CFrame.new(side * 20, -42, 7) * CFrame.Angles(0, 0, side * 0.44)
		block(site, V(7, 98, 7), leg, rgb(70, 48, 44), slate, 0.3)
	end

	local front = CFrame.new(-8, 42, -92) * CFrame.Angles(0, 0.08, 0.07)
	for _, piece in Realm.pumpkin(44, 8) do
		local material = if piece.face then nil else Enum.Material.SmoothPlastic
		local color = if piece.face then glow else piece.color
		local part = block(site, piece.size, front * piece.at, color, material, 0.45)
		if piece.shape then
			part.Shape = piece.shape
		end
	end
end

-- A temple on a hill of clouds.
local function olympus(site: Site)
	local marble, stone, gold = Enum.Material.Marble, rgb(238, 234, 224), rgb(255, 200, 60)
	for level = 0, 4 do
		local wide = 210 - level * 18
		block(site, V(wide, 9, wide * 0.8), CFrame.new(0, 4 + level * 9, 0), stone, marble)
	end
	for i = 0, 11 do
		local x = (i % 6 - 2.5) * 23
		local z = if i < 6 then -42 else 42
		block(site, V(12, 84, 12), CFrame.new(x, 88, z), stone, marble, 0.1)
		block(site, V(17, 6, 17), CFrame.new(x, 132, z), gold, nil, 0.1)
	end
	block(site, V(150, 14, 110), CFrame.new(0, 141, 0), stone, marble, 0.2)
	for level = 0, 5 do
		local wide = 150 - level * 25
		block(site, V(wide, 9, 104), CFrame.new(0, 152 + level * 9, 0), stone, marble, 0.25)
	end
	block(site, V(26, 80, 26), CFrame.new(0, 84, 0), site.realm.glow, nil, 0.3)
	-- The bolt on the roof.
	for i, x in { 9, -5, 7 } do
		local at = CFrame.new(x * 0.8, 262 - i * 18, -4)
			* CFrame.Angles(0, 0, if i == 2 then 1 else -0.35)
		block(site, V(13, 32, 9), at, gold, nil, 0.4)
	end
end

local function medieval(site: Site)
	local cobble = Enum.Material.Cobblestone
	local function tower(
		x: number,
		z: number,
		high: number,
		wide: number,
		tint: Color3,
		wait: number
	)
		local stone = rgb(132, 130, 140):Lerp(BLACK, site.random:NextNumber(0, 0.15))
		block(site, V(wide, high, wide), CFrame.new(x, high / 2, z), stone, cobble, wait)
		local rim = CFrame.new(x, high, z)
		block(site, V(wide * 1.25, 9, wide * 1.25), rim, stone:Lerp(BLACK, 0.15), cobble, wait)
		for i = 1, 4 do
			local size = wide * (1.2 - i * 0.27)
			local roof = CFrame.new(x, high + i * wide * 0.26, z)
			block(site, V(size, wide * 0.27, size), roof, tint, Enum.Material.Slate, wait)
		end
		local window = CFrame.new(x, high * 0.72, z - wide / 2)
		block(site, V(wide * 0.18, wide * 0.42, 2), window, rgb(255, 185, 70), nil, wait)
	end
	local red, blue = rgb(190, 30, 45), rgb(52, 80, 200)
	tower(0, 14, 170, 58, red, 0.2)
	for i = 0, 3 do
		local x, z = if i % 2 == 0 then -78 else 78, if i < 2 then -58 else 64
		tower(x, z, 104 + i % 3 * 12, 36, if i % 2 == 0 then blue else red, 0.05 * i)
	end
	for _, side in { -1, 1 } do
		local wall = CFrame.new(side * 78, 34, 2)
		block(site, V(20, 68, 100), wall, rgb(116, 114, 124), cobble)
		block(site, V(50, 68, 20), CFrame.new(side * 46, 34, -58), rgb(116, 114, 124), cobble)
	end
	block(site, V(46, 30, 20), CFrame.new(0, 54, -58), rgb(116, 114, 124), cobble)
	block(site, V(40, 42, 6), CFrame.new(0, 20, -56), rgb(98, 62, 34), Enum.Material.Wood)
end

-- A black gate with an eye in it.
local function shadow(site: Site)
	local ink, stone = rgb(24, 12, 42), Enum.Material.Basalt
	for _, side in { -1, 1 } do
		local at = CFrame.new(side * 92, 0, 0)
		for i = 1, 8 do
			local wide = 46 - i * 4
			at *= CFrame.new(0, 14, 0)
			block(site, V(wide, 34, wide), at, ink, stone, i * 0.03)
			block(
				site,
				V(4, 26, 2),
				at * CFrame.new(0, 0, -wide / 2),
				site.realm.glow,
				nil,
				i * 0.03
			)
			at = at * CFrame.new(0, 14, 0) * CFrame.Angles(0, 0, side * 0.17)
		end
	end
	local middle = CFrame.new(0, 118, 0)
	for i = 0, 1 do
		local turn = CFrame.Angles(0, 0, i * math.pi / 4)
		block(site, V(84, 84, 4), middle * turn, site.realm.hot, nil, 0.3)
		block(site, V(56, 56, 8), middle * turn, site.realm.glow, nil, 0.35)
	end
	block(site, V(12, 74, 12), middle, BLACK, Enum.Material.SmoothPlastic, 0.4)
	for i = 1, 12 do
		local thorn = CFrame.Angles(0, i / 12 * TAU, 0)
			* CFrame.new(0, 24, -126)
			* CFrame.Angles(0.5, 0, 0)
		block(site, V(13, 84, 13), thorn, ink, stone, 0.1)
	end
end

-- The skull of a giant, half buried.
local function dino(site: Site)
	local bone, dark = rgb(232, 218, 184), rgb(40, 26, 20)
	local plain = Enum.Material.Slate
	block(site, V(110, 70, 90), CFrame.new(0, 128, 30), bone, plain)
	block(site, V(84, 44, 100), CFrame.new(0, 112, -50), bone, plain)
	block(site, V(94, 12, 60), CFrame.new(0, 166, 14) * CFrame.Angles(-0.12, 0, 0), bone, plain)
	for _, side in { -1, 1 } do
		block(site, V(6, 32, 34), CFrame.new(side * 54, 138, 4), dark, plain)
		block(site, V(8, 15, 15), CFrame.new(side * 55, 138, 2), rgb(255, 120, 30), nil, 0.6)
		block(site, V(12, 9, 5), CFrame.new(side * 18, 126, -100), dark, plain)
		local jaw = CFrame.new(side * 38, 52, -24) * CFrame.Angles(0.26, 0, 0)
		block(site, V(16, 26, 140), jaw, bone, plain)
		for i = 0, 6 do
			local long = 25 - i % 2 * 8
			local at = CFrame.new(side * 36, 88 - long / 2 + 6, -94 + i * 14)
			block(site, V(7, long, 8), at, WHITE, plain, 0.1)
			local low = CFrame.new(side * 38, 66 + i * -3.6 + 22, -86 + i * 14)
			block(site, V(6, 16, 7), low, WHITE, plain, 0.1)
		end
	end
	for i = 1, 6 do
		local back = CFrame.new(0, 130 - i * 15, 64 + i * 20) * CFrame.Angles(0.5, 0, 0)
		block(site, V(32, 24, 17), back, bone, plain, 0.05 * i)
	end
end

local KINDS: { [string]: (site: Site) -> () } = {
	jungle = jungle,
	horror = horror,
	olympus = olympus,
	medieval = medieval,
	shadow = shadow,
	dino = dino,
}

-- Returns whether this planet has one.
function Monuments.build(
	planet: string,
	realm: Realm.Realm,
	home: Instance,
	random: Random,
	rise: Rise
): boolean
	local make = KINDS[planet]
	if make then
		make({ realm = realm, home = home, random = random, rise = rise })
	end
	return make ~= nil
end

return Monuments
