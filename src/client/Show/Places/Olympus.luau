--!strict
-- Olympus: two marble hands of a god rise out of the clouds and hold the core. Every rarity raises a
-- column with a holy fire. At the end the golden bolt strikes between the hands.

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
local GOLD, SKY = rgb(255, 214, 110), rgb(120, 200, 255)
local COLUMNS = 10

return function(set: Place.Set): Place.Scene
	local clock, stage = set.clock, set.stage
	local stand = set.stand
	local PALM = V(0, 7, 13)
	set.land(rgb(150, 178, 222), Enum.Material.Snow, -7)
	set.ridge(rgb(244, 246, 255), Enum.Material.SmoothPlastic, true)
	stand("show_floor_olympus", 0, 0, 8)
	local first, second = set.move("show_hand1", 0.85), set.move("show_hand2", 0.85)
	local bolt = set.move("show_zeusbolt")
	local columns: { { prop: Props.Prop, at: Vector3, fire: Part, flames: { ParticleEmitter }, born: number? } } =
		{}
	for index = 1, COLUMNS do
		local side = if index % 2 == 0 then 1 else -1
		local at = Place.around(side * (62 + math.ceil(index / 2) * 21), 38)
		local hearth = set.put(V(3, 1, 3), CFrame.new(0, -900, 0), Kit.BLACK)
		hearth.Transparency = 1
		Fx.fire(hearth, 5, 0.4 * set.thrift, false)
		local flames: { ParticleEmitter } = {}
		for _, child in hearth:GetChildren() do
			if child:IsA("ParticleEmitter") then
				child.Enabled = false
				table.insert(flames, child)
			end
		end
		columns[index] = {
			prop = set.move("olympus_column", 0.8 + index % 3 * 0.1),
			at = at,
			fire = hearth,
			flames = flames,
		}
	end
	stand("olympus_temple", 0, -3, 190, 0.85, 0)
	stand("olympus_atlas", 62, -2, 62, 1, -24)
	stand("olympus_atlas", -62, -2, 62, 1, 24)
	stand("olympus_island", 98, 40, 130, 0.8, 0)
	stand("olympus_island", -108, 52, 150, 0.9, 70)
	stand("olympus_crag2", 150, -20, 190, 1, 0)
	stand("olympus_crag2", -156, -20, 190, 1.1, 90)
	stand("olympus_tree", 50, 0, 22, 0.8, 0)
	stand("olympus_tree", -52, 0, 20, 0.9, 60)
	stand("olympus_urn", 20, 0, -4, 1.1, 0)
	stand("olympus_urn", -21, 0, -3, 1.2, 40)
	for index = 1, 18 do
		local angle = index / 18 * 360
		local at = Place.around(angle, 58 + index % 4 * 12)
		if at.Z > -36 then
			stand(
				`olympus_cloud{index % 2 + 1}`,
				at.X,
				-3 + index % 3,
				at.Z,
				1.3 + index % 3 * 0.5,
				index * 47
			)
		end
	end
	local feathers = set.swarm(50, function(index)
		return set.put(
			V(0.3, 0.1, 1.4),
			CFrame.new(0, -900, 0),
			if index % 3 == 0 then GOLD else Kit.WHITE
		)
	end, function(index, time)
		local y = (index * 6.1 - time * (2 + index % 3)) % 44
		return CFrame.new(
			(index * 19.1 % 100) - 50 + math.sin(time + index) * 5,
			G + y,
			(index * 11.3 % 70) - 20
		) * CFrame.Angles(math.sin(time * 2 + index) * 0.8, time + index, 0)
	end)
	local laurels = set.spray(60, function(index)
		return set.put(V(0.5, 0.5, 2), CFrame.new(0, -900, 0), if index % 2 == 0 then GOLD else SKY)
	end, PALM, 16, 30)
	local pillar = set.pillar(V(0, 20, 14))
	local lamp = Kit.lamp(set.folder, V(0, 20, -12), rgb(255, 240, 200), 60, 2)

	local awake = 0
	return {
		bed = "choir",
		sky = rgb(120, 180, 245),
		glow = 0.2,
		heart = V(0, 19, 11),
		seat = function(time)
			return PALM + V(0, 7 + math.sin(time * 2) * 0.5, 0), 3.6
		end,
		mixing = Place.mixing(15, -1),
		climb = Place.climbing(13, -1),
		burst = {
			{ at = 0.5, look = V(0, 18, 11), far = 46, turn = -0.35, high = -14, lens = 62 },
			{
				at = 1,
				look = V(0, 16, 11),
				far = 34,
				turn = -0.1,
				high = -12,
				lens = 60,
				ease = "rush",
			},
			{ at = 1.25, look = V(0, 15, 8), far = 78, high = -12, lens = 76, ease = "brake" },
		},
		rung = function(_, color, power)
			awake = Place.wake(awake, power, COLUMNS, function(index)
				local column = columns[index]
				column.born = os.clock()
				for _, flame in column.flames do
					flame.Enabled = true
				end
			end)
			first.tint(color)
			second.tint(color)
			lamp.Color = color:Lerp(Kit.WHITE, 0.5)
			Score.play("bell", 0.6, 0.6 + power * 0.4)
			Kit.wave(stage, PALM, color, 30 + power * 30, 0.5)
		end,
		boom = function()
			Score.play("thunder")
			for _ = 1, 4 do
				set.bolt(V(set.random:NextNumber(-60, 60), 90, 60), PALM, GOLD, 1.6)
			end
			Kit.wave(stage, PALM, GOLD, 140, 0.9)
		end,
		step = function(time)
			local after = time - clock.boom
			local now = os.clock()
			-- The hands come up during the mixing, close around the core and open at the end.
			local up = Kit.smooth(0.35, 0.95, set.stir)
			local grip = Kit.smooth(0.8, 1, set.stir) * (1 + set.power * 0.3)
			local apart = 5 - grip * 3.4
			if after > 0 then
				apart = 1.6 + math.min(Kit.overshoot(after / 0.5), 1.1) * 15
			elseif time > clock.last + 0.3 then
				apart += math.sin(now * 38) * 0.2
			end
			for index, hand in { first, second } do
				local side = if index == 1 then 1 else -1
				hand.put(
					CFrame.new(
						side * apart,
						PALM.Y - 4 - (1 - up) * 34 + math.sin(time * 1.4) * 0.5,
						PALM.Z
					)
						* CFrame.Angles(
							0,
							0,
							side * (0.12 - grip * 0.18 - (if after > 0 then 0.35 else 0))
						)
				)
			end
			-- It strikes from above and stays behind the creature.
			local fall = math.clamp((after + 0.16) / 0.16, 0, 1) ^ 2
			bolt.put(
				if fall > 0 and set.big
					then CFrame.new(0, G + 4 + (1 - fall) * 130, 20) * CFrame.Angles(
						0,
						math.sin(time) * 0.15,
						0
					)
					else CFrame.new(0, -900, 0)
			)
			for _, column in columns do
				local born = column.born
				if born then
					local high = (Kit.overshoot((now - born) / 0.4) - 1) * 30
					column.prop.put(CFrame.new(column.at + V(0, high, 0)))
					column.fire.CFrame = Kit.BASE * CFrame.new(column.at + V(0, high + 25, 0))
				end
			end
			feathers(time)
			laurels(time)
			pillar(time)
		end,
	}
end
