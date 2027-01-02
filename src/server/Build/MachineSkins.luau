--!strict
-- A look of its own for every level of the fusion machine. A look is a row in LIST: colours, what
-- stands at the four corners, what floats around the core and what sits on the lid (SkinPillars,
-- SkinCrowns), and the ribs that hold the lid. The rest grows with the level. The self test checks
-- that no level looks like the one before.
-- Local space: the front looks to -Z, the core floats at CORE_HEIGHT. Four pipes and posts of the
-- hall have to fit, so nothing reaches farther than RADIUS, and the lid is always at the same
-- height.

local Kit = require(script.Parent.Kit)
local SkinCrowns = require(script.Parent.SkinCrowns)
local SkinPillars = require(script.Parent.SkinPillars)
local Workshop = require(script.Parent.Workshop)

type Brush = Workshop.Brush

-- Ribs between platform and lid: `belly` bends them outwards, thin ones are pure light.
type Ribs = { count: number, belly: number, thick: number }

export type Look = {
	name: string,
	theme: Workshop.Theme,
	corner: string,
	crown: string,
	heart: string, -- a crown around the core
	ribs: Ribs?,
	glass: boolean?, -- tube around the heart
	core: Color3, -- of the core itself
}

local MachineSkins = {}

MachineSkins.CORE_HEIGHT = 6.7
MachineSkins.CORNER = 8.4 -- distance of the four outer pillars from the middle
MachineSkins.RADIUS = 10.8
MachineSkins.ROOF = 21.4 -- nothing may be higher
MachineSkins.MAX_PARTS = 220

local W = Workshop
local NEON = Enum.Material.Neon
local WHITE = Color3.new(1, 1, 1)
local PILLARS = SkinPillars :: { [string]: SkinPillars.Pillar }
local CORE = MachineSkins.CORE_HEIGHT
local LID = 14.3 -- its upper side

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
local SMOOTH = Enum.Material.SmoothPlastic

