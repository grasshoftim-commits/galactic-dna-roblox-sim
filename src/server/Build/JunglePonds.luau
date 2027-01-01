--!strict
-- Ponds of the jungle. The bright ones with sand and water lilies are harmless. The small murky ones
-- between dark stones and bones belong to the piranhas, a fish skull warns of them; the fish
-- themselves swim on the clients, see Piranhas.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local JungleShapes = require(script.Parent.JungleShapes)
local Kit = require(script.Parent.Kit)
local MapKit = require(ReplicatedStorage.Shared.Util.MapKit)
local WildShapes = require(script.Parent.WildShapes)

local JunglePonds = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local WATER, SHALLOW, SAND = rgb(30, 176, 206), rgb(120, 240, 236), rgb(236, 212, 146)
local MURKY, MURKY_DARK, SCUM = rgb(50, 66, 34), rgb(20, 30, 22), rgb(122, 134, 40)
local MUD, STONE = rgb(66, 46, 34), rgb(62, 64, 70)
local BONE, HOLE = rgb(244, 236, 206), rgb(30, 22, 26)
local DANGER, PLANK = rgb(226, 40, 34), rgb(255, 196, 40)
local LEAF, LIME, PINK = JungleShapes.LEAF, JungleShapes.LIME, JungleShapes.PINK

local GLASS, GRASS, NEON = Enum.Material.Glass, Enum.Material.Grass, Enum.Material.Neon
local SLATE, WOOD = Enum.Material.Slate, Enum.Material.Wood

local part, disc = Kit.part, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

local function out(angle: number, distance: number): Vector3
	return V(math.sin(angle), 0, math.cos(angle)) * distance
end

function JunglePonds.clear(root: Instance, pond: MapKit.Circle, index: number)
	local at = JungleMap.ORIGIN + pond.at
	ghost(disc(root, pond.radius, 0.2, up(at, 0.04), SAND, Enum.Material.Sand))
	local water = ghost(disc(root, pond.radius * 0.88, 0.2, up(at, 0.09), SHALLOW, GLASS))
	water.Reflectance = 0.1
	ghost(disc(root, pond.radius * 0.66, 0.2, up(at, 0.12), WATER, GLASS)).Reflectance = 0.15
	local size = pond.radius / 26
	local frame = CFrame.new(at) * CFrame.Angles(0, index * 2, 0)
	local group = Kit.look(root, "jungle_pond", frame, V(size, 1, size))
	for i = 1, 5 do
		local angle = i * 1.9 + index
		local place = at + out(angle, pond.radius * (0.3 + i * 0.1))
		ghost(
			disc(group, 2 + i * 0.5, 0.3, up(place, 0.3), if i % 2 == 0 then LIME else LEAF, GRASS)
		)
		if i % 2 == 0 then
			local bloom = CFrame.new(up(place, 1)) * CFrame.Angles(0.6, angle, 0.6)
			local tint = if i == 2 then PINK else rgb(255, 236, 250)
			ghost(part(group, V(1.7, 1.7, 1.7), bloom, tint, NEON))
		end
	end
end

-- Board with the skeleton of a fish. Looks along -Z.
local function buildSign(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "jungle_sign", frame)
	ghost(part(root, V(0.9, 7, 0.9), frame * CFrame.new(0, 3.5, 0.6), JungleShapes.BARK, WOOD))
	local board = frame * CFrame.new(0, 6.6, 0) * CFrame.Angles(0, 0, 0.07)
	ghost(part(root, V(7.6, 5.8, 0.5), board * CFrame.new(0, 0, 0.1), DANGER, WOOD))
	ghost(part(root, V(6.8, 5, 0.5), board, PLANK, WOOD))
	local text = ghost(part(root, V(6.6, 1.3, 0.1), board * CFrame.new(0, -1.7, -0.3), HOLE))
	text:SetAttribute("Keep", true)
	Kit.text(text, "PIRANHAS!", rgb(255, 240, 210))
	-- Head, open jaw, an eye and the spine with its bones.
	local skull = board * CFrame.new(0, 0.75, -0.4)
	ghost(part(root, V(2.2, 2, 0.4), skull * CFrame.new(-1.1, 0.2, 0), BONE))
	local jaw = skull * CFrame.new(-1.6, -1, 0) * CFrame.Angles(0, 0, 0.3)
	ghost(part(root, V(2, 0.6, 0.4), jaw, BONE))
	ghost(part(root, V(0.75, 0.75, 0.5), skull * CFrame.new(-1, 0.5, 0), HOLE))
	ghost(part(root, V(2.8, 0.4, 0.3), skull * CFrame.new(1.2, 0.2, 0), BONE))
	for i = 1, 3 do
		local rib = skull * CFrame.new(0.1 + i * 0.75, 0.2, 0)
		ghost(part(root, V(0.35, 2.2 - i * 0.35, 0.3), rib, BONE))
	end
