--!strict
-- Everything about one rocket launch that is not part of the rocket itself: sparks, the flash of
-- the ignition, the jets, shock waves and smoke rings that roll over the pad, flying debris and
-- the column of smoke. Colours and debris follow the look of the rocket, see RocketFire.

local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Bolt)
local RocketFire = require(ReplicatedStorage:WaitForChild("Shared").RocketFire)
local RocketJet = require(script.Parent.RocketJet)

local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"

local SPARKS_UNTIL = 0.3 -- share of the ignition in which only sparks fly
local CLOUD_DIRECTIONS = 8
local CLOUD_LIFT = 70 -- the pad stops smoking once the rocket is this high
local ARC_LIFT = 90 -- no lightning above this height
local COLUMN_LIFT = 700
local LEFTOVER_SECONDS = 5
local WAVE_PIECES = 20
local LUMPS = 14
local LUMP_SECONDS = 2.2
local GRAVITY = 62
local FLASH_SECONDS = 0.32
local LANDING_BLAST = 0.45

type Wave = {
	parts: { Part },
	at: Vector3,
	born: number,
	seconds: number,
	reach: number,
}
type Lump = {
	part: Part,
	from: Vector3,
	velocity: Vector3,
	spin: Vector3,
	size: Vector3,
	born: number,
}
type Flash = { part: Part, born: number, size: number }

export type LaunchFx = {
	folder: Folder,
	pad: Vector3,
	fire: RocketFire.Fire,
	start: CFrame, -- pivot of the rocket on the pad
	jet: RocketJet.Jet,
	anchor: Part, -- follows the engines
	sparks: ParticleEmitter,
	column: ParticleEmitter,
	trail: Trail,
	cloud: { ParticleEmitter },
	rings: { ParticleEmitter }, -- only for bursts
	waves: { Wave },
	lumps: { Lump },
	flashes: { Flash },
	lit: boolean,
	lifted: boolean,
	boosted: boolean,
	boostedAt: number, -- os.clock of the last pulse
	lastLift: number,
	lastTime: number,
	nextArc: number,
}

local LaunchFx = {}

local function emitter(parent: Instance, props: { [string]: any }): ParticleEmitter
	local created = Instance.new("ParticleEmitter")
	created.Enabled = false
	created.Rotation = NumberRange.new(0, 360)
	for key, value in props do
		(created :: any)[key] = value
	end
	created.Parent = parent
	return created
end

local function hump(first: number, middle: number): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, first),
		NumberSequenceKeypoint.new(0.25, middle),
		NumberSequenceKeypoint.new(1, 1),
	})
end

-- Emitters around the pad blow outwards along the ground.
local function buildCloud(
	ground: Part,
	fire: RocketFire.Fire
): ({ ParticleEmitter }, { ParticleEmitter })
	local cloud: { ParticleEmitter } = {}
	local rings: { ParticleEmitter } = {}
	local grey = ColorSequence.new(fire.smoke[1], fire.smoke[2])
	for index = 1, CLOUD_DIRECTIONS do
		local attachment = Instance.new("Attachment")
		-- Particles leave along the attachment's Y axis: tilted to 10 degrees above the ground.
		attachment.CFrame = CFrame.Angles(0, index / CLOUD_DIRECTIONS * math.pi * 2, 0)
			* CFrame.new(0, 0, -3)
			* CFrame.Angles(math.rad(-80), 0, 0)
		attachment.Parent = ground
		table.insert(
			cloud,
			emitter(attachment, {
				Texture = SMOKE,
				Rate = 11,
				Lifetime = NumberRange.new(1.6, 2.8),
				Speed = NumberRange.new(20, 36),
				Drag = 1.6,
				SpreadAngle = Vector2.new(20, 10),
				RotSpeed = NumberRange.new(-35, 35),
				LightInfluence = 0.4,
				Size = NumberSequence.new(4, 17),
				Transparency = hump(0.85, 0.42),
				Color = grey,
			})
		)
		table.insert(
			cloud,
			emitter(attachment, {
				Texture = FIRE,
				Rate = 15,
				Lifetime = NumberRange.new(0.35, 0.7),
				Speed = NumberRange.new(22, 42),
				Drag = 2,
				SpreadAngle = Vector2.new(18, 8),
				LightEmission = 0.85,
				LightInfluence = 0,
				ZOffset = 3, -- in front of the smoke
				Size = NumberSequence.new(8, 2.5),
				Transparency = NumberSequence.new(0.15, 1),
				Color = ColorSequence.new(fire.middle, fire.outer),
			})
		)
		-- All of them together make a ring that rolls away and stops.
		table.insert(
			rings,
			emitter(attachment, {
				Texture = SMOKE,
				Lifetime = NumberRange.new(1.5, 2.2),
				Speed = NumberRange.new(62, 70),
				Drag = 2.4,
				SpreadAngle = Vector2.new(22, 3),
				RotSpeed = NumberRange.new(-90, 90),
				LightInfluence = 0.3,
				Size = NumberSequence.new(4, 13),
				Transparency = hump(0.5, 0.45),
				Color = ColorSequence.new(fire.middle:Lerp(fire.smoke[1], 0.55), fire.smoke[2]),
			})
		)
	end
	return cloud, rings
