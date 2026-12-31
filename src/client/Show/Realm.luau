--!strict
-- What the fusion show looks and sounds like on each planet: colours, the street of rocks, towers,
-- crystals or obelisks around the machine, and what the creature breathes at the end.

local Kit = require(script.Parent.Kit)

type Rig = Kit.Rig

export type Breath = {
	kind: "fire" | "bolt" | "frost" | "sand",
	texture: string,
	color: ColorSequence,
	size: NumberSequence,
	bolts: boolean?, -- lightning in it
	sound: string,
}
-- One part of a carved pumpkin, seen from its middle.
export type Piece = {
	size: Vector3,
	at: CFrame,
	color: Color3,
	shape: Enum.PartType?,
	face: boolean, -- it shines when there is a candle inside
}
export type Realm = {
	hot: Color3, -- strong and dark, for floods of light
	glow: Color3, -- bright, for lines and sparks
	pale: Color3, -- almost white, the hottest place
	ground: Color3,
	sky: Color3,
	material: Enum.Material, -- of the ground
	-- One building of the street, its foot at the origin of `place`.
	build: (rig: Rig, place: CFrame, height: number, random: Random) -> (),
	voice: string, -- cues of Sounds.SHOW
	rise: string,
	sting: string,
	breath: Breath,
}

local V = Vector3.new
local WHITE, BLACK = Kit.WHITE, Kit.BLACK
local WEDGE = Enum.PartType.Wedge
local SLATE, METAL, ICE, SAND =
	Enum.Material.Slate, Enum.Material.Metal, Enum.Material.Ice, Enum.Material.Sandstone

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function fades(from: number, to: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, from),
		NumberSequenceKeypoint.new(0.5, (from + to) * 0.55),
		NumberSequenceKeypoint.new(1, to),
	})
end

local MAGMA_RIVER = { rgb(255, 60, 10), rgb(255, 150, 30) }
local MAGMA: Realm = {
	hot = rgb(255, 45, 10),
	glow = rgb(255, 165, 35),
	pale = rgb(255, 236, 170),
	ground = rgb(26, 12, 12),
	sky = rgb(62, 8, 6),
	material = SLATE,
	-- Pillar of rock with lava running down.
	build = function(rig, place, height, random)
		local rock = rgb(48, 30, 32)
		local y, wide = 0, height * 0.42
		while y < height do
			local piece = height * random:NextNumber(0.2, 0.32)
			local lean =
				CFrame.Angles(0, random:NextNumber(-0.4, 0.4), random:NextNumber(-0.05, 0.05))
			local at = place * CFrame.new(random:NextNumber(-1, 1), y + piece / 2, 0) * lean
			local tint = rock:Lerp(BLACK, random:NextNumber(0, 0.4))
			Kit.solid(rig, V(wide, piece * 1.1, wide), at, tint, SLATE)
			if random:NextNumber() < 0.75 then
				local x = random:NextNumber(-0.35, 0.35) * wide
				local front = CFrame.new(x, 0, -wide / 2 - 0.1)
				local size = V(wide * random:NextNumber(0.08, 0.2), piece * 1.15, 0.5)
				local color = MAGMA_RIVER[random:NextInteger(1, 2)]
				Kit.attach(rig, size, at * front, color)
			end
			y += piece
			wide *= 0.82
		end
		Kit.attach(rig, V(wide, 0.8, wide), place * CFrame.new(0, y + 0.4, 0), rgb(255, 190, 60))
	end,
	voice = "lava",
	rise = "riseMagma",
	sting = "stingMagma",
	breath = {
		kind = "fire",
		texture = Kit.FIRE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 245, 190)),
			ColorSequenceKeypoint.new(0.3, rgb(255, 170, 40)),
			ColorSequenceKeypoint.new(1, rgb(220, 20, 0)),
		}),
		size = fades(3, 15),
		sound = "lava",
	},
}

