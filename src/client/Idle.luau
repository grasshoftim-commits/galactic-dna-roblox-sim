--!strict
-- What creatures do while they stand around: sniffing, scratching, stretching, sitting down ...
-- Every act only says how far the body is bent at a moment, see Gait.Act; Motion fades it in and out.

local Gait = require(script.Parent.Gait)

type Act = Gait.Act
export type Form = "quad" | "biped" | "crawl" | "snake" | "float" | "hop"
export type Temper = { lively: number, lazy: number, curious: number } -- each from 0 to 1

export type Show = {
	name: string,
	seconds: number,
	forms: { [string]: number }, -- how often this kind of body does it
	mood: string?, -- temper that likes it
	wings: boolean?, -- needs some
	play: (act: Act, t: number, share: number) -> (), -- fills an empty act
	sound: string?, -- in Sounds.GESTURES
	soundAt: number?, -- share of the time
}

local Idle = {}

local sin, abs, pi = math.sin, math.abs, math.pi

-- Goes to one side, stays there, and then to the other one.
local function both(share: number): number
	local wave = sin(share * pi * 2)
	return math.sign(wave) * abs(wave) ^ 0.4
end

local LIST: { Show } = {
	{
		name = "Look",
		seconds = 3.4,
		forms = { quad = 2, biped = 3, crawl = 1, snake = 2, float = 2, hop = 2 },
		mood = "curious",
		play = function(act, _, share)
			act.turn = both(share) * 0.85
			act.nod = 0.15 + sin(share * pi) * 0.15
		end,
	},
	{
		name = "Sniff",
		seconds = 2.8,
		forms = { quad = 3, biped = 0.5, crawl = 1, snake = 2, hop = 3 },
		mood = "curious",
		play = function(act, t)
			act.nod = -0.85 + sin(t * 15) * 0.1
			act.turn = sin(t * 2.1) * 0.4
			act.bow = 0.2
		end,
	},
	{
		name = "Graze",
		seconds = 4.6,
		forms = { quad = 3, hop = 2 },
		mood = "lazy",
		play = function(act, t)
			act.nod = -1.35 + sin(t * 3.1) * 0.12
			act.tilt = sin(t * 8) * 0.14
			act.turn = sin(t * 0.9) * 0.3
			act.bow = 0.35
			act.wag = 0.4
		end,
	},
	{
		name = "Scratch",
		seconds = 2.6,
		forms = { quad = 2.5 },
		play = function(act, t)
			act.scratch = 1
			act.sit = 0.65
			act.tilt = 0.75 + sin(t * 24) * 0.08
			act.turn = -0.4
			act.nod = -0.25
		end,
	},
	{
		name = "Shake",
		seconds = 1.3,
		forms = { quad = 2, biped = 0.8, hop = 2, crawl = 0.6, snake = 0.5 },
		mood = "lively",
		play = function(act, t)
			act.shake = 1
			act.tilt = sin(t * 24) * 0.45
			act.wag = 1
			act.spread = 0.3
		end,
	},
	{
		name = "Stretch",
		seconds = 3,
		forms = { quad = 2, hop = 1 },
		mood = "lazy",
		play = function(act, _, share)
			-- First the front goes down like a cat's, then the back makes a hump.
			if share < 0.62 then
				local deep = sin(share / 0.62 * pi) ^ 0.7
				act.bow = deep
				act.arch = -0.8 * deep
				act.nod = 0.6 * deep
				act.wag = 0.5 * deep
			end
			local high = sin((share - 0.62) / 0.38 * pi)
			act.arch = high
			act.nod = -0.5 * high
		end,
	},
	{
		name = "Reach",
		seconds = 2.8,
		forms = { biped = 2 },
		mood = "lazy",
		play = function(act, _, share)
			local high = sin(share * pi)
			act.arch = -1.6 * high
			act.nod = 0.7 * high
			act.spread = high
			act.crouch = -0.15 * high
		end,
	},
	{
		name = "Sit",
		seconds = 6.5,
		forms = { quad = 2, hop = 1.5 },
		mood = "lazy",
		play = function(act, t)
			act.sit = 1
			act.nod = 0.12
			act.turn = sin(t * 0.8) * 0.45
			act.wag = 0.6
		end,
	},
	{
		name = "Rest",
		seconds = 5,
		forms = { biped = 1, crawl = 1.5, snake = 1.5 },
		mood = "lazy",
		play = function(act, t)
			act.crouch = 0.75
			act.nod = -0.35
			act.turn = sin(t * 0.7) * 0.3
		end,
	},
	{
		name = "Yawn",
		seconds = 2.6,
		forms = { quad = 1.2, biped = 1, float = 0.6, hop = 0.8 },
		mood = "lazy",
		play = function(act, _, share)
			local wide = sin(share * pi) ^ 1.5
			act.nod = 1.1 * wide
			act.tilt = 0.3 * wide
			act.arch = -0.7 * wide
			act.spread = 0.3 * wide
		end,
	},
	{
		name = "Paw",
		seconds = 2.4,
		forms = { quad = 1.6 },
		mood = "lively",
		play = function(act, t)
			act.paw = 1
			act.nod = -0.7 + sin(t * 7) * 0.08
			act.bow = 0.15
		end,
	},
	{
		name = "Flutter",
		seconds = 1.6,
		forms = { quad = 1, biped = 2, float = 0.7 },
		mood = "lively",
		wings = true,
		play = function(act, t)
			act.spread = 0.5 + sin(t * 20) * 0.5
			act.arch = -0.5
			act.nod = 0.3
		end,
	},
	{
		name = "Clack",
		seconds = 1.8,
		forms = { crawl = 3 },
		mood = "lively",
		play = function(act, t)
			act.spread = abs(sin(t * 8))
			act.crouch = 0.3 + sin(t * 8) * 0.25
			act.nod = 0.4
		end,
	},
	{
		name = "Rise",
		seconds = 3.2,
		forms = { snake = 3 },
		play = function(act, t)
			act.nod = 0.8
			act.arch = -1
			act.turn = sin(t * 2.4) * 0.5
		end,
	},
	{
		name = "Peek",
		seconds = 2.8,
		forms = { float = 2 },
		mood = "curious",
		play = function(act, t, share)
			act.nod = -0.7
			act.tilt = both(share) * 0.7
			act.turn = sin(t * 1.6) * 0.4
		end,
	},
}
Idle.LIST = LIST

function Idle.pick(form: Form, wings: boolean, temper: Temper, last: Show?): Show
	local moods = temper :: { [string]: number }
	local total = 0
	local chances: { number } = {}
	for i, show in LIST do
		local chance = show.forms[form] or 0
		if show == last or (show.wings and not wings) then
			chance = 0
		end
		if show.mood then
			chance *= 0.4 + moods[show.mood] * 1.6
		end
		chances[i] = chance
		total += chance
	end
	local roll = math.random() * total
	for i, chance in chances do
		roll -= chance
		if chance > 0 and roll <= 0 then
			return LIST[i]
		end
	end
	return LIST[1]
end

return Idle
