--!strict
-- How long everything in the fusion show takes, in seconds. All scenes read their times here.
-- Ranks are those of Show.Catalog, tiers the rarities.

local Timing = {}

-- The server needs Config.MUTATION_SECONDS; the DNA dances at least until then.
Timing.MIX = {
	least = 2,
	direct = 2.2, -- when the result is already known
	shrink = 0.4, -- all bricks melt together
	close = 1.15, -- from there to the end
	launch = 0.3, -- the last part of it: the core shoots up
	patience = 5, -- the result may be late by this much before the show gives up
}

-- How rare it is, by tier. `hold`: the final number, by how far the climb went.
Timing.CLIMB = {
	first = 0.6,
	step = 0.3,
	hold = { 0.35, 0.35, 0.4, 0.5, 0.5, 0.55, 0.6, 0.65, 0.7, 0.75, 0.9 },
	dive = 0.35, -- the camera falls into the light of the core
}

-- The flight to its home world, by rank; 0 means it stays away from there.
Timing.HOME = { 0, 0, 0, 4.2, 4.2, 4.4, 4.6, 4.8, 5 }
Timing.STRIKE = 0.38 -- share of the flight after which the core breaks into the world
Timing.FLOOD = 0.22 -- until its light fills the screen

-- Moments in the street, seconds after the core came into sight of the city.
Timing.STREET = {
	impact = 1.25,
	hatch = 1.6,
	run = 2.2,
	charge = 2.25,
	fire = 2.7,
	cease = 3.85,
	leap = 3.95,
	land = 4.65,
}
Timing.AFTERMATH = 1.35 -- when the landing is the climax
Timing.HANDOVER = 0.25 -- when it grows right after the landing

-- The fall of the big city, by rank, and the share at which everything bursts. Only from RUIN_RANK on.
Timing.RUIN_RANK = 6
Timing.RUIN = { 6, 6, 6, 6, 6, 6, 6.4, 6.8, 7.2 }
Timing.BLAST = 0.62

-- Until the board with all values opens.
Timing.RESULT = {
	start = 0.3, -- the core still hangs there; not in the city, where the creature is out already
	patience = 1.2, -- it waits at most so long for the bricks
	told = 1.35, -- after the creature came out
	street = 1, -- the same in the city
	trait = 0.5, -- later if a mutation is announced
	grow = 1, -- it takes on its size
	size = 1.1, -- and everybody reads it
}

return Timing
