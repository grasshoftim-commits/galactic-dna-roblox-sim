--!strict
-- Shows where creatures cannot go: a glowing ring around the rocket pads of a planet with slim
-- posts, a hardly visible wall of energy and labels. Wildlife decides who may enter, this is only
-- the look. Nothing here stops players or shots.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Kit = require(script.Parent.Kit)
local Planets = require(ReplicatedStorage.Shared.Planets)

local SafeZone = {}

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local MINT = Color3.fromRGB(90, 255, 170)
local AQUA = Color3.fromRGB(80, 235, 235)

local RADIUS = Config.SAFE_ZONE_RADIUS
local RIM = 14 -- the rocks at the edge of a planet take this much space
local RING_PIECES = 48
local WALL_PIECES = 24
local WALL_HEIGHT = 9
local POSTS = 8
local LABEL_RANGE = 320

-- Floats and always faces the camera, so it can be read from both sides.
local function buildLabel(parent: Instance, at: Vector3)
	local anchor = Kit.trim(parent, Vector3.one, CFrame.new(at), MINT)
	anchor.Name = "Label"
	anchor.Transparency = 1
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.new(20, 40, 3.4, 8)
	gui.LightInfluence = 0
	gui.MaxDistance = LABEL_RANGE
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.TextColor3 = MINT
	text.TextStrokeColor3 = Color3.fromRGB(8, 40, 34)
	text.TextStrokeTransparency = 0.2
	text.Text = "SICHERE ZONE"
	text.Parent = gui
	gui.Parent = anchor
end

local function buildPost(parent: Instance, foot: Vector3, lit: boolean)
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	local function drum(radius: number, height: number, y: number, tint: Color3, glows: boolean)
		local size = Vector3.new(height, radius * 2, radius * 2)
		local frame = CFrame.new(up(y)) * CFrame.Angles(0, 0, math.rad(90))
		local p = Kit.trim(parent, size, frame, tint, if glows then NEON else METAL)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	drum(1.1, 0.6, 0.3, Kit.DARK, false)
	drum(0.35, WALL_HEIGHT, WALL_HEIGHT / 2, Kit.METAL, false)
	drum(0.42, 2.4, WALL_HEIGHT * 0.55, AQUA, true)
	local head = drum(0.7, 0.9, WALL_HEIGHT + 0.4, MINT, true)
	if lit then
		Kit.light(head, MINT, 22, 0.9)
	end
end

function SafeZone.build(root: Instance, planet: Planets.Planet)
	local folder = Instance.new("Folder")
	folder.Name = "SafeZone"
	local centre = Planets.safeCentre(planet) - planet.origin

	-- Ground at an angle on the edge of the zone, 0 is towards the creatures. Nothing beyond the
	-- plateau: there the rocks of the rim close the circle.
	local function edge(angle: number): Vector3?
		local out = Vector3.new(math.sin(angle), 0, -math.cos(angle)) * RADIUS
		local offset = (centre + out) * Vector3.new(1, 0, 1)
		if offset.Magnitude > planet.radius - RIM then
			return nil
		end
		-- Above lava the ring floats.
		local height = planet.heightAt(offset) + (if planet.isBlocked(offset) then 0.9 else 0)
		return planet.origin + offset + Vector3.new(0, height, 0)
	end
	local function piece(angle: number, count: number, height: number, depth: number, y: number)
		local ground = edge(angle)
		if not ground then
			return nil
		end
		local width = 2 * math.pi * RADIUS / count + 0.1
		local frame = CFrame.new(ground + Vector3.new(0, y, 0)) * CFrame.Angles(0, -angle, 0)
		return Kit.trim(folder, Vector3.new(width, height, depth), frame, MINT, NEON)
	end

	for i = 1, RING_PIECES do
		piece(i / RING_PIECES * math.pi * 2, RING_PIECES, 0.24, 1.1, 0.12)
	end
	for i = 1, WALL_PIECES do
		local angle = i / WALL_PIECES * math.pi * 2
		local wall = piece(angle, WALL_PIECES, WALL_HEIGHT, 0.1, WALL_HEIGHT / 2)
		local line = piece(angle, WALL_PIECES, 0.14, 0.14, WALL_HEIGHT)
		if wall and line then
			wall.Color = Kit.neonColor(AQUA)
			wall.Transparency = 0.92
			line.Transparency = 0.35
		end
	end
	for i = 1, POSTS do
		local foot = edge((i - 0.5) / POSTS * math.pi * 2)
		if foot then
			buildPost(folder, foot, i % 2 == 0)
		end
	end
	-- One on each side of the way back from the hunt.
	for _, side in { -1, 1 } do
		local foot = edge(math.rad(side * 50))
		if foot then
			buildLabel(folder, foot + Vector3.new(0, WALL_HEIGHT + 4.5, 0))
		end
	end
	folder.Parent = root
end

return SafeZone
