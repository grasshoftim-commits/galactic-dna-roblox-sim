--!strict
-- A look of its own for every treadmill level. A look is a row in LIST: colours, what stands
-- beside the belt, and what floats above the screen (SkinPillars, SkinCrowns). Everything else,
-- like height, armour, hoops and lightning, grows with the level. The self test checks that no
-- level looks like the one before.
-- Local space of the treadmill: the runner looks to -Z, the console stands at z = -5.

local Kit = require(script.Parent.Kit)
local SkinCrowns = require(script.Parent.SkinCrowns)
local SkinPillars = require(script.Parent.SkinPillars)
local Workshop = require(script.Parent.Workshop)

type Brush = Workshop.Brush

export type Look = {
	name: string,
	theme: Workshop.Theme,
	front: string?, -- pillars beside the console
	rear: string?, -- pillars at the end of the belt
	crown: string?,
}

local TreadmillSkins = {}

TreadmillSkins.MAX_PARTS = 135

local W = Workshop
local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local SIDES = { -1, 1 }
local PILLARS = SkinPillars :: { [string]: SkinPillars.Pillar }

local rgb = Color3.fromRGB

local function theme(
	metal: Color3,
	second: Color3,
	color: Color3,
	accent: Color3,
	material: Enum.Material?
): Workshop.Theme
	return { metal = metal, second = second, color = color, accent = accent, material = material }
end

local DARK, METAL = Kit.DARK, Kit.METAL
local BLACK = rgb(20, 19, 28)
local GOLD = rgb(226, 160, 45)
local WOOD = Enum.Material.WoodPlanks
local SMOOTH = Enum.Material.SmoothPlastic

