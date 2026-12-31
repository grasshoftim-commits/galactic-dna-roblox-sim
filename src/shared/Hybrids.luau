--!strict
-- Mixes two creatures: one gives the body, the other some of its parts: head, back, sides, tail.
-- Every creature has something typical for each of them, and it keeps its own colours.

local Body = require(script.Parent.Body)
local Regalia = require(script.Parent.Regalia)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart
type CreatureDef = Types.CreatureDef

type Graft = {
	first: string, -- half of the name when the other creature gives the body
	last: string, -- half of the name when it gives the body
	-- As a body:
	isHead: (part: BodyPart) -> boolean, -- makes room for the new head
	neck: Vector3, -- middle of the new head
	headSize: number,
	back: CFrame, -- on the skin: +Y points out of the back, -Z to the head
	side: Vector3, -- left shoulder
	tail: Vector3,
	scale: number, -- of the extras
	-- As the other parent:
	headAt: Vector3, -- middle of the parts that isHead finds
	headFrom: number, -- their size
	onBack: { BodyPart }, -- seen from `back`
	onSide: { BodyPart }, -- left one, seen from `side`
	asTail: { BodyPart }, -- seen from `tail`
	face: { BodyPart }?, -- head to give away
}

local V = Vector3.new
local ORIGIN = Vector3.zero
-- Parts that several creatures give away.
local SPIKES, FLAME = "Mesh:crest_spikes", "Mesh:crest_flame"
local BOLT, HORN = "Mesh:crest_bolt", "Mesh:crest_horn"
local ICE, GOLD = "Mesh:crest_ice", "Mesh:crest_gold"
local CRESTS: { [string]: string } = {
	magma = SPIKES,
	electro = BOLT,
	ice = ICE,
	desert = GOLD,
	jungle = SPIKES,
	dino = HORN,
	horror = FLAME,
	medieval = HORN,
	olympus = GOLD,
	shadow = FLAME,
}
local TIPPED = CFrame.Angles(math.rad(65), 0, 0) -- points backwards
local SIDEWAYS = CFrame.Angles(0, math.rad(-90), 0)
local RAISED = CFrame.Angles(math.rad(-30), 0, 0) * SIDEWAYS
local DIAMOND = CFrame.Angles(math.rad(45), 0, math.rad(35)) -- a cube standing on its corner

-- Every planet can have the first nine rarities; the later ones have one of their own on top.
local COMMON_TIERS = 9
local MAX_REGULAR_TIER = 15
local SECRET_TIER = 16 -- only from the secret recipes
local ULTRA_TIER = 17

-- Bits that say which parts come from the second creature.
local HEAD, BACK, SIDES, TAIL = 1, 2, 4, 8
local ALL_PARTS = HEAD + BACK + SIDES + TAIL

local Hybrids = {}

Hybrids.MAX_REGULAR_TIER = MAX_REGULAR_TIER
Hybrids.COMMON_TIERS = COMMON_TIERS
Hybrids.SECRET_TIER = SECRET_TIER
Hybrids.ULTRA_TIER = ULTRA_TIER
Hybrids.ALL_PARTS = ALL_PARTS

local function namedHead(part: BodyPart): boolean
	return part[6] == "head"
end