local ELECTRO: Realm = {
	hot = rgb(35, 70, 255),
	glow = rgb(90, 220, 255),
	pale = rgb(225, 250, 255),
	ground = rgb(12, 14, 30),
	sky = rgb(12, 14, 74),
	material = METAL,
	-- Tower with rows of light and a charged ball on top.
	build = function(rig, place, height, random)
		local wide = height * random:NextNumber(0.24, 0.34)
		local tint = rgb(30, 34, 62):Lerp(BLACK, random:NextNumber(0, 0.4))
		Kit.solid(rig, V(wide, height, wide), place * CFrame.new(0, height / 2, 0), tint, METAL)
		local glow = if random:NextNumber() < 0.7 then rgb(70, 210, 255) else rgb(150, 90, 255)
		for _, x in { -0.42, 0.42 } do
			local line = place * CFrame.new(x * wide, height / 2, -wide / 2 - 0.1)
			Kit.attach(rig, V(0.6, height * 0.96, 0.4), line, glow)
		end
		for i = 1, 4 do
			local line = place * CFrame.new(0, height * i * 0.2, -wide / 2 - 0.1)
			Kit.attach(rig, V(wide * 0.62, 0.7, 0.4), line, glow)
		end
		local mast = place * CFrame.new(0, height * 1.12, 0)
		Kit.solid(rig, V(wide * 0.12, height * 0.26, wide * 0.12), mast, tint, METAL)
		local ball = place * CFrame.new(0, height * 1.26, 0)
		Kit.attach(rig, Vector3.one * wide * 0.45, ball, glow, true)
	end,
	voice = "thunder",
	rise = "riseElectro",
	sting = "stingElectro",
	breath = {
		kind = "bolt",
		texture = Kit.SPARKLE,
		color = ColorSequence.new(rgb(235, 252, 255), rgb(40, 90, 255)),
		size = fades(2, 9),
		bolts = true,
		sound = "thunder",
	},
}

local FROST: Realm = {
	hot = rgb(40, 130, 255),
	glow = rgb(140, 235, 255),
	pale = rgb(240, 252, 255),
	ground = rgb(120, 165, 205),
	sky = rgb(8, 40, 82),
	material = ICE,
	-- Group of crystals that lean outwards.
	build = function(rig, place, height, random)
		for i = 1, 4 do
			local long = height * (if i == 1 then 1 else random:NextNumber(0.35, 0.7))
			local wide = long * random:NextNumber(0.16, 0.22)
			local lean = if i == 1 then 0.06 else random:NextNumber(0.25, 0.55)
			local turn = place
				* CFrame.Angles(0, i * 1.7 + random:NextNumber(), 0)
				* CFrame.Angles(lean, 0, 0)
			local color = rgb(95, 185, 245):Lerp(WHITE, random:NextNumber(0, 0.4))
			local body = Kit.solid(
				rig,
				V(wide, long, wide),
				turn * CFrame.new(0, long / 2, 0) * CFrame.Angles(0, 0.78, 0),
				color,
				ICE
			)
			body.Reflectance = 0.1
			-- Pointed on top, and light inside.
			for side = 0, 1 do
				local tip = turn
					* CFrame.new(0, long + wide * 0.6, 0)
					* CFrame.Angles(0, 0.78 + side * math.pi, 0)
					* CFrame.new(0, 0, wide / 4)
				Kit.solid(
					rig,
					V(wide, wide * 1.2, wide / 2),
					tip,
					color:Lerp(WHITE, 0.3),
					ICE,
					WEDGE
				)
			end
			local vein = turn * CFrame.new(0, long * 0.45, -wide * 0.72)
			Kit.attach(rig, V(wide * 0.14, long * 0.8, 0.3), vein, rgb(120, 235, 255))
		end
	end,
	voice = "ice",
	rise = "riseIce",
	sting = "stingIce",
	breath = {
		kind = "frost",
		texture = Kit.SMOKE,
		color = ColorSequence.new(rgb(215, 245, 255), rgb(50, 150, 255)),
		size = fades(3, 16),
		sound = "ice",
	},
}

