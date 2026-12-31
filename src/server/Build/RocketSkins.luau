--!strict
-- What the rocket of a level looks like. Every level belongs to the planet that it opens and is
-- mightier than the one before; the building blocks and the limits are in RocketParts.

local Classic = require(script.Parent.RocketLooks.Classic)
local Dino = require(script.Parent.RocketLooks.Dino)
local Horror = require(script.Parent.RocketLooks.Horror)
local Jungle = require(script.Parent.RocketLooks.Jungle)
local Medieval = require(script.Parent.RocketLooks.Medieval)
local Olympus = require(script.Parent.RocketLooks.Olympus)
local Parts = require(script.Parent.RocketParts)
local Shadow = require(script.Parent.RocketLooks.Shadow)

export type Yard = Parts.Yard
export type Skin = Parts.Skin

local rgb = Color3.fromRGB

local RocketSkins = {}

RocketSkins.RADIUS = Parts.RADIUS
RocketSkins.SOLID = Parts.SOLID

-- One row per level, in the order of the planets.
RocketSkins.LIST = {
	{ name = "MAGMA-FLIEGER", hull = rgb(238, 241, 248), shine = 0.08, build = Classic.magma },
	{ name = "PLASMA-KREUZER", hull = rgb(38, 42, 84), shine = 0.1, build = Classic.electro },
	{ name = "EISKRISTALL-JÄGER", hull = rgb(205, 222, 240), shine = 0.3, build = Classic.ice },
	{ name = "PHARAONEN-KREUZER", hull = rgb(240, 184, 62), shine = 0.2, build = Classic.desert },
	{
		name = "DSCHUNGEL-TEMPEL",
		hull = rgb(122, 132, 108),
		shine = 0,
		stuff = Enum.Material.Cobblestone,
		build = Jungle,
	},
	{
		name = "SPUKHAUS-RAKETE",
		hull = rgb(84, 64, 104),
		shine = 0,
		stuff = Enum.Material.WoodPlanks,
		build = Horror,
	},
	{
		name = "OLYMP-GLEITER",
		hull = rgb(242, 240, 234),
		shine = 0.05,
		stuff = Enum.Material.Marble,
		build = Olympus,
	},
	{
		name = "DRACHENBURG",
		hull = rgb(134, 136, 150),
		shine = 0,
		stuff = Enum.Material.Cobblestone,
		build = Medieval,
	},
	{
		name = "SCHATTEN-OBELISK",
		hull = rgb(32, 25, 48),
		shine = 0.05,
		stuff = Enum.Material.Slate,
		build = Shadow,
	},
	{
		name = "T-REX-TITAN",
		hull = rgb(84, 104, 58),
		shine = 0,
		stuff = Enum.Material.Slate,
		build = Dino,
	},
} :: { Skin }

return RocketSkins