local LIST: { Look } = {
	{
		name = "DNA-MIXER",
		theme = theme(DARK, METAL, Kit.CYAN, rgb(255, 70, 200)),
		corner = "cell",
		crown = "gauge",
		heart = "helix",
		glass = true,
		core = Kit.VIOLET,
	},
	{
		name = "BIO-LABOR",
		theme = theme(rgb(225, 235, 230), rgb(60, 110, 80), rgb(80, 240, 80), rgb(255, 230, 60)),
		corner = "vat",
		crown = "flask",
		heart = "leaves",
		glass = true,
		core = rgb(170, 255, 90),
	},
	{
		name = "DAMPFKESSEL",
		theme = theme(rgb(170, 100, 50), rgb(80, 52, 38), rgb(255, 150, 40), rgb(235, 190, 90)),
		corner = "chimney",
		crown = "gears",
		heart = "propeller",
		ribs = { count = 6, belly = 0.4, thick = 0.6 },
		core = rgb(255, 190, 70),
	},
	{
		name = "KRYO-KRISTALL",
		theme = theme(rgb(170, 195, 225), METAL, rgb(120, 215, 255), rgb(50, 110, 255)),
		corner = "crystal",
		crown = "shards",
		heart = "cloud",
		glass = true,
		core = rgb(190, 240, 255),
	},
	{
		name = "PLASMA-OFEN",
		theme = theme(rgb(92, 56, 48), DARK, rgb(255, 120, 20), rgb(255, 50, 25)),
		corner = "column",
		crown = "burst",
		heart = "reactor",
		ribs = { count = 6, belly = 0.8, thick = 0.8 },
		core = rgb(255, 190, 70),
	},
	{
		name = "MUTANTEN-TANK",
		theme = theme(
			rgb(100, 40, 140),
			rgb(50, 26, 78),
			rgb(160, 255, 40),
			rgb(255, 60, 170),
			SMOOTH
		),
		corner = "tentacle",
		crown = "eye",
		heart = "helix",
		glass = true,
		core = rgb(200, 255, 90),
	},
	{
		name = "TESLA-TURM",
		theme = theme(rgb(70, 74, 120), DARK, rgb(80, 130, 255), rgb(210, 235, 255)),
		corner = "coil",
		crown = "bolt",
		heart = "gyroscope",
		ribs = { count = 8, belly = 0, thick = 0.4 },
		core = rgb(190, 220, 255),
	},
	{
		name = "LASER-KÄFIG",
		theme = theme(rgb(225, 228, 240), BLACK, rgb(255, 40, 120), rgb(60, 240, 255)),
		corner = "laser",
		crown = "reactor",
		heart = "disco",
		ribs = { count = 12, belly = 0, thick = 0.2 },
		core = rgb(255, 120, 190),
	},
	{
		name = "VULKAN-SCHMIEDE",
		theme = theme(
			rgb(66, 50, 52),
			rgb(42, 34, 38),
			rgb(255, 65, 15),
			rgb(255, 195, 45),
			Enum.Material.Slate
		),
		corner = "rock",
		crown = "volcano",
		heart = "burst",
		ribs = { count = 6, belly = 0.6, thick = 1 },
		core = rgb(255, 160, 40),
	},
	{
		name = "PHARAONENGRAB",
		theme = theme(
			rgb(225, 185, 110),
			rgb(150, 105, 55),
			rgb(30, 220, 215),
			rgb(255, 190, 40),
			Enum.Material.Sandstone
		),
		corner = "obelisk",
		crown = "pyramid",
		heart = "gyroscope",
		ribs = { count = 8, belly = 0.1, thick = 0.7 },
		core = rgb(120, 255, 240),
	},
	{
		name = "ANTIMATERIE",
		theme = theme(rgb(44, 38, 66), BLACK, rgb(165, 70, 255), rgb(110, 255, 200)),
		corner = "cubes",
		crown = "gyroscope",
		heart = "cloud",
		ribs = { count = 8, belly = -0.3, thick = 0.4 },
		core = rgb(225, 120, 255),
	},
	{
		name = "GEISTERSCHLOSS",
		theme = theme(rgb(58, 52, 78), rgb(34, 30, 46), rgb(90, 255, 190), rgb(170, 90, 255)),
		corner = "totem",
		crown = "skull",
		heart = "portal",
		ribs = { count = 6, belly = 0.5, thick = 0.5 },
		core = rgb(180, 255, 220),
	},
	{
		name = "DRACHENHERZ",
		theme = theme(rgb(150, 26, 34), GOLD, rgb(255, 90, 20), rgb(255, 215, 70), SMOOTH),
		corner = "serpent",
		crown = "dragon",
		heart = "burst",
		ribs = { count = 8, belly = 0.8, thick = 0.7 },
		core = rgb(255, 80, 50),
	},
	{
		name = "PORTAL-TOR",
		theme = theme(rgb(78, 84, 116), BLACK, rgb(170, 50, 255), rgb(60, 255, 140)),
		corner = "gate",
		crown = "portal",
		heart = "galaxy",
		ribs = { count = 10, belly = 0, thick = 0.25 },
		core = rgb(150, 255, 190),
	},
	{
		name = "HIMMELSMASCHINE",
		theme = theme(rgb(245, 246, 252), GOLD, rgb(140, 210, 255), rgb(255, 215, 90), SMOOTH),
		corner = "wing",
		crown = "halo",
		heart = "gyroscope",
		ribs = { count = 8, belly = 0.4, thick = 0.5 },
		core = rgb(255, 245, 200),
	},
	{
		name = "GALAXIEN-SCHMIEDE",
		theme = theme(rgb(30, 34, 84), GOLD, rgb(80, 120, 255), rgb(255, 80, 200)),
		corner = "planet",
		crown = "galaxy",
		heart = "galaxy",
		glass = true,
		core = rgb(255, 225, 170),
	},
	{
		name = "SUPERNOVA",
		theme = theme(GOLD, rgb(130, 40, 20), rgb(255, 210, 60), rgb(255, 60, 90)),
		corner = "engine",
		crown = "nova",
		heart = "nova",
		ribs = { count = 8, belly = 0.6, thick = 0.7 },
		core = rgb(255, 250, 215),
	},
	{
		name = "SINGULARITÄT",
		theme = theme(rgb(14, 13, 20), GOLD, rgb(255, 120, 25), rgb(255, 235, 180)),
		corner = "claw",
		crown = "infinity",
		heart = "hole",
		ribs = { count = 8, belly = 0.2, thick = 0.6 },
		core = Color3.new(),
	},
}

MachineSkins.LIST = LIST

-- Point at an angle around the middle.
local function around(angle: number, radius: number, y: number): Vector3
	return Vector3.new(math.sin(angle) * radius, y, math.cos(angle) * radius)
end

-- Stepped platform with light rings.
local function platform(b: Brush)
	local t = b.theme
	W.drum(b, 7, 0.6, CFrame.new(0, 0.3, 0))
	W.drum(b, 7.1, 0.15, CFrame.new(0, 0.45, 0), t.accent, NEON)
	W.drum(b, 5.6, 1.2, CFrame.new(0, 0.6, 0), t.second)
	W.drum(b, 5.7, 0.15, CFrame.new(0, 1, 0), t.color, NEON)
	W.drum(b, 4.4, 2, CFrame.new(0, 1, 0))
	W.drum(b, 3.5, 0.2, CFrame.new(0, 2.05, 0), t.accent, NEON)
end

