--!strict
-- The small UFOs: they come out of the hatch one after the other, drift slowly over the lobby on
-- loops of their own, stop now and then for a suction beam, and fly back in the same order.
-- Where they are is a pure function of the time.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)
local Pieces = require(script.Parent.Pieces)
local Timeline = require(script.Parent.Timeline)

local COUNT = 26
local LOW_COUNT = 9 -- these stay above the avenue, the others fly higher than the labs
local FIRST_OUT, LAST_OUT = 3, 11 -- seconds after the start
local ROAM = 5.5 -- seconds from the hatch to the own loop
local FIRST_BACK, LAST_BACK = 15, 9 -- seconds before the end
local RETURN = 4.4
local HOLD = 6 -- stands still for the beam
local DIVE = 75 -- so far below the hatch the way bends

local BEAM_RADIUS = 5
local PARTICLE_SPEED = 13
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local GREEN = Config.UFO_COLOR
local PALE = GREEN:Lerp(Color3.new(1, 1, 1), 0.6)
local DARK = Color3.fromRGB(50, 54, 84)
local METAL = Enum.Material.Metal
local HULLS = {
	Color3.fromRGB(180, 188, 214),
	Color3.fromRGB(132, 104, 214),
	Color3.fromRGB(96, 148, 220),
	Color3.fromRGB(226, 172, 84),
}
local LAMPS = {
	Color3.fromRGB(255, 226, 130),
	Color3.fromRGB(255, 90, 170),
	Color3.fromRGB(90, 210, 255),
}

type Rig = {
	folder: Folder,
	column: Part,
	pool: Part,
	top: Attachment,
	foot: Attachment,
	beams: { Beam },
	sparks: ParticleEmitter,
	shown: number,
}
type Craft = {
	model: Model,
	root: BasePart,
	rig: Rig,
	radius: number,
	released: number, -- seconds after the start
	recalled: number, -- seconds before the end
	-- Loop
	centre: Vector3,
	reach: Vector3, -- X and Z; Y is how much the height changes
	pace: Vector3, -- radians per second
	phase: Vector3,
	period: number, -- seconds from one beam to the next
	offset: number,
	groundOf: number?, -- the round for which `ground` was measured
	ground: number,
}
-- A beam that is strong enough to pull somebody up.
export type Pull = { top: Vector3, ground: number, radius: number, strength: number }
export type Swarm = { folder: Folder, crafts: { Craft } }

local Swarm = {}

