--!strict
-- Runs a story of the fusion show: a list of camera shots, things that happen at a certain moment,
-- and a function for every frame. All times are shares of the whole story, 0 to 1, so that the
-- same story can be long for the rarest creatures and shorter for others, or only its end is told.

local Cosmos = require(script.Parent.Cosmos)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)

type Stage = Kit.Stage

-- How the camera gets to a shot. cut: at once, flow: evenly, soft: slow at both ends,
-- rush: faster and faster, brake: like a whip that stops dead.
export type Ease = "cut" | "flow" | "soft" | "rush" | "brake"
export type Shot = {
	at: number, -- when the camera is there
	look: Vector3,
	far: number, -- studs away from it
	turn: number?, -- radians around it; 0 is in front, on -Z
	high: number?, -- studs above it
	lens: number?, -- field of view
	roll: number?,
	ease: Ease?,
}
export type Beat = { at: number, run: () -> () }
export type Story = {
	seconds: number,
	bed: string?, -- quiet sound below everything
	begin: () -> (),
	shots: { Shot },
	beats: { Beat },
	step: (share: number, time: number) -> (),
	finish: (() -> ())?,
	focus: ((time: number) -> Vector3)?, -- the camera moves along with this
	plain: boolean?, -- without dust and galaxies far behind
}

local LENS = 60
local WHOOSH_FROM = 0.2 -- seconds; slower moves are silent

local EASES: { [string]: (t: number) -> number } = {
	cut = function()
		return 0
	end,
	flow = function(t)
		return t
	end,
	soft = function(t)
		return t * t * (3 - 2 * t)
	end,
	rush = function(t)
		return t ^ 3.2
	end,
	brake = function(t)
		return 1 - (1 - t) ^ 4
	end,
}

local Director = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Distances grow by factors, otherwise a zoom over a whole galaxy would jump at its near end.
local function mixFar(a: number, b: number, t: number): number
	return math.exp(mix(math.log(math.max(a, 0.1)), math.log(math.max(b, 0.1)), t))
end

local function aim(stage: Stage, story: Story, share: number, time: number)
	local shots = story.shots
	local index = 1
	while index < #shots and shots[index + 1].at <= share do
		index += 1
	end
	local a = shots[index]
	local b = shots[index + 1] or a
	local t = if b == a then 0 else math.clamp((share - a.at) / math.max(b.at - a.at, 0.001), 0, 1)
	t = EASES[b.ease or "soft"](t)
	local side = if stage.mirror then -1 else 1
	local turn = mix(a.turn or 0, b.turn or 0, t) * side
	local far = mixFar(a.far, b.far, t)
	local look = a.look:Lerp(b.look, t)
	if story.focus then
		look += story.focus(time)
	end
	stage.look = look
	stage.eye = look
		+ Vector3.new(math.sin(turn) * far, mix(a.high or 0, b.high or 0, t), -math.cos(turn) * far)
	stage.lens = mix(a.lens or LENS, b.lens or LENS, t)
	stage.roll = mix(a.roll or 0, b.roll or 0, t) * side
end

-- `from`: the share at which the story is entered; what happened before is there already.
function Director.act(stage: Stage, story: Story, from: number?): Kit.Act
	local first = from or 0
	local nextBeat = 1
	local nextShot = 2
	return {
		seconds = story.seconds * (1 - first),
		begin = function()
			stage.calm = true
			stage.tremble = 0
			if story.bed then
				Score.bed(story.bed)
			end
			if not story.plain then
				Cosmos.sky(stage.folder, stage.themes[1].glow, stage.themes[1].accent)
			end
			story.begin()
			Score.mute(true)
			while nextBeat <= #story.beats and story.beats[nextBeat].at < first do
				story.beats[nextBeat].run()
				nextBeat += 1
			end
			Score.mute(false)
			stage.jolt = 0
			aim(stage, story, first, first * story.seconds)
		end,
		update = function(passed, now)
			local share, time = first + passed * (1 - first), first * story.seconds + now
			while nextBeat <= #story.beats and story.beats[nextBeat].at <= share do
				story.beats[nextBeat].run()
				nextBeat += 1
			end
			-- Fast moves are heard and seen, without a word in the story.
			while nextShot <= #story.shots and story.shots[nextShot - 1].at <= share do
				local shot = story.shots[nextShot]
				local way = (shot.at - math.max(story.shots[nextShot - 1].at, first))
					* story.seconds
				if shot.ease == "brake" then
					Score.play("whip")
					Kit.speedLines(stage.root, Kit.WHITE)
				elseif shot.ease == "rush" and way > WHOOSH_FROM then
					Score.rise("whoosh", way)
				end
				nextShot += 1
			end
			story.step(share, time)
			aim(stage, story, share, time)
		end,
		finish = function()
			if story.finish then
				story.finish()
			end
			stage.calm = false
			stage.eye = nil
			stage.tremble, stage.roll, stage.zoom = 0, 0, 0
			stage.orbit, stage.push, stage.lift = 0, 0, 0
		end,
	}
end

return Director
