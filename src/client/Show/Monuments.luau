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

-- The golden cup.
local function sports(site: Site)
	local gold, metal = rgb(255, 196, 50), Enum.Material.Metal
	block(site, V(120, 22, 120), CFrame.new(0, 10, 0), rgb(40, 42, 60), Enum.Material.Marble)
	block(site, V(92, 18, 92), CFrame.new(0, 30, 0), gold, metal)
	block(site, V(26, 50, 26), CFrame.new(0, 62, 0), gold, metal)
	for level = 0, 6 do
		local wide = 44 + math.sin((level + 1) / 7 * math.pi * 0.62) * 66
		for side = 0, 1 do
			local turn = CFrame.Angles(0, side * math.pi / 4, 0)
			local tint = if level % 2 == 0 then gold else rgb(255, 222, 110)
			block(
				site,
				V(wide, 15, wide),
				CFrame.new(0, 92 + level * 14, 0) * turn,
				tint,
				metal,
				0.1
			)
		end
	end
	for _, x in { -1, 1 } do
		block(site, V(12, 62, 14), CFrame.new(x * 88, 140, 0), gold, metal, 0.15)
		for _, y in { 112, 168 } do
			block(site, V(44, 12, 14), CFrame.new(x * 68, y, 0), gold, metal, 0.15)
		end
	end
	local star = CFrame.new(0, 136, -60)
	for i = 0, 2 do
		block(site, V(40, 13, 6), star * CFrame.Angles(0, 0, i / 3 * math.pi), WHITE, nil, 0.2)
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
	sports = sports,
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
