--!strict
-- The reactor: rings of coils turn around the DNA. With every rarity another tesla tower throws its
-- lightning into the core, the rings get faster, and at the end a storm breaks loose.

local Kit = require(script.Parent.Parent.Kit)
local Place = require(script.Parent.Parent.Place)
local Props = require(script.Parent.Parent.Props)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local G = Place.GROUND

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local CYAN, YELLOW = rgb(60, 235, 255), rgb(255, 226, 80)
local TOWERS = 8

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local stand = set.stand
	set.land(rgb(30, 38, 74), Enum.Material.DiamondPlate)
	set.ridge(rgb(44, 48, 110), Enum.Material.SmoothPlastic)
	stand("show_floor_electro", 0, 0, 8)
	local reactor = stand("show_reactor", 0, 0, 10, 1.1)
	local inner, outer = set.move("show_gyro1"), set.move("show_gyro2")
	local towers: { { prop: Props.Prop, top: Vector3 } } = {}
	for index = 1, TOWERS do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (62 + math.ceil(index / 2) * 27), 37)
		local scale = 1 + index % 3 * 0.16
		local prop = stand("show_tesla", at.X, 0, at.Z, scale, index * 50)
		prop.tint(nil)
		towers[index] = { prop = prop, top = at + V(0, 23 * scale, 0) }
	end
	stand("electro_giant", 0, -14, 190, 0.52, 0)
	stand("electro_tower", 84, -2, 110, 0.8, 20)
	stand("electro_tower", -88, -2, 116, 0.8, -20)
	stand("electro_city1", 140, -10, 170, 0.7, 10)
	stand("electro_city2", -142, -10, 166, 0.7, 0)
	stand("electro_globe", 58, 0, 66, 0.5, 0)
	stand("electro_battery", -52, 0, 30, 0.9, -30)
	stand("electro_battery", 54, 0, 26, 0.9, 30)
	stand("electro_crystal", 24, 0, -4, 0.9, 10)
	stand("electro_crystal", -25, 0, -2, 1, 100)

	local rails = set.swarm(40, function(index)
		return set.put(
			V(0.5, 0.5, 5),
			CFrame.new(0, -900, 0),
			if index % 4 == 0 then YELLOW else CYAN
		)
	end, function(index, time)
		-- Current that runs around the floor.
		local angle = index / 40 * Place.TAU + time * (0.6 + set.power * 2)
		local wide = 46 + index % 2 * 3
		return CFrame.new(math.cos(angle) * wide, G + 0.8, 8 + math.sin(angle) * wide)
			* CFrame.Angles(0, -angle, 0)
	end)
	local sparks = set.spray(60, function(index)
		return set.put(
			V(0.4, 0.4, 2.6),
			CFrame.new(0, -900, 0),
			if index % 2 == 0 then CYAN else YELLOW
		)
	end, V(0, G + 12, 10), 17, 34)
	local pillar = set.pillar(V(0, 20, 12))
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), rgb(150, 220, 255), 60, 1.4)

	local awake, turn, nextBolt = 0, 0, 0
	local tint = CYAN
	return {
		bed = "lab",
		sky = rgb(14, 20, 58),
		heart = V(0, 17, 10),
		seat = function()
			return V(0, 13, 10), 3.6
		end,
		mixing = Place.mixing(15),
		climb = Place.climbing(13),
		burst = {
			{ at = 0.5, look = V(0, 13, 10), far = 40, turn = -0.2, high = -6, lens = 64 },
			{
				at = 1,
				look = V(0, 13, 10),
				far = 20,
				turn = 0.1,
				high = -3,
				lens = 44,
				ease = "rush",
			},
			{ at = 1.25, look = V(0, 14, 8), far = 76, high = -12, lens = 76, ease = "brake" },
		},
		rung = function(_, color, power)
			tint = color
			awake = Place.wake(awake, power, TOWERS, function(index)
				local tower = towers[index]
				tower.prop.tint(color)
				set.bolt(tower.top, V(0, 13, 10), color, 1)
			end)
			lamp.Color = color:Lerp(Kit.WHITE, 0.3)
			reactor.tint(color)
			inner.tint(color)
			outer.tint(color)
			Score.play("zap", 0.6 + power * 0.4, 0.9 + power * 0.3)
			Kit.wave(stage, V(0, 13, 10), color, 30 + power * 30, 0.4)
		end,
		boom = function()
			Score.play("thunder")
			for _, tower in towers do
				set.bolt(tower.top, V(0, 13, 10), Kit.WHITE, 1.8)
			end
		end,
		step = function(time, passed)
			local after = time - clock.boom
			local speed = 0.9 + set.stir * 1.4 + set.power * 5
			if after > 0 then
				speed = 1.2 + 8 * math.exp(-2 * after)
			end
			turn += passed * speed
			-- In the end both stand upright like a gate behind the creature.
			local gate = if after > 0 then math.min(Kit.overshoot(after / 0.6), 1) else 0
			local middle = CFrame.new(0, 13 + gate * 3, 10 + gate * 10)
			local loose1 = CFrame.Angles(turn, 0, 0) * CFrame.Angles(0, turn * 0.4, 0)
			local loose2 = CFrame.Angles(0, 0, -turn * 0.8) * CFrame.Angles(0.5, 0, 0)
			inner.put(middle * loose1:Lerp(Kit.UPRIGHT * CFrame.Angles(0, turn * 0.3, 0), gate))
			outer.put(middle * loose2:Lerp(Kit.UPRIGHT * CFrame.Angles(0, -turn * 0.3, 0), gate))
			if time >= nextBolt then
				nextBolt = time + random:NextNumber(0.05, 0.3) / (0.4 + set.stir * 0.5 + set.power)
				local a = towers[random:NextInteger(1, TOWERS)]
				local goal = if after > 0 or random:NextNumber() < 0.4
					then towers[random:NextInteger(1, TOWERS)].top
					else V(0, 13, 10)
				if a.top ~= goal then
					set.bolt(a.top, goal, if random:NextNumber() < 0.5 then tint else CYAN, 0.5)
				end
			end
			rails(time)
			sparks(time)
			pillar(time)
		end,
	}
end
