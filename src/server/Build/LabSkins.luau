--!strict
-- Skins for a whole lab, the reward for a complete planet in the index. The building that is already
-- there gets new colours and materials, some of its own decoration steps aside, and a look from
-- LabLooks grows around it: a huge centrepiece on the roof, a new front and new walls inside.
-- Rocket, machine, treadmill and enclosure keep their look, they have levels.

local Looks = script.Parent.LabLooks
local LookKit = require(Looks.LookKit)
local Pen = require(script.Parent.Pen)
local Workshop = require(script.Parent.Workshop)

type Target = { folder: Folder, origin: CFrame }
type Original = { color: Color3, material: Enum.Material, transparency: number }

local LabSkins = {}

local SKINS: { [string]: LookKit.Look } = {
	magma = require(Looks.Magma),
	electro = require(Looks.Electro),
	ice = require(Looks.Ice),
	desert = require(Looks.Desert),
	jungle = require(Looks.Jungle),
	horror = require(Looks.Horror),
	olympus = require(Looks.Olympus),
	medieval = require(Looks.Medieval),
	shadow = require(Looks.Shadow),
	dino = require(Looks.Dino),
}
LabSkins.SKINS = SKINS

local NAME = "Skin"
local NEON, GLASS = Enum.Material.Neon, Enum.Material.Glass
local WHITE = Color3.new(1, 1, 1)
local BUILDING = { Hall = true, Back = true, Decor = true } -- models that belong to it
local ASIDE = { EnergyRing = true, EnergyRingHigh = true } -- the look has its own crown

-- Colours of the texts on the signs.
local texts: { [Folder]: { [TextLabel]: Color3 } } = {}
local originals: { [Folder]: { [BasePart]: Original } } = {}
local aside: { [Folder]: { BasePart } } = {}

-- Everything that belongs to the building itself.
local function survey(folder: Folder)
	local found: { [BasePart]: Original } = {}
	local hidden: { BasePart } = {}
	local labels: { [TextLabel]: Color3 } = {}
	local function add(instance: Instance, away: boolean)
		if instance:IsA("BasePart") and instance.Transparency < 1 then
			found[instance] = {
				color = instance.Color,
				material = instance.Material,
				transparency = instance.Transparency,
			}
			if away then
				table.insert(hidden, instance)
			end
			for _, label in instance:GetDescendants() do
				if label:IsA("TextLabel") then
					labels[label] = label.TextColor3
				end
			end
		end
	end
	local function visit(parent: Instance, away: boolean)
		for _, child in parent:GetChildren() do
			local gone = away or ASIDE[child.Name] == true
			add(child, gone)
			visit(child, gone)
		end
	end
	for _, child in folder:GetChildren() do
		add(child, false)
		if BUILDING[child.Name] then
			visit(child, false)
		end
	end
	originals[folder], texts[folder], aside[folder] = found, labels, hidden
end

local function repaint(part: BasePart, original: Original, skin: LookKit.Look)
	local _, saturation, value = original.color:ToHSV()
	local material = original.material
	if material == NEON or material == GLASS then
		if saturation > 0.3 then
			-- The pale lights get the second colour. The brightness stays, so that the shades of the
			-- lab can still be told apart.
			local tint = if saturation < 0.62 then skin.accent else skin.glow
			local hue, strong = tint:ToHSV()
			part.Color = Color3.fromHSV(hue, math.min(strong, saturation), value)
		end
		return
	end
	if saturation > 0.6 then
		return -- warning stripes
	end
	part.Color = skin.dark:Lerp(skin.light, value)
	if material == Enum.Material.DiamondPlate then
		part.Material = skin.plate
	elseif material == Enum.Material.Metal then
		part.Material = skin.wall
	end
end

-- The looks are drawn for a shorter enclosure. What is behind it moves back with the wall, and what
-- stands beside it spreads over the whole length.
local LONGER = Pen.LENGTH - LookKit.PEN_LENGTH
local SIDE_FROM, SIDE_TO = LookKit.ROOF_END, LookKit.BACK - 3
local LONG_PIECE = 9 -- studs along the enclosure; shorter ones keep their length

local function deeper(z: number): number
	return z + LONGER * math.clamp((z - SIDE_FROM) / (SIDE_TO - SIDE_FROM), 0, 1)
end

local function spread(skin: Instance, origin: CFrame)
	local function moved(position: Vector3): Vector3
		local at = origin:PointToObjectSpace(position)
		return origin * Vector3.new(at.X, at.Y, deeper(at.Z))
	end
	for _, piece in skin:GetChildren() do
		if piece:IsA("Model") or piece:IsA("Folder") then
			for _, inner in piece:GetChildren() do
				if inner:IsA("Model") then
					local pivot = inner.WorldPivot
					inner:PivotTo(pivot + moved(pivot.Position) - pivot.Position)
				end
			end
		elseif piece:IsA("BasePart") then
			if piece.Name == "Anchor" then
				for _, source in piece:GetChildren() do
					if source:IsA("Attachment") then
						source.WorldPosition = moved(source.WorldPosition)
					end
				end
				continue
			end
			local frame, size = piece.CFrame, piece.Size
			local axes = {
				{ way = frame.XVector, long = size.X, unit = Vector3.xAxis },
				{ way = frame.YVector, long = size.Y, unit = Vector3.yAxis },
				{ way = frame.ZVector, long = size.Z, unit = Vector3.zAxis },
			}
			local main, most = axes[1], 0
			for _, axis in axes do
				local along = math.abs(axis.way:Dot(origin.ZVector)) * axis.long
				if along > most then
					main, most = axis, along
				end
			end
			if most < LONG_PIECE then
				piece.Position = moved(frame.Position)
				continue
			end
			local half = main.way * main.long / 2
			local from, to = moved(frame.Position - half), moved(frame.Position + half)
			local way = to - from
			piece.Size = size + main.unit * (way.Magnitude - main.long)
			piece.CFrame = CFrame.fromRotationBetweenVectors(main.way, way.Unit) * frame.Rotation
				+ (from + to) / 2
		end
	end
end

-- Builds the look of a planet at the origin of a lab.
function LabSkins.build(id: string, origin: CFrame): Model
	local skin = SKINS[id]
	local brush = Workshop.new(NAME, origin, skin.theme)
	skin.build(brush)
	spread(brush.skin, origin)
	return brush.skin
end

-- nil brings back how the lab was built.
function LabSkins.show(lab: Target, id: string?)
	local folder = lab.folder
	local skin = if id then SKINS[id] else nil
	local old = folder:FindFirstChild(NAME)
	if old then
		old:Destroy()
	end
	if not originals[folder] then
		if not skin then
			return -- never had one
		end
		survey(folder)
	end
	for label, color in texts[folder] do
		label.TextColor3 = if skin then skin.glow:Lerp(WHITE, 0.45) else color
	end
	for part, original in originals[folder] do
		part.Color, part.Material = original.color, original.material
		part.Transparency = original.transparency
		if skin then
			repaint(part, original, skin)
		end
	end
	if skin and id then
		for _, part in aside[folder] do
			part.Transparency = 1
		end
		LabSkins.build(id, lab.origin).Parent = folder
	end
end

return LabSkins