local DESERT: Realm = {
	hot = rgb(255, 125, 10),
	glow = rgb(255, 215, 85),
	pale = rgb(255, 246, 205),
	ground = rgb(120, 78, 38),
	sky = rgb(74, 34, 6),
	material = SAND,
	-- Obelisks and stepped pyramids by turns, with glowing signs.
	build = function(rig, place, height, random)
		local stone = rgb(205, 150, 78):Lerp(BLACK, random:NextNumber(0.1, 0.4))
		local teal = rgb(60, 235, 215)
		if random:NextNumber() < 0.4 then
			local steps = 6
			for i = 1, steps do
				local wide = height * 1.5 * (1 - (i - 1) / steps)
				local at = place * CFrame.new(0, (i - 0.5) * height / steps * 0.8, 0)
				Kit.solid(rig, V(wide, height / steps * 0.8, wide), at, stone, SAND)
			end
			local top = place * CFrame.new(0, height * 0.86, 0)
			Kit.attach(rig, Vector3.one * height * 0.14, top, rgb(255, 215, 90))
			return
		end
		local wide = height * 0.2
		for i = 1, 3 do
			local at = place * CFrame.new(0, (i - 0.5) * height / 3, 0)
			local size = wide * (1.25 - i * 0.16)
			Kit.solid(rig, V(size, height / 3, size), at, stone, SAND)
			for sign = 1, 3 do
				local spot = at
					* CFrame.new(
						random:NextNumber(-0.2, 0.2) * size,
						(sign - 2) * height * 0.09,
						-size / 2 - 0.1
					)
				local length = size * random:NextNumber(0.25, 0.6)
				Kit.attach(rig, V(length, height * 0.022, 0.3), spot, teal)
			end
		end
		local tip = place * CFrame.new(0, height + wide * 0.35, 0) * CFrame.Angles(0, 0.78, 0)
		Kit.attach(rig, Vector3.one * wide * 0.7, tip, rgb(255, 205, 70))
	end,
	voice = "sand",
	rise = "riseDesert",
	sting = "stingDesert",
	breath = {
		kind = "sand",
		texture = Kit.SMOKE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 225, 130)),
			ColorSequenceKeypoint.new(0.35, rgb(255, 180, 50)),
			ColorSequenceKeypoint.new(1, rgb(205, 95, 15)),
		}),
		size = fades(3, 16),
		sound = "sand",
	},
}

-- Trunk with hanging vines and a crown out of leaves.
local JUNGLE: Realm = {
	hot = rgb(20, 170, 50),
	glow = rgb(140, 255, 70),
	pale = rgb(240, 255, 190),
	ground = rgb(34, 58, 26),
	sky = rgb(8, 46, 22),
	material = Enum.Material.Grass,
	build = function(rig, place, height, random)
		local bark = rgb(92, 62, 36):Lerp(BLACK, random:NextNumber(0, 0.3))
		local wide = height * 0.16
		local at = place
		for i = 1, 4 do
			at *= CFrame.Angles(random:NextNumber(-0.1, 0.1), 0, random:NextNumber(-0.1, 0.1))
			local size = wide * (1.25 - i * 0.14)
			Kit.solid(
				rig,
				V(size, height / 4 + 1, size),
				at * CFrame.new(0, height / 8, 0),
				bark,
				Enum.Material.Wood
			)
			at *= CFrame.new(0, height / 4, 0)
		end
		for i = 1, 6 do
			local turn = at * CFrame.Angles(0, i / 6 * math.pi * 2, 0)
			local long = height * random:NextNumber(0.3, 0.45)
			local leaf = rgb(40, 150, 50):Lerp(rgb(130, 220, 60), random:NextNumber())
			local spot = turn * CFrame.Angles(-0.25, 0, 0) * CFrame.new(0, 0, -long / 2)
			Kit.solid(rig, V(long * 0.4, height * 0.05, long), spot, leaf, Enum.Material.Grass)
			local vine = turn * CFrame.new(0, -long * 0.55, -long * 0.8)
			Kit.solid(rig, V(0.6, long, 0.6), vine, rgb(50, 120, 40), Enum.Material.Grass)
			if i % 2 == 0 then
				local flower = turn * CFrame.new(0, -long * 1.1, -long * 0.8)
				Kit.attach(rig, Vector3.one * height * 0.05, flower, rgb(255, 80, 170))
			end
		end
	end,
	voice = "roar",
	rise = "riseWild",
	sting = "stingMagma",
	breath = {
		kind = "sand",
		texture = Kit.SMOKE,
		color = ColorSequence.new(rgb(220, 255, 120), rgb(20, 160, 40)),
		size = fades(3, 15),
		sound = "sand",
	},
}

