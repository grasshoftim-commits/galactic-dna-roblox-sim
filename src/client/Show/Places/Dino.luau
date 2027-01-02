--!strict
-- The giant egg: the core slips into an egg in the nest of a dinosaur. Every rarity cracks its shell a little
-- more, meteors fall, and while the mother roars behind it the egg flies apart.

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
local HOT, SUN = rgb(255, 130, 40), rgb(255, 216, 100)
local METEORS = 8
local EGG = V(0, G + 14, 10)

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local stand = set.stand
	set.land(rgb(82, 108, 52), Enum.Material.SmoothPlastic)
	set.ridge(rgb(150, 98, 62), Enum.Material.SmoothPlastic)
	stand("show_floor_dino", 0, 0, 8)
	stand("dino_nest", 0, 0, 10, 1.25, 0)
	local bottom, top = set.move("show_egg1"), set.move("show_egg2")
	local cracks: { Props.Prop } = {}
	for index = 1, 3 do
		cracks[index] = set.move(`show_eggcrack{index}`)
	end
	local mother = set.move("dino_trex", 0.56)
	stand("dino_volcano", 20, -24, 300, 0.62, 0)
	stand("dino_rib", 0, -3, 92, 0.9, 0)
	stand("dino_monkeytail", 76, -1, 74, 0.9, 0)
	stand("dino_monkeytail", -80, -1, 70, 0.95, 120)
	stand("dino_palm", 50, 0, 38, 1, 0)
	stand("dino_palm", -52, 0, 34, 1.1, 90)
	stand("dino_needle", 150, -8, 190, 0.8, 0)
	stand("dino_needle", -150, -8, 190, 0.8, 100)
	stand("dino_skull", 34, 0, 30, 0.5, -30)
	stand("dino_geyser", -38, 0, 40, 0.7, 0)
	stand("dino_cycad", -30, 0, 4, 0.9, 0)
	stand("dino_cycad", 31, 0, 2, 0.9, 70)
	stand("dino_amber", -44, 0, 16, 0.5, 0)
	stand("dino_fern", 21, 0, -6, 1.3, 0)
	stand("dino_fern", -20, 0, -7, 1.4, 50)

	local meteors: { { prop: Props.Prop, trail: Part } } = {}
	for index = 1, METEORS do
		local trail = set.put(V(3, 3, 3), CFrame.new(0, -900, 0), HOT, nil, Enum.PartType.Ball)
		Fx.film(trail, Fx.JET, {
			Color = ColorSequence.new(SUN, HOT),
			Rate = 26 * set.thrift,
			Lifetime = NumberRange.new(0.4, 0.8),
			Speed = NumberRange.new(0, 4),
			SpreadAngle = Vector2.new(180, 180),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(7, 1),
			Transparency = NumberSequence.new(0.1, 1),
		})
		meteors[index] = { prop = set.move("show_bomb", 1.3), trail = trail }
	end
	local shells = set.spray(60, function(index)
		local shine = index % 3 == 0
		return set.put(
			if shine then V(0.6, 0.6, 2) else V(1.8, 0.4, 1.5),
			CFrame.new(0, -900, 0),
			if shine then SUN else rgb(242, 230, 196),
			if shine then nil else Enum.Material.SmoothPlastic
		)
	end, EGG, 15, 28)
	local leaves = set.swarm(40, function(index)
		return set.put(
			V(1, 0.1, 0.6),
			CFrame.new(0, -900, 0),
			rgb(110, 176, 70):Lerp(SUN, index % 3 * 0.25),
			Enum.Material.SmoothPlastic
		)
	end, function(index, time)
		local x = (index * 13.1 + time * 9) % 120 - 60
		return CFrame.new(
			x,
			G + 3 + index % 10 * 3 + math.sin(time * 2 + index) * 2,
			(index * 8.7 % 70) - 22
		) * CFrame.Angles(time * 3 + index, index, time * 2)
	end)
	local pillar = set.pillar(V(0, 20, 12))
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), rgb(255, 224, 170), 60, 1)

	local awake, shown = 0, 0
	local hitAt = -10
	local peak = 0
	return {
		bed = "space",
		sky = rgb(226, 128, 84),
		glow = 0.22,
		heart = V(0, 21, 10),
		seat = function()
			return EGG, 4.4 -- its light shines through the cracks
		end,
		mixing = Place.mixing(17),
		climb = Place.climbing(13),
		burst = {
			{ at = 0.5, look = EGG, far = 34, turn = 0.25, high = 2, lens = 60 },
			{ at = 1, look = EGG, far = 22, turn = 0.05, high = -1, lens = 48, ease = "rush" },
			{ at = 1.25, look = V(0, 17, 14), far = 84, high = -14, lens = 76, ease = "brake" },
		},
		rung = function(_, color, power)
			hitAt = os.clock()
			awake = Place.wake(awake, power, #cracks, function(index)
				shown = index
			end)
			for _, crack in cracks do
				crack.tint(color)
			end
			lamp.Color = color:Lerp(SUN, 0.4)
			Score.play("crack", 0.6 + power * 0.4, 1.1 - power * 0.3)
			Kit.burst(stage, EGG, math.round((5 + power * 9) * set.thrift), 30, function(i)
				return V(1.1, 0.3, 0.9),
					if i % 2 == 0 then color else rgb(242, 230, 196),
					if i % 2 == 0 then nil else Enum.Material.SmoothPlastic
			end)
		end,
		boom = function()
			Score.play("roar", 1, 0.6)
			Score.play("crack", 1, 0.7)
			Kit.wave(stage, EGG, SUN, 130, 0.9)
		end,
		step = function(time, passed)
			local after = time - clock.boom
			-- The two halves come together as soon as the core is in between.
			local shut = Kit.smooth(0.7, 1, set.stir)
			if clock.start > time then
				shut *= 0.55
			else
				shut = 0.55 + 0.45 * Kit.smooth(clock.start, clock.start + 0.4, time)
			end
			local hop = math.exp(-6 * (os.clock() - hitAt))
			local shake = if time > clock.last + 0.3 and after < 0 then 1 else hop
			local lean = math.sin(time * 34) * 0.07 * shake
			local place = CFrame.new(EGG + V(0, math.sin(math.min(hop, 1) * math.pi) * 1.6, 0))
				* CFrame.Angles(0, 0, lean)
			if after > 0 then
				local fly = 1 - math.exp(-3 * after)
				bottom.put(CFrame.new(EGG + V(0, -1.5, 3)))
				-- The upper half flies over the hills.
				top.put(
					CFrame.new(EGG + V(fly * 50, after * 46 - after * after * 20, 10 + fly * 50))
						* CFrame.Angles(after * 5, 0, -after * 4)
				)
			else
				bottom.put(place)
				top.put(
					place
						* CFrame.new(0, (1 - shut) * 30, (1 - shut) * 8)
						* CFrame.Angles((1 - shut) * 0.6, 0, 0)
				)
			end
			for index, crack in cracks do
				crack.put(if after < 0 and index <= shown then place else CFrame.new(0, -900, 0))
			end
			peak += ((if after > 0 and set.big then 1 else set.power * 0.25) - peak) * (1 - math.exp(
				-5 * passed
			))
			mother.put(
				CFrame.new(-6 + math.sin(time * 0.8) * 1.5, G - 56 + peak * 54, 70)
					* CFrame.Angles(
						math.sin(time * 2) * 0.03 - peak * 0.06,
						math.sin(time * 0.9) * 0.08,
						0
					)
			)
			for index, meteor in meteors do
				local life = 2.1
				local clockwork = time + index * 0.83
				local age = clockwork % life / life
				if index > 2 + set.power * 6 then
					meteor.prop.put(CFrame.new(0, -900, 0))
					continue
				end
				local x = ((index * 47 + math.floor(clockwork / life) * 31) % 200) - 100
				local at = V(x + age * 60, 120 - age * 128, 120 + index % 3 * 24)
				meteor.prop.put(CFrame.new(at) * CFrame.Angles(time * 4, index, 0))
				meteor.trail.CFrame = Kit.BASE * CFrame.new(at)
				if age < 0.03 then
					meteor.trail.Color = Kit.dim(HOT:Lerp(SUN, random:NextNumber()))
				end
			end
			shells(time)
			leaves(time)
			pillar(time)
		end,
	}
end
