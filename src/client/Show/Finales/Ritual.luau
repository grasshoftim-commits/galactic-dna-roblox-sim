--!strict
-- The summoning: the core floats above a magic circle between standing stones. Every rarity wakes one
-- stone and sends up a ring of light. In the end all rings snap into a gate, and the creature steps out.

local Finale = require(script.Parent.Parent.Finale)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local TAU = math.pi * 2
local G = Finale.GROUND
local SLATE, ROCK = Enum.Material.Slate, Enum.Material.Basalt
local TUBE = Enum.PartType.Cylinder
local WHITE, BLACK = Kit.WHITE, Kit.BLACK
local STANDING = CFrame.Angles(0, 0, math.pi / 2)

local PIECES = 30 -- of a ring
local HEART = V(0, 9, 0) -- where the core floats
local GATE = V(0, 9, 10) -- middle of the gate behind the creature

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

type Ring = { rig: Kit.Rig, born: number?, tilt: CFrame, speed: number }

return function(set: Finale.Set): Finale.Scene
	local clock, core, stage, random = set.clock, set.core, set.stage, set.random
	local put = set.put
	local stone, moss = rgb(74, 62, 108), rgb(44, 36, 72)

	put(V(3, 150, 150), CFrame.new(0, G - 3, 0) * STANDING, moss, SLATE, TUBE)
	put(V(2, 76, 76), CFrame.new(0, G - 1, 0) * STANDING, stone, SLATE, TUBE)
	put(V(0.3, 70, 70), CFrame.new(0, G, 0) * STANDING, stone:Lerp(BLACK, 0.4), ROCK, TUBE)
	-- Lines in the ground: two circles and a star between them.
	local signs = Kit.rig(set.folder)
	Kit.ring(signs, CFrame.new(), 33, 0.9, { set.color, set.color:Lerp(WHITE, 0.4) }, 60)
	Kit.ring(signs, CFrame.new(), 22, 0.6, { set.color, set.color:Lerp(WHITE, 0.4) }, 44)
	local points: { Vector3 } = {}
	for point = 1, 7 do
		local angle = point / 7 * TAU
		points[point] = V(math.cos(angle), 0, math.sin(angle)) * 33
	end
	for point = 1, 7 do
		Kit.bar(signs, points[point], points[(point + 2) % 7 + 1], 0.5, set.color)
	end
	Kit.fade(signs, 0.55)

	-- One stone for every rarity. None stands between the camera and the creature.
	local count = #set.colors
	local stones: { { runes: { Part }, at: Vector3 } } = {}
	for index = 1, count do
		local angle = math.rad(-20 + (index - 0.5) / count * 220)
		local at = V(math.cos(angle) * 39, G, math.sin(angle) * 39)
		local tall = 20 + index % 3 * 5
		local place = CFrame.lookAt(at, V(0, G, 0))
		put(V(8, tall, 5), place * CFrame.new(0, tall / 2 - 1, 0), stone, ROCK)
		put(V(9.4, 3, 6.4), place * CFrame.new(0, 1, 0), moss, SLATE)
		put(V(6, 3, 4), place * CFrame.new(0, tall, 0) * CFrame.Angles(0, 0, 0.1), stone, ROCK)
		local runes: { Part } = {}
		for rune = 1, 4 do
			local y = tall * (0.2 + rune * 0.15)
			local size = if rune % 2 == 0 then V(3.6, 0.8, 0.4) else V(0.9, 3, 0.4)
			local mark = place
				* CFrame.new((rune % 3 - 1) * 1.2, y, -2.6)
				* CFrame.Angles(0, 0, rune * 0.7)
			runes[rune] = put(size, mark, moss, SLATE)
		end
		stones[index] = { runes = runes, at = at }
	end
	local rings: { Ring } = {}
	for index, color in set.colors do
		local rig = Kit.rig(set.folder)
		local radius = 7 + index * 1.75
		Kit.ring(rig, CFrame.new(), radius, 0.7, { color, color:Lerp(WHITE, 0.5) }, PIECES)
		for mark = 1, 4 do
			local turn = CFrame.Angles(0, mark / 4 * TAU, 0) * CFrame.new(0, 0, -radius)
			Kit.attach(rig, V(1.3, 1.3, 1.3), turn * CFrame.Angles(0.6, 0.8, 0), color)
		end
		rig.hub.CFrame = Kit.BASE * CFrame.new(0, -600, 0)
		rings[index] = {
			rig = rig,
			tilt = CFrame.Angles(random:NextNumber(-0.9, 0.9), 0, random:NextNumber(-0.9, 0.9)),
			speed = (if index % 2 == 0 then 1 else -1) * (2.6 - index * 0.14),
		}
	end
	local boulders = set.swarm(30, function(index)
		local size = random:NextNumber(1.5, 5)
		return put(
			V(size, size * 0.8, size),
			CFrame.new(0, -500, 0),
			stone:Lerp(moss, index % 2),
			ROCK
		)
	end, function(index, time)
		local angle = index * 2.399 + time * 0.25
		local wide = 26 + index % 6 * 5
		local high = Kit.smooth(0.5, clock.last, time) * (6 + index * 1.3 % 26)
		return CFrame.new(
			math.cos(angle) * wide,
			G + high + math.sin(time + index),
			math.sin(angle) * wide * 0.7 + 14
		) * CFrame.Angles(time * 0.5 + index, index, time * 0.3)
	end)
	local pillar: { Part } = {}
	for layer = 1, 3 do
		pillar[layer] = put(
			V(160, 1, 1),
			CFrame.new(HEART) * STANDING,
			set.color:Lerp(WHITE, (3 - layer) * 0.35),
			nil,
			TUBE
		)
		pillar[layer].Transparency = 1
	end
	local fog = put(V(70, 1, 50), CFrame.new(0, G, 10), BLACK)
	fog.Transparency = 1
	Fx.mist(fog, 18, set.realm.glow:Lerp(rgb(140, 90, 220), 0.5), 12 * set.thrift)
	local lamp = Kit.lamp(set.folder, V(0, 14, -12), rgb(170, 130, 255), 60, 2)

	return {
		bed = "choir",
		sky = rgb(16, 7, 34),
		glow = 0.4,
		shots = {
			{ at = 0, look = V(0, G, 0), far = 8, turn = 1.6, high = 74, lens = 56 },
			{ at = clock.intro, look = V(0, 2, 0), far = 40, turn = 0.9, high = 34, lens = 60 },
			{
				at = clock.last,
				look = HEART,
				far = 48,
				turn = -0.5,
				high = -2,
				lens = 62,
				roll = -0.06,
				ease = "flow",
			},
			{
				at = clock.boom - 0.1,
				look = HEART,
				far = 27,
				turn = -0.1,
				high = -8,
				lens = 62,
				ease = "rush",
			},
			{
				at = clock.boom + 0.25,
				look = V(0, 8, 0),
				far = 62,
				high = -5,
				lens = 68,
				ease = "brake",
			},
			{ at = clock.seconds, look = V(0, 3, 0), far = 46, high = 1, lens = 60 },
		},
		rung = function(index, color, power)
			for _, rune in stones[index].runes do
				rune.Material, rune.Color = Enum.Material.Neon, Kit.dim(color)
			end
			rings[index].born = clock.intro + (index - 1) * clock.pace
			lamp.Color = color
			Score.play("charge", 0.6, 0.8 + power * 0.5)
			Kit.wave(stage, stones[index].at + V(0, 12, 0), color, 26, 0.5)
			Kit.wave(stage, V(0, G, 0), color, 50 + power * 30, 0.7)
		end,
		boom = function()
			core.burst()
			lamp.Color, lamp.Brightness = set.color, 1.1
			Score.play("thunder", 0.9)
			Kit.wave(stage, HEART, set.color, 140, 0.9)
		end,
		step = function(time)
			local after = time - clock.boom
			signs.hub.CFrame = Kit.BASE
				* CFrame.new(0, G + 0.3, 0)
				* CFrame.Angles(0, time * 0.3, 0)
			-- First they turn around the core, every one differently, then they stand like a gate.
			local gate = if after > 0 then math.min(Kit.overshoot(after / 0.5), 1.05) else 0
			for _, ring in rings do
				local born = ring.born
				if born then
					local since = time - born
					local up = Kit.overshoot(since / 0.45)
					local spin = CFrame.Angles(0, time * ring.speed, 0)
					local loose = CFrame.new(0, G + (HEART.Y - G) * up, 0)
						* CFrame.Angles(0, time * 0.7, 0)
						* CFrame.new():Lerp(ring.tilt, up)
						* spin
					local standing = CFrame.new(GATE)
						* Kit.UPRIGHT
						* CFrame.Angles(0, time * ring.speed * 0.3, 0)
					ring.rig.hub.CFrame = Kit.BASE
						* (if gate > 0 then loose:Lerp(standing, math.min(gate, 1)) else loose)
				end
			end
			boulders(time)
			for layer, part in pillar do
				if after < 0 or after > 1.6 then
					part.Transparency = 1
				else
					local wide = (8 + layer * 7)
						* math.min(after / 0.15, 1)
						* (1 - Kit.smooth(0.5, 1.6, after) * 0.9)
					part.Size = V(160, wide, wide)
					part.Transparency = 0.25 + layer * 0.2
				end
			end
			if after < 0 then
				local way = math.clamp(time / clock.intro, 0, 1)
				local share = math.clamp(time / clock.last, 0, 1)
				core.step(V(0, 34 * (1 - way) ^ 2, 0) + HEART, 2.6 + share * 1.6)
			end
		end,
	}
end
