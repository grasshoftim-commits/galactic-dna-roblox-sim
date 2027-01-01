--!strict
-- Frame for the big shows in Show.Finales. Each of them is a place of its own in which the core climbs
-- through the rarities in its own way, until the creature breaks out. The place stays behind
-- Show.Result. A show only says what it looks like, what happens at every rarity and how it bursts.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Creatures = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Creatures)

local Core = require(script.Parent.Core)
local Director = require(script.Parent.Director)
local Kit = require(script.Parent.Kit)
local Ladder = require(script.Parent.Ladder)
local Realm = require(script.Parent.Realm)
local Result = require(script.Parent.Result)
local Score = require(script.Parent.Score)

-- Seconds since the show began.
export type Clock = {
	intro: number, -- the first rarity
	pace: number, -- between two of them
	last: number, -- the last rarity
	boom: number, -- the creature breaks out
	seconds: number, -- the end
}
export type Set = {
	stage: Kit.Stage,
	core: Core.Core,
	folder: Folder, -- lives until the result is closed
	rank: number,
	clock: Clock,
	colors: { Color3 }, -- of all rarities on the way
	color: Color3, -- of the result
	realm: Realm.Realm, -- of the home world
	random: Random,
	thrift: number, -- share of the effects that this device gets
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
}
-- Camera shots with their times in seconds.
export type Scene = {
	bed: string,
	sky: Color3,
	glow: number?,
	shots: { Director.Shot },
	rung: (index: number, color: Color3, power: number) -> (), -- power runs up to 1
	boom: () -> (),
	-- In every frame, also behind the result.
	step: (time: number, passed: number) -> (),
}
export type Make = (set: Set) -> Scene

local BASE = Kit.BASE
local INTRO, CLIMB, AFTER = 1.5, 3.9, 1
local FLOOD = 0.28

local Finale = {}

Finale.GROUND = -3.5 -- height of the floor, as in the city

-- When something at `at` was hit: 1 at the blow, then it fades.
function Finale.echo(time: number, at: number, speed: number): number
	return if time < at then 0 else math.exp(-speed * (time - at))
end

function Finale.act(
	stage: Kit.Stage,
	core: Core.Core,
	reveal: Result.Reveal,
	rank: number,
	make: Make
): Kit.Act
	local tier = reveal.def.tier
	local rungs = Ladder.rungs(tier)
	local count = #rungs
	local colors: { Color3 } = {}
	for index, rung in rungs do
		colors[index] = Creatures.RARITY_COLORS[rung]
	end
	local pace = math.clamp(CLIMB / count, 0.38, 0.6)
	local last = INTRO + (count - 1) * pace
	local boom = last + 0.9 + rank * 0.04
	local clock: Clock =
		{ intro = INTRO, pace = pace, last = last, boom = boom, seconds = boom + AFTER }
	local color = stage.color
	local thrift = if UserInputService.TouchEnabled then 0.55 else 1

	local scene: Scene
	local counter: Ladder.Counter
	local born, movedAt = 0, 0
	local function run(time: number)
		local passed = math.clamp(time - movedAt, 0, 0.1)
		movedAt = time
		scene.step(time, passed)
	end

	local beats: { Director.Beat } = {}
	local function beat(at: number, action: () -> ())
		table.insert(beats, { at = at / clock.seconds, run = action })
	end
	for index, tint in colors do
		beat(INTRO + (index - 1) * pace, function()
			local power = index / count
			core.glow(tint)
			counter.climb(index, pace * 0.9)
			Kit.hit(stage, 0.3 + power * 0.8)
			Score.play("bell", 0.45, 0.7 + index * 0.08)
			scene.rung(index, tint, power)
		end)
	end
	beat(last + pace, function()
		counter.land(color)
		core.glow(color)
		core.feed(true)
		Score.play("slam", 0.4)
		Kit.hit(stage, 0.8)
	end)
	beat(boom, function()
		counter.close()
		core.feed(false)
		Kit.flash(stage, color, 0.5)
		Kit.hit(stage, 1.9)
		Kit.speedLines(stage.root, color)
		Score.play("nova", 0.9)
		scene.boom()
	end)
	beat(clock.seconds - FLOOD, function()
		Core.flood(stage, color, FLOOD)
	end)

	local story: Director.Story
	story = {
		seconds = clock.seconds,
		plain = true,
		shots = {},
		beats = beats,
		begin = function()
			born = os.clock()
			movedAt = 0
			local folder = Instance.new("Folder")
			folder.Name = "Finale"
			folder.Parent = stage.home
			local set: Set
			set = {
				stage = stage,
				core = core,
				folder = folder,
				rank = rank,
				clock = clock,
				colors = colors,
				color = color,
				realm = Realm.of(reveal.def.planet),
				random = Random.new(),
				thrift = thrift,
				put = function(size, place, tint, material, shape)
					local part = Kit.part(folder, size, tint)
					part.CFrame = BASE * place
					if material then
						part.Material, part.Color = material, tint
					end
					if shape then
						part.Shape = shape
					end
					return part
				end,
				swarm = function(amount, create, path)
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
				end,
			}
			scene = make(set)
			for _, shot in scene.shots do
				shot.at /= clock.seconds
			end
			story.shots = scene.shots
			counter = Ladder.counter(stage, tier, reveal.odds)
			stage.sky = scene.sky
			stage.glow = scene.glow or 0.35
			Score.bed(scene.bed)
			Score.rise(if rank >= 6 then "riseHuge" else "riseWild", boom, 0.85)
			Core.open(stage, stage.themes[1].glow, 0.35)
			core.crack(0)
			run(0)
		end,
		step = function(_, time)
			counter.step()
			run(time)
		end,
		finish = function()
			core.tail(false)
			core.feed(false)
			-- The creature comes out in front of this place.
			stage.ground, stage.fresh = Finale.GROUND, true
			stage.backdrop = function()
				run(os.clock() - born)
			end
			Core.open(stage, color, 0.45)
		end,
	}
	return Director.act(stage, story)
end

return Finale
