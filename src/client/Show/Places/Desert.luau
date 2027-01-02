--!strict
-- The gate of the sun: a ring with the signs of the pharaohs turns behind the DNA. Every rarity locks a
-- scarab on it, and when all are shut the gate opens into pure light.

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
local GOLD, SUN = rgb(255, 196, 70), rgb(255, 232, 150)
local LOCKS = 9
local MIDDLE = V(0, G + 21, 14)

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	set.land(rgb(232, 186, 112), Enum.Material.Sand)
	set.ridge(rgb(206, 138, 78), Enum.Material.SmoothPlastic)
	stand("show_floor_desert", 0, 0, 8)
	local gate = stand("show_sungate", 0, 0, 14)
	local ring = set.move("show_sunring")
	local locks: { { prop: Props.Prop, born: number? } } = {}
	for index = 1, LOCKS do
		locks[index] = { prop = set.move("show_scarab", 1) }
		locks[index].prop.tint(nil)
	end
	stand("desert_pyramid", 96, -4, 170, 1.5, 0)
	stand("desert_pyramid", -120, -4, 200, 1.9, 0)
	stand("desert_kings", 0, -3, 96, 1, 0)
	stand("desert_sphinx", 56, 0, 56, 0.72, -32)
	stand("desert_sphinx", -56, 0, 56, 0.72, 32)
	for index, x in { 27, -27, 41, -41 } do
		local z = if index <= 2 then 16 else -2
		stand("desert_obelisk", x, 0, z, 0.72, 0)
	end
	stand("desert_palm", 62, 0, 24, 1, 0)
	stand("desert_palm", -64, 0, 20, 1.1, 90)
	stand("desert_vase", 19, 0, 0, 1.4, 0)
	stand("desert_vase", -20, 0, 2, 1.6, 50)
	local fires: { Part } = {}
	for index, x in { 19, -19, 34, -34 } do
		local z = if index <= 2 then 20 else 8
		stand("desert_brazier", x, 0, z, 0.8, 0)
		fires[index] = set.put(V(3, 1, 3), CFrame.new(x, G + 10.5, z), Kit.BLACK)
		fires[index].Transparency = 1
		Fx.fire(fires[index], 5, 0.5 * set.thrift, false)
	end
	-- The surface inside the gate.
	local veil = set.put(
		V(0.6, 24, 24),
		CFrame.new(MIDDLE) * CFrame.Angles(0, math.pi / 2, 0),
		SUN,
		nil,
		Enum.PartType.Cylinder
	)
	veil.Transparency = 1
	local rays = Kit.rig(set.folder)
	for index = 1, 14 do
		local turn = CFrame.Angles(0, 0, index / 14 * Place.TAU)
		Kit.attach(rays, V(2.4 + index % 2 * 2, 70, 0.4), turn * CFrame.new(0, 46, 0), SUN)
	end
	Kit.fade(rays, 1)
	local sand = set.swarm(110, function(index)
		return set.put(
			V(0.5, 0.5, 1.6),
			CFrame.new(0, -900, 0),
			GOLD:Lerp(rgb(214, 150, 70), index % 4 / 4),
			if index % 3 == 0 then nil else Enum.Material.Sand
		)
	end, function(index, time)
		-- A whirl of sand that gets tighter, then it is blown away.
		local after = math.max(time - clock.boom, 0)
		local angle = index * 2.4 + time * (1.2 + set.power * 2.4)
		local wide = (20 + index % 7 * 3) * (1 - set.power * 0.35) + after * 26 % 60
		local y = G + (index * 3.3 + time * 6) % 34
		return CFrame.new(math.cos(angle) * wide, y, 14 + math.sin(angle) * wide * 0.7)
			* CFrame.Angles(0, -angle, 0)
	end)
	local coins = set.spray(56, function(index)
		local coin = set.put(
			V(0.5, 2.2, 2.2),
			CFrame.new(0, -900, 0),
			if index % 4 == 0 then SUN else GOLD,
			Enum.Material.Metal,
			Enum.PartType.Cylinder
		)
		coin.Reflectance = 0.15
		return coin
	end, MIDDLE, 15, 24)
	local lamp = Kit.lamp(set.folder, V(0, 18, -12), SUN, 60, 1)

	local awake, turn, speed = 0, 0, 0
	return {
		bed = "choir",
		sky = rgb(250, 158, 84),
		glow = 0.2,
		heart = V(0, 17.5, 12),
		seat = function(time)
			return MIDDLE + V(0, math.sin(time * 2) * 0.4, -1), 3.8
		end,
		mixing = Place.mixing(17),
		climb = {
			{
				at = 0.5,
				look = MIDDLE,
				far = 50,
				turn = 0.35,
				high = -12,
				lens = 60,
				ease = "flow",
			},
			{
				at = 1,
				look = MIDDLE,
				far = 44,
				turn = -0.3,
				high = -8,
				lens = 58,
				roll = -0.06,
				ease = "flow",
			},
		},
		burst = {
			{ at = 0.6, look = MIDDLE, far = 36, turn = 0, high = -4, lens = 60 },
			{ at = 1, look = MIDDLE, far = 21, high = 0, lens = 48, ease = "rush" },
			{ at = 1.25, look = V(0, 13, 8), far = 78, high = -11, lens = 74, ease = "brake" },
		},
		rung = function(_, color, power)
			awake = Place.wake(awake, power, LOCKS, function(index)
				locks[index].born = os.clock()
				locks[index].prop.tint(color)
			end)
			gate.tint(color:Lerp(GOLD, 0.3))
			lamp.Color = color:Lerp(SUN, 0.5)
			speed = 3.4 + power * 4 -- it is thrown on, and brakes until the next lock
			Score.play("clank", 0.8, 0.7 + power * 0.3)
			Score.play("sand", 0.3)
			veil.Color = Kit.dim(color:Lerp(SUN, 0.4))
			veil.Transparency = 0.8 - power * 0.4
		end,
		boom = function()
			Score.play("stingDesert", 0.9)
			Score.play("sand")
			veil.Color = Kit.dim(SUN)
			veil.Transparency = 0.05
			Kit.wave(stage, MIDDLE, SUN, 140, 0.9)
		end,
		step = function(time, passed)
			local after = time - clock.boom
			speed *= math.exp(-3 * passed)
			turn += passed * (speed + 0.25 + (if after > 0 then 0.5 else 0))
			ring.put(CFrame.new(MIDDLE) * CFrame.Angles(0, 0, turn))
			for index, lock in locks do
				local born = lock.born
				local share = if born then Kit.overshoot((os.clock() - born) / 0.3) else 0
				local angle = (index - (LOCKS + 1) / 2) / LOCKS * 5.1
				local far = 17.2 + (1 - share) * 9
				lock.prop.put(
					CFrame.new(MIDDLE + V(0, 0, -3.4))
						* CFrame.Angles(0, 0, angle)
						* CFrame.new(0, far, -(1 - share) * 6)
						* CFrame.Angles(0, (1 - share) * 5, 0)
				)
			end
			if after > 0 then
				veil.Transparency = 0.1 + math.sin(time * 3) * 0.05
				veil.Size = V(0.6, 24, 24) * (0.98 + math.sin(time * 4) * 0.015)
				rays.hub.CFrame = Kit.BASE
					* CFrame.new(MIDDLE + V(0, 0, 8))
					* CFrame.Angles(0, 0, time * 0.15)
				Kit.fade(rays, 0.35 + Kit.smooth(0, 2, after) * 0.4)
			end
			sand(time)
			coins(time)
		end,
	}
end
