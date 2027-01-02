--!strict
-- The flower of the jungle: a giant carnivorous bud closes around the core. Every rarity lets lianas and
-- glowing mushrooms grow and lifts a petal, until it opens all at once and spits the creature out.

local Kit = require(script.Parent.Parent.Kit)
local Place = require(script.Parent.Parent.Place)
local Props = require(script.Parent.Parent.Props)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local G = Place.GROUND

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local LEAF, POLLEN = rgb(130, 230, 80), rgb(255, 232, 110)
local OUTER, INNER, VINES = 7, 6, 8

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	local HINGE = V(0, G + 6, 10)
	set.land(rgb(52, 126, 50), Enum.Material.SmoothPlastic)
	set.ridge(rgb(38, 128, 78), Enum.Material.SmoothPlastic)
	stand("show_floor_jungle", 0, 0, 8)
	local flower = stand("show_flower", 0, 0, 10, 1, 12)
	local outer: { Props.Prop }, inner: { Props.Prop } = {}, {}
	for index = 1, OUTER do
		outer[index] = set.move("show_petal1")
	end
	for index = 1, INNER do
		inner[index] = set.move("show_petal2")
	end
	local vines: { { prop: Props.Prop, at: CFrame, born: number? } } = {}
	for index = 1, VINES do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (60 + math.ceil(index / 2) * 26), 31 + index % 3 * 4)
		vines[index] = {
			prop = set.move("show_vine", 0.9 + index % 3 * 0.25),
			at = CFrame.new(at) * CFrame.Angles(0, if side > 0 then 0.3 else math.pi - 0.3, 0),
		}
		vines[index].prop.tint(nil)
	end
	local shrooms: { Props.Prop } = {}
	for index = 1, 10 do
		local at = Place.around(index * 36, 22 + index % 3 * 9)
		if at.Z > -8 then
			local prop = stand("jungle_shroom", at.X, 0, at.Z, 1 + index % 3 * 0.5, index * 50)
			prop.tint(nil)
			table.insert(shrooms, prop)
		end
	end
	stand("jungle_idol", 0, -12, 150, 0.62, 0)
	stand("jungle_kapok", 84, -1, 84, 1, 0)
	stand("jungle_fig", -84, -1, 84, 1, 90)
	stand("jungle_palm", 52, 0, 46, 0.62, 0)
	stand("jungle_palm", -54, 0, 42, 0.68, 120)
	stand("jungle_giant", 130, -2, 130, 0.9, 0)
	stand("jungle_giant", -134, -2, 126, 0.9, 60)
	stand("jungle_totem", 34, 0, 48, 0.85, -14)
	stand("jungle_totem", -35, 0, 48, 0.85, 14)
	stand("jungle_hedge", 40, 0, 74, 1, -12)
	stand("jungle_hedge", -42, 0, 74, 1, 12)
	stand("jungle_bamboo", 66, 0, 24, 0.9, 0)
	stand("jungle_bamboo", -68, 0, 20, 0.9, 90)
	stand("jungle_bigleaf", 26, 0, -6, 0.8, 0)
	stand("jungle_bigleaf", -28, 0, -4, 0.9, 60)
	stand("jungle_bush", -42, 0, 12, 1, 0)
	stand("jungle_bush", 44, 0, 8, 1, 0)

	local flies = set.swarm(60, function(index)
		return set.put(
			Vector3.one * (0.3 + index % 3 * 0.15),
			CFrame.new(0, -900, 0),
			if index % 2 == 0 then POLLEN else LEAF,
			nil,
			Enum.PartType.Ball
		)
	end, function(index, time)
		local wide = 14 + index % 8 * 5
		local angle = index * 2.4 + time * 0.35
		return CFrame.new(
			math.cos(angle) * wide + math.sin(time * 2 + index) * 2,
			G + 4 + index % 9 * 3.4 + math.sin(time * 1.3 + index * 2) * 2,
			14 + math.sin(angle) * wide * 0.8
		)
	end)
	local petals = set.spray(70, function(index)
		return set.put(
			V(1.8, 0.2, 1.2),
			CFrame.new(0, -900, 0),
			if index % 3 == 0 then POLLEN elseif index % 3 == 1 then rgb(255, 92, 150) else LEAF,
			if index % 3 == 0 then nil else Enum.Material.SmoothPlastic
		)
	end, V(0, G + 10, 10), 14, 28)
	local dust = set.put(V(10, 6, 10), CFrame.new(0, G + 11, 10), Kit.BLACK)
	dust.Transparency = 1
	local pollen = Kit.emitter(dust, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(POLLEN),
		Rate = 30 * set.thrift,
		Lifetime = NumberRange.new(1, 2),
		Speed = NumberRange.new(4, 10),
		SpreadAngle = Vector2.new(180, 180),
		Size = NumberSequence.new(1.2, 0),
	})
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), rgb(220, 255, 170), 60, 1)

	local awake, lit = 0, 0
	local hitAt = -10
	return {
		bed = "space",
		sky = rgb(96, 178, 166),
		glow = 0.25,
		heart = V(0, 19, 10),
		seat = function(time)
			return V(0, G + 12 + math.sin(time * 3) * 0.4, 10), 3
		end,
		mixing = Place.mixing(15),
		climb = Place.climbing(12),
		burst = {
			{ at = 0.5, look = V(0, 9, 10), far = 36, turn = 0.3, high = 12, lens = 60 },
			{
				at = 1,
				look = V(0, 8, 10),
				far = 22,
				turn = 0.1,
				high = 15,
				lens = 50,
				ease = "rush",
			},
			{ at = 1.25, look = V(0, 12, 8), far = 74, high = -9, lens = 74, ease = "brake" },
		},
		rung = function(_, color, power)
			hitAt = os.clock()
			awake = Place.wake(awake, power, VINES, function(index)
				vines[index].born = os.clock()
				vines[index].prop.tint(color)
			end)
			lit = Place.wake(lit, power, #shrooms, function(index)
				shrooms[index].tint(color)
			end)
			flower.tint(color)
			pollen.Color = ColorSequence.new(color, POLLEN)
			lamp.Color = color:Lerp(Kit.WHITE, 0.5)
			Score.play("drop", 0.4, 0.8 + power * 0.5)
			Score.play("charge", 0.4, 0.8 + power * 0.4)
			Kit.wave(stage, V(0, G + 12, 10), color, 30 + power * 26, 0.5)
		end,
		boom = function()
			Score.play("roar", 0.7, 1.2)
			Kit.wave(stage, V(0, G + 12, 10), POLLEN, 120, 0.9)
			pollen.Rate = 90 * set.thrift
		end,
		step = function(time)
			local after = time - clock.boom
			local now = os.clock()
			-- Angle of the petals: 0 lies flat, half a turn of pi stands upright. They close when the core is born.
			local closed = Kit.smooth(0.8, 1, set.stir)
			local bite = math.exp(-7 * (now - hitAt)) * 0.28
			local open = 0.35 + closed * 1.05 - bite - set.power * 0.12
			if after > 0 then
				open = 1.25
					- math.min(Kit.overshoot(after / 0.5), 1.12) * 1.1
					+ math.sin(time * 1.4) * 0.04
			elseif time > clock.last + 0.5 then
				open = 1.42 + math.sin(now * 40) * 0.03 -- it holds its breath
			end
			for index, petal in outer do
				local turn = CFrame.Angles(0, index / OUTER * Place.TAU + 0.2, 0)
				petal.put(
					CFrame.new(HINGE)
						* turn
						* CFrame.new(0, 0, -6)
						* CFrame.Angles(open + math.sin(time * 1.5 + index) * 0.03, 0, 0)
				)
			end
			for index, petal in inner do
				local turn = CFrame.Angles(0, (index + 0.5) / INNER * Place.TAU, 0)
				petal.put(
					CFrame.new(HINGE + V(0, 1, 0))
						* turn
						* CFrame.new(0, 0, -4)
						* CFrame.Angles(
							math.min(open + 0.25, 1.5) + math.sin(time * 1.7 + index) * 0.03,
							0,
							0
						)
				)
			end
			for index, vine in vines do
				local born = vine.born
				if born then
					local up = Kit.overshoot((now - born) / 0.45)
					vine.prop.put(
						vine.at
							* CFrame.new(0, (up - 1) * 34, 0)
							* CFrame.Angles(
								0,
								math.sin(time + index) * 0.2,
								math.sin(time * 1.2 + index) * 0.07
							)
					)
				end
			end
			flies(time)
			petals(time)
		end,
	}
end
