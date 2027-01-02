--!strict
-- The forge: the DNA melts above an anvil. Two giant hammers beat the core on an anvil, one blow for every rarity, each hotter than
-- the one before. At the last one both strike together, and the anvil breaks.

local Place = require(script.Parent.Parent.Place)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local TAU = math.pi * 2
local G = Place.GROUND
local METAL, LAVA = Enum.Material.Metal, Enum.Material.CrackedLava
local SLATE = Enum.Material.Slate
local TUBE = Enum.PartType.Cylinder

local TOP = G + 7 -- of the anvil
local ARM = 33
local STRIKE = 0.15 -- seconds that a hammer falls
local RAISED = 0.95 -- radians

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local IRON, STEEL, COAL = rgb(92, 84, 108), rgb(150, 156, 178), rgb(70, 52, 62)
local HOT, GLOW = rgb(255, 92, 16), rgb(255, 190, 60)

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local put = set.put
	local tinted: { Part } = {}

	for x = -4, 4 do
		for z = -3, 2 do
			local color = COAL:Lerp(IRON, random:NextNumber(0, 0.5))
			put(V(13.2, 2, 13.2), CFrame.new(x * 14, G - 1, z * 14), color, METAL)
		end
	end
	put(V(130, 1, 90), CFrame.new(0, G - 1.6, -4), HOT) -- shines through the gaps
	put(V(170, 90, 4), CFrame.new(0, G + 40, 46), COAL, SLATE)
	-- Falls of molten metal, each into its own basin.
	local falls = { -48, -22, 22, 48 }
	for _, x in falls do
		put(V(7, 60, 1.5), CFrame.new(x, G + 30, 42), HOT, LAVA)
		put(V(11, 3, 9), CFrame.new(x, G + 1.5, 38), IRON, METAL)
		put(V(9, 0.4, 7), CFrame.new(x, G + 3.1, 38), GLOW)
		put(V(12, 5, 6), CFrame.new(x, G + 56, 41), IRON, METAL)
	end
	local drops = set.swarm(36, function(index)
		return put(V(1.4, 5, 1), CFrame.new(0, -500, 0), if index % 2 == 0 then GLOW else HOT)
	end, function(index, time)
		local x = falls[index % #falls + 1] + (index * 1.7 % 5 - 2.5)
		return CFrame.new(x, G + 56 - (time * 30 + index * 11.3) % 54, 40.8)
	end)
	for _, side in { -1, 1 } do
		put(V(4, 90, 110), CFrame.new(side * 66, G + 40, 0), COAL, SLATE)
		for level = 1, 3 do
			put(V(1, 1.6, 90), CFrame.new(side * 63.5, G + level * 14, 0), HOT)
		end
		Kit.lamp(set.folder, V(side * 40, G + 16, 4), GLOW, 50, 1.2)
		local hearth = put(V(9, 2, 5), CFrame.new(side * 35, G + 3, 24), HOT, LAVA)
		put(V(14, 3, 10), CFrame.new(side * 35, G + 1, 24), IRON, METAL)
		Fx.fire(hearth, 9, 0.7 * set.thrift, false)
	end
	-- Gears in the wall.
	local gears: { { rig: Kit.Rig, at: CFrame, speed: number } } = {}
	for index, entry in
		{
			{ 0, 27, 13 },
			{ 19, 38, 8.5 },
			{ -20, 37, 9 },
		}
	do
		local rig = Kit.rig(set.folder)
		local radius = entry[3]
		local flat = CFrame.Angles(0, math.pi / 2, 0)
		local color = STEEL:Lerp(IRON, index * 0.25)
		Kit.solid(rig, V(3, radius * 2, radius * 2), flat, color, METAL, TUBE)
		Kit.solid(rig, V(3.4, radius, radius), flat, COAL, METAL, TUBE)
		Kit.attach(rig, V(3.8, radius * 0.5, radius * 0.5), flat, GLOW).Shape = TUBE
		local teeth = math.round(radius * 1.1)
		for tooth = 1, teeth do
			local turn = CFrame.Angles(0, 0, tooth / teeth * TAU)
			Kit.solid(rig, V(2.6, 3, 3), turn * CFrame.new(0, radius + 1, 0), color, METAL)
		end
		table.insert(gears, {
			rig = rig,
			at = CFrame.new(entry[1], G + entry[2], 40),
			speed = (if index == 1 then 1 else -1) * 9 / radius,
		})
	end

	-- The anvil is made of two halves.
	local halves: { Kit.Rig } = {}
	for index, side in { -1, 1 } do
		local rig = Kit.rig(set.folder)
		for _, piece in
			{
				{ V(6, 2, 9), V(3, 1, 0), IRON },
				{ V(3, 3, 6), V(1.5, 3.5, 0), IRON },
				{ V(8, 2.4, 9), V(4, 5.8, 0), STEEL },
				{ V(3, 1.4, 5), V(9.4, 6, 0), STEEL },
			} :: { { any } }
		do
			local at = V(piece[2].X * side, piece[2].Y, piece[2].Z)
			Kit.solid(rig, piece[1], CFrame.new(at), piece[3], METAL)
		end
		halves[index] = rig
	end
	-- Hammers at the end of long arms, left and right.
	local hammers: { Kit.Rig } = {}
	local heads: { Part } = {}
	for index, side in { -1, 1 } do
		local rig = Kit.rig(set.folder)
		Kit.solid(rig, V(ARM, 3, 3), CFrame.new(-side * ARM / 2, 0, 0), STEEL, METAL)
		Kit.solid(rig, V(10, 9, 10), CFrame.new(-side * ARM, 0.5, 0), IRON, METAL)
		Kit.solid(rig, V(11, 2, 11), CFrame.new(-side * ARM, 4.5, 0), STEEL, METAL)
		heads[index] = Kit.attach(rig, V(10.6, 1.6, 10.6), CFrame.new(-side * ARM, -4.6, 0), HOT)
		Kit.solid(rig, V(6, 7, 7), CFrame.Angles(0, math.pi / 2, 0), COAL, METAL, TUBE)
		hammers[index] = rig
		put(V(7, 34, 9), CFrame.new(side * (ARM + 1), G + 2, 4), COAL, METAL)
	end
	local lamp = Kit.lamp(set.folder, V(0, 14, -12), GLOW, 60, 1.6)
	local splash = set.swarm(54, function(index)
		local color = if index % 3 == 1 then GLOW else HOT
		local spark = put(V(0.9, 0.9, 2.6), CFrame.new(0, -500, 0), color)
		if index % 3 == 0 then
			table.insert(tinted, spark)
		end
		return spark
	end, function(index, time)
		local since = time - clock.boom - index * 0.03
		if since < 0 then
			return CFrame.new(0, -500, 0)
		end
		local age = since % 1.7
		local angle = index * 2.399
		local out = V(math.cos(angle), 0, math.sin(angle)) * (4 + index % 6 * 1.6)
		local at = V(0, G, 6) + out * age + V(0, 33 * age - 21 * age * age, 0)
		return CFrame.lookAt(at, at + out + V(0, 33 - 42 * age, 0))
	end)

	local struck = 0
	-- How far up a hammer is, 0 on the anvil.
	local function lift(index: number, time: number): number
		local up = 1
		local count = if time < clock.start
			then 0
			else math.round((clock.last - clock.intro) / clock.pace) + 1
		for rung = 1, count do
			if rung % 2 == index % 2 then
				local since = time - (clock.intro + (rung - 1) * clock.pace)
				if since > -STRIKE and since <= 0 then
					up = math.min(up, 1 - (1 + since / STRIKE) ^ 2)
				elseif since > 0 then
					up = math.min(up, Kit.smooth(0.05, clock.pace * 1.5, since))
				end
			end
		end
		local since = time - clock.boom
		if since > 0 then
			return Kit.smooth(0.25, 1.1, since) * 1.15
		elseif since > -STRIKE then
			return 1.3 * (1 - (1 + since / STRIKE) ^ 2)
		end
		return up * (1 + 0.3 * Kit.smooth(clock.last + 0.3, clock.boom - STRIKE, time))
	end

	return {
		bed = "lab",
		sky = rgb(26, 8, 6),
		glow = 0.4,
		heart = V(0, TOP + 13, 0),
		seat = function(time)
			local flat = if struck > 0 then Place.echo(time, struck, 9) else 0
			return V(0, TOP + 3.2 - flat * 1.4, 0), 3 + flat * 0.7
		end,
		mixing = {
			{ at = 0, look = V(0, 12, 4), far = 60, turn = 0.8, high = 16, lens = 62 },
			{ at = 0.55, look = V(0, 13, 2), far = 50, turn = 0.3, high = 4, lens = 62 },
			{ at = 1, look = V(0, 14, 0), far = 42, turn = -0.2, high = -6, lens = 62 },
		},
		climb = {
			{
				at = 0.35,
				look = V(0, 9, 0),
				far = 44,
				turn = 0.4,
				high = -3,
				lens = 62,
				ease = "flow",
			},
			{
				at = 1,
				look = V(0, 8, 0),
				far = 34,
				turn = -0.5,
				high = 2,
				lens = 62,
				roll = -0.1,
				ease = "flow",
			},
		},
		burst = {
			{ at = 0.8, look = V(0, 13, 0), far = 28, turn = -0.1, high = -11, lens = 76 },
			{ at = 1, look = V(0, 12, 0), far = 27, turn = -0.05, high = -10, lens = 76 },
			{ at = 1.25, look = V(0, 7, 0), far = 62, high = 6, lens = 68, ease = "brake" },
		},
		tell = function()
			for _, part in tinted do
				part.Color = Kit.dim(set.color)
			end
		end,
		rung = function(index, color, power)
			struck = clock.intro + (index - 1) * clock.pace
			local head = heads[(index + 1) % 2 + 1]
			head.Color = Kit.dim(color)
			lamp.Color = color
			Score.play("hit", 0.6 + power * 0.4, 0.9 + power * 0.25)
			Score.play("clank", 0.8, 0.9 + power * 0.5)
			Kit.wave(stage, V(0, TOP + 2, 0), color, 30 + power * 30, 0.4)
			Kit.burst(
				stage,
				V(0, TOP + 1, -3),
				math.round((10 + power * 14) * set.thrift),
				46,
				function(i)
					return V(0.35, 0.35, 2.2), if i % 2 == 0 then color else GLOW, nil
				end
			)
		end,
		boom = function()
			lamp.Color = set.color
			lamp.Brightness = 1.3
			Score.play("lava")
			Score.play("slam")
			Kit.wave(stage, V(0, TOP, 0), set.color, 130, 0.9)
		end,
		step = function(time)
			for index, side in { -1, 1 } do
				hammers[index].hub.CFrame = Kit.BASE
					* CFrame.new(side * ARM, TOP + 8, 0)
					* CFrame.Angles(0, 0, -side * lift(index, time) * RAISED)
				local apart = Kit.overshoot((time - clock.boom) / 0.6)
				if time < clock.boom then
					apart = 0
				end
				halves[index].hub.CFrame = Kit.BASE
					* CFrame.new(side * apart * 13, G + apart * 0.6, apart * 4)
					* CFrame.Angles(0, 0, -side * apart * 0.35)
			end
			for _, gear in gears do
				gear.rig.hub.CFrame = Kit.BASE * gear.at * CFrame.Angles(0, 0, time * gear.speed)
			end
			drops(time)
			splash(time)
		end,
	}
end