---------------------------------------------------------------------------
-- What haunts the village; the stories, the city and its ruins use the same shapes

-- A pumpkin with thick ribs. It looks to -Z, `radius` is a bit less than half of its width.
local function pumpkin(radius: number, ribs: number): { Piece }
	local list: { Piece } = {}
	local function add(
		size: Vector3,
		at: CFrame,
		color: Color3,
		shape: Enum.PartType?,
		face: boolean?
	)
		table.insert(list, {
			size = size * radius,
			at = CFrame.new(at.Position * radius) * at.Rotation,
			color = color,
			shape = shape,
			face = face == true,
		})
	end
	for i = 0, ribs - 1 do
		local at = CFrame.Angles(0, i / ribs * math.pi * 2, 0) * CFrame.new(0, 0, -0.5)
		local tint = if i % 2 == 0 then rgb(238, 116, 24) else rgb(208, 86, 20)
		add(Vector3.one * 1.24, at, tint, Enum.PartType.Ball)
	end
	local stem = CFrame.new(0.05, 0.72, 0) * CFrame.Angles(0.12, 0.4, -0.35)
	add(V(0.24, 0.5, 0.24), stem, rgb(74, 88, 40))
	-- Slanted eyes out of two wedges each, and a crooked grin.
	for _, side in { -1, 1 } do
		local eye = CFrame.new(side * 0.4, 0.24, -0.92) * CFrame.Angles(0, 0, side * 0.32)
		for _, half in { -1, 1 } do
			local at = eye
				* CFrame.new(half * 0.12, 0, 0)
				* CFrame.Angles(0, -half * math.pi / 2, 0)
			add(V(0.46, 0.36, 0.24), at, WHITE, WEDGE, true)
		end
	end
	for i = -2, 2 do
		local at = CFrame.new(i * 0.21, -0.28 + math.abs(i) * 0.08, -0.92)
			* CFrame.Angles(0, 0, (if i % 2 == 0 then 0.55 else -0.55))
		add(V(0.26, 0.15, 0.46), at, WHITE, nil, true)
	end
	return list
end

-- Puts one on a rig; `light` is the colour of its candle. Returns the parts that shine.
local function carve(rig: Rig, place: CFrame, radius: number, ribs: number, light: Color3): { Part }
	local face: { Part } = {}
	for _, piece in pumpkin(radius, ribs) do
		if piece.face then
			local part = Kit.attach(rig, piece.size, place * piece.at, light)
			if piece.shape then
				part.Shape = piece.shape
			end
			table.insert(face, part)
		else
			local at = place * piece.at
			Kit.solid(rig, piece.size, at, piece.color, Enum.Material.SmoothPlastic, piece.shape)
		end
	end
	return face
end

