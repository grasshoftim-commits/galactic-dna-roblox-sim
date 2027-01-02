--!strict
-- Landscapes, vehicles, people and effects for the scenes of the news. The camera looks to -Z.

local Stage = require(script.Parent.Stage)

type Stage = Stage.Stage
type Group = Stage.Group

export type Person = {
	body: Group,
	head: Group,
	legs: { Group },
	arms: { Group },
}
export type Bolt = { groups: { Group }, parts: { Part } }
export type Swarm = {
	groups: { Group },
	seeds: { Vector3 }, -- three random numbers from -1 to 1 for every piece
}

local Props = {}

local rgb = Color3.fromRGB
local v = Vector3.new
local TAU = math.pi * 2
local AWAY = Stage.AWAY
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()
local METAL, DARK, PANEL = rgb(86, 94, 138), rgb(34, 38, 58), rgb(225, 232, 245)
local CYAN, RED, GOLD, ORANGE =
	rgb(70, 225, 255), rgb(235, 50, 70), rgb(255, 205, 60), rgb(255, 140, 40)

Props.CAMERA, Props.RIGHT, Props.LEFT = math.pi, -math.pi / 2, math.pi / 2 -- directions to look to
Props.COLORS = { CYAN, GOLD, rgb(255, 80, 200), rgb(120, 255, 90), ORANGE, rgb(165, 95, 255) }

function Props.at(x: number, y: number, z: number, yaw: number?): CFrame
	return CFrame.new(x, y, z) * CFrame.Angles(0, yaw or 0, 0)
end

function Props.smooth(from: number, to: number, value: number): number
	local t = math.clamp((value - from) / (to - from), 0, 1)
	return t * t * (3 - 2 * t)
end

---------------------------------------------------------------------------
-- Landscape

-- Floor of big tiles, blocky mountains behind it, stars and a planet in the sky.
function Props.landscape(
	stage: Stage,
	floor: Color3,
	rock: Color3,
	glow: Color3,
	seed: number,
	peaks: number? -- height of the mountains, 0 for none
)
	local random = Random.new(seed)
	local land = Stage.group(stage)
	Stage.box(stage, land, v(220, 4, 110), v(0, -2.1, -30), floor:Lerp(BLACK, 0.25))
	for x = -4, 3 do
		for z = -3, 1 do
			local tone = floor:Lerp(WHITE, random:NextNumber(0, 0.1))
			Stage.box(stage, land, v(11.6, 0.3, 11.6), v(x * 12 + 6, -0.12, z * 12), tone)
		end
	end
	local height = peaks or 16
	if height > 0 then
		for i = 0, 10 do
			local x = -66 + i * 12.5 + random:NextNumber(-3, 3)
			local tall = height * random:NextNumber(0.55, 1.15)
			local wide = random:NextNumber(15, 21)
			local z = -58 + random:NextNumber(-6, 4)
			local layers = 4
			for layer = 0, layers - 1 do
				local size = wide * (1 - layer / layers)
				local tone = rock:Lerp(WHITE, layer * 0.07):Lerp(BLACK, random:NextNumber(0, 0.15))
				local step = tall / layers
				local place = v(x + random:NextNumber(-1, 1), step * (layer + 0.5), z)
				Stage.box(stage, land, v(size, step, size), place, tone)
				if layer == layers - 1 then
					local cap = v(size * 1.1, step * 0.2, size * 1.1)
					Stage.box(stage, land, cap, place + v(0, step * 0.55, 0), glow, true)
				end
			end
		end
	end
	for _ = 1, 34 do
		local size = random:NextNumber(0.4, 1)
		local place = v(random:NextNumber(-85, 75), random:NextNumber(18, 66), -108)
		Stage.box(stage, land, v(size, size, size), place, WHITE:Lerp(glow, 0.3), true)
	end
	Stage.ball(stage, land, 20, v(34, 46, -104), glow:Lerp(BLACK, 0.35))
	Stage.disc(stage, land, 16, 0.8, v(34, 46, -104), glow:Lerp(WHITE, 0.3))
end

---------------------------------------------------------------------------
-- People