-- Lid above the core; the pipes of the hall end in it.
local function lid(b: Brush)
	local t = b.theme
	W.drum(b, 4.2, 1.2, CFrame.new(0, 11.6, 0))
	W.drum(b, 4.3, 0.3, CFrame.new(0, 11.5, 0), t.color, NEON)
	W.drum(b, 5.4, 1.2, CFrame.new(0, 12.8, 0), t.second)
	W.drum(b, 5.5, 0.35, CFrame.new(0, 12.7, 0), t.accent, NEON)
	W.drum(b, 3.6, 0.8, CFrame.new(0, 13.8, 0))
end

local function nameplate(b: Brush, text: string)
	local plate = CFrame.new(0, 1.9, -5.9) * CFrame.Angles(math.rad(12), 0, 0)
	local sign = W.box(b, Vector3.new(7, 1.5, 0.3), plate, DARK, Enum.Material.Metal)
	for _, side in { -1, 1 } do
		W.glow(b, Vector3.new(7.2, 0.14, 0.35), plate * CFrame.new(0, side * 0.78, 0))
	end
	Kit.text(sign, text, WHITE)
end

local function cage(b: Brush, ribs: Ribs)
	for i = 1, ribs.count do
		local angle = (i - 0.5) / ribs.count * math.pi * 2
		local side = W.move(b, CFrame.Angles(0, angle, 0))
		local low = Vector3.new(0, 1.1, -5)
		local high = Vector3.new(0, 12, -4.7)
		if ribs.thick < 0.3 then
			local tint = if i % 2 == 0 then b.theme.color else b.theme.accent
			W.bar(side, low, high, ribs.thick, tint, NEON)
		elseif ribs.belly == 0 then
			W.limb(side, { low, high }, ribs.thick)
		else
			W.limb(side, { low, Vector3.new(0, CORE, -5 - ribs.belly), high }, ribs.thick)
		end
	end
end

-- Builds the look of a level. `at` is the floor below the middle of the machine.
function MachineSkins.build(level: number, at: CFrame): Model
	level = math.clamp(level, 1, #LIST)
	local look = LIST[level]
	local t = look.theme
	local might = (level - 1) / (#LIST - 1)
	local b = W.new("Skin", at, t)
	platform(b)
	lid(b)
	nameplate(b, look.name)
	if look.ribs then
		cage(b, look.ribs)
	end
	if look.glass then
		local tube = W.drum(b, 3.5, 9.4, CFrame.new(0, CORE, 0), t.color, Enum.Material.Glass)
		tube.Transparency = 0.8
	end
	SkinCrowns.around(W.move(b, CFrame.new(0, CORE, 0)), look.heart, 3 + might * 0.6)

	local top = 17.4 + might * 3.9
	SkinCrowns.fit(b, look.crown, LID, top, 3.2 + might * 3)

	local tips = {}
	local height = 8 + might * 6.5
	for i = 0, 3 do
		local out = around(math.pi / 4 + i * math.pi / 2, 1, 0)
		local foot = CFrame.lookAlong(out * MachineSkins.CORNER, out)
		local corner = W.move(b, foot)
		tips[i + 1] = foot * PILLARS[look.corner](corner, height)
		-- Pipe from the lid into the pillar.
		local joint = Vector3.new(0, height * 0.5, 0)
		W.bar(corner, Vector3.new(0, 12.4, 3.6), joint, 0.5 + might * 0.4, t.second)
		if level % 2 == 0 then
			W.bar(corner, Vector3.new(0, 1, 3), Vector3.new(0, 0.6, 1), 0.4, t.accent, NEON)
		end
	end

	-- Extras of the better machines.
	if level >= 6 then
		W.spin(b, CFrame.new(0, 13.4, 0), 0.7, function(inner)
			W.ring(inner, CFrame.identity, 6.2 + might * 0.6, 16, 0.35)
			for i = 1, 4 do
				local place = CFrame.Angles(0, i * math.pi / 2, 0) * Vector3.new(0, 0, -7.2)
				W.ball(inner, 0.9, place, if i % 2 == 0 then t.accent else t.color)
			end
		end)
	end
	if level >= 13 then
		W.spin(b, CFrame.new(0, 3, 0), -0.9, function(inner)
			W.ring(inner, CFrame.identity, 6.3, 16, 0.25, t.color, NEON)
		end)
	end
	for i, tip in tips do
		if level >= 5 then
			W.arc(b, tip, Vector3.new(0, 12.8, 0))
		end
		if level >= 9 then
			W.arc(b, tip, Vector3.new(0, CORE, 0), t.accent)
		end
		if level >= 14 then
			W.arc(b, tip, tips[i % 4 + 1])
		end
		if level >= 11 then
			local foot = around(i * math.pi / 2, 6.4, 0.8)
			W.particles(b, foot, Kit.FIRE, 12, 1.6, 6)
		end
	end
	return b.skin
end

-- Size of the core of a level.
function MachineSkins.coreSize(level: number): number
	return 1.8 + (level - 1) / (#LIST - 1) * 0.9
end

return MachineSkins
