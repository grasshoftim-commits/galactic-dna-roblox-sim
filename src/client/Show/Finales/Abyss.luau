--!strict
-- The deep sea: the core sinks past rocks, fish and jellyfish, and every rarity lies deeper than the
-- one before. At the bottom a giant clam snaps it up, trembles, and bursts open.

local Finale = require(script.Parent.Parent.Finale)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local TAU = math.pi * 2
local G = Finale.GROUND
local SAND, SLATE, SMOOTH = Enum.Material.Sand, Enum.Material.Slate, Enum.Material.SmoothPlastic
local BALL = Enum.PartType.Ball
local BLACK, WHITE = Kit.BLACK, Kit.WHITE

local DEEP = 150 -- studs that the bottom lies below the surface
local CLAM = V(0, G + 2, 20) -- its hinge
local RIBS = 9

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end
local WATER, NIGHT = rgb(30, 130, 200), rgb(4, 20, 56)

return function(set: Finale.Set): Finale.Scene
	local clock, core, stage, random = set.clock, set.core, set.stage, set.random
	local put = set.put
	local bottomAt = clock.last + 0.25 -- seconds
	local shutAt = bottomAt + 0.22
	local life =
		{ set.color, rgb(70, 240, 220), rgb(255, 110, 190), rgb(255, 190, 70), rgb(150, 110, 255) }

	-- How far it still is to the bottom.
	local function above(time: number): number
		local share = math.clamp(time / bottomAt, 0, 1)
		return DEEP * (1 - share ^ 1.25)
	end

	-- The ground is one rig, so that it can come up as a whole.
	local ground = Kit.rig(set.folder)
	for x = -4, 4 do
		for z = -2, 3 do
			local high = random:NextNumber(1, 2.6)
				+ (if math.abs(x) > 2 or z > 2 then math.abs(x) * 1.5 else 0)
			local color = rgb(40, 74, 118):Lerp(rgb(104, 112, 126), random:NextNumber(0, 0.4))
			Kit.solid(ground, V(15, high * 2, 15), CFrame.new(x * 14.6, -1, z * 14), color, SAND)
		end
	end
	for _ = 1, 34 do
		-- Corals in all colours.
		local side = if random:NextNumber() < 0.5 then -1 else 1
		local at = CFrame.new(side * random:NextNumber(20, 52), 1, random:NextNumber(-6, 44))
		local color = life[random:NextInteger(1, #life)]
		for branch = 1, 3 do
			local tall = random:NextNumber(4, 12)
			local lean = CFrame.Angles(
				random:NextNumber(-0.4, 0.4),
				branch * 2,
				random:NextNumber(-0.5, 0.5)
			)
			local stem = at * lean * CFrame.new(0, tall / 2, 0)
			Kit.solid(ground, V(1.4, tall, 1.4), stem, color:Lerp(BLACK, 0.25), SMOOTH)
			Kit.attach(ground, Vector3.one * 2, stem * CFrame.new(0, tall / 2, 0), color, true)
		end
	end
	-- Two shells out of ribs that open at the back.
	local function shell(sign: number): Kit.Rig
		local rig = Kit.rig(set.folder)
		for rib = 1, RIBS do
			local turn = (rib - (RIBS + 1) / 2) / RIBS * 2.5
			local long = 21 - math.abs(turn) * 3.4
			local color = rgb(245, 130, 190):Lerp(rgb(140, 90, 230), rib % 2 * 0.7)
			local way = CFrame.Angles(0, turn, 0)
			Kit.solid(
				rig,
				V(6, 2, long),
				way * CFrame.new(0, sign * 2.2, -long / 2) * CFrame.Angles(sign * 0.1, 0, 0),
				color,
				SMOOTH
			)
			Kit.solid(
				rig,
				V(5, 1, long - 2),
				way * CFrame.new(0, sign * 1, -long / 2),
				rgb(255, 226, 240),
				SMOOTH
			)
			Kit.attach(rig, V(5.4, 1.2, 1), way * CFrame.new(0, sign * 0.8, -long), set.color)
		end
		return rig
	end
	local lower, upper = shell(-1), shell(1)

	-- Rock on both sides that rushes past.
	local cliffs = set.swarm(44 / set.thrift, function(index)
		local size =
			V(random:NextNumber(14, 26), random:NextNumber(12, 24), random:NextNumber(14, 30))
		return put(
			size,
			CFrame.new(0, -500, 0),
			rgb(38, 66, 104):Lerp(rgb(70, 60, 120), index % 3 * 0.3),
			SLATE
		)
	end, function(index, time)
		local side = if index % 2 == 0 then 1 else -1
		local deep = above(0) - above(time)
		local y = (index * 9.1 + deep) % 200 - 90
		return CFrame.new(side * (52 + index % 4 * 5), y, 12 + index % 5 * 13)
			* CFrame.Angles(0, index, 0.1)
	end)
	local bubbles = set.swarm(70, function(index)
		local size = 0.4 + index % 5 * 0.35
		local bubble = put(
			Vector3.one * size,
			CFrame.new(0, -500, 0),
			WHITE:Lerp(WATER, 0.3),
			Enum.Material.Glass,
			BALL
		)
		bubble.Transparency = 0.35
		return bubble
	end, function(index, time)
		local deep = above(0) - above(time)
		local y = (index * 7.7 + time * (8 + index % 4 * 2) + deep * 1.2) % 70 - 30
		local x = (index * 11.3 % 80) - 40 + math.sin(time * 2 + index) * 1.2
		return CFrame.new(x, y, index * 3.9 % 44 - 24)
	end)
	-- Fish first cross the picture, at the bottom they circle behind the creature.
	local fish = set.swarm(40, function(index)
		return put(V(0.8, 1.8, 3.6), CFrame.new(0, -500, 0), life[index % #life + 1], SMOOTH)
	end, function(index, time)
		local function at(now: number): Vector3
			if now > bottomAt then
				local angle = now * 0.7 + index / 40 * TAU
				local wide = 24 + index % 4 * 2.4
				return V(
					math.cos(angle) * wide,
					14 + math.sin(angle * 2 + index) * 4,
					16 + math.sin(angle) * wide * 0.6
				)
			end
			local way = if index % 2 == 0 then 1 else -1
			local x = ((now * 16 + index * 6.1) % 120 - 60) * way
			local y = (index * 8.3 + above(0) - above(now)) % 90 - 45
			return V(x, y + math.sin(now * 3 + index), 4 + index % 7 * 4)
		end
		local here, ahead = at(time), at(time + 0.03)
		return CFrame.lookAt(
			here,
			if (ahead - here).Magnitude > 0.001 then ahead else here + Vector3.xAxis
		) * CFrame.Angles(0, math.sin(time * 14 + index) * 0.25, 0)
	end)
	local jellies: { Kit.Rig } = {}
	for index = 1, 6 do
		local rig = Kit.rig(set.folder)
		local color = life[index % #life + 1]
		local bell = Kit.attach(rig, V(6, 4.4, 6), CFrame.new(), color, true)
		bell.Shape = BALL
		bell.Transparency = 0.25
		Kit.attach(rig, V(5.6, 0.8, 5.6), CFrame.new(0, -1.4, 0), color:Lerp(WHITE, 0.4))
		for arm = 1, 6 do
			local turn = CFrame.Angles(0, arm / 6 * TAU, 0)
			Kit.attach(rig, V(0.4, 7, 0.4), turn * CFrame.new(1.8, -5, 0), color).Transparency = 0.3
		end
		jellies[index] = rig
	end
	local shafts = Kit.rig(set.folder)
	for index = 1, 7 do
		local turn = CFrame.new((index - 4) * 17, 20, 34) * CFrame.Angles(0, 0, -0.35)
		Kit.attach(shafts, V(4 + index % 3 * 3, 150, 0.2), turn, rgb(150, 225, 255))
	end
	local lamp = Kit.lamp(set.folder, V(0, 12, -8), rgb(150, 220, 255), 60, 1.6)

	local tint = WATER
	local clamLight = Kit.lamp(set.folder, CLAM + V(0, 6, -10), set.color, 60, 0)
	return {
		bed = "space",
		sky = WATER:Lerp(NIGHT, 0.35),
		glow = 0.3,
		shots = {
			{ at = 0, look = V(0, 2, 0), far = 30, turn = 0.5, high = -16, lens = 64 },
			{ at = clock.intro, look = V(0, 1, 0), far = 36, turn = 0.1, high = 2, lens = 62 },
			{
				at = clock.last,
				look = V(0, 0, 0),
				far = 32,
				turn = -0.6,
				high = 14,
				lens = 62,
				roll = 0.12,
				ease = "flow",
			},
			{
				at = shutAt + 0.05,
				look = V(0, 2, 10),
				far = 46,
				turn = 0,
				high = 7,
				lens = 58,
				ease = "brake",
			},
			{
				at = clock.boom - 0.08,
				look = V(0, 3, 10),
				far = 28,
				high = 3,
				lens = 46,
				ease = "rush",
			},
			{
				at = clock.boom + 0.2,
				look = V(0, 6, 6),
				far = 60,
				high = 2,
				lens = 70,
				ease = "brake",
			},
			{ at = clock.seconds, look = V(0, 3, 0), far = 46, high = 1, lens = 60 },
		},
		rung = function(_, color, power)
			tint = color
			lamp.Color = color:Lerp(WHITE, 0.3)
			stage.sky = color:Lerp(NIGHT, 0.55 + power * 0.25)
			Score.play("drop", 0.35 + power * 0.3, 1.3 - power * 0.5)
			Kit.wave(stage, V(0, 1, 0), color, 46, 0.6)
		end,
		boom = function()
			core.burst()
			clamLight.Brightness = 0.9
			stage.sky = set.color:Lerp(NIGHT, 0.72)
			Kit.wave(stage, CLAM + V(0, 3, -8), set.color, 110, 0.9)
			Kit.burst(stage, CLAM + V(0, 3, -8), math.round(40 * set.thrift), 50, function(i)
				return Vector3.one * (0.8 + i % 3 * 0.5),
					if i % 2 == 0 then WHITE else set.color,
					nil
			end)
		end,
		step = function(time)
			local up = above(time)
			ground.hub.CFrame = Kit.BASE * CFrame.new(0, G - up, 0)
			local shaking = if time > shutAt and time < clock.boom
				then math.noise(time * 28) * 0.9 * Kit.smooth(shutAt, clock.boom, time)
				else 0
			local wide = 0.95 * (1 - math.clamp((time - bottomAt - 0.08) / 0.14, 0, 1) ^ 2)
				+ math.abs(shaking) * 0.12
			if time >= clock.boom then
				wide = Kit.overshoot((time - clock.boom) / 0.5) * 1.45 + math.sin(time * 1.3) * 0.03
			end
			local base = Kit.BASE * CFrame.new(CLAM + V(shaking, -up, 0))
			lower.hub.CFrame = base * CFrame.Angles(0, 0, shaking * 0.04)
			upper.hub.CFrame = base * CFrame.Angles(wide, 0, shaking * 0.04)
			cliffs(time)
			bubbles(time)
			fish(time)
			for index, rig in jellies do
				local side = if index % 2 == 0 then 1 else -1
				local y = (index * 19 + (above(0) - up) + time * 1.5) % 84 - 42
				if time > bottomAt then
					y = 8 + index * 3.2 + math.sin(time * 1.1 + index) * 2
				end
				rig.hub.CFrame = Kit.BASE
					* CFrame.new(side * (24 + index * 3), y, 8 + index * 5)
					* CFrame.Angles(0, time * 0.4, math.sin(time + index) * 0.15)
			end
			local dim = math.clamp(0.72 + (1 - up / DEEP) * 0.2 + math.sin(time * 1.5) * 0.02, 0, 1)
			for index, shaft in shafts.parts do
				shaft.Transparency = math.min(dim + index % 2 * 0.04, 1)
			end
			if time < bottomAt + 0.2 then
				local fall = math.clamp((time - bottomAt + 0.35) / 0.5, 0, 1)
				local sway = V(math.sin(time * 1.9) * 3, math.sin(time * 1.3), 0) * (1 - fall)
				local enter = V(0, 22, 0) * (1 - math.clamp(time / 0.7, 0, 1)) ^ 2
				core.step(
					(sway + enter):Lerp(CLAM + V(0, 3, -9), fall ^ 2),
					3.2 + time / clock.last * 1.2
				)
			elseif time < clock.boom then
				core.step(CLAM + V(shaking, 0.5, -9), 2.2) -- its light leaks out between the shells
			end
			lamp.Brightness = 1.6
				+ Finale.echo(time % clock.pace, 0, 4) * (if time < clock.last then 1 else 0)
			clamLight.Color = tint:Lerp(set.color, if time > clock.boom then 1 else 0)
		end,
	}
end