function Props.person(stage: Stage, shirt: Color3, trousers: Color3, skin: Color3): Person
	local person: Person = {
		body = Stage.group(stage, AWAY),
		head = Stage.group(stage, AWAY),
		legs = { Stage.group(stage, AWAY), Stage.group(stage, AWAY) },
		arms = { Stage.group(stage, AWAY), Stage.group(stage, AWAY) },
	}
	Stage.box(stage, person.body, v(2, 2.1, 1.1), v(0, 0, 0), shirt)
	Stage.box(stage, person.body, v(2.05, 0.3, 1.15), v(0, -0.95, 0), DARK)
	Stage.box(stage, person.head, v(1.3, 1.25, 1.2), v(0, 0.65, 0), skin)
	for _, side in { -1, 1 } do
		Stage.box(stage, person.head, v(0.22, 0.34, 0.08), v(side * 0.3, 0.75, -0.62), DARK)
	end
	Stage.box(stage, person.head, v(0.5, 0.12, 0.08), v(0, 0.33, -0.62), rgb(150, 50, 50))
	for index = 1, 2 do
		Stage.box(stage, person.legs[index], v(0.92, 2, 1), v(0, -1, 0), trousers)
		Stage.box(stage, person.legs[index], v(0.95, 0.4, 1.3), v(0, -1.85, -0.15), DARK)
		Stage.box(stage, person.arms[index], v(0.8, 1.5, 0.9), v(0, -0.6, 0), shirt)
		Stage.box(stage, person.arms[index], v(0.78, 0.6, 0.85), v(0, -1.6, 0), skin)
	end
	return person
end

function Props.lab(stage: Stage, person: Person) -- coat and wild hair of a researcher
	Stage.box(stage, person.body, v(2.2, 1.9, 0.3), v(0, -0.2, 0.55), PANEL)
	for _, x in { -0.5, 0, 0.5 } do
		local turn = CFrame.new(x, 1.45, 0.1) * CFrame.Angles(0.3, 0, -x)
		Stage.add(stage, person.head, v(0.5, 0.8, 0.9), turn, rgb(235, 235, 245))
	end
	Stage.box(stage, person.head, v(1.35, 0.4, 0.12), v(0, 0.75, -0.68), CYAN, true)
end

function Props.zorp(stage: Stage): Person
	local zorp = Props.person(stage, rgb(28, 30, 40), rgb(48, 52, 68), rgb(235, 185, 140))
	Stage.box(stage, zorp.body, v(0.6, 0.45, 0.1), v(0, -0.9, -0.6), GOLD, true)
	Stage.box(stage, zorp.head, v(1.35, 0.42, 0.14), v(0, 0.78, -0.66), BLACK)
	Stage.box(stage, zorp.head, v(1.42, 0.5, 1.35), v(0, 1.35, 0), rgb(28, 30, 40))
	Stage.box(stage, zorp.head, v(1.3, 0.14, 0.9), v(0, 1.18, -0.95), rgb(28, 30, 40))
	Stage.box(stage, zorp.head, v(0.5, 0.3, 0.08), v(0, 1.4, -0.7), ORANGE, true)
	return zorp
end

-- `at` is the point between the feet. Arms: 0 hangs down, 1 is straight up.
function Props.posePerson(
	person: Person,
	at: CFrame,
	time: number,
	running: number,
	left: number?,
	right: number?
)
	local swing = math.sin(time * 11) * running
	local body = at
		* CFrame.new(0, 3.05 + math.abs(swing) * 0.3, 0)
		* CFrame.Angles(-0.15 * running, 0, 0)
	person.body.at = body
	person.head.at = body * CFrame.new(0, 1.1, 0) * CFrame.Angles(math.sin(time * 2) * 0.06, 0, 0)
	for index, side in { -1, 1 } do
		person.legs[index].at = body
			* CFrame.new(side * 0.5, -1.05, 0)
			* CFrame.Angles(swing * side * 0.9, 0, 0)
		local lift = (if index == 1 then left else right) or 0
		person.arms[index].at = body
			* CFrame.new(side * 1.42, 0.8, 0)
			* CFrame.Angles(lift * 2.9 - swing * side, 0, side * 0.08)
	end
