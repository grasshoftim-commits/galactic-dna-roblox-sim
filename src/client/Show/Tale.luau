--!strict
-- Small helpers for the stories of the later planets, see Show.Director for how a story is told.

local Director = require(script.Parent.Director)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)

local Tale = {}

function Tale.mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Tale.beat(at: number, run: () -> ()): Director.Beat
	return { at = at, run = run }
end

function Tale.sound(at: number, cue: string, volume: number?, speed: number?): Director.Beat
	return {
		at = at,
		run = function()
			Score.play(cue, volume, speed)
		end,
	}
end

function Tale.shot(
	at: number,
	look: Vector3,
	far: number,
	turn: number,
	high: number,
	lens: number,
	ease: Director.Ease?,
	roll: number?
): Director.Shot
	return {
		at = at,
		look = look,
		far = far,
		turn = turn,
		high = high,
		lens = lens,
		ease = ease,
		roll = roll,
	}
end

-- Moves a rig; the place is seen from Kit.BASE like everything else in a story.
function Tale.put(rig: Kit.Rig, place: CFrame)
	rig.hub.CFrame = Kit.BASE * place
end

return Tale
