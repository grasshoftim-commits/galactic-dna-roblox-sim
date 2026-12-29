--!strict
-- Fire, frost, lightning or sand out of the mouth of a creature in the fusion show.

local Bolt = require(script.Parent.Parent.Bolt)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)

export type Breath = {
	-- Follows the mouth of `model`; turn: radians to the side.
	step: (model: Model, on: boolean, time: number, turn: number?) -> (),
	mouth: Part,
}

local BOLT_INTERVAL = 0.07

local Breath = {}

-- The head is what is farthest in front. Returns the place of the mouth, seen from the pivot.
local function mouthOf(model: Model, sculpts: { CreatureModel.Sculpt }): Vector3
	local pivot = model:GetPivot()
	local best, front = Vector3.zero, math.huge
	for _, sculpt in sculpts do
		local at = pivot:PointToObjectSpace(sculpt.part.Position)
		local nose = at.Z - sculpt.part.Size.Z / 2
		if nose < front then
			best, front = Vector3.new(at.X, at.Y - sculpt.part.Size.Y * 0.1, nose), nose
		end
	end
	return best
end

-- The creature has to be at its full size already.
function Breath.new(
	parent: Instance,
	realm: Realm.Realm,
	model: Model,
	sculpts: { CreatureModel.Sculpt }
): Breath
	local look = realm.breath
	local lips = mouthOf(model, sculpts)
	local mouth = Kit.part(parent, Vector3.one, Kit.BLACK)
	mouth.Transparency = 1
	local emitters: { ParticleEmitter } = {}
	for i, texture in { look.texture, Kit.SPARKLE } do
		emitters[i] = Kit.emitter(mouth, {
			Enabled = false,
			Texture = texture,
			Color = look.color,
			EmissionDirection = Enum.NormalId.Front,
			Rate = if texture == Kit.SMOKE then 60 else 110,
			LightEmission = if texture == Kit.SMOKE then 0.35 else 1,
			Lifetime = NumberRange.new(0.5, 0.8),
			Speed = NumberRange.new(38, 56),
			SpreadAngle = if i == 1 then Vector2.new(8, 8) else Vector2.new(16, 16),
			Rotation = NumberRange.new(0, 360),
			Size = if i == 1 then look.size else NumberSequence.new(1.6, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.15),
				NumberSequenceKeypoint.new(0.6, 0.4),
				NumberSequenceKeypoint.new(1, 1),
			}),
		})
	end
	local breathing = false
	local nextBolt = 0
	return {
		mouth = mouth,
		step = function(body, on, time, turn)
			mouth.CFrame = body:GetPivot() * CFrame.new(lips) * CFrame.Angles(0.24, turn or 0, 0)
			if on ~= breathing then
				breathing = on
				for _, emitter in emitters do
					emitter.Enabled = on
				end
			end
			if on and look.bolts and time >= nextBolt then
				nextBolt = time + BOLT_INTERVAL
				local far = mouth.CFrame * Vector3.new(math.random(-6, 6), math.random(-4, 6), -36)
				Bolt.draw(mouth.Position, far, {
					width = 0.5,
					color = Kit.dim(realm.glow),
					seconds = 0.2,
					branches = 2,
					halo = true,
				})
			end
		end,
	}
end

return Breath