end

---------------------------------------------------------------------------
-- Things. All of them look to -Z like the creatures.

function Props.rocket(stage: Stage): Group
	local rocket = Stage.group(stage, AWAY)
	-- Nose up; the pivot is the middle of the hull.
	Stage.disc(stage, rocket, 1.9, 7, v(0, 0, 0), PANEL)
	Stage.disc(stage, rocket, 1.95, 0.8, v(0, 2.4, 0), RED)
	Stage.disc(stage, rocket, 1.95, 0.5, v(0, -2.4, 0), CYAN, true)
	Stage.disc(stage, rocket, 1.5, 1, v(0, 4, 0), RED)
	Stage.disc(stage, rocket, 1, 1, v(0, 5, 0), RED)
	Stage.disc(stage, rocket, 0.5, 1, v(0, 6, 0), RED)
	Stage.disc(stage, rocket, 1.3, 1, v(0, -4, 0), DARK)
	for i = 0, 3 do
		local fin = CFrame.Angles(0, i / 4 * TAU + math.pi / 4, 0)
		Stage.add(stage, rocket, v(0.4, 2.6, 2), fin * CFrame.new(0, -3, -2.4), RED)
		Stage.add(stage, rocket, v(0.4, 1.2, 1.2), fin * CFrame.new(0, -4.7, -2.9), RED)
		local window = CFrame.Angles(0, i / 4 * TAU, 0) * CFrame.new(0, 0.8, -1.8)
		local turn = CFrame.Angles(0, math.pi / 2, 0)
		Stage.add(stage, rocket, v(0.4, 1.9, 1.9), window * turn, METAL, Enum.PartType.Cylinder)
		Stage.add(
			stage,
			rocket,
			v(0.6, 1.3, 1.3),
			window * turn,
			CYAN,
			Enum.PartType.Cylinder,
			true
		)
	end
	return rocket
end

-- Flame below a rocket, whose pivot is where it leaves the nozzle.
function Props.flame(stage: Stage): { Group }
	local groups: { Group } = {}
	for index, color in { rgb(255, 250, 200), GOLD, ORANGE, RED } do
		local group = Stage.group(stage, AWAY)
		local size = 1.9 - index * 0.35
		Stage.box(stage, group, v(size, size, size), v(0, 0, 0), color, true)
		table.insert(groups, group)
	end
	return groups
end

function Props.poseFlame(flame: { Group }, at: CFrame, time: number, power: number)
	for index, group in flame do
		local far = (index - 0.5 + (time * 9 + index * 0.37) % 1) * power
		group.at = if power <= 0
			then AWAY
			else at * CFrame.new(0, -far, 0) * CFrame.Angles(0, time * 7 + index, 0)
	end
end

-- Stand with an awning. `sign` decides about the colour of its stripes.
function Props.stand(stage: Stage, width: number, color: Color3): Group
	local stand = Stage.group(stage, AWAY)
	Stage.box(stage, stand, v(width, 2.6, 3), v(0, 1.3, 0), METAL)
	Stage.box(stage, stand, v(width + 0.6, 0.4, 3.6), v(0, 2.8, 0), PANEL)
	Stage.box(stage, stand, v(width + 0.1, 0.3, 3.1), v(0, 0.5, 0), color, true)
	Stage.box(stage, stand, v(width, 5, 0.3), v(0, 5, 1.6), DARK)
	for _, side in { -1, 1 } do
		Stage.box(stage, stand, v(0.4, 5, 0.4), v(side * (width / 2 - 0.2), 5, -1.4), PANEL)
	end
	local stripes = 8
	for i = 1, stripes do
		local x = (i - (stripes + 1) / 2) * (width + 1) / stripes
		local place = CFrame.new(x, 7.8, -0.4) * CFrame.Angles(-0.25, 0, 0)
		local tone = if i % 2 == 0 then PANEL else color
		Stage.add(stage, stand, v((width + 1) / stripes, 0.5, 5), place, tone)
		Stage.box(stage, stand, v((width + 1) / stripes, 0.9, 0.2), v(x, 6.8, -2.9), tone)
	end
	return stand
end

