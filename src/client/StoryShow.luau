--!strict
-- The story that newcomers see before they appear in their lab: Professor Mutano breeds the strongest
-- creature of all times. The light goes out, something looks at him, it breaks out, wrecks his
-- laboratory and throws him to the stars. This file directs: when what happens, and where the camera
-- is. The actors and the set are in client/Story. Times are in seconds; a tap skips all of it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Beast = require(script.Parent.Story.Beast)
local BrickMesh = require(script.Parent.BrickMesh)
local Creatures = require(Shared.Creatures)
local Curve = require(script.Parent.Story.Curve)
local Director = require(script.Parent.Show.Director)
local Hybrids = require(Shared.Hybrids)
local Kit = require(script.Parent.Show.Kit)
local Lab = require(script.Parent.Story.Lab)
local Models = require(script.Parent.Scenery.Models)
local Professor = require(script.Parent.Story.Professor)
local Props = require(script.Parent.Show.Props)
local Score = require(script.Parent.Show.Score)
local Screen = require(script.Parent.Show.Screen)
local Ui = require(script.Parent.Ui)

type Point = Curve.Point

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local Angles = CFrame.Angles
local SECONDS = 33.8
-- When what happens.
local DESK, TURN, LEVER, PULL, CHARGE = 3.8, 7.4, 8.6, 10.2, 10.9
local DARK, ALONE, EYES, NOTICE, SLAP = 13.4, 14.1, 15.6, 16.5, 17.3
local RETREAT, BREAK, FEAR, STARE = 18.1, 19.6, 21.2, 22.4
local ROAR, WRECK, CHASE, STUMBLE, KICK = 23.7, 25.3, 26.7, 28, 29.2
local STAR, FACE, LEAP = 30.5, 31.1, 32.9

local TANK = Lab.TANK
local CLAW = Vector3.new(-1.8, 9.4, 3.2) -- where it hits the glass
local EYE_TO_EYE = Vector3.new(0, 10, -7) -- its head, more or less; see STARE
local STAR_AT = Vector3.new(70, 150, 190) -- where the professor ends up
local FLUID = Color3.fromRGB(99, 255, 122)
local PINK, CYAN = Color3.fromRGB(255, 90, 184), Color3.fromRGB(82, 232, 255)
local FIRE = Color3.fromRGB(255, 150, 80)
local NIGHT = Color3.fromRGB(16, 12, 44)
local BEAST = Hybrids.id("t_rex", "volcano_dragon", 9, Hybrids.ALL_PARTS)
local AWAY = CFrame.new(0, -3000, 0)
local PREPARE_SECONDS = 8 -- at most, for the things of the laboratory

local NAMES: { string } = {}
for _, list in { Professor.NAMES, Lab.NAMES } do
	for _, name in list do
		table.insert(NAMES, name)
	end
end

local PROFESSOR = "Professor Mutano"
-- `till`: so long his mouth moves.
local LINES: { { at: number, till: number?, name: string?, text: string, color: Color3 } } = {
	{ at = 0.5, text = "Tief im All, in einem geheimen Labor ...", color = CYAN },
	{
		at = DESK + 0.2,
		till = DESK + 1.5,
		name = PROFESSOR,
		text = "Hihihi! Nur noch EIN Tropfen DNA ...",
		color = WHITE,
	},
	{
		at = TURN + 0.1,
		till = TURN + 1.9,
		name = PROFESSOR,
		text = "Gleich habe ich das STÄRKSTE Wesen aller Zeiten!",
		color = WHITE,
	},
	{
		at = CHARGE + 0.5,
		till = CHARGE + 1.5,
		name = PROFESSOR,
		text = "JAAA! Wachse, mein Kleiner! WACHSE!",
		color = WHITE,
	},
	{
		at = ALONE + 0.2,
		till = ALONE + 1.1,
		name = PROFESSOR,
		text = "Huch? Wer hat das Licht ausgemacht?",
		color = WHITE,
	},
	{ at = EYES + 0.1, text = "...", color = Color3.fromRGB(255, 70, 60) },
	{
		at = RETREAT + 0.1,
		till = RETREAT + 1.1,
		name = PROFESSOR,
		text = "B-b-braves Tierchen ...?",
		color = WHITE,
	},
	{ at = ROAR - 0.05, text = "ROOOAAAR!!!", color = Color3.fromRGB(255, 110, 60) },
	{
		at = CHASE + 0.1,
		till = STUMBLE - 0.1,
		name = PROFESSOR,
		text = "HILFEEE! Böses Tierchen! BÖÖÖSES!",
		color = WHITE,
	},
	{ at = KICK + 0.1, name = PROFESSOR, text = "Ich komme wiedeeeeer ...", color = WHITE },
	{
		at = FACE,
		text = "Seitdem sind überall Mutanten los. Jetzt bist DU dran!",
		color = Color3.fromRGB(255, 212, 50),
	},
}

---------------------------------------------------------------------------
-- What the professor does: from that moment on he wants to hold himself like that. Everything that is
-- not named stays as it was, see Story.Professor for the words.

