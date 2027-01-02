--!strict
-- The place of a fusion show: one world of its own, from the first brick of DNA to the board with the
-- result. In its middle stands a machine, a kettle, a crater, an egg ... in which the DNA melts
-- together (Show.Mix). Then the core climbs through the rarities in there, each of them wakes up more of the
-- place, and at the end the creature breaks out. Show.Places has all of them; a place only says what
-- it looks like and what happens at every moment.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creatures = require(ReplicatedStorage:WaitForChild("Shared").Creatures)

local Core = require(script.Parent.Core)
local Director = require(script.Parent.Director)
local Kit = require(script.Parent.Kit)
local Ladder = require(script.Parent.Ladder)
local Props = require(script.Parent.Props)
local Result = require(script.Parent.Result)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)

-- Seconds since the place was opened; what is not known yet lies far in the future.
export type Clock = {
	start: number, -- the result is known, the climb begins
	intro: number, -- the first rarity
	pace: number, -- between two of them
	last: number, -- the last rarity
	boom: number, -- the creature breaks out
}
export type Set = {
	stage: Kit.Stage,
	core: Core.Core,
	folder: Folder, -- lives until the show is over
	clock: Clock,
	random: Random,
	thrift: number, -- share of the effects that this device gets
	-- These are known when the climb begins.
	rank: number,
	big: boolean, -- strong enough for the whole spectacle
	color: Color3, -- of the result
	-- During the mixing it runs from 0 to 1, then it stays there.
	stir: number,
	power: number, -- how far the climb has come, 0 to 1
	-- Made in Blender; `x`, `z` on the floor, `y` above it, `turn` in degrees, 0 looks at the camera.
	stand: (
		name: string,
		x: number,
		y: number,
		z: number,
		scale: number?,
		turn: number?
	) -> Props.Prop,
	move: (name: string, scale: number?) -> Props.Prop, -- hidden until it is put somewhere
	-- Everything around the floor.
	land: (color: Color3, material: Enum.Material, y: number?) -> Part,
	-- Mountains all along the horizon, or clouds.
	ridge: (color: Color3, material: Enum.Material, clouds: boolean?) -> (),
	-- A part that stands still; it shines without a material.
	put: (
		size: Vector3,
		place: CFrame,
		color: Color3,
		material: Enum.Material?,
		shape: Enum.PartType?
	) -> Part,
	-- Many parts on their ways. Returns what moves them.
	swarm: (
		count: number,
		make: (index: number) -> Part,
		path: (index: number, time: number) -> CFrame
	) -> (time: number) -> (),
	-- The same for things that fly out of `at` from the boom on, again and again.
	spray: (
		count: number,
		make: (index: number) -> Part,
		at: Vector3,
		out: number,
		up: number
	) -> (time: number) -> (),
	bolt: (from: Vector3, to: Vector3, color: Color3, wide: number) -> (), -- lightning
	pillar: (at: Vector3) -> (time: number) -> (), -- light that shoots up at the boom
}
-- Shots: `at` is the share of that part of the show.
export type Scene = {
	bed: string,
	sky: Color3,
	glow: number?,
	heart: Vector3, -- where the DNA comes together
	seat: (time: number) -> (Vector3, number), -- where the core is afterwards, and its radius
	mixing: { Director.Shot },
	climb: { Director.Shot },
	-- `at` 0 to 1: until the creature breaks out, 1 to 2: afterwards.
	burst: { Director.Shot }?,
	tell: (() -> ())?, -- the result is known now
	rung: (index: number, color: Color3, power: number) -> (), -- power runs up to 1
	boom: () -> (),
	-- In every frame, also behind the result.
	step: (time: number, passed: number) -> (),
}
export type Make = (set: Set) -> Scene

export type Place = {
	heart: Vector3,
	shots: { Director.Shot }, -- of the mixing
	stir: (share: number) -> (),
	step: () -> (),
	hold: (since: number) -> (), -- the core, seconds after it was made
	tell: (reveal: Result.Reveal, rank: number) -> (),
	climb: () -> Kit.Act,
	burst: () -> Kit.Act,
	skip: () -> (), -- as if all of it had happened
	folder: Folder,
	close: () -> (),
}

local V = Vector3.new
local BASE, WHITE = Kit.BASE, Kit.WHITE
local TIMES = Timing.PLACE
local NEVER = 1e6
local TAU = math.pi * 2
local TUBE = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.pi / 2)
local HIDDEN = CFrame.new(0, -3000, 0)
local FLOOD = 0.28
local RIDGE = 34 -- mountains on the horizon
local ON_CORNER = CFrame.fromAxisAngle(V(1, 0, -1).Unit, math.atan(math.sqrt(2)))

