--!strict
-- The look of every gun by its id. Each skin gets a builder and adds its parts around the grip.
-- The guns themselves are in GunParts, from the small ones to the spectacular ones.

local GunParts = script.Parent.GunParts
local First = require(GunParts.First)
local Kit = require(GunParts.Kit)
local Last = require(GunParts.Last)
local Middle = require(GunParts.Middle)

export type Builder = Kit.Builder

local GunSkins = {}

GunSkins.BUILD = {
	spark = First.spark,
	volt = First.volt,
	frost = First.frost,
	plasma = First.plasma,
	photon = First.photon,
	quantum = Middle.quantum,
	sonic = Middle.sonic,
	crystal = Middle.crystal,
	twin = Middle.twin,
	phoenix = Middle.phoenix,
	gravity = Last.gravity,
	dragon = Last.dragon,
	sun = Last.sun,
	hole = Last.hole,
	galaxy = Last.galaxy,
	bang = Last.bang,
} :: { [string]: (Builder) -> () }

return GunSkins
