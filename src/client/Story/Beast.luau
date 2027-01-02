--!strict
-- The creature of the story. Its feet really stand on the floor while the heavy body dips, leans and
-- swings above them, and around it there is an aura: shadow, embers, dark red wisps, and eyes that
-- glow and leave trails. In the dark only its outline can be seen.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Types = require(Shared.Types)

local Client = script.Parent.Parent
local Curve = require(script.Parent.Curve)
local CreatureModel = require(Client.CreatureModel)
local Gait = require(Client.Gait)
local Kit = require(Client.Show.Kit)
local Look = require(Client.Show.Look)

-- What it does, set by whoever directs. Radians, studs and shares from 0 to 1.
export type Drive = {
	size: number, -- times its size in the fusion show
	place: Vector3, -- between its feet
	yaw: number,
	swims: boolean, -- hangs in the tank; `place` is its middle
	roar: number,
	crouch: number,
	thrust: number, -- throws the head forwards
	rear: number,
	turn: number, -- of the head, 1 is far to its left
	nod: number, -- 1 looks far up
	pitch: number, -- of the whole body, more than 0 is backwards
	sweep: number, -- of the tail
	shadow: number, -- 1: only an outline
	eyes: number, -- how strongly they glow
	aura: number,
}
export type Beast = {
	drive: Drive,
	head: Vector3, -- between its eyes, seen from Kit.BASE
	mouth: Vector3,
	breathe: (count: number) -> (), -- steam
	step: (time: number, dt: number) -> (),
}

local BASE, BLACK, WHITE = Kit.BASE, Kit.BLACK, Kit.WHITE
local Angles = CFrame.Angles
local rgb = Color3.fromRGB
local TAU = math.pi * 2
-- On the head of the volcano dragon, as shares of its size.
local EYE = Vector3.new(0.3, 0.33, -0.2)
local MOUTH = Vector3.new(0, -0.04, -0.5)
local BLOOD_RED = rgb(150, 8, 24) -- of the wisps
local EYE_RED = rgb(255, 36, 28)
local DUTY = 0.62 -- share of the time that a foot is on the ground
local WISPS = 3

local Beast = {}

local function trail(part: BasePart, width: number, color: Color3, seconds: number): Trail
	local top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
	top.Position = Vector3.new(0, width / 2, 0)
	bottom.Position = Vector3.new(0, -width / 2, 0)
	top.Parent, bottom.Parent = part, part
	local created = Instance.new("Trail")
	created.Attachment0, created.Attachment1 = top, bottom
	created.Color = ColorSequence.new(color)
	created.FaceCamera = true
	created.Lifetime = seconds
	created.LightEmission = 0.8
	created.Transparency = NumberSequence.new(0.35, 1)
	created.WidthScale = NumberSequence.new(1, 0)
	created.Enabled = false
	created.Parent = part
	return created
end

