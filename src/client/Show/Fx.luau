--!strict
-- Fire, smoke and cold air that look real: the flames are films of 64 pictures each. If a film
-- cannot be loaded, the plain particles under it are still there.

local ContentProvider = game:GetService("ContentProvider")

local Kit = require(script.Parent.Kit)

local Fx = {}

-- From the Creator Store, free to use; 8 by 8 pictures.
Fx.FLAMES = "rbxassetid://74274048146969" -- burning upwards, in colour
Fx.JET = "rbxassetid://17703243127" -- grey, takes any colour
Fx.CLOUD = "rbxasset://textures/particles/explosion01_smoke_main.dds"

local V = Vector3.new

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function keys(list: { { number } }): NumberSequence
	local points: { NumberSequenceKeypoint } = {}
	for i, entry in list do
		points[i] = NumberSequenceKeypoint.new(entry[1], entry[2])
	end
	return NumberSequence.new(points)
end

-- An emitter whose particles are films. Each starts somewhere else.
function Fx.film(parent: Instance, texture: string, props: { [string]: any }): ParticleEmitter
	local emitter = Kit.emitter(parent, {
		Texture = texture,
		FlipbookLayout = Enum.ParticleFlipbookLayout.Grid8x8,
		FlipbookMode = Enum.ParticleFlipbookMode.Loop,
		FlipbookFramerate = NumberRange.new(26, 36),
		FlipbookStartRandom = true,
	})
	for key, value in props do
		(emitter :: any)[key] = value
	end
	return emitter
end

-- Loads the films before the first flame is needed.
function Fx.preload()
	task.spawn(function()
		local list: { Instance } = {}
		for i, texture in { Fx.FLAMES, Fx.JET } do
			local picture = Instance.new("Decal")
			picture.Texture = texture
			list[i] = picture
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, list)
	end)
end

-- Something burns: tall flames, a glow at their foot, sparks and dark smoke. They fill `hearth`.
-- `wide`: of a flame in studs. `amount`: 1 is a lot.
function Fx.fire(hearth: Part, wide: number, amount: number, smoke: boolean)
	Fx.film(hearth, Fx.FLAMES, {
		Color = ColorSequence.new(rgb(255, 236, 200), rgb(255, 150, 90)),
		Rate = 9 * amount,
		Lifetime = NumberRange.new(1.1, 1.9),
		Speed = NumberRange.new(wide * 0.1, wide * 0.3),
		SpreadAngle = Vector2.new(6, 6),
		Rotation = NumberRange.new(-5, 5),
		LightEmission = 0.55,
		Brightness = 1,
		Size = keys({ { 0, wide * 0.4 }, { 0.2, wide }, { 0.75, wide * 1.15 }, { 1, wide * 0.7 } }),
		Transparency = keys({ { 0, 1 }, { 0.12, 0.05 }, { 0.75, 0.15 }, { 1, 1 } }),
		ZOffset = 3,
	})
	Kit.emitter(hearth, {
		Texture = Kit.FIRE,
		Color = ColorSequence.new(rgb(255, 150, 40), rgb(190, 40, 0)),
		Rate = 7 * amount,
		Lifetime = NumberRange.new(0.5, 0.9),
		Speed = NumberRange.new(2, 7),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(wide * 0.5, wide * 0.8),
		Transparency = keys({ { 0, 1 }, { 0.3, 0.62 }, { 1, 1 } }),
		ZOffset = 1,
	})
	Kit.emitter(hearth, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(rgb(255, 220, 130), rgb(255, 80, 20)),
		Rate = 7 * amount,
		Lifetime = NumberRange.new(1, 2.2),
		Speed = NumberRange.new(10, 26),
		SpreadAngle = Vector2.new(28, 28),
		Acceleration = V(5, 4, 0),
		Drag = 0.7,
		Size = NumberSequence.new(0.7, 0),
		ZOffset = 4,
	})
	if smoke then
		Fx.smoke(hearth, wide * 1.3, rgb(34, 26, 28), 3.2 * amount)
	end
end

-- A column that grows while it rises and drifts away.
function Fx.smoke(source: Part, wide: number, color: Color3, rate: number)
	Kit.emitter(source, {
		Texture = Fx.CLOUD,
		Color = ColorSequence.new(color:Lerp(rgb(150, 60, 20), 0.35), color),
		LightEmission = 0,
		Brightness = 1,
		Rate = rate,
		Lifetime = NumberRange.new(2.2, 3.8),
		Speed = NumberRange.new(9, 17),
		SpreadAngle = Vector2.new(12, 12),
		Acceleration = V(3.5, 1, 0),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-24, 24),
		Size = keys({ { 0, wide * 0.6 }, { 1, wide * 2.4 } }),
		Transparency = keys({ { 0, 1 }, { 0.2, 0.35 }, { 0.6, 0.6 }, { 1, 1 } }),
		ZOffset = -2,
	})
end

-- Cold air that creeps over the ground.
function Fx.mist(source: Part, wide: number, color: Color3, rate: number): ParticleEmitter
	return Kit.emitter(source, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(color),
		LightEmission = 0.25,
		Rate = rate,
		Lifetime = NumberRange.new(2, 3.4),
		Speed = NumberRange.new(1, 5),
		SpreadAngle = Vector2.new(180, 20),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-12, 12),
		Size = keys({ { 0, wide * 0.5 }, { 1, wide * 1.3 } }),
		Transparency = keys({ { 0, 1 }, { 0.3, 0.72 }, { 1, 1 } }),
	})
end

Fx.keys = keys

return Fx
