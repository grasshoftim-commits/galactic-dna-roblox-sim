--!strict
-- The new creature as every scene after the hatching shows it: as large as fits on the screen, built
-- of bricks as soon as they are ready, and shining if it is gold, diamond or rainbow.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)

local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Kit = require(script.Parent.Kit)

type Sculpt = CreatureModel.Sculpt

local WHITE = Kit.WHITE
local INTERVAL = 0.1
local COLORS = 12 -- every colour of a brick is a picture of its own in the memory

-- Bricks only mix a mutation into their own colour, so the creature also shines in it.
local SHINE: { [string]: { color: Color3, clear: number } } = {
	Gold = { color = Color3.fromRGB(255, 180, 0), clear = 0.4 },
	Diamond = { color = Color3.fromRGB(70, 200, 255), clear = 0.45 },
	Rainbow = { color = WHITE, clear = 0.8 },
}

export type Pet = {
	def: Types.CreatureDef,
	trait: Types.Trait?,
	ufo: boolean?, -- has the UFO trait on top
}
export type Creature = {
	model: Model,
	sculpts: { Sculpt },
	limbs: { CreatureModel.Limb },
	full: number, -- its scale
	middle: number, -- height of its centre above its pivot
	feet: number, -- the same of its feet
	bricked: () -> boolean,
	step: (time: number) -> (), -- in every frame
}

local Look = {}

-- Call it about ten times a second.
function Look.paintRainbow(sculpts: { Sculpt }, time: number)
	for index, sculpt in sculpts do
		local hue = math.floor((time * 0.2 + index * 0.06) % 1 * COLORS) / COLORS
		local tint = Color3.fromHSV(hue, 0.7, 1)
		if sculpt.tint ~= tint then
			sculpt.tint = tint
			CreatureModel.tintBricks(sculpt)
		end
	end
end

-- Has to be called at full size: growing models enlarge their particles as well.
-- Returns what has to run in every frame; `bricked`: the creature is built of its bricks already.
local function wear(
	model: Model,
	sculpts: { Sculpt },
	trait: Types.Trait?
): (time: number, bricked: boolean) -> ()
	local look = trait and trait.look
	if not trait or not look then
		return function() end
	end
	local style = SHINE[look] or SHINE.Rainbow
	local shine = Instance.new("Highlight")
	shine.DepthMode = Enum.HighlightDepthMode.Occluded
	shine.FillColor, shine.FillTransparency = style.color, style.clear
	shine.OutlineColor, shine.OutlineTransparency = style.color:Lerp(WHITE, 0.6), 0.1
	shine.Parent = model
	local heart = model.PrimaryPart
	if heart then
		-- Glints on its skin.
		Kit.emitter(heart, {
			Texture = Kit.SPARKLE,
			Color = ColorSequence.new(WHITE, trait.color),
			Rate = 12,
			Lifetime = NumberRange.new(0.4, 0.8),
			Speed = NumberRange.new(0, 0.5),
			Rotation = NumberRange.new(0, 90),
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.5, 1.8, 0.8),
				NumberSequenceKeypoint.new(1, 0),
			}),
			ZOffset = 3,
		})
	end
	if look ~= "Rainbow" then
		return function() end
	end
	local nextPaint = 0
	return function(time, bricked)
		shine.FillColor = Color3.fromHSV(time * 0.35 % 1, 0.85, 1)
		shine.OutlineColor = Color3.fromHSV((time * 0.35 + 0.5) % 1, 0.5, 1)
		if bricked and time >= nextPaint then
			nextPaint = time + INTERVAL
			Look.paintRainbow(sculpts, time)
		end
	end
end

function Look.creature(parent: Instance, pet: Pet): Creature
	local model, sculpts, limbs = Kit.creature(parent, pet.def, pet.trait, Kit.RESULT_SIZE, pet.ufo)
	local full, middle, feet = Kit.fit(model)
	local bricked = Kit.brickUp(sculpts)
	local shine = wear(model, sculpts, pet.trait)
	return {
		model = model,
		sculpts = sculpts,
		limbs = limbs,
		full = full,
		middle = middle,
		feet = feet,
		bricked = function()
			return bricked
		end,
		step = function(time)
			if not bricked then
				local scale = model:GetScale()
				if math.abs(scale - full) > 1e-4 then
					model:ScaleTo(full) -- tiny parts would lose their proportions
				end
				bricked = Kit.brickUp(sculpts)
				if math.abs(scale - full) > 1e-4 then
					model:ScaleTo(scale)
				end
			end
			shine(time, bricked)
		end,
	}
end

return Look