-- `onStep` is called whenever a foot comes down: where, and how large the creature is.
function Beast.new(
	home: Folder,
	def: Types.CreatureDef,
	onStep: (at: Vector3, size: number) -> ()
): Beast
	local creature = Look.creature(home, { def = def })
	local model, limbs = creature.model, creature.limbs

	local skull: CreatureModel.Limb? = nil
	local legs: { CreatureModel.Limb } = {}
	local longest = 0
	for _, limb in limbs do
		if limb.motion == "head" and not skull then
			skull = limb
		end
		local foot = limb.foot
		if foot then
			table.insert(legs, limb)
			longest = math.max(longest, -foot.Y)
		end
	end

	local veil = Instance.new("Highlight")
	veil.DepthMode = Enum.HighlightDepthMode.Occluded
	veil.FillColor, veil.OutlineColor = rgb(4, 2, 8), rgb(190, 16, 30)
	veil.FillTransparency, veil.OutlineTransparency = 1, 1
	veil.Parent = model

	local function hidden(size: Vector3): Part
		local part = Kit.part(home, size, BLACK)
		part.Transparency = 1
		return part
	end
	local eyes: { Part } = {}
	local glares: { ParticleEmitter } = {}
	local trails: { Trail } = {}
	for index = 1, 2 do
		local eye = Kit.part(home, Vector3.one, EYE_RED, true)
		eye.Color = EYE_RED
		eyes[index] = eye
		trails[index] = trail(eye, 0.7, EYE_RED, 0.45)
		glares[index] = Kit.emitter(eye, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(EYE_RED),
			Lifetime = NumberRange.new(0.25),
			LockedToPart = true,
			Rate = 10,
			Rotation = NumberRange.new(0, 90),
			Speed = NumberRange.new(0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(1, 1),
			}),
			ZOffset = 1,
		})
	end

	local cloud = hidden(Vector3.one)
	local shadow = Kit.emitter(cloud, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(rgb(38, 8, 26), rgb(8, 4, 14)),
		Enabled = false,
		Acceleration = Vector3.new(0, 3, 0),
		Lifetime = NumberRange.new(1, 1.9),
		LightEmission = 0,
		Rate = 22,
		RotSpeed = NumberRange.new(-50, 50),
		Rotation = NumberRange.new(0, 360),
		Speed = NumberRange.new(0.5, 3),
		SpreadAngle = Vector2.new(180, 180),
		ZOffset = -2,
	})
	local haze = Kit.emitter(cloud, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(rgb(170, 14, 26), rgb(50, 0, 24)),
		Enabled = false,
		Acceleration = Vector3.new(0, 6, 0),
		Lifetime = NumberRange.new(0.7, 1.3),
		LightEmission = 0.6,
		Rate = 11,
		RotSpeed = NumberRange.new(-90, 90),
		Rotation = NumberRange.new(0, 360),
		Speed = NumberRange.new(1, 4),
		SpreadAngle = Vector2.new(180, 180),
		ZOffset = -3,
	})
	local embers = Kit.emitter(cloud, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(rgb(255, 150, 50), rgb(220, 20, 20)),
		Enabled = false,
		Acceleration = Vector3.new(0, 9, 0),
		Drag = 1,
		Lifetime = NumberRange.new(0.9, 1.9),
		Rate = 20,
		Speed = NumberRange.new(2, 7),
		SpreadAngle = Vector2.new(180, 180),
	})
	local jaws = hidden(Vector3.one * 0.5)
	local steam = Kit.emitter(jaws, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(rgb(205, 190, 215), rgb(110, 80, 110)),
		Enabled = false,
		Drag = 2.4,
		EmissionDirection = Enum.NormalId.Front,
		Lifetime = NumberRange.new(0.7, 1.3),
		LightEmission = 0.15,
		RotSpeed = NumberRange.new(-60, 60),
		Rotation = NumberRange.new(0, 360),
		SpreadAngle = Vector2.new(16, 10),
		Transparency = NumberSequence.new(0.55, 1),
	})
	local wisps: { { part: Part, trail: Trail } } = {}
	for index = 1, WISPS do
		local part = Kit.part(home, Vector3.one, BLOOD_RED, true)
		wisps[index] = { part = part, trail = trail(part, 1.1, BLOOD_RED:Lerp(EYE_RED, 0.4), 0.6) }
	end
	local light = Kit.lamp(home, Vector3.zero, EYE_RED, 30, 0)

	local drive: Drive = {
		size = 0.5,
		place = Vector3.zero,
		yaw = 0,
		swims = true,
		roar = 0,
		crouch = 0,
		thrust = 0,
		rear = 0,
		turn = 0,
		nod = 0,
		pitch = 0,
		sweep = 0,
		shadow = 1,
		eyes = 0,
		aura = 0,
	}
	local phase, moving = 0, 0
	local landed = -1
	local lastPlace: Vector3? = nil
	local lastYaw, lastSpeed = 0, 0
	local lagYaw, lagPitch = Curve.spring(), Curve.spring()
	local lean, dip, surge = Curve.spring(), Curve.spring(), Curve.spring()
	local roar, turn, nod = Curve.spring(), Curve.spring(), Curve.spring()
	local crouch, thrust = Curve.spring(), Curve.spring()
	local sized = 0

	-- Particles do not grow with what they are on.
	local function resize(size: number)
		if math.abs(size - sized) < sized * 0.07 then
			return
		end
		sized = size
		shadow.Size = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 2.4 * size),
			NumberSequenceKeypoint.new(1, 7.5 * size),
		})
		shadow.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.25, 0.5),
			NumberSequenceKeypoint.new(1, 1),
		})
		haze.Size = NumberSequence.new(1.8 * size, 5 * size)
		haze.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		})
		embers.Size = NumberSequence.new(0.35 + 0.35 * size, 0)
		steam.Size = NumberSequence.new(0.9 * size, 3.6 * size)
		steam.Speed = NumberRange.new(7 * size, 13 * size)
		for _, glare in glares do
			glare.Size = NumberSequence.new(2.6 * size)
		end
		light.Range = math.min(24 + 18 * size, 60)
	end

	local self: Beast
	self = {
		drive = drive,
		head = Vector3.zero,
		mouth = Vector3.zero,
		breathe = function(count)
			steam:Emit(count)
		end,
		step = function(time, dt)
			dt = math.clamp(dt, 1e-4, 0.1)
			local scale = creature.full * drive.size
			if math.abs(model:GetScale() - scale) > 1e-3 then
				model:ScaleTo(scale)
			end
			resize(drive.size)
			Curve.follow(roar, drive.roar, 16, 0.6, dt)
			Curve.follow(turn, drive.turn, 8, 0.7, dt)
			Curve.follow(nod, drive.nod, 10, 0.6, dt)
			Curve.follow(crouch, drive.crouch, 12, 0.6, dt)
			Curve.follow(thrust, drive.thrust, 20, 0.5, dt)

			-- How fast it goes, and what that does to everything soft.
			local moved = drive.place - (lastPlace or drive.place)
			lastPlace = drive.place
			if moved.Magnitude > 12 then
				moved = Vector3.zero
			end
			local facing = Angles(0, drive.yaw, 0)
			local pace = moved:Dot(facing.LookVector) / dt
			local spin = (drive.yaw - lastYaw) / dt
			lastYaw = drive.yaw
			local push = math.clamp((pace - lastSpeed) / dt, -160, 160)
			lastSpeed = pace
			Curve.follow(lagYaw, math.clamp(-spin * 0.32, -1.3, 1.3), 7, 0.32, dt)
			Curve.follow(lagPitch, math.clamp(push * 0.004, -0.5, 0.5), 8, 0.35, dt)
			Curve.follow(surge, math.clamp(-push * 0.0012, -0.16, 0.16), 9, 0.5, dt)
			Curve.follow(lean, math.clamp(spin * 0.05, -0.22, 0.22), 8, 0.5, dt)

			if drive.swims then
				-- It hangs in the fluid, twitches and breathes.
				local float = math.sin(time * 1.7) * 0.35
				model:PivotTo(
					BASE
						* CFrame.new(
							drive.place + Vector3.new(0, float - creature.middle * drive.size, 0)
						)
						* Angles(0, drive.yaw + math.sin(time * 0.7) * 0.12, 0)
						* Angles(
							drive.pitch + math.sin(time * 1.1) * 0.05,
							0,
							math.sin(time * 0.9) * 0.05
						)
				)
				Gait.move(limbs, {
					phase = time * 1.6,
					time = time,
					moving = 0.25,
					awake = 1,
					roar = math.max(roar.at, 0),
					floats = false,
					turn = turn.at,
					nod = nod.at,
					act = { tuck = 0.35, sweep = math.sin(time * 1.3) * 0.5 },
				}, scale)
			else
				local leg = longest * scale
				-- Turning on the spot needs steps as well.
				local way = math.abs(pace) + math.abs(spin) * leg * 0.45
				local goes = math.clamp(way / math.max(leg * 0.4, 0.1), 0, 1)
				moving += (goes - moving) * (1 - math.exp(-9 * dt))
				local stride = leg * math.clamp(0.55 + way / leg * 0.12, 0.55, 1.15)
				phase += way * DUTY / stride * dt * TAU

				-- A foot comes down: the body dips, and everything shakes.
				local count = math.floor((phase - math.pi * (1 - DUTY)) / math.pi)
				if count ~= landed then
					landed = count
					if moving > 0.3 and #legs > 0 then
						dip.speed -= leg * 1.1 * moving
						local limb = legs[1]
						for _, other in legs do
							-- The legs of the second kind are half a step late.
							local late = other.motion == "strideB" or other.motion == "legB"
							if late == (count % 2 ~= 0) then
								limb = other
							end
						end
						local foot = limb.foot or Vector3.zero
						local at = CFrame.new(drive.place)
							* facing
							* Vector3.new((limb.pivot.X + foot.X) * scale, 0, -stride / 2)
						onStep(at, drive.size)
					end
				end
				Curve.follow(dip, 0, 13, 0.45, dt)

				local spread = math.min(stride * moving / 2 / math.max(leg, 0.1), 0.8)
				local drop = leg * (1 - math.sqrt(1 - spread * spread))
				local lift = -drop * (0.5 - 0.5 * math.cos(phase * 2)) - leg * 0.03 + dip.at
				local sway = math.cos(phase) * moving
				local ground = BASE
					* CFrame.new(drive.place - Vector3.new(0, creature.feet * drive.size, 0))
					* facing
				local body = ground
					* CFrame.new(-sway * leg * 0.07, lift + math.sin(time * 1.6) * leg * 0.008, 0)
					* Angles(
						drive.pitch + surge.at + math.cos(phase * 2) * 0.025 * moving,
						math.sin(phase) * 0.07 * moving,
						sway * 0.07 + lean.at
					)
				model:PivotTo(body)
				Gait.move(limbs, {
					phase = phase,
					time = time,
					moving = moving,
					awake = 1,
					roar = math.max(roar.at, 0),
					floats = false,
					rear = drive.rear,
					thrust = thrust.at,
					turn = turn.at,
					nod = nod.at,
					act = {
						crouch = crouch.at,
						sweep = drive.sweep,
						spread = math.max(roar.at, 0) * 0.8 + 0.2 * drive.aura,
						arch = crouch.at * 0.5,
					},
					floor = body:Inverse() * ground,
					stride = stride,
					duty = DUTY,
					along = if way > 0.01 then math.clamp(pace / way, -1, 1) else 1,
					twist = math.clamp(spin * DUTY / 6, -0.4, 0.4),
					lagYaw = lagYaw.at,
					lagPitch = lagPitch.at,
				}, scale)
			end
			creature.step(time)

			-- Where the eyes are now, after everything has bent.
			local pivot = model:GetPivot()
			local face = pivot
			local head = Vector3.new(0, 0, -5) * scale
			local wide = Vector3.one * scale * 5
			if skull then
				face = pivot * skull.weld.C0
				local chain = skull.chain
				if chain then
					local size = chain.size * scale
					local bones = chain.sculpt.bones
					local rest = CFrame.new(chain.place.Position * scale) * chain.place.Rotation
					wide = size
					head = Vector3.zero
					if bones and bones[1] then
						-- The bone under the eyes carries them along.
						local along = (EYE * Vector3.new(0, 1, 1)):Dot(chain.axis) + 0.5
						local index = math.clamp(math.round(along * #bones[1] + 0.5), 1, #bones[1])
						local spot = CreatureModel.boneSpot(chain.rig, chain.axis, index)
							* chain.size
						local joint = CFrame.new((chain.place * spot) * scale)
							* chain.place.Rotation
						face *= joint * bones[1][index].Transform * joint:Inverse()
					end
					face *= rest
				end
			end
			for index, side in { -1, 1 } do
				local eye = eyes[index]
				local shine = drive.eyes
				local open = math.clamp(shine, 0, 1)
				-- Slits while they open.
				eye.Size = Vector3.one * math.max(wide.Y * 0.1 * (0.3 + 0.7 * open), 0.05)
				eye.Transparency = 1 - open
				eye.CFrame = face * CFrame.new(head + wide * EYE * Vector3.new(side, 1, 1))
				glares[index].Enabled = shine > 0.5
				trails[index].Enabled = shine > 0.5 and not drive.swims
			end
			jaws.CFrame = face * CFrame.new(head + wide * MOUTH)
			self.head = BASE:PointToObjectSpace(face * (head + wide * EYE * Vector3.new(0, 1, 1)))
			self.mouth = BASE:PointToObjectSpace(jaws.Position)

			-- The aura
			local middle = pivot * CFrame.new(0, creature.middle * drive.size, 0)
			local size = drive.size
			cloud.Size = Vector3.new(6, 9, 11) * size
			cloud.CFrame = middle
			local on = drive.aura > 0.05
			shadow.Enabled, haze.Enabled, embers.Enabled = on, on, on
			shadow.Rate = 24 * drive.aura
			haze.Rate = 12 * drive.aura
			embers.Rate = 22 * drive.aura
			for index, wisp in wisps do
				local share = index / WISPS * TAU
				local round = time * (2.1 + index * 0.35) + share
				local far = (7 + math.sin(time * 1.3 + share) * 1.6) * size
				local high = math.sin(time * 1.7 + share * 2) * 5 * size
				wisp.part.Size = Vector3.one * 0.5 * size
				wisp.part.Transparency = if on then 0.1 else 1
				wisp.trail.Enabled = on
				wisp.part.CFrame = CFrame.new(
					middle.Position
						+ Vector3.new(math.cos(round) * far, high, math.sin(round) * far)
				)
			end
			local holder = light.Parent :: BasePart
			-- In front of its chest: from inside it would only light the floor.
			holder.CFrame = middle * CFrame.new(0, 2 * size, -9 * size)
			light.Brightness = (3.4 + math.sin(time * 9) * 0.7) * drive.aura
			veil.FillTransparency = 1 - drive.shadow
			veil.OutlineTransparency = 1 - 0.55 * math.max(drive.shadow, drive.aura * 0.5)
			veil.OutlineColor = rgb(190, 16, 30):Lerp(WHITE, math.max(roar.at, 0) * 0.12)
			veil.Enabled = drive.shadow > 0.02 or on
		end,
	}
	return self
end

return Beast
