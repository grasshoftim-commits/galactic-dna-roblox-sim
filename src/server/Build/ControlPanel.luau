--!strict
-- Control console beside a machine: sloped desk full of buttons, levers and dials, and a tilted
-- screen above it. It replaces the sign and the floor button of UpgradeButton and has the same
-- shape, so UpgradeButton.show works for both. Clients draw the screen, see UpgradeSigns.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local UpgradeButton = require(script.Parent.UpgradeButton)

local ControlPanel = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local DARK = Kit.DARK
local BLACK = Color3.fromRGB(8, 9, 14)
local GREEN = Color3.fromRGB(70, 255, 100)
local RED = Color3.fromRGB(255, 60, 50)
local REACH = 2.9 -- from the player to the middle of the console

-- `at` is the floor below the player, who looks to +Z at the console. `machine` is the point
-- where the cable of the console ends.
function ControlPanel.build(
	folder: Folder,
	at: CFrame,
	object: string,
	color: Color3,
	machine: Vector3
): UpgradeButton.Button
	local model = Kit.taggedModel(folder, "Upgrade", Contract.TAG_UPGRADE)
	model:SetAttribute("Title", object)
	model:SetAttribute("Compact", true)
	local tones = Kit.tones(color)
	local foot = at * CFrame.new(0, 0, REACH)

	local function solid(size: Vector3, place: CFrame, tint: Color3): Part
		return Kit.part(model, size, foot * place, tint, METAL)
	end
	local function glow(size: Vector3, place: CFrame, tint: Color3): Part
		return Kit.trim(model, size, foot * place, tint, NEON)
	end

	-- Cabinet with side plates in front of which the desk leans.
	solid(Vector3.new(4.4, 0.4, 1.9), CFrame.new(0, 0.2, 0), DARK)
	local cabinet = solid(Vector3.new(4.1, 1.9, 1.4), CFrame.new(0, 1.35, 0.15), Kit.METAL)
	model.PrimaryPart = cabinet
	solid(Vector3.new(2.8, 2, 0.5), CFrame.new(0, 3, 0.95), DARK)
	glow(Vector3.new(4.45, 0.12, 1.95), CFrame.new(0, 0.42, 0), color)
	for _, side in { -1, 1 } do
		solid(Vector3.new(0.3, 2.5, 1.8), CFrame.new(side * 2.2, 1.25, 0.1), DARK)
		glow(Vector3.new(0.08, 1.7, 0.14), CFrame.new(side * 2.38, 1.35, -0.5), tones.deep)
	end
	for i = 0, 2 do
		local slot = CFrame.new(0.9, 1 + i * 0.3, -0.57)
		Kit.trim(model, Vector3.new(1.7, 0.12, 0.06), foot * slot, BLACK)
	end
	for i = 0, 3 do
		local lamp = CFrame.new(-0.55 - i * 0.4, 1.35, -0.59)
		local tint = if i % 2 == 0 then color else tones.light
		glow(Vector3.new(0.2, 0.2, 0.1), lamp, tint).Name = "Lamp"
	end

	-- The desk: -Z of `desk` is its upper side, +Y points away from the player.
	local desk = CFrame.new(0, 2.55, -0.2) * CFrame.Angles(math.rad(60), 0, 0)
	solid(Vector3.new(4.7, 1.9, 0.3), desk, DARK)
	glow(Vector3.new(4.75, 0.1, 0.34), desk * CFrame.new(0, -0.93, 0), color)
	local function on(x: number, y: number, height: number): CFrame
		return desk * CFrame.new(x, y, -0.15 - height / 2)
	end
	local function knob(
		x: number,
		y: number,
		radius: number,
		height: number,
		tint: Color3,
		material: Enum.Material
	)
		local place = foot * on(x, y, height) * CFrame.Angles(0, math.rad(90), 0)
		local size = Vector3.new(height, radius * 2, radius * 2)
		Kit.trim(model, size, place, tint, material).Shape = Enum.PartType.Cylinder
	end

	-- Seen by the player +X is on the left. Rows of buttons:
	local shades = { color, tones.deep, tones.light, tones.cool, tones.warm }
	for row = 0, 3 do
		for column = 0, 4 do
			local index = row * 2 + column
			local button = on(2 - column * 0.34, 0.58 - row * 0.36, 0.12)
			local lit = index % 3 ~= 1
			local p = Kit.trim(
				model,
				Vector3.new(0.24, 0.24, 0.12),
				foot * button,
				if lit then shades[index % #shades + 1] else Kit.PANEL,
				if lit then NEON else METAL
			)
			if index % 5 == 0 then
				p.Name = "Lamp"
			end
		end
	end
	-- Three levers in different positions.
	for i, tilt in { -28, 12, 30 } do
		local x = 0.75 - i * 0.42
		Kit.trim(model, Vector3.new(0.14, 1.2, 0.06), foot * on(x, 0, 0.06), BLACK)
		local base = desk * CFrame.new(x, 0, -0.15) * CFrame.Angles(math.rad(tilt), 0, 0)
		local rod = Vector3.new(0.09, 0.09, 0.62)
		Kit.trim(model, rod, foot * base * CFrame.new(0, 0, -0.31), Kit.PANEL, METAL)
		local grip = Vector3.new(0.3, 0.18, 0.18)
		glow(grip, base * CFrame.new(0, 0, -0.65), if i == 2 then tones.light else color)
	end
	-- Two dials above a gauge.
	for i = 0, 1 do
		local x = -1.15 - i * 0.75
		knob(x, 0.52, 0.27, 0.08, color, NEON)
		knob(x, 0.52, 0.22, 0.2, Kit.METAL, METAL)
		local mark = on(x, 0.52, 0.24) * CFrame.Angles(0, 0, math.rad(35 - i * 80))
		glow(Vector3.new(0.06, 0.2, 0.24), mark * CFrame.new(0, 0.1, 0), tones.light)
	end
	knob(-1.5, -0.32, 0.5, 0.08, color, NEON)
	knob(-1.5, -0.32, 0.44, 0.12, Kit.PANEL, METAL)
	for i = -2, 2 do
		local tick = on(-1.5, -0.32, 0.14) * CFrame.Angles(0, 0, math.rad(i * 45))
		local tint = if i == -2 then RED else DARK
		local size = Vector3.new(0.05, 0.1, 0.14)
		Kit.trim(model, size, foot * tick * CFrame.new(0, 0.36, 0), tint)
	end
	local needle = on(-1.5, -0.32, 0.16) * CFrame.Angles(0, 0, math.rad(-38))
	Kit.trim(model, Vector3.new(0.05, 0.34, 0.16), foot * needle * CFrame.new(0, 0.14, 0), RED)

	-- Screen, leaning back towards the eyes of the player.
	local head = CFrame.new(0, 4.3, 0.85) * CFrame.Angles(math.rad(18), 0, 0)
	solid(Vector3.new(4.3, 2.6, 0.5), head, DARK)
	local size = Vector3.new(3.7, 2.1, 0.1)
	local screen = Kit.part(model, size, foot * head * CFrame.new(0, 0, -0.24), BLACK)
	screen.Name = "Screen"
	screen.CanCollide = false
	for _, side in { -1, 1 } do
		local tube = head * CFrame.new(side * 2.02, 0, -0.25)
		glow(Vector3.new(0.12, 2.2, 0.14), tube, GREEN).Name = "Status"
		local rim = head * CFrame.new(0, side * 1.2, -0.25)
		glow(Vector3.new(3.8, 0.07, 0.1), rim, color)
		-- Little lamps on top like a row of fuses.
		local fuse = head * CFrame.new(side * 1.5, 1.42, 0)
		glow(Vector3.new(0.4, 0.24, 0.3), fuse, tones.light).Name = "Lamp"
	end
	glow(Vector3.new(1.6, 0.16, 0.36), head * CFrame.new(0, 1.38, 0), GREEN).Name = "Status"
	Kit.light(screen, color, 9, 0.7)

	-- Cable from the back of the cabinet down to the machine.
	local plug = foot * Vector3.new(0, 1.2, 0.8)
	local way = machine - plug
	local ground = Vector3.new(way.X, 0, way.Z) * 0.3 + plug - Vector3.new(0, 1, 0)
	Kit.cable(model, plug, ground, 0, 0.34, 2, color)
	Kit.cable(model, ground, machine, 0, 0.34, 6, color)

	local prompt = Kit.ownedPrompt(cabinet, "Upgraden", object)
	prompt.HoldDuration = 1 -- nobody buys by accident
	prompt.MaxActivationDistance = 8
	return { model = model, prompt = prompt, spot = at.Position }
end

return ControlPanel
