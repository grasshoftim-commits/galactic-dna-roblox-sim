--!strict
-- The core flies to the home world of the creature and breaks into it. The world bursts because of
-- that, and the core takes up its element. Only the end of each story in Show.Stories is told here.

local Types = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Types)

local Catalog = require(script.Parent.Catalog)
local Core = require(script.Parent.Core)
local Director = require(script.Parent.Director)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)

local NEAR = 12 -- studs in front of the camera where it starts
local SMALL = 1.7 -- its radius there
local GROW = 0.6 -- seconds until it has drunk the light of its world

local Voyage = {}

-- nil if the creature is not rare enough.
function Voyage.act(
	stage: Kit.Stage,
	core: Core.Core,
	def: Types.CreatureDef,
	rank: number
): Kit.Act?
	local seconds = Timing.HOME[rank]
	if seconds <= 0 then
		return nil
	end
	local scene = Catalog.scene(def)
	local realm = Realm.of(def.planet)
	local after = 1 - scene.strike
	local from = math.max(scene.strike - after * Timing.STRIKE / (1 - Timing.STRIKE), 0)
	local total = seconds / (1 - from)
	local strikeAt = (scene.strike - from) * total
	local act = Director.act(stage, scene.make(stage, realm, total), from)
	local begin, update, finish = act.begin, act.update, act.finish
	local struck, flooded = false, false
	local flying = if scene.rides then 0.3 else 0.45 -- share of its later size

	act.begin = function()
		begin()
		Core.open(stage, stage.color, 0.35)
		core.tail(true)
		Score.rise(realm.rise, strikeAt)
	end
	act.update = function(share, time)
		update(share, time)
		local eye = stage.eye or Kit.EYE
		local goal = scene.heart(from + share * (1 - from), stage)
		local at, radius = goal, scene.size * flying
		if time >= strikeAt then
			if not struck then
				struck = true
				core.dress(def.planet)
				core.tail(false)
				core.feed(true)
				Kit.hit(stage, 1.6)
				Score.play(realm.sting, 0.8)
			end
			local grown = Kit.overshoot((time - strikeAt) / GROW)
			radius = scene.size * (flying + (1 - flying) * grown)
		elseif not scene.rides then
			local way = (time / strikeAt) ^ 2.2
			local ahead = stage.look - eye
			at = (eye + ahead.Unit * NEAR):Lerp(goal, way)
			radius = SMALL + (radius - SMALL) * way
		end
		-- The camera dives into its light, but never through its skin.
		core.step(at, math.min(radius, math.max((eye - at).Magnitude * 0.7, 0.5)))
		if not flooded and time >= seconds - Timing.FLOOD then
			flooded = true
			Core.flood(stage, realm.glow, Timing.FLOOD)
		end
	end
	act.finish = function()
		if finish then
			finish()
		end
		core.feed(false)
	end
	return act
end

return Voyage