local LIST: { Look } = {
	{
		name = "STARTER",
		theme = theme(rgb(150, 155, 170), DARK, rgb(210, 220, 235), rgb(120, 200, 255)),
	},
	{
		name = "KRAFTRAUM",
		theme = theme(rgb(120, 125, 140), rgb(40, 40, 48), rgb(255, 120, 20), rgb(255, 200, 60)),
		front = "weights",
		crown = "dumbbell",
	},
	{
		name = "BATTERIE",
		theme = theme(METAL, DARK, rgb(40, 120, 255), rgb(90, 255, 120)),
		front = "cell",
		crown = "gauge",
	},
	{
		name = "WINDTURBO",
		theme = theme(rgb(215, 225, 235), METAL, rgb(30, 225, 235), rgb(255, 255, 255)),
		front = "fan",
		crown = "propeller",
	},
	{
		name = "NEON-DISCO",
		theme = theme(rgb(50, 30, 80), BLACK, rgb(255, 50, 190), rgb(255, 230, 40)),
		front = "speaker",
		crown = "disco",
	},
	{
		name = "DSCHUNGEL",
		theme = theme(rgb(120, 78, 45), rgb(70, 48, 30), rgb(90, 240, 70), rgb(255, 90, 160), WOOD),
		front = "tree",
		crown = "leaves",
	},
	{
		name = "EISPALAST",
		theme = theme(
			rgb(190, 215, 240),
			rgb(110, 140, 190),
			rgb(110, 215, 255),
			rgb(50, 110, 255)
		),
		front = "crystal",
		crown = "shards",
	},
	{
		name = "DAMPFKRAFT",
		theme = theme(rgb(170, 100, 50), rgb(80, 52, 38), rgb(255, 150, 40), rgb(235, 190, 90)),
		front = "chimney",
		rear = "weights",
		crown = "gears",
	},
	{
		name = "PLASMA",
		theme = theme(rgb(58, 72, 66), DARK, rgb(90, 255, 50), rgb(230, 255, 60)),
		front = "vat",
		rear = "cell",
		crown = "flask",
	},
	{
		name = "TESLA",
		theme = theme(rgb(70, 60, 110), DARK, rgb(150, 60, 255), rgb(120, 210, 255)),
		front = "coil",
		rear = "laser",
		crown = "bolt",
	},
	{
		name = "HOLOGRAMM",
		theme = theme(rgb(225, 232, 245), rgb(70, 80, 120), rgb(40, 240, 255), rgb(255, 60, 220)),
		front = "projector",
		rear = "speaker",
		crown = "helix",
	},
	{
		name = "LAVA",
		theme = theme(
			rgb(62, 48, 50),
			rgb(40, 32, 36),
			rgb(255, 70, 15),
			rgb(255, 190, 40),
			Enum.Material.Slate
		),
		front = "rock",
		rear = "column",
		crown = "volcano",
	},
	{
		name = "HAIMAUL",
		theme = theme(
			rgb(70, 120, 160),
			rgb(210, 225, 235),
			rgb(20, 235, 210),
			rgb(255, 60, 80),
			SMOOTH
		),
		front = "fang",
		rear = "vat",
		crown = "jaws",
	},
	{
		name = "REAKTOR",
		theme = theme(METAL, rgb(235, 190, 40), rgb(255, 50, 190), rgb(255, 170, 240)),
		front = "laser",
		rear = "coil",
		crown = "reactor",
	},
	{
		name = "SAMURAI",
		theme = theme(rgb(190, 30, 38), BLACK, rgb(255, 50, 50), rgb(255, 215, 120), SMOOTH),
		front = "sword",
		rear = "lantern",
		crown = "torii",
	},
	{
		name = "GEISTERBAHN",
		theme = theme(rgb(52, 46, 70), rgb(34, 30, 46), rgb(90, 255, 190), rgb(170, 90, 255)),
		front = "lantern",
		rear = "totem",
		crown = "skull",
	},
	{
		name = "KRAKE",
		theme = theme(
			rgb(120, 40, 160),
			rgb(60, 24, 90),
			rgb(255, 150, 40),
			rgb(60, 240, 230),
			SMOOTH
		),
		front = "tentacle",
		rear = "fang",
		crown = "eye",
	},
	{
		name = "RAKETENSCHUB",
		theme = theme(rgb(235, 238, 245), rgb(60, 64, 80), rgb(255, 45, 50), rgb(255, 180, 50)),
		front = "engine",
		rear = "fan",
		crown = "nose",
	},
	{
		name = "ÜBERLADUNG",
		theme = theme(BLACK, rgb(70, 16, 22), rgb(255, 30, 40), rgb(255, 230, 90)),
		front = "claw",
		rear = "coil",
		crown = "burst",
	},
	{
		name = "PHARAO",
		theme = theme(
			rgb(225, 185, 110),
			rgb(150, 105, 55),
			rgb(30, 220, 215),
			rgb(255, 190, 40),
			Enum.Material.Sandstone
		),
		front = "obelisk",
		rear = "column",
		crown = "pyramid",
	},
	{
		name = "QUANTENSPRUNG",
		theme = theme(rgb(38, 36, 74), BLACK, rgb(70, 110, 255), rgb(60, 255, 220)),
		front = "cubes",
		rear = "projector",
		crown = "cloud",
	},
	{
		name = "DRACHE",
		theme = theme(
			rgb(30, 110, 62),
			rgb(20, 60, 40),
			rgb(120, 255, 60),
			rgb(255, 110, 20),
			SMOOTH
		),
		front = "serpent",
		rear = "rock",
		crown = "dragon",
	},
	{
		name = "PORTAL",
		theme = theme(rgb(70, 74, 100), BLACK, rgb(170, 50, 255), rgb(60, 255, 140)),
		front = "gate",
		rear = "cubes",
		crown = "portal",
	},
	{
		name = "KÖNIGSTHRON",
		theme = theme(GOLD, rgb(110, 24, 60), rgb(255, 60, 110), rgb(255, 225, 110)),
		front = "column",
		rear = "sword",
		crown = "royal",
	},
	{
		name = "DÄMON",
		theme = theme(
			rgb(44, 20, 26),
			BLACK,
			rgb(255, 40, 10),
			rgb(255, 210, 40),
			Enum.Material.Basalt
		),
		front = "totem",
		rear = "claw",
		crown = "horns",
	},
	{
		name = "ENGELSFLUG",
		theme = theme(rgb(245, 246, 252), GOLD, rgb(150, 215, 255), rgb(255, 215, 90), SMOOTH),
		front = "wing",
		rear = "crystal",
		crown = "halo",
	},
	{
		name = "GOLDTITAN",
		theme = theme(GOLD, rgb(120, 70, 20), rgb(70, 200, 255), rgb(255, 245, 190)),
		front = "claw",
		rear = "cell",
		crown = "gyroscope",
	},
	{
		name = "GALAXIE",
		theme = theme(rgb(30, 34, 84), GOLD, rgb(80, 120, 255), rgb(255, 80, 200)),
		front = "planet",
		rear = "gate",
		crown = "galaxy",
	},
	{
		name = "SCHWARZES LOCH",
		theme = theme(rgb(14, 13, 20), rgb(90, 50, 24), rgb(255, 110, 20), rgb(255, 230, 170)),
		front = "laser",
		rear = "claw",
		crown = "hole",
	},
	{
		name = "UNENDLICHKEIT",
		theme = theme(rgb(240, 242, 252), GOLD, rgb(90, 220, 255), rgb(255, 90, 230)),
		front = "wing",
		rear = "planet",
		crown = "infinity",
	},
}

TreadmillSkins.LIST = LIST

-- Posts, handrails and the screen; `might` from 0 to 1 makes everything heavier.
local function frame(b: Brush, title: string, might: number)
	local t = b.theme
	for _, side in SIDES do
		local x = side * (2.6 + might * 0.3)
		local thick = 0.4 + might * 0.7
		W.box(b, Vector3.new(thick, 4.4, thick), CFrame.new(x, 3.1, -4.8))
		W.box(b, Vector3.new(thick, 0.4 + might * 0.3, 5), CFrame.new(x, 4.2, -2.5))
		W.glow(b, Vector3.new(0.16, 0.16, 4.6), CFrame.new(x, 4.5 + might * 0.15, -2.5))
	end
	local console = CFrame.new(0, 5.2, -5) * CFrame.Angles(math.rad(-20), 0, 0)
	local size = Vector3.new(5.4 + might * 1.6, 2, 0.4 + might * 0.6)
	local screen = W.box(b, size, console, Kit.DARK, Enum.Material.Metal)
	Kit.text(screen, title, t.color:Lerp(WHITE, 0.35), true)
	for _, side in SIDES do
		local edge = console * CFrame.new(0, side * 1.05, 0)
		local tint = if side > 0 then t.color else t.accent
		W.glow(b, Vector3.new(size.X + 0.2, 0.16, size.Z + 0.1), edge, tint)
	end
