--!strict
-- The volcano: the DNA melts over a crater. Every rarity lets another vent spit fire, bombs fly, the lava
-- rises, and then the whole mountain erupts and the stone titan climbs out of the lava sea.

local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Place = require(script.Parent.Parent.Place)
local Props = require(script.Parent.Parent.Props)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local G = Place.GROUND

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local HOT, SUN = rgb(255, 96, 20), rgb(255, 200, 70)
local VENTS = 8

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	local sea = set.land(rgb(97, 38, 24), Enum.Material.Neon, -2)
	set.ridge(rgb(104, 46, 44), Enum.Material.SmoothPlastic)
	stand("show_floor_magma", 0, 0, 8)
	local crater = stand("show_crater", 0, 0, 10, 1, 10)
	local titan = set.move("magma_titan", 0.42)
	local flames: { ParticleEmitter } = {}
	for index = 1, VENTS do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (70 + index * 12), 36 + index % 3 * 3)
		stand("magma_vent", at.X, 0, at.Z, 1, index * 40)
		local mouth = set.put(V(4, 1, 4), CFrame.new(at + V(0, 4, 0)), Kit.BLACK)
		mouth.Transparency = 1
		flames[index] = Fx.film(mouth, Fx.JET, {
			Enabled = false,
			Color = ColorSequence.new(SUN, HOT),
			Rate = 22 * set.thrift,
			Lifetime = NumberRange.new(0.5, 0.9),
			Speed = NumberRange.new(20, 32),
			SpreadAngle = Vector2.new(7, 7),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(3, 7),
			Transparency = NumberSequence.new(0.1, 1),
		})
	end
	stand("magma_mountain", 150, -20, 250, 0.7, 0)
	stand("magma_mountain", -190, -24, 230, 0.6, 130)
	stand("magma_falls", -58, -2, 72, 1.3, 30)
	stand("magma_falls", 62, -2, 78, 1.4, -30)
	stand("magma_obsidian", 50, -1, 44, 1, 30)
	stand("magma_obsidian", -50, -1, 40, 0.9, 200)
	stand("magma_splinter", -74, -2, 34, 1.2, 80)
	stand("magma_splinter", 76, -2, 30, 1.1, 10)
	stand("magma_dragonskull", -30, 0, 36, 0.5, -30)
	stand("magma_crystal", 25, 0, 2, 0.9, 20)
	stand("magma_crystal", -26, 0, 0, 1, 130)
	stand("magma_skull", 20, 0, -6, 1, -20)

	local pool = set.put(V(16, 1, 16), CFrame.new(0, G + 11.6, 10), Kit.BLACK)
	pool.Transparency = 1
	Fx.fire(pool, 8, 0.7 * set.thrift, true)
	local column: { ParticleEmitter } = {}
	for index = 1, 2 do
		column[index] = Fx.film(pool, Fx.JET, {
			Enabled = false,
			Color = if index == 1
				then ColorSequence.new(rgb(255, 245, 190), HOT)
				else ColorSequence.new(HOT, rgb(110, 20, 10)),
			Rate = 60 * set.thrift,
			Lifetime = NumberRange.new(1, 1.5),
			Speed = NumberRange.new(38, 60),
			SpreadAngle = Vector2.new(8 * index, 8 * index),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(6, 15),
			Transparency = NumberSequence.new(0.05, 1),
		})
	end
	local embers = set.swarm(46, function(index)
		return set.put(
			Vector3.one * (0.3 + index % 3 * 0.2),
			CFrame.new(0, -900, 0),
			if index % 2 == 0 then SUN else HOT
		)
	end, function(index, time)
		local y = (index * 7.3 + time * (7 + index % 5 * 2)) % 60
		return CFrame.new(
			(index * 17.3 % 110) - 55 + math.sin(time + index) * 3,
			G + y,
			(index * 9.1 % 80) - 20
		)
	end)
	local bombs: { Props.Prop } = {}
	for index = 1, 10 do
		bombs[index] = set.move("show_bomb", 0.7 + index % 3 * 0.35)
	end
	local drops = set.spray(60, function(index)
		return set.put(V(1, 1, 2.4), CFrame.new(0, -900, 0), if index % 3 == 0 then SUN else HOT)
	end, V(0, G + 12, 10), 15, 36)
	local lamp = Kit.lamp(set.folder, V(0, 18, -8), rgb(255, 170, 90), 60, 1.6)

	local awake, woken, rise = 0, 0, 0
	return {
		bed = "lab",
		sky = rgb(110, 28, 26),
		glow = 0.3,
		heart = V(0, 21, 10),
		seat = function(time)
			return V(0, G + 14 + math.sin(time * 2) * 0.5, 10), 3.4
		end,
		mixing = Place.mixing(16, -1),
		climb = Place.climbing(12, -1),
		burst = {
			{ at = 0.5, look = V(0, 10, 10), far = 40, turn = -0.3, high = 18, lens = 56 },
			{
				at = 1,
				look = V(0, 12, 10),
				far = 24,
				turn = -0.1,
				high = 20,
				lens = 50,
				ease = "rush",
			},
			{ at = 1.3, look = V(0, 20, 14), far = 84, high = -16, lens = 78, ease = "brake" },
		},
		rung = function(_, color, power)
			woken = power
			awake = Place.wake(awake, power, VENTS, function(index)
				flames[index].Enabled = true
				flames[index].Color = ColorSequence.new(color:Lerp(Kit.WHITE, 0.3), HOT)
			end)
			lamp.Color = color:Lerp(SUN, 0.4)
			crater.tint(color:Lerp(HOT, 0.35))
			Score.play("lava", 0.35 + power * 0.3, 1.2)
			Kit.burst(
				stage,
				V(0, G + 13, 10),
				math.round((8 + power * 14) * set.thrift),
				42,
				function(i)
					return V(0.7, 0.7, 2), if i % 2 == 0 then color else SUN, nil
				end
			)
		end,
		boom = function()
			for _, emitter in column do
				emitter.Enabled = true
			end
			sea.Color = rgb(170, 64, 24)
			Score.play("lava")
			Score.play("thunder", 0.7, 0.7)
			Kit.wave(stage, V(0, G + 12, 10), SUN, 150, 1)
		end,
		step = function(time, passed)
			local after = time - clock.boom
			rise += ((if after > 0 and set.big then 1 else woken * 0.2) - rise) * (1 - math.exp(
				-3 * passed
			))
			titan.put(
				CFrame.new(0, G - 74 + rise * 72, 104)
					* CFrame.Angles(0, math.sin(time * 0.7) * 0.05, math.sin(time) * 0.02)
			)
			if after > 2.5 then
				column[2].Enabled = false
				column[1].Rate = 14 * set.thrift
			end
			for index, bomb in bombs do
				-- They come from far behind and fall into the lava.
				local life = 2.4
				local clockwork = time + index * 0.67
				local age, lap = clockwork % life, math.floor(clockwork / life)
				if index > 2 + woken * 8 then
					bomb.put(CFrame.new(0, -900, 0))
					continue
				end
				local angle = index * 2.4 + lap
				local at = V(
					math.cos(angle) * (20 + age * 24),
					G + 30 * age - 15 * age * age + 8,
					62 + math.sin(angle) * 22
				)
				bomb.put(CFrame.new(at) * CFrame.Angles(age * 5, index, age * 3))
			end
			embers(time)
			drops(time)
		end,
	}
end
