--!strict
-- What the mothership does when. It visits twice, at the start and at the end of the event, and
-- both visits run alike: at the first it drops the small UFOs, at the second it takes them back.
-- Everything only depends on the time, so late players and jumps of the clock see the right thing.

local Timeline = {}

export type Flare = { at: Vector3, size: number, wave: number } -- size 0 to 1; wave 0 to 1
export type Pose = {
	visible: boolean,
	frame: CFrame,
	scale: number,
	open: number, -- the hatch: 0 shut, 1 open
	rush: number, -- 0 to 1 while it accelerates away
	flare: Flare?,
}

Timeline.HOME = Vector3.new(0, 195, -40)
Timeline.HATCH = Timeline.HOME - Vector3.new(0, 11, 0) -- small UFOs come from inside the hull
Timeline.AWAY = Vector3.new(0.13, 0.2, -1).Unit -- between the big planets in the north
Timeline.DISTANCE = 900

-- Seconds since the beginning of a visit.
Timeline.VISIT = 16
Timeline.POP = 0.9 -- the light is brightest and the ship comes out of it
Timeline.ARRIVED = 2.2
Timeline.OPENS = 2.2
Timeline.SHUTS = 11.4
Timeline.TURNS = 12
Timeline.GOES = 13.2
Timeline.GONE = 14.8

local function smooth(value: number): number
	local t = math.clamp(value, 0, 1)
	return t * t * (3 - 2 * t)
end
Timeline.smooth = smooth

-- A little too big before it settles.
local function pop(value: number): number
	local t = math.clamp(value, 0, 1) - 1
	return 1 + 2.4 * t ^ 3 + 1.4 * t ^ 2
end

local function flareAt(seconds: number, peak: number, over: number): number
	return if seconds < peak
		then math.clamp(1 - (peak - seconds) / 0.8, 0, 1) ^ 2
		else (1 - math.clamp((seconds - peak) / (over - peak), 0, 1)) ^ 2
end

-- Seconds since the beginning of the visit, nil between the two.
function Timeline.visit(elapsed: number, left: number): number?
	if left < Timeline.VISIT then
		return Timeline.VISIT - left
	end
	return if elapsed >= 0 and elapsed < Timeline.VISIT then elapsed else nil
end

function Timeline.pose(seconds: number): Pose
	local T = Timeline
	local turn = smooth((seconds - T.TURNS) / (T.GOES - T.TURNS))
	local rush = math.clamp((seconds - T.GOES) / (T.GONE - T.GOES), 0, 1)
	-- Takes a run-up before it goes.
	local way = T.DISTANCE * rush ^ 2.6 - 16 * turn * (1 - rush)
	local bob = Vector3.new(0, math.sin(seconds * 1.1) * 1.6, 0) * (1 - turn)
	local lean = CFrame.fromAxisAngle(T.AWAY:Cross(-Vector3.yAxis).Unit, math.rad(22) * turn)
	local spin = CFrame.Angles(0, seconds * 0.09 + turn * 1.9, 0)

	local flare: Flare? = nil
	if seconds < T.ARRIVED + 0.8 then
		flare = {
			at = T.HOME,
			size = flareAt(seconds, T.POP, T.ARRIVED + 0.4),
			wave = math.clamp((seconds - T.POP) / (T.ARRIVED + 0.8 - T.POP), 0, 1),
		}
	elseif seconds > T.GONE - 0.8 then
		flare = {
			at = T.HOME + T.AWAY * T.DISTANCE,
			size = 0.6 * flareAt(seconds, T.GONE, T.VISIT - 0.1),
			wave = math.clamp((seconds - T.GONE) / (T.VISIT - 0.1 - T.GONE), 0, 1),
		}
	end
	return {
		visible = seconds > T.POP and seconds < T.GONE,
		frame = CFrame.new(T.HOME + bob + T.AWAY * way) * lean * spin,
		scale = pop((seconds - T.POP) / (T.ARRIVED - T.POP)) * (1 - 0.7 * rush ^ 2),
		open = smooth((seconds - T.OPENS) / 0.8) - smooth((seconds - T.SHUTS) / 0.6),
		rush = rush,
		flare = flare,
	}
end

return Timeline
