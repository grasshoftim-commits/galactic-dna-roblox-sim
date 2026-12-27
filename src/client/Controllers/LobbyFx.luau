--!strict
-- Electricity in the lobby: a closed ring of lightning from tower to tower around the island, and
-- short sparks around the tips. Pure decoration, and only while the lobby can be seen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local LobbyMap = require(ReplicatedStorage:WaitForChild("Shared").Util.LobbyMap)

local ARC = Color3.fromRGB(80, 190, 255)
local VIOLET = Color3.fromRGB(170, 100, 255)
local PALE = Color3.fromRGB(225, 245, 255)
local VISIBLE = 1100 -- from the camera to the middle of the lobby
local SPARK_RANGE = 420
local SPARK_PAUSE = 0.4
local PIECES = 10 -- of every bolt
local STRIKE = 0.09 -- seconds until a bolt takes another way

type Strand = { points: { Attachment }, beams: { Beam }, width: number, sway: number }
type Arc = { from: Vector3, to: Vector3, side: Vector3, strands: { Strand }, nextStrike: number }
type Tip = { at: Vector3, radius: number }

local LobbyFx = {}

local tips: { Tip } = {}
local arcs: { Arc } = {}

local function buildStrand(
	holder: BasePart,
	from: Vector3,
	to: Vector3,
	color: Color3,
	width: number,
	sway: number,
	halo: boolean
): Strand
	local points: { Attachment }, beams: { Beam } = {}, {}
	for i = 0, PIECES do
		local point = Instance.new("Attachment")
		point.Position = from:Lerp(to, i / PIECES)
		point.Parent = holder
		points[i + 1] = point
	end
	local function add(i: number, tint: Color3, wide: number, transparency: number, order: number)
		local beam = Instance.new("Beam")
		beam.Attachment0, beam.Attachment1 = points[i], points[i + 1]
		beam.Color = ColorSequence.new(tint)
		beam.Transparency = NumberSequence.new(transparency)
		beam.Width0, beam.Width1 = wide, wide
		beam.Segments = 1
		beam.FaceCamera = true
		beam.LightEmission = 1
		beam.LightInfluence = 0
		beam.ZOffset = order
		beam.Parent = holder
		return beam
	end
	for i = 1, PIECES do
		if halo then
			add(i, color, width * 4.5, 0.78, 0)
		end
		table.insert(beams, add(i, if halo then PALE else color, width, 0, 0.2))
	end
	return { points = points, beams = beams, width = width, sway = sway }
end

local function strike(arc: Arc)
	local way = arc.to - arc.from
	local length = way.Magnitude
	for _, strand in arc.strands do
		for i = 2, PIECES do
			local share = (i - 1) / PIECES
			-- Free in the middle, tied to the tips at both ends.
			local loose = math.sin(share * math.pi)
			local sway = length * strand.sway * (0.35 + 0.65 * loose)
			strand.points[i].Position = arc.from
				+ way * (share + (math.random() - 0.5) * 0.05)
				+ arc.side * (math.random() - 0.5) * 2 * sway
				+ Vector3.yAxis * ((math.random() - 0.5) * 2 * sway + length * 0.05 * loose)
		end
		local width = strand.width * (0.6 + math.random() * 0.8)
		for _, beam in strand.beams do
			beam.Width0, beam.Width1 = width, width
		end
	end
end

local function buildRing(holder: BasePart)
	for index, tip in tips do
		local other = tips[index % #tips + 1]
		local flat = (other.at - tip.at) * Vector3.new(1, 0, 1)
		local color = if index % 2 == 0 then VIOLET else ARC
		local arc: Arc = {
			from = tip.at,
			to = other.at,
			side = flat.Unit:Cross(Vector3.yAxis),
			strands = {
				buildStrand(holder, tip.at, other.at, color, 1.1, 0.035, true),
				buildStrand(holder, tip.at, other.at, color, 0.5, 0.07, false),
			},
			nextStrike = 0,
		}
		strike(arc)
		table.insert(arcs, arc)
	end
end

local function drawSpark(eye: Vector3)
	local tip = tips[math.random(#tips)]
	if (tip.at - eye).Magnitude > SPARK_RANGE then
		return
	end
	local angle = math.random() * math.pi * 2
	local out = Vector3.new(math.cos(angle), 0, math.sin(angle)) * tip.radius * 1.6
	Bolt.draw(tip.at, tip.at + out - Vector3.new(0, math.random(3, 20), 0), {
		width = 0.45,
		color = if math.random() < 0.3 then VIOLET else ARC,
		seconds = 0.3,
		branches = 1,
		jitter = 0.6,
	})
end

function LobbyFx.start()
	for _, coil in LobbyMap.COILS do
		local at = LobbyMap.footOf(coil) + Vector3.new(0, coil.height, 0)
		table.insert(tips, { at = at, radius = coil.radius })
	end
	local holder = Instance.new("Part")
	holder.Name = "TowerLightning"
	holder.Anchored = true
	holder.CanCollide = false
	holder.CanTouch = false
	holder.CanQuery = false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.CFrame = CFrame.identity
	buildRing(holder)

	local nextSpark = 0
	RunService.PreRender:Connect(function()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local eye, look = camera.CFrame.Position, camera.CFrame.LookVector
		local visible = eye.Magnitude < VISIBLE
		local parent = if visible then Workspace else nil
		if holder.Parent ~= parent then
			holder.Parent = parent
		end
		if not visible then
			return
		end
		local time = os.clock()
		for _, arc in arcs do
			-- Bolts behind the camera rest.
			local ahead = (arc.from - eye):Dot(look) > 0 or (arc.to - eye):Dot(look) > 0
			if ahead and time >= arc.nextStrike then
				arc.nextStrike = time + STRIKE * (0.6 + math.random() * 0.8)
				strike(arc)
			end
		end
		if time >= nextSpark then
			nextSpark = time + SPARK_PAUSE * (0.5 + math.random())
			drawSpark(eye)
		end
	end)
end

return LobbyFx
