--!strict
-- Everything around the launch pad of a lab: service tower with arms, fuel tanks with pipes,
-- floodlights, a status board, warning stripes and steam.
-- Space of the pad: its middle on the ground, the hatch looks to -Z. The rocket rises straight up,
-- so nothing reaches into its way.

local Kit = require(script.Parent.Kit)
local Reactor = require(script.Parent.Reactor)

local LaunchPad = {}

local STEEL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local GRATE = Enum.Material.SmoothPlastic
local DARK, METAL, PANEL = Kit.DARK, Kit.METAL, Kit.PANEL
local WHITE = Color3.new(1, 1, 1)
local RED = Color3.fromRGB(255, 60, 50)
local GREEN = Color3.fromRGB(70, 255, 100)
local ORANGE = Color3.fromRGB(235, 110, 35)
local LAMP = Color3.fromRGB(255, 244, 214)
local SCREEN = Color3.fromRGB(8, 12, 22)

local TOWER_HEIGHT = 26
local TOWER_HALF = 1.7
local FLOOR_STEP = 6.5

-- Lattice tower; its -Z side looks at the rocket, `reach` is the way from there to the hull.
local function tower(folder: Instance, at: CFrame, reach: number, color: Color3)
	local function point(x: number, y: number, z: number): Vector3
		return at * Vector3.new(x * TOWER_HALF, y, z * TOWER_HALF)
	end
	Kit.part(folder, Vector3.new(4.6, 0.8, 4.6), at * CFrame.new(0, 0.4, 0), DARK, STEEL)
	local corners = { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } }
	for index, corner in corners do
		local x, z = corner[1], corner[2]
		Kit.beam(folder, point(x, 0, z), point(x, TOWER_HEIGHT, z), 0.5, ORANGE, STEEL)
		local other = corners[index % 4 + 1]
		for floor = 0, TOWER_HEIGHT / FLOOR_STEP - 1 do
			local low, high = floor * FLOOR_STEP, (floor + 1) * FLOOR_STEP
			local a, b = point(x, low, z), point(other[1], high, other[2])
			local brace = Kit.beam(folder, a, b, 0.22, PANEL, STEEL)
			brace.CanCollide = false
			brace.CastShadow = false
		end
	end
	for floor = 1, TOWER_HEIGHT / FLOOR_STEP do
		local deck = at * CFrame.new(0, floor * FLOOR_STEP, 0)
		Kit.part(folder, Vector3.new(4.2, 0.35, 4.2), deck, METAL, GRATE)
		Kit.trim(folder, Vector3.new(4.3, 0.14, 4.3), deck, color, NEON)
	end

	-- Two arms hold the rocket, a fuel hose hangs below each of them.
	for _, y in { 13.2, 19.7 } do
		local long = reach - (if y > 15 then 0 else 0.8)
		local arm = at * CFrame.new(0, y, -TOWER_HALF - long / 2)
		Kit.part(folder, Vector3.new(1.3, 0.9, long), arm, ORANGE, STEEL)
		Kit.trim(folder, Vector3.new(1.36, 0.16, long), arm, color, NEON)
		local tip = arm * CFrame.new(0, 0, -long / 2)
		Kit.trim(folder, Vector3.new(2.6, 1.5, 0.5), tip, DARK, STEEL)
		local from = at * Vector3.new(0.4, y - 0.6, -TOWER_HALF)
		Kit.cable(folder, from, tip * Vector3.new(0.4, -0.6, 0), 1.6, 0.3, 6, color)
		Reactor.steam(folder, tip.Position)
	end

	-- Mast with a red light.
	Kit.beam(folder, point(0, TOWER_HEIGHT, 0), point(0, TOWER_HEIGHT + 4, 0), 0.3, PANEL, STEEL)
	local top = CFrame.new(point(0, TOWER_HEIGHT + 4.3, 0))
	local beacon = Kit.ellipsoid(folder, Vector3.one, top, RED, NEON)
	Kit.light(beacon, RED, 18, 1.2)
end

-- Round tank on legs, with a pipe along the ground to the pad.
local function fuelTank(folder: Instance, at: CFrame, goal: Vector3, name: string, color: Color3)
	local middle = at * CFrame.new(0, 4.6, 0)
	Kit.ellipsoid(folder, Vector3.one * 6.4, middle, PANEL, STEEL).CanCollide = true
	Kit.ring(folder, middle.Position, 3.2, 20, 0.7, 0.2, color, NEON)
	for i = 0, 3 do
		local leg = at * CFrame.Angles(0, math.rad(45 + 90 * i), 0)
		Kit.beam(
			folder,
			leg * Vector3.new(0, 0, -2.9),
			leg * Vector3.new(0, 4, -2.4),
			0.5,
			DARK,
			STEEL
		)
	end
	Kit.disc(folder, 0.8, 0.9, middle * Vector3.new(0, 3.3, 0), DARK, STEEL)
	Reactor.steam(folder, middle * Vector3.new(0, 4, 0))
	local plate =
		Kit.part(folder, Vector3.new(3.4, 1.3, 0.2), at * CFrame.new(0, 2.3, -3.2), DARK, STEEL)
	Kit.text(plate, name, color:Lerp(WHITE, 0.4))
	local outlet = at * Vector3.new(0, 0.5, 0)
	Kit.beam(folder, at * Vector3.new(0, 1.8, 0), outlet, 0.7, METAL, STEEL)
	local pipe = Kit.beam(folder, outlet, goal, 0.6, METAL, STEEL)
	pipe.CastShadow = false
	for i = 1, 3 do
		local flange = CFrame.lookAt(outlet:Lerp(goal, i / 4), goal)
		Kit.trim(folder, Vector3.new(0.85, 0.85, 0.3), flange, color, NEON)
	end
