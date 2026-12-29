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

-- By planet id.
local REALMS: { [string]: Realm } = {
	magma = MAGMA,
	electro = ELECTRO,
	ice = FROST,
	desert = DESERT,
}

local Realm = {}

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
