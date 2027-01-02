--!strict
-- The stolen DNA that a player carries in the hand: a double helix in the colours of the creature.
-- On top of each strand sits what the creature is known for, e.g. two horns for the bull.
-- Local space: the hand holds the lower end at the origin, the strands go up along +Y.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Types = require(ReplicatedStorage.Shared.Types)

-- Everything a topper is made of. All positions are seen from the end of its strand; +Y is up, +X
-- points away from the other strand, so that both toppers mirror each other.
type Pen = {
	main: Color3,
	accent: Color3,
	-- Bent, pointed thing through these points: horn, tooth, tentacle.
	curve: (points: { Vector3 }, from: number, to: number, color: Color3, glows: boolean?) -> (),
	-- Ellipsoid, turned around Z by `tilt` degrees.
	ball: (size: Vector3, at: Vector3, color: Color3, glows: boolean?, tilt: number?) -> (),
	box: (size: Vector3, at: Vector3, color: Color3, glows: boolean?, tilt: number?) -> (),
}
type Topper = (pen: Pen) -> ()

local V = Vector3.new
local BONE = Color3.fromRGB(245, 232, 205)
local DARK = Color3.fromRGB(38, 34, 48)
local STEEL = Color3.fromRGB(165, 175, 195)
local PINK = Color3.fromRGB(255, 150, 175)
local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(244, 181, 46)
local RED = Color3.fromRGB(200, 50, 45)
local TURQUOISE = Color3.fromRGB(53, 242, 220)
local UFO = Color3.fromRGB(110, 255, 90)

local HEIGHT = 2.5 -- of the helix
local RADIUS = 0.38
local STEPS = 9 -- pieces of a strand
local TURNS = 0.75 -- ends with the strands left and right of each other
local BELOW = 0.45 -- so much of it hangs below the hand

-- Neon is drawn brighter than its colour; darker, purer colours do not turn white.
local function neonColor(color: Color3): Color3
	local function channel(value: number): number
		return value ^ 1.6 * 0.8
	end
	return Color3.new(channel(color.R), channel(color.G), channel(color.B))
end