end

-- What is left of somebody: a spine with ribs that stick out of the mud.
local function buildBones(root: Instance, frame: CFrame)
	ghost(part(root, V(0.8, 0.8, 7), frame * CFrame.new(0, 0.6, 0), BONE))
	for i = -1, 1, 2 do
		for _, side in { -1, 1 } do
			local rib = frame
				* CFrame.new(side * 1.3, 1.7, i * 1.4)
				* CFrame.Angles(0, 0, side * 0.4)
			ghost(part(root, V(0.55, 3, 0.7), rib, BONE))
		end
	end
end

function JunglePonds.piranhas(root: Instance, pond: MapKit.Circle, index: number)
	local at, radius = JungleMap.ORIGIN + pond.at, pond.radius
	ghost(disc(root, radius + 3, 0.2, up(at, 0.06), MUD, Enum.Material.Mud))
	-- Its surface lies above the ground, players wade in it.
	local water = ghost(disc(root, radius, 0.6, up(at, 0.25), MURKY, GLASS))
	water.Reflectance = 0.05
	ghost(disc(root, radius * 0.68, 0.6, up(at, 0.28), MURKY_DARK, GLASS))
	-- Where the sign stands, seen from the landing zone.
	local front = if pond.at.X > 0 then -0.5 else 0.5
	local shore = CFrame.new(at) * CFrame.Angles(0, front + math.pi, 0)
	local group = Kit.look(root, "jungle_mire", shore, V(radius / 10, 1, radius / 10))
	for i = 1, 2 do
		local place = up(at + out(index + i * 2.3, radius * (0.5 + i * 0.12)), 0.6)
		ghost(disc(group, 1 + i * 0.5, 0.1, place, SCUM, GRASS))
	end
	local stones = 5
	for i = 1, stones do
		local angle = front + (i - 0.5) / stones * math.pi * 2
		local size = radius * (0.24 + (i * 7 + index) % 4 * 0.05)
		local frame = CFrame.new(up(at + out(angle, radius + 0.8), size * 0.2))
			* CFrame.Angles(0.25, i * 1.3, 0.3)
		ghost(part(group, V(size * 1.5, size * 0.9, size), frame, STONE, SLATE))
	end
	local place = at + out(front, radius + 1.8)
	buildSign(root, CFrame.new(place) * CFrame.Angles(0, math.pi + front * 0.6, 0))
	local rest = at + out(front + 2.51, radius + 1.4)
	buildBones(group, CFrame.new(rest) * CFrame.Angles(0, front + 2.51 + math.pi / 2, 0))
	Kit.emitter(water, {
		Name = "Bubbles",
		Texture = Kit.SPARKLE,
		Rate = 5,
		Lifetime = NumberRange.new(0.6, 1.4),
		Speed = NumberRange.new(0.6, 1.8),
		EmissionDirection = Enum.NormalId.Right, -- the axis of the disc points up
		LightInfluence = 0.5,
		Size = NumberSequence.new(0.5, 1),
		Transparency = NumberSequence.new(0.3, 1),
		Color = ColorSequence.new(rgb(190, 220, 90)),
	})
end

function JunglePonds.build(root: Instance)
	for index, pond in JungleMap.SOFT do
		JunglePonds.clear(root, pond, index)
	end
	for index, pond in JungleMap.PONDS do
		JunglePonds.piranhas(root, pond, index)
	end
end

return table.freeze(JunglePonds)