-- Ghostly hand that reaches up from the origin and closes towards -Z.
local function hand(rig: Rig, tall: number, light: Color3)
	local function piece(size: Vector3, at: CFrame, shade: number)
		local place = CFrame.new(at.Position * tall) * at.Rotation
		Kit.attach(rig, size * tall, place, light:Lerp(BLACK, shade))
	end
	piece(V(0.16, 0.34, 0.13), CFrame.new(0, 0.15, 0.03) * CFrame.Angles(0.12, 0, 0), 0.45)
	piece(V(0.2, 0.26, 0.15), CFrame.new(0, 0.4, 0.01), 0.3)
	piece(V(0.36, 0.25, 0.15), CFrame.new(0, 0.6, 0) * CFrame.Angles(-0.1, 0, 0), 0.15)
	for i = 0, 3 do
		local side = i - 1.5
		local knuckle = CFrame.new(side * 0.095, 0.7, -0.01) * CFrame.Angles(-0.35, 0, -side * 0.16)
		piece(V(0.075, 0.2, 0.09), knuckle * CFrame.new(0, 0.09, 0), 0.1)
		local tip = knuckle * CFrame.new(0, 0.18, 0) * CFrame.Angles(-0.75, 0, 0)
		piece(V(0.06, 0.19, 0.07), tip * CFrame.new(0, 0.08, 0), 0)
	end
	local thumb = CFrame.new(0.15, 0.54, -0.02) * CFrame.Angles(-0.45, 0, -0.85)
	piece(V(0.08, 0.24, 0.09), thumb * CFrame.new(0, 0.1, 0), 0.05)
	Kit.fade(rig, 0.2)
end

-- Crooked houses with pointed roofs and lit windows, and dead trees with a pumpkin below them.
local HORROR: Realm = {
	hot = rgb(255, 104, 16),
	glow = rgb(166, 255, 58),
	pale = rgb(246, 255, 196),
	ground = rgb(36, 38, 28),
	sky = rgb(14, 40, 38),
	material = Enum.Material.Mud,
	build = function(rig, place, height, random)
		local wood = Enum.Material.WoodPlanks
		local candle = rgb(255, 172, 48)
		if random:NextNumber() < 0.35 then
			local bark = rgb(50, 40, 40)
			local at = place
			for i = 1, 4 do
				local thick = height * (0.17 - i * 0.026)
				local long = height * 0.22
				at *= CFrame.Angles(
					random:NextNumber(-0.16, 0.16),
					0.5,
					random:NextNumber(-0.24, 0.24)
				)
				local middle = at * CFrame.new(0, long / 2, 0)
				Kit.solid(rig, V(thick, long * 1.15, thick), middle, bark, Enum.Material.Wood)
				at *= CFrame.new(0, long, 0)
				if i > 1 then
					for _, side in { -1, 1 } do
						local arm = at * CFrame.Angles(0, 0, side * random:NextNumber(0.7, 1.2))
						local reach = height * (0.44 - i * 0.05)
						local size = V(thick * 0.4, reach, thick * 0.4)
						Kit.solid(rig, size, arm * CFrame.new(0, reach / 2, 0), bark)
						local twig = arm
							* CFrame.new(0, reach, 0)
							* CFrame.Angles(0, 0, -side * 0.9)
						local thin = V(thick * 0.24, reach * 0.5, thick * 0.24)
						Kit.solid(rig, thin, twig * CFrame.new(0, reach * 0.2, 0), bark)
					end
				end
			end
			local size = height * 0.15
			local spot = place * CFrame.new(height * 0.16, size * 0.6, -height * 0.2)
			carve(rig, spot * CFrame.Angles(0, 0, 0.12), size, 5, rgb(166, 255, 58))
			return
		end
		local plank = rgb(78, 72, 84):Lerp(BLACK, random:NextNumber(0, 0.35))
		local wide = height * random:NextNumber(0.36, 0.46)
		local lean = random:NextNumber(0.05, 0.11) * (if random:NextNumber() < 0.5 then -1 else 1)
		local storey = height * 0.23
		local at = place
		-- Every floor leans the other way and is wider than the one below.
		for i = 1, 3 do
			at *= CFrame.Angles(
				0,
				random:NextNumber(-0.07, 0.07),
				if i == 2 then -lean * 1.7 else lean
			)
			local size = wide * (0.8 + i * 0.12)
			local tint = plank:Lerp(BLACK, i % 2 * 0.16)
			local middle = at * CFrame.new(0, storey / 2, 0)
			Kit.solid(rig, V(size, storey * 1.1, size * 0.9), middle, tint, wood)
			for _, side in { -1, 1 } do
				local pane = middle
					* CFrame.new(side * size * 0.24, 0, -size * 0.45)
					* CFrame.Angles(0, 0, random:NextNumber(-0.14, 0.14))
				if i > 1 or side > 0 then
					local tall = V(size * 0.17, storey * 0.52, 0.8)
					local glow = if random:NextNumber() < 0.25 then rgb(166, 255, 58) else candle
					Kit.attach(rig, tall, pane, glow)
				else
					local door = V(size * 0.26, storey * 0.76, 0.8)
					Kit.solid(
						rig,
						door,
						pane * CFrame.new(0, -storey * 0.12, 0),
						rgb(44, 28, 22),
						wood
					)
				end
			end
			at *= CFrame.new(0, storey, 0)
		end
		local span, high, tiles = wide * 1.5, height * 0.4, rgb(52, 40, 62)
		for _, side in { -1, 1 } do
			local half = at
				* CFrame.new(side * span / 4, high / 2, 0)
				* CFrame.Angles(0, -side * math.pi / 2, 0)
			Kit.solid(rig, V(wide * 1.3, high, span / 2), half, tiles, SLATE, WEDGE)
		end
		local attic = at * CFrame.new(0, high * 0.32, -wide * 0.66) * CFrame.Angles(0, 0, 0.78)
		Kit.attach(rig, V(wide * 0.18, wide * 0.18, 0.8), attic, candle)
		local stack = at
			* CFrame.new(span * 0.26, high * 0.62, wide * 0.2)
			* CFrame.Angles(0, 0, lean * 2)
		Kit.solid(rig, V(wide * 0.16, high * 0.7, wide * 0.16), stack, rgb(92, 58, 50), SLATE)
	end,
	voice = "roar",
	rise = "riseHuge",
	sting = "stingElectro",
	breath = {
		kind = "fire",
		texture = Kit.FIRE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(250, 255, 200)),
			ColorSequenceKeypoint.new(0.3, rgb(166, 255, 58)),
			ColorSequenceKeypoint.new(0.75, rgb(40, 190, 40)),
			ColorSequenceKeypoint.new(1, rgb(255, 104, 16)),
		}),
		size = fades(3, 16),
		sound = "lava",
	},
}

