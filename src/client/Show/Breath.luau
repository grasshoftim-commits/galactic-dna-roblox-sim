--!strict
-- Fire, frost, lightning or sand out of the mouth of a creature in the fusion show. First the air
-- is sucked in and the throat glows, then a long jet shoots out that rolls and gets wider.

local Bolt = require(script.Parent.Parent.Bolt)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)

export type Aim = {
	turn: number?, -- radians to the side
	pitch: number?, -- radians up
	charge: number?, -- 0 to 1, how far it has breathed in
}
export type Breath = {
	-- Follows the mouth of `model`. Call it after the limbs have moved.
	step: (model: Model, on: boolean, time: number, aim: Aim?) -> (),
	mouth: Part,
}

local BOLT_INTERVAL = 0.06
local V = Vector3.new
local WHITE = Kit.WHITE

local Breath = {}

-- The head is what is farthest in front. Returns the place of the mouth, seen from the pivot.
local function mouthOf(model: Model, sculpts: { CreatureModel.Sculpt }): Vector3
	local pivot = model:GetPivot()
	local best, front = Vector3.zero, math.huge
	for _, sculpt in sculpts do
		local at = pivot:PointToObjectSpace(sculpt.part.Position)
		local nose = at.Z - sculpt.part.Size.Z / 2
		if nose < front then
			best, front = V(at.X, at.Y - sculpt.part.Size.Y * 0.1, nose), nose
		end
	end
	return best
end

