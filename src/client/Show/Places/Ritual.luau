--!strict
-- The summoning: the DNA melts, and the core floats above a magic circle between standing stones. Every rarity wakes its
-- stones and sends up rings of light. In the end all rings snap into a gate, and the creature steps out.

local Place = require(script.Parent.Parent.Place)
local Fx = require(script.Parent.Parent.Fx)
local Kit = require(script.Parent.Parent.Kit)
local Score = require(script.Parent.Parent.Score)

local V = Vector3.new
local VIOLET = Color3.fromRGB(170, 110, 255)
local TAU = math.pi * 2
local G = Place.GROUND
local SLATE, ROCK = Enum.Material.Slate, Enum.Material.Basalt
local TUBE = Enum.PartType.Cylinder
local WHITE, BLACK = Kit.WHITE, Kit.BLACK
local STANDING = CFrame.Angles(0, 0, math.pi / 2)

local STONES = 9
local PIECES = 30 -- of a ring
local HEART = V(0, 9, 0) -- where the core floats
local GATE = V(0, 9, 10) -- middle of the gate behind the creature

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

type Ring = { rig: Kit.Rig, born: number?, tilt: CFrame, speed: number }

return function(set: Place.Set): Place.Scene
	local clock, stage, random = set.clock, set.stage, set.random
	local put = set.put
	local stone, moss = rgb(74, 62, 108), rgb(44, 36, 72)

	put(V(3, 150, 150), CFrame.new(0, G - 3, 0) * STANDING, moss, SLATE, TUBE)
	put(V(2, 76, 76), CFrame.new(0, G - 1, 0) * STANDING, stone, SLATE, TUBE)
	put(V(0.3, 70, 70), CFrame.new(0, G, 0) * STANDING, stone:Lerp(BLACK, 0.4), ROCK, TUBE)
	-- Lines in the ground: two circles and a star between them.
	local signs = Kit.rig(set.folder)
	Kit.ring(signs, CFrame.new(), 33, 0.9, { VIOLET, VIOLET:Lerp(WHITE, 0.4) }, 60)
	Kit.ring(signs, CFrame.new(), 22, 0.6, { VIOLET, VIOLET:Lerp(WHITE, 0.4) }, 44)
	local points: { Vector3 } = {}
	for point = 1, 7 do
		local angle = point / 7 * TAU
		points[point] = V(math.cos(angle), 0, math.sin(angle)) * 33
	end
	for point = 1, 7 do
		Kit.bar(signs, points[point], points[(point + 2) % 7 + 1], 0.5, VIOLET)
	end
	Kit.fade(signs, 0.55)

	-- None of the stones stands between the camera and the creature.
	local stones: { { runes: { Part }, at: Vector3 } } = {}
	for index = 1, STONES do
		local angle = math.rad(-20 + (index - 0.5) / STONES * 220)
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
	for index = 1, STONES do
		local rig = Kit.rig(set.folder)
		local radius = 7 + index * 1.75
		Kit.ring(rig, CFrame.new(), radius, 0.7, { VIOLET, WHITE }, PIECES)
		for mark = 1, 4 do
			local turn = CFrame.Angles(0, mark / 4 * TAU, 0) * CFrame.new(0, 0, -radius)
			Kit.attach(rig, V(1.3, 1.3, 1.3), turn * CFrame.Angles(0.6, 0.8, 0), VIOLET)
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
		local high = (set.stir * 0.4 + set.power * 0.6) * (6 + index * 1.3 % 26)
		return CFrame.new(
			math.cos(angle) * wide,
			G + high + math.sin(time + index),
			math.sin(angle) * wide * 0.7 + 14
		) * CFrame.Angles(time * 0.5 + index, index, time * 0.3)
	end)
	local pillar = set.pillar(HEART)
	local fog = put(V(70, 1, 50), CFrame.new(0, G, 10), BLACK)
	fog.Transparency = 1
	Fx.mist(fog, 18, rgb(140, 90, 220), 12 * set.thrift)
	local lamp = Kit.lamp(set.folder, V(0, 14, -12), rgb(170, 130, 255), 60, 2)
	local awake, seen = 0, 0

	return {
		bed = "choir",
		sky = rgb(16, 7, 34),
		glow = 0.4,
		heart = V(0, 14, 0),
		seat = function(time)
			return HEART + V(0, math.sin(time * 2) * 0.5, 0), 3.2
		end,
		mixing = {
			{ at = 0, look = V(0, 4, 0), far = 34, turn = 1.2, high = 50, lens = 58 },
			{ at = 0.5, look = V(0, 10, 0), far = 48, turn = 0.5, high = 16, lens = 62 },
			{ at = 1, look = V(0, 12, 0), far = 44, turn = -0.1, high = -3, lens = 62 },
		},
		climb = {
			{ at = 0.45, look = HEART, far = 50, turn = 0.4, high = 16, lens = 62, ease = "flow" },
			{
				at = 1,
				look = HEART,
				far = 50,
				turn = -0.5,
				high = -2,
				lens = 62,
				roll = -0.06,
				ease = "flow",
			},
		},
		burst = {
			{ at = 1, look = HEART, far = 27, turn = -0.1, high = -8, lens = 62, ease = "rush" },
			{ at = 1.25, look = V(0, 10, 0), far = 66, high = -7, lens = 68, ease = "brake" },
		},
		rung = function(_, color, power)
			awake = Place.wake(awake, power, STONES, function(index)
				for _, rune in stones[index].runes do
					rune.Material, rune.Color = Enum.Material.Neon, Kit.dim(color)
				end
				local ring = rings[index]
				ring.born = seen
				for number, part in ring.rig.parts do
					part.Color = Kit.dim(if number % 2 == 0 then color else color:Lerp(WHITE, 0.5))
				end
				Kit.wave(stage, stones[index].at + V(0, 12, 0), color, 26, 0.5)
			end)
			for number, part in signs.parts do
				part.Color = Kit.dim(if number % 2 == 0 then color else color:Lerp(WHITE, 0.4))
			end
			lamp.Color = color
			Score.play("charge", 0.6, 0.8 + power * 0.5)
			Kit.wave(stage, V(0, G, 0), color, 50 + power * 30, 0.7)
		end,
		boom = function()
			lamp.Color, lamp.Brightness = set.color, 1.1
			Score.play("thunder", 0.9)
			Kit.wave(stage, HEART, set.color, 140, 0.9)
		end,
		step = function(time)
			seen = time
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
			pillar(time)
		end,
	}
end