-- Marble columns with gold on top; some are broken.
local OLYMPUS: Realm = {
	hot = rgb(255, 170, 30),
	glow = rgb(255, 225, 110),
	pale = rgb(255, 252, 230),
	ground = rgb(214, 222, 240),
	sky = rgb(40, 62, 128),
	material = Enum.Material.Marble,
	build = function(rig, place, height, random)
		local stone = rgb(236, 232, 222)
		local wide = height * 0.17
		local broken = random:NextNumber() < 0.25
		local high = if broken then height * random:NextNumber(0.4, 0.7) else height
		local marble = Enum.Material.Marble
		Kit.solid(rig, V(wide * 1.7, 3, wide * 1.7), place * CFrame.new(0, 1.5, 0), stone, marble)
		for side = 0, 2 do
			local turn = CFrame.Angles(0, side * math.pi / 6, 0)
			local at = place * CFrame.new(0, high / 2, 0) * turn
			Kit.solid(rig, V(wide, high, wide), at, stone:Lerp(BLACK, side * 0.06), marble)
		end
		if broken then
			return
		end
		local gold = rgb(255, 195, 60)
		Kit.solid(rig, V(wide * 1.7, 3, wide * 1.7), place * CFrame.new(0, high, 0), gold, METAL)
		for _, x in { -1, 1 } do
			local roll = place * CFrame.new(x * wide * 0.85, high - 2.4, 0)
			Kit.attach(rig, V(wide * 0.4, wide * 0.4, wide * 1.5), roll, gold)
		end
		Kit.attach(rig, V(wide, 4, wide), place * CFrame.new(0, high + 3.4, 0), rgb(255, 230, 130))
	end,
	voice = "thunder",
	rise = "riseElectro",
	sting = "stingElectro",
	breath = {
		kind = "bolt",
		texture = Kit.SPARKLE,
		color = ColorSequence.new(rgb(255, 252, 225), rgb(255, 170, 20)),
		size = fades(2, 9),
		bolts = true,
		sound = "thunder",
	},
}

