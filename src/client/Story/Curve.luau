--!strict
-- Values that change over the time of the story: curves through a few points, and springs, which give
-- every movement its weight: they start late, shoot over the goal and swing back.

export type Ease = "soft" | "flow" | "rush" | "brake" | "cut"
export type Point = { at: number, to: number, ease: Ease? } -- how it gets there
export type Spring = { at: number, speed: number }

local MOST_STEP = 1 / 60 -- seconds; springs explode with larger ones

local Curve = {}

local function eased(t: number, ease: Ease?): number
	if ease == "cut" then
		return 0
	elseif ease == "flow" then
		return t
	elseif ease == "rush" then
		return t * t * t
	elseif ease == "brake" then
		return 1 - (1 - t) ^ 3
	end
	return t * t * (3 - 2 * t)
end

function Curve.at(points: { Point }, time: number): number
	local last = points[1]
	for index = 2, #points do
		local goal = points[index]
		if time < goal.at then
			local t = math.clamp((time - last.at) / (goal.at - last.at), 0, 1)
			return last.to + (goal.to - last.to) * eased(t, goal.ease)
		end
		last = goal
	end
	return last.to
end

-- Rises within `attack` seconds before `at`, stays for `hold` and fades within `release`.
function Curve.pulse(
	time: number,
	at: number,
	attack: number,
	hold: number,
	release: number
): number
	if time < at then
		return math.clamp(1 - (at - time) / attack, 0, 1)
	end
	return math.clamp(1 - (time - at - hold) / release, 0, 1)
end

function Curve.spring(at: number?): Spring
	return { at = at or 0, speed = 0 }
end

-- `rate`: how fast, in radians per second. `damping`: 1 does not swing at all.
function Curve.follow(spring: Spring, goal: number, rate: number, damping: number, dt: number)
	local left = math.min(dt, 0.1)
	while left > 0 do
		local step = math.min(left, MOST_STEP)
		left -= step
		spring.speed += ((goal - spring.at) * rate * rate - 2 * damping * rate * spring.speed) * step
		spring.at += spring.speed * step
	end
	return spring.at
end

return Curve