end

-- Heavy skirt around the belt with two strips of light.
local function armour(b: Brush, width: number, height: number, plates: number)
	local t = b.theme
	for _, side in SIDES do
		local x = side * (3 + (width - 3) / 2)
		W.box(b, Vector3.new(width - 3, height, 11.4), CFrame.new(x, height / 2, 0))
		local edge = side * (width + 0.03)
		W.glow(b, Vector3.new(0.12, 0.28, 11), CFrame.new(edge, height * 0.35, 0))
		for i = 1, plates do
			local z = -5.4 + (i - 0.5) * 10.8 / plates
			local plate = CFrame.new(side * width, height * 0.85, z)
				* CFrame.Angles(0, 0, math.rad(side * -25))
			W.box(b, Vector3.new(0.4, height * 0.8, 8 / plates), plate, t.second)
		end
	end
end

-- Hoop around the runner, light and metal by turns.
local function hoop(b: Brush, z: number, y: number, radius: number, thickness: number)
	local pieces = 12
	local width = 2 * math.tan(math.pi / pieces) * (radius + thickness / 2)
	for i = 1, pieces do
		local place = CFrame.new(0, y, z)
			* CFrame.Angles(0, 0, i / pieces * math.pi * 2)
			* CFrame.new(0, radius, 0)
		if place.Y > 0.3 then
			W.box(b, Vector3.new(width, thickness, thickness), place)
			if i % 3 ~= 0 then
				local strip = Vector3.new(width * 0.9, thickness * 0.4, thickness + 0.15)
				W.glow(b, strip, place, if i % 3 == 1 then b.theme.accent else nil)
			end
		end
	end
end

-- Pillars on both sides; returns the two tips.
local function pair(b: Brush, kind: string, x: number, z: number, height: number): { Vector3 }
	local tips = {}
	for index, side in SIDES do
		local foot = CFrame.lookAlong(Vector3.new(side * x, 0, z), Vector3.new(side, 0, 0))
		tips[index] = foot * PILLARS[kind](W.move(b, foot), height)
	end
	return tips
end

-- Builds the look of a level. `at` is the floor below the middle of the belt.
function TreadmillSkins.build(level: number, at: CFrame): Model
	level = math.clamp(level, 1, #LIST)
	local look = LIST[level]
	local might = (level - 1) / (#LIST - 1)
	local b = W.new("Skin", at, look.theme)
	frame(b, `{look.name}\nStufe {level}`, might)

	local width = 3
	if level >= 3 then
		width = 3.4 + might * 1.2
		armour(b, width, 1 + might * 1.6, math.min(1 + level // 8, 3))
	end
	local top = 8 + (level - 2) * 0.35
	local front = look.front and pair(b, look.front, width + 1.4, -4.4, 4.6 + might * 8)
	local rear = look.rear and pair(b, look.rear, width + 1.4, 4, 3.8 + might * 5)
	if look.crown then
		local above = W.move(b, CFrame.new(0, 0, -5.6))
		local low = SkinCrowns.fit(above, look.crown, 6.5, top, 2.2 + might * 2.6)
		for _, side in SIDES do
			local foot = Vector3.new(side * 2.4, 5, 0.3)
			W.bar(above, foot, Vector3.new(side * 0.6, low + 0.4, 0.3), 0.3 + might * 0.3)
		end
	end
	if level >= 13 then
		hoop(b, 2.6, 4.6, 5.2, 0.5 + might * 0.4)
	end
	if level >= 22 then
		hoop(b, -1, 5, 6, 0.6 + might * 0.4)
	end

	-- Lightning between the tips, more and more of it.
	local sky = Vector3.new(0, top - 1, -5.6)
	if front and level >= 10 then
		W.arc(b, front[1], sky)
		W.arc(b, front[2], sky)
		if rear and level >= 16 then
			W.arc(b, front[1], rear[1], look.theme.accent)
			W.arc(b, front[2], rear[2], look.theme.accent)
		end
		if level >= 24 then
			W.arc(b, front[1], front[2])
		end
	end
	if level >= 20 then
		for _, side in SIDES do
			W.particles(b, Vector3.new(side * 3.4, 2, 5.6), Kit.FIRE, 18, 1.7, 7)
		end
	end
	if level == #LIST then
		-- Beam of light through the glass roof.
		local ray = CFrame.new(0, top + 6, -5.6)
		W.drum(b, 0.5, 13, ray, look.theme.color, NEON)
		W.drum(b, 1, 13, ray, look.theme.accent, Enum.Material.Glass).Transparency = 0.7
	end
	return b.skin
end

return TreadmillSkins