local GRAFTS: { [string]: Graft } = {
	spark_hedgehog = {
		first = "Stachel",
		last = "igel",
		isHead = namedHead,
		neck = V(0, 0.04, -1.72),
		headSize = 3,
		back = CFrame.new(0, 2.2, 0.4),
		side = V(-2, 0.6, 0.4),
		tail = V(0, 0.4, 2.6),
		scale = 0.8,
		headAt = V(0, 0.04, -1.72),
		headFrom = 3,
		onBack = { { SPIKES, V(2.9, 3, 3.4), V(0, 0.8, 0), "skin" } },
		onSide = { { SPIKES, V(1.9, 2.2, 2.2), V(-0.6, 0.2, 0), "skin", 70 } },
		asTail = {
			{ SPIKES, V(1.8, 2.4, 1.8), V(0, 0.2, 0.8), "skin", TIPPED, "tail", ORIGIN },
		},
	},
	volcano_turtle = {
		first = "Panzer",
		last = "kröte",
		isHead = namedHead,
		neck = V(0, 0.88, -2.8),
		headSize = 3.5,
		back = CFrame.new(0, 3.8, 1.06),
		side = V(-3.3, 1, 1),
		tail = V(0, 0, 4.1),
		scale = 1.05,
		headAt = V(0, 0.88, -2.79),
		headFrom = 3.7,
		onBack = { { "Mesh:turtle_body", V(4.6, 3.8, 3.9), V(0, 1, 0), "skin" } },
		onSide = { { "Mesh:turtle_body", V(2.4, 2, 2), V(-0.4, 0.2, 0), "skin", 70 } },
		asTail = {
			{
				"Mesh:turtle_body",
				V(2.2, 1.8, 1.9),
				V(0, 0.1, 0.7),
				"skin",
				TIPPED,
				"tail",
				ORIGIN,
			},
		},
	},
	ember_scorpion = {
		first = "Glut",
		last = "skorpion",
		-- Its face is part of the body, so a new head covers it.
		isHead = function()
			return false
		end,
		-- The whole front of the body becomes the head.
		face = { { "Mesh:scorpion_body", V(4.06, 5.198, 5.2), ORIGIN, "skin", 0, "head" } },
		neck = V(0, 1.5, -3),
		headSize = 4,
		back = CFrame.new(0, 2.4, 0.4),
		side = V(-1.9, 0.8, 0.2),
		tail = V(0, 0.9, 2.6),
		scale = 0.9,
		headAt = ORIGIN,
		headFrom = 4.6,
		onBack = { { SPIKES, V(2.4, 2.6, 2.6), V(0, 0.7, 0), "skin" } },
		onSide = {
			{
				"Mesh:scorpion_claw_l",
				V(2.6, 2.9, 2.7),
				V(-1.2, -0.4, -1.4),
				"skin",
				0,
				"clawL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:scorpion_tail", V(2.1, 3.9, 5), V(0, 1.7, -0.9), "skin", 0, "sting", ORIGIN },
		},
	},
	inferno_shark = {
		first = "Inferno",
		last = "hai",
		isHead = namedHead,
		neck = V(0, 0.6, -2.7),
		headSize = 4.2,
		back = CFrame.new(0, 2.7, 0.2),
		side = V(-2.1, 0.9, 0.4),
		tail = V(0, 1.3, 3.4),
		scale = 1.1,
		headAt = V(0, 0.62, -2.73),
		headFrom = 4,
		-- A fin of the side, standing upright.
		onBack = { { "Mesh:shark_fin_l", V(3.4, 2.5, 2.4), V(0, 1.3, 0), "skin", -90 } },
		onSide = {
			{ "Mesh:shark_fin_l", V(3.2, 2.3, 2.3), V(-1.4, -0.6, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{ "Mesh:shark_tail", V(2.8, 3, 2.9), V(0, 0.5, 1.4), "skin", 0, "tail", ORIGIN },
		},
	},
	comet_lion = {
		first = "Kometen",
		last = "löwe",
		isHead = namedHead,
		neck = V(0, 0.5, -2.2),
		headSize = 4.4,
		back = CFrame.new(0, 0.6, 1),
		side = V(-1.5, -0.4, 0.5),
		tail = V(0, -0.1, 2.8),
		scale = 0.95,
		headAt = V(0, 0.34, -2.06),
		headFrom = 5.8, -- with the mane
		onBack = { { FLAME, V(2.8, 3.4, 3.4), V(0, 0.9, 0), "skin" } },
		onSide = { { FLAME, V(1.9, 2.8, 1.9), V(-0.9, 0.5, 0), "skin", 60 } },
		asTail = {
			{ "Mesh:lion_tail", V(3.4, 2.7, 2.33), V(0, 1.5, 1.1), "skin", RAISED, "tail", ORIGIN },
		},
	},
	volcano_dragon = {
		first = "Vulkan",
		last = "lindwurm",
		isHead = namedHead,
		neck = V(0, 3, -5),
		headSize = 5,
		back = CFrame.new(0, 2.6, 1.2),
		side = V(-2.3, 1.4, -1),
		tail = V(0, -0.5, 2.4),
		scale = 1.5,
		headAt = V(0, 3.35, -5.08),
		headFrom = 6.4, -- with the horns
		onBack = { { SPIKES, V(2.2, 2.6, 3.8), V(0, 0.7, 0), "skin" } },
		onSide = {
			{ "Mesh:dragon_wing_l", V(4.6, 4.6, 2), V(-1.9, 1.9, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{ "Mesh:dragon_tail", V(3.36, 2.41, 3.9), V(0, 0.5, 1.8), "skin", 0, "tail", ORIGIN },
		},
	},
	spark_mouse = {
		first = "Funken",
		last = "maus",
		isHead = namedHead,
		neck = V(0, 1, -1.3),
		headSize = 2.9,
		back = CFrame.new(0, 1.6, 0.5),
		side = V(-0.9, 0.5, 0.4),
		tail = V(0, 0.5, 1.7),
		scale = 0.65,
		headAt = V(0, 1.17, -1.23),
		headFrom = 3.8, -- the ears stick out
		onBack = { { BOLT, V(2.2, 3.6, 0.9), V(0, 1.4, 0), "skin" } },
		onSide = { { BOLT, V(1.7, 2.8, 0.8), V(-1, 0.8, 0), "skin", 50 } },
		asTail = {
			{ "Mesh:mouse_tail", V(0.9, 3.7, 1.74), V(0, 1.6, 0.7), "skin", 0, "tail", ORIGIN },
		},
	},
	shock_eel = {
		first = "Zitter",
		last = "aal",
		isHead = namedHead,
		neck = V(0, -0.3, -2.9),
		headSize = 3.7,
		back = CFrame.new(0, 2, 0.6),
		side = V(-1.6, 0.6, 0),
		tail = V(0, 0.3, 3.4),
		scale = 0.9,
		headAt = V(0, -0.45, -2.89),
		headFrom = 3.7,
		-- Pointed crystals, like the ones it has itself.
		onBack = {
			{ "Block", V(1.3, 1.3, 1.3), V(0, 0.3, -1.6), "ice", DIAMOND },
			{ "Block", V(1.6, 1.6, 1.6), V(0, 0.5, 0), "ice", DIAMOND },
			{ "Block", V(1.1, 1.1, 1.1), V(0, 0.2, 1.5), "ice", DIAMOND },
		},
		onSide = {
			{ "Mesh:eel_fin_l", V(2, 2.75, 0.93), V(-1, 0.3, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{ "Mesh:eel_tail", V(2.6, 2.9, 1), V(0, 1.1, 0.4), "skin", SIDEWAYS, "tail", ORIGIN },
		},
	},
	thunder_ram = {
		first = "Donner",
		last = "widder",
		isHead = namedHead,
		neck = V(0, 1.1, -1.9),
		headSize = 4.2,
		back = CFrame.new(0, 2.7, 0.6),
		side = V(-2.2, 0.7, 0.4),
		tail = V(0, 0.6, 3.1),
		scale = 1,
		headAt = V(0, 1.16, -1.76),
		headFrom = 5.2, -- the horns stick out
		-- A thick coat of wool.
		onBack = { { "Mesh:ram_body", V(3.2, 3, 3.8), V(0, 0.4, 0), "skin" } },
		-- Curled horns on the shoulders.
		onSide = {
			{ HORN, V(2.6, 2.7, 1.1), V(-0.6, 0.4, 0), "skin", CFrame.Angles(0, math.pi / 2, 0) },
		},
		asTail = {
			{ BOLT, V(1.5, 3, 0.8), V(0, 0.5, 1.2), "skin", TIPPED, "tail", ORIGIN },
		},
	},
	tesla_colossus = {
		first = "Tesla",
		last = "koloss",
		isHead = namedHead,
		neck = V(0, 3.6, -0.4),
		headSize = 3.4,
		back = CFrame.new(0, 1.8, 2.2) * CFrame.Angles(math.rad(50), 0, 0),
		side = V(-2.9, 2, 0),
		tail = V(0, -1, 2),
		scale = 1.1,
		headAt = V(0, 3.47, -0.56),
		headFrom = 3.4,
		-- Its two coils on a small chest.
		onBack = { { "Mesh:colossus_body", V(3.8, 3.75, 2.6), V(0, 0.9, 0), "skin" } },
		-- An extra pair of arms.
		onSide = {
			{
				"Mesh:colossus_arm_l",
				V(2.3, 4.6, 3.15),
				V(-1.1, -0.9, 0),
				"skin",
				0,
				"strideA",
				ORIGIN,
			},
		},
		-- Exhaust of a rocket.
		asTail = {
			{ "Block", V(1.4, 1.4, 1.8), V(0, 0, 0.7), "steel", 0, "tail", ORIGIN },
			{ "Block", V(1, 1, 0.6), V(0, 0, 1.8), "accent", 0, "tail", ORIGIN },
		},
	},
	storm_dragon = {
		first = "Gewitter",
		last = "drache",
		isHead = namedHead,
		neck = V(0, 2.7, -3.2),
		headSize = 4.3,
		back = CFrame.new(0, 2.2, 0.4),
		side = V(-1.7, 1.6, -0.4),
		tail = V(0, 0.5, 2.8),
		scale = 1.1,
		headAt = V(0, 2.6, -3.2),
		headFrom = 4.4,
		onBack = {
			{ "Block", V(1.4, 1.4, 1.4), V(0, 0.4, -1.3), "ice", DIAMOND },
			{ "Block", V(1.8, 1.8, 1.8), V(0, 0.6, 0.2), "ice", DIAMOND },
			{ "Block", V(1.3, 1.3, 1.3), V(0, 0.3, 1.8), "ice", DIAMOND },
		},
		onSide = {
			{
				"Mesh:storm_wing_l",
				V(3.7, 3.85, 5.4),
				V(-1.7, 1.7, 0.4),
				"skin",
				0,
				"wingL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:storm_tail", V(3.4, 3.25, 3.6), V(0, 0.9, 1.7), "skin", 0, "tail", ORIGIN },
		},
	},
}

-- Two of a kind: the mutation shows in poisonous green.
local TOXIC = Color3.fromRGB(130, 255, 60)

-- `parts`: which ones come from the second creature, 1 to ALL_PARTS.
function Hybrids.id(bodyId: string, otherId: string, tier: number, parts: number): string
	return `{bodyId}*{otherId}*{tier}*{parts}`
end

-- Ids of both parents, the tier and the parts, or nil for an ordinary creature.
function Hybrids.parse(id: string): (string?, string?, number?, number?)
	local body, other, tier, parts = id:match("^([%a_]+)%*([%a_]+)%*(%d+)%*(%d+)$")
	local mask = tonumber(parts)
	if not mask or mask < 1 or mask > ALL_PARTS then
		return nil, nil, nil, nil
	end
	return body, other, tonumber(tier), mask
end

-- Halves of the names of the newer creatures.
local HALVES: { [string]: { string } } = {
	ash_rat = { "Asche", "ratte" },
	cinder_bat = { "Flatter", "fledermaus" },
	lava_toad = { "Lava", "unke" },
	magma_crab = { "Magma", "krabbe" },
	smoke_vulture = { "Rauch", "geier" },
	coal_wolf = { "Kohlen", "wolf" },
	slag_golem = { "Schlacken", "golem" },
	obsidian_spider = { "Obsidian", "spinne" },
	ember_cobra = { "Gift", "kobra" },
	magma_bull = { "Horn", "stier" },
	lava_mantis = { "Sichel", "mantis" },
	hell_horse = { "Höllen", "ross" },
	fire_phoenix = { "Feuer", "phönix" },
	magma_titan = { "Titanen", "titan" },
	lava_hydra = { "Hydra", "hydra" },
	inferno_demon = { "Dämonen", "dämon" },
	ember_leviathan = { "Leviathan", "leviathan" },
	sun_devourer = { "Sonnen", "fresser" },
	volt_beetle = { "Volt", "käfer" },
	spark_gecko = { "Gecko", "gecko" },
	plasma_jelly = { "Plasma", "qualle" },
	chrome_fox = { "Chrom", "fuchs" },
	storm_raven = { "Raben", "rabe" },
	neon_viper = { "Neon", "viper" },
	thunder_panther = { "Panther", "panther" },
	tesla_spider = { "Spulen", "weberin" },
	cyber_rhino = { "Cyber", "nashorn" },
	robo_rex = { "Robo", "rex" },
	storm_mammoth = { "Mammut", "mammut" },
	volt_griffin = { "Greifen", "greif" },
	storm_kraken = { "Sturm", "kraken" },
	mecha_gorilla = { "Mecha", "gorilla" },
	volt_wyvern = { "Wyvern", "wyvern" },
	thunder_reaper = { "Schnitter", "schnitter" },
	omega_guard = { "Omega", "wächter" },
	galaxy_serpent = { "Galaxie", "schlange" },
	storm_god = { "Götter", "gott" },
	snow_hare = { "Schnee", "hase" },
	ice_penguin = { "Pinguin", "pinguin" },
	polar_fox = { "Polar", "pfote" },
	ice_seal = { "Robben", "robbe" },
	snow_owl = { "Eulen", "eule" },
	frost_wolf = { "Frost", "heuler" },
	saber_tiger = { "Säbel", "tiger" },
	polar_bear = { "Bären", "bär" },
	woolly_rhino = { "Woll", "brecher" },
	yeti = { "Yeti", "yeti" },
	giant_mammoth = { "Riesen", "stampfer" },
	crystal_stag = { "Kristall", "hirsch" },
	ice_dragon = { "Eis", "schwinge" },
	glacier_kraken = { "Gletscher", "schlinger" },
	ice_king = { "Königs", "könig" },
	aurora_leviathan = { "Polarlicht", "wal" },
	scarab = { "Skarabäus", "skarabäus" },
	jerboa = { "Spring", "springer" },
	sand_cobra = { "Sand", "natter" },
	desert_camel = { "Kamel", "kamel" },
	tomb_scorpion = { "Grab", "stecher" },
	desert_jackal = { "Schakal", "schakal" },
	mummy_warrior = { "Mumien", "mumie" },
	sand_worm = { "Wurm", "wurm" },
	nile_crocodile = { "Nil", "krokodil" },
	temple_lion = { "Tempel", "pranke" },
	sandstone_golem = { "Sandstein", "riese" },
	sphinx = { "Sphinx", "sphinx" },
	anubis_guard = { "Anubis", "anubis" },
	horus_falcon = { "Falken", "falke" },
	storm_djinn = { "Dschinn", "dschinn" },
	pharaoh_titan = { "Pharao", "pharao" },
	sun_god_ra = { "Ra", "herrscher" },
	poison_frog = { "Pfeilgift", "frosch" },
	rainbow_toucan = { "Tukan", "tukan" },
	jungle_chameleon = { "Chamäleon", "chamäleon" },
	moss_sloth = { "Moos", "faultier" },
	thorn_boar = { "Dornen", "keiler" },
	snap_plant = { "Schnapp", "schnapper" },
	jungle_jaguar = { "Jaguar", "jaguar" },
	orchid_spider = { "Orchideen", "orchidee" },
	swamp_lurker = { "Sumpf", "lauerer" },
	silverback = { "Silber", "rücken" },
	giant_anaconda = { "Anakonda", "anakonda" },
	paradise_peacock = { "Paradies", "pfau" },
	ancient_treant = { "Baum", "baumriese" },
	temple_golem = { "Golem", "statue" },
	feathered_serpent = { "Feder", "gefieder" },
	monkey_god = { "Affen", "affe" },
	jungle_titan = { "Dschungel", "urwald" },
	jungle_god = { "Balamor", "balamor" },
	compy = { "Compy", "flitzer" },
	egg_hatchling = { "Schlüpf", "schlüpfer" },
	pachycephalosaurus = { "Dickkopf", "dickkopf" },
	dilophosaurus = { "Dilo", "dilo" },
	parasaur = { "Para", "trompeter" },
	pterodactyl = { "Flug", "segler" },
	ankylosaurus = { "Keulen", "panzer" },
	stegosaurus = { "Stego", "stego" },
	raptor = { "Raptor", "raptor" },
	triceratops = { "Trice", "horn" },
	brachiosaurus = { "Langhals", "langhals" },
	spinosaurus = { "Spino", "spino" },
	mosasaurus = { "Mosa", "mosa" },
	t_rex = { "Rex", "tyrann" },
	bone_rex = { "Knochen", "knochen" },
	meteor_dragon = { "Meteor", "meteor" },
	primeval_god = { "Urzeit", "urgott" },
	pangaea_titan = { "Pangäa", "urtitan" },
	crawling_hand = { "Krabbel", "hand" },
	pumpkin_imp = { "Kürbis", "kürbis" },
	creepy_doll = { "Puppen", "puppe" },
	mimic_chest = { "Truhen", "truhe" },
	scarecrow = { "Scheuchen", "scheuche" },
	zombie = { "Zombie", "zombie" },
	horror_clown = { "Clown", "clown" },
	weeping_lady = { "Tränen", "weinerin" },
	mothman = { "Motten", "motte" },
	haunted_piano = { "Klavier", "klavier" },
	werewolf = { "Werwolf", "werwolf" },
	witch_hut = { "Hexen", "hütte" },
	pumpkin_rider = { "Reiter", "reiter" },
	lighthouse_beast = { "Leuchtturm", "turm" },
	bogeyman = { "Finster", "butzemann" },
	el_silbon = { "Pfeif", "pfeifer" },
	krampus = { "Krampus", "krampus" },
	teke_teke = { "Teke", "teke" },
	skinwalker = { "Wandler", "hautwandler" },
	tall_stranger = { "Fremden", "fremder" },
	nachtmahr = { "Nachtmahr", "nachtmahr" },
	battle_rooster = { "Hahnen", "hahn" },
	squire_pig = { "Knappen", "schwein" },
	dungeon_rat = { "Kerker", "kerkerratte" },
	jester_frog = { "Narren", "narr" },
	armored_warhorse = { "Ross", "schlachtross" },
	goblin_archer = { "Goblin", "goblin" },
	silver_knight = { "Ritter", "ritter" },
	club_ogre = { "Oger", "oger" },
	stone_gargoyle = { "Gargoyle", "gargoyle" },
	rune_wizard = { "Zauber", "zauberer" },
	royal_unicorn = { "Einhorn", "einhorn" },
	black_knight = { "Schwarz", "klinge" },
	moss_wyvern = { "Lindwurm", "flugechse" },
	siege_bear = { "Belagerungs", "rammbär" },
	castle_golem = { "Burg", "burg" },
	crown_dragon = { "Kronen", "kronendrache" },
	dragon_king = { "Drachen", "drachenkönig" },
	high_king = { "Artus", "hochkönig" },
	winged_sandal = { "Flügel", "sandale" },
	amphora_crab = { "Amphoren", "krebs" },
	wisdom_owl = { "Weisheits", "kauz" },
	satyr = { "Satyr", "satyr" },
	golden_ram = { "Goldvlies", "bock" },
	harpy = { "Harpyien", "harpyie" },
	centaur = { "Zentauren", "zentaur" },
	minotaur = { "Mino", "taurus" },
	medusa = { "Medusen", "medusa" },
	pegasus = { "Pega", "pegasus" },
	chimera = { "Chimären", "chimäre" },
	cyclops = { "Zyklopen", "zyklop" },
	hippocampus = { "Hippo", "kamp" },
	bronze_talos = { "Bronze", "talos" },
	hermes = { "Boten", "hermes" },
	ares_warlord = { "Kriegs", "ares" },
	artemis = { "Mond", "artemis" },
	athena = { "Schild", "athene" },
	poseidon = { "Meeres", "poseidon" },
	hades = { "Unterwelts", "hades" },
	kronos_titan = { "Kronos", "kronos" },
	zeus = { "Zeus", "göttervater" },
	shadow_imp = { "Kobold", "kobold" },
	eye_bat = { "Augen", "flatterer" },
	night_cat = { "Nacht", "katze" },
	lantern_ghost = { "Laternen", "geist" },
	plague_crow = { "Krähen", "krähe" },
	bone_hound = { "Gerippe", "hund" },
	shade_weaver = { "Weber", "netzhexe" },
	wraith = { "Gespenster", "gespenst" },
	shadow_stag = { "Hirsch", "geweih" },
	mirror_knight = { "Spiegel", "recke" },
	void_worm = { "Leeren", "bohrer" },
	nightmare = { "Düster", "mähre" },
	shadow_demon = { "Schemen", "schemen" },
	rune_gargoyle = { "Runen", "wasserspeier" },
	soul_reaper = { "Seelen", "sammler" },
	void_dragon = { "Abgrund", "leerendrache" },
	shadow_king = { "Schatten", "gebieter" },
	abyss_lord = { "Tiefsee", "abgrundherr" },
}

local function select(parts: { BodyPart }, test: (part: BodyPart) -> boolean): { BodyPart }
	local found: { BodyPart } = {}
	for _, part in parts do
		if test(part) then
			table.insert(found, part)
		end
	end
	return found
end

-- The newer creatures consist of named pieces, so what they give away can be derived from those.
local function derive(def: CreatureDef): Graft
	local halves = HALVES[def.id]
	local length = math.max(def.size.X, def.size.Y, def.size.Z)
	local main = def.body[1] -- the trunk is always the first piece
	local trunk, middle = main[2] :: Vector3, main[3] :: Vector3
	local function motionIs(...: string): { BodyPart }
		local wanted = { ... }
		return select(def.body, function(part)
			return table.find(wanted, part[6]) ~= nil
		end)
	end
	local function centered(part: BodyPart, motion: string, turn: any?): BodyPart
		local copy = table.clone(part)
		local joint = (part[7] :: Vector3?) or (part[3] :: Vector3)
		copy[3] = (part[3] :: Vector3) - joint
		copy[5] = turn or part[5]
		copy[6], copy[7] = motion, ORIGIN
		return copy
	end

	local heads = motionIs("head")
	local ownHead = main[6] == "head" -- kraken and jellyfish are nothing but a head
	local headAt, headFrom = middle, math.max(trunk.X, trunk.Y, trunk.Z)
	if #heads > 0 and not ownHead then
		local biggest = heads[1]
		headAt = biggest[3]
		local size = biggest[2] :: Vector3
		headFrom = math.max(size.X, size.Y, size.Z)
	end

	local crest = CRESTS[def.planet]
	local bulk = length * 0.24
	local fins = motionIs("wingL")
	local arms = motionIs("clawL", "strideA")
	local side: { BodyPart }
	if #fins > 0 then
		side = { centered(fins[1], "wingL") }
	elseif #arms > 0 then
		side = { centered(arms[1], arms[1][6]) }
	else
		side = { { crest, V(0.7, 1, 0.8) * bulk, V(-0.3, 0.2, 0) * bulk, "skin", 60 } }
	end
	local tails = motionIs("tail")
	local tail = if #tails > 0
		then { centered(tails[1], "tail") }
		else {
			{
				crest,
				V(0.7, 1.3, 0.7) * bulk,
				V(0, 0.1, 0.5) * bulk,
				"skin",
				TIPPED,
				"tail",
				ORIGIN,
			},
		}
	return {
		first = halves[1],
		last = halves[2],
		isHead = function(part)
			return part[6] == "head" and not ownHead
		end,
		face = if ownHead or #heads == 0
			then { { main[1], trunk, middle, "skin", main[5], "head" } }
			else nil,
		neck = headAt,
		headSize = headFrom * (if ownHead then 0.6 else 1),
		back = CFrame.new(middle.X, middle.Y + trunk.Y * 0.36, middle.Z + trunk.Z * 0.1),
		side = V(-trunk.X * 0.36, middle.Y + trunk.Y * 0.18, middle.Z),
		tail = V(0, middle.Y - trunk.Y * 0.1, middle.Z + trunk.Z * 0.42),
		scale = length / 9,
		headAt = headAt,
		headFrom = headFrom,
		onBack = { { crest, V(0.8, 1, 1.2) * bulk, V(0, 0.25, 0) * bulk, "skin" } },
		onSide = side,
		asTail = tail,
	}
end

-- Grafts are written for bodies about nine units long, the derived ones are measured in their own.
local function graftOf(def: CreatureDef): Graft
	local known = GRAFTS[def.id]
	if known then
		return known
	end
	local graft = derive(def)
	local unit = 9 / math.max(def.size.X, def.size.Y, def.size.Z)
	for _, list in { graft.onBack, graft.onSide, graft.asTail } do
		for index, part in list do
			local copy = table.clone(part)
			copy[2] = (part[2] :: Vector3) * unit
			copy[3] = (part[3] :: Vector3) * unit
			list[index] = copy
		end
	end
	GRAFTS[def.id] = graft
	return graft
end

function Hybrids.canMix(def: CreatureDef): boolean
	return GRAFTS[def.id] ~= nil or HALVES[def.id] ~= nil
end

local function rotationOf(part: BodyPart): CFrame
	local turn = part[5]
	return if typeof(turn) == "CFrame" then turn else CFrame.Angles(0, 0, math.rad(turn or 0))
end

-- Copies parts that were written around `from` to `frame`; their colours become the second set.
local function transplant(
	body: { BodyPart },
	parts: { BodyPart },
	from: Vector3,
	frame: CFrame,
	scale: number,
	joint: Vector3?
)
	for _, part in parts do
		local ownJoint = part[7] :: Vector3?
		-- Ears nod with the head they are on.
		local motion = if joint and part[6] == "ear" then "head" else part[6]
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			frame * (((part[3] :: Vector3) - from) * scale),
			part[4] .. "2",
			frame.Rotation * rotationOf(part),
			motion,
			joint or (if ownJoint then frame * ((ownJoint - from) * scale) else nil),
		})
	end
end

local function addCrown(body: { BodyPart }, graft: Graft, joint: Vector3)
	local radius = graft.headSize * 0.32
	local top = graft.neck + V(0, graft.headSize * 0.62, 0.2)
	for index = 1, 6 do
		local turn = CFrame.Angles(0, index * math.pi / 3, 0)
		local spike = CFrame.new(top) * turn * CFrame.new(0, 0, -radius)
		local band = V(radius * 1.2, 0.35, 0.2)
		table.insert(body, { "Block", band, spike.Position, "gold", turn, "head", joint })
		local tip = spike * V(0, 0.45, 0)
		table.insert(body, { "Block", V(0.28, 0.8, 0.2), tip, "gold", turn, "head", joint })
	end
end

-- `income` belongs to the tier, everything else to the parents. Two of a kind always get two heads.
function Hybrids.build(
	base: CreatureDef,
	other: CreatureDef,
	tier: number,
	income: number,
	parts: number
): CreatureDef
	assert(Hybrids.canMix(base) and Hybrids.canMix(other), `cannot mix {base.id} and {other.id}`)
	local graft, gift = graftOf(base), graftOf(other)
	local double = base.id == other.id
	local function takes(part: number): boolean
		return bit32.band(parts, part) ~= 0
	end

	local newHead = double or takes(HEAD)
	local body = select(base.body, function(part)
		return not (newHead and graft.isHead(part)) and not (takes(TAIL) and part[6] == "tail")
	end)

	local head = gift.face or select(other.body, gift.isHead)
	local scale = graft.headSize / gift.headFrom
	local joint = graft.neck + V(0, -0.3, 0.45) * graft.headSize
	if double then
		for _, side in { -1, 1 } do
			local at = graft.neck + V(side * graft.headSize * 0.5, 0, 0)
			local frame = CFrame.new(at) * CFrame.Angles(0, math.rad(-side * 16), 0)
			transplant(body, head, gift.headAt, frame, scale * 0.85, joint)
		end
	elseif newHead then
		transplant(body, head, gift.headAt, CFrame.new(graft.neck), scale, joint)
	end
	if takes(BACK) then
		transplant(body, gift.onBack, ORIGIN, graft.back, graft.scale)
	end
	if takes(SIDES) then
		local sides = Body.build({}, gift.onSide)
		for index, part in sides do
			-- Body.build returns left and right in turn.
			local at = if index % 2 == 1 then graft.side else graft.side * V(-1, 1, 1)
			transplant(body, { part }, ORIGIN, CFrame.new(at), graft.scale)
		end
	end
	if takes(TAIL) then
		transplant(body, gift.asTail, ORIGIN, CFrame.new(graft.tail), graft.scale)
	end

	local ultra = tier == ULTRA_TIER
	if ultra then
		addCrown(body, graft, joint)
		Regalia.add(body, base.size, base.planet, other.planet)
	end

	local def = table.clone(base)
	local name = if double then `Doppel-{base.name}` else gift.first .. graft.last
	def.id = Hybrids.id(base.id, other.id, tier, parts)
	def.name = if ultra then `ULTRA {name}` else name
	def.tier = tier
	def.income = income
	def.spawnWeight = 0
	def.body = body
	def.second = {
		main = if double then base.main:Lerp(TOXIC, 0.35) else other.main,
		accent = if double then TOXIC else other.accent,
		material = other.material,
		gloss = other.gloss,
		tint = if double then TOXIC else nil,
	}
	def.ultra = ultra
	def.strongBody = base.tier > other.tier
	return def
end

return Hybrids
