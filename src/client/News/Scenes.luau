--!strict
-- What happens behind the reporter. Every scene builds its things once and returns a function that
-- poses them for any moment, so everybody sees the same, no matter when they come by.
-- The middle of the event is at the origin; the reporter hides everything left of about x = -15.

local BrickActor = require(script.Parent.BrickActor)
local NewsStories =
	require(game:GetService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("NewsStories"))
local Props = require(script.Parent.Props)
local Stage = require(script.Parent.Stage)

export type Scene = {
	update: (time: number) -> (),
	sky: { Color3 }, -- top and bottom
}
type Story = NewsStories.Story
type Builder = (stage: Stage.Stage, story: Story) -> Scene

local rgb = Color3.fromRGB
local v = Vector3.new
local TAU = math.pi * 2
local AWAY = Stage.AWAY
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local METAL, DARK, PANEL = rgb(86, 94, 138), rgb(34, 38, 58), rgb(225, 232, 245)
local CYAN, RED, GOLD, ORANGE =
	rgb(70, 225, 255), rgb(235, 50, 70), rgb(255, 205, 60), rgb(255, 140, 40)
local VIOLET, LIME, PINK = rgb(165, 95, 255), rgb(130, 255, 90), rgb(255, 80, 200)

local SPACE = { rgb(16, 12, 60), rgb(96, 60, 190) }
local LAVA = { rgb(50, 8, 40), rgb(255, 110, 50) }
local STORM = { rgb(8, 16, 60), rgb(40, 130, 220) }
local NIGHT = { rgb(20, 6, 50), rgb(190, 40, 160) }

local at, smooth = Props.at, Props.smooth
local CAMERA, RIGHT, LEFT = Props.CAMERA, Props.RIGHT, Props.LEFT

local BUILDERS: { [string]: Builder } = {}
local Scenes = {}