end

-- Mast with four lamps that look at the rocket.
local function floodlight(folder: Instance, at: CFrame, goal: Vector3)
	local top = at * Vector3.new(0, 11, 0)
	Kit.disc(folder, 0.9, 0.6, at * Vector3.new(0, 0.3, 0), DARK, STEEL)
	Kit.beam(folder, at.Position, top, 0.45, METAL, STEEL)
	local head = CFrame.lookAt(top, goal)
	Kit.trim(folder, Vector3.new(3.2, 2.2, 0.5), head, DARK, STEEL)
	for _, x in { -0.75, 0.75 } do
		for _, y in { -0.5, 0.5 } do
			local lamp = head * CFrame.new(x, y, -0.3)
			Kit.trim(folder, Vector3.new(1.2, 0.8, 0.15), lamp, LAMP, NEON)
		end
	end
	local glow = Kit.trim(folder, Vector3.one * 0.2, head * CFrame.new(0, 0, -1), LAMP)
	glow.Transparency = 1
	local spot = Instance.new("SpotLight")
	spot.Face = Enum.NormalId.Front
	spot.Angle = 55
	spot.Range = 34
	spot.Brightness = 1.6
	spot.Color = LAMP
	spot.Shadows = false
	spot.Parent = glow
end

-- Big board that says the rocket is ready; readable from -Z.
local function board(folder: Instance, at: CFrame, color: Color3)
	for _, x in { -3, 3 } do
		Kit.part(folder, Vector3.new(0.5, 5, 0.5), at * CFrame.new(x, 2.5, 0.2), METAL, STEEL)
	end
	local middle = at * CFrame.new(0, 6.6, 0)
	Kit.part(folder, Vector3.new(8, 4.4, 0.6), middle, DARK, STEEL)
	local function line(y: number, height: number, text: string, tint: Color3)
		local size = Vector3.new(7.3, height, 0.1)
		local row = Kit.trim(folder, size, middle * CFrame.new(0, y, -0.32), SCREEN)
		Kit.text(row, text, tint)
	end
	line(1.25, 1.1, "🚀 STARTPLATZ", WHITE)
	line(-0.05, 1.3, "T - 10", color:Lerp(WHITE, 0.35))
	line(-1.35, 1.1, "BEREIT ZUM START", GREEN)
	for _, y in { -2.25, 2.25 } do
		Kit.trim(folder, Vector3.new(8.1, 0.14, 0.7), middle * CFrame.new(0, y, 0), color, NEON)
	end
end

-- `outside` is 1 or -1: on which X side of the pad the edge of the terrace is.
function LaunchPad.build(parent: Instance, pad: CFrame, outside: number, color: Color3)
	local folder = Instance.new("Folder")
	folder.Name = "LaunchPad"
	local tones = Kit.tones(color)

	-- Octagon of warning stripes, open in front of the ladder.
	for i = 1, 7 do
		local turn = pad * CFrame.Angles(0, i * math.pi / 4, 0)
		local across = CFrame.Angles(0, math.rad(90), 0)
		Reactor.hazard(folder, turn * CFrame.new(0, 0.05, -10.7) * across, 8.8)
	end
	-- Lamps in the floor lead to the ladder.
	for i = 0, 4 do
		for _, x in { -2.6, 2.6 } do
			local spot = pad * Vector3.new(x, 0.12, -11.5 - i * 3)
			Kit.disc(folder, 0.45, 0.2, spot, if i % 2 == 0 then color else tones.light, NEON)
		end
	end
	-- Black marks of all the starts before.
	for i = 0, 7 do
		local mark = pad * CFrame.Angles(0, i * math.pi / 4 + 0.3, 0) * CFrame.new(0, 0.54, -5.6)
		local size = Vector3.new(1.2 + i % 3 * 0.4, 0.04, 3.6)
		Kit.trim(folder, size, mark, Color3.fromRGB(16, 16, 20)).Transparency = 0.35
	end

	-- The tower stands behind the rocket on the side of the lab.
	local foot = pad * Vector3.new(-outside * 9.6, 0.1, 9.6)
	local centre = pad * Vector3.new(0, 0.1, 0)
	local reach = (foot - centre).Magnitude - TOWER_HALF - 6
	tower(folder, CFrame.lookAt(foot, centre), reach, color)

	board(
		folder,
		pad * CFrame.new(outside * 7, 0.1, 13) * CFrame.Angles(0, math.rad(outside * 12), 0),
		color
	)
	fuelTank(
		folder,
		pad * CFrame.new(-outside * 2.5, 0.1, 21),
		pad * Vector3.new(-outside * 1, 0.5, 10),
		"TREIBSTOFF",
		color
	)
	fuelTank(
		folder,
		pad * CFrame.new(outside * 6.5, 0.1, 21),
		pad * Vector3.new(outside * 3, 0.5, 9.4),
		"SAUERSTOFF",
		tones.cool
	)
	local nose = pad * Vector3.new(0, 14, 0)
	floodlight(folder, pad * CFrame.new(outside * 10.8, 0, -8.6), nose)
	floodlight(folder, pad * CFrame.new(-outside * 11, 0, -8.6), nose)

	for i, spot in { Vector2.new(-10.6, 16.4), Vector2.new(-8.2, 17.4), Vector2.new(10.4, 9) } do
		local tint = if i == 3 then tones.warm else color
		Reactor.barrel(folder, pad * Vector3.new(outside * spot.X, 0.1, spot.Y), tint)
	end
	for _, x in { -7.4, 7.4 } do
		Reactor.steam(folder, pad * Vector3.new(x, 0.4, 7.4))
	end
	folder.Parent = parent
end

return LaunchPad
