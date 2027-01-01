--!strict
-- The concert: the curtain opens, the DNA melts above a huge stage, and the core hangs there like a mirror ball. With every rarity more lights go
-- on and the crowd jumps higher, then it drops, and flames and confetti shoot up around the creature.

local Place = require(script.Parent.Parent.Place)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local G = Place.GROUND
local METAL, SMOOTH = Enum.Material.Metal, Enum.Material.SmoothPlastic
local TUBE = Enum.PartType.Cylinder
local BLACK, WHITE = Kit.BLACK, Kit.WHITE

local COLUMNS, ROWS = 18, 8 -- of the screen behind the stage
local CELL = V(5, 4.2, 1)
local BALL = V(0, 15, 2) -- where the core hangs
local REFRESH = 1 / 20
local PIT = G - 9 -- where the crowd stands

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local put = set.put
	local party = {
		rgb(255, 210, 70),
		stage.themes[1].glow,
		stage.themes[2].glow,
		rgb(255, 70, 190),
		rgb(60, 220, 255),
	}
	local tinted: { Part } = {}

	-- Stage, trusses and speakers.
	for x = -5, 5 do
		for z = -2, 2 do
			local color = if (x + z) % 2 == 0 then rgb(40, 36, 62) else rgb(28, 26, 48)
			put(V(9.8, 2, 11.8), CFrame.new(x * 10, G - 1, z * 12), color, SMOOTH).Reflectance =
				0.12
		end
	end
	local edge = put(V(110, 0.8, 0.8), CFrame.new(0, G - 0.2, -30.4), party[1])
	put(V(110, 9, 1), CFrame.new(0, G - 5.4, -30), rgb(20, 18, 36), SMOOTH)
	put(V(110, 2, 2), CFrame.new(0, 32, 4), rgb(90, 96, 120), METAL)
	for _, side in { -1, 1 } do
		put(V(2.4, 46, 2.4), CFrame.new(side * 52, 10, 4), rgb(90, 96, 120), METAL)
	end
	local cones: { Part } = {}
	for _, side in { -1, 1 } do
		for level = 0, 2 do
			local at = CFrame.new(side * 41, G + 4.5 + level * 9, 6)
			put(V(11, 8.6, 8), at, rgb(24, 22, 38), SMOOTH)
			local turn = CFrame.new(0, 0, -4.2) * CFrame.Angles(0, math.pi / 2, 0)
			put(V(0.6, 7.4, 7.4), at * turn, rgb(70, 72, 96), METAL, TUBE)
			table.insert(cones, put(V(1, 4.6, 4.6), at * turn, party[1], nil, TUBE))
		end
	end
	local cells: { { Part } } = {}
	for column = 1, COLUMNS do
		cells[column] = {}
		for row = 1, ROWS do
			local at =
				CFrame.new((column - (COLUMNS + 1) / 2) * CELL.X, G + 1 + (row - 0.5) * CELL.Y, 32)
			cells[column][row] = put(CELL - V(0.3, 0.3, 0), at, BLACK)
		end
	end
	-- Beams of light from above.
	local beams: { Kit.Rig } = {}
	for index = 1, 10 do
		local rig = Kit.rig(set.folder)
		local color = party[index % #party + 1]
		for layer = 1, 2 do
			local wide = layer * 1.5
			local beam = Kit.attach(
				rig,
				V(70, wide, wide),
				CFrame.new(0, -35, 0) * CFrame.Angles(0, 0, math.pi / 2),
				color
			)
			beam.Shape = TUBE
		end
		Kit.solid(rig, V(2.6, 3, 2.6), CFrame.new(0, 0, 0), rgb(40, 40, 60), METAL)
		beams[index] = rig
	end
	-- Curtains of cloth strips.
	local red = rgb(190, 24, 60)
	local curtain = set.swarm(28 / set.thrift, function(index)
		return put(
			V(4.4, 42, 2),
			CFrame.new(0, -500, 0),
			red:Lerp(BLACK, index % 2 * 0.3),
			Enum.Material.Fabric
		)
	end, function(index, time)
		local side = if index % 2 == 0 then 1 else -1
		local place = math.ceil(index / 2)
		local pulled = Kit.smooth(0.05, 0.9, time)
		local x = 3.4 * (place - 0.5) * (1 - pulled * 0.72) + pulled * 36
		return CFrame.new(side * x, G + 21, -4 + index % 2 + math.sin(time * 4 + place) * 0.5)
	end)
	-- The crowd with its glow sticks.
	local people = math.round(64 * set.thrift)
	local spots: { Vector3 } = {}
	for index = 1, people do
		spots[index] = V(
			(index * 7.3 % 74) - 37 + random:NextNumber(-1, 1),
			PIT,
			-50 - math.floor((index - 1) / 11) * 7 + random:NextNumber(-1, 1)
		)
	end
	local power = 0
	local function jump(index: number, time: number): Vector3
		local high = math.abs(math.sin(time * 7 + index % 3 * 0.5)) * (0.8 + power * 3)
		return spots[index] + V(0, high, 0)
	end
	local movers: { (time: number) -> () } = {}
	table.insert(
		movers,
		set.swarm(people / set.thrift, function(index)
			return put(
				V(3, 6, 2),
				CFrame.new(0, -500, 0),
				rgb(30, 26, 54):Lerp(party[index % #party + 1], 0.12),
				SMOOTH
			)
		end, function(index, time)
			return CFrame.new(jump(index, time) + V(0, 3, 0))
		end)
	)
	table.insert(
		movers,
		set.swarm(people / set.thrift, function()
			return put(V(2, 2, 2), CFrame.new(0, -500, 0), rgb(58, 48, 84), SMOOTH)
		end, function(index, time)
			return CFrame.new(jump(index, time) + V(0, 7.1, 0))
		end)
	)
	table.insert(
		movers,
		set.swarm(people / set.thrift, function(index)
			return put(V(0.5, 3.6, 0.5), CFrame.new(0, -500, 0), party[index % #party + 1])
		end, function(index, time)
			return CFrame.new(jump(index, time) + V(1.8, 7.5, 0))
				* CFrame.Angles(0, 0, math.sin(time * 5 + index) * 0.6)
				* CFrame.new(0, 2, 0)
		end)
	)

	local confetti = set.swarm(110, function(index)
		local strip = put(V(1, 0.1, 0.6), CFrame.new(0, -500, 0), party[index % #party + 1])
		if index % #party == 0 then
			table.insert(tinted, strip)
		end
		return strip
	end, function(index, time)
		local since = time - clock.boom - 0.05
		if since < 0 then
			return CFrame.new(0, -500, 0)
		end
		local x = (index * 13.7 % 90) - 45
		local z = (index * 5.3 % 46) - 22
		local y = 34 - (since * (7 + index % 5) + index * 3.1) % 38
		return CFrame.new(x + math.sin(since * 2 + index) * 2, y, z)
			* CFrame.Angles(since * 4 + index, index, since * 3)
	end)
	local flames: { ParticleEmitter } = {}
	for index = 1, 6 do
		local x = (index - 3.5) * 13
		local nozzle = put(V(2, 2, 2), CFrame.new(x, G + 1, 12), rgb(60, 60, 80), METAL)
		flames[index] = Fx.film(nozzle, Fx.JET, {
			Enabled = false,
			Color = ColorSequence.new(WHITE, party[1]),
			Rate = 30 * set.thrift,
			Lifetime = NumberRange.new(0.5, 0.75),
			Speed = NumberRange.new(36, 46),
			SpreadAngle = Vector2.new(4, 4),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(3, 8),
			Transparency = NumberSequence.new(0.1, 1),
		})
	end
	local lamp = Kit.lamp(set.folder, V(0, 18, -14), party[1], 60, 2)

	local tint = party[5]
	local seen = 0
	local hitAt, nextPaint, nextBlast = 0, 0, 0
	local function paint(time: number)
		local after = time - clock.boom
		local kick = Place.echo(time, hitAt, 5)
		for column, list in cells do
			local wave = 0.5 + 0.5 * math.noise(column * 0.6, time * 3)
			local high = (0.15 + power * 0.55 * wave + kick * 0.5) * ROWS
			for row, cell in list do
				local color: Color3
				if after > 0 then
					-- Rings of colour run outwards behind the creature.
					local x, y = column - (COLUMNS + 1) / 2, (row - 4) * 0.9
					local ring = math.floor(math.sqrt(x * x + y * y) - after * 7)
					color = party[ring % #party + 1]
					color = if ring % 2 == 0 then color else color:Lerp(BLACK, 0.75)
				elseif row <= high then
					color = tint:Lerp(WHITE, row / ROWS * 0.4)
				else
					color = tint:Lerp(BLACK, 0.88 - kick * 0.5)
				end
				cell.Color = Kit.dim(color)
			end
		end
	end

	return {
		bed = "space",
		sky = rgb(8, 5, 20),
		glow = 0.35,
		heart = BALL + V(0, 2, 0),
		seat = function(time)
			local after = time - clock.boom
			local fall = math.clamp((after + 0.22) / 0.22, 0, 1) ^ 2
			return BALL:Lerp(V(0, G + 4, 0), fall), 3.4 + Place.echo(time, hitAt, 8)
		end,
		mixing = {
			{ at = 0, look = V(0, 10, 0), far = 104, turn = 0.16, high = 6, lens = 58 },
			{ at = 0.5, look = V(0, 12, 0), far = 66, turn = -0.1, high = 0, lens = 60 },
			{ at = 1, look = V(0, 14, 0), far = 46, turn = -0.35, high = -7, lens = 62 },
		},
		climb = {
			{
				at = 0.4,
				look = V(0, 11, 0),
				far = 74,
				turn = 0.1,
				high = -2,
				lens = 60,
				ease = "flow",
			},
			{
				at = 1,
				look = V(0, 13, 0),
				far = 46,
				turn = -0.3,
				high = -7,
				lens = 64,
				roll = 0.1,
				ease = "flow",
			},
		},
		burst = {
			{ at = 0.75, look = BALL, far = 24, turn = 0.1, high = -4, lens = 56, ease = "rush" },
			{ at = 1, look = V(0, 8, 0), far = 34, turn = 0.05, high = -3, lens = 60 },
			{ at = 1.2, look = V(0, 8, 0), far = 66, high = -3, lens = 70, ease = "brake" },
		},
		tell = function()
			party[1] = set.color
			for _, part in tinted do
				part.Color = Kit.dim(set.color)
			end
			for _, flame in flames do
				flame.Color = ColorSequence.new(WHITE:Lerp(set.color, 0.3), set.color)
			end
		end,
		rung = function(_, color, share)
			power, tint = share, color
			hitAt = seen
			lamp.Color, edge.Color = color, Kit.dim(color)
			Score.play("beat", 1.2)
			Score.play("hit", 0.5 + share * 0.4, 0.9 + share * 0.3)
			Kit.wave(stage, BALL, color, 36 + share * 26, 0.45)
		end,
		boom = function()
			-- The edge ends up behind the name, so it goes dark there.
			lamp.Color, edge.Color = set.color, Kit.dim(set.color:Lerp(BLACK, 0.8))
			Score.play("stingTrait", 0.8)
			Kit.wave(stage, V(0, 3, 0), set.color, 120, 0.8)
		end,
		step = function(time)
			seen = time
			local after = time - clock.boom
			if time >= nextPaint then
				nextPaint = time + REFRESH
				paint(time)
			end
			local on = 2 + power * 8
			for index, rig in beams do
				local sway = math.sin(time * (1.4 + power) + index * 1.3) * 0.55
				local lean = math.sin(time * 1.1 + index) * 0.3 + 0.15
				rig.hub.CFrame = Kit.BASE
					* CFrame.new((index - 5.5) * 9.5, 31, 4)
					* CFrame.Angles(lean, 0, sway)
				local clear = if index <= on then 0.72 - Place.echo(time, hitAt, 6) * 0.25 else 1
				for layer = 1, 2 do
					rig.parts[layer].Transparency = math.min(clear + layer * 0.1, 1)
				end
			end
			local thump = 4.6
				* (
					1
					+ 0.35
						* math.max(
							Place.echo(time, hitAt, 8),
							if after > 0 then Place.echo(after % 0.5, 0, 9) else 0
						)
				)
			for _, cone in cones do
				cone.Size = V(1, thump, thump)
			end
			if time < 2.5 then
				curtain(time)
			end
			if after < 1.6 then
				for _, move in movers do
					move(time)
				end
			end
			confetti(time)
			if after > 0 and time >= nextBlast then
				-- The flames shoot up in turns.
				nextBlast = time + 0.9
				local even = math.floor(after / 0.9) % 2
				for index, flame in flames do
					flame.Enabled = after < 0.9 or (index + even) % 2 == 0
				end
			end
		end,
	}
end