local ACTING: { { at: number, goal: { [string]: number }, face: { [string]: any }? } } = {
	-- He mixes: looks from one flask to the other, aims, pours ...
	{
		at = 0,
		goal = {
			armL = 1.1,
			armR = 1.25,
			elbowL = 0.7,
			elbowR = 0.8,
			outL = 0.2,
			outR = 0.2,
			brow = -0.3,
			lookX = 0.7,
			lookY = -0.3,
			turn = 0.25,
			nod = -0.12,
			laugh = 0.5,
		},
		face = { mouth = "grin", fists = true },
	},
	{ at = DESK + 0.7, goal = { lookX = -0.7, turn = -0.25, tilt = 0.12, laugh = 0 } },
	{
		at = DESK + 1.1,
		goal = { armR = 1.0, lean = 0.08, browUp = 0.12, lookX = 0.3, lookY = -0.6, turn = 0.1 },
		face = { lids = 1, mouth = "hm" },
	},
	{
		at = DESK + 1.4,
		goal = { armR = 2.05, elbowR = 0.5, outR = -0.25, lean = -0.12, tilt = 0.2 },
	},
	-- ... and it goes pop.
	{
		at = DESK + 2,
		goal = {
			lean = 0.26,
			armR = 1.3,
			outR = 0.5,
			outL = 0.5,
			browUp = 0.32,
			brow = 0.1,
			shock = 0.9,
			lookX = 0,
			lookY = 0,
			turn = 0,
			tilt = 0,
			nod = 0.15,
		},
		face = { lids = 0, mouth = "oh", dots = true, blinks = false },
	},
	{
		at = DESK + 2.5,
		goal = {
			lean = 0.16,
			nod = 0.38,
			laugh = 1,
			shock = 0,
			browUp = 0.1,
			brow = -0.3,
			armL = 1.5,
			armR = 1.6,
			elbowL = 1,
			elbowR = 1,
			outL = 0.4,
			outR = 0.4,
		},
		face = { mouth = "grin", dots = false, blinks = true },
	},
	-- He turns to his work and walks over, full of pride.
	{
		at = TURN - 0.25,
		goal = { laugh = 0, lean = -0.05, nod = 0, turn = -0.9, lookX = -1, browUp = 0.16 },
	},
	{
		at = TURN + 0.15,
		goal = {
			turn = 0,
			lookX = 0,
			lean = 0.06,
			nod = 0.1,
			browUp = 0,
			armL = 0.1,
			armR = 0.1,
			outL = 0.14,
			outR = 0.14,
			elbowL = 0.5,
			elbowR = 0.5,
		},
		face = { lids = 1 },
	},
	-- The lever: takes hold, leans back, throws his weight against it.
	{ at = LEVER, goal = { lean = -0.14 }, face = { lids = 0, fists = false } },
	{
		at = LEVER + 1.05,
		goal = { grabR = 1, grabL = 1, lean = 0.05, brow = -0.45 },
		face = { fists = true },
	},
	{
		at = PULL - 0.3,
		goal = { lean = 0.3, sink = 0.35, wide = 0.7, nod = 0.1 },
		face = { mouth = "clench" },
	},
	{ at = PULL, goal = { lean = -0.42, sink = 0.6, nod = -0.1 } },
	{
		at = PULL + 0.45,
		goal = { lean = 0.1, sink = 0, grabL = 0, grabR = 0, wide = 0, browUp = 0.2 },
		face = { mouth = "grin", fists = false },
	},
	-- Triumph in front of the tank.
	{
		at = CHARGE,
		goal = {
			armL = 2.7,
			armR = 2.7,
			outL = 0.45,
			outR = 0.45,
			elbowL = 0.35,
			elbowR = 0.35,
			lean = 0.14,
			nod = 0.3,
			laugh = 0.8,
			wide = 0.5,
			wind = 0.25,
			turn = 0,
			brow = -0.3,
		},
		face = { fists = true },
	},
	{ at = CHARGE + 1.6, goal = { armL = 2.2, armR = 2.9, turn = 0.4, laugh = 1, wind = 0.45 } },
	-- Dark. He freezes, then lowers his arms.
	{
		at = DARK,
		goal = {
			laugh = 0,
			wind = 0,
			lean = 0,
			nod = 0,
			armL = 2.2,
			armR = 2.2,
			sink = 0.2,
			turn = 0,
		},
		face = { mouth = "oh", fists = false },
	},
	{
		at = ALONE - 0.05,
		goal = {
			armL = 1.5,
			armR = 0.1,
			outL = 0.1,
			outR = 0.14,
			elbowL = 1.9,
			elbowR = 0.25,
			wide = 0,
			sink = 0,
			brow = 0.2,
			browUp = 0.1,
			lookX = 0.9,
			turn = 0.35,
			tilt = 0.16,
		},
		face = { mouth = "hm" },
	},
	{ at = ALONE + 0.75, goal = { lookX = -0.9, turn = -0.45, tilt = -0.12, browUp = 0.2 } },
	-- Something growls behind him.
	{
		at = EYES + 0.45,
		goal = {
			lookX = 0,
			turn = 0,
			tilt = 0,
			brow = 0.35,
			browUp = 0.3,
			shock = 0.25,
			shiver = 0.35,
			armL = 0.5,
			outL = 0.1,
			outR = 0.1,
			elbowL = 1.3,
			elbowR = 1.3,
			armR = 0.5,
			sink = 0.15,
		},
		face = { mouth = "clench", dots = true, blinks = false },
	},
	{ at = EYES + 0.75, goal = { lookX = 1 } },
	{ at = NOTICE, goal = { lookX = 0, shiver = 0.6, twist = 0.25, tip = 0.05 } },
	{
		at = SLAP,
		goal = {
			shock = 1,
			shiver = 1,
			twist = 0,
			tip = 0,
			lean = 0.3,
			brow = 0.5,
			browUp = 0.42,
			armL = 1.9,
			armR = 1.9,
			outL = 0.6,
			outR = 0.6,
			elbowL = 1.1,
			elbowR = 1.1,
			sink = 0,
		},
		face = { mouth = "scream" },
	},
	-- Hands up, one small step after the other, and never let it out of your eyes.
	{
		at = RETREAT,
		goal = {
			shock = 0.5,
			lean = 0.12,
			sink = 0.35,
			shiver = 0.9,
			armL = 1.35,
			armR = 1.35,
			outL = 0.25,
			outR = 0.25,
			elbowL = 0.9,
			elbowR = 0.9,
			browUp = 0.25,
		},
		face = { mouth = "clench" },
	},
	{
		at = BREAK - 0.25,
		goal = { armL = 2.2, armR = 2.2, elbowL = 1.7, elbowR = 1.7, lean = 0.3 },
	},
	-- The blast throws him on his backside, and he crawls away.
	{
		at = BREAK,
		goal = { lean = 0.75, wind = 1, flail = 1, shock = 1, browUp = 0.42, nod = 0 },
		face = { mouth = "scream" },
	},
	{
		at = BREAK + 0.35,
		goal = {
			sink = 2.0,
			back = 1.7,
			lean = 0.5,
			flail = 0,
			wind = 0.2,
			grabL = 1,
			grabR = 1,
			wide = 0.5,
		},
	},
	{ at = FEAR, goal = { shock = 0.7, browUp = 0.36 }, face = { mouth = "clench" } },
	{ at = FEAR + 0.6, goal = { lean = 0.62 }, face = { mouth = "oh" } },
	-- The roar nearly blows him away.
	{
		at = ROAR,
		goal = {
			grabL = 0,
			grabR = 0,
			armL = 2.0,
			armR = 2.0,
			elbowL = 1.5,
			elbowR = 1.5,
			outL = 0,
			outR = 0,
			wind = 1,
			lean = 0.7,
			shiver = 1,
			tilt = 0.2,
		},
		face = { mouth = "scream", lids = 0 },
	},
	{
		at = WRECK,
		goal = {
			wind = 0.2,
			lean = -0.35,
			back = 0,
			sink = 1.3,
			armL = 2.8,
			armR = 2.8,
			elbowL = 1.6,
			elbowR = 1.6,
			nod = -0.3,
			tilt = 0,
		},
	},
	-- He runs.
	{
		at = CHASE - 0.02,
		goal = {
			sink = 0,
			lean = -0.34,
			flail = 0.9,
			armL = 2.5,
			armR = 2.5,
			elbowL = 0.5,
			elbowR = 0.5,
			outL = 0.3,
			outR = 0.3,
			wind = 0.6,
			shiver = 0.2,
			nod = 0.25,
			wide = 0,
			shock = 0.7,
		},
		face = { mouth = "scream" },
	},
	{ at = CHASE + 0.65, goal = { turn = 1.15, tilt = 0.1, lookX = 1, twist = 0.3 } },
	{ at = CHASE + 1.05, goal = { turn = 0, tilt = 0, lookX = 0, twist = 0 } },
	-- He trips, and slides on his stomach.
	{
		at = STUMBLE,
		goal = {
			lean = -1.25,
			sink = 2.0,
			back = -1.1,
			flail = 0.35,
			armL = 2.7,
			armR = 2.7,
			nod = 0.75,
			wind = 0,
			shock = 1,
		},
		face = { mouth = "oh" },
	},
	{
		at = STUMBLE + 0.5,
		goal = { flail = 0, turn = 1.3, nod = 0.5, twist = 0.35, lookX = 1, shiver = 1 },
		face = { mouth = "clench" },
	},
	{
		at = KICK - 0.25,
		goal = { lean = 0.1, sink = 0, back = 0, flail = 1, turn = 0, twist = 0, lookX = 0 },
		face = { mouth = "scream" },
	},
	{ at = KICK, goal = { outL = 0.9, outR = 0.9, nod = 0.2, wind = 0.5 } },
}