-- Towers of a castle with battlements, torches and flags.
local MEDIEVAL: Realm = {
	hot = rgb(215, 30, 40),
	glow = rgb(255, 175, 65),
	pale = rgb(255, 240, 200),
	ground = rgb(62, 72, 46),
	sky = rgb(34, 24, 60),
	material = Enum.Material.Cobblestone,
	build = function(rig, place, height, random)
		local stone = rgb(126, 124, 134):Lerp(BLACK, random:NextNumber(0, 0.3))
		local cobble = Enum.Material.Cobblestone
		local wide = height * 0.3
		Kit.solid(rig, V(wide, height, wide), place * CFrame.new(0, height / 2, 0), stone, cobble)
		local rim = place * CFrame.new(0, height, 0)
		Kit.solid(rig, V(wide * 1.25, height * 0.08, wide * 1.25), rim, stone, cobble)
		for i = 0, 3 do
			local turn = rim * CFrame.Angles(0, i * math.pi / 2, 0)
			for _, x in { -0.5, 0, 0.5 } do
				local at = turn * CFrame.new(x * wide, height * 0.08, -wide * 0.55)
				Kit.solid(rig, V(wide * 0.26, height * 0.09, wide * 0.16), at, stone, cobble)
			end
		end
		local window = place * CFrame.new(0, height * 0.68, -wide / 2 - 0.1)
		Kit.attach(rig, V(wide * 0.18, height * 0.13, 0.4), window, rgb(255, 185, 70))
		local cloth = if random:NextNumber() < 0.5 then rgb(205, 30, 45) else rgb(50, 80, 210)
		local banner = place * CFrame.new(0, height * 0.38, -wide / 2 - 0.3)
		Kit.solid(rig, V(wide * 0.45, height * 0.34, 0.4), banner, cloth, Enum.Material.Fabric)
		Kit.attach(rig, V(wide * 0.2, wide * 0.2, 0.7), banner, rgb(255, 200, 70))
	end,
	voice = "clank",
	rise = "riseHuge",
	sting = "stingDesert",
	breath = {
		kind = "fire",
		texture = Kit.FIRE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 250, 210)),
			ColorSequenceKeypoint.new(0.35, rgb(255, 190, 60)),
			ColorSequenceKeypoint.new(1, rgb(190, 0, 40)),
		}),
		size = fades(3, 14),
		sound = "lava",
	},
}

-- Black thorns that bend over the street, with violet cracks.
local SHADOW: Realm = {
	hot = rgb(110, 20, 220),
	glow = rgb(200, 100, 255),
	pale = rgb(244, 220, 255),
	ground = rgb(16, 10, 26),
	sky = rgb(30, 6, 62),
	material = Enum.Material.Basalt,
	build = function(rig, place, height, random)
		local ink = rgb(22, 12, 38)
		local at = place * CFrame.Angles(0, random:NextNumber(-0.6, 0.6), 0)
		local wide = height * 0.24
		local bend = random:NextNumber(0.1, 0.24)
		for i = 1, 6 do
			local long = height * 0.2
			local size = wide * (1.12 - i * 0.17)
			local middle = at * CFrame.new(0, long / 2, 0)
			Kit.solid(rig, V(size, long * 1.15, size), middle, ink, Enum.Material.Basalt)
			local crack = middle * CFrame.new(random:NextNumber(-0.3, 0.3) * size, 0, -size / 2)
			Kit.attach(rig, V(size * 0.14, long * 0.9, 0.5), crack, rgb(190, 80, 255))
			at = at * CFrame.new(0, long, 0) * CFrame.Angles(-bend, 0, 0)
		end
		local eye = place * CFrame.new(0, height * 0.3, -wide * 0.62)
		if random:NextNumber() < 0.4 then
			for _, x in { -1, 1 } do
				local spot = eye * CFrame.new(x * wide * 0.2, 0, 0) * CFrame.Angles(0, 0, x * 0.4)
				Kit.attach(rig, V(wide * 0.24, wide * 0.1, 0.6), spot, rgb(245, 210, 255))
			end
		end
	end,
	voice = "suck",
	rise = "riseHuge",
	sting = "stingIce",
	breath = {
		kind = "frost",
		texture = Kit.SMOKE,
		color = ColorSequence.new(rgb(225, 150, 255), rgb(60, 0, 150)),
		size = fades(3, 17),
		sound = "suck",
	},
}

