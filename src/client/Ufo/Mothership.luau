--!strict
-- The giant UFO: stacked discs with panels, spikes, windows, a turning ring of lamps, engines and a
-- hatch of six plates below. Its size changes while it comes and goes, so every part is placed from
-- its rest position. `show` draws one pose of Timeline.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Pieces = require(script.Parent.Pieces)
local Timeline = require(script.Parent.Timeline)

local GREEN = Config.UFO_COLOR
local WHITE = Color3.new(1, 1, 1)
local PALE = GREEN:Lerp(WHITE, 0.6)
local STEEL = Color3.fromRGB(150, 158, 190)
local LIGHT = Color3.fromRGB(196, 204, 226)
local DARK = Color3.fromRGB(56, 60, 92)
local BLACK = Color3.fromRGB(22, 24, 38)
local VIOLET = Color3.fromRGB(170, 90, 255)
local WINDOW = Color3.fromRGB(255, 226, 130)
local METAL = Enum.Material.Metal
local PLATE = Enum.Material.DiamondPlate

local RING_SPEED = 0.7 -- radians per second
local DOOR_WAY = 15
local STRETCH = 0.5 -- how much longer it gets while it accelerates
local BEAM_LENGTH = 92
local FLARE_SIZE = 105
local WAVE_RADIUS = 280

type Kind = "Hull" | "Ring" | "Door"
type Piece = { part: Part, kind: Kind, rest: CFrame, size: Vector3, out: Vector3 }

export type Mothership = {
	folder: Folder,
	model: Model,
	pieces: { Piece },
	parts: { BasePart },
	frames: { CFrame },
	scale: number, -- of the current part sizes
	lamp: PointLight,
	-- Light below the hatch and behind the engines
	beamTop: Attachment,
	beamEnd: Attachment,
	beams: { Beam },
	beamShown: number,
	tailFront: Attachment,
	tailBack: Attachment,
	tails: { Beam },
	shell: Part,
	-- Flash
	flare: Folder,
	core: Part,
	halo: Part,
	rays: { Part },
	wave: Part,
}

local Mothership = {}

