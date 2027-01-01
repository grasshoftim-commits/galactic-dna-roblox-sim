--!strict
-- The vault: the core flies into the lock of a giant round safe door. Every rarity pulls back one of
-- its bolts, then the door flies open and gold pours out.

local Finale = require(script.Parent.Parent.Finale)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local TAU = math.pi * 2
local G = Finale.GROUND
local METAL, MARBLE = Enum.Material.Metal, Enum.Material.Marble
local TUBE = Enum.PartType.Cylinder
local AHEAD = CFrame.Angles(0, math.pi / 2, 0) -- turns a cylinder towards the camera

local RADIUS = 17
local MIDDLE = V(0, G + RADIUS + 2, 33)
local OPEN = math.rad(-118)

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local STEEL, DARK, PALE = rgb(92, 104, 134), rgb(44, 48, 72), rgb(168, 180, 206)
local GOLD, LIGHT = rgb(226, 150, 26), rgb(255, 204, 84)

return function(set: Finale.Set): Finale.Scene
	local clock, core, stage, random = set.clock, set.core, set.stage, set.random
	local put = set.put

	-- The hall: a floor of plates, a wall with a round hole, shelves full of gold.
	for x = -4, 4 do
		for z = -3, 3 do
			local color = if (x + z) % 2 == 0 then rgb(58, 50, 92) else rgb(40, 36, 70)
			put(V(13.7, 2, 13.7), CFrame.new(x * 14, G - 1, z * 14 - 6), color, MARBLE)
		end
	end
	for _, side in { -1, 1 } do
		put(V(70, 90, 4), CFrame.new(side * 54, G + 30, 38), DARK, METAL)
		put(V(3, 70, 120), CFrame.new(side * 62, G + 30, 0), DARK, METAL)
		put(V(1, 1, 120), CFrame.new(side * 60, G + 22, 0), set.color)
		for column = 0, 2 do
			local at = CFrame.new(side * 46, G, 26 - column * 22)
			put(V(5, 50, 5), at * CFrame.new(0, 25, 0), STEEL, METAL)
			put(V(7, 2, 7), at * CFrame.new(0, 1, 0), GOLD, METAL)
			put(V(5.3, 1, 5.3), at * CFrame.new(0, 14, 0), LIGHT)
		end
		-- Stacks of bars beside the door.
		for bar = 0, 23 do
			local level = math.floor(bar / 6)
			local place = CFrame.new(
				side * (30 + bar % 3 * 3.4 + level * 0.5),
				G + 0.8 + level * 1.6,
				20 - math.floor(bar % 6 / 3) * 6
			)
			put(V(3, 1.5, 5.6), place, GOLD:Lerp(LIGHT, bar % 2 * 0.4), METAL).Reflectance = 0.15
		end
	end
	put(V(80, 40, 4), CFrame.new(0, MIDDLE.Y + RADIUS + 19, 38), DARK, METAL)
	put(V(80, 4, 4), CFrame.new(0, G, 38), DARK, METAL)
	for index = 1, 28 do
		local angle = index / 28 * TAU
		local place = CFrame.new(MIDDLE + V(0, 0, 2))
			* CFrame.Angles(0, 0, angle)
			* CFrame.new(0, RADIUS + 4.2, 0)
		put(V(5, 8, 6), place, if index % 2 == 0 then STEEL else STEEL:Lerp(DARK, 0.4), METAL)
	end
	-- What is inside.
	put(V(60, 60, 1), CFrame.new(MIDDLE + V(0, 0, 45)), rgb(190, 104, 20))
	for _ = 1, 46 do
		local far = random:NextNumber(0, 1)
		local size = random:NextNumber(2, 6)
		local at = V(
			random:NextNumber(-14, 14),
			G + 1 + (1 - math.abs(far - 0.6)) * random:NextNumber(0, 9),
			40 + far * 30
		)
		local turn = CFrame.Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
		put(V(size, size * 0.6, size), CFrame.new(at) * turn, GOLD, METAL).Reflectance = 0.2
	end
	local lamp = Kit.lamp(set.folder, MIDDLE + V(0, 0, -14), LIGHT, 60, 1)

	-- The door hangs on its right side.
	local hinge = CFrame.new(MIDDLE + V(RADIUS, 0, 0))
	local door, wheel = Kit.rig(set.folder), Kit.rig(set.folder)
	local center = CFrame.new(-RADIUS, 0, 0)
	for _, layer in
		{
			{ 5, RADIUS, 0, STEEL },
			{ 1, RADIUS * 0.86, -2.8, PALE },
			{ 1.4, RADIUS * 0.62, -3.2, DARK },
			{ 1.4, RADIUS * 0.4, -3.8, STEEL },
		} :: { { any } }
	do
		local size = V(layer[1], layer[2] * 2, layer[2] * 2)
		local place = center * CFrame.new(0, 0, layer[3]) * AHEAD
		Kit.solid(door, size, place, layer[4], METAL, TUBE).Reflectance = 0.08
	end
	for spoke = 1, 6 do
		local turn = CFrame.Angles(0, 0, spoke / 6 * TAU)
		Kit.solid(wheel, V(1.2, 8, 1.2), turn * CFrame.new(0, 6, 0), GOLD, METAL).Reflectance = 0.2
		Kit.solid(wheel, V(2.2, 2.2, 2.2), turn * CFrame.new(0, 10.4, 0), LIGHT, METAL)
		local rim = turn * CFrame.Angles(0, 0, TAU / 12) * CFrame.new(0, 8.2, 0)
		Kit.solid(wheel, V(8.8, 1.2, 1.2), rim, GOLD, METAL)
	end
	local count = #set.colors
	local bolts: { { weld: Weld, turn: CFrame, lamp: Part } } = {}
	for index = 1, count do
		local turn = CFrame.Angles(0, 0, -(index - 1) / count * TAU)
		local bolt = Kit.solid(door, V(3, 9, 3), center, PALE, METAL)
		local light = Kit.solid(
			door,
			V(3.4, 1.6, 1),
			center * turn * CFrame.new(0, RADIUS * 0.74, -3.8),
			rgb(30, 30, 46),
			Enum.Material.SmoothPlastic
		)
		bolts[index] =
			{ weld = bolt:FindFirstChildOfClass("Weld") :: Weld, turn = turn, lamp = light }
	end

	local coins = set.swarm(80, function(index)
		local coin = put(V(0.5, 2.6, 2.6), CFrame.new(0, -500, 0), GOLD, METAL, TUBE)
		coin.Color = if index % 4 == 0 then set.color else GOLD:Lerp(LIGHT, index % 3 * 0.4)
		coin.Reflectance = 0.15
		return coin
	end, function(index, time)
		local since = time - clock.boom - index * 0.012
		if since < 0 then
			return CFrame.new(0, -500, 0)
		end
		local life = 2.2
		local age, lap = since % life, math.floor(since / life)
		local angle = (index * 2.399 + lap) % TAU
		local wide = 6 + index * 7 % 17
		local at = V(
			math.cos(angle) * wide * age * 1.3,
			MIDDLE.Y - 4 + (13 + index % 7 * 2) * age - 17 * age * age,
			40 - (17 + index % 5 * 4) * age
		)
		return CFrame.new(at.X, math.max(at.Y, G + 0.3), at.Z)
			* CFrame.Angles(age * 7 + index, age * 5, index)
	end)

	local unlocked, spin = 0, 0
	local unlockedAt: { number } = {}
	local lights = core.step
	return {
		bed = "lab",
		sky = rgb(12, 10, 26),
		shots = {
			{ at = 0, look = V(0, 5, 10), far = 46, high = 2, lens = 62 },
			{ at = clock.intro - 0.1, look = MIDDLE, far = 47, turn = -0.3, high = -7, lens = 58 },
			{
				at = clock.last,
				look = MIDDLE,
				far = 36,
				turn = 0.35,
				high = -3,
				lens = 56,
				roll = 0.08,
				ease = "flow",
			},
			{ at = clock.boom - 0.12, look = MIDDLE, far = 22, high = 0, lens = 44, ease = "rush" },
			{
				at = clock.boom + 0.2,
				look = V(0, 8, 20),
				far = 64,
				high = -4,
				lens = 74,
				ease = "brake",
			},
			{ at = clock.seconds, look = V(0, 3, 0), far = 46, high = 1, lens = 60 },
		},
		rung = function(index, color, power)
			unlocked = index
			unlockedAt[index] = os.clock()
			local light = bolts[index].lamp
			light.Material, light.Color = Enum.Material.Neon, Kit.dim(color)
			lamp.Color = color
			Score.play("clank", 0.7, 0.8 + power * 0.4)
			local at = MIDDLE + (bolts[index].turn * V(0, RADIUS, 0)) + V(0, 0, -4)
			Kit.burst(stage, at, math.round(9 * set.thrift), 22, function(i)
				return V(0.3, 0.3, 1.4), if i % 2 == 0 then color else LIGHT, nil
			end)
		end,
		boom = function()
			core.burst()
			lamp.Color = LIGHT
			lamp.Brightness = 1.1
			Score.play("clank", 1, 0.5)
			Kit.burst(stage, MIDDLE, math.round(36 * set.thrift), 60, function(i)
				return V(1, 1, 2.4), if i % 3 == 0 then set.color else LIGHT, nil
			end)
		end,
		step = function(time, passed)
			local since = time - clock.boom
			local swing = if since > 0 then Kit.overshoot(since / 0.75) * OPEN else 0
			if since < 0 and time > clock.last + 0.3 then
				swing = math.noise(time * 30) * 0.02 -- it can hardly be held
			end
			local leaf = hinge * CFrame.Angles(0, swing, 0)
			door.hub.CFrame = Kit.BASE * leaf
			spin += passed * (0.4 + unlocked / count * 7)
			wheel.hub.CFrame = Kit.BASE
				* leaf
				* center
				* CFrame.new(0, 0, -5.4)
				* CFrame.Angles(0, 0, spin)
			for index, bolt in bolts do
				local at = unlockedAt[index]
				local pulled = if at then Kit.overshoot((os.clock() - at) / 0.25) else 0
				bolt.weld.C0 = center * bolt.turn * CFrame.new(0, RADIUS + 1.5 - pulled * 5.5, -1)
			end
			coins(time)
			if since < 0 then
				local way = math.clamp(time / (clock.intro - 0.1), 0, 1) ^ 2
				local goal = MIDDLE + V(0, 0, -6.6)
				lights(V(0, 2, -32):Lerp(goal, way), 1.6 + way * 2.2 + unlocked / count * 0.8)
			end
		end,
	}
end