function Props.sausage(stage: Stage, group: Group, at: CFrame, size: number)
	Stage.add(
		stage,
		group,
		v(size, size * 0.34, size * 0.34),
		at,
		rgb(190, 80, 45),
		Enum.PartType.Cylinder
	)
	for _, side in { -1, 1 } do
		local ball = v(1, 1, 1) * size * 0.34
		local tip = at * CFrame.new(side * size / 2, 0, 0)
		Stage.add(stage, group, ball, tip, rgb(170, 66, 38), Enum.PartType.Ball)
	end
	for i = -2, 2 do
		local wave = at
			* CFrame.new(i * size * 0.18, size * 0.18, 0)
			* CFrame.Angles(0, if i % 2 == 0 then 0.6 else -0.6, 0)
		Stage.add(stage, group, v(size * 0.22, size * 0.06, size * 0.08), wave, GOLD, nil, true)
	end
end

function Props.duck(stage: Stage, group: Group, at: CFrame, size: number)
	local yellow = rgb(255, 215, 40)
	local function block(s: Vector3, place: Vector3, color: Color3)
		Stage.add(stage, group, s * size, at * CFrame.new(place * size), color)
	end
	block(v(0.9, 0.6, 1.3), v(0, 0.3, 0), yellow)
	block(v(0.7, 0.3, 0.4), v(0, 0.62, 0.55), yellow)
	block(v(0.7, 0.65, 0.65), v(0, 0.85, -0.35), yellow)
	block(v(0.4, 0.16, 0.35), v(0, 0.76, -0.8), ORANGE)
	block(v(0.74, 0.14, 0.12), v(0, 0.96, -0.6), BLACK)
end

function Props.banana(stage: Stage, group: Group, at: CFrame, size: number)
	for i = -2, 2 do
		local place = at
			* CFrame.new(i * 0.32 * size, i * i * 0.09 * size, 0)
			* CFrame.Angles(0, 0, i * 0.3)
		local thick = (0.42 - math.abs(i) * 0.06) * size
		Stage.add(stage, group, v(0.4 * size, thick, thick), place, rgb(255, 225, 50))
	end
	local stem = at * CFrame.new(0.8 * size, 0.55 * size, 0)
	Stage.add(stage, group, v(0.14, 0.3, 0.14) * size, stem, rgb(110, 80, 40))
end

function Props.cow(stage: Stage, group: Group)
	Stage.box(stage, group, v(2.4, 2.4, 4), v(0, 2.8, 0), PANEL)
	Stage.box(stage, group, v(2.45, 1.2, 1.3), v(0, 3.1, 0.7), DARK)
	Stage.box(stage, group, v(2.45, 1, 0.9), v(0, 2.4, -1.2), DARK)
	Stage.box(stage, group, v(1.6, 1.6, 1.5), v(0, 3.9, -2.5), PANEL)
	Stage.box(stage, group, v(1.7, 0.7, 0.5), v(0, 3.5, -3.2), rgb(255, 170, 180))
	for _, side in { -1, 1 } do
		Stage.box(stage, group, v(0.25, 0.4, 0.1), v(side * 0.45, 4.2, -3.28), DARK)
		Stage.box(stage, group, v(0.3, 0.7, 0.3), v(side * 0.6, 5, -2.4), GOLD)
		for _, z in { -1.4, 1.4 } do
			Stage.box(stage, group, v(0.7, 1.7, 0.7), v(side * 0.75, 0.85, z), PANEL)
		end
	end
	Stage.box(stage, group, v(1, 0.5, 1), v(0, 1.5, 1), rgb(255, 170, 180))
end

---------------------------------------------------------------------------
-- Effects

-- Lightning made of a few bars.
function Props.bolt(stage: Stage, pieces: number, color: Color3): Bolt
	local bolt: Bolt = { groups = {}, parts = {} }
	for _ = 1, pieces do
		local group = Stage.group(stage, AWAY)
		table.insert(bolt.parts, Stage.box(stage, group, v(0.4, 0.4, 1), Vector3.zero, color, true))
		table.insert(bolt.groups, group)
	end
	return bolt
end