local Place = {}

local GROUND = -3.5
Place.GROUND = GROUND -- height of the floor

-- When something at `at` was hit: 1 at the blow, then it fades.
function Place.echo(time: number, at: number, speed: number): number
	return if time < at then 0 else math.exp(-speed * (time - at))
end

-- On a circle around the middle of the place; 0 degrees is in front, 180 behind.
function Place.around(degrees: number, radius: number, y: number?): Vector3
	local angle = math.rad(degrees)
	return V(math.sin(angle) * radius, GROUND + (y or 0), 8 - math.cos(angle) * radius)
end

-- Colours in the sky are drawn with more contrast than they have; this one looks like `color` there.
function Place.sky(color: Color3): Color3
	local function raise(value: number): number
		return 0.17 + value * 0.37
	end
	return Color3.new(raise(color.R), raise(color.G), raise(color.B))
end

-- `native`: it is the world of both parents, so their own effects fit as well.
function Place.open(stage: Kit.Stage, core: Core.Core, make: Make, native: boolean): Place
	local folder = Instance.new("Folder")
	folder.Name = "Place"
	folder.Parent = stage.home
	local props = Props.new(folder)
	local thrift = if UserInputService.TouchEnabled then 0.55 else 1
	local clock: Clock = { start = NEVER, intro = NEVER, pace = 1, last = NEVER, boom = NEVER }
	local random = Random.new()
	local born, movedAt = os.clock(), 0

	local function put(
		size: Vector3,
		place: CFrame,
		tint: Color3,
		material: Enum.Material?,
		shape: Enum.PartType?
	): Part
		local part = Kit.part(folder, size, tint)
		part.CFrame = BASE * place
		if material then
			part.Material, part.Color = material, tint
		end
		if shape then
			part.Shape = shape
		end
		return part
	end
	local function swarm(
		amount: number,
		create: (index: number) -> Part,
		path: (index: number, time: number) -> CFrame
	): (time: number) -> ()
		local parts: { BasePart } = {}
		for index = 1, math.round(amount * thrift) do
			parts[index] = create(index)
		end
		return function(time)
			local places: { CFrame } = {}
			for index = 1, #parts do
				places[index] = BASE * path(index, time)
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end
	end

	local set: Set
	set = {
		stage = stage,
		core = core,
		folder = folder,
		clock = clock,
		random = random,
		thrift = thrift,
		rank = 1,
		big = false,
		color = stage.color,
		stir = 0,
		power = 0,
		stand = function(name, x, y, z, scale, turn)
			local place = CFrame.new(x, GROUND + y, z) * CFrame.Angles(0, math.rad(turn or 0), 0)
			return props.stand(name, place, scale or 1)
		end,
		move = function(name, scale)
			return props.move(name, scale or 1)
		end,
		land = function(color, material, y)
			local size = V(920, 2, 920)
			return put(size, CFrame.new(0, GROUND - 1 + (y or -1.2), 0), color, material)
		end,
		ridge = function(color, material, clouds)
			for index = 1, RIDGE do
				local near = index % 2 == 0
				local size = random:NextNumber(0.75, 1.25) * (if near then 95 else 146)
				local angle = (index + random:NextNumber(-0.3, 0.3)) / RIDGE * TAU
				local far = if near then 330 else 400
				local at = V(math.sin(angle) * far, GROUND - size * 0.12, math.cos(angle) * far)
				local shade = color:Lerp(Kit.BLACK, if near or clouds then 0.1 else 0.35)
				if clouds then
					put(V(1, 1, 1) * size, CFrame.new(at), shade, material, Enum.PartType.Ball)
				else
					-- A cube that stands on its corner.
					local turn = CFrame.Angles(0, random:NextNumber(0, TAU), 0)
					put(V(1, 1, 1) * size, CFrame.new(at) * turn * ON_CORNER, shade, material)
				end
			end
		end,
		put = put,
		swarm = swarm,
		spray = function(count, create, at, out, up)
			local life = up / 21 * 1.15
			return swarm(count, create, function(index, time)
				local since = time - clock.boom - index / count * life
				if since < 0 then
					return HIDDEN
				end
				local age = since % life
				local angle = index * 2.399 + math.floor(since / life)
				local wide = out * (0.35 + index * 7 % 10 / 10)
				return CFrame.new(
					at.X + math.cos(angle) * wide * age,
					math.max(
						at.Y + up * (0.7 + index % 4 * 0.1) * age - 21 * age * age,
						GROUND + 0.4
					),
					at.Z + math.sin(angle) * wide * age
				) * CFrame.Angles(age * 5 + index, age * 7, index)
			end)
		end,
		bolt = function(from, to, color, wide)
			local last = from
			local steps = 7
			local way = to - from
			for index = 1, steps do
				local goal = from + way * (index / steps)
				if index < steps then
					goal += random:NextUnitVector() * way.Magnitude * 0.075
				end
				local size = V(wide, wide, (goal - last).Magnitude + wide * 0.5)
				local part = put(size, CFrame.lookAt((last + goal) / 2, goal), color)
				task.delay(0.1 + random:NextNumber(0, 0.12), part.Destroy, part)
				last = goal
			end
		end,
		pillar = function(at)
			local layers: { Part } = {}
			for layer = 1, 3 do
				layers[layer] = put(V(160, 1, 1), CFrame.new(at) * STANDING, WHITE, nil, TUBE)
				layers[layer].Transparency = 1
			end
			return function(time)
				local after = time - clock.boom
				for layer, part in layers do
					if after < 0 or after > 1.8 then
						part.Transparency = 1
						continue
					end
					local wide = (7 + layer * 6)
						* math.min(after / 0.15, 1)
						* (1 - Kit.smooth(0.5, 1.8, after) * 0.9)
					part.Size = V(160, wide, wide)
					part.Color = Kit.dim(set.color:Lerp(WHITE, (3 - layer) * 0.35))
					part.Transparency = 0.25 + layer * 0.2
				end
			end
		end,
	}
	local scene = make(set)
	stage.sky = Place.sky(scene.sky)
	stage.glow = scene.glow or 0.35
	stage.calm = true

	-- What the climb needs to know, set by `tell`.
	local tier, odds = 1, 1
	local colors: { Color3 } = {}
	local counter: Ladder.Counter? = nil
	local lastShot = scene.mixing[#scene.mixing]
	local fusedAt = 0

	local function now(): number
		return os.clock() - born
	end
	local function step()
		local time = now()
		local passed = math.clamp(time - movedAt, 0, 0.1)
		movedAt = time
		scene.step(time, passed)
		props.step()
	end
	local function hold(since: number)
		local time = now()
		if since <= 0 then
			fusedAt = time
		end
		if time >= clock.boom then
			return
		end
		local goal, radius = scene.seat(time)
		local grown = math.max(Kit.overshoot((time - fusedAt) / 0.3), 0.05)
		core.step(
			scene.heart:Lerp(goal, Kit.smooth(0.25, 0.8, time - fusedAt)),
			radius * (1 + set.power * 0.35) * grown
		)
	end
	local function carried(shots: { Director.Shot }): { Director.Shot }
		-- The camera goes on from where it is.
		local first = table.clone(lastShot)
		first.at = 0
		local list = { first }
		table.move(shots, 1, #shots, 2, list)
		lastShot = list[#list]
		return list
	end

	local function rung(index: number)
		set.power = index / #colors
		core.glow(colors[index])
		scene.rung(index, colors[index], set.power)
	end

	return {
		heart = scene.heart,
		shots = scene.mixing,
		folder = folder,
		step = step,
		hold = hold,
		stir = function(share)
			set.stir = share
		end,
		tell = function(reveal, rank)
			tier, odds = reveal.def.tier, reveal.odds
			for index, one in Ladder.rungs(tier) do
				colors[index] = Creatures.RARITY_COLORS[one]
			end
			set.rank, set.big = rank, rank >= TIMES.big
			set.color = stage.color
			if scene.tell then
				scene.tell()
			end
		end,
		climb = function()
			local count = #colors
			local times = if set.big then TIMES.long else TIMES.short
			local pace = math.clamp(times.climb / count, times.least, times.most)
			local last = times.intro + (count - 1) * pace
			local seconds = last + pace + times.hold
			local beats: { Director.Beat } = {}
			local function beat(at: number, action: () -> ())
				table.insert(beats, { at = at / seconds, run = action })
			end
			for index = 1, count do
				beat(times.intro + (index - 1) * pace, function()
					local power = index / count
					rung(index)
					if counter then
						counter.climb(index, pace * 0.9)
					end
					Kit.hit(stage, 0.25 + power * 0.7)
					Score.play("bell", 0.45, 0.7 + index * 0.08)
				end)
			end
			beat(last + pace, function()
				if counter then
					counter.land(set.color)
				end
				core.glow(set.color)
				core.feed(true)
				Score.play("slam", 0.4)
				Kit.hit(stage, 0.8)
			end)
			return Director.act(stage, {
				seconds = seconds,
				shots = carried(scene.climb),
				beats = beats,
				begin = function()
					local time = now()
					clock.start = time
					clock.intro, clock.pace, clock.last = time + times.intro, pace, time + last
					counter = Ladder.counter(stage, tier, odds)
					Score.rise(
						if set.rank >= 6 then "riseHuge" else "riseWild",
						seconds + times.tension,
						0.8
					)
					core.crack(0)
				end,
				step = function()
					if counter then
						counter.step()
					end
					step()
					hold(1)
				end,
			})
		end,
		burst = function()
			local times = if set.big then TIMES.long else TIMES.short
			local boom = times.tension + (if set.big then set.rank * 0.04 else 0)
			local seconds = boom + times.after
			local function at(time: number): number
				return time / seconds
			end
			local heart = scene.seat(0)
			local list: { Director.Shot } = if set.big and scene.burst
				then scene.burst
				else {
					{ at = 1, look = heart, far = 32, high = 2, lens = 50, ease = "rush" },
					{
						at = 1.25,
						look = V(0, 8, 4),
						far = 64,
						high = -3,
						lens = 74,
						ease = "brake",
					},
				}
			local shots = carried(list)
			for index = 2, #shots do
				local shot = table.clone(shots[index])
				shot.at =
					at(if shot.at <= 1 then shot.at * boom else boom + (shot.at - 1) * times.after)
				shots[index] = shot
			end
			table.insert(shots, { at = 1, look = V(0, 3, 0), far = 46, high = 1, lens = 60 })
			return Director.act(stage, {
				seconds = seconds,
				shots = shots,
				beats = {
					{
						at = at(boom),
						run = function()
							clock.boom = now()
							if counter then
								counter.close()
							end
							core.feed(false)
							core.burst()
							Kit.flash(stage, set.color, 0.5)
							Kit.hit(stage, if set.big then 1.9 else 1)
							Kit.speedLines(stage.root, set.color)
							Score.play("nova", if set.big then 0.9 else 0.5)
							scene.boom()
						end,
					},
					{
						at = at(seconds - FLOOD),
						run = function()
							Core.flood(stage, set.color, FLOOD)
						end,
					},
				},
				begin = function()
					clock.boom = now() + boom
				end,
				step = function()
					step()
					hold(1)
				end,
				finish = function()
					core.tail(false)
					-- The creature comes out in front of all this.
					stage.ground, stage.fresh = GROUND, true
					stage.backdrop = step
					stage.calm = not native
					Core.open(stage, set.color, 0.45)
				end,
			})
		end,
		skip = function()
			local time = now()
			clock.start, clock.intro, clock.last, clock.boom = time, time, time, time
			Score.mute(true)
			for index = 1, #colors do
				rung(index)
			end
			scene.boom()
			Score.mute(false)
			stage.sky, stage.glow = Place.sky(scene.sky), scene.glow or 0.35
			stage.ground, stage.fresh = GROUND, true
			stage.backdrop = step
			stage.calm = not native
		end,
		close = props.close,
	}
end

-- Shots for most places; `high` is where the machine has its heart.
function Place.mixing(high: number, side: number?): { Director.Shot }
	local way = side or 1
	return {
		{ at = 0, look = V(0, high - 4, 8), far = 72, turn = way * 0.75, high = 16, lens = 58 },
		{ at = 0.55, look = V(0, high - 3, 8), far = 50, turn = way * 0.1, high = 5, lens = 62 },
		{ at = 1, look = V(0, high - 2, 8), far = 42, turn = way * -0.4, high = -3, lens = 62 },
	}
end

function Place.climbing(high: number, side: number?): { Director.Shot }
	local way = side or 1
	return {
		{
			at = 0.5,
			look = V(0, high, 8),
			far = 50,
			turn = way * 0.25,
			high = -5,
			lens = 62,
			ease = "flow",
		},
		{
			at = 1,
			look = V(0, high + 1, 8),
			far = 38,
			turn = way * 0.55,
			high = 9,
			lens = 60,
			roll = 0.07,
			ease = "flow",
		},
	}
end

-- Calls `act` for the lights that this rarity wakes up, out of `count` in the whole place.
function Place.wake(
	before: number,
	power: number,
	count: number,
	act: (index: number) -> ()
): number
	local goal = math.ceil(power * count)
	for index = before + 1, goal do
		act(index)
	end
	return math.max(before, goal)
end

Place.TAU = TAU

return Place