local TOPPERS: { [string]: Topper } = {
	spikes = function(pen)
		for i = -1, 1 do
			local lean = V(0.22 * i + 0.12, 0, 0)
			local color = if i == 0 then pen.accent else pen.main
			pen.curve(
				{ lean * 0.3, lean + V(0, 0.6 - 0.12 * math.abs(i), 0) },
				0.2,
				0.03,
				color,
				i == 0
			)
		end
	end,
	roundEar = function(pen)
		pen.ball(V(0.62, 0.7, 0.18), V(0.1, 0.35, 0), pen.main)
		pen.ball(V(0.4, 0.46, 0.14), V(0.1, 0.33, -0.06), PINK)
	end,
	pointedEar = function(pen)
		pen.curve({ V(0, 0, 0), V(0.08, 0.35, 0), V(0.2, 0.8, 0) }, 0.46, 0.06, pen.main)
		pen.curve({ V(0, 0.1, -0.14), V(0.1, 0.4, -0.12) }, 0.24, 0.08, pen.accent, true)
	end,
	batWing = function(pen)
		pen.curve({ V(0, 0, 0), V(0.25, 0.6, 0), V(0.9, 0.75, 0) }, 0.16, 0.06, pen.main)
		for i = 0, 2 do
			pen.ball(
				V(0.26, 0.62 - i * 0.1, 0.06),
				V(0.24 + i * 0.24, 0.36 + i * 0.05, 0),
				pen.accent,
				false,
				-12
			)
		end
	end,
	feather = function(pen)
		for i = 0, 2 do
			local color = if i == 1 then pen.accent else pen.main
			pen.ball(
				V(0.24, 0.95 - i * 0.16, 0.08),
				V(0.06 + i * 0.2, 0.42 - i * 0.05, 0.02 * i),
				color,
				i == 1,
				-16 - i * 20
			)
		end
	end,
	eye = function(pen)
		pen.ball(V(0.6, 0.6, 0.6), V(0.05, 0.28, 0), pen.main)
		pen.ball(V(0.46, 0.46, 0.46), V(0.05, 0.32, -0.14), pen.accent, true)
		pen.ball(V(0.12, 0.34, 0.14), V(0.05, 0.32, -0.34), DARK)
	end,
	shell = function(pen)
		pen.ball(V(0.85, 0.62, 0.75), V(0.12, 0.22, 0), pen.main)
		pen.ball(V(0.95, 0.16, 0.85), V(0.12, 0.08, 0), DARK)
		for i = -1, 1 do
			pen.ball(
				V(0.2, 0.2, 0.3),
				V(0.12 + i * 0.24, 0.42 - 0.1 * math.abs(i), -0.12),
				pen.accent,
				true
			)
		end
	end,
	pincer = function(pen)
		pen.ball(V(0.5, 0.42, 0.34), V(0.05, 0.14, 0), pen.main)
		pen.curve({ V(0.2, 0.2, 0), V(0.42, 0.5, 0), V(0.16, 0.86, 0) }, 0.26, 0.05, pen.main)
		pen.curve(
			{ V(-0.1, 0.22, 0), V(-0.16, 0.48, 0), V(0.08, 0.74, 0) },
			0.18,
			0.04,
			pen.accent,
			true
		)
	end,
	stinger = function(pen)
		pen.curve({ V(0, 0, 0), V(0.3, 0.35, 0), V(0.22, 0.75, 0) }, 0.24, 0.24, pen.main)
		pen.ball(V(0.36, 0.36, 0.36), V(0.12, 0.86, 0), pen.main)
		pen.curve(
			{ V(0.02, 0.92, 0), V(-0.24, 0.86, 0), V(-0.34, 0.62, 0) },
			0.16,
			0.03,
			pen.accent,
			true
		)
	end,
	rock = function(pen)
		pen.box(V(0.55, 0.55, 0.5), V(0.05, 0.25, 0), pen.main, false, 20)
		pen.box(V(0.34, 0.34, 0.36), V(0.3, 0.5, 0.04), pen.main, false, 50)
		pen.box(V(0.1, 0.5, 0.54), V(0.02, 0.26, 0), pen.accent, true, 28)
	end,
	spiderLegs = function(pen)
		pen.ball(V(0.36, 0.36, 0.36), V(0, 0.12, 0), pen.main)
		pen.ball(V(0.14, 0.14, 0.14), V(0, 0.16, -0.14), pen.accent, true)
		for i = 0, 2 do
			local reach = 0.45 + i * 0.12
			pen.curve(
				{ V(0.05, 0.15, 0), V(reach, 0.75 - i * 0.2, 0), V(reach + 0.2, 0.2 - i * 0.2, 0) },
				0.1,
				0.03,
				pen.main
			)
		end
	end,
	fang = function(pen)
		pen.ball(V(0.42, 0.24, 0.36), V(0, 0.06, 0), pen.main)
		pen.curve({ V(0, 0.1, 0), V(0.18, 0.45, 0), V(0.08, 0.92, 0) }, 0.28, 0.03, BONE)
		pen.ball(V(0.13, 0.18, 0.13), V(0.06, 1, 0), pen.accent, true)
	end,
	fin = function(pen)
		pen.curve({ V(-0.05, 0, 0), V(0.05, 0.4, 0), V(0.4, 0.85, 0) }, 0.42, 0.05, pen.main)
		pen.curve({ V(0.2, 0, 0), V(0.34, 0.3, 0), V(0.42, 0.62, 0) }, 0.3, 0.05, pen.main)
		pen.curve(
			{ V(-0.18, 0.1, 0), V(-0.1, 0.45, 0), V(0.3, 0.88, 0) },
			0.1,
			0.03,
			pen.accent,
			true
		)
	end,
	bullHorn = function(pen)
		pen.ball(V(0.36, 0.2, 0.36), V(0, 0.04, 0), DARK)
		pen.curve({ V(0, 0, 0), V(0.42, 0.2, 0), V(0.5, 0.85, 0) }, 0.3, 0.04, BONE)
		pen.ball(V(0.12, 0.3, 0.12), V(0.5, 0.88, 0), pen.accent, true)
	end,
	demonHorn = function(pen)
		pen.curve({ V(0, 0, 0), V(0.34, 0.45, 0), V(0.02, 1.05, 0) }, 0.3, 0.03, pen.main)
		pen.curve({ V(0.25, 0.68, 0), V(0.02, 1.08, 0) }, 0.2, 0.04, pen.accent, true)
	end,
	ramHorn = function(pen)
		local points: { Vector3 } = {}
		for i = 0, 7 do
			local angle = math.rad(180 - i * 55)
			local reach = 0.42 - i * 0.03
			table.insert(
				points,
				V(0.4 + math.cos(angle) * reach, 0.3 + math.sin(angle) * reach, -i * 0.03)
			)
		end
		pen.curve(points, 0.3, 0.06, BONE)
		pen.ball(V(0.16, 0.16, 0.2), V(0.4, 0.3, -0.12), pen.accent, true)
	end,
	noseHorn = function(pen)
		pen.ball(V(0.5, 0.26, 0.46), V(0, 0.06, 0), pen.main)
		pen.curve({ V(0, 0.1, 0), V(0.06, 0.5, 0), V(0.2, 1.05, 0) }, 0.36, 0.03, STEEL)
		pen.ball(V(0.42, 0.08, 0.42), V(0.02, 0.28, 0), pen.accent, true)
	end,
	beetleHorn = function(pen)
		pen.curve({ V(0, 0, 0), V(0.1, 0.4, 0), V(0.05, 0.62, 0) }, 0.24, 0.16, pen.main)
		pen.curve(
			{ V(0.05, 0.6, 0), V(0.35, 0.75, 0), V(0.3, 1.02, 0) },
			0.16,
			0.03,
			pen.accent,
			true
		)
		pen.curve(
			{ V(0.05, 0.6, 0), V(-0.18, 0.76, 0), V(-0.1, 1, 0) },
			0.16,
			0.03,
			pen.accent,
			true
		)
	end,
	tusk = function(pen)
		pen.ball(V(0.36, 0.26, 0.36), V(0, 0.04, 0), pen.main)
		pen.curve(
			{ V(0, 0, 0), V(0.5, 0.15, 0), V(0.72, 0.6, 0), V(0.5, 1.05, 0) },
			0.26,
			0.05,
			BONE
		)
	end,
	paw = function(pen)
		pen.ball(V(0.56, 0.5, 0.4), V(0.05, 0.22, 0), pen.main)
		for i = -1, 1 do
			pen.ball(V(0.2, 0.24, 0.24), V(0.05 + i * 0.2, 0.5 - 0.05 * math.abs(i), 0), pen.main)
			pen.curve(
				{ V(0.05 + i * 0.2, 0.55, 0), V(0.07 + i * 0.28, 0.86, -0.08) },
				0.12,
				0.02,
				pen.accent,
				true
			)
		end
	end,
	sickle = function(pen)
		pen.curve({ V(0, 0, 0), V(0.24, 0.6, 0) }, 0.16, 0.16, pen.main)
		pen.curve({ V(0.24, 0.6, 0), V(0, 1, 0), V(-0.36, 0.86, 0) }, 0.24, 0.03, pen.accent, true)
	end,
	flame = function(pen)
		pen.curve({ V(0, 0, 0), V(0.16, 0.45, 0), V(-0.04, 1.1, 0) }, 0.5, 0.05, pen.accent, true)
		pen.curve(
			{ V(0.18, 0.1, 0), V(0.36, 0.42, 0), V(0.32, 0.76, 0) },
			0.26,
			0.04,
			pen.main,
			true
		)
		pen.ball(V(0.2, 0.4, 0.56), V(0.02, 0.2, 0), Color3.fromRGB(255, 235, 130), true)
	end,
	fist = function(pen)
		pen.box(V(0.56, 0.6, 0.56), V(0.12, 0.3, 0), pen.main)
		for i = -1, 1 do
			pen.box(V(0.15, 0.2, 0.62), V(0.12 + i * 0.18, 0.54, 0), STEEL)
		end
		pen.box(V(0.6, 0.1, 0.6), V(0.12, 0.12, 0), pen.accent, true)
	end,
	sun = function(pen)
		pen.ball(V(0.52, 0.52, 0.52), V(0.05, 0.45, 0), pen.accent, true)
		for i = 0, 7 do
			local angle = i * math.pi / 4
			local way = V(math.cos(angle), math.sin(angle), 0)
			local middle = V(0.05, 0.45, 0)
			pen.curve({ middle + way * 0.28, middle + way * 0.52 }, 0.13, 0.03, pen.main, true)
		end
	end,
	bolt = function(pen)
		pen.box(V(0.2, 0.55, 0.16), V(0.12, 0.28, 0), pen.accent, true, -28)
		pen.box(V(0.42, 0.14, 0.16), V(0.08, 0.5, 0), pen.accent, true, 12)
		pen.box(V(0.16, 0.55, 0.16), V(0.16, 0.76, 0), pen.accent, true, -28)
	end,
	curlTail = function(pen)
		local points: { Vector3 } = {}
		for i = 0, 8 do
			local angle = math.rad(-90 + i * 50)
			local reach = 0.4 - i * 0.035
			table.insert(
				points,
				V(0.1 + math.cos(angle) * reach, 0.45 + math.sin(angle) * reach, 0)
			)
		end
		pen.curve(points, 0.24, 0.08, pen.main)
		pen.ball(V(0.18, 0.18, 0.2), V(0.1, 0.45, 0), pen.accent, true)
	end,
	jelly = function(pen)
		pen.ball(V(0.75, 0.55, 0.75), V(0.05, 0.62, 0), pen.main, true)
		for i = -1, 1 do
			local x = 0.05 + i * 0.2
			pen.curve(
				{ V(x, 0.45, 0), V(x + 0.08, 0.2, 0), V(x - 0.03, -0.1, 0) },
				0.1,
				0.05,
				pen.accent,
				true
			)
		end
	end,
	tentacle = function(pen)
		pen.curve(
			{ V(0, 0, 0), V(0.4, 0.3, 0), V(0.15, 0.75, 0), V(0.4, 1.1, 0), V(0.62, 0.95, 0) },
			0.3,
			0.06,
			pen.main
		)
		for i, at in { V(0.2, 0.2, -0.13), V(0.32, 0.45, -0.12), V(0.2, 0.7, -0.1) } do
			local size = 0.16 - i * 0.02
			pen.ball(V(size, size, 0.1), at, pen.accent, true)
		end
	end,
	coil = function(pen)
		pen.curve({ V(0, 0, 0), V(0, 0.7, 0) }, 0.18, 0.18, STEEL)
		for i = 0, 2 do
			pen.ball(V(0.52 - i * 0.08, 0.1, 0.52 - i * 0.08), V(0, 0.18 + i * 0.2, 0), pen.main)
		end
		pen.ball(V(0.36, 0.36, 0.36), V(0, 0.86, 0), pen.accent, true)
	end,
	scythe = function(pen)
		pen.curve({ V(0, 0, 0), V(0, 0.95, 0) }, 0.1, 0.1, DARK)
		pen.curve({ V(-0.06, 0.92, 0), V(0.42, 0.98, 0), V(0.76, 0.6, 0) }, 0.24, 0.03, STEEL)
		pen.curve(
			{ V(0, 0.82, -0.03), V(0.4, 0.86, -0.03), V(0.72, 0.56, -0.02) },
			0.1,
			0.02,
			pen.accent,
			true
		)
	end,
	shield = function(pen)
		pen.ball(V(0.75, 0.95, 0.2), V(0.05, 0.48, 0), STEEL)
		pen.ball(V(0.55, 0.74, 0.22), V(0.05, 0.48, -0.03), pen.main)
		pen.ball(V(0.24, 0.24, 0.28), V(0.05, 0.5, -0.06), pen.accent, true)
	end,
	star = function(pen)
		local middle = V(0.05, 0.5, 0)
		for i = 0, 4 do
			local angle = math.rad(90 + i * 72)
			local way = V(math.cos(angle), math.sin(angle), 0)
			pen.curve({ middle, middle + way * 0.55 }, 0.3, 0.03, pen.accent, true)
		end
		pen.ball(V(0.28, 0.28, 0.34), middle, WHITE, true)
	end,
	hareEar = function(pen)
		pen.ball(V(0.3, 1, 0.2), V(0.12, 0.55, 0), pen.main, false, -10)
		pen.ball(V(0.16, 0.72, 0.12), V(0.12, 0.52, -0.08), PINK, false, -10)
		pen.ball(V(0.2, 0.22, 0.2), V(0.2, 1.04, 0), pen.accent, true)
	end,
	iceCrystal = function(pen)
		for i = -1, 1 do
			local lean, high = 0.26 * i, 1.05 - 0.35 * math.abs(i)
			local root = V(0.06 + lean * 0.4, 0, 0)
			local tip = V(0.06 + lean * 1.6, high, 0)
			pen.curve({ root, root:Lerp(tip, 0.65) }, 0.2, 0.26, pen.accent, true)
			pen.curve({ root:Lerp(tip, 0.65), tip }, 0.24, 0.02, WHITE, true)
		end
		pen.ball(V(0.6, 0.2, 0.5), V(0.06, 0.04, 0), pen.main)
	end,
	snowball = function(pen)
		pen.ball(V(0.75, 0.75, 0.75), V(0.08, 0.42, 0), WHITE)
		for i = 0, 5 do
			local angle = i * math.pi / 3
			local at = V(0.08 + math.cos(angle) * 0.34, 0.42 + math.sin(angle) * 0.34, -0.1)
			pen.ball(V(0.2, 0.2, 0.2), at, if i % 2 == 0 then pen.main else pen.accent)
		end
	end,
	antler = function(pen)
		pen.curve({ V(0, 0, 0), V(0.4, 0.45, 0), V(0.34, 1.1, 0) }, 0.18, 0.04, pen.accent, true)
		pen.curve({ V(0.24, 0.3, 0), V(0.68, 0.52, 0) }, 0.12, 0.03, pen.accent, true)
		pen.curve({ V(0.4, 0.62, 0), V(0.74, 0.92, 0) }, 0.11, 0.03, pen.accent, true)
		pen.curve({ V(0.3, 0.4, 0), V(0.06, 0.74, 0) }, 0.1, 0.03, pen.accent, true)
	end,
	crown = function(pen)
		pen.ball(V(0.8, 0.24, 0.8), V(0.05, 0.16, 0), GOLD)
		for i = 0, 5 do
			local angle = i * math.pi / 3
			local way = V(math.cos(angle) * 0.34, 0, math.sin(angle) * 0.34)
			local foot = V(0.05, 0.16, 0) + way
			pen.curve({ foot, foot + way * 0.25 + V(0, 0.6, 0) }, 0.2, 0.03, pen.accent, true)
		end
	end,
	aurora = function(pen)
		for i, color in { pen.accent, Color3.fromRGB(70, 210, 255), Color3.fromRGB(255, 90, 220) } do
			local x = i * 0.2 - 0.3
			pen.curve(
				{ V(x, 0, 0), V(x + 0.2, 0.35, 0), V(x, 0.7, 0), V(x + 0.25, 1.15 - i * 0.1, 0) },
				0.18,
				0.04,
				color,
				true
			)
		end
	end,
	scarab = function(pen)
		pen.ball(V(0.5, 0.66, 0.36), V(0.05, 0.36, 0), pen.main)
		pen.ball(V(0.34, 0.26, 0.3), V(0.05, 0.72, 0), GOLD)
		pen.box(V(0.05, 0.56, 0.4), V(0.05, 0.34, 0), GOLD)
		pen.ball(V(0.26, 0.26, 0.26), V(0.05, 1.02, 0), pen.accent, true)
		for _, side in { -1, 1 } do
			pen.curve({
				V(0.05 + side * 0.2, 0.4, 0),
				V(0.05 + side * 0.46, 0.62, 0),
				V(0.05 + side * 0.2, 1, 0),
			}, 0.13, 0.05, GOLD)
		end
	end,
	cobraHood = function(pen)
		pen.curve({ V(0, 0, 0), V(0.14, 0.3, 0), V(0.05, 0.65, 0) }, 0.26, 0.26, pen.main)
		pen.ball(V(0.72, 0.62, 0.16), V(0.05, 0.62, 0.06), pen.main)
		pen.ball(V(0.46, 0.42, 0.14), V(0.05, 0.6, 0), pen.accent, true)
		pen.ball(V(0.32, 0.28, 0.42), V(0.05, 0.92, -0.08), pen.main)
		for _, side in { -1, 1 } do
			pen.ball(V(0.08, 0.08, 0.08), V(0.05 + side * 0.1, 0.96, -0.26), GOLD, true)
		end
	end,
	hump = function(pen)
		pen.ball(V(0.5, 0.75, 0.5), V(-0.12, 0.26, 0), pen.main)
		pen.ball(V(0.5, 0.75, 0.5), V(0.32, 0.26, 0), pen.main)
		pen.box(V(0.34, 0.14, 0.56), V(0.1, 0.3, 0), pen.accent)
		pen.box(V(0.34, 0.06, 0.58), V(0.1, 0.4, 0), GOLD)
		for _, x in { -0.12, 0.32 } do
			pen.ball(V(0.24, 0.18, 0.24), V(x, 0.62, 0), DARK)
		end
	end,
	bandage = function(pen)
		pen.curve({ V(0, 0, 0), V(0.05, 0.75, 0) }, 0.4, 0.4, pen.main)
		for i = 0, 2 do
			local tilt = if i % 2 == 0 then 14 else -14
			pen.box(V(0.48, 0.09, 0.48), V(0.02, 0.16 + i * 0.22, 0), BONE, false, tilt)
		end
		pen.ball(V(0.16, 0.12, 0.1), V(0.06, 0.6, -0.2), pen.accent, true)
		pen.curve({ V(0.2, 0.5, 0), V(0.5, 0.42, 0), V(0.62, 0.1, 0) }, 0.1, 0.04, BONE)
	end,
	wormMaw = function(pen)
		pen.curve({ V(0, 0, 0), V(0.2, 0.3, 0), V(0.05, 0.62, 0) }, 0.36, 0.5, pen.main)
		pen.ball(V(0.6, 0.18, 0.6), V(0.05, 0.68, 0), pen.accent)
		for i = 0, 5 do
			local angle = i * math.pi / 3
			local way = V(math.cos(angle), 0, math.sin(angle))
			local foot = V(0.05, 0.7, 0) + way * 0.26
			pen.curve({ foot, foot + V(0, 0.34, 0) - way * 0.14 }, 0.12, 0.02, BONE)
		end
	end,
	pyramid = function(pen)
		for i = 0, 3 do
			local width = 0.84 - i * 0.2
			pen.box(V(width, 0.18, width), V(0.08, 0.1 + i * 0.18, 0), pen.main)
		end
		pen.box(V(0.88, 0.05, 0.88), V(0.08, 0.2, 0), GOLD)
		pen.box(V(0.2, 0.2, 0.2), V(0.08, 0.9, 0), pen.accent, true, 45)
	end,
	ankh = function(pen)
		pen.box(V(0.16, 0.6, 0.14), V(0.05, 0.28, 0), pen.accent)
		pen.box(V(0.6, 0.15, 0.14), V(0.05, 0.52, 0), pen.accent)
		pen.curve({
			V(0.05, 0.56, 0),
			V(0.3, 0.84, 0),
			V(0.05, 1.12, 0),
			V(-0.2, 0.84, 0),
			V(0.05, 0.56, 0),
		}, 0.14, 0.14, pen.accent)
		pen.ball(V(0.2, 0.26, 0.16), V(0.05, 0.86, 0), TURQUOISE, true)
	end,
	horusEye = function(pen)
		pen.ball(V(0.84, 0.44, 0.2), V(0.08, 0.6, 0), WHITE)
		pen.ball(V(0.34, 0.34, 0.24), V(0.08, 0.6, -0.04), pen.accent, true)
		pen.ball(V(0.14, 0.2, 0.26), V(0.08, 0.6, -0.08), DARK)
		pen.curve({ V(-0.36, 0.82, 0), V(0.08, 1.04, 0), V(0.56, 0.78, 0) }, 0.13, 0.05, pen.main)
		pen.curve({ V(0, 0.36, 0), V(0.06, 0, 0) }, 0.12, 0.05, pen.main)
		pen.curve({ V(0.2, 0.38, 0), V(0.5, 0.14, 0), V(0.68, 0.3, 0) }, 0.11, 0.04, pen.main)
	end,
	whirl = function(pen)
		for i = 0, 4 do
			local width = 0.24 + i * 0.15
			local at = V(0.05 + (i % 2) * 0.08, 0.06 + i * 0.22, 0)
			pen.ball(
				V(width, 0.15, width),
				at,
				if i % 2 == 0 then pen.main else pen.accent,
				i % 2 == 1
			)
		end
		pen.curve(
			{ V(-0.3, 0.7, -0.2), V(0.2, 0.86, -0.4), V(0.6, 1.1, 0) },
			0.1,
			0.03,
			WHITE,
			true
		)
	end,
	crook = function(pen)
		pen.curve({
			V(0, 0, 0),
			V(0, 0.7, 0),
			V(0.18, 1.02, 0),
			V(0.42, 0.84, 0),
			V(0.36, 0.62, 0),
		}, 0.15, 0.1, pen.main)
		for i = 0, 2 do
			pen.ball(V(0.22, 0.11, 0.22), V(0, 0.12 + i * 0.22, 0), pen.accent)
		end
		pen.ball(V(0.18, 0.18, 0.18), V(0.34, 0.54, 0), TURQUOISE, true)
	end,
	gem = function(pen)
		pen.box(V(0.5, 0.5, 0.5), V(0, 0.4, 0), pen.accent, true, 45)
	end,
	pumpkin = function(pen)
		for i = -1, 1 do
			local wide = if i == 0 then 0.5 else 0.36
			pen.box(V(wide, 0.66 - math.abs(i) * 0.1, 0.66), V(0.05 + i * 0.3, 0.36, 0), pen.main)
		end
		pen.box(V(0.14, 0.28, 0.14), V(0.1, 0.8, 0), DARK, false, -20)
		for _, side in { -1, 1 } do
			pen.box(V(0.18, 0.18, 0.1), V(0.05 + side * 0.2, 0.48, -0.33), pen.accent, true, 45)
		end
		pen.box(V(0.5, 0.1, 0.1), V(0.05, 0.2, -0.33), pen.accent, true)
	end,
	hand = function(pen)
		pen.box(V(0.5, 0.42, 0.24), V(0, 0.28, 0), pen.main)
		for i = -1, 2 do
			local x = i * 0.15 - 0.07
			pen.curve(
				{ V(x, 0.45, 0), V(x * 1.3, 0.8, 0), V(x * 1.3, 0.95, -0.2) },
				0.14,
				0.1,
				pen.main
			)
		end
		pen.curve({ V(0.2, 0.2, 0), V(0.5, 0.4, 0), V(0.52, 0.6, 0) }, 0.16, 0.1, pen.main)
		pen.box(V(0.22, 0.22, 0.1), V(0, 0.3, -0.12), pen.accent, true, 45)
	end,
	ribbon = function(pen)
		for _, side in { -1, 1 } do
			pen.box(V(0.46, 0.4, 0.2), V(side * 0.32, 0.5, 0), pen.main, false, side * 18)
			pen.box(V(0.16, 0.5, 0.14), V(side * 0.16, 0.14, 0), pen.main, false, side * -20)
		end
		pen.box(V(0.24, 0.24, 0.28), V(0, 0.48, 0), pen.accent, true, 45)
	end,
	chest = function(pen)
		pen.box(V(0.9, 0.36, 0.56), V(0.05, 0.18, 0), pen.main)
		pen.box(V(0.86, 0.12, 0.5), V(0.05, 0.42, 0), pen.accent, true)
		pen.box(V(0.9, 0.3, 0.56), V(0.05, 0.66, 0.06), pen.main)
		for i = -1, 1 do
			pen.box(V(0.12, 0.12, 0.1), V(0.05 + i * 0.26, 0.5, -0.27), WHITE, false, 45)
		end
		pen.box(V(0.18, 0.24, 0.08), V(0.05, 0.66, -0.25), GOLD)
	end,
	strawHat = function(pen)
		pen.box(V(1.15, 0.1, 1.05), V(0.05, 0.1, 0), pen.main)
		pen.box(V(0.6, 0.42, 0.56), V(0.05, 0.36, 0), pen.main)
		pen.box(V(0.64, 0.12, 0.6), V(0.05, 0.2, 0), pen.accent, true)
	end,
	balloon = function(pen)
		pen.curve({ V(0, 0, 0), V(0.12, 0.25, 0), V(0, 0.5, 0) }, 0.05, 0.05, DARK)
		pen.box(V(0.6, 0.6, 0.6), V(0, 0.84, 0), pen.main, false, 45)
		pen.box(V(0.62, 0.62, 0.5), V(0, 0.84, 0), pen.main)
		pen.box(V(0.4, 0.1, 0.1), V(0, 0.72, -0.28), pen.accent, true)
		for _, side in { -1, 1 } do
			pen.box(V(0.12, 0.2, 0.1), V(side * 0.14, 0.94, -0.28), pen.accent, true)
		end
	end,
	pianoKeys = function(pen)
		for i = -2, 2 do
			pen.box(V(0.2, 0.7, 0.2), V(i * 0.21, 0.4, 0), WHITE)
		end
		for _, x in { -0.31, -0.1, 0.31 } do
			pen.box(V(0.12, 0.42, 0.14), V(x, 0.56, -0.1), DARK)
		end
		pen.box(V(1.16, 0.14, 0.3), V(0, 0.06, 0), pen.accent, true)
	end,
	hut = function(pen)
		pen.box(V(0.6, 0.5, 0.56), V(0, 0.36, 0), pen.main)
		for _, side in { -1, 1 } do
			pen.box(V(0.62, 0.12, 0.72), V(side * 0.2, 0.76, 0), DARK, false, side * -42)
			pen.box(V(0.1, 0.2, 0.1), V(side * 0.18, 0.06, 0), GOLD)
		end
		pen.box(V(0.24, 0.24, 0.1), V(0, 0.38, -0.26), pen.accent, true)
	end,
	lighthouse = function(pen)
		pen.box(V(0.5, 0.36, 0.5), V(0, 0.18, 0), pen.main)
		pen.box(V(0.42, 0.24, 0.42), V(0, 0.46, 0), RED)
		pen.box(V(0.54, 0.08, 0.54), V(0, 0.62, 0), DARK)
		pen.box(V(0.32, 0.28, 0.32), V(0, 0.8, 0), pen.accent, true)
		pen.box(V(0.34, 0.34, 0.4), V(0, 0.98, 0), RED, false, 45)
	end,
	sack = function(pen)
		pen.box(V(0.72, 0.56, 0.6), V(0.05, 0.3, 0), pen.main)
		pen.box(V(0.5, 0.2, 0.44), V(0.05, 0.64, 0), pen.main)
		pen.box(V(0.34, 0.1, 0.32), V(0.05, 0.76, 0), pen.accent, true)
		pen.box(V(0.44, 0.16, 0.4), V(0.05, 0.88, 0), pen.main)
		pen.curve({ V(0.1, 0.8, 0), V(0.3, 1.2, 0) }, 0.12, 0.12, WHITE)
	end,
	key = function(pen)
		pen.box(V(0.14, 0.9, 0.14), V(0, 0.4, 0), STEEL)
		pen.box(V(0.34, 0.13, 0.14), V(0.2, 0.14, 0), STEEL)
		pen.box(V(0.26, 0.13, 0.14), V(0.16, 0.36, 0), STEEL)
		pen.box(V(0.56, 0.56, 0.14), V(0, 0.98, 0), pen.accent, true, 45)
		pen.box(V(0.24, 0.24, 0.18), V(0, 0.98, 0), pen.main, false, 45)
	end,
	jesterCap = function(pen)
		for i = -1, 1 do
			local tip = V(i * 0.62, if i == 0 then 0.95 else 0.36, 0)
			local color = if i == 0 then DARK else pen.main
			pen.curve({ V(i * 0.1, 0, 0), V(i * 0.42, 0.66, 0), tip }, 0.36, 0.1, color)
			pen.ball(V(0.24, 0.24, 0.24), tip, pen.accent, true)
		end
	end,
	horseshoe = function(pen)
		pen.curve({
			V(-0.26, 0.05, 0),
			V(-0.42, 0.5, 0),
			V(0, 0.95, 0),
			V(0.42, 0.5, 0),
			V(0.26, 0.05, 0),
		}, 0.22, 0.2, STEEL)
		pen.ball(V(0.18, 0.18, 0.26), V(0, 0.88, 0), pen.accent, true)
		pen.ball(V(0.18, 0.18, 0.26), V(-0.34, 0.5, 0), pen.accent, true)
		pen.ball(V(0.18, 0.18, 0.26), V(0.34, 0.5, 0), pen.accent, true)
	end,
	bow = function(pen)
		pen.curve({ V(-0.2, 0, 0), V(0.4, 0.55, 0), V(-0.2, 1.1, 0) }, 0.14, 0.1, pen.main)
		pen.box(V(0.05, 1.1, 0.05), V(-0.2, 0.55, 0), WHITE)
		pen.box(V(0.9, 0.08, 0.08), V(0.1, 0.55, 0), DARK)
		pen.box(V(0.24, 0.24, 0.12), V(0.6, 0.55, 0), pen.accent, true, 45)
	end,
	club = function(pen)
		pen.box(V(0.16, 0.5, 0.16), V(0, 0.2, 0), DARK)
		pen.ball(V(0.56, 0.86, 0.56), V(0.05, 0.78, 0), pen.main)
		for i = 0, 3 do
			local side = if i % 2 == 0 then -1 else 1
			local at = V(side * 0.26, 0.6 + i // 2 * 0.3, 0)
			pen.curve({ at, at + V(side * 0.24, 0.05, 0) }, 0.16, 0.04, pen.accent, true)
		end
	end,
	wizardHat = function(pen)
		pen.ball(V(1.1, 0.14, 1), V(0, 0.06, 0), pen.main)
		pen.curve({ V(0, 0.05, 0), V(0.05, 0.7, 0), V(0.5, 1.05, 0) }, 0.6, 0.1, pen.main)
		pen.ball(V(0.68, 0.13, 0.66), V(0, 0.18, 0), GOLD)
		pen.box(V(0.2, 0.2, 0.1), V(0.04, 0.5, -0.26), pen.accent, true, 45)
	end,
	spiralHorn = function(pen)
		pen.curve({ V(0, 0, 0), V(0.05, 0.6, 0), V(0.12, 1.25, 0) }, 0.32, 0.04, pen.main)
		for i = 0, 3 do
			local wide = 0.42 - i * 0.08
			pen.ball(V(wide, 0.1, wide), V(i * 0.03, 0.14 + i * 0.24, 0), pen.accent, true, 20)
		end
	end,
	sword = function(pen)
		pen.box(V(0.12, 0.34, 0.12), V(0, 0.1, 0), DARK)
		pen.box(V(0.56, 0.12, 0.16), V(0, 0.3, 0), GOLD)
		pen.box(V(0.2, 0.86, 0.1), V(0, 0.78, 0), pen.main)
		pen.box(V(0.15, 0.15, 0.1), V(0, 1.2, 0), pen.main, false, 45)
		pen.box(V(0.07, 0.8, 0.14), V(0, 0.76, 0), pen.accent, true)
	end,
	flag = function(pen)
		pen.box(V(0.1, 1.25, 0.1), V(-0.2, 0.55, 0), STEEL)
		pen.box(V(0.62, 0.46, 0.08), V(0.14, 0.92, 0), pen.accent, true)
		pen.box(V(0.22, 0.22, 0.12), V(0.1, 0.92, 0), pen.main, false, 45)
		pen.ball(V(0.2, 0.2, 0.2), V(-0.2, 1.2, 0), GOLD)
	end,
	tower = function(pen)
		pen.box(V(0.56, 0.7, 0.56), V(0, 0.35, 0), pen.main)
		pen.box(V(0.72, 0.16, 0.72), V(0, 0.74, 0), STEEL)
		for i = -1, 1 do
			pen.box(V(0.16, 0.18, 0.7), V(i * 0.27, 0.9, 0), pen.main)
		end
		pen.box(V(0.2, 0.32, 0.1), V(0, 0.36, -0.27), pen.accent, true)
	end,
	-- Three feathers of a white wing.
	wing = function(pen)
		for i = 0, 2 do
			local y = 0.3 + i * 0.24
			local tip = V(0.62 + i * 0.12, y + 0.3, 0.1)
			pen.curve({ V(-0.1, y, 0), V(0.3, y + 0.04, 0), tip }, 0.22, 0.09, WHITE)
		end
		pen.curve({ V(-0.12, 0, 0), V(-0.14, 0.8, 0), V(0.5, 1.2, 0) }, 0.2, 0.08, GOLD)
	end,
	amphora = function(pen)
		pen.ball(V(0.3, 0.2, 0.3), V(0.05, 0.08, 0), GOLD)
		pen.ball(V(0.66, 0.66, 0.66), V(0.05, 0.42, 0), pen.main)
		pen.box(V(0.7, 0.1, 0.4), V(0.05, 0.44, 0), GOLD)
		pen.box(V(0.24, 0.4, 0.24), V(0.05, 0.84, 0), DARK)
		pen.box(V(0.4, 0.1, 0.4), V(0.05, 1.04, 0), GOLD)
		for _, side in { -1, 1 } do
			local x = 0.05 + side * 0.36
			pen.curve(
				{ V(x, 0.5, 0), V(x + side * 0.06, 0.86, 0), V(0.05, 0.94, 0) },
				0.1,
				0.08,
				GOLD
			)
		end
	end,
	heroBow = function(pen)
		pen.curve({
			V(-0.1, 0, 0),
			V(0.36, 0.24, 0),
			V(0.42, 0.62, 0),
			V(0.36, 1, 0),
			V(-0.1, 1.24, 0),
		}, 0.14, 0.12, GOLD)
		pen.box(V(0.04, 1.2, 0.04), V(-0.1, 0.62, 0), WHITE)
		pen.box(V(0.9, 0.08, 0.08), V(0.26, 0.62, 0), pen.main)
		pen.box(V(0.2, 0.2, 0.1), V(0.76, 0.62, 0), pen.accent, true, 45)
	end,
	spartanHelm = function(pen)
		pen.ball(V(0.7, 0.66, 0.7), V(0.05, 0.5, 0), GOLD)
		pen.box(V(0.62, 0.3, 0.6), V(0.05, 0.24, 0), GOLD)
		pen.box(V(0.44, 0.14, 0.1), V(0.05, 0.38, -0.32), DARK)
		pen.box(V(0.1, 0.4, 0.1), V(0.05, 0.2, -0.33), DARK)
		pen.curve({
			V(0.05, 0.66, -0.4),
			V(0.05, 1.04, -0.1),
			V(0.05, 0.96, 0.32),
			V(0.05, 0.5, 0.5),
		}, 0.24, 0.16, pen.accent, true)
	end,
	trident = function(pen)
		pen.box(V(0.14, 0.7, 0.14), V(0.05, 0.3, 0), GOLD)
		pen.box(V(0.8, 0.14, 0.14), V(0.05, 0.66, 0), GOLD)
		for i = -1, 1 do
			local x = 0.05 + i * 0.35
			local top = if i == 0 then 1.4 else 1.2
			pen.curve({ V(x, 0.66, 0), V(x, 0.95, 0), V(x, top, 0) }, 0.16, 0.05, pen.accent, true)
		end
	end,
	hourglass = function(pen)
		for _, y in { 0.06, 1.08 } do
			pen.box(V(0.72, 0.13, 0.6), V(0.05, y, 0), GOLD)
		end
		for i = 0, 2 do
			local width = 0.52 - i * 0.18
			pen.box(V(width, 0.16, width), V(0.05, 0.2 + i * 0.15, 0), pen.accent, true)
			pen.box(V(width, 0.16, width), V(0.05, 0.94 - i * 0.15, 0), WHITE)
		end
		for _, side in { -1, 1 } do
			pen.box(V(0.09, 1, 0.09), V(0.05 + side * 0.3, 0.57, 0), GOLD)
		end
	end,
	lantern = function(pen)
		pen.box(V(0.5, 0.1, 0.5), V(0.05, 0.1, 0), DARK)
		pen.box(V(0.32, 0.46, 0.32), V(0.05, 0.38, 0), pen.accent, true)
		for _, x in { -1, 1 } do
			for _, z in { -1, 1 } do
				pen.box(V(0.08, 0.5, 0.08), V(0.05 + x * 0.2, 0.38, z * 0.2), STEEL)
			end
		end
		pen.box(V(0.54, 0.1, 0.54), V(0.05, 0.66, 0), DARK)
		pen.box(V(0.3, 0.12, 0.3), V(0.05, 0.77, 0), DARK)
		pen.curve({ V(-0.1, 0.8, 0), V(0.05, 1.16, 0), V(0.2, 0.8, 0) }, 0.08, 0.08, STEEL)
	end,
	-- Staff with two snakes and a pair of wings.
	caduceus = function(pen)
		pen.box(V(0.1, 1.1, 0.1), V(0.05, 0.5, 0), GOLD)
		for _, side in { -1, 1 } do
			local points: { Vector3 } = {}
			for i = 0, 4 do
				local wide = side * math.sin(i * math.pi / 2 + 0.6) * (0.28 - i * 0.03)
				table.insert(points, V(0.05 + wide, 0.06 + i * 0.2, side * 0.05))
			end
			pen.curve(points, 0.12, 0.09, if side < 0 then pen.main else pen.accent, side > 0)
			for i = 0, 1 do
				local x = 0.05 + side * (0.5 - i * 0.12)
				local size = V(0.44 - i * 0.1, 0.11, 0.06)
				pen.box(size, V((x + 0.05) / 2, 1.08 - i * 0.16, 0), WHITE, false, side * 27)
			end
		end
		pen.ball(V(0.24, 0.24, 0.24), V(0.05, 1.12, 0), pen.accent, true)
	end,
	-- Crescent with an arrow through it.
	moon = function(pen)
		local points: { Vector3 } = {}
		for i = 0, 8 do
			local angle = math.rad(-240 + i * 37.5)
			table.insert(points, V(0.05 + math.cos(angle) * 0.42, 0.6 + math.sin(angle) * 0.42, 0))
		end
		local half = #points // 2 + 1
		pen.curve({ table.unpack(points, half) }, 0.26, 0.04, pen.accent, true)
		local other: { Vector3 } = {}
		for i = half, 1, -1 do
			table.insert(other, points[i])
		end
		pen.curve(other, 0.26, 0.04, pen.accent, true)
		pen.box(V(0.07, 1, 0.07), V(0.05, 0.66, 0), GOLD)
		pen.box(V(0.18, 0.18, 0.1), V(0.05, 1.2, 0), pen.main, false, 45)
	end,
	owlShield = function(pen)
		pen.ball(V(1, 1, 0.16), V(0.05, 0.5, 0), GOLD)
		pen.ball(V(0.82, 0.82, 0.2), V(0.05, 0.5, -0.02), pen.main)
		for _, side in { -1, 1 } do
			pen.ball(V(0.32, 0.32, 0.14), V(0.05 + side * 0.18, 0.58, -0.1), WHITE)
			pen.ball(V(0.2, 0.2, 0.14), V(0.05 + side * 0.18, 0.58, -0.14), pen.accent, true)
		end
		pen.box(V(0.14, 0.14, 0.12), V(0.05, 0.4, -0.14), GOLD, false, 45)
	end,
	bident = function(pen)
		pen.box(V(0.13, 0.62, 0.13), V(0.05, 0.28, 0), DARK)
		pen.box(V(0.26, 0.12, 0.2), V(0.05, 0.56, 0), GOLD)
		for _, side in { -1, 1 } do
			local x = 0.05 + side * 0.34
			local tip = V(0.05 + side * 0.2, 1.3, 0)
			pen.curve({ V(0.05, 0.6, 0), V(x, 0.8, 0), V(x, 1.02, 0), tip }, 0.17, 0.04, DARK)
			pen.ball(V(0.16, 0.34, 0.16), V(x, 1.04, 0), pen.accent, true)
		end
		pen.curve({ V(0.05, 0.66, 0), V(0.05, 1.05, 0) }, 0.24, 0.04, pen.accent, true)
	end,
	-- A golden thunderbolt breaks out of a cloud.
	stormBolt = function(pen)
		for i = -1, 1 do
			local size = 0.5 - math.abs(i) * 0.12
			pen.ball(V(size, size * 0.7, 0.46), V(0.05 + i * 0.32, 0.16, 0), WHITE)
		end
		pen.box(V(0.2, 0.52, 0.16), V(0.14, 0.52, 0), pen.accent, true, -28)
		pen.box(V(0.5, 0.15, 0.17), V(0.06, 0.76, 0), pen.main, false, 12)
		pen.box(V(0.17, 0.62, 0.16), V(0.16, 1.06, 0), pen.accent, true, -28)
	end,
	swordStone = function(pen)
		pen.box(V(0.66, 0.36, 0.56), V(0.05, 0.16, 0), STEEL, false, 6)
		pen.box(V(0.4, 0.22, 0.4), V(0.05, 0.38, 0), STEEL, false, -10)
		pen.box(V(0.16, 0.5, 0.08), V(0.05, 0.62, 0), WHITE)
		pen.box(V(0.06, 0.5, 0.12), V(0.05, 0.62, 0), pen.accent, true)
		pen.box(V(0.56, 0.12, 0.16), V(0.05, 0.92, 0), pen.main)
		pen.box(V(0.1, 0.26, 0.1), V(0.05, 1.08, 0), RED)
		pen.ball(V(0.2, 0.2, 0.2), V(0.05, 1.26, 0), pen.accent, true)
	end,
	volcano = function(pen)
		pen.box(V(0.9, 0.12, 0.7), V(0.05, 0.06, 0), Color3.fromRGB(79, 174, 60))
		for i = 0, 3 do
			local wide = 0.76 - i * 0.16
			pen.box(
				V(wide, 0.2, wide),
				V(0.05, 0.2 + i * 0.18, 0),
				if i % 2 == 0 then DARK else pen.main
			)
		end
		pen.curve({ V(0.05, 0.74, 0), V(0.05, 1.3, 0) }, 0.3, 0.05, pen.accent, true)
		for _, side in { -1, 1 } do
			local way = V(0.05 + side * 0.36, 1.1, 0)
			pen.curve({ V(0.05, 0.78, 0), way }, 0.18, 0.04, Color3.fromRGB(255, 90, 30), true)
		end
	end,
	wisp = function(pen)
		pen.box(V(0.56, 0.46, 0.5), V(0.05, 0.34, 0), WHITE, true)
		pen.curve({ V(0.05, 0.4, 0), V(0.2, 0.8, 0), V(0, 1.25, 0) }, 0.44, 0.05, pen.accent, true)
		for _, side in { -1, 1 } do
			local x = 0.05 + side * 0.24
			pen.curve(
				{ V(x, 0.66, -0.2), V(x + side * 0.12, 0.3, -0.24), V(x, -0.1, -0.2) },
				0.18,
				0.05,
				DARK
			)
		end
	end,
	crookedHat = function(pen)
		pen.box(V(1.15, 0.1, 1.05), V(0.05, 0.1, 0), DARK, false, 8)
		pen.box(V(0.62, 0.16, 0.6), V(0.05, 0.22, 0), Color3.fromRGB(46, 140, 134), false, 8)
		pen.box(V(0.58, 0.36, 0.56), V(0.07, 0.46, 0), DARK, false, -6)
		pen.box(V(0.6, 0.36, 0.58), V(0.2, 0.76, 0), DARK, false, -28)
		pen.box(V(0.12, 0.4, 0.12), V(-0.28, 0.42, -0.22), pen.accent, true, 18)
	end,
	nightCrown = function(pen)
		pen.box(V(0.8, 0.2, 0.7), V(0.05, 0.12, 0), GOLD)
		for i = -1, 1 do
			local x = 0.05 + i * 0.32
			pen.curve({ V(x, 0.18, 0), V(x + i * 0.14, 0.62, 0) }, 0.24, 0.04, GOLD)
		end
		pen.curve(
			{ V(0.25, 0.5, 0), V(-0.2, 0.7, 0), V(-0.2, 1.1, 0), V(0.25, 1.35, 0) },
			0.14,
			0.08,
			pen.accent,
			true
		)
		pen.box(V(0.28, 0.28, 0.2), V(0.2, 0.92, 0), Color3.fromRGB(255, 132, 32), true, 45)
	end,
	featherFan = function(pen)
		local colors = {
			Color3.fromRGB(47, 98, 232),
			Color3.fromRGB(240, 56, 154),
			Color3.fromRGB(92, 194, 58),
		}
		for i = -2, 2 do
			local way = V(math.sin(i * 0.5), math.cos(i * 0.5), 0)
			local foot = V(0.05, 0.16, 0)
			pen.curve({ foot, foot + way * 0.75 }, 0.16, 0.3, colors[(i + 2) % 3 + 1])
			pen.box(V(0.2, 0.2, 0.2), foot + way * 0.95, pen.accent, true, 45)
		end
		pen.box(V(0.8, 0.22, 0.4), V(0.05, 0.12, 0), GOLD)
	end,
	anglerLure = function(pen)
		pen.curve(
			{ V(-0.1, 0, 0), V(-0.15, 0.7, 0), V(0.2, 1.15, 0), V(0.5, 0.85, 0) },
			0.24,
			0.12,
			pen.main
		)
		pen.box(V(0.36, 0.36, 0.36), V(0.5, 0.64, 0), WHITE, true, 45)
		pen.curve({ V(0.5, 0.5, 0), V(0.5, 0.18, 0) }, 0.16, 0.03, pen.accent, true)
		for _, side in { -1, 1 } do
			pen.box(V(0.12, 0.26, 0.14), V(0.5 + side * 0.24, 0.66, 0), pen.accent, true, side * 45)
		end
	end,
}

-- By creature id.
local OF: { [string]: string } = {
	spark_hedgehog = "spikes",
	ash_rat = "roundEar",
	cinder_bat = "batWing",
	lava_toad = "eye",
	volcano_turtle = "shell",
	magma_crab = "pincer",
	smoke_vulture = "feather",
	ember_scorpion = "stinger",
	coal_wolf = "pointedEar",
	slag_golem = "rock",
	obsidian_spider = "spiderLegs",
	ember_cobra = "fang",
	inferno_shark = "fin",
	magma_bull = "bullHorn",
	comet_lion = "paw",
	lava_mantis = "sickle",
	hell_horse = "flame",
	fire_phoenix = "feather",
	volcano_dragon = "demonHorn",
	magma_titan = "fist",
	lava_hydra = "fang",
	inferno_demon = "demonHorn",
	ember_leviathan = "fin",
	sun_devourer = "sun",
	ember_cerberus = "pointedEar",
	spark_mouse = "roundEar",
	volt_beetle = "beetleHorn",
	shock_eel = "fin",
	spark_gecko = "curlTail",
	plasma_jelly = "jelly",
	chrome_fox = "pointedEar",
	storm_raven = "feather",
	thunder_ram = "ramHorn",
	neon_viper = "fang",
	thunder_panther = "paw",
	tesla_spider = "spiderLegs",
	cyber_rhino = "noseHorn",
	tesla_colossus = "coil",
	robo_rex = "fang",
	storm_mammoth = "tusk",
	volt_griffin = "feather",
	storm_dragon = "demonHorn",
	storm_kraken = "tentacle",
	mecha_gorilla = "fist",
	volt_wyvern = "batWing",
	thunder_reaper = "scythe",
	omega_guard = "shield",
	galaxy_serpent = "star",
	storm_god = "bolt",
	snow_hare = "hareEar",
	ice_penguin = "fin",
	polar_fox = "pointedEar",
	ice_seal = "fang",
	snow_owl = "feather",
	frost_wolf = "pointedEar",
	saber_tiger = "fang",
	polar_bear = "paw",
	woolly_rhino = "noseHorn",
	yeti = "snowball",
	giant_mammoth = "tusk",
	crystal_stag = "antler",
	ice_dragon = "iceCrystal",
	glacier_kraken = "tentacle",
	ice_king = "crown",
	aurora_leviathan = "aurora",
	scarab = "scarab",
	jerboa = "roundEar",
	sand_cobra = "cobraHood",
	desert_camel = "hump",
	tomb_scorpion = "stinger",
	desert_jackal = "pointedEar",
	mummy_warrior = "bandage",
	sand_worm = "wormMaw",
	nile_crocodile = "fang",
	temple_lion = "paw",
	sandstone_golem = "pyramid",
	sphinx = "cobraHood",
	anubis_guard = "ankh",
	horus_falcon = "horusEye",
	storm_djinn = "whirl",
	pharaoh_titan = "crook",
	sun_god_ra = "sun",
	poison_frog = "eye",
	rainbow_toucan = "feather",
	jungle_chameleon = "curlTail",
	moss_sloth = "sickle",
	thorn_boar = "tusk",
	snap_plant = "fang",
	jungle_jaguar = "paw",
	orchid_spider = "spiderLegs",
	swamp_lurker = "shell",
	silverback = "fist",
	giant_anaconda = "coil",
	paradise_peacock = "horusEye",
	ancient_treant = "antler",
	temple_golem = "pyramid",
	feathered_serpent = "feather",
	monkey_god = "crown",
	jungle_titan = "gem",
	jungle_god = "featherFan",
	compy = "fang",
	egg_hatchling = "shell",
	pachycephalosaurus = "ramHorn",
	dilophosaurus = "fin",
	parasaur = "hareEar",
	pterodactyl = "batWing",
	ankylosaurus = "shield",
	stegosaurus = "spikes",
	raptor = "sickle",
	triceratops = "noseHorn",
	brachiosaurus = "hump",
	spinosaurus = "fin",
	mosasaurus = "tentacle",
	t_rex = "fang",
	bone_rex = "scythe",
	meteor_dragon = "flame",
	primeval_god = "demonHorn",
	pangaea_titan = "volcano",
	crawling_hand = "hand",
	pumpkin_imp = "pumpkin",
	creepy_doll = "ribbon",
	mimic_chest = "chest",
	scarecrow = "strawHat",
	zombie = "eye",
	horror_clown = "balloon",
	weeping_lady = "lantern",
	mothman = "batWing",
	haunted_piano = "pianoKeys",
	werewolf = "paw",
	witch_hut = "hut",
	pumpkin_rider = "pumpkin",
	lighthouse_beast = "lighthouse",
	bogeyman = "scythe",
	el_silbon = "sack",
	krampus = "ramHorn",
	teke_teke = "wisp",
	skinwalker = "antler",
	tall_stranger = "crookedHat",
	nachtmahr = "nightCrown",
	battle_rooster = "feather",
	squire_pig = "curlTail",
	dungeon_rat = "key",
	jester_frog = "jesterCap",
	armored_warhorse = "horseshoe",
	goblin_archer = "bow",
	silver_knight = "shield",
	club_ogre = "club",
	stone_gargoyle = "batWing",
	rune_wizard = "wizardHat",
	royal_unicorn = "spiralHorn",
	black_knight = "sword",
	moss_wyvern = "batWing",
	siege_bear = "flag",
	castle_golem = "tower",
	crown_dragon = "flame",
	dragon_king = "crown",
	high_king = "swordStone",
	winged_sandal = "wing",
	amphora_crab = "amphora",
	wisdom_owl = "feather",
	satyr = "ramHorn",
	golden_ram = "ramHorn",
	harpy = "wing",
	centaur = "heroBow",
	minotaur = "bullHorn",
	medusa = "coil",
	pegasus = "wing",
	chimera = "paw",
	cyclops = "eye",
	hippocampus = "fin",
	bronze_talos = "spartanHelm",
	hermes = "caduceus",
	ares_warlord = "spartanHelm",
	artemis = "moon",
	athena = "owlShield",
	poseidon = "trident",
	hades = "bident",
	kronos_titan = "hourglass",
	zeus = "stormBolt",
	shadow_imp = "demonHorn",
	eye_bat = "batWing",
	night_cat = "pointedEar",
	lantern_ghost = "lantern",
	plague_crow = "feather",
	bone_hound = "fang",
	shade_weaver = "spiderLegs",
	wraith = "lantern",
	shadow_stag = "antler",
	mirror_knight = "shield",
	void_worm = "wormMaw",
	nightmare = "flame",
	shadow_demon = "demonHorn",
	rune_gargoyle = "rock",
	soul_reaper = "scythe",
	void_dragon = "batWing",
	shadow_king = "crown",
	abyss_lord = "anglerLure",
}

local DnaModel = {}

-- Name of what sits on the strands, nil if nobody chose anything for this creature.
function DnaModel.topper(creatureId: string): string?
	local name = OF[creatureId]
	return if name and TOPPERS[name] then name else nil
end

-- Loose model, everything is welded to its PrimaryPart "Grip".
function DnaModel.build(def: Types.CreatureDef, ufo: boolean): Model
	local model = Instance.new("Model")
	model.Name = "CarriedDna"
	local grip = Instance.new("Part")
	grip.Name = "Grip"
	grip.Size = Vector3.one * 0.2
	grip.Transparency = 1
	grip.CanCollide = false
	grip.CanTouch = false
	grip.CanQuery = false
	grip.Massless = true
	grip.Parent = model
	model.PrimaryPart = grip

	local function add(
		shape: Enum.PartType,
		size: Vector3,
		at: CFrame,
		color: Color3,
		glows: boolean?
	)
		local part = Instance.new("Part")
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.Massless = true
		part.CastShadow = false
		part.Color = if glows then neonColor(color) else color
		part.Material = if glows then Enum.Material.Neon else Enum.Material.SmoothPlastic
		if shape == Enum.PartType.Ball then
			-- Balls cannot be stretched, a mesh in a block can.
			local mesh = Instance.new("SpecialMesh")
			mesh.MeshType = Enum.MeshType.Sphere
			mesh.Parent = part
		else
			part.Shape = shape
		end
		part.Size = size
		part.CFrame = at
		part.Parent = model
		local weld = Instance.new("Weld")
		weld.Part0 = grip
		weld.Part1 = part
		weld.C0 = at
		weld.Parent = part
	end
	local function rod(a: Vector3, b: Vector3, width: number, color: Color3, glows: boolean?)
		local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		local at = CFrame.lookAt((a + b) / 2, b, up) * CFrame.Angles(0, math.rad(90), 0)
		add(Enum.PartType.Cylinder, V((b - a).Magnitude, width, width), at, color, glows)
	end

	local colors = { def.main, if ufo then UFO else def.accent }
	local function spot(strand: number, share: number): Vector3
		local angle = (share * TURNS + strand / 2) * math.pi * 2 - TURNS * math.pi * 2
		return V(math.cos(angle) * RADIUS, share * HEIGHT - BELOW, math.sin(angle) * RADIUS)
	end
	for strand, color in colors do
		local tint = color:Lerp(WHITE, 0.15)
		for i = 0, STEPS do
			local at = spot(strand, i / STEPS)
			add(Enum.PartType.Ball, Vector3.one * 0.3, CFrame.new(at), tint, strand == 2)
			if i > 0 then
				rod(spot(strand, (i - 1) / STEPS), at, 0.17, tint, strand == 2)
			end
		end
	end
	for i = 0, STEPS do
		rod(spot(1, i / STEPS), spot(2, i / STEPS), 0.09, colors[2]:Lerp(WHITE, 0.6), true)
	end

	local topper = TOPPERS[DnaModel.topper(def.id) or "gem"]
	for strand = 1, 2 do
		local foot = spot(strand, 1)
		local side = if foot.X > 0 then 1 else -1
		local function turned(at: Vector3): Vector3
			return foot + V(at.X * side, at.Y + 0.08, at.Z)
		end
		topper({
			main = colors[1],
			accent = colors[2],
			curve = function(points, from, to, color, glows)
				local pieces = (#points - 1) * 3
				local last = points[1]
				for i = 1, pieces do
					-- Smooth way through the points.
					local along = i / 3
					local index = math.min(math.floor(along), #points - 2)
					local t = along - index
					local a, b = points[index + 1], points[index + 2]
					local before = points[index] or a
					local after = points[index + 3] or b
					local point = 0.5
						* (
							2 * a
							+ (b - before) * t
							+ (2 * before - 5 * a + 4 * b - after) * t * t
							+ (3 * a - before - 3 * b + after) * t * t * t
						)
					local width = from + (to - from) * (i - 0.5) / pieces
					rod(turned(last), turned(point), width, color, glows)
					if i < pieces then
						local joint = Vector3.one * width
						add(Enum.PartType.Ball, joint, CFrame.new(turned(point)), color, glows)
					end
					last = point
				end
			end,
			ball = function(size, at, color, glows, tilt)
				local turn = CFrame.Angles(0, 0, math.rad((tilt or 0) * side))
				add(Enum.PartType.Ball, size, CFrame.new(turned(at)) * turn, color, glows)
			end,
			box = function(size, at, color, glows, tilt)
				local turn = CFrame.Angles(0, 0, math.rad((tilt or 0) * side))
				add(Enum.PartType.Block, size, CFrame.new(turned(at)) * turn, color, glows)
			end,
		})
	end

	local light = Instance.new("PointLight")
	light.Color = colors[2]
	light.Range = 9
	light.Brightness = 1.4
	light.Parent = grip
	local sparkle = Instance.new("ParticleEmitter")
	sparkle.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparkle.Color = ColorSequence.new(colors[2])
	sparkle.LightEmission = 1
	sparkle.Rate = 9
	sparkle.Lifetime = NumberRange.new(0.5, 0.9)
	sparkle.Speed = NumberRange.new(1, 2.5)
	sparkle.SpreadAngle = Vector2.new(180, 180)
	sparkle.Size = NumberSequence.new(0.35, 0)
	sparkle.Parent = grip
	return model
end

return DnaModel