-- The creature has to be at its full size already, and must not have moved yet.
function Breath.new(
	parent: Instance,
	realm: Realm.Realm,
	model: Model,
	sculpts: { CreatureModel.Sculpt },
	limbs: { CreatureModel.Limb }
): Breath
	local look = realm.breath
	local lips = mouthOf(model, sculpts)
	-- The mouth goes with the head, wherever that is.
	local head: CreatureModel.Limb? = nil
	local onHead = CFrame.new(lips)
	for _, limb in limbs do
		-- The first one; where a neck carries it, the head and not the neck.
		if limb.motion == "head" and (not head or limb.on == head) then
			head = limb
			local neck = CFrame.new(limb.pivot.Position * model:GetScale()) * limb.pivot.Rotation
			onHead = neck:Inverse() * CFrame.new(lips)
		end
	end

	local mouth = Kit.part(parent, Vector3.one, Kit.BLACK)
	mouth.Transparency = 1
	local emitters: { ParticleEmitter } = {}
	local fiery, dusty = look.kind == "fire", look.kind == "sand"
	local FRONT = Enum.NormalId.Front
	emitters[1] = Fx.film(mouth, Fx.JET, {
		Enabled = false,
		Color = look.color,
		EmissionDirection = FRONT,
		FlipbookFramerate = NumberRange.new(40, 60),
		Rate = 80,
		LightEmission = if dusty then 0.15 elseif fiery then 0.6 else 0.45,
		Brightness = if fiery then 1.05 else 0.9,
		Lifetime = NumberRange.new(0.75, 1.15),
		Speed = NumberRange.new(56, 74),
		Drag = 0.6,
		SpreadAngle = Vector2.new(6, 6),
		Acceleration = V(0, if fiery then 12 elseif dusty then 2 else -5, 0),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-120, 120),
		Size = look.size,
		Transparency = Fx.keys({ { 0, 0.3 }, { 0.15, 0 }, { 0.6, 0.25 }, { 1, 1 } }),
	})
	-- What is hottest is almost white and close to the mouth.
	emitters[2] = Kit.emitter(mouth, {
		Enabled = false,
		Texture = look.texture,
		Color = ColorSequence.new(realm.pale, realm.glow),
		EmissionDirection = FRONT,
		Rate = 34,
		LightEmission = if dusty then 0.3 else 0.8,
		Lifetime = NumberRange.new(0.2, 0.36),
		Speed = NumberRange.new(46, 58),
		SpreadAngle = Vector2.new(3, 3),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(1.4, 5),
		Transparency = Fx.keys({ { 0, 0.3 }, { 1, 1 } }),
		ZOffset = 1,
	})
	-- Sparks, snow or grains that fly along as thin lines.
	emitters[3] = Kit.emitter(mouth, {
		Enabled = false,
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(realm.pale, realm.glow),
		EmissionDirection = FRONT,
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Squash = NumberSequence.new(1.6),
		Rate = 90,
		Lifetime = NumberRange.new(0.5, 1.1),
		Speed = NumberRange.new(44, 78),
		Drag = 1.2,
		SpreadAngle = Vector2.new(13, 13),
		Acceleration = V(0, if fiery then 6 else -16, 0),
		Size = NumberSequence.new(1.3, 0),
		ZOffset = 2,
	})
	if fiery or dusty then
		emitters[4] = Kit.emitter(mouth, {
			Enabled = false,
			Texture = Fx.CLOUD,
			Color = ColorSequence.new(
				if fiery then Color3.fromRGB(46, 30, 28) else Color3.fromRGB(170, 116, 62)
			),
			LightEmission = 0,
			EmissionDirection = FRONT,
			Rate = 16,
			Lifetime = NumberRange.new(1, 1.7),
			Speed = NumberRange.new(38, 52),
			Drag = 1.3,
			Acceleration = V(0, 14, 0),
			SpreadAngle = Vector2.new(9, 9),
			Rotation = NumberRange.new(0, 360),
			RotSpeed = NumberRange.new(-50, 50),
			Size = NumberSequence.new(2, 16),
			Transparency = Fx.keys({ { 0, 1 }, { 0.4, 0.6 }, { 1, 1 } }),
			ZOffset = -1,
		})
	end

	-- Breathing in: light runs into the mouth.
	local lungs = Kit.part(parent, Vector3.one * 13, Kit.BLACK, true)
	lungs.Transparency = 1
	local inward = Kit.emitter(lungs, {
		Enabled = false,
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(realm.glow, realm.pale),
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		LockedToPart = true,
		Rate = 90,
		Lifetime = NumberRange.new(0.35, 0.45),
		Speed = NumberRange.new(13, 16),
		Size = NumberSequence.new(1.2, 0.2),
	})
	local throat = Kit.part(parent, Vector3.one, realm.glow:Lerp(WHITE, 0.4), true)
	throat.Transparency = 1
	local light = Instance.new("PointLight")
	light.Color, light.Range, light.Brightness = realm.glow, 48, 0
	light.Parent = mouth

	local breathing, charging = false, false
	local nextBolt = 0
	return {
		mouth = mouth,
		step = function(body, on, time, aim)
			local turn = aim and aim.turn or 0
			local pitch = aim and aim.pitch or 0.12
			local charge = aim and aim.charge or 0
			local pivot = body:GetPivot()
			local place = pivot * (if head then head.weld.C0 * onHead else onHead)
			mouth.CFrame = CFrame.new(place.Position)
				* pivot.Rotation
				* CFrame.Angles(0, turn, 0)
				* CFrame.Angles(pitch, 0, 0)
			if on ~= breathing then
				breathing = on
				for _, emitter in emitters do
					emitter.Enabled = on
				end
			end
			if (charge > 0) ~= charging then
				charging = charge > 0
				inward.Enabled = charging
			end
			lungs.CFrame = mouth.CFrame * CFrame.new(0, 0, -1)
			throat.Transparency = if charging then 0.25 elseif on then 0.5 else 1
			throat.Size = Vector3.one
				* (if on then 2.6 + math.sin(time * 60) * 0.4 else 0.4 + charge * 2.6)
			throat.CFrame = mouth.CFrame
			light.Brightness = if on then 2.2 + math.noise(time * 14, 3) * 1.6 else charge * 1.6
			if on and look.bolts and time >= nextBolt then
				nextBolt = time + BOLT_INTERVAL
				for i = 1, 2 do
					local far = mouth.CFrame
						* V(math.random(-7, 7), math.random(-4, 6), -38 - math.random(0, 8))
					Bolt.draw(mouth.Position, far, {
						width = if i == 1 then 0.8 else 0.35,
						color = Kit.dim(realm.glow),
						seconds = 0.2,
						branches = 3,
						halo = true,
					})
				end
			end
		end,
	}
end

return Breath