-- Ribs of giants and small volcanoes.
local DINO: Realm = {
	hot = rgb(255, 80, 15),
	glow = rgb(255, 190, 70),
	pale = rgb(255, 244, 200),
	ground = rgb(74, 62, 36),
	sky = rgb(66, 26, 14),
	material = Enum.Material.Ground,
	build = function(rig, place, height, random)
		if random:NextNumber() < 0.45 then
			for i = 1, 5 do
				local wide = height * (1.25 - i * 0.2)
				local at = place * CFrame.new(0, (i - 0.5) * height * 0.15, 0)
				local turn = CFrame.Angles(0, i * 0.4, 0)
				local tint = rgb(84, 60, 48):Lerp(BLACK, i * 0.05)
				Kit.solid(rig, V(wide, height * 0.16, wide), at * turn, tint, SLATE)
			end
			local rim = place * CFrame.new(0, height * 0.76, 0)
			Kit.attach(rig, V(height * 0.24, 1.4, height * 0.24), rim, rgb(255, 130, 30))
			local flow = place
				* CFrame.new(0, height * 0.4, -height * 0.4)
				* CFrame.Angles(0.5, 0, 0)
			Kit.attach(rig, V(height * 0.1, height * 0.7, 1), flow, rgb(255, 90, 20))
			return
		end
		-- Two ribs that meet high above.
		local bone = rgb(232, 218, 184)
		for _, side in { -1, 1 } do
			local at = place * CFrame.new(side * height * 0.3, 0, 0)
			for i = 1, 5 do
				local long = height * 0.24
				local wide = height * (0.09 - i * 0.01)
				local middle = at * CFrame.new(0, long / 2, 0)
				Kit.solid(rig, V(wide, long * 1.12, wide), middle, bone)
				at = at * CFrame.new(0, long, 0) * CFrame.Angles(0, 0, side * 0.24)
			end
		end
	end,
	voice = "roar",
	rise = "riseMagma",
	sting = "stingMagma",
	breath = {
		kind = "fire",
		texture = Kit.FIRE,
		color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, rgb(255, 255, 220)),
			ColorSequenceKeypoint.new(0.3, rgb(255, 200, 70)),
			ColorSequenceKeypoint.new(1, rgb(230, 60, 0)),
		}),
		size = fades(4, 16),
		sound = "lava",
	},
}

-- By planet id.
local REALMS: { [string]: Realm } = {
	magma = MAGMA,
	electro = ELECTRO,
	ice = FROST,
	desert = DESERT,
	jungle = JUNGLE,
	horror = HORROR,
	olympus = OLYMPUS,
	medieval = MEDIEVAL,
	shadow = SHADOW,
	dino = DINO,
}

local Realm = {}

Realm.pumpkin = pumpkin
Realm.carve = carve
Realm.hand = hand

-- Some rarities are almost white; then the planet lends its colour, or nothing would stand out.
function Realm.vivid(color: Color3, realm: Realm): Color3
	local _, saturation = color:ToHSV()
	return if saturation < 0.3 then color:Lerp(realm.glow, 0.7) else color
end

-- A planet without its own look gets the towers of the electric one.
function Realm.of(planet: string): Realm
	return REALMS[planet] or ELECTRO
end

return Realm