end

-- `pad` is the centre of the launch pad on the ground, below the middle of the rocket.
function LaunchFx.create(rocket: Model, pad: Vector3): LaunchFx
	local fire = RocketFire.of(rocket:GetAttribute("Look"))
	local folder = Instance.new("Folder")
	folder.Name = "LaunchFx"

	local ground = RocketJet.newPart(folder, Vector3.one, fire.middle)
	ground.Transparency = 1
	ground.CFrame = CFrame.new(pad + Vector3.new(0, 1, 0))
	local cloud, rings = buildCloud(ground, fire)

	local anchor = RocketJet.newPart(folder, Vector3.one, fire.middle)
	anchor.Transparency = 1
	anchor.CFrame = CFrame.new(pad + Vector3.new(0, 1.5, 0))
	local sparks = emitter(anchor, {
		Texture = SPARKLE,
		Rate = 110,
		Lifetime = NumberRange.new(0.3, 0.8),
		Speed = NumberRange.new(14, 44),
		Acceleration = Vector3.new(0, -70, 0),
		SpreadAngle = Vector2.new(80, 80),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(0.9, 0),
		Color = ColorSequence.new(fire.flecks[1], fire.flecks[2]),
	})
	local column = emitter(anchor, {
		Texture = SMOKE,
		Rate = 10,
		Lifetime = NumberRange.new(2.6, 4),
		Speed = NumberRange.new(1, 6),
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(50, 50),
		Acceleration = Vector3.new(1.5, 2.5, 0),
		RotSpeed = NumberRange.new(-25, 25),
		LightInfluence = 0.4,
		ZOffset = -3,
		Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 5),
			NumberSequenceKeypoint.new(0.3, 11),
			NumberSequenceKeypoint.new(1, 19),
		}),
		Transparency = hump(0.75, 0.5),
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, fire.middle),
			ColorSequenceKeypoint.new(0.12, fire.smoke[1]),
			ColorSequenceKeypoint.new(1, fire.smoke[2]),
		}),
	})
	local left, right = Instance.new("Attachment"), Instance.new("Attachment")
	left.Position, right.Position = Vector3.new(-2.6, 0, 0), Vector3.new(2.6, 0, 0)
	left.Parent, right.Parent = anchor, anchor
	local trail = Instance.new("Trail")
	trail.Attachment0, trail.Attachment1 = left, right
	trail.Lifetime = 0.9
	trail.FaceCamera = true
	trail.LightEmission = 1
	trail.LightInfluence = 0
	trail.Color = ColorSequence.new(fire.middle, fire.outer)
	trail.Transparency = NumberSequence.new(0.35, 1)
	trail.WidthScale = NumberSequence.new(1, 0.2)
	trail.Enabled = false
	trail.Parent = anchor

	local jet = RocketJet.create(rocket, folder)
	folder.Parent = Workspace
	return {
		folder = folder,
		pad = pad,
		fire = fire,
		start = rocket:GetPivot(),
		jet = jet,
		anchor = anchor,
		sparks = sparks,
		column = column,
		trail = trail,
		cloud = cloud,
		rings = rings,
		waves = {},
		lumps = {},
		flashes = {},
		lit = false,
		lifted = false,
		boosted = false,
		boostedAt = -math.huge,
		lastLift = 0,
		lastTime = os.clock(),
		nextArc = 0,
	}
end

-- Ring of light that runs outwards from `at`.
local function wave(fx: LaunchFx, at: Vector3, reach: number, seconds: number)
	local parts: { Part } = {}
	local color = RocketFire.deep(fx.fire.middle:Lerp(fx.fire.core, 0.35))
	for _ = 1, WAVE_PIECES do
		local part = RocketJet.newPart(fx.folder, Vector3.one, color)
		part.Transparency = 1
		table.insert(parts, part)
	end
	table.insert(fx.waves, {
		parts = parts,
		at = at,
		born = os.clock(),
		seconds = seconds,
		reach = reach,
	})