-- His way over the floor.
local WALK_X: { Point } = {
	{ at = 0, to = -16 },
	{ at = TURN + 0.1, to = -16 },
	{ at = LEVER - 0.001, to = -7.5 },
	{ at = LEVER, to = 3, ease = "cut" },
	{ at = LEVER + 1.15, to = 11.5 },
	{ at = PULL, to = 11.5 },
	{ at = PULL + 0.35, to = 10.4 },
	{ at = CHARGE, to = 7, ease = "cut" },
	{ at = ALONE - 0.05, to = 3.3, ease = "cut" },
	{ at = RETREAT, to = 3 },
	{ at = BREAK, to = 3.4 },
	{ at = BREAK + 0.5, to = 4, ease = "brake" },
	{ at = CHASE - 0.02, to = 0, ease = "cut" },
}
local WALK_Z: { Point } = {
	{ at = 0, to = -1.6 },
	{ at = TURN + 0.1, to = -1.6 },
	{ at = LEVER - 0.001, to = -4 },
	{ at = LEVER, to = -5, ease = "cut" },
	{ at = LEVER + 1.15, to = -5.6 },
	{ at = PULL, to = -5.6 },
	{ at = PULL + 0.35, to = -3.7 },
	{ at = CHARGE, to = -5.5, ease = "cut" },
	{ at = ALONE - 0.05, to = -6, ease = "cut" },
	{ at = SLAP, to = -6 },
	{ at = SLAP + 0.4, to = -7.3, ease = "brake" },
	{ at = RETREAT, to = -7.3 },
	{ at = BREAK, to = -10.5, ease = "flow" },
	{ at = BREAK + 0.5, to = -13.5, ease = "brake" },
	{ at = STARE, to = -17.5, ease = "flow" },
	{ at = ROAR, to = -17.5 },
	{ at = WRECK, to = -19, ease = "flow" },
	{ at = CHASE - 0.02, to = -13, ease = "cut" },
	{ at = STUMBLE, to = -31, ease = "flow" },
	{ at = STUMBLE + 0.45, to = -35, ease = "brake" },
}
local WALK_YAW: { Point } = {
	{ at = 0, to = 0.15 },
	{ at = TURN, to = 0.15 },
	{ at = TURN + 0.4, to = -1.3 },
	{ at = LEVER, to = -1.5, ease = "cut" },
	{ at = LEVER + 1.15, to = -1.75 },
	{ at = PULL, to = -1.75 },
	{ at = PULL + 0.35, to = -2.2 },
	{ at = CHARGE, to = 2.95, ease = "cut" },
	{ at = ALONE - 0.05, to = 0.12, ease = "cut" },
	{ at = NOTICE, to = 0.12 },
	{ at = SLAP, to = 0.95 },
	{ at = SLAP + 0.35, to = 2.75, ease = "brake" },
	{ at = CHASE - 0.02, to = 0, ease = "cut" },
}

-- The way of the beast, and how large it is.
local GROWTH: { Point } = {
	{ at = 0, to = 0.34 },
	{ at = CHARGE, to = 0.34 },
	{ at = DARK, to = 0.5 },
	{ at = BREAK, to = 0.6 },
	{ at = BREAK + 0.7, to = 0.95, ease = "brake" },
	{ at = ROAR, to = 1 },
	{ at = ROAR + 0.3, to = 1.35, ease = "brake" },
	{ at = ROAR + 0.55, to = 1.35 },
	{ at = ROAR + 0.85, to = 1.75, ease = "brake" },
	{ at = ROAR + 1.05, to = 1.75 },
	{ at = ROAR + 1.4, to = 2.1, ease = "brake" },
	{ at = FACE, to = 2.7, ease = "cut" },
}
local BEAST_Z: { Point } = {
	{ at = 0, to = 9 },
	{ at = BREAK + 0.55, to = 9 },
	{ at = STARE - 0.1, to = -1, ease = "flow" },
	{ at = CHASE, to = -1 },
	{ at = STUMBLE + 0.1, to = -13 },
	{ at = KICK - 0.35, to = -12 },
	{ at = KICK, to = -21, ease = "rush" },
	{ at = FACE, to = 2, ease = "cut" },
	{ at = LEAP, to = 4 },
	{ at = SECONDS, to = -24, ease = "rush" },
}
local BEAST_Y: { Point } = {
	{ at = 0, to = 3 },
	{ at = BREAK + 1.9, to = 3 },
	{ at = BREAK + 2.2, to = 0, ease = "rush" },
}
local BEAST_YAW: { Point } = {
	{ at = 0, to = 0.5 },
	{ at = CHARGE, to = -0.3 },
	{ at = BREAK, to = 0 },
	{ at = WRECK - 0.1, to = 0 },
	{ at = WRECK + 0.1, to = -0.35 }, -- winds up
	{ at = CHASE - 0.15, to = math.pi * 2 },
	{ at = FACE, to = math.pi * 2 + 0.45, ease = "cut" },
	{ at = FACE + 1, to = math.pi * 2 },
}

local StoryShow = {}

local stop: (() -> ())? = nil

-- Builds everything beforehand, behind a black screen. Yields.
function StoryShow.prepare()
	local left = #NAMES
	task.spawn(function()
		for _, name in NAMES do
			pcall(Models.get, name)
			left -= 1
		end
	end)
	local def = Creatures.get(BEAST)
	local pieces = Kit.pieces(def)
	local pinned: { [string]: boolean } = {}
	for _, name in pieces do
		pinned[name] = true
	end
	BrickMesh.pin(pinned)
	for _, name in pieces do
		BrickMesh.get(name) -- starts the work
	end
	local latest = os.clock() + PREPARE_SECONDS
	while left > 0 and os.clock() < latest do
		task.wait()
	end
end

---------------------------------------------------------------------------

-- Dark edges that close in on the picture and pulsate with the heart.
local function buildEdges(root: Frame): (strength: number, color: Color3) -> ()
	local frames: { Frame } = {}
	for index, turn in { 0, 90, 180, 270 } do
		local upright = index % 2 == 0
		local frame = Ui.new("Frame", {
			AnchorPoint = Vector2.new(if index == 3 then 1 else 0, if index == 4 then 1 else 0),
			BackgroundColor3 = BLACK,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(if index == 3 then 1 else 0, if index == 4 then 1 else 0),
			Size = if upright then UDim2.fromScale(1, 0.42) else UDim2.fromScale(0.36, 1),
			ZIndex = 2,
			Parent = root,
		}, {
			Ui.new("UIGradient", { Rotation = turn, Transparency = NumberSequence.new(0, 1) }),
		})
		frames[index] = frame
	end
	return function(strength, color)
		for _, frame in frames do
			frame.BackgroundColor3 = color
			frame.BackgroundTransparency = 1 - math.clamp(strength, 0, 1)
		end
	end
