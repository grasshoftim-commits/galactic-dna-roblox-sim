--!strict
-- Which skin a creature wears, see BrickPaint. The names are the ids of the species.

local KINDS: { [string]: string } = {
	f = [[armored_warhorse ash_rat bone_hound centaur chimera chrome_fox club_ogre coal_wolf comet_lion
		crystal_stag desert_camel desert_jackal dungeon_rat ember_cerberus frost_wolf giant_mammoth
		golden_ram hell_horse jerboa jungle_jaguar krampus lantern_ghost magma_bull minotaur monkey_god
		moss_sloth night_cat polar_bear polar_fox pumpkin_rider royal_unicorn saber_tiger satyr
		shadow_stag siege_bear silverback skinwalker snow_hare spark_hedgehog spark_mouse storm_mammoth
		temple_lion thunder_panther thunder_ram werewolf woolly_rhino yeti]],
	e = [[battle_rooster feathered_serpent fire_phoenix harpy horus_falcon ice_penguin mothman
		paradise_peacock pegasus plague_crow rainbow_toucan smoke_vulture snow_owl storm_raven
		volt_griffin winged_sandal wisdom_owl]],
	s = [[abyss_lord aurora_leviathan compy crown_dragon dilophosaurus dragon_king ember_cobra
		ember_leviathan galaxy_serpent giant_anaconda hippocampus ice_dragon
		jungle_chameleon lava_hydra medusa meteor_dragon mosasaurus moss_wyvern neon_viper
		nile_crocodile poseidon pterodactyl raptor sand_cobra shock_eel spark_gecko spinosaurus
		storm_dragon swamp_lurker t_rex void_dragon volcano_dragon volt_wyvern]],
	r = [[bone_rex castle_golem cyclops jungle_titan kronos_titan lighthouse_beast magma_crab magma_titan
		pangaea_titan primeval_god rune_gargoyle sandstone_golem slag_golem sphinx stone_gargoyle
		temple_golem volcano_turtle]],
	h = [[ankylosaurus brachiosaurus cinder_bat ember_scorpion eye_bat inferno_demon inferno_shark
		pachycephalosaurus parasaur shadow_demon shadow_imp squire_pig stegosaurus thorn_boar
		tomb_scorpion triceratops]],
	m = [[crawling_hand egg_hatchling glacier_kraken goblin_archer ice_seal jester_frog lava_toad nightmare plasma_jelly
		poison_frog sand_worm storm_kraken void_worm zombie]],
	c = [[artemis athena bogeyman creepy_doll el_silbon hades hermes high_king horror_clown jungle_god
		mummy_warrior nachtmahr rune_wizard shade_weaver shadow_king soul_reaper storm_djinn
		storm_god sun_god_ra tall_stranger teke_teke weeping_lady wraith zeus]],
	x = "crest ice_king mirror_knight obsidian_spider",
	w = [[ancient_treant haunted_piano mimic_chest orchid_spider pumpkin_imp scarecrow snap_plant
		witch_hut]],
	-- All others keep the skin of their file, armour: robots, knights and beetles.
}

local skins: { [string]: string } = {}
for skin, names in KINDS do
	for name in names:gmatch("%S+") do
		skins[name] = skin
	end
end

-- Colours that stay plain: ivory, claws, gold, mouths.
local PLAIN: { [string]: boolean } = {
	f4ead0 = true,
	e6d8b0 = true,
	e0a020 = true,
	e0a422 = true,
	e0a828 = true,
	f0b428 = true,
	["5c1020"] = true,
	c0303a = true,
}
local INK = 0.16 -- nothing would be seen on darker colours

local Hides = {}

-- The skin of a piece, if it is known; `mesh` is the id of the species and the name of the piece.
function Hides.of(mesh: string): string?
	local name: string? = mesh
	while name do
		local skin = skins[name]
		if skin then
			return skin
		end
		name = name:match("^(.+)_[^_]+$")
	end
	return nil
end

function Hides.isPlain(hex: string): boolean
	local color = Color3.fromHex(hex)
	return PLAIN[hex] or math.max(color.R, color.G, color.B) < INK
end

return Hides