function BUILDERS.Treadmill(stage, story)
	Props.landscape(stage, rgb(84, 92, 150), rgb(70, 62, 140), CYAN, 3, 10)
	local base = Stage.group(stage)
	Stage.box(stage, base, v(24, 1.6, 10), v(0, 0.9, -10), DARK)
	Stage.box(stage, base, v(24.3, 0.35, 10.3), v(0, 1, -10), CYAN, true)
	for _, z in { -14.6, -5.4 } do
		Stage.box(stage, base, v(24, 0.8, 0.9), v(0, 2, z), METAL)
	end
	Stage.box(stage, base, v(1, 11, 1), v(11.4, 6, -14.4), METAL)
	Stage.box(stage, base, v(0.8, 4, 6), v(11.8, 11, -12.4), DARK)
	Stage.box(stage, base, v(0.3, 3.2, 5.2), v(11.3, 11, -12.4), LIME, true)
	local stripes: { Stage.Group } = {}
	for _ = 1, 9 do
		local stripe = Stage.group(stage, AWAY)
		Stage.box(stage, stripe, v(1.2, 0.2, 8), Vector3.zero, METAL)
		table.insert(stripes, stripe)
	end
	local dust = Props.puffs(stage, 10, 1.3, PANEL, 5)
	local runner = BrickActor.build(stage, story.creature, 11)
	-- Fishing rod with the bait right in front of its nose.
	local rod, bait = Stage.group(stage, AWAY), Stage.group(stage, AWAY)
	local tip = v(0, runner.height + 5, -runner.length / 2 - 4.5)
	local grip = v(0, runner.height * 0.9, 0)
	local pole = CFrame.lookAt((tip + grip) / 2, tip)
	Stage.add(stage, rod, v(0.4, 0.4, (tip - grip).Magnitude), pole, rgb(150, 95, 50))
	local fall = tip.Y - runner.height * 0.55
	Stage.box(stage, bait, v(0.12, fall, 0.12), v(0, -fall / 2, 0), WHITE, true)
	if story.prop == "Carrot" then
		for i = 0, 3 do
			local size = 1.5 - i * 0.32
			Stage.box(stage, bait, v(size, 0.8, size), v(0, -fall - i * 0.75, 0), ORANGE)
		end
		Stage.box(stage, bait, v(0.5, 1.1, 0.5), v(0, 0.8 - fall, 0), LIME)
	else
		for i = 1, 12 do
			local turn = CFrame.new(0, -fall - 1, 0) * CFrame.Angles(i / 12 * TAU, 0, 0)
			local dough = CFrame.new(0, 1.2, 0)
			Stage.add(stage, bait, v(1, 0.85, 0.85), turn * dough, rgb(205, 135, 70))
			Stage.add(stage, bait, v(1.06, 0.6, 0.8), turn * CFrame.new(0, 1.32, 0), PINK)
		end
	end
	return {
		sky = SPACE,
		update = function(time)
			local clock = time % 15
			-- Runs faster and faster, flies off the belt and comes back from the other side.
			local flight = math.clamp((clock - 10) / 1.6, 0, 1)
			local back = smooth(12, 15, clock)
			local pace = 1 + clock * 0.12
			local place = at(2 + math.sin(time * 1.3), 2.1, -10, RIGHT)
			if clock >= 12 then
				place = at(34 - 32 * back, 2.1 * smooth(0.6, 0.8, back), -10, LEFT)
			elseif flight > 0 then
				place = CFrame.new(2 - flight * 48, 2.1 + math.sin(flight * math.pi) * 17, -10)
					* CFrame.Angles(0, RIGHT, 0)
					* CFrame.Angles(flight * 11, 0, 0)
			end
			BrickActor.pose(runner, place, time * pace, 1, 13)
			local shown = clock < 10
			rod.at = if shown then place * CFrame.Angles(math.sin(time * 6) * 0.05, 0, 0) else AWAY
			bait.at = if shown
				then rod.at * CFrame.new(tip) * CFrame.Angles(math.sin(time * 4) * 0.25, 0, 0)
				else AWAY
			for index, stripe in stripes do
				local x = 12 - (time * 16 * pace + index * 24 / #stripes) % 24
				stripe.at = CFrame.new(x, 1.72, -10)
			end
			if shown then
				Props.posePuffs(dust, v(-9, 2.5, -8), v(-14, 4, 0), time, 0.8)
			else
				Props.hideSwarm(dust)
			end
		end,
	}
end

function BUILDERS.Rocket(stage, story)
	Props.landscape(stage, rgb(74, 80, 128), rgb(80, 66, 150), VIOLET, 11, 13)
	local base = Stage.group(stage)
	Stage.disc(stage, base, 9, 1.2, v(2, 0.6, -20), DARK)
	Stage.disc(stage, base, 9.2, 0.35, v(2, 0.8, -20), ORANGE, true)
	for i = 0, 7 do
		Stage.box(stage, base, v(1.2, 1.2, 1.2), v(16, 1 + i * 2.6, -26), RED)
		Stage.box(stage, base, v(0.6, 1.6, 0.6), v(16, 2.3 + i * 2.6, -26), PANEL)
	end
	for _, x in { -9, 13 } do
		Stage.box(stage, base, v(2, 0.3, 2), v(x, 0.2, -6), DARK)
		Stage.disc(stage, base, 0.7, 1, v(x, 0.8, -6), ORANGE)
		Stage.disc(stage, base, 0.45, 1, v(x, 1.7, -6), WHITE)
	end
	local rocket = Props.rocket(stage)
	local flame = Props.flame(stage)
	local smoke = Props.swarm(stage, 26, 4, function(group, i)
		local size = 1.6 + i % 3 * 0.5
		Stage.box(stage, group, v(size, size, size), Vector3.zero, PANEL:Lerp(ORANGE, i % 4 * 0.12)).Transparency =
			0.2
	end)
	local pilot = BrickActor.build(stage, story.creature, 7.5)
	local worker = Props.person(stage, ORANGE, METAL, rgb(210, 150, 110))
	Stage.box(stage, worker.head, v(1.5, 0.5, 1.5), v(0, 1.4, 0), GOLD)
	local function path(time: number): Vector3
		-- Wide loops, sometimes close to the camera.
		local a = time * 0.95
		return v(
			2 + math.sin(a) * 19,
			14 + math.sin(a * 2) * 6 + math.sin(a * 0.37) * 2.5,
			-18 + math.cos(a) * 11
		)
	end
	return {
		sky = SPACE,
		update = function(time)
			local here, before = path(time), path(time - 0.08)
			local way = (here - before).Unit
			-- The nose points to where it comes from.
			local side = way:Cross(Vector3.yAxis).Unit
			local place = CFrame.fromMatrix(here, side, -way, side:Cross(-way))
				* CFrame.Angles(0, math.sin(time * 2) * 0.4, 0)
			rocket.at = place
			Props.poseFlame(flame, place * CFrame.new(0, -4.8, 0), time, 1.3)
			-- It rides on the hull and holds on tight.
			local seat = place * CFrame.new(0, 1, -1.8) * CFrame.Angles(math.pi / 2, 0, 0)
			local upright = CFrame.new(here + v(0, 2.2, 0))
				* CFrame.Angles(0, math.atan2(way.X, way.Z), 0)
			BrickActor.pose(pilot, seat:Lerp(upright, 0.85), time, 0.6, 16)
			for index, group in smoke.groups do
				local age = (time * 0.6 + index / #smoke.groups) % 1 * 1.7
				local spot = path(time - age) + smoke.seeds[index] * age * 1.4
				group.at = CFrame.new(spot) * CFrame.Angles(age * 3, index, 0)
			end
			-- The man on the ground runs after it and waves.
			local x = 2 + math.sin(time * 0.95 - 0.35) * 13
			local yaw = if math.cos(time * 0.95 - 0.35) > 0 then RIGHT else LEFT
			Props.posePerson(worker, at(x, 0, -7, yaw), time, 1, 0.9, 0.9)
		end,
	}
end

function BUILDERS.Machine(stage, story)
	Props.landscape(stage, rgb(96, 100, 156), rgb(74, 66, 140), PINK, 23, 9)
	local toast = story.creature == "inferno_shark"
	local machine, lid = Stage.group(stage), Stage.group(stage, AWAY)
	Stage.disc(stage, machine, 6, 2.4, v(0, 1.2, 0), DARK)
	Stage.disc(stage, machine, 6.2, 0.5, v(0, 1.6, 0), PINK, true)
	Stage.disc(stage, machine, 5, 1, v(0, 2.9, 0), METAL)
	Stage.disc(stage, machine, 4.4, 9, v(0, 7.6, 0), rgb(150, 220, 255)).Transparency = 0.65
	for i = 0, 3 do
		local turn = CFrame.Angles(0, i / 4 * TAU + math.pi / 4, 0)
		Stage.add(stage, machine, v(1, 9.4, 1), turn * CFrame.new(0, 7.7, -4.6), METAL)
	end
	for _, side in { -1, 1 } do
		Stage.disc(stage, machine, 2.2, 7, v(side * 10, 3.5, 0), METAL)
		Stage.disc(
			stage,
			machine,
			2.3,
			4,
			v(side * 10, 4, 0),
			if side < 0 then CYAN else LIME,
			true
		)
		Stage.disc(stage, machine, 2.4, 0.8, v(side * 10, 7.2, 0), DARK)
		Stage.box(stage, machine, v(4, 1, 1), v(side * 6.6, 6, 0), DARK)
	end
	Stage.disc(stage, lid, 5, 1.2, v(0, 0.6, 0), DARK)
	Stage.disc(stage, lid, 5.2, 0.4, v(0, 0.6, 0), GOLD, true)
	Stage.disc(stage, lid, 2.4, 1.6, v(0, 1.8, 0), METAL)
	Stage.ball(stage, lid, 2, v(0, 3, 0), RED, true)
	local lamps: { Stage.Group } = {}
	for i = 1, 7 do
		local lamp = Stage.group(stage, AWAY)
		Stage.ball(stage, lamp, 1, Vector3.zero, Props.COLORS[i % #Props.COLORS + 1], true)
		table.insert(lamps, lamp)
	end
	local confetti = Props.confetti(stage, 75, 9)
	local slices = Props.swarm(stage, if toast then 9 else 0, 31, function(group)
		Stage.box(stage, group, v(1.9, 1.7, 0.45), Vector3.zero, rgb(225, 165, 90))
		Stage.box(stage, group, v(2, 0.6, 0.5), v(0, 0.9, 0), rgb(165, 100, 45))
		Stage.box(stage, group, v(1.2, 0.9, 0.55), Vector3.zero, RED)
	end)
	local star = BrickActor.build(stage, story.creature, 9)
	local hat = Props.partyHat(stage, 1.5)
	local boss = Props.person(stage, PANEL, METAL, rgb(240, 190, 150))
	Props.lab(stage, boss)
	return {
		sky = NIGHT,
		update = function(time)
			local clock = time % 14
			local bang = clock - 4.5
			local tremble = smooth(1, 4.5, clock) * (if bang < 0 then 1 else 0)
			local shake = v(math.sin(time * 47), math.abs(math.sin(time * 39)), 0) * tremble * 0.35
			local middle = v(3, 0, -12)
			machine.at = CFrame.new(middle + shake)
				* CFrame.Angles(0, 0, math.sin(time * 31) * 0.03 * tremble)
			local up = if bang > 0 then math.max(0, 26 * bang - 9 * bang * bang) else 0
			lid.at = machine.at
				* CFrame.new(0, 12.2 + up + tremble * math.abs(math.sin(time * 25)) * 0.8, 0)
				* CFrame.Angles(if up > 0 then bang * 4 else 0, 0, 0)
			stage.flash = math.clamp(1 - math.abs(bang) * 3, 0, 1)
			for index, lamp in lamps do
				local bright = (math.floor(time * (3 + tremble * 9)) + index) % 3 == 0
				local offset = CFrame.Angles(0, (index - 4) * 0.32, 0) * CFrame.new(0, 2.9, 5.2)
				lamp.at = if bright then machine.at * offset else AWAY
			end
			Props.burst(confetti, middle + v(0, 12, 0), bang, 24, 34)
			Props.burst(slices, middle + v(0, 12, 0), bang, 22, 22)
			-- Jumps out, dances and hops back in.
			local place = CFrame.new(middle + v(0, 3.4, 0)) * CFrame.Angles(0, time * 9, 0)
			local size = 0
			if bang > 0 then
				local out = math.clamp(bang / 1.3, 0, 1)
				local home = smooth(8, 9.3, bang)
				local far = (if home > 0 then 1 - home else out) * 11
				local arc = math.sin((if home > 0 then home else out) * math.pi) * 15
				local floor = 3.4 * (1 - far / 11)
				local dance = if out >= 1 and home == 0 then math.sin(time * 6) * 0.5 else 0
				local hop = if out >= 1 and home == 0 then math.abs(math.sin(time * 6)) * 1.4 else 0
				place = CFrame.new(middle + v(0, floor + arc + hop, far))
					* CFrame.Angles(0, CAMERA + dance, 0)
				size = 1
			end
			BrickActor.pose(star, place, time, 1, 12)
			hat.at = if size > 0
				then place * CFrame.new(0, star.height * 1.02, -star.length * 0.22) * CFrame.Angles(
					0,
					0,
					0.15
				)
				else AWAY
			local panic = if bang > 0 and bang < 7 then 1 else 0
			local x = 16 + (if panic > 0 then math.sin(time * 1.8) * 2 else 0)
			Props.posePerson(
				boss,
				at(x, 0, -6, if panic > 0 then RIGHT else CAMERA - 0.7),
				time,
				panic,
				0.2 + panic,
				0.2 + panic
			)
		end,
	}
end

function BUILDERS.Giant(stage, story)
	local titan = story.creature == "magma_titan"
	Props.landscape(stage, rgb(120, 62, 58), rgb(92, 50, 70), ORANGE, 5, 9)
	-- The mountain in front of the giant.
	local mountain = Stage.group(stage)
	for layer = 0, 5 do
		local wide = 46 - layer * 7
		local tone = rgb(120, 66, 80):Lerp(WHITE, layer * 0.05)
		Stage.box(
			stage,
			mountain,
			v(wide, 2.6, 14 - layer),
			v(4 + layer % 2, 1.3 + layer * 2.5, -36),
			tone
		)
		Stage.box(
			stage,
			mountain,
			v(2.6, 0.4, 0.4),
			v(-8 + layer * 4, 2.2 + layer * 2.5, -29 - layer / 2),
			ORANGE,
			true
		)
	end
	local houses = Stage.group(stage)
	for index, x in { -9, -1, 8, 16 } do
		local color = Props.COLORS[index]
		Stage.box(stage, houses, v(5, 3.4, 4), v(x, 1.7, -17), PANEL)
		Stage.box(stage, houses, v(5.6, 0.9, 4.6), v(x, 3.8, -17), color)
		Stage.box(stage, houses, v(3.4, 0.9, 3), v(x, 4.6, -17), color)
		Stage.box(stage, houses, v(1.1, 1.8, 0.2), v(x - 1, 0.9, -14.9), DARK)
		Stage.box(stage, houses, v(1.1, 1, 0.2), v(x + 1.2, 2, -14.9), GOLD, true)
	end
	local giant = BrickActor.build(stage, story.creature, if titan then 36 else 34, 14)
	local rocket = Props.rocket(stage)
	local flame = Props.flame(stage)
	local people: { Props.Person } = {}
	for i = 1, 3 do
		local color = Props.COLORS[i + 1]
		table.insert(people, Props.person(stage, color, DARK, rgb(235, 185, 140)))
	end
	return {
		sky = LAVA,
		update = function(time)
			local clock = time % 16
			-- Slowly comes up, looks around and ducks as soon as somebody turns round.
			local up = smooth(0.5, 4, clock) * (1 - smooth(12.6, 13.3, clock))
			local rise = -giant.height * 0.8 + up * giant.height * (if titan then 0.7 else 0.68)
			local look = math.sin(clock * 0.9) * 0.45 * up
			local side = if titan then 4 else 4 + math.sin(time * 0.4) * 5
			BrickActor.pose(giant, at(side, rise, -52, CAMERA + look), time * 0.6, 0.3, 4)
			local quake = up * math.abs(math.sin(time * 8)) * 0.25
			houses.at = CFrame.new(0, quake, 0)
			local a = time * 1.1
			local spot = v(4 + math.cos(a) * 21, 25 + math.sin(a * 1.7) * 4, -42 + math.sin(a) * 9)
			rocket.at = CFrame.new(spot)
				* CFrame.Angles(0, -a, 0)
				* CFrame.Angles(math.pi / 2 - 0.3, 0, 0)
			Props.poseFlame(flame, rocket.at * CFrame.new(0, -4.6, 0), time, 1)
			for index, person in people do
				local run = time * 0.8 + index * 2.1
				local yaw = if math.cos(run) > 0 then RIGHT else LEFT
				local scared = if up > 0.4 then 1 else 0
				Props.posePerson(
					person,
					at(4 + math.sin(run) * 13, 0, -9 + index * 2, yaw),
					time + index,
					0.5 + scared * 0.5,
					scared,
					scared
				)
			end
		end,
	}
end

function BUILDERS.Tesla(stage, story)
	Props.landscape(stage, rgb(52, 78, 140), rgb(50, 60, 140), CYAN, 17, 14)
	local sausage = story.prop == "Sausage"
	local towers = Stage.group(stage)
	local tops: { Vector3 } = {}
	for _, x in { -11, 17 } do
		for i = 0, 5 do
			local radius = 3 - i * 0.35
			Stage.disc(
				stage,
				towers,
				radius,
				2.2,
				v(x, 1.1 + i * 2.6, -18),
				if i % 2 == 0 then DARK else METAL
			)
			Stage.disc(stage, towers, radius + 0.3, 0.4, v(x, 2.4 + i * 2.6, -18), CYAN, true)
		end
		Stage.disc(stage, towers, 3.6, 1.4, v(x, 17.4, -18), METAL)
		Stage.ball(stage, towers, 4.6, v(x, 19.6, -18), PANEL)
		table.insert(tops, v(x, 20.5, -18))
	end
	Stage.disc(stage, towers, 5, 1, v(3, 0.5, -13), DARK)
	Stage.disc(stage, towers, 5.2, 0.3, v(3, 0.8, -13), CYAN, true)
	local hero = BrickActor.build(stage, story.creature, 11)
	local bolts = {
		Props.bolt(stage, 9, rgb(190, 245, 255)),
		Props.bolt(stage, 7, CYAN),
		Props.bolt(stage, 7, VIOLET),
	}
	local things = Props.swarm(stage, 7, 8, function(group)
		if sausage then
			Props.sausage(stage, group, CFrame.identity, 3.2)
			Stage.box(stage, group, v(0.16, 2.4, 0.16), v(0, -1.6, 0), rgb(160, 110, 60))
		else
			Stage.box(stage, group, v(1.8, 3.2, 0.4), Vector3.zero, DARK)
			Stage.box(stage, group, v(1.5, 2.6, 0.1), v(0, 0, 0.2), CYAN, true)
			Stage.box(stage, group, v(0.6, 1.4, 0.1), v(0, 0, 0.28), LIME, true)
			Stage.box(stage, group, v(1.1, 0.3, 0.1), v(0, 0.9, 0.28), WHITE, true)
		end
	end)
	local sparks = Props.swarm(stage, 26, 77, function(group)
		Stage.box(stage, group, v(0.35, 0.35, 0.35), Vector3.zero, rgb(220, 250, 255), true)
	end)
	return {
		sky = STORM,
		update = function(time)
			local clock = time % 7
			local strike = if clock > 4 and clock < 5.6 then 1 else 0
			Props.poseBolt(bolts[1], tops[1], tops[2], time, 0.55)
			local head = v(3, hero.height + 2, -13)
			for i = 2, 3 do
				if strike == 1 then
					Props.poseBolt(bolts[i], tops[i - 1], head, time + i, 0.7)
				else
					Props.hideBolt(bolts[i])
				end
			end
			stage.flash = if strike == 1 then 0.35 + 0.3 * math.noise(time * 6, 0.5) else 0
			local jitter = v(math.sin(time * 61), 0, math.sin(time * 53)) * 0.25 * strike
			local hop = strike * math.abs(math.sin(time * 14)) * 1.2
			BrickActor.pose(
				hero,
				CFrame.new(v(3, 1 + hop, -13) + jitter)
					* CFrame.Angles(0, CAMERA + math.sin(time) * 0.5, 0),
				time,
				strike,
				20
			)
			-- Phones dance around it and jump at every strike; sausages turn above the heat.
			for index, group in things.groups do
				local angle = index / #things.groups * TAU + time * 0.7
				local high = 4.5
					+ math.sin(time * 2 + index) * 0.8
					+ strike * (3 + math.sin(time * 13 + index))
				group.at = CFrame.new(3 + math.cos(angle) * 9, high, -13 + math.sin(angle) * 6)
					* CFrame.Angles(0, if sausage then angle else math.sin(time + index) * 0.6, 0)
					* CFrame.Angles(
						if sausage then time * 4 else strike * math.sin(time * 9 + index) * 0.6,
						0,
						0
					)
			end
			Props.burst(sparks, head, if clock > 4 then clock - 4 else -1, 11, 26)
		end,
	}
end

function BUILDERS.Ufo(stage, story)
	Props.landscape(stage, rgb(66, 104, 92), rgb(66, 60, 130), LIME, 29, 12)
	local ufo = Stage.group(stage, AWAY)
	Stage.disc(stage, ufo, 8.5, 1, v(0, 0, 0), METAL)
	Stage.disc(stage, ufo, 7, 1.2, v(0, 0.9, 0), PANEL)
	Stage.disc(stage, ufo, 6, 1.2, v(0, -0.9, 0), DARK)
	Stage.disc(stage, ufo, 3.4, 0.5, v(0, -1.6, 0), LIME, true)
	Stage.ball(stage, ufo, 7.4, v(0, 1.4, 0), rgb(150, 235, 255)).Transparency = 0.45
	-- The pilot has three eyes.
	Stage.box(stage, ufo, v(2, 2.4, 1.8), v(0, 2.3, 0), rgb(110, 220, 90))
	for i = -1, 1 do
		Stage.box(stage, ufo, v(0.5, 0.6, 0.2), v(i * 0.65, 2.8, 0.95), WHITE)
		Stage.box(stage, ufo, v(0.22, 0.3, 0.2), v(i * 0.65, 2.75, 1.05), BLACK)
	end
	local lights = Stage.group(stage, AWAY)
	for i = 1, 12 do
		local spot = CFrame.Angles(0, i / 12 * TAU, 0) * v(0, 0, -8.3)
		Stage.ball(stage, lights, 1, spot, Props.COLORS[i % 3 + 1], true)
	end
	local beam = Stage.group(stage, AWAY)
	for i = 0, 6 do
		Stage.disc(stage, beam, 3 + i * 0.45, 2.2, v(0, -2.4 - i * 2.2, 0), LIME, true).Transparency =
			0.72
	end
	local cow = story.prop == "Cow"
	local prey: Stage.Group
	if cow then
		prey = Stage.group(stage, AWAY)
		Props.cow(stage, prey)
	else
		prey = Props.stand(stage, 9, RED)
		Props.sausage(stage, prey, CFrame.new(0, 10, -0.5) * CFrame.Angles(0, 0, 0.15), 6)
		for i = -1, 1 do
			Props.sausage(
				stage,
				prey,
				CFrame.new(i * 2.6, 3.3, -0.5) * CFrame.Angles(0, 1.1, 0),
				1.7
			)
		end
	end
	local hunter = BrickActor.build(stage, story.creature, 9.5)
	return {
		sky = SPACE,
		update = function(time)
			local clock = time % 15
			-- Comes, sucks the thing up, wobbles off to the right and returns for the next one.
			local come = smooth(0, 3, clock)
			local lift = smooth(4, 8, clock)
			local gone = smooth(9.5, 12, clock)
			local x = -40 + come * 43 + gone * gone * 60
			local y = 18 + math.sin(time * 1.7) * 0.8 + gone * 14
			local tilt = math.sin(time * 1.3) * 0.08 - (1 - come) * 0.3 - gone * 0.4
			ufo.at = CFrame.new(x, y, -14) * CFrame.Angles(0.1, 0, tilt)
			lights.at = ufo.at * CFrame.Angles(0, time * 2.5, 0)
			beam.at = if clock > 3.2 and clock < 9 then CFrame.new(x, y, -14) else AWAY
			local shake = if clock > 3.4 and lift == 0 then math.sin(time * 40) * 0.15 else 0
			local spin = lift * (if cow then 5 else 2.4)
			-- The next one slides in from the right.
			local start = 3 + 34 * (1 - smooth(0, 2.2, clock))
			if gone > 0 then
				prey.at = ufo.at * CFrame.new(0, -9, 0) * CFrame.Angles(0, CAMERA + spin, 0)
			else
				prey.at = CFrame.new(start + shake, lift * 8, -14)
					* CFrame.Angles(
						math.sin(time * 3) * 0.12 * lift,
						CAMERA + spin,
						math.sin(time * 2) * 0.15 * lift
					)
			end
			-- It jumps below the beam, then it runs after the UFO.
			local chase = smooth(9.8, 13, clock)
			local jump = if clock > 4.5 and clock < 9.5 then math.abs(math.sin(time * 4)) * 4 else 0
			local back = 1 - smooth(0, 3, clock)
			local place = if chase > 0
				then at(11 + chase * 34, 0, -5, RIGHT)
				else at(11 - back * 50, jump, -5, if back > 0.02 then RIGHT else CAMERA + 0.9)
			BrickActor.pose(hunter, place, time, if chase > 0 or back > 0.02 then 1 else 0.4, 13)
		end,
	}
end

function BUILDERS.Shop(stage, story)
	Props.landscape(stage, rgb(90, 84, 128), rgb(70, 58, 120), ORANGE, 41, 9)
	local banana = story.prop == "Banana"
	local function draw(group: Stage.Group, place: CFrame, size: number)
		if banana then
			Props.banana(stage, group, place, size)
		else
			Props.duck(stage, group, place, size)
		end
	end
	local shop = Props.stand(stage, 15, ORANGE)
	shop.at = at(-2, 0, -14, CAMERA)
	-- Giant sign on the roof.
	local sign = Stage.group(stage, AWAY)
	draw(sign, CFrame.identity, if banana then 5 else 4.4)
	for _, x in { -5.6, -2.8, 2.8, 5.6 } do
		draw(shop, CFrame.new(x, 3, -0.6), if banana then 1.3 else 1.2)
	end
	for row = 0, 1 do
		for i = -2, 2 do
			draw(shop, CFrame.new(i * 2.7, 4.2 + row * 1.5, 1), 0.9)
		end
	end
	local zorp = Props.zorp(stage)
	local buyer = BrickActor.build(stage, story.creature, 9)
	local thrown = Props.swarm(stage, 8, 3, function(group)
		draw(group, CFrame.identity, 1.7)
	end)
	-- The pile that grows behind the customer.
	local pile = Props.swarm(stage, 16, 12, function(group)
		draw(group, CFrame.identity, 1.7)
	end)
	return {
		sky = NIGHT,
		update = function(time)
			sign.at = CFrame.new(-2, 10.5 + math.sin(time * 2) * 0.4, -14)
				* CFrame.Angles(0, time * 1.1, 0)
			local clock = time % 24
			local beat = time * 0.9 % 1
			Props.posePerson(
				zorp,
				at(-2, 1.6, -14.2, CAMERA),
				time,
				0,
				if beat < 0.4 then 0.75 else 0.3,
				0.45
			)
			local happy = math.abs(math.sin(time * 5)) * 0.9
			BrickActor.pose(
				buyer,
				at(9.5, happy, -5, LEFT + 0.6 + math.sin(time * 2) * 0.2),
				time,
				0.5,
				10
			)
			-- One after the other flies over the counter to the pile.
			for index, group in thrown.groups do
				local share = (time * 0.9 + index) % #thrown.groups
				if share < 1.6 then
					local way = share / 1.6
					local spot = v(-1, 5, -12):Lerp(v(15, 1, -9), way)
					group.at = CFrame.new(spot + v(0, math.sin(way * math.pi) * 8, 0))
						* CFrame.Angles(way * 9, way * 5, 0)
				else
					group.at = AWAY
				end
			end
			local full = math.floor(clock * 0.9)
			for index, group in pile.groups do
				local layer = if index <= 7 then 0 elseif index <= 12 then 1 else 2
				local slot = if layer == 0
					then index - 4
					elseif layer == 1 then index - 10
					else index - 14.5
				local seed = pile.seeds[index]
				local wobble = math.sin(time * 9 + index) * 0.05
				group.at = if index <= full
					then CFrame.new(14 + slot * 1.9, layer * 1.7, -10 + seed.Z) * CFrame.Angles(
						0,
						CAMERA + seed.X,
						wobble
					)
					else AWAY
			end
		end,
	}
end

function BUILDERS.Race(stage, story)
	Props.landscape(stage, rgb(60, 66, 118), rgb(66, 60, 140), GOLD, 53, 10)
	local track = Stage.group(stage)
	Stage.box(stage, track, v(120, 0.3, 17), v(0, 0.2, -11), DARK)
	for _, z in { -19.5, -2.5 } do
		Stage.box(stage, track, v(120, 0.6, 0.6), v(0, 0.5, z), CYAN, true)
	end
	local lines: { Stage.Group } = {}
	for _ = 1, 10 do
		local line = Stage.group(stage, AWAY)
		Stage.box(stage, line, v(5, 0.1, 0.8), v(0, 0.4, -11), GOLD, true)
		Stage.box(stage, line, v(0.6, 4, 0.6), v(0, 2, -22), METAL)
		Stage.box(stage, line, v(1.4, 1.4, 1.4), v(0, 4.4, -22), PINK, true)
		table.insert(lines, line)
	end
	-- Spectators jump behind the fence.
	local crowd = Props.swarm(stage, 13, 6, function(group, i)
		Stage.box(stage, group, v(1.8, 2.6, 1.2), v(0, 1.3, 0), Props.COLORS[i % #Props.COLORS + 1])
		Stage.box(stage, group, v(1.3, 1.3, 1.2), v(0, 3.3, 0), rgb(240, 195, 150))
		Stage.box(stage, group, v(1, 0.3, 0.1), v(0, 3.5, 0.62), DARK)
	end)
	local goal = Stage.group(stage, AWAY)
	for i = 0, 7 do
		for _, z in { -20.5, -1.5 } do
			Stage.box(
				stage,
				goal,
				v(1.4, 1.6, 1.4),
				v(0, 0.8 + i * 1.6, z),
				if i % 2 == 0 then PANEL else DARK
			)
		end
	end
	for i = 0, 11 do
		for row = 0, 1 do
			local tone = if (i + row) % 2 == 0 then PANEL else DARK
			Stage.box(stage, goal, v(1.2, 1.5, 1.6), v(0, 12 + row * 1.5, -20 + i * 1.65), tone)
		end
	end
	local winner = BrickActor.build(stage, story.creature, 9.5, 13)
	local loser = BrickActor.build(stage, story.extra or story.creature, 11, 13)
	local flame = Props.flame(stage)
	local dust = Props.puffs(stage, 8, 1.4, PANEL, 15)
	local confetti = Props.confetti(stage, 45, 19)
	return {
		sky = SPACE,
		update = function(time)
			local clock = time % 16
			local speed = 26
			for index, line in lines do
				line.at = CFrame.new(48 - (time * speed + index * 9.6) % 96, 0, 0)
			end
			for index, group in crowd.groups do
				local hop = math.abs(math.sin(time * 5 + index * 1.7)) * 1.3
				group.at = CFrame.new(-28 + index * 4.6, hop, -26)
			end
			-- The goal comes by at second 11. The winner lights its turbo shortly before.
			local gate = 4 + (11 - clock) * speed
			goal.at = if math.abs(gate) < 70 then CFrame.new(gate, 0, 0) else AWAY
			local turbo = smooth(8, 9.5, clock) * (1 - smooth(13, 15, clock))
			local x = -6 + turbo * 16 + math.sin(time * 1.4)
			BrickActor.pose(winner, at(x, 0.4 + turbo * 0.4, -7, RIGHT), time, 1, 10 + turbo)
			local exhaust = CFrame.new(x - winner.length / 2, winner.height * 0.6, -7)
				* CFrame.Angles(0, 0, -math.pi / 2)
			Props.poseFlame(flame, exhaust, time, turbo * 2)
			-- The favourite runs zigzag, turns round and even runs the wrong way.
			local lost = smooth(8.3, 11, clock) * (1 - smooth(14, 16, clock))
			local far = 9 + math.sin(time * 1.1) * 5 - lost * 14
			local weave = -14 + math.sin(time * 2.3) * 2.5
			local yaw = RIGHT + math.cos(time * 2.3) * 0.4 + lost * time * 5 % TAU
			BrickActor.pose(loser, at(far, 0.4, weave, yaw), time, 1, 17)
			Props.posePuffs(dust, v(far - 5, 1, weave), v(-13, 3, 0), time, 0.6)
			Props.burst(confetti, v(6, 13, -10), clock - 11, 9, 30)
		end,
	}
end

function BUILDERS.Disco(stage, story)
	Props.landscape(stage, rgb(40, 34, 80), rgb(60, 40, 120), PINK, 61, 12)
	local base = Stage.group(stage)
	Stage.box(stage, base, v(31, 1, 19), v(3, 0.5, -11), DARK)
	for _, side in { -1, 1 } do
		local x = 3 + side * 14
		Stage.box(stage, base, v(5, 11, 4), v(x, 6.5, -21), DARK)
	end
	local cones: { Stage.Group } = {}
	for _, side in { -1, 1 } do
		for _, y in { 4.2, 8.8 } do
			local cone = Stage.group(stage, CFrame.new(3 + side * 14, y, -18.8))
			local turn = CFrame.Angles(0, math.pi / 2, 0)
			Stage.add(stage, cone, v(0.6, 4, 4), turn, VIOLET, Enum.PartType.Cylinder, true)
			Stage.add(stage, cone, v(0.9, 2.8, 2.8), turn, DARK, Enum.PartType.Cylinder)
			Stage.add(stage, cone, v(1.2, 1.2, 1.2), turn, PINK, Enum.PartType.Cylinder, true)
			table.insert(cones, cone)
		end
	end
	local tiles: { Part } = {}
	local floor = Stage.group(stage)
	for i = 0, 7 do
		for j = 0, 4 do
			local place = v(3 + (i - 3.5) * 3.7, 1.1, -11 + (j - 2) * 3.6)
			table.insert(tiles, Stage.box(stage, floor, v(3.4, 0.4, 3.3), place, CYAN, true))
		end
	end
	local ball = Stage.group(stage)
	Stage.ball(stage, ball, 5, Vector3.zero, PANEL)
	for ring = -2, 2 do
		local angle = ring * 0.55
		local count = 10 - math.abs(ring) * 2
		for i = 1, count do
			local spot = CFrame.Angles(0, i / count * TAU + ring, 0)
				* CFrame.Angles(angle, 0, 0)
				* CFrame.new(0, 0, -2.45)
			local tone = Props.COLORS[(i + ring) % #Props.COLORS + 1]:Lerp(WHITE, 0.35)
			Stage.add(stage, ball, v(0.95, 0.95, 0.3), spot, tone, nil, true)
		end
	end
	Stage.box(stage, base, v(0.2, 12, 0.2), v(3, 25, -13), METAL)
	local rays: { Stage.Group } = {}
	for i = 1, 6 do
		local ray = Stage.group(stage, AWAY)
		Stage.box(stage, ray, v(1.1, 26, 1.1), v(0, -13, 0), Props.COLORS[i], true).Transparency =
			0.72
		table.insert(rays, ray)
	end
	local star = BrickActor.build(stage, story.creature, 11, 13)
	local second = BrickActor.build(stage, story.extra or story.creature, 8, 11)
	local guests: { Props.Person } = {}
	for i = 1, 2 do
		local shirt = Props.COLORS[i * 2]
		table.insert(guests, Props.person(stage, shirt, DARK, rgb(235, 185, 140)))
	end
	return {
		sky = NIGHT,
		update = function(time)
			local beat = time * 2.1 -- beats per second
			local kick = math.abs(math.sin(beat * math.pi))
			local step = math.floor(beat)
			for index, tile in tiles do
				local color = Props.COLORS[(index * 5 + step * 2) % #Props.COLORS + 1]
				tile.Color = if (index + step) % 2 == 0 then color else color:Lerp(BLACK, 0.55)
			end
			ball.at = CFrame.new(3, 17.5, -13) * CFrame.Angles(0.2, time * 0.9, 0)
			for index, ray in rays do
				local sway = math.sin(time * 1.1 + index * 1.05)
				ray.at = CFrame.new(3, 17, -13)
					* CFrame.Angles(math.cos(time + index) * 0.5, 0, sway * 1.1)
			end
			for index, cone in cones do
				local side = if index <= 2 then -1 else 1
				local y = if index % 2 == 1 then 4.2 else 8.8
				cone.at = CFrame.new(3 + side * 14, y, -18.8 + (1 - kick) ^ 3 * 0.9)
			end
			local spin = smooth(5, 6.2, time % 8) * TAU
			BrickActor.pose(
				star,
				at(-1.5, 1.3 + kick * 1.6, -11, CAMERA + spin + math.sin(time * 3.3) * 0.45),
				time,
				1,
				13
			)
			BrickActor.pose(
				second,
				at(
					10 + math.sin(beat * math.pi / 2) * 1.5,
					1.3 + (1 - kick) * 1.4,
					-9,
					CAMERA - spin
				),
				time + 1,
				1,
				13
			)
			for index, guest in guests do
				local x = if index == 1 then -9 else 15.5
				local up = if step % 2 == 0 then 0.95 else 0.4
				Props.posePerson(
					guest,
					at(x, kick * 0.9, -3.5, CAMERA + math.sin(time * 4 + index) * 0.5),
					time,
					0.25,
					up,
					1.35 - up
				)
			end
		end,
	}
end

function BUILDERS.Rebirth(stage, story)
	Props.landscape(stage, rgb(84, 72, 140), rgb(74, 56, 140), VIOLET, 71, 12)
	local frame = Stage.group(stage)
	Stage.box(stage, frame, v(15, 1.4, 6), v(3, 0.7, -16), DARK)
	Stage.box(stage, frame, v(15.3, 0.35, 6.3), v(3, 0.9, -16), VIOLET, true)
	for i = 1, 18 do
		local turn = CFrame.new(3, 9, -16) * CFrame.Angles(0, 0, i / 18 * TAU)
		Stage.add(
			stage,
			frame,
			v(2.7, 1.3, 2),
			turn * CFrame.new(0, 7.4, 0),
			if i % 2 == 0 then METAL else DARK
		)
	end
	-- Turning rings of light inside.
	local rings: { Stage.Group } = {}
	for ring = 1, 4 do
		local group = Stage.group(stage, AWAY)
		local radius = 6.6 - ring * 1.45
		local count = 14 - ring * 2
		for i = 1, count do
			local tone = if i % 2 == 0 then VIOLET else (if ring % 2 == 0 then CYAN else PINK)
			local spot = CFrame.Angles(0, 0, i / count * TAU) * CFrame.new(0, radius, 0)
			Stage.add(stage, group, v(TAU * radius / count + 0.4, 1.5, 0.3), spot, tone, nil, true)
		end
		table.insert(rings, group)
	end
	local sizes = {
		BrickActor.build(stage, story.creature, 13, 14),
		BrickActor.build(stage, story.creature, 8.5, 11),
		BrickActor.build(stage, story.creature, 5, 8),
	}
	local cake = Stage.group(stage, AWAY)
	Stage.disc(stage, cake, 2.6, 1.6, v(0, 0.8, 0), rgb(255, 235, 220))
	Stage.disc(stage, cake, 2.7, 0.4, v(0, 1.5, 0), PINK)
	Stage.disc(stage, cake, 1.7, 1.4, v(0, 2.4, 0), rgb(255, 235, 220))
	Stage.disc(stage, cake, 1.8, 0.4, v(0, 3, 0), PINK)
	for i = 1, 6 do
		local spot = CFrame.Angles(0, i / 6 * TAU, 0) * v(0, 3.7, -1.2)
		Stage.box(stage, cake, v(0.25, 1, 0.25), spot, Props.COLORS[i])
		Stage.box(stage, cake, v(0.3, 0.4, 0.3), spot + v(0, 0.75, 0), GOLD, true)
	end
	local confetti = Props.confetti(stage, 40, 27)
	return {
		sky = NIGHT,
		update = function(time)
			for index, ring in rings do
				local way = if index % 2 == 0 then 1 else -1
				ring.at = CFrame.new(3, 9, -16)
					* CFrame.Angles(0, 0, time * way * (0.8 + index * 0.5))
			end
			-- In as a big one, out as a smaller one, three times.
			local clock = time % 18
			local index = clock // 6 + 1
			local step = clock % 6
			for number, actor in sizes do
				if number ~= index then
					BrickActor.hide(actor)
				end
			end
			local actor = sizes[index]
			stage.flash = math.clamp(1 - step * 2.5, 0, 1) * 0.7
			if step < 1.2 then
				local way = step / 1.2
				local arc = math.sin(way * math.pi) * 5 + 4 * (1 - way)
				BrickActor.pose(actor, at(3, arc, -15 + way * 9, CAMERA), time, 1, 12)
			elseif step < 4.4 then
				local dance = math.abs(math.sin(time * 5)) * (0.5 + index * 0.6)
				BrickActor.pose(
					actor,
					at(3, dance, -6, CAMERA + math.sin(time * 2.5) * 0.7),
					time,
					1,
					10
				)
			else
				local way = smooth(4.4, 6, step)
				BrickActor.pose(actor, at(3, way * 4, -6 - way * 9, 0), time, 1, 12)
			end
			cake.at = CFrame.new(13, 0, -6) * CFrame.Angles(0, time * 0.7, 0)
			Props.burst(confetti, v(3, 14, -13), step, 7, 26)
		end,
	}
end

function BUILDERS.Volcano(stage, story)
	Props.landscape(stage, rgb(116, 58, 54), rgb(88, 46, 62), ORANGE, 83, 9)
	local sock = story.prop == "Sock"
	local cone = Stage.group(stage)
	local x, z = 3, -34
	for layer = 0, 7 do
		local wide = 32 - layer * 3.3
		local tone = rgb(92, 50, 60):Lerp(rgb(150, 74, 60), layer / 8)
		Stage.box(stage, cone, v(wide, 2.4, wide * 0.8), v(x, 1.2 + layer * 2.4, z), tone)
		local lava = v(x - 3 + layer % 3 * 2.2, 1.4 + layer * 2.4, z + wide * 0.4 + 0.1)
		Stage.box(stage, cone, v(2.4, 2.6, 0.5), lava, if layer % 2 == 0 then ORANGE else RED, true)
	end
	Stage.box(stage, cone, v(8, 0.6, 7), v(x, 19.4, z), GOLD, true)
	local smoke = Props.puffs(stage, 12, 3.2, rgb(110, 90, 110), 8)
	local rain = Props.swarm(stage, if sock then 26 else 46, 14, function(group, i)
		if sock then
			local color = Props.COLORS[i % #Props.COLORS + 1]
			Stage.box(stage, group, v(0.9, 2, 0.8), v(0, 0.5, 0), color)
			Stage.box(stage, group, v(1.7, 0.8, 0.8), v(0.4, -0.5, 0), color)
			Stage.box(stage, group, v(0.95, 0.35, 0.85), v(0, 1.2, 0), WHITE)
		else
			local cream = rgb(255, 244, 205)
			Stage.ball(stage, group, 1, Vector3.zero, cream)
			Stage.ball(stage, group, 0.85, v(0.45, 0.3, 0.1), WHITE)
			Stage.ball(stage, group, 0.75, v(-0.4, 0.25, 0.2), rgb(255, 214, 110))
		end
	end)
	local eater = BrickActor.build(stage, story.creature, 9.5)
	local bowl = Stage.group(stage, AWAY)
	if sock then
		Stage.box(stage, bowl, v(6, 0.3, 0.3), v(0, 5, 0), PANEL)
		for i = -1, 1 do
			local color = Props.COLORS[i + 3]
			Stage.box(stage, bowl, v(0.9, 2, 0.4), v(i * 1.9, 4, 0), color)
			Stage.box(stage, bowl, v(1.5, 0.7, 0.4), v(i * 1.9 + 0.3, 3, 0), color)
		end
		for _, side in { -3, 3 } do
			Stage.box(stage, bowl, v(0.3, 5, 0.3), v(side, 2.5, 0), PANEL)
		end
	else
		for i = 0, 7 do
			local spot = CFrame.Angles(0, i / 8 * TAU, 0) * CFrame.new(0, 1.8, -2)
			Stage.add(stage, bowl, v(1.7, 3.6, 0.3), spot, if i % 2 == 0 then RED else WHITE)
		end
		for i = 1, 9 do
			local spot = CFrame.Angles(0, i * 2.4, 0) * v(0, 3.6 + i % 3 * 0.4, -i * 0.17)
			Stage.ball(stage, bowl, 1.2, spot, if i % 2 == 0 then WHITE else rgb(255, 232, 160))
		end
	end
	return {
		sky = LAVA,
		update = function(time)
			local clock = time % 9
			local burst = if clock < 6 then 1 else 0
			Props.posePuffs(smoke, v(x, 20, z), v(9, 18, 0), time, 5)
			local shake = burst * math.sin(time * 40) * 0.12
			cone.at = CFrame.new(shake, 0, 0)
			local count = #rain.groups
			for index, group in rain.groups do
				-- Every piece has its own throw of three seconds and lands in front.
				local seed = rain.seeds[index]
				local age = (time + index * 3.1 / count * 7) % 3.1
				local goal = v(x + 1 + seed.X * 17, 0.6, -10 + seed.Z * 8)
				local way = age / 2.3
				if way < 1 then
					local spot = v(x, 19, z):Lerp(goal, way)
					group.at = CFrame.new(
						spot + v(0, math.sin(way * math.pi) * (11 + seed.Y * 5), 0)
					) * CFrame.Angles(age * 4, age * 5 * seed.X, 0)
				else
					local bounce = math.abs(math.sin((way - 1) * 9)) * 1.2 * math.max(0, 1.3 - way)
					group.at = CFrame.new(goal + v(0, bounce, 0))
						* CFrame.Angles(0, seed.X * 3, seed.Z * 0.4)
				end
			end
			local side = 8 + math.sin(time * 0.8) * (if sock then 5 else 2)
			local jump = math.max(0, math.sin(time * 2.4)) ^ 3 * 2
			BrickActor.pose(
				eater,
				at(side, jump, -6, CAMERA + math.cos(time * 0.8) * 0.6),
				time,
				0.7,
				11
			)
			bowl.at = CFrame.new(16, 0, -5) * CFrame.Angles(0, 0.3 + math.sin(time) * 0.1, 0)
		end,
	}
end

function BUILDERS.Chase(stage, story)
	local cuddle = story.creature == "robo_rex"
	Props.landscape(stage, rgb(54, 76, 134), rgb(52, 60, 140), CYAN, 97, 13)
	local middle = Stage.group(stage)
	if cuddle then
		-- The pillow as large as a truck.
		Stage.box(stage, middle, v(9, 3, 6), v(3, 1.7, -14), PINK)
		Stage.box(stage, middle, v(7.6, 1, 5), v(3, 3.5, -14), PINK:Lerp(WHITE, 0.3))
		Stage.box(stage, middle, v(9.6, 0.5, 6.6), v(3, 1.7, -14), WHITE)
	else
		Stage.disc(stage, middle, 2.6, 0.4, v(3, 0.2, -14), RED, true)
		Stage.disc(stage, middle, 2.2, 2, v(3, 2, -14), DARK)
		Stage.disc(stage, middle, 2, 0.3, v(3, 3, -14), ORANGE, true)
	end
	for i, spot in { v(-10, 0, -23), v(19, 0, -24), v(17, 0, -4), v(-9, 0, -4) } do
		local tall = 4 + i % 3 * 2
		Stage.box(stage, middle, v(2, tall, 2), spot + v(0, tall / 2, 0), CYAN, true)
		Stage.box(
			stage,
			middle,
			v(1.2, tall * 0.6, 1.2),
			spot + v(1.5, tall * 0.3, 0.5),
			VIOLET,
			true
		)
	end
	local steam = Props.puffs(stage, 6, 0.9, WHITE, 3)
	local thief =
		Props.person(stage, if cuddle then PANEL else rgb(255, 90, 60), METAL, rgb(240, 190, 150))
	if cuddle then
		Props.lab(stage, thief)
	end
	-- Glowing DNA in a glass above his head.
	local dna = Stage.group(stage, AWAY)
	for i = 0, 6 do
		local spot = CFrame.new(0, i * 0.45, 0) * CFrame.Angles(0, i * 0.7, 0)
		Stage.add(stage, dna, v(1.5, 0.16, 0.16), spot, WHITE, nil, true)
		Stage.add(stage, dna, v(0.4, 0.4, 0.4), spot * CFrame.new(0.8, 0, 0), LIME, nil, true)
		Stage.add(stage, dna, v(0.4, 0.4, 0.4), spot * CFrame.new(-0.8, 0, 0), PINK, nil, true)
	end
	local hunter = BrickActor.build(stage, story.creature, 13)
	local hearts = Props.swarm(stage, if cuddle then 9 else 0, 33, function(group)
		local turn = CFrame.Angles(0, 0, math.pi / 4)
		Stage.add(stage, group, v(1.2, 1.2, 0.5), turn, RED, nil, true)
		for _, side in { -1, 1 } do
			Stage.ball(stage, group, 1.2, v(side * 0.42, 0.42, 0), RED, true)
		end
	end)
	local dust = Props.puffs(stage, 10, 1.3, PANEL, 21)
	local function lane(angle: number): CFrame
		local function spot(a: number): Vector3
			return v(3 + math.cos(a) * 14, 0, -14 + math.sin(a) * 9.5)
		end
		return CFrame.lookAt(spot(angle), spot(angle + 0.05))
	end
	return {
		sky = STORM,
		update = function(time)
			-- Twelve seconds of running, then a break of five together in the middle.
			local clock = time % 17
			local pause = smooth(12, 13, clock) * (1 - smooth(16, 17, clock))
			local angle = math.min(clock, 12.5) * 1.35 + 0.6
			local rest = if cuddle then v(3, 4, -14) else v(-1.5, 0, -10)
			local place = lane(angle):Lerp(CFrame.new(rest) * CFrame.Angles(0, CAMERA, 0), pause)
			local running = 1 - pause
			Props.posePerson(
				thief,
				place,
				time,
				running,
				if running > 0.5 then 1 else 0.4,
				if running > 0.5 then 1 else 0.4
			)
			dna.at = place * CFrame.new(0, 7.2, 0) * CFrame.Angles(0, time * 3, 0.15)
			local seat = if cuddle then v(4, 0, -7) else v(8.5, 0, -9)
			local behind = lane(angle - 0.95 + math.sin(time * 2) * 0.12)
			local home = CFrame.new(seat)
				* CFrame.Angles(0, if cuddle then 0.3 else CAMERA - 0.4, 0)
			BrickActor.pose(hunter, behind:Lerp(home, pause), time, running, 14)
			Props.posePuffs(dust, behind.Position + v(0, 0.8, 0), v(0, 4, 0), time, 0.7)
			if pause > 0.3 and not cuddle then
				Props.posePuffs(steam, v(3, 3.5, -14), v(0, 6, 0), time, 2)
			else
				Props.hideSwarm(steam)
			end
			for index, group in hearts.groups do
				local share = (time * 0.5 + index / #hearts.groups) % 1
				local seed = hearts.seeds[index]
				group.at = CFrame.new(
					hunter.body.at.Position + v(seed.X * 4, 4 + share * 9, seed.Z * 3)
				) * CFrame.Angles(0, math.sin(time * 2 + index) * 0.5, 0)
			end
		end,
	}
end

-- Studio of the show for the opening: a turning globe of bricks with a ring of light.
function Scenes.intro(stage: Stage.Stage, at0: CFrame): (time: number) -> ()
	local globe, ring, bars =
		Stage.group(stage, AWAY), Stage.group(stage, AWAY), Stage.group(stage, AWAY)
	local radius = 7
	for i = -4, 4 do
		local y = i / 4.6 * radius
		local around = math.sqrt(radius ^ 2 - y ^ 2)
		local count = math.max(5, math.round(around * 2.6))
		for j = 1, count do
			local angle = j / count * TAU
			local land = math.noise(math.cos(angle) * 1.3 + 4, y * 0.3, math.sin(angle) * 1.3)
				> 0.02
			local spot = CFrame.new(0, y, 0)
				* CFrame.Angles(0, angle, 0)
				* CFrame.new(0, 0, -around)
			local tone = if land then LIME:Lerp(rgb(40, 160, 90), 0.4) else rgb(40, 110, 240)
			local size = v(TAU * around / count * 0.97, 1.46, if land then 1.7 else 1.1)
			Stage.add(stage, globe, size, spot, tone:Lerp(WHITE, (i + j) % 3 * 0.06))
		end
	end
	for i = 1, 26 do
		local spot = CFrame.Angles(0, i / 26 * TAU, 0) * CFrame.new(0, 0, -11)
		Stage.add(stage, ring, v(2.4, 0.5, 1.2), spot, if i % 3 == 0 then WHITE else RED, nil, true)
	end
	for i = -9, 9 do
		local tall = 16 + math.abs(i) * 2.4
		local tone = rgb(20, 40, 130):Lerp(rgb(70, 60, 200), i % 2 * 0.6)
		Stage.box(stage, bars, v(4.6, tall, 2), v(i * 5, tall / 2 - 16, -26 + math.abs(i)), tone)
		Stage.box(stage, bars, v(4.8, 0.5, 2.2), v(i * 5, tall - 16, -26 + math.abs(i)), CYAN, true)
	end
	bars.at = at0
	return function(time)
		local pop = 1 - (1 - math.clamp(time / 1.2, 0, 1)) ^ 3
		local place = at0 * CFrame.new(0, (1 - pop) * -16, 0)
		globe.at = place * CFrame.Angles(0.35, time * 1.1, 0)
		ring.at = place * CFrame.Angles(0.4 + math.sin(time) * 0.1, -time * 1.6, 0.25)
	end
end

-- Takes several frames, because the creatures have many bricks.
function Scenes.build(stage: Stage.Stage, story: Story): Scene
	local builder = BUILDERS[story.scene]
	assert(builder, `no scene {story.scene}`)
	return builder(stage, story)
end

return Scenes
