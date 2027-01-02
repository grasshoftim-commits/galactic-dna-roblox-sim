--!strict
-- Halloween: a witch's kettle on a graveyard. Every rarity lights a pumpkin and wakes ghosts, and out of
-- the hill behind rises the king of the pumpkins. At the end he opens his mouth and the kettle boils over.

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
local GREEN, ORANGE = rgb(150, 255, 60), rgb(255, 150, 40)
local LIGHTS, GHOSTS = 12, 7

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	set.land(rgb(58, 82, 48), Enum.Material.SmoothPlastic)
	set.ridge(rgb(74, 54, 124), Enum.Material.SmoothPlastic)
	stand("show_floor_horror", 0, 0, 8)
	local kettle = stand("show_kettle", 0, 0, 10, 1, 8)
	local jaw, head = set.move("show_king_jaw"), set.move("show_king_top")
	local lights: { Props.Prop } = {}
	for index = 1, LIGHTS do
		-- From both sides towards the middle.
		local side = if index % 2 == 0 then 1 else -1
		local angle = side * (76 + math.ceil(index / 2) * 13)
		local at = Place.around(angle, 31 + index % 3 * 4)
		lights[index] =
			stand("show_jack", at.X, 0, at.Z, 1.1 + index % 3 * 0.35, -side * (20 + index * 2))
		lights[index].tint(nil)
	end
	stand("horror_mansion", 74, -3, 120, 0.72, -24)
	stand("horror_moon", -66, 66, 210, 0.42)
	stand("horror_tree", 52, 0, 42, 0.8, 20)
	stand("horror_tree", -56, 0, 50, 0.95, 200)
	stand("horror_church", -88, -2, 124, 0.6, 24)
	stand("horror_witchhut", -48, 0, 82, 0.62, 20)
	for index, x in { 24, 36, 47, -24, -37, -47 } do
		local z = 30 + index % 3 * 7
		stand(`horror_tomb{index % 3 + 1}`, x, 0, z, 0.72, x * 0.5 + index * 4)
	end
	for index = -4, 4 do
		if math.abs(index) > 1 then
			stand("horror_fence", index * 15, 0, 60 - math.abs(index) * 4, 1, 180 + index * 6)
		end
	end
	stand("horror_candles", 15, 0, -2, 1, 20)
	stand("horror_candles", -16, 0, -1, 1.2, 160)
	stand("horror_bones", -22, 0, 6, 1.6, 40)

	local brew = set.put(V(13, 1, 13), CFrame.new(0, G + 12, 10), Kit.BLACK)
	brew.Transparency = 1
	local steam = Fx.film(brew, Fx.JET, {
		Color = ColorSequence.new(GREEN, rgb(40, 120, 30)),
		Rate = 16 * set.thrift,
		Lifetime = NumberRange.new(0.8, 1.5),
		Speed = NumberRange.new(5, 11),
		SpreadAngle = Vector2.new(14, 14),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(3, 8),
		Transparency = Fx.keys({ { 0, 1 }, { 0.2, 0.5 }, { 1, 1 } }),
	})
	local fog = set.put(V(90, 1, 70), CFrame.new(0, G + 1, 24), Kit.BLACK)
	fog.Transparency = 1
	Fx.mist(fog, 20, rgb(150, 190, 130), 14 * set.thrift)
	local lamp = Kit.lamp(set.folder, V(0, 15, -10), rgb(190, 255, 150), 60, 1.3)
	local glow = Kit.lamp(set.folder, V(0, 26, 24), ORANGE, 60, 0)

	local ghosts: { Props.Prop } = {}
	for index = 1, GHOSTS do
		ghosts[index] = set.move("show_ghost", 0.8 + index % 3 * 0.2)
	end
	-- Two parts are one bat.
	local bats = set.swarm(44, function()
		return set.put(
			V(2.6, 0.25, 1.5),
			CFrame.new(0, -900, 0),
			rgb(40, 28, 56),
			Enum.Material.SmoothPlastic
		)
	end, function(index, time)
		local bat = math.ceil(index / 2)
		local side = if index % 2 == 0 then 1 else -1
		local angle = time * (0.7 + bat % 3 * 0.15) + bat * 2.4
		local wide = 30 + bat % 5 * 7
		local at = V(
			math.cos(angle) * wide,
			20 + bat % 6 * 4 + math.sin(time * 2 + bat) * 3,
			26 + math.sin(angle) * wide * 0.6
		)
		return CFrame.new(at)
			* CFrame.Angles(0, -angle, 0)
			* CFrame.Angles(0, 0, side * math.sin(time * 15 + bat) * 0.8)
			* CFrame.new(side * 1.3, 0, 0)
	end)
	local candy = set.spray(50, function(index)
		local color = if index % 3 == 0
			then GREEN
			elseif index % 3 == 1 then ORANGE
			else rgb(180, 90, 255)
		return set.put(
			Vector3.one * (0.9 + index % 3 * 0.4),
			CFrame.new(0, -900, 0),
			color,
			nil,
			Enum.PartType.Ball
		)
	end, V(0, G + 12, 10), 13, 30)

	local awake, woken = 0, 0
	local rise = 0
	return {
		bed = "lab",
		sky = rgb(30, 18, 52),
		heart = V(0, 19, 10),
		seat = function(time)
			return V(0, G + 15 + math.sin(time * 3) * 0.6, 10), 3
		end,
		mixing = Place.mixing(15),
		climb = Place.climbing(12),
		burst = {
			{ at = 0.55, look = V(0, 20, 30), far = 62, turn = 0.2, high = -14, lens = 62 },
			{
				at = 1,
				look = V(0, 15, 20),
				far = 44,
				turn = 0.05,
				high = -9,
				lens = 62,
				ease = "rush",
			},
			{ at = 1.25, look = V(0, 14, 10), far = 74, high = -10, lens = 76, ease = "brake" },
		},
		rung = function(_, color, power)
			woken = power
			awake = Place.wake(awake, power, LIGHTS, function(index)
				lights[index].tint(color)
			end)
			steam.Color = ColorSequence.new(color, color:Lerp(Kit.BLACK, 0.5))
			lamp.Color = color:Lerp(Kit.WHITE, 0.3)
			kettle.tint(color)
			Score.play("drop", 0.5, 1.2 - power * 0.4)
			Kit.burst(
				stage,
				V(0, G + 13, 10),
				math.round((5 + power * 9) * set.thrift),
				26,
				function(i)
					return Vector3.one * (0.7 + i % 3 * 0.4),
						if i % 2 == 0 then color else GREEN,
						nil
				end
			)
		end,
		boom = function()
			glow.Brightness = 2
			Score.play("roar", 1, 0.7)
			Score.play("stingTrait", 0.5, 0.7)
			Kit.wave(stage, V(0, G + 14, 10), GREEN, 110, 0.9)
		end,
		step = function(time, passed)
			-- The king looks over the hill, and comes out of it for strong results.
			local goal = woken * 0.45
			if time > clock.boom then
				goal = if set.big then 1 else 0.45
			elseif time > clock.last + 0.5 and set.big then
				goal = 0.75
			end
			rise += (goal - rise) * (1 - math.exp(-(if time > clock.boom then 9 else 3) * passed))
			local after = time - clock.boom
			local wide = if after > 0
				then math.min(Kit.overshoot(after / 0.45), 1.1) * 0.5 + math.sin(time * 1.6) * 0.05
				else 0.04 + math.abs(math.sin(time * 7)) * 0.1 * woken
			if not set.big and after > 0 then
				wide = 0.1
			end
			local place = CFrame.new(0, G - 26 + rise * 47, 54)
				* CFrame.Angles(0, math.sin(time * 0.8) * 0.06, 0)
			jaw.put(place)
			head.put(
				place * CFrame.new(0, 0, 17) * CFrame.Angles(wide, 0, 0) * CFrame.new(0, 0, -17)
			)
			for index, ghost in ghosts do
				local up = Kit.smooth((index - 1) / GHOSTS, index / GHOSTS, woken)
				local angle = time * 0.5 + index / GHOSTS * Place.TAU
				local at = V(
					math.cos(angle) * 27,
					G - 8 + up * (16 + index % 3 * 5),
					26 + math.sin(angle) * 11
				)
				ghost.put(
					CFrame.new(at + V(0, math.sin(time * 2 + index), 0))
						* CFrame.Angles(0, math.cos(angle) * 0.5, math.sin(time * 2 + index) * 0.2)
				)
			end
			bats(time)
			candy(time)
		end,
	}
end