function Props.poseBolt(bolt: Bolt, from: Vector3, to: Vector3, time: number, width: number)
	local count = #bolt.groups
	-- A new shape twelve times a second.
	local random = Random.new(math.floor(time * 12) + count)
	local last = from
	local spread = (to - from).Magnitude * 0.09
	for index, group in bolt.groups do
		local point = from:Lerp(to, index / count)
		if index < count then
			point += random:NextUnitVector() * spread
		end
		local size = v(width, width, (point - last).Magnitude + width * 0.6)
		bolt.parts[index].Size = size
		local up = if math.abs((point - last).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
		group.at = CFrame.lookAt((last + point) / 2, point, up)
		last = point
	end
end

function Props.hideBolt(bolt: Bolt)
	for _, group in bolt.groups do
		group.at = AWAY
	end
end

-- Many small pieces, each with its own random numbers.
function Props.swarm(
	stage: Stage,
	count: number,
	seed: number,
	draw: (group: Group, i: number) -> ()
): Swarm
	local random = Random.new(seed)
	local swarm: Swarm = { groups = {}, seeds = {} }
	for i = 1, count do
		local group = Stage.group(stage, AWAY)
		draw(group, i)
		table.insert(swarm.groups, group)
		table.insert(
			swarm.seeds,
			v(random:NextNumber(-1, 1), random:NextNumber(-1, 1), random:NextNumber(-1, 1))
		)
	end
	return swarm
end

function Props.confetti(stage: Stage, count: number, seed: number): Swarm
	return Props.swarm(stage, count, seed, function(group, i)
		local color = Props.COLORS[i % #Props.COLORS + 1]
		Stage.box(stage, group, v(0.7, 0.12, 0.5), Vector3.zero, color, true)
	end)
end

-- Everything flies out of `from` and falls down; `age` counts from the bang.
function Props.burst(swarm: Swarm, from: Vector3, age: number, power: number, spread: number)
	for index, group in swarm.groups do
		local seed = swarm.seeds[index]
		if age < 0 or age > 7 then
			group.at = AWAY
			continue
		end
		-- Quick at first, then it sails.
		local slowed = (1 - math.exp(-1.6 * age)) / 1.6
		local x, z = seed.X * spread * slowed, seed.Z * spread * 0.6 * slowed
		local y = (1.2 + seed.Y * 0.6) * power * slowed - 3.2 * age ^ 1.5
		local at = from + v(x + math.sin(age * 3 + index) * 0.5, y, z)
		group.at = CFrame.new(at.X, math.max(at.Y, 0.15), at.Z)
			* CFrame.Angles(age * 5 * seed.Z, age * 4 * seed.X, age * 3)
	end
end

function Props.hideSwarm(swarm: Swarm)
	for _, group in swarm.groups do
		group.at = AWAY
	end
end

-- Blocky clouds of smoke or dust that rise one after the other.
function Props.puffs(stage: Stage, count: number, size: number, color: Color3, seed: number): Swarm
	return Props.swarm(stage, count, seed, function(group, i)
		local part = Stage.box(stage, group, v(size, size, size), Vector3.zero, color)
		part.Transparency = 0.15 + i % 3 * 0.15
	end)
end

function Props.posePuffs(swarm: Swarm, from: Vector3, drift: Vector3, time: number, seconds: number)
	local count = #swarm.groups
	for index, group in swarm.groups do
		local seed = swarm.seeds[index]
		local share = (time / seconds + index / count) % 1
		local at = from + drift * share + seed * share * 2.5
		group.at = CFrame.new(at) * CFrame.Angles(share * 3 * seed.X, share * 4, 0)
	end
end

function Props.partyHat(stage: Stage, size: number): Group
	local hat = Stage.group(stage, AWAY)
	for i = 0, 3 do
		local color = Props.COLORS[i + 1]
		Stage.disc(
			stage,
			hat,
			(0.62 - i * 0.15) * size,
			0.42 * size,
			v(0, (0.2 + i * 0.4) * size, 0),
			color
		)
	end
	Stage.ball(stage, hat, 0.4 * size, v(0, 1.75 * size, 0), WHITE, true)
	return hat
end

return Props