end

local function flash(fx: LaunchFx, at: Vector3, size: number)
	local part = RocketJet.newPart(fx.folder, Vector3.one, fx.fire.core)
	part.Shape = Enum.PartType.Ball
	part.Position = at
	table.insert(fx.flashes, { part = part, born = os.clock(), size = size })
end

local function throwLumps(fx: LaunchFx, count: number, force: number)
	for i = 1, count do
		local look = fx.fire.lumps[(i - 1) % #fx.fire.lumps + 1]
		local size = look.size * (0.6 + math.random() * 0.7)
		local neon = look.stuff == Enum.Material.Neon
		local part = RocketJet.newPart(fx.folder, size, look.color)
		part.Material = look.stuff
		if not neon then
			part.Color = look.color:Lerp(Color3.new(), math.random() * 0.2)
		end
		local angle = (i + math.random()) / count * math.pi * 2
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local from = fx.pad + out * (4 + math.random() * 3) + Vector3.new(0, 1, 0)
		part.Position = from
		table.insert(fx.lumps, {
			part = part,
			from = from,
			velocity = (
				out * (16 + math.random() * 20) + Vector3.new(0, 16 + math.random() * 20, 0)
			) * force,
			spin = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 16,
			size = size,
			born = os.clock(),
		})
	end
end

local function burst(emitters: { ParticleEmitter }, count: number)
	for _, each in emitters do
		each:Emit(count)
	end
end

-- Moves waves, debris and flashes and removes the ones that are over.
local function animate(fx: LaunchFx, now: number)
	for index = #fx.waves, 1, -1 do
		local ring = fx.waves[index]
		local share = (now - ring.born) / ring.seconds
		if share >= 1 then
			for _, part in ring.parts do
				part:Destroy()
			end
			table.remove(fx.waves, index)
			continue
		end
		local eased = 1 - (1 - share) ^ 2.4
		local radius = 4 + (ring.reach - 4) * eased
		local length = 2 * math.pi * radius / WAVE_PIECES + 0.2
		local size = Vector3.new(length, 0.3 + (1 - share) * 1.1, 0.5 + (1 - share) * 1.6)
		for i, part in ring.parts do
			part.Size = size
			part.Transparency = 0.15 + share * 0.85
			part.CFrame = CFrame.new(ring.at)
				* CFrame.Angles(0, i / WAVE_PIECES * math.pi * 2, 0)
				* CFrame.new(0, 0, -radius)
		end
	end
	for index = #fx.lumps, 1, -1 do
		local lump = fx.lumps[index]
		local age = now - lump.born
		if age >= LUMP_SECONDS then
			lump.part:Destroy()
			table.remove(fx.lumps, index)
			continue
		end
		-- It stays where it hits the ground.
		local fall = (lump.velocity.Y + math.sqrt(lump.velocity.Y ^ 2 + 2 * GRAVITY)) / GRAVITY
		local flown = math.min(age, fall)
		local place = lump.from
			+ lump.velocity * flown
			- Vector3.new(0, GRAVITY / 2 * flown * flown, 0)
		local spin = lump.spin * flown
		lump.part.CFrame = CFrame.new(place) * CFrame.Angles(spin.X, spin.Y, spin.Z)
		local rest = math.clamp((LUMP_SECONDS - age) / 0.4, 0.05, 1)
		if rest < 1 then
			lump.part.Size = lump.size * rest
		end
	end
	for index = #fx.flashes, 1, -1 do
		local ball = fx.flashes[index]
		local share = (now - ball.born) / FLASH_SECONDS
		if share >= 1 then
			ball.part:Destroy()
			table.remove(fx.flashes, index)
			continue
		end
		ball.part.Size = Vector3.one * ball.size * (0.25 + 0.75 * math.sqrt(share))
		ball.part.Transparency = 0.25 + share * 0.75
	end
end

-- Thrust of the engines: they cough, catch fire at once and rise to full power at lift-off.
function LaunchFx.thrust(elapsed: number, ignition: number): number
	local share = elapsed / ignition
	if share < SPARKS_UNTIL then
		return math.max(0, math.noise(elapsed * 17, 9)) * 0.5
	end
	return math.min(1, 0.45 + 0.55 * (share - SPARKS_UNTIL) / (1 - SPARKS_UNTIL))
end

-- Strength of the last pulse, 1 at its beginning. The camera uses it, too.
function LaunchFx.pulse(fx: LaunchFx): number
	return math.exp(-(os.clock() - fx.boostedAt) * 3.2)
end

-- `offset` is how far the rocket has moved from the pad, `power` runs from 0 to 1. `boost` is true
-- from the moment on in which the second stage fires.
function LaunchFx.update(fx: LaunchFx, offset: Vector3, power: number, boost: boolean)
	local now = os.clock()
	local lift = offset.Y
	local nozzle = fx.pad + offset + Vector3.new(0, 1.5, 0)
	fx.anchor.CFrame = CFrame.new(nozzle)
	fx.sparks.Enabled = not fx.lifted and power < 0.6

	if not fx.lit and power >= 0.45 then
		fx.lit = true
		fx.boostedAt = now
		flash(fx, nozzle, 20)
		wave(fx, fx.pad + Vector3.new(0, 0.8, 0), 30, 0.55)
		throwLumps(fx, LUMPS // 2, 0.8)
		burst(fx.rings, 2)
		for _, each in fx.cloud do
			each.Enabled = true
		end
	end
	if fx.lit and not fx.lifted and lift > 0.3 then
		fx.lifted = true
		fx.boostedAt = now
		fx.column.Enabled = true
		fx.trail.Enabled = true
		if lift < CLOUD_LIFT then
			flash(fx, nozzle, 26)
			wave(fx, fx.pad + Vector3.new(0, 0.8, 0), 52, 0.9)
			throwLumps(fx, LUMPS, 1.15)
			burst(fx.rings, 4)
		end
	end
	if boost and not fx.boosted then
		fx.boosted = true
		if lift < COLUMN_LIFT then
			fx.boostedAt = now
			flash(fx, nozzle, 22)
			wave(fx, nozzle, 34, 0.7)
			fx.sparks:Emit(40)
		end
	end

	if lift > CLOUD_LIFT then
		for _, each in fx.cloud do
			each.Enabled = false
		end
	end
	-- The faster it climbs, the more smoke it takes to leave no gaps.
	local dt = now - fx.lastTime
	if dt > 0 then
		local speed = math.max(0, (lift - fx.lastLift) / dt)
		fx.column.Rate = math.clamp(speed / 4, 10, 34)
	end
	fx.lastLift, fx.lastTime = lift, now
	if lift > COLUMN_LIFT then
		fx.column.Enabled = false
		fx.trail.Enabled = false
	end

	local arcs = fx.fire.arcs
	if arcs and fx.lit and lift < ARC_LIFT and now >= fx.nextArc then
		fx.nextArc = now + 0.09 + math.random() * 0.13
		local angle = math.random() * math.pi * 2
		local out = Vector3.new(math.cos(angle), 0, math.sin(angle))
		local ground = fx.pad + out * (9 + math.random() * 10) + Vector3.new(0, 0.6, 0)
		local to = if lift < 25 then ground else nozzle + out * 6 - Vector3.new(0, 14, 0)
		Bolt.draw(nozzle + out * 2, to, {
			width = 0.3,
			color = RocketFire.deep(arcs),
			seconds = 0.22,
			halo = true,
			branches = 1,
		})
	end

	RocketJet.update(fx.jet, fx.start + offset, power, LaunchFx.pulse(fx))
	animate(fx, now)
end

-- The last burn just before a rocket stands on its pad. It fades with `share` from 0 to 1.
function LaunchFx.land(fx: LaunchFx, share: number)
	local now = os.clock()
	if not fx.lit then
		fx.lit = true
		wave(fx, fx.pad + Vector3.new(0, 0.8, 0), 32, 0.7)
		throwLumps(fx, LUMPS // 2, LANDING_BLAST)
		burst(fx.rings, 1)
		fx.sparks:Emit(30)
	end
	RocketJet.update(fx.jet, fx.start, (1 - share) ^ 1.5 * 0.7, 0)
	animate(fx, now)
end

-- The smoke may drift away on its own.
function LaunchFx.stop(fx: LaunchFx)
	for _, each in fx.cloud do
		each.Enabled = false
	end
	fx.sparks.Enabled = false
	fx.column.Enabled = false
	fx.trail.Enabled = false
	RocketJet.destroy(fx.jet)
	for _, ring in fx.waves do
		for _, part in ring.parts do
			part:Destroy()
		end
	end
	for _, lump in fx.lumps do
		lump.part:Destroy()
	end
	for _, ball in fx.flashes do
		ball.part:Destroy()
	end
	table.clear(fx.waves)
	table.clear(fx.lumps)
	table.clear(fx.flashes)
	Debris:AddItem(fx.folder, LEFTOVER_SECONDS)
end

return LaunchFx