local function buildCraft(radius: number, hull: Color3): (Model, BasePart)
	local model = Instance.new("Model")
	model.Name = "SmallUfo"
	local r = radius
	local root = Pieces.disc(model, r, r * 0.2, 0, hull, METAL)
	Pieces.disc(model, r * 1.04, r * 0.07, 0, GREEN)
	Pieces.disc(model, r * 0.72, r * 0.2, r * 0.18, hull:Lerp(Color3.new(1, 1, 1), 0.3), METAL)
	Pieces.disc(model, r * 0.68, r * 0.2, -r * 0.18, DARK, METAL)
	local belly = Pieces.disc(model, r * 0.4, r * 0.1, -r * 0.31, PALE)
	local domeAt = CFrame.new(0, r * 0.28, 0)
	local dome = Pieces.part(model, Vector3.one * r, domeAt, GREEN, Enum.Material.Glass)
	dome.Shape = Enum.PartType.Ball
	dome.Transparency = 0.45
	-- Something green sits inside.
	local pilotSize = Vector3.new(0.34, 0.42, 0.34) * r
	Pieces.part(model, pilotSize, CFrame.new(0, r * 0.46, 0), GREEN)
	for i = 1, 6 do
		local at = CFrame.Angles(0, i / 6 * math.pi * 2, 0) * CFrame.new(0, r * 0.13, -r * 0.87)
		Pieces.part(model, Vector3.new(0.24, 0.14, 0.2) * r, at, LAMPS[i % #LAMPS + 1])
	end
	local lamp = Instance.new("PointLight")
	lamp.Color = GREEN
	lamp.Range = 20
	lamp.Brightness = 1.6
	lamp.Parent = belly
	for _, part in model:GetChildren() do
		if part:IsA("BasePart") and part ~= root then
			local weld = Instance.new("Weld")
			weld.C0 = root.CFrame:ToObjectSpace(part.CFrame)
			weld.Part0, weld.Part1 = root, part
			weld.Parent = part
			part.Anchored = false
		end
	end
	model.PrimaryPart = root
	return model, root
end

local function buildRig(): Rig
	local folder = Instance.new("Folder")
	folder.Name = "SuctionBeam"
	local column = Pieces.disc(folder, 1, 1, 0, GREEN)
	column.Transparency = 0.8
	local pool = Pieces.disc(folder, 1, 0.12, 0, GREEN)
	pool.Transparency = 0.6
	local lamp = Instance.new("PointLight")
	lamp.Color = GREEN
	lamp.Range = 16
	lamp.Brightness = 2
	lamp.Parent = pool
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = SPARKLE
	sparks.EmissionDirection = Enum.NormalId.Right -- the axis of the disc, which points up
	sparks.Rate = 26
	sparks.Speed = NumberRange.new(PARTICLE_SPEED)
	sparks.SpreadAngle = Vector2.zero
	sparks.Rotation = NumberRange.new(0, 360)
	sparks.LightEmission = 1
	sparks.LightInfluence = 0
	sparks.Size = NumberSequence.new(0.9, 0.3)
	sparks.Color = ColorSequence.new(PALE, GREEN)
	sparks.Enabled = false
	sparks.Parent = pool
	local holder = Pieces.holder(folder)
	local top, foot = Pieces.point(holder), Pieces.point(holder)
	local beams = {
		Pieces.light(holder, top, foot, GREEN, 0),
		Pieces.light(holder, top, foot, PALE, 0.3),
	}
	return {
		folder = folder,
		column = column,
		pool = pool,
		top = top,
		foot = foot,
		beams = beams,
		sparks = sparks,
		shown = 0,
	}
end

-- The high ones share the whole island evenly: their loops are arranged like the seeds of a sunflower.
local function spread(place: number, height: number): Vector3
	local angle = place * 2.39996
	local share = math.sqrt((place + 0.5) / (COUNT - LOW_COUNT))
	return Vector3.new(math.cos(angle) * share * 115, height, 20 + math.sin(angle) * share * 92)
end

function Swarm.create(): Swarm
	local folder = Instance.new("Folder")
	folder.Name = "SmallUfos"
	local random = Random.new(51)
	local crafts: { Craft } = {}
	for i = 1, COUNT do
		-- Low and high ones take turns at the hatch.
		local share = (i - 1) / (COUNT - 1)
		local low = i % 3 == 1 and i // 3 < LOW_COUNT
		local place = if low then i // 3 else i - 1 - (i + 1) // 3
		local radius = random:NextNumber(3.6, 5.9)
		local model, root = buildCraft(radius, HULLS[i % #HULLS + 1])
		local pace = random:NextNumber(0.07, 0.1) * (if i % 2 == 0 then 1 else -1)
		local period = random:NextNumber(13, 20)
		table.insert(crafts, {
			model = model,
			root = root,
			rig = buildRig(),
			radius = radius,
			released = FIRST_OUT + (LAST_OUT - FIRST_OUT) * share,
			recalled = FIRST_BACK + (LAST_BACK - FIRST_BACK) * share,
			centre = if low
				then Vector3.new(
					random:NextNumber(-7, 7),
					26 + place * 3,
					random:NextNumber(5, 105)
				)
				else spread(place, 46 + place * 2.4),
			reach = if low
				then Vector3.new(random:NextNumber(10, 20), 0.8, random:NextNumber(24, 40))
				else Vector3.new(random:NextNumber(28, 48), 2, random:NextNumber(24, 36)),
			pace = Vector3.new(pace, 0.5, pace * random:NextNumber(0.55, 1.3)),
			phase = Vector3.new(random:NextNumber(), random:NextNumber(), random:NextNumber())
				* math.pi
				* 2,
			period = period,
			offset = random:NextNumber(0, period),
			groundOf = nil,
			ground = 0,
		})
	end
	folder.Parent = Workspace
	return { folder = folder, crafts = crafts }
end

-- Time on the loop, which stands still during a beam; the number of the round; and the seconds since
-- it stopped, nil while it flies.
local function clock(craft: Craft, elapsed: number): (number, number, number?)
	local time = elapsed + craft.offset
	local round, seconds = time // craft.period, time % craft.period
	local moving = craft.period - HOLD
	if seconds >= moving then
		return (round + 1) * moving, round, seconds - moving
	end
	local share = seconds / moving
	-- Starts and stops softly.
	return (round + share - math.sin(share * math.pi * 2) / (math.pi * 2)) * moving, round, nil
end

local function onLoop(craft: Craft, elapsed: number): Vector3
	local time = clock(craft, elapsed)
	local pace, phase, reach = craft.pace, craft.phase, craft.reach
	return craft.centre
		+ Vector3.new(
			math.sin(time * pace.X + phase.X) * reach.X,
			math.sin(elapsed * pace.Y + phase.Y) * reach.Y,
			math.cos(time * pace.Z + phase.Z) * reach.Z
		)
end

-- Nil while it is inside the mothership.
local function positionOf(craft: Craft, elapsed: number, left: number): Vector3?
	local out = (elapsed - craft.released) / ROAM
	local back = (craft.recalled - left) / RETURN
	if out < 0 or back >= 1 then
		return nil
	end
	local loop = onLoop(craft, elapsed)
	local share = Timeline.smooth(out) * (1 - Timeline.smooth(back))
	if share >= 1 then
		return loop
	end
	-- Straight down out of the hatch, then in a curve to the loop.
	local hatch = Timeline.HATCH
	local bend = hatch - Vector3.new(0, DIVE, 0)
	return hatch:Lerp(bend, share):Lerp(bend:Lerp(loop, share), share)
end

-- 0 without a beam, 1 at full strength.
local function beamOf(craft: Craft, elapsed: number, left: number): (number, number)
	local _, round, held = clock(craft, elapsed)
	if not held then
		return 0, round
	end
	local free = math.min(elapsed - craft.released - ROAM, left - craft.recalled)
	local strength = Timeline.smooth((held - 0.4) / 0.8)
		* (1 - Timeline.smooth((held - HOLD + 1.2) / 0.8))
	return strength * math.clamp(free, 0, 1), round
end

local function groundBelow(at: Vector3): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { Workspace:FindFirstChild("GameWorld") or Workspace }
	local hit = Workspace:Raycast(at, Vector3.new(0, -200, 0), params)
	return if hit then hit.Position.Y else 0
end

local function showBeam(craft: Craft, folder: Folder, at: Vector3, strength: number, time: number)
	local rig = craft.rig
	local parent = if strength > 0 then folder else nil
	if rig.folder.Parent ~= parent then
		rig.folder.Parent = parent
	end
	if strength <= 0 then
		rig.sparks.Enabled = false
		return
	end
	-- Grows out of the belly down to the ground.
	local top = at - Vector3.new(0, craft.radius * 0.35, 0)
	local full = math.max(top.Y - craft.ground, 1)
	local length = full * strength
	local pulse = 1 + math.sin(time * 6 + craft.offset) * 0.05
	local narrow, wide = craft.radius * 0.7, BEAM_RADIUS * 2 * strength * pulse
	rig.top.Position = top
	rig.foot.Position = top - Vector3.new(0, length, 0)
	for index, beam in rig.beams do
		local part = if index == 1 then 1 else 0.45
		beam.Width0, beam.Width1 = narrow * part, wide * part
	end
	if math.abs(rig.shown - strength) > 0.03 or strength == 1 and rig.shown ~= 1 then
		rig.shown = strength
		rig.beams[1].Transparency = NumberSequence.new(1 - 0.5 * strength, 1 - 0.25 * strength)
		rig.beams[2].Transparency = NumberSequence.new(1 - 0.4 * strength, 1 - 0.12 * strength)
	end
	rig.column.Size = Vector3.new(length, narrow * 0.8, narrow * 0.8)
	rig.column.CFrame = CFrame.new(top - Vector3.new(0, length / 2, 0)) * Pieces.UP
	rig.pool.Size = Vector3.new(0.12, wide, wide)
	rig.pool.CFrame = CFrame.new(at.X, craft.ground + 0.1, at.Z) * Pieces.UP
	local sparking = strength >= 0.9
	if sparking and not rig.sparks.Enabled then
		local seconds = full / PARTICLE_SPEED
		rig.sparks.Lifetime = NumberRange.new(seconds * 0.6, seconds * 0.9)
	end
	rig.sparks.Enabled = sparking
end

-- Moves everything and returns the beams that can pull.
function Swarm.show(swarm: Swarm, elapsed: number, left: number): { Pull }
	local pulls: { Pull } = {}
	local roots: { BasePart }, frames: { CFrame } = {}, {}
	for _, craft in swarm.crafts do
		local at = positionOf(craft, elapsed, left)
		local parent = if at then swarm.folder else nil
		if craft.model.Parent ~= parent then
			craft.model.Parent = parent
		end
		if not at then
			showBeam(craft, swarm.folder, Vector3.zero, 0, elapsed)
			continue
		end
		local soon = positionOf(craft, elapsed + 0.3, left - 0.3) or at
		local way = (soon - at) * Vector3.new(1, 0, 1) / 0.3
		-- Leans into its way and rocks a little.
		local rock = elapsed * 1.3 + craft.offset
		local frame = CFrame.new(at)
			* CFrame.Angles(math.sin(rock) * 0.05, 0, math.cos(rock * 0.8) * 0.05)
		if way.Magnitude > 0.05 then
			local lean = math.min(way.Magnitude * 0.02, 0.4)
			frame *= CFrame.fromAxisAngle(way.Unit:Cross(-Vector3.yAxis), lean)
		end
		table.insert(roots, craft.root)
		-- The root is a lying cylinder.
		table.insert(frames, frame * CFrame.Angles(0, elapsed * 0.6 + craft.offset, 0) * Pieces.UP)

		local strength, round = beamOf(craft, elapsed, left)
		if strength > 0 and craft.groundOf ~= round then
			craft.groundOf = round
			craft.ground = groundBelow(at)
		end
		showBeam(craft, swarm.folder, at, strength, elapsed)
		if strength > 0.5 then
			table.insert(pulls, {
				top = at,
				ground = craft.ground,
				radius = BEAM_RADIUS,
				strength = strength,
			})
		end
	end
	Workspace:BulkMoveTo(roots, frames, Enum.BulkMoveMode.FireCFrameChanged)
	return pulls
end

function Swarm.destroy(swarm: Swarm)
	for _, craft in swarm.crafts do
		-- Both may be without a parent at the moment.
		craft.model:Destroy()
		craft.rig.folder:Destroy()
	end
	swarm.folder:Destroy()
end

return Swarm
