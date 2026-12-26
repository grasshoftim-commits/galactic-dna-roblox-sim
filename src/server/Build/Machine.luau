--!strict
-- DNA fusion machine: a big glass tube with a turning helix, fed by four smaller tubes.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)

local Machine = {}

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL

local BLUE = Color3.fromRGB(50, 130, 255)
local PINK = Color3.fromRGB(255, 70, 200)
local ORANGE = Color3.fromRGB(255, 140, 40)
local SIDE_TUBE = 8.4 -- distance of the small tubes from the middle
local HELIX_RANGE = 90

local function buildSideTube(folder: Folder, at: CFrame, color: Color3)
	local foot = at.Position
	local function up(y: number): Vector3
		return foot + Vector3.new(0, y, 0)
	end
	Kit.disc(folder, 1.7, 1.4, up(0.7), DARK, STEEL)
	Kit.disc(folder, 1.75, 0.2, up(1.2), color, NEON)
	local glass = Kit.disc(folder, 1.1, 5.4, up(4), color, GLASS)
	glass.Transparency = 0.7
	glass.CastShadow = false
	Kit.helix(folder, up(1.6), 4.8, 0.6, 4, 0.22, Kit.CYAN, color)
	Kit.disc(folder, 1.5, 1, up(7.1), DARK, STEEL)
	Kit.disc(folder, 1.55, 0.2, up(6.9), color, NEON)
end

-- Heavy arm from the roof ring down to a side tube, with a light strip on its back.
local function buildArm(folder: Folder, frame: CFrame, color: Color3)
	local points =
		{ Vector3.new(0, 12.4, -4.6), Vector3.new(0, 11.6, -7.6), Vector3.new(0, 7.4, -SIDE_TUBE) }
	local lift = frame:VectorToWorldSpace(Vector3.new(0, 0.55, -0.5))
	for i = 1, 2 do
		local a, b = frame * points[i], frame * points[i + 1]
		Kit.beam(folder, a, b, 1.3, METAL, STEEL).CanCollide = false
		Kit.beam(folder, a + lift, b + lift, 0.45, color, NEON)
	end
end

-- Returns the core. Clients animate it while a mutation runs. The front looks to -Z.
function Machine.build(folder: Folder, at: CFrame): Part
	local centre = at.Position
	local function up(y: number): Vector3
		return centre + Vector3.new(0, y, 0)
	end

	-- Stepped platform with light rings.
	Kit.disc(folder, 7, 0.6, up(0.3), DARK, STEEL)
	Kit.disc(folder, 7.1, 0.15, up(0.45), BLUE, NEON)
	Kit.disc(folder, 5.6, 1.2, up(0.6), METAL, STEEL)
	Kit.disc(folder, 5.7, 0.15, up(1), Kit.CYAN, NEON)
	Kit.disc(folder, 4.4, 2, up(1), DARK, STEEL)
	Kit.disc(folder, 3.5, 0.2, up(2.05), PINK, NEON)

	-- Main tube.
	local glass = Kit.disc(folder, 3.4, 9.4, up(6.7), Color3.fromRGB(130, 130, 255), GLASS)
	glass.Transparency = 0.8
	glass.CastShadow = false
	local spinner = Kit.taggedModel(folder, "MachineHelix", Contract.TAG_SPINNER)
	spinner:SetAttribute("Range", HELIX_RANGE)
	local helix = Instance.new("Model")
	helix.Name = "Helix"
	helix.WorldPivot = CFrame.new(up(6.7))
	Kit.helix(helix, up(2.6), 8.2, 1.9, 12, 0.5, Kit.CYAN, PINK)
	helix.Parent = spinner

	-- Roof ring.
	Kit.disc(folder, 4.2, 1.2, up(11.6), DARK, STEEL)
	Kit.disc(folder, 4.3, 0.3, up(11.5), Kit.CYAN, NEON)
	Kit.disc(folder, 5.4, 1.2, up(12.8), METAL, STEEL)
	Kit.disc(folder, 5.5, 0.35, up(12.7), BLUE, NEON)
	Kit.disc(folder, 3.6, 0.8, up(13.8), DARK, STEEL)

	for i = 0, 3 do
		local frame = CFrame.new(centre) * at.Rotation * CFrame.Angles(0, math.rad(45 + i * 90), 0)
		local color = if i % 2 == 0 then BLUE else PINK
		buildArm(folder, frame, if i % 2 == 0 then ORANGE else BLUE)
		buildSideTube(folder, frame * CFrame.new(0, 0, -SIDE_TUBE), color)
		-- Glowing feed line from the small tube to the platform.
		local line = CFrame.new(0, 0.2, -SIDE_TUBE / 2 - 2.7)
		Kit.neon(folder, Vector3.new(0.5, 0.3, 2.4), frame * line, color)
		-- Clamps that hold the main tube.
		local clamp = frame * CFrame.new(0, 2.8, -3.7) * CFrame.Angles(math.rad(-18), 0, 0)
		Kit.part(folder, Vector3.new(1.6, 2.4, 1), clamp, METAL, STEEL)
	end

	local plate = at * CFrame.new(0, 1.9, -5.9) * CFrame.Angles(math.rad(12), 0, 0)
	local sign = Kit.part(folder, Vector3.new(7, 1.5, 0.3), plate, DARK, STEEL)
	Kit.neon(folder, Vector3.new(7.2, 0.12, 0.35), plate * CFrame.new(0, 0.78, 0), Kit.VIOLET)
	Kit.neon(folder, Vector3.new(7.2, 0.12, 0.35), plate * CFrame.new(0, -0.78, 0), Kit.VIOLET)
	Kit.text(sign, "DNA VERSCHMELZEN", Color3.new(1, 1, 1))

	local core = Kit.neon(folder, Vector3.one * 1.8, CFrame.new(up(6.7)), Kit.VIOLET)
	core.Name = "MachineCore"
	core.Shape = Enum.PartType.Ball
	core:SetAttribute("OwnerUserId", 0)
	Kit.light(core, Color3.fromRGB(150, 120, 255), 18, 1)
	CollectionService:AddTag(core, Contract.TAG_MACHINE)
	return core
end

return Machine
