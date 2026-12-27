--!strict
-- All animations of the fusion show and for which ranks they are. The rank is the tier of the
-- result, a bit higher with a rare extra mutation: the better the creature, the scarier the show.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Types = require(Shared.Types)

local Classics = require(script.Parent.Classics)
local Clock = require(script.Parent.Clock)
local Dark = require(script.Parent.Dark)
local Gentle = require(script.Parent.Gentle)
local Homes = require(script.Parent.Homes)
local Kit = require(script.Parent.Kit)
local Wild = require(script.Parent.Wild)
local Worlds = require(script.Parent.Worlds)

type CreatureDef = Types.CreatureDef
type Stage = Kit.Stage
type Act = Kit.Act

export type Animation = {
	id: string,
	name: string, -- for the test panel
	from: number, -- first and last rank
	to: number,
	parents: boolean?, -- shows both parents as creatures
	planet: string?, -- only if a parent comes from there
	acts: (stage: Stage, seconds: number, def: CreatureDef, parents: { CreatureDef }) -> { Act },
}

local MAX_RANK = 9
-- Seconds until the creature appears, by rank.
local SECONDS = { 2.6, 3, 3.4, 4.4, 5.2, 6.4, 7.6, 9, 11 }

local Catalog = {}

local LIST: { Animation } = {
	{
		id = "helix",
		name = "DNA-Spirale",
		from = 1,
		to = 3,
		parents = true,
		acts = function(stage, seconds, _, parents)
			return { Classics.dna(stage, parents, seconds) }
		end,
	},
	{
		id = "tubes",
		name = "Reagenzgläser",
		from = 1,
		to = 3,
		acts = function(stage, seconds)
			return { Gentle.tubes(stage, seconds) }
		end,
	},
	{
		id = "egg",
		name = "Baustein-Ei",
		from = 1,
		to = 3,
		acts = function(stage, seconds)
			return { Gentle.egg(stage, seconds) }
		end,
	},
	{
		id = "bricks",
		name = "Bausteine",
		from = 1,
		to = 3,
		acts = function(stage, seconds)
			return { Gentle.bricks(stage, seconds) }
		end,
	},
	{
		id = "storm",
		name = "Laborgewitter",
		from = 4,
		to = 6,
		planet = "electro",
		acts = function(stage, seconds)
			return { Wild.storm(stage, seconds) }
		end,
	},
	{
		id = "magma",
		name = "Schmelztiegel",
		from = 4,
		to = 6,
		planet = "magma",
		acts = function(stage, seconds)
			return { Wild.magma(stage, seconds) }
		end,
	},
	{
		id = "cage",
		name = "Käfig",
		from = 4,
		to = 6,
		acts = function(stage, seconds)
			return { Wild.cage(stage, seconds) }
		end,
	},
	{
		id = "strike",
		name = "Einschlag",
		from = 4,
		to = 5,
		acts = function(stage, seconds)
			return { Worlds.act(stage, "strike", math.min(seconds, 4)) }
		end,
	},
	{
		id = "split",
		name = "Welt zerbricht",
		from = 5,
		to = 6,
		acts = function(stage, seconds)
			return { Worlds.act(stage, "split", math.min(seconds, 4.6)) }
		end,
	},
	{
		id = "volcano",
		name = "Vulkanausbruch",
		from = 6,
		to = 9,
		planet = "magma",
		acts = function(stage, seconds)
			return { Homes.volcano(stage, math.min(seconds, 9)) }
		end,
	},
	{
		id = "tempest",
		name = "Blitztürme",
		from = 6,
		to = 9,
		planet = "electro",
		acts = function(stage, seconds)
			return { Homes.tempest(stage, math.min(seconds, 9)) }
		end,
	},
	{
		id = "eyes",
		name = "Augen im Dunkeln",
		from = 6,
		to = 9,
		acts = function(stage, seconds)
			return { Dark.eyes(stage, math.min(seconds, 9)) }
		end,
	},
	{
		id = "claws",
		name = "Krallen",
		from = 6,
		to = 8,
		acts = function(stage, seconds)
			return { Dark.claws(stage, math.min(seconds, 8)) }
		end,
	},
	{
		id = "heart",
		name = "Geister-Herzschlag",
		from = 6,
		to = 9,
		acts = function(stage, seconds)
			return { Dark.heart(stage, seconds) }
		end,
	},
	{
		id = "galaxies",
		name = "Galaxien prallen zusammen",
		from = 7,
		to = 8,
		acts = function(stage, seconds)
			return {
				Worlds.act(stage, "dive", seconds * 0.5),
				Classics.galaxies(stage, seconds * 0.44),
				Classics.pause(stage, seconds * 0.06),
			}
		end,
	},
	{
		id = "giant",
		name = "Riese im Nebel",
		from = 7,
		to = 9,
		acts = function(stage, seconds, def)
			return { Dark.giant(stage, seconds, def) }
		end,
	},
	{
		id = "hole",
		name = "Schwarzes Loch",
		from = 8,
		to = 9,
		acts = function(stage, seconds)
			return {
				Classics.galaxies(stage, seconds * 0.45),
				Classics.pause(stage, 0.6),
				Classics.hole(stage, seconds * 0.55 - 0.6),
			}
		end,
	},
	{
		id = "clock",
		name = "Die Zeit bleibt stehen",
		from = 8,
		to = 9,
		acts = function(stage, seconds)
			return {
				Classics.hole(stage, seconds * 0.35),
				Clock.act(stage, seconds * 0.65),
			}
		end,
	},
	{
		id = "glass",
		name = "Zersprungenes Glas",
		from = 8,
		to = 9,
		acts = function(stage, seconds)
			return {
				Worlds.act(stage, "dive", seconds * 0.42),
				Classics.hole(stage, seconds * 0.36),
				Clock.shatterAct(stage, seconds * 0.22),
			}
		end,
	},
}

Catalog.LIST = LIST

-- hype: how rare the extra mutation is, see Config.TRAITS. Gold is one rank more, Diamond and
-- Rainbow are two.
function Catalog.rank(tier: number, trait: Types.Trait?): number
	local hype = if trait then trait.hype else 1
	local extra = if hype >= 50 then 2 elseif hype >= 25 then 1 else 0
	return math.clamp(tier + extra, 1, MAX_RANK)
end

function Catalog.seconds(rank: number): number
	return SECONDS[rank]
end

local last: string? = nil

-- A random animation of this rank, never the same twice in a row; or the one with this id. The
-- scenes of a planet come more often if both parents are from there, and never without any.
function Catalog.pick(rank: number, planets: { string }, id: string?): Animation
	local fitting: { Animation } = {}
	for _, animation in LIST do
		if animation.id == id then
			return animation
		end
		if rank < animation.from or rank > animation.to or animation.id == last then
			continue
		end
		local lots = 1
		if animation.planet then
			lots = 0
			for _, planet in planets do
				if planet == animation.planet then
					lots += 2
				end
			end
		end
		for _ = 1, lots do
			table.insert(fitting, animation)
		end
	end
	local chosen = fitting[math.random(#fitting)]
	last = chosen.id
	return chosen
end

return Catalog
