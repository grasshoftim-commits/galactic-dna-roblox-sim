--!strict
-- The dragon: behind an altar of swords a dragon lifts its head over the castle wall. Every rarity lights a
-- torch and makes it breathe heavier, and then it breathes its fire over the altar.

local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Place = require(script.Parent.Parent.Place)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local G = Place.GROUND

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local FIRE, SUN = rgb(255, 120, 30), rgb(255, 214, 110)
local TORCHES = 10

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	local HEART = V(0, G + 13, 10)
	set.land(rgb(92, 122, 66), Enum.Material.SmoothPlastic)
	set.ridge(rgb(92, 128, 112), Enum.Material.SmoothPlastic)
	stand("show_floor_medieval", 0, 0, 8)
	local altar = stand("show_altar", 0, 0, 10, 1, 10)
	local neck, head, jaw =
		set.move("show_dragonneck", 1.1), set.move("show_dragonhead"), set.move("show_dragonjaw")
	local torches: { { ParticleEmitter } } = {}
	for index = 1, TORCHES do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (60 + math.ceil(index / 2) * 18), 34)
		set.put(
			V(1.4, 11, 1.4),
			CFrame.new(at + V(0, 5.5, 0)),
			rgb(104, 70, 48),
			Enum.Material.Wood
		)
		set.put(V(3, 1.6, 3), CFrame.new(at + V(0, 11, 0)), rgb(70, 74, 88), Enum.Material.Metal)
		local hearth = set.put(V(2, 1, 2), CFrame.new(at + V(0, 12, 0)), Kit.BLACK)
		hearth.Transparency = 1
		Fx.fire(hearth, 5, 0.45 * set.thrift, false)
		torches[index] = {}
		for _, child in hearth:GetChildren() do
			if child:IsA("ParticleEmitter") then
				child.Enabled = false
				table.insert(torches[index], child)
			end
		end
	end
	stand("medieval_wall", 62, -2, 64, 0.8, 0)
	stand("medieval_wall", -62, -2, 64, 0.8, 0)
	stand("medieval_tower", 34, -2, 66, 0.72, 0)
	stand("medieval_tower", -34, -2, 66, 0.72, 0)
	stand("medieval_keep", 96, -6, 210, 0.66, -12)
	stand("medieval_mountain", -130, -16, 210, 1.1, 0)
	stand("medieval_mountain", 190, -16, 230, 1.1, 90)
	stand("medieval_flag1", 48, 24, 58, 0.8, 0)
	stand("medieval_flag2", -50, 24, 58, 0.8, 180)
	stand("medieval_catapult", -50, 0, 26, 0.72, -50)
	stand("medieval_statue", 52, 0, 28, 0.5, -30)
	stand("medieval_oak", 78, 0, 26, 0.8, 0)
	stand("medieval_oak", -80, 0, 30, 0.9, 50)
	stand("medieval_rack", 24, 0, 2, 0.8, -40)
	stand("medieval_barrels", -25, 0, 2, 0.8, 30)

	-- The fire comes out of its mouth.
	local mouth = set.put(V(4, 3, 4), CFrame.new(0, -900, 0), Kit.BLACK)
	mouth.Transparency = 1
	local breath: { ParticleEmitter } = {}
	for index = 1, 2 do
		breath[index] = Fx.film(mouth, Fx.JET, {
			Enabled = false,
			EmissionDirection = Enum.NormalId.Front,
			Color = if index == 1
				then ColorSequence.new(rgb(255, 246, 200), FIRE)
				else ColorSequence.new(FIRE, rgb(120, 20, 10)),
			Rate = 80 * set.thrift,
			Lifetime = NumberRange.new(0.5, 0.8),
			Speed = NumberRange.new(58, 74),
			SpreadAngle = Vector2.new(7 * index, 7 * index),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(3, 14),
			Transparency = NumberSequence.new(0.05, 1),
		})
	end
	local smoke = Kit.emitter(mouth, {
		Texture = Kit.SMOKE,
		EmissionDirection = Enum.NormalId.Front,
		Color = ColorSequence.new(rgb(120, 104, 110)),
		LightEmission = 0.1,
		Rate = 0,
		Lifetime = NumberRange.new(1, 1.8),
		Speed = NumberRange.new(6, 12),
		SpreadAngle = Vector2.new(20, 20),
		Size = NumberSequence.new(2, 7),
		Transparency = NumberSequence.new(0.5, 1),
	})
	local sparks = set.spray(70, function(index)
		return set.put(
			V(0.5, 0.5, 2.2),
			CFrame.new(0, -900, 0),
			if index % 2 == 0 then SUN else FIRE
		)
	end, HEART, 16, 28)
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), SUN, 60, 1)

	local awake = 0
	local hitAt = -10
	return {
		bed = "space",
		sky = rgb(88, 92, 150),
		glow = 0.25,
		heart = V(0, 18, 10),
		seat = function(time)
			return HEART + V(0, math.sin(time * 2.4) * 0.5, 0), 3.4
		end,
		mixing = Place.mixing(15),
		climb = {
			{
				at = 0.5,
				look = V(0, 18, 18),
				far = 56,
				turn = 0.4,
				high = -8,
				lens = 62,
				ease = "flow",
			},
			{
				at = 1,
				look = V(0, 20, 20),
				far = 46,
				turn = -0.3,
				high = -10,
				lens = 60,
				roll = -0.06,
				ease = "flow",
			},
		},
		burst = {
			{ at = 0.55, look = V(0, 24, 26), far = 44, turn = -0.5, high = -3, lens = 58 },
			{
				at = 1,
				look = V(0, 16, 14),
				far = 50,
				turn = -0.75,
				high = -4,
				lens = 66,
				ease = "rush",
			},
			{
				at = 1.35,
				look = V(0, 16, 10),
				far = 76,
				turn = -0.1,
				high = -12,
				lens = 74,
				ease = "brake",
			},
		},
		rung = function(_, color, power)
			hitAt = os.clock()
			awake = Place.wake(awake, power, TORCHES, function(index)
				for _, flame in torches[index] do
					flame.Enabled = true
				end
			end)
			altar.tint(color)
			head.tint(color)
			smoke.Rate = 6 + power * 20
			lamp.Color = color:Lerp(SUN, 0.4)
			Score.play("clank", 0.6, 0.8 + power * 0.3)
			Score.play("roar", 0.15 + power * 0.25, 0.75)
			Kit.wave(stage, HEART, color, 30 + power * 26, 0.5)
		end,
		boom = function()
			Score.play("roar", 1, 0.7)
			Score.play("lava", 0.8)
			smoke.Rate = 0
			for _, emitter in breath do
				emitter.Enabled = set.big
			end
			Kit.wave(stage, HEART, SUN, 120, 0.9)
		end,
		step = function(time)
			local after = time - clock.boom
			-- It lies behind the wall, rises with the mixing and looks at the core.
			local up = Kit.smooth(0.15, 0.9, set.stir)
			local roar = math.exp(-5 * (os.clock() - hitAt))
			local wide = 0.06 + roar * 0.35 + math.sin(time * 2) * 0.02
			local back = 0
			if after > 0 and set.big then
				wide = 0.55 - Kit.smooth(1.1, 1.6, after) * 0.35
			elseif time > clock.last + 0.4 then
				back = Kit.smooth(clock.last + 0.4, clock.last + 1.2, time) * 7 -- it takes a deep breath
			end
			local sway = math.sin(time * 0.9) * 2
			local low = (1 - up) * 46
			neck.put(CFrame.new(sway * 0.3, G - 4 - low, 46) * CFrame.Angles(0, sway * 0.02, 0))
			local eye = CFrame.new(sway, G + 35 - low + back * 0.6 + roar * 2, 50 + back)
			local face = eye * CFrame.Angles(-0.42 + back * 0.04, -sway * 0.04, 0)
			head.put(face)
			jaw.put(face * CFrame.new(0, 0, 6) * CFrame.Angles(-wide, 0, 0) * CFrame.new(0, 0, -6))
			mouth.CFrame = Kit.BASE * face * CFrame.new(0, -1, -22) * CFrame.Angles(-0.2, 0, 0)
			if after > 1.4 then
				for _, emitter in breath do
					emitter.Enabled = false
				end
			end
			sparks(time)
		end,
	}
end
