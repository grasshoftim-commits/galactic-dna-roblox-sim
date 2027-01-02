--!strict
-- How long everything in the fusion show takes, in seconds. All scenes read their times here.
-- Ranks are those of Show.Catalog, tiers the rarities.

local Timing = {}

-- The server needs Config.MUTATION_SECONDS; the DNA dances at least until then.
Timing.MIX = {
	least = 2,
	direct = 2.2, -- when the result is already known
	shrink = 0.4, -- all bricks melt together
	close = 0.95, -- from there to the end
	patience = 5, -- the result may be late by this much before the show gives up
}

-- In the place of the show: until the first rarity, for all of them, and around the moment when the
-- creature breaks out. Strong results take their time, weak ones are over quickly.
Timing.PLACE = {
	big = 4, -- least rank for the long version
	long = {
		intro = 0.5,
		climb = 3.9,
		least = 0.38,
		most = 0.6,
		hold = 0.25,
		tension = 0.9,
		after = 1,
	},
	short = {
		intro = 0.3,
		climb = 1,
		least = 0.24,
		most = 0.34,
		hold = 0,
		tension = 0.4,
		after = 0.7,
	},
}

-- Until the board with all values opens.
Timing.RESULT = {
	start = 0.3, -- the core still hangs there
	patience = 1.2, -- it waits at most so long for the bricks
	told = 1.35, -- after the creature came out
	trait = 0.5, -- later if a mutation is announced
	grow = 1, -- it takes on its size
	size = 1.1, -- and everybody reads it
}

return Timing