end

-- Box at the bottom in which the story is told.
local function buildSpeech(root: Frame): (time: number) -> ()
	local box = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = Color3.fromRGB(14, 12, 40),
		BackgroundTransparency = 0.15,
		Position = UDim2.fromScale(0.5, 0.9),
		Size = UDim2.fromScale(0.86, 0.13),
		Visible = false,
		ZIndex = 6,
		Parent = root,
	}, {
		Ui.corner(18),
		Ui.stroke(WHITE, 3),
		Ui.sizeLimit(Vector2.new(0, 56), Vector2.new(980, 120)),
	})
	local name = Ui.tileLabel("", 30, {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromOffset(20, -2),
		Size = UDim2.fromScale(0.7, 0.36),
		TextColor3 = FLUID,
		ZIndex = 7,
		Parent = box,
	})
	local words = Ui.tileLabel("", 44, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.54),
		Size = UDim2.new(1, -36, 0.66, 0),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
		Parent = box,
	})
	local shown = 0
	return function(time)
		local index = shown
		while index < #LINES and LINES[index + 1].at <= time do
			index += 1
		end
		if index ~= shown then
			shown = index
			local line = LINES[index]
			box.Visible = true
			name.Text = line.name or ""
			words.Text = line.text
			words.TextColor3 = line.color
			Ui.popIn(box, 0.7)
		end
	end
end

