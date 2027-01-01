--!strict
-- The frozen heart: the core freezes inside a block of ice. Every rarity cracks it further and lets
-- crystals shoot out of the ground. Then it bursts, and the pieces hang in the air like frozen time.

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
local COLD, SNOW = rgb(130, 240, 255), rgb(240, 250, 255)
local BLOCKS, SPIKES = 26, 12

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local stand = set.stand
	local HEART = V(0, 13, 10)
	set.land(rgb(214, 234, 250), Enum.Material.Snow)
	set.ridge(rgb(176, 208, 240), Enum.Material.SmoothPlastic)
	stand("show_floor_ice", 0, 0, 8)
	local throne = stand("show_icethrone", 0, 0, 10, 1, 20)
	local blocks: { { prop: Props.Prop, way: Vector3, turn: CFrame } } = {}
	for index = 1, BLOCKS do
		-- Spread evenly over a ball.
		local y = 1 - (index - 0.5) / BLOCKS * 2
		local flat, angle = math.sqrt(1 - y * y), index * 2.39996
		local way = V(math.cos(angle) * flat, y, math.sin(angle) * flat)
		blocks[index] = {
			prop = set.move(`show_iceblock{index % 3 + 1}`, 0.95),
			way = way,
			turn = CFrame.lookAt(Vector3.zero, way) * CFrame.Angles(-math.pi / 2, index, 0),
		}
	end
	local spikes: { { prop: Props.Prop, at: CFrame, born: number? } } = {}
	for index = 1, SPIKES do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (66 + math.ceil(index / 2) * 17), 29 + index % 3 * 6)
		spikes[index] = {
			prop = set.move("show_icespike", 0.9 + index % 4 * 0.25),
			at = CFrame.lookAt(at, V(0, G, 8)) * CFrame.Angles(0.22, 0, 0),
		}
	end
	stand("ice_mountain", 150, -14, 220, 0.75, 0)
	stand("ice_mountain", -160, -14, 210, 0.75, 120)
	stand("ice_spire", 0, -6, 200, 0.42, 0)
	stand("ice_spikes", 66, -2, 62, 0.8, 0)
	stand("ice_spikes", -70, -2, 66, 0.9, 90)
	stand("ice_tusks", 0, -2, 62, 1, 0)
	stand("ice_pine", 46, 0, 36, 1, 0)
	stand("ice_pine", -47, 0, 30, 1.1, 60)
	stand("ice_pine", -60, 0, 42, 0.9, 20)
	stand("ice_totem", 34, 0, 46, 0.8, -20)
	stand("ice_totem", -36, 0, 46, 0.8, 20)
	-- Northern lights.
	local aurora = set.swarm(36, function(index)
		local part = set.put(
			V(9, 46, 0.4),
			CFrame.new(0, -900, 0),
			rgb(70, 255, 190):Lerp(rgb(150, 110, 255), index % 12 / 12)
		)
		part.Transparency = 0.72
		return part
	end, function(index, time)
		local row = index % 3
		local x = (math.floor(index / 3) - 6) * 17
		local wave = math.sin(x * 0.03 + time * 0.5 + row) * 16
		return CFrame.new(
			x,
			88 + row * 15 + wave,
			190 + row * 18 + math.cos(x * 0.05 + time * 0.4) * 20
		) * CFrame.Angles(0.2, math.sin(x * 0.05 + time * 0.4) * 0.6, 0)
	end)
	local flakes = set.swarm(90, function(index)
		return set.put(Vector3.one * (0.25 + index % 3 * 0.15), CFrame.new(0, -900, 0), SNOW)
	end, function(index, time)
		-- After the burst the snow rises for a moment.
		local after = math.max(time - clock.boom, 0)
		local fall = time * (5 + index % 4 * 2) - Kit.smooth(0, 1.2, after) * 22
		return CFrame.new(
			(index * 13.7 % 110) - 55 + math.sin(time + index) * 2,
			G + 45 - (index * 5.1 + fall) % 46,
			(index * 7.9 % 90) - 34
		)
	end)
	local cold = set.put(V(70, 1, 60), CFrame.new(0, G + 1, 12), Kit.BLACK)
	cold.Transparency = 1
	Fx.mist(cold, 16, SNOW, 12 * set.thrift)
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), rgb(180, 230, 255), 60, 1.2)

	local awake = 0
	local hitAt = -10
	return {
		bed = "choir",
		sky = rgb(40, 84, 150),
		glow = 0.25,
		heart = V(0, 18, 10),
		seat = function()
			return HEART, 3
		end,
		mixing = Place.mixing(15, -1),
		climb = Place.climbing(13, -1),
		burst = {
			{ at = 0.5, look = HEART, far = 34, turn = -0.25, high = 2, lens = 60 },
			{ at = 1, look = HEART, far = 19, turn = -0.05, high = 0, lens = 46, ease = "rush" },
			{
				at = 1.2,
				look = V(0, 11, 6),
				far = 70,
				turn = 0.25,
				high = -8,
				lens = 76,
				ease = "brake",
			},
			{ at = 1.7, look = V(0, 8, 4), far = 58, turn = 0.1, high = -4, lens = 68 },
		},
		rung = function(_, color, power)
			hitAt = os.clock()
			awake = Place.wake(awake, power, SPIKES, function(index)
				spikes[index].born = os.clock()
				spikes[index].prop.tint(color)
			end)
			throne.tint(color)
			lamp.Color = color:Lerp(SNOW, 0.5)
			Score.play("crack", 0.6 + power * 0.4, 1.2 - power * 0.3)
			Score.play("ice", 0.35, 1 + power * 0.2)
			Kit.burst(stage, HEART, math.round((8 + power * 10) * set.thrift), 34, function(i)
				return V(0.5, 0.5, 1.8), if i % 2 == 0 then SNOW else COLD, Enum.Material.Ice
			end)
		end,
		boom = function()
			Score.play("glass")
			Score.play("ice", 1, 0.8)
			Kit.wave(stage, HEART, SNOW, 130, 0.9)
		end,
		step = function(time)
			local after = time - clock.boom
			local now = os.clock()
			local jolt = math.exp(-9 * (now - hitAt))
			-- The blocks gather when the core is born and close around it.
			local closed = if after > 0 then 1 else Kit.smooth(0.75, 1, set.stir)
			for index, block in blocks do
				local far = 4.6 + (1 - closed) * (18 + index % 4 * 4) + set.power * 1.5 + jolt * 1.2
				local spin = CFrame.Angles(0, time * (1 - closed) * 0.6, 0)
				local at = HEART
				if after > 0 then
					-- Out in a flash, then they hang there and turn slowly.
					far += (1 - math.exp(-6 * after)) * (20 + index % 5 * 5)
					at += V(0, 4, 10 * math.min(after * 4, 1))
					spin = CFrame.Angles(0, after * 0.12, 0)
				elseif time > clock.last then
					at += random:NextUnitVector() * 0.25
				end
				local way = spin * block.way
				if after > 0 and way.Z < 0 then
					way = V(way.X * 1.5, way.Y, way.Z * 0.3) -- none of them hides the creature
				end
				local place = at + way * far
				block.prop.put(
					CFrame.new(place.X, math.max(place.Y, G + 1), place.Z)
						* spin
						* block.turn
						* CFrame.Angles(0, if after > 0 then after * 0.5 else 0, 0)
				)
			end
			for index, spike in spikes do
				local born = spike.born
				local up = if born then Kit.overshoot((now - born) / 0.3) else -0.2
				if born or index == 1 then
					spike.prop.put(spike.at * CFrame.new(0, (up - 1) * 26, 0))
				end
			end
			aurora(time)
			flakes(time)
		end,
	}
end
