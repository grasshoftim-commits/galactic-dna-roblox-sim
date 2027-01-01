--!strict
-- The eye of the shadow: a giant eye sleeps behind the core. Every rarity lifts its lids a little and lets
-- a tentacle grow out of the dark. When it is wide open the creature breaks out of its pupil.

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
local VIOLET, PINK = rgb(178, 90, 255), rgb(255, 140, 250)
local ARMS = 8
local EYE = V(0, G + 25, 34)

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	set.land(rgb(58, 34, 100), Enum.Material.SmoothPlastic)
	set.ridge(rgb(70, 44, 120), Enum.Material.SmoothPlastic)
	stand("show_floor_shadow", 0, 0, 8)
	local upper, lower, ball =
		set.move("show_lid1"), set.move("show_lid2"), set.move("show_eyeball")
	local arms: { { prop: Props.Prop, at: CFrame, born: number? } } = {}
	for index = 1, ARMS do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (58 + math.ceil(index / 2) * 24), 36 + index % 3 * 3)
		arms[index] = {
			prop = set.move("show_tentacle", 0.8 + index % 3 * 0.2),
			at = CFrame.new(at) * CFrame.Angles(0, if side > 0 then 0 else math.pi, 0),
		}
	end
	stand("shadow_claw", 96, -6, 120, 0.8, 0)
	stand("shadow_claw", -98, -6, 124, 0.9, 180)
	stand("shadow_fang", 64, -3, 70, 0.8, 0)
	stand("shadow_fang", -66, -3, 72, 0.8, 180)
	stand("shadow_tower2", 130, -6, 190, 0.7, 0)
	stand("shadow_tower1", -136, -6, 190, 0.9, 0)
	stand("shadow_moon", 0, 84, 240, 0.5, 0)
	stand("shadow_crystals", 48, 0, 26, 0.6, 0)
	stand("shadow_crystals", -50, 0, 24, 0.6, 90)
	stand("shadow_runestone", 24, 0, 0, 1, -30)
	stand("shadow_runestone", -25, 0, 0, 1, 30)
	stand("shadow_tree", 60, 0, 44, 0.9, 0)
	stand("shadow_tree", -62, 0, 46, 0.9, 120)
	local isles =
		{ stand("shadow_isle", 74, 34, 96, 0.5, 0), stand("shadow_isle", -78, 44, 104, 0.6, 50) }
	for _, isle in isles do
		isle.tint(VIOLET)
	end

	-- Dark pieces that are drawn into the eye.
	local motes = set.swarm(80, function(index)
		return set.put(
			V(0.6, 0.6, 2.2),
			CFrame.new(0, -900, 0),
			if index % 3 == 0 then PINK elseif index % 3 == 1 then VIOLET else rgb(70, 40, 120)
		)
	end, function(index, time)
		local life = 3
		local age = ((time * (0.6 + set.power) + index * 0.377) % life) / life
		if time > clock.boom then
			age = 1 - age -- and blown out of it again
		end
		local angle = index * 2.4 + age * 5
		local wide = (1 - age) * 46 + 3
		local at = V(
			math.cos(angle) * wide,
			math.max(EYE.Y + math.sin(angle) * wide, G + 1),
			EYE.Z - 18 - (1 - age) * 16
		)
		return CFrame.lookAt(at, V(0, EYE.Y, EYE.Z - 18))
	end)
	local waves: { Kit.Rig } = {}
	for index = 1, 3 do
		local rig = Kit.rig(set.folder)
		Kit.ring(rig, Kit.UPRIGHT, 10, 0.9, { VIOLET, PINK }, 30)
		Kit.fade(rig, 1)
		waves[index] = rig
	end
	local dark = set.put(V(80, 1, 60), CFrame.new(0, G + 1, 16), Kit.BLACK)
	dark.Transparency = 1
	Fx.mist(dark, 20, rgb(120, 70, 190), 14 * set.thrift)
	local lamp = Kit.lamp(set.folder, V(0, 18, -10), rgb(200, 150, 255), 60, 1.8)

	local awake, lifted = 0, 0
	return {
		bed = "choir",
		sky = rgb(24, 12, 46),
		heart = V(0, 16, 8),
		seat = function(time)
			return V(0, 15 + math.sin(time * 2) * 0.6, 10), 3
		end,
		mixing = Place.mixing(16, -1),
		climb = {
			{
				at = 0.5,
				look = V(0, 18, 20),
				far = 56,
				turn = -0.35,
				high = -8,
				lens = 62,
				ease = "flow",
			},
			{
				at = 1,
				look = V(0, 20, 24),
				far = 50,
				turn = 0.3,
				high = -8,
				lens = 60,
				roll = 0.08,
				ease = "flow",
			},
		},
		burst = {
			{ at = 0.5, look = EYE, far = 56, turn = 0.05, high = 0, lens = 58 },
			{ at = 1, look = EYE, far = 30, high = 0, lens = 44, ease = "rush" },
			{ at = 1.25, look = V(0, 15, 10), far = 80, high = -12, lens = 74, ease = "brake" },
		},
		rung = function(_, color, power)
			awake = Place.wake(awake, power, ARMS, function(index)
				arms[index].born = os.clock()
				arms[index].prop.tint(color)
			end)
			ball.tint(color)
			lamp.Color = color:Lerp(VIOLET, 0.4)
			Score.play("beat", 1, 0.8)
			Score.play("suck", 0.3, 0.8 + power * 0.3)
		end,
		boom = function()
			Score.play("roar", 0.9, 0.55)
			Kit.wave(stage, EYE + V(0, 0, -16), set.color, 130, 0.9)
			for index = 1, 5 do
				local angle = index * 1.26
				set.bolt(
					EYE + V(0, 0, -17),
					EYE + V(math.cos(angle) * 50, math.sin(angle) * 26, -10),
					VIOLET,
					1.2
				)
			end
		end,
		step = function(time, passed)
			local after = time - clock.boom
			local goal = 0.04 + set.stir * 0.1 + set.power * 0.5
			if after > 0 then
				goal = if set.big then 1.15 else 0.8
			elseif time > clock.last + 0.35 then
				goal = 0.02 -- shut once more, and then
			end
			lifted += (goal - lifted) * (1 - math.exp(-(if after > 0 then 16 else 9) * passed))
			-- Now and then it blinks.
			local blink = if after > 1.5 and time % 3.4 < 0.16 then 0.25 else 1
			local wide = lifted * blink
			local place = CFrame.new(EYE)
			upper.put(place * CFrame.Angles(wide * 0.95, 0, 0))
			lower.put(place * CFrame.Angles(-wide * 0.62, 0, 0))
			-- It looks around, and then right at you.
			local calm = if after > 0 then 0.25 else 1
			ball.put(
				place
					* CFrame.Angles(
						math.sin(time * 1.1) * 0.12 * calm,
						math.sin(time * 0.8) * 0.3 * calm,
						0
					)
			)
			for index, arm in arms do
				local born = arm.born
				if born then
					local up = Kit.overshoot((os.clock() - born) / 0.5)
					arm.prop.put(
						arm.at
							* CFrame.new(0, (up - 1) * 38, 0)
							* CFrame.Angles(
								0,
								math.sin(time * 0.9 + index) * 0.4,
								math.sin(time * 1.4 + index) * 0.12
							)
					)
				end
			end
			if after > 0 then
				for index, wave in waves do
					local age = (after + index * 0.6) % 1.8 / 1.8
					wave.hub.CFrame = Kit.BASE
						* CFrame.new(EYE.X, EYE.Y - age * 10, EYE.Z - 19 - age * 12)
					for part, piece in wave.parts do
						local angle = part / #wave.parts * Place.TAU
						local weld = piece:FindFirstChildOfClass("Weld")
						if weld then
							weld.C0 = CFrame.Angles(0, 0, angle) * CFrame.new(0, 8 + age * 30, 0)
						end
						piece.Transparency = 0.3 + age * 0.7
					end
				end
			end
			motes(time)
		end,
	}
end