-- The whole list of shots. A scene begins with a cut and ends where the next one begins.
type Scene = { at: number, shots: { Director.Shot } }
local function joined(scenes: { Scene }): { Director.Shot }
	local list: { Director.Shot } = {}
	for index, scene in scenes do
		for number, shot in scene.shots do
			local copy = table.clone(shot)
			copy.at = (scene.at + shot.at) / SECONDS
			if number == 1 and index > 1 then
				-- The camera stands still until the cut.
				local before = table.clone(list[#list])
				before.at, before.ease = copy.at - 1e-5, "flow"
				table.insert(list, before)
				copy.ease = "cut"
			end
			table.insert(list, copy)
		end
	end
	return list
end

-- Where the camera is; times count from the cut. turn: 0 looks at the tank from the front, more goes
-- to the side of the lever.
local function scenes(): { Scene }
	local v = Vector3.new
	return {
		-- Out of the bubbles, back into the large, quiet room.
		{
			at = 0,
			shots = {
				{
					at = 0,
					look = TANK + v(0, 2, 0),
					far = 15,
					high = -2,
					turn = 0.5,
					lens = 46,
					roll = 0.05,
				},
				{ at = DESK, look = v(-3, 8, 4), far = 47, high = 5, turn = -0.2, lens = 58 },
			},
		},
		{
			at = DESK,
			shots = {
				{ at = 0, look = v(-16, 6.6, -1.6), far = 15, high = 1, turn = 0.5, lens = 52 },
				{
					at = 1.9,
					look = v(-16, 7.2, -1.6),
					far = 9.5,
					high = -0.4,
					turn = 0.16,
					lens = 52,
				},
				{
					at = 2.15,
					look = v(-16, 7.4, -1.6),
					far = 12,
					high = -1,
					turn = 0.1,
					lens = 58,
					ease = "flow",
				},
				{
					at = TURN - DESK,
					look = v(-16, 7.2, -1.6),
					far = 11,
					high = -1.5,
					turn = -0.15,
					lens = 54,
				},
				{
					at = LEVER - DESK,
					look = v(-8, 7.2, -2.5),
					far = 17,
					high = -1,
					turn = 0.3,
					lens = 54,
				},
			},
		},
		{
			at = LEVER,
			shots = {
				{ at = 0, look = v(8.5, 6, -4.6), far = 19, high = 1, turn = 0.5, lens = 50 },
				{
					at = PULL - LEVER,
					look = v(12, 6, -5),
					far = 12.5,
					high = -1,
					turn = 0.62,
					lens = 50,
				},
				{
					at = PULL - LEVER + 0.3,
					look = v(11.4, 5.4, -4),
					far = 14,
					high = 0,
					turn = 0.56,
					lens = 56,
					roll = -0.07,
					ease = "flow",
				},
			},
		},
		-- Behind his back, in front of the tank.
		{
			at = CHARGE,
			shots = {
				{ at = 0, look = v(1, 9, 6), far = 27, high = -4, turn = 0.22, lens = 60 },
				{
					at = DARK - CHARGE,
					look = v(1, 10, 6),
					far = 20,
					high = -4.5,
					turn = 0.02,
					lens = 64,
					roll = 0.05,
				},
			},
		},
		-- Alone in the dark. Something is behind him.
		{
			at = ALONE,
			shots = {
				{ at = 0, look = v(0.8, 7.5, -5), far = 12.5, high = -0.2, turn = -0.1, lens = 50 },
				{
					at = SLAP - ALONE - 0.05,
					look = v(0.7, 7.9, -4),
					far = 9.6,
					high = -0.6,
					turn = -0.1,
					lens = 50,
				},
				{
					at = SLAP - ALONE + 0.12,
					look = v(0.4, 8.4, -2),
					far = 13.5,
					high = -1.4,
					turn = -0.1,
					lens = 64,
					roll = 0.07,
					ease = "flow",
				},
				{
					at = RETREAT - ALONE,
					look = v(0.4, 8.4, -2),
					far = 13,
					high = -1.4,
					turn = -0.14,
					lens = 64,
					roll = 0.04,
				},
			},
		},
		{
			at = RETREAT,
			shots = {
				{ at = 0, look = v(0.5, 8, -2.5), far = 17, high = -0.5, turn = -1.02, lens = 56 },
				{ at = 0.9, look = v(0.5, 8, -3.5), far = 17, high = -0.8, turn = -0.9, lens = 56 },
				{
					at = BREAK - RETREAT,
					look = v(-0.5, 9, 1),
					far = 13,
					high = -1.5,
					turn = -0.5,
					lens = 50,
					roll = -0.06,
					ease = "rush",
				},
			},
		},
		-- Low, behind him: it comes out of the smoke.
		{
			at = BREAK,
			shots = {
				{ at = 0, look = v(0, 9, 5), far = 31, high = -6.5, turn = -0.1, lens = 62 },
				{
					at = 0.35,
					look = v(0, 9, 5),
					far = 35,
					high = -7,
					turn = -0.1,
					lens = 76,
					ease = "brake",
				},
				{
					at = FEAR - BREAK,
					look = v(0, 9, 0),
					far = 25,
					high = -7,
					turn = -0.08,
					lens = 66,
				},
			},
		},
		-- Over its feet to his face.
		{
			at = FEAR,
			shots = {
				{
					at = 0,
					look = v(5.2, 4.7, -18.6),
					far = 14,
					high = 2.6,
					turn = math.pi + 0.25,
					lens = 50,
				},
				{
					at = STARE - FEAR,
					look = v(5.3, 4.8, -20.8),
					far = 9,
					high = 1.6,
					turn = math.pi + 0.2,
					lens = 50,
				},
			},
		},
		-- Eye to eye. `look` follows its head, see below.
		{
			at = STARE,
			shots = {
				{ at = 0, look = EYE_TO_EYE, far = 14, high = -2.5, turn = 0.75, lens = 46 },
				{
					at = ROAR - STARE,
					look = EYE_TO_EYE,
					far = 10,
					high = -2,
					turn = 0.16,
					lens = 40,
				},
			},
		},
		{
			at = ROAR,
			shots = {
				{ at = 0, look = v(0.5, 10, -3), far = 25, high = -7, turn = 0.1, lens = 62 },
				{
					at = 0.3,
					look = v(0.5, 12, -3),
					far = 31,
					high = -10,
					turn = 0.14,
					lens = 76,
					ease = "flow",
				},
				{
					at = WRECK - ROAR,
					look = v(0, 17, -2),
					far = 37,
					high = -15,
					turn = 0.3,
					lens = 80,
					roll = 0.06,
				},
			},
		},
		-- From high above: everything flies apart.
		{
			at = WRECK,
			shots = {
				{ at = 0, look = v(0, 10, 4), far = 62, high = 36, turn = 0.75, lens = 64 },
				{
					at = CHASE - WRECK,
					look = v(0, 11, 2),
					far = 70,
					high = 24,
					turn = 0.2,
					lens = 68,
					ease = "flow",
				},
			},
		},
		-- In front of him, and always a little faster.
		{
			at = CHASE,
			shots = {
				{ at = 0, look = v(0, 8, -12), far = 18, high = -4, turn = 0.22, lens = 70 },
				{
					at = STUMBLE - CHASE,
					look = v(0, 8, -30),
					far = 17,
					high = -4.5,
					turn = -0.12,
					lens = 72,
					ease = "flow",
				},
				{
					at = STUMBLE - CHASE + 0.4,
					look = v(0, 6.5, -33),
					far = 15,
					high = -4,
					turn = -0.3,
					lens = 66,
					ease = "soft",
				},
				{
					at = KICK - CHASE,
					look = v(0, 8, -32),
					far = 17,
					high = -5,
					turn = -0.36,
					lens = 74,
					ease = "flow",
				},
			},
		},
		-- After him into the sky.
		{
			at = KICK,
			shots = {
				{ at = 0, look = v(0, 9, -32), far = 22, high = -6, lens = 66 },
				{ at = 0.45, look = v(25, 86, 46), far = 46, high = -34, lens = 62, ease = "flow" },
				{
					at = 0.95,
					look = v(49, 134, 128),
					far = 62,
					high = -44,
					lens = 54,
					ease = "flow",
				},
				{ at = FACE - KICK, look = STAR_AT, far = 130, high = -95, lens = 46 },
			},
		},
		{
			at = FACE,
			shots = {
				{ at = 0, look = v(0, 18, -2), far = 52, high = -13, turn = 0.5, lens = 66 },
				{
					at = LEAP - FACE,
					look = v(0, 20, -6),
					far = 36,
					high = -14,
					turn = 0,
					lens = 70,
				},
				{
					at = SECONDS - FACE,
					look = v(0, 19, -14),
					far = 30,
					high = -11,
					lens = 84,
					ease = "flow",
				},
			},
		},
	}
end

-- Calls `done` once, when it is over or was skipped. `prepare` must have run before.
function StoryShow.play(done: () -> ())
	StoryShow.cancel()
	local gui = Ui.screen("Story", 950)
	gui.ScreenInsets = Enum.ScreenInsets.None -- also beside the notch of a phone
	local root: Frame = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	local home, tone, bloom, clear = Screen.home("Story")
	local def = Creatures.get(BEAST)
	local stage = Screen.stage(home, root, tone, { Kit.themeOf(def), Kit.themeOf(def) })
	stage.mirror = false
	stage.glow = 0.45
	stage.sky = NIGHT
	Screen.room(home, NIGHT)
	local edges = buildEdges(root)
	Screen.bars(root)
	local giveBack = Screen.take()
	Score.open()
	local speech = buildSpeech(root)
	Ui.label("Tippen zum Überspringen", 14, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.9625),
		Size = UDim2.new(0.8, 0, 0, 18),
		TextColor3 = Color3.fromRGB(150, 155, 180),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 7,
		Parent = root,
	})

	local connection: RBXScriptConnection? = nil
	local over = false
	local props = Props.new(home)
	local lab: Lab.Lab? = nil
	local function finish()
		if over then
			return
		end
		over = true
		stop = nil
		if connection then
			connection:Disconnect()
		end
		-- White for a moment, then the player stands in the lab.
		local white = Ui.new("Frame", {
			BackgroundColor3 = WHITE,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 20,
			Parent = gui,
		})
		root:Destroy()
		props.close()
		Score.close()
		if lab then
			lab.close()
		end
		giveBack()
		clear()
		BrickMesh.pin(nil)
		for _, name in NAMES do
			Models.drop(name)
		end
		local fade = TweenService:Create(
			white,
			TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ BackgroundTransparency = 1 }
		)
		fade.Completed:Once(function()
			gui:Destroy()
		end)
		fade:Play()
		done()
	end
	stop = finish
	Ui.button("", BLACK, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 15,
		Parent = root,
	}, finish):ClearAllChildren()

	-- Everything from here on may fail without harm, see the end.
	local function direct(): (now: number, dt: number, time: number) -> ()
		local random = Random.new(5)
		local hero = Professor.new(props) -- first, so that he is ready first
		local set = Lab.new(home, props, { burst = BREAK, roof = ROAR + 0.35, wreck = WRECK })
		lab = set
		local mood = set.mood
		local flasks = { props.move("intro_flaska", 1), props.move("intro_flaskb", 1) }
		local claw = props.move("intro_claw", 1.05)
		local beast = Beast.new(home, def, function(at, size)
			Score.play("hit", math.min(0.35 + size * 0.3, 0.9), 1 - size * 0.12)
			Kit.hit(stage, 0.45 + size * 0.45)
			set.puff(at, 5)
			set.shock(0.5 + size * 0.3)
		end)
		local drive = beast.drive

		local function splinters(at: Vector3, count: number, speed: number, a: Color3, b: Color3)
			Kit.burst(stage, at, count, speed, function(index)
				local size =
					Vector3.new(random:NextNumber(0.4, 1.6), 0.25, random:NextNumber(0.4, 1.6))
				return size, if index % 2 == 0 then a else b
			end)
		end
		local function rubble(count: number, from: Vector3, wide: number, speed: number)
			for _ = 1, count do
				local off =
					Vector3.new(random:NextNumber(-wide, wide), 0, random:NextNumber(-wide, wide))
				local push = Vector3.new(
					random:NextNumber(-speed, speed),
					random:NextNumber(0, speed),
					-random:NextNumber(0, speed)
				)
				set.rubble(from + off, push)
			end
		end

		local twinkles = { Kit.part(home, Vector3.one, WHITE), Kit.part(home, Vector3.one, WHITE) }
		for _, part in twinkles do
			part.Transparency = 1
		end

		-------------------------------------------------------------------
		-- What happens once

		local list = scenes()
		local shots = joined(list)
		local beats: { Director.Beat } = {}
		local function beat(at: number, run: () -> ())
			table.insert(beats, { at = at / SECONDS, run = run })
		end
		local function cue(at: number, sound: string, volume: number?, speed: number?)
			beat(at, function()
				Score.play(sound, volume, speed)
			end)
		end
		beat(0, function()
			Score.bed("lab")
		end)
		-- The quiet heart in the tank.
		for _, at in { 0.9, 1.15, 2.5, 2.75 } do
			cue(at, "beat", 0.5, 0.9)
		end
		cue(DESK + 1.45, "pop", 0.7)
		cue(DESK + 1.75, "pop", 0.8, 1.2)
		beat(DESK + 2, function()
			Score.play("pop", 1, 1.3)
			Score.play("ice", 0.4)
			Kit.hit(stage, 0.5)
			splinters(hero.hands[1] + Vector3.new(0, 2.4, 1.5), 12, 9, PINK, CYAN)
		end)
		beat(PULL + 0.2, function()
			Score.play("clank")
			Score.play("zap")
			Kit.hit(stage, 0.8)
			set.sparks(set.knob - Vector3.yAxis * 2, 22)
			Score.rise("riseHuge", DARK - PULL - 0.2)
		end)
		cue(CHARGE + 0.2, "charge", 0.8)
		for _, at in { CHARGE + 0.8, CHARGE + 1.5, CHARGE + 2 } do
			beat(at, function()
				Score.play("zap", 0.8)
				Score.play("beat")
				Kit.hit(stage, 0.5)
				set.sparks(Vector3.new(if random:NextNumber() < 0.5 then -13 else 13, 12, 16), 16)
			end)
		end
		-- All light goes out, and nothing can be heard but a heart.
		beat(DARK, function()
			Score.hush(0.15)
			Score.play("drop", 1.1)
			Kit.hit(stage, 0.7)
			set.sparks(Vector3.new(0, 17, 6), 30)
		end)
		beat(ALONE, function()
			Score.bed("space", 0.9)
		end)
		for _, at in { ALONE + 0.35, EYES - 0.55, EYES + 0.25, EYES + 0.85, EYES + 1.35 } do
			cue(at, "beat", 1)
			cue(at + 0.2, "beat", 0.7, 0.85)
		end
		cue(EYES + 0.3, "roar", 0.32, 0.62) -- it growls
		beat(SLAP, function()
			Score.play("slam", 0.9)
			Score.play("crack", 1.6)
			Score.play("glass", 0.6)
			Kit.hit(stage, 2)
			Kit.flash(stage, Color3.fromRGB(150, 20, 24), 0.35)
			set.crack(5)
			set.shock(1)
			hero.hop(13)
			splinters(CLAW - Vector3.zAxis * 0.8, 8, 7, FLUID, WHITE)
		end)
		for index, at in { RETREAT + 0.45, RETREAT + 0.95, RETREAT + 1.3 } do
			beat(at, function()
				Score.play("crack", 1.3)
				Score.play("beat")
				Kit.hit(stage, 0.5 + index * 0.25)
				set.crack(5 + index * 4)
				splinters(CLAW - Vector3.zAxis * 0.8, 3, 6, FLUID, WHITE)
			end)
		end
		beat(RETREAT + 0.5, function()
			Score.rise("whoosh", BREAK - RETREAT - 0.5)
		end)
		beat(BREAK, function()
			Score.play("nova")
			Score.play("glass", 1.5)
			Kit.flash(stage, FLUID:Lerp(WHITE, 0.5), 0.5)
			Kit.hit(stage, 2.6)
			Kit.wave(stage, TANK + Vector3.yAxis * 9, FLUID, 80, 0.9)
			splinters(TANK + Vector3.yAxis * 9, 80, 44, Color3.fromRGB(180, 255, 215), FLUID)
			set.shatter()
			set.shock(2)
			set.puff(TANK + Vector3.new(0, 1, -5), 26)
			rubble(5, TANK + Vector3.new(0, 15, -4), 5, 16)
			hero.hop(17)
		end)
		cue(FEAR + 0.3, "roar", 0.3, 0.6)
		-- Head to head: first the breath, then a moment of nothing.
		beat(STARE, function()
			local head = beast.head
			for _, shot in shots do
				if shot.look == EYE_TO_EYE then
					shot.look = Vector3.new(0, head.Y - 0.6, head.Z)
				end
			end
		end)
		for _, at in { STARE + 0.25, STARE + 0.75 } do
			beat(at, function()
				beast.breathe(9)
				Score.play("whip", 0.25, 0.5)
				Score.play("beat", 1)
			end)
		end
		beat(ROAR, function()
			Score.play("roar", 1.4)
			Score.play("nova", 0.5)
			Kit.hit(stage, 2.2)
			Kit.speedLines(root, FIRE)
			beast.breathe(22)
		end)
		for index, at in { ROAR + 0.3, ROAR + 0.6, ROAR + 1.05 } do
			beat(at, function()
				Score.play("slam", 0.7 + index * 0.1, 1.1 - index * 0.1)
				Kit.hit(stage, 1 + index * 0.4)
				set.shock(1.5)
				rubble(3, Vector3.new(0, 24, -8), 16, 12)
				set.sparks(Vector3.new(random:NextNumber(-14, 14), 20, -2), 20)
				set.puff(Vector3.new(random:NextNumber(-10, 10), 0, -6), 8)
			end)
		end
		for index, at in { WRECK + 0.15, WRECK + 0.5, WRECK + 0.85 } do
			beat(at, function()
				Score.play(if index == 1 then "nova" else "slam")
				if index == 2 then
					Score.play("lava", 0.8)
				end
				Kit.hit(stage, 2.3 - index * 0.3)
				local side = if index == 2 then 24 elseif index == 3 then -24 else 0
				splinters(Vector3.new(side, 10, 18), 30, 50, Color3.fromRGB(255, 160, 60), WHITE)
				set.sparks(Vector3.new(side * 0.8, 9, 14), 30)
				set.puff(Vector3.new(side * 0.7, 1, 12), 16)
				rubble(4, Vector3.new(side * 0.6, 14, 8), 8, 26)
			end)
		end
		cue(CHASE, "thunder", 0.5)
		beat(STUMBLE + 0.15, function()
			Score.play("pop", 1, 0.7)
			Score.play("hit", 0.5)
			Kit.hit(stage, 0.8)
			set.puff(hero.heart * Vector3.new(1, 0, 1), 10)
		end)
		beat(STUMBLE + 0.5, function()
			Score.play("roar", 0.35, 0.65)
			beast.breathe(10)
		end)
		beat(KICK - 0.35, function()
			Score.play("whip", 1.2, 0.8)
			hero.hop(20)
		end)
		beat(KICK, function()
			Score.play("launch", 1.1)
			Score.play("hit")
			Kit.hit(stage, 2.4)
			Kit.flash(stage, WHITE, 0.3)
			Kit.speedLines(root, WHITE)
			set.puff(Vector3.new(0, 0, -34), 20)
		end)
		cue(STAR, "bell", 1, 1.7)
		beat(FACE + 0.75, function()
			Score.play("roar", 1.4, 0.9)
			Kit.hit(stage, 1.5)
			Kit.speedLines(root, FIRE)
			beast.breathe(24)
		end)
		cue(FACE + 0.25, "thunder", 0.7)
		beat(LEAP + 0.1, function()
			Score.play("launch")
			Score.play("slam")
			Kit.speedLines(root, FIRE)
		end)
		table.sort(beats, function(a, b)
			return a.at < b.at
		end)

		-------------------------------------------------------------------
		-- What happens all the time

		local nextCue = 1
		local function moveProfessor(time: number, dt: number)
			while nextCue <= #ACTING and ACTING[nextCue].at <= time do
				local cued = ACTING[nextCue]
				nextCue += 1
				for key, value in cued.goal do
					(hero.goal :: any)[key] = value
				end
				for key, value in cued.face or {} do
					(hero :: any)[key] = value
				end
			end
			hero.talks = false
			for _, line in LINES do
				if line.till and time >= line.at and time < line.till then
					hero.talks = true
				end
			end
			if time < KICK then
				local x, z = Curve.at(WALK_X, time), Curve.at(WALK_Z, time)
				if time > CHASE and time < STUMBLE then
					x += math.sin((time - CHASE) * 6) * 1.3
				end
				hero.flies = false
				hero.place = CFrame.new(x, 0, z) * Angles(0, Curve.at(WALK_YAW, time), 0)
			else
				local way = (time - KICK) / (STAR - KICK)
				hero.flies = true
				if way < 1 then
					local from = Vector3.new(0, 7, -33)
					local at = from:Lerp(STAR_AT, way ^ 0.8)
						+ Vector3.yAxis * math.sin(way * math.pi) * 30
					hero.place = CFrame.new(at) * Angles(time * 10, time * 3, 0)
				else
					hero.place = AWAY
				end
			end
			-- What his hands hold, and what he looks at.
			if time < BREAK then
				hero.holdR = set.knob
				hero.holdL = set.knob - Vector3.yAxis * 0.9
			else
				-- On the floor beside him.
				hero.holdL = hero.place * Vector3.new(-1.9, 0.25, 3)
				hero.holdR = hero.place * Vector3.new(1.9, 0.25, 3)
			end
			if time > LEVER + 0.9 and time < PULL then
				hero.watch = set.knob
			elseif time > CHARGE and time < DARK then
				hero.watch = TANK + Vector3.yAxis * 10
			elseif time > NOTICE and time < WRECK then
				hero.watch = beast.head
			else
				hero.watch = nil
			end
			hero.step(time, dt)
			local pour = Kit.smooth(DESK + 1.4, DESK + 1.75, time)
				* (1 - Kit.smooth(DESK + 2, DESK + 2.25, time))
			for index, flask in flasks do
				if time < LEVER then
					local tilt = if index == 2 then pour * 1.9 else -0.12 * pour
					flask.put(CFrame.new(hero.hands[index]) * Angles(0, 0, tilt))
				else
					flask.put(AWAY)
				end
			end
		end

		local function moveBeast(time: number, dt: number)
			drive.size = Curve.at(GROWTH, time)
			drive.yaw = Curve.at(BEAST_YAW, time)
			drive.swims = time < BREAK
			drive.place = if drive.swims
				then Vector3.new(0, 9.8, TANK.Z)
				else Vector3.new(0, Curve.at(BEAST_Y, time), Curve.at(BEAST_Z, time))
			local pulse = Curve.pulse
			drive.roar = math.max(
				pulse(time, CHARGE + 1.4, 0.3, 0.3, 0.4) * 0.5,
				pulse(time, SLAP, 0.12, 0.4, 0.4) * 0.7,
				pulse(time, BREAK, 0.1, 0.25, 0.4) * 0.9,
				pulse(time, FEAR + 0.3, 0.3, 0.3, 0.4) * 0.3,
				pulse(time, ROAR + 0.05, 0.12, 1.3, 0.3),
				pulse(time, KICK - 0.1, 0.25, 0.2, 0.4),
				pulse(time, FACE + 0.8, 0.15, 0.9, 0.3),
				pulse(time, SECONDS, 0.5, 1, 1)
			)
			-- Before every burst it draws itself together.
			drive.crouch = math.max(
				pulse(time, BREAK + 0.3, 0.2, 0.3, 0.5),
				pulse(time, ROAR - 0.1, 0.55, 0.05, 0.12),
				pulse(time, KICK - 0.35, 0.6, 0, 0.15) * 1.3,
				pulse(time, LEAP, 0.4, 0, 0.15) * 1.2
			)
			drive.thrust = math.max(
				pulse(time, SLAP, 0.1, 0.2, 0.5) * 0.6,
				pulse(time, KICK, 0.3, 0.1, 0.4) * 1.5,
				pulse(time, SECONDS, 0.7, 1, 1) * 1.4
			)
			drive.rear = pulse(time, ROAR + 0.2, 0.25, 0.9, 0.5) * 0.7
				+ pulse(time, FACE + 0.9, 0.2, 0.7, 0.4) * 0.5
			drive.pitch = pulse(time, ROAR + 0.2, 0.3, 0.9, 0.5) * 0.14
				- pulse(time, KICK - 0.02, 0.5, 0.05, 0.2) * 0.42
				+ pulse(time, KICK + 0.3, 0.2, 0.2, 0.5) * 0.2
				- pulse(time, SECONDS, 0.6, 1, 1) * 0.25
			drive.nod = pulse(time, ROAR + 0.1, 0.1, 1.2, 0.4) * 0.4
				- pulse(time, ROAR - 0.15, 0.6, 0.05, 0.1) * 0.5
				- pulse(time, KICK - 0.05, 0.5, 0, 0.1) * 0.9
				+ pulse(time, KICK + 0.25, 0.15, 0.3, 0.5)
				- pulse(time, FEAR + 0.3, 0.6, 0.9, 0.3) * 0.35
			-- It looks away first, and finds its prey slowly.
			drive.turn = if time > FEAR and time < ROAR
				then 1.1 * (1 - Kit.smooth(STARE + 0.3, STARE + 1.05, time))
				elseif time > FACE and time < LEAP then -0.8 * (1 - Kit.smooth(
					FACE + 0.1,
					FACE + 0.7,
					time
				))
				else 0
			drive.sweep = pulse(time, WRECK + 0.5, 0.6, 0.4, 0.4) * 1.4
				+ math.sin(time * 2) * 0.25 * pulse(time, STARE, 0.6, 1.2, 0.3)

			-- At first nobody can see what it is.
			drive.shadow = if time < DARK
				then 0.72 - 0.25 * Kit.smooth(CHARGE, DARK, time)
				else 0.96 * (1 - Kit.smooth(FEAR + 0.4, STARE, time))
			local blink = pulse(time, EYES + 1.15, 0.08, 0.04, 0.1)
			drive.eyes = if time < DARK
				then 0.35 * Kit.smooth(CHARGE + 0.6, DARK, time)
				else Kit.smooth(EYES, EYES + 0.55, time) * (1 - blink)
			drive.aura = if time < BREAK then 0 else 0.6 + 0.4 * Kit.smooth(STARE, ROAR + 0.4, time)
			beast.step(time, dt)

			-- The hand against the glass: it slides down, then the glass is gone.
			if time > SLAP - 0.12 and time < BREAK then
				local near = Kit.smooth(SLAP - 0.12, SLAP, time)
				local slide = Kit.smooth(RETREAT - 0.2, BREAK, time)
				local press = math.sin(time * 40) * 0.05 * slide
				claw.put(
					CFrame.new(CLAW + Vector3.new(press, -1.3 * slide, 3.5 * (1 - near)))
						* Angles(0.25 * (1 - near), -0.25, 0.14 + press - 0.1 * slide)
				)
			else
				claw.put(AWAY)
			end
		end

		-- Light: calm, power, dark, alarm, and at last the night sky.
		local function setMood(time: number)
			local lit = 1
			if time > CHARGE then
				-- It flickers more and more.
				local nervous = Kit.smooth(CHARGE, DARK, time)
				lit = 1 - 0.75 * nervous * math.clamp(math.noise(time * 11, 2) * 3, 0, 1)
			end
			if time > DARK then
				-- Once more it comes back for a moment.
				lit = if time < DARK + 0.32 and math.sin(time * 70) > 0.2 then 0.5 else 0
			end
			mood.day = lit
			mood.power = Kit.smooth(PULL + 0.2, PULL + 0.5, time) * (if time < DARK then 1 else 0)
			mood.murk = Kit.smooth(DARK, DARK + 0.2, time)
			mood.alarm = Kit.smooth(ALONE + 0.5, EYES, time) * (1 - Kit.smooth(WRECK, CHASE, time))
			mood.night = Kit.smooth(ROAR + 0.5, WRECK + 0.4, time)
			mood.blaze = Kit.smooth(WRECK + 0.2, CHASE, time)
			set.pull = Curve.at({
				{ at = PULL - 0.3, to = 0 },
				{ at = PULL, to = -0.08 },
				{ at = PULL + 0.25, to = 1.06, ease = "rush" },
				{ at = PULL + 0.4, to = 1 },
			}, time)

			local fear = Kit.smooth(DARK, ALONE, time) * (1 - Kit.smooth(ROAR, ROAR + 0.5, time))
			local heart = math.max(math.sin(time * 7.4), 0) ^ 3
			local hot = Color3.fromRGB(90, 0, 10)
			edges(0.3 + fear * (0.42 + 0.2 * heart), BLACK:Lerp(hot, fear * heart * 0.7))
			tone.TintColor = WHITE:Lerp(Color3.fromRGB(255, 190, 184), mood.alarm * 0.6)
			tone.Contrast = 0.06 + 0.1 * fear
			tone.Saturation = 0.05 - 0.15 * fear

			if time < DARK then
				stage.tremble = Kit.smooth(PULL, DARK, time) * 0.55
			elseif time < SLAP then
				stage.tremble = 0.05 -- a hand that holds its breath
			elseif time < BREAK then
				stage.tremble = 0.15 + 0.5 * Kit.smooth(RETREAT, BREAK, time)
			elseif time > STARE and time < ROAR then
				stage.tremble = 0.06
			elseif time >= ROAR and time < ROAR + 1.5 then
				stage.tremble = 1.1
			elseif time > CHASE and time < STUMBLE then
				stage.tremble = 0.4
			else
				stage.tremble = 0.2
			end
		end

		local function finale(time: number)
			-- A last glint where the professor has gone.
			local shine = time - STAR
			local visible = shine > 0 and shine < 0.7
			for index, bar in twinkles do
				bar.Transparency = if visible then 0 else 1
				if visible then
					local long = math.sin(shine / 0.7 * math.pi) * 34
					bar.Size = Vector3.new(long + 0.1, 1.4, 1.4)
					bar.CFrame = BASE
						* CFrame.new(STAR_AT)
						* Angles(0, 0, index * math.pi / 2 + shine * 1.6)
				end
			end
			if time > SECONDS - 0.5 then
				stage.flash.BackgroundColor3 = WHITE
				stage.flash.BackgroundTransparency = math.clamp((SECONDS - 0.1 - time) / 0.4, 0, 1)
			end
		end

		local passed = 1 / 60 -- seconds since the last frame
		local act = Director.act(stage, {
			seconds = SECONDS,
			begin = function() end,
			shots = shots,
			beats = beats,
			step = function(_, time)
				setMood(time)
				moveBeast(time, passed)
				set.step(time, passed)
				moveProfessor(time, passed)
				finale(time)
				speech(time)
			end,
		})
		act.begin()
		return function(now, dt, time)
			passed = dt
			act.update(time / SECONDS, time)
			props.step()
			Kit.moveShards(stage, now)
			local camera = Workspace.CurrentCamera
			local shape = camera.ViewportSize
			-- Portrait screens are narrow, so the camera stands farther back.
			local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
			local eye = stage.look + ((stage.eye or Kit.EYE) - stage.look) * back
			if eye.Y < 0.8 and time < KICK then
				eye = Vector3.new(eye.X, 0.8, eye.Z) -- never below the floor
			end
			local shake = stage.tremble + stage.jolt * math.exp(-5 * (now - stage.joltAt))
			local wobble = Vector3.new(math.noise(now * 13, 1), math.noise(now * 13, 2), 0)
				* shake
				* 2
				* math.clamp((eye - stage.look).Magnitude / 46, 0.15, 1.5)
			-- Somebody holds this camera.
			local drift = Vector3.new(math.noise(now * 0.9, 5), math.noise(now * 0.8, 6), 0) * 0.35
			camera.CameraType = Enum.CameraType.Scriptable
			camera.FieldOfView = stage.lens
			camera.CFrame = CFrame.lookAt(
				BASE * (eye + wobble + drift),
				BASE * (stage.look + wobble * 1.4)
			) * Angles(0, 0, stage.roll + math.noise(now * 9, 8) * shake * 0.03)
			camera.Focus = BASE
			bloom.Intensity = stage.glow
		end
	end

	-- A mistake must never leave the newcomer on a black screen.
	local ready, frame = pcall(direct)
	if not ready then
		warn(`[StoryShow] {frame}`)
		finish()
		return
	end
	local startedAt = os.clock()
	local lastAt = startedAt
	connection = RunService.PreRender:Connect(function()
		local now = os.clock()
		local time = now - startedAt
		if time >= SECONDS then
			finish()
			return
		end
		local worked, problem = pcall(frame :: any, now, now - lastAt, time)
		lastAt = now
		if not worked then
			warn(`[StoryShow] {problem}`)
			finish()
		end
	end)
end

function StoryShow.cancel()
	if stop then
		stop()
	end
end

return StoryShow