local function buildHull(model: Model): { Piece }
	local pieces: { Piece } = {}
	local kind: Kind = "Hull"
	local function keep(part: Part): Part
		table.insert(pieces, {
			part = part,
			kind = kind,
			rest = part.CFrame,
			size = part.Size,
			out = part.CFrame.Position * Vector3.new(1, 0, 1),
		})
		return part
	end
	local function disc(r: number, h: number, y: number, tint: Color3, material: Enum.Material?)
		return keep(Pieces.disc(model, r, h, y, tint, material))
	end
	-- The same block several times around the middle; its -Z side looks outwards.
	local function around(
		count: number,
		radius: number,
		y: number,
		size: Vector3,
		tints: { Color3 },
		material: Enum.Material?,
		tilt: number?,
		shift: number?
	)
		for i = 1, count do
			local at = CFrame.Angles(0, (i + (shift or 0)) / count * math.pi * 2, 0)
				* CFrame.new(0, y, -radius)
				* CFrame.Angles(tilt or 0, 0, 0)
			keep(Pieces.part(model, size, at, tints[i % #tints + 1], material))
		end
	end

	-- Upper side: terraces that get narrower, each with a glowing edge.
	disc(84, 7, 0, STEEL, METAL)
	disc(85, 1.4, 0, GREEN)
	disc(69, 6, 6, DARK, METAL)
	disc(69.6, 0.8, 8.4, VIOLET)
	disc(54, 8, 12, LIGHT, METAL)
	disc(38, 7, 19, DARK, METAL)
	disc(38.6, 0.8, 21.6, GREEN)
	disc(27, 5, 24.5, STEEL, METAL)
	local dome =
		keep(Pieces.part(model, Vector3.one * 42, CFrame.new(0, 27, 0), GREEN, Enum.Material.Glass))
	dome.Shape = Enum.PartType.Ball
	dome.Transparency = 0.4
	local heart = keep(Pieces.part(model, Vector3.one * 19, CFrame.new(0, 34, 0), PALE))
	heart.Shape = Enum.PartType.Ball

	-- Panels, windows and angular spikes.
	around(24, 76.5, 3.9, Vector3.new(15, 1.6, 11), { LIGHT, DARK, STEEL }, PLATE)
	around(16, 61.5, 9.4, Vector3.new(15, 1.4, 11), { STEEL, LIGHT }, PLATE)
	around(28, 53.8, 12.4, Vector3.new(6, 3, 1.4), { WINDOW, WINDOW, PALE })
	around(14, 37.8, 18.8, Vector3.new(7, 2.4, 1.4), { WINDOW, PALE })
	around(8, 88, 0, Vector3.new(11, 4.4, 17), { DARK }, METAL)
	around(8, 98, 0, Vector3.new(5, 2.4, 6), { GREEN })
	around(4, 46, 21, Vector3.new(3, 17, 5), { STEEL }, METAL, math.rad(-24), 0.5)
	around(4, 49.5, 30, Vector3.new(3.6, 3.6, 5.6), { VIOLET }, nil, math.rad(-24), 0.5)

	-- Underside with ribs and engines.
	disc(73, 5, -5.5, DARK, METAL)
	disc(57, 5, -9.5, STEEL, METAL)
	disc(57.6, 0.8, -11.4, VIOLET)
	disc(37, 5, -13.5, DARK, METAL)
	disc(24, 1.6, -16.4, GREEN)
	disc(20, 1.8, -16.6, BLACK, METAL)
	around(12, 47, -12.6, Vector3.new(4, 2.4, 19), { LIGHT }, METAL)
	around(12, 65, -8.6, Vector3.new(6, 1.6, 6), { GREEN, WINDOW }, nil, nil, 0.5)
	for i = 1, 4 do
		local at = CFrame.Angles(0, (i + 0.5) * math.pi / 2, 0) * CFrame.new(0, 0, -64)
		for layer, tint in { STEEL, PALE } do
			local radius = if layer == 1 then 10 else 7.5
			local size = Vector3.new(4, radius * 2, radius * 2)
			local place = at * CFrame.new(0, -8.6 - layer * 0.8, 0) * Pieces.UP
			local pod = Pieces.part(model, size, place, tint, if layer == 1 then METAL else nil)
			pod.Shape = Enum.PartType.Cylinder
			keep(pod)
		end
	end

	kind = "Ring"
	around(28, 84.6, -3.2, Vector3.new(7, 2.6, 3), { PALE, GREEN, VIOLET, GREEN })
	kind = "Door"
	around(6, 9.5, -18, Vector3.new(18, 1.2, 18), { LIGHT, STEEL }, PLATE)
	return pieces
end

local function hidden(): NumberSequence
	return NumberSequence.new(1)
end

function Mothership.create(): Mothership
	local folder = Instance.new("Folder")
	folder.Name = "Mothership"
	local model = Instance.new("Model")
	model.Name = "Hull"
	local pieces = buildHull(model)
	local parts: { BasePart } = {}
	for index, piece in pieces do
		parts[index] = piece.part
	end
	local holder = Pieces.holder(folder)
	holder.Name = "Lights"
	local beamTop, beamEnd = Pieces.point(holder), Pieces.point(holder)
	local tailFront, tailBack = Pieces.point(holder), Pieces.point(holder)
	local beams = {
		Pieces.light(holder, beamTop, beamEnd, GREEN, 0),
		Pieces.light(holder, beamTop, beamEnd, PALE, 0.5),
	}
	local tails = {
		Pieces.light(holder, tailFront, tailBack, GREEN, 0),
		Pieces.light(holder, tailFront, tailBack, PALE, 0.5),
	}
	for _, beam in { beams[1], beams[2], tails[1], tails[2] } do
		beam.Transparency = hidden()
	end
	for index, tail in tails do
		tail.Enabled = false
		tail.Transparency = NumberSequence.new(if index == 1 then 0.45 else 0.15, 1)
	end
	local shell = Pieces.part(holder, Vector3.one, CFrame.identity, PALE)
	local round = Instance.new("SpecialMesh")
	round.MeshType = Enum.MeshType.Sphere
	round.Parent = shell
	shell.Transparency = 1

	local lamp = Instance.new("PointLight")
	lamp.Color = GREEN
	lamp.Range = 60
	lamp.Brightness = 3
	lamp.Parent = beamTop

	local flare = Instance.new("Folder")
	flare.Name = "Flare"
	local core = Pieces.part(flare, Vector3.one, CFrame.identity, PALE)
	core.Shape = Enum.PartType.Ball
	local halo = Pieces.part(flare, Vector3.one, CFrame.identity, GREEN)
	halo.Shape = Enum.PartType.Ball
	halo.Transparency = 0.7
	local rays = {
		Pieces.part(flare, Vector3.one, CFrame.identity, PALE),
		Pieces.part(flare, Vector3.one, CFrame.identity, PALE),
	}
	local wave = Pieces.disc(flare, 1, 1, 0, GREEN)

	folder.Parent = Workspace
	return {
		folder = folder,
		model = model,
		pieces = pieces,
		parts = parts,
		frames = table.create(#parts, CFrame.identity),
		scale = 1,
		lamp = lamp,
		beamTop = beamTop,
		beamEnd = beamEnd,
		beams = beams,
		beamShown = 0,
		tailFront = tailFront,
		tailBack = tailBack,
		tails = tails,
		shell = shell,
		flare = flare,
		core = core,
		halo = halo,
		rays = rays,
		wave = wave,
	}
end

local function showHull(ship: Mothership, pose: Timeline.Pose, seconds: number)
	local parent = if pose.visible then ship.folder else nil
	if ship.model.Parent ~= parent then
		ship.model.Parent = parent
	end
	if not pose.visible then
		return
	end
	local scale = math.max(pose.scale, 0.02)
	if math.abs(scale - ship.scale) > 0.001 then
		ship.scale = scale
		for _, piece in ship.pieces do
			piece.part.Size = piece.size * scale
		end
	end
	local ring = CFrame.Angles(0, seconds * RING_SPEED, 0)
	local away = pose.frame:VectorToObjectSpace(Timeline.AWAY)
	local stretch = STRETCH * pose.rush
	for index, piece in ship.pieces do
		local rest = piece.rest
		if piece.kind == "Ring" then
			rest = ring * rest
		elseif piece.kind == "Door" then
			rest += piece.out.Unit * DOOR_WAY * pose.open
		end
		local at = rest.Position * scale
		at += away * at:Dot(away) * stretch
		ship.frames[index] = pose.frame * CFrame.new(at) * rest.Rotation
	end
	Workspace:BulkMoveTo(ship.parts, ship.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function showLights(ship: Mothership, pose: Timeline.Pose, seconds: number)
	local middle = pose.frame.Position
	ship.beamTop.Position = pose.frame * Vector3.new(0, -17 * pose.scale, 0)
	ship.lamp.Enabled = pose.visible
	local open = if pose.visible then math.round(pose.open * 40) / 40 else 0
	if open ~= ship.beamShown then
		ship.beamShown = open
		for index, beam in ship.beams do
			local alpha = 1 - open * (if index == 1 then 0.42 else 0.3)
			beam.Transparency = NumberSequence.new(alpha, 1)
		end
	end
	if open > 0 then
		ship.beamEnd.Position = ship.beamTop.Position - Vector3.new(0, BEAM_LENGTH * open, 0)
		local pulse = 1 + math.sin(seconds * 7) * 0.04
		for index, beam in ship.beams do
			local width = if index == 1 then 1 else 0.5
			beam.Width0, beam.Width1 = 38 * width * pulse, 74 * width * pulse
		end
	end

	local rushing = pose.visible and pose.rush > 0
	for index, tail in ship.tails do
		tail.Enabled = rushing
		local width = if index == 1 then 150 else 60
		tail.Width0, tail.Width1 = width * pose.scale, 6
	end
	ship.shell.Transparency = if rushing then 0.95 - 0.6 * pose.rush else 1
	if rushing then
		local length = 30 + 420 * pose.rush
		ship.tailFront.Position = middle
		ship.tailBack.Position = middle - Timeline.AWAY * length
		local thick = 190 * pose.scale
		ship.shell.Size = Vector3.new(thick, thick * 0.5, thick + length * 0.5)
		ship.shell.CFrame = CFrame.lookAlong(middle - Timeline.AWAY * length * 0.2, Timeline.AWAY)
	end
end

local function showFlare(ship: Mothership, flare: Timeline.Flare?, eye: Vector3)
	local parent = if flare and (flare.size > 0.001 or flare.wave > 0) then ship.folder else nil
	if ship.flare.Parent ~= parent then
		ship.flare.Parent = parent
	end
	if not flare or not parent then
		return
	end
	local size = math.max(flare.size, 0.001)
	local at = CFrame.lookAt(flare.at, eye)
	ship.core.Size = Vector3.one * FLARE_SIZE * size
	ship.halo.Size = Vector3.one * FLARE_SIZE * 1.7 * size
	ship.core.CFrame, ship.halo.CFrame = at, at
	local long, thin = 520 * size, 5 * size
	ship.rays[1].Size = Vector3.new(long, thin, thin)
	ship.rays[2].Size = Vector3.new(thin, long * 0.6, thin)
	ship.rays[1].CFrame, ship.rays[2].CFrame = at, at
	-- A flat ring of light runs outwards.
	local radius = 20 + WAVE_RADIUS * (1 - (1 - flare.wave) ^ 2)
	ship.wave.Size = Vector3.new(1.2, radius * 2, radius * 2)
	ship.wave.CFrame = CFrame.new(flare.at) * Pieces.UP
	ship.wave.Transparency = if flare.wave > 0 then 0.6 + 0.4 * flare.wave else 1
end

function Mothership.show(ship: Mothership, seconds: number, eye: Vector3)
	local pose = Timeline.pose(seconds)
	showHull(ship, pose, seconds)
	showLights(ship, pose, seconds)
	showFlare(ship, pose.flare, eye)
end

function Mothership.destroy(ship: Mothership)
	-- Both may be without a parent at the moment.
	ship.model:Destroy()
	ship.flare:Destroy()
	ship.folder:Destroy()
end

return Mothership
