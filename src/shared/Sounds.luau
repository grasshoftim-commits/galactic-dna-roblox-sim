--!strict
-- Music and shot sounds. All of them come from the libraries that Roblox licensed for every
-- experience: APM Music, Pro Sound Effects and DistroKid (desert, medieval).

export type Layer = {
	asset: string,
	start: number, -- seconds of silence at the beginning that are skipped
	volume: number, -- the recordings differ a lot in loudness, this evens them out
	speed: number, -- below 1 sounds deeper and heavier
	peak: number?, -- see SHOW
}

export type Track = { asset: string, volume: number }

local Sounds = {}

-- "Lab" and the ids of the planets.
local MUSIC: { [string]: Track } = {
	Lab = { asset = "rbxassetid://9038191756", volume = 0.45 }, -- Laboratory Research
	magma = { asset = "rbxassetid://9042558268", volume = 0.6 }, -- Toxic Space
	electro = { asset = "rbxassetid://1843748008", volume = 0.6 }, -- Moving Drone 78
	-- Christmas Journey: awe-inspiring orchestra with glockenspiel
	ice = { asset = "rbxassetid://9038460626", volume = 0.6 },
	desert = { asset = "rbxassetid://91467503192880", volume = 0.55 }, -- Desert Throne
	jungle = { asset = "rbxassetid://1840382472", volume = 0.5 }, -- African Drums
	-- Dark Magic: tense yet comedic mallets and plucked strings for Halloween
	horror = { asset = "rbxassetid://1837467285", volume = 0.5 },
	olympus = { asset = "rbxassetid://1841702120", volume = 0.5 }, -- War of the Gods
	medieval = { asset = "rbxassetid://84333425304607", volume = 0.5 }, -- Medieval Drinking Song
	-- She Was a Great Leader: pensive choir over low drones
	shadow = { asset = "rbxassetid://9038328601", volume = 0.6 },
	dino = { asset = "rbxassetid://9045929119", volume = 0.55 }, -- Ancient Grounds
	-- In the rocket: hard, driving machine rock.
	Flight = { asset = "rbxassetid://1846093377", volume = 0.7 }, -- Robot Attack (B)
	-- Stolen DNA in the hands: quick, nervous drums.
	Heist = { asset = "rbxassetid://1837865306", volume = 0.75 }, -- Chasing the Cure (Perc)
	-- While a creature runs after the player: fast action.
	Chase = { asset = "rbxassetid://1848107567", volume = 0.8 }, -- Adrenalin Overkill
}

-- Each effect has several recordings, one of them is played.
local EFFECTS: { [string]: { Layer } } = {
	thunder = {
		{ asset = "rbxassetid://9126082657", start = 0, volume = 0.9, speed = 1 },
		{ asset = "rbxassetid://9126082854", start = 0, volume = 0.9, speed = 1.05 },
		{ asset = "rbxassetid://9126083062", start = 0, volume = 0.9, speed = 1 },
	},
	eruption = {
		{ asset = "rbxassetid://9126083117", start = 0, volume = 1.6, speed = 0.6 },
	},
	-- A ball or a tornado hits the player.
	bump = {
		{ asset = "rbxasset://sounds/action_jump_land.mp3", start = 0, volume = 1.6, speed = 0.55 },
		{ asset = "rbxassetid://9117848644", start = 0, volume = 0.9, speed = 0.5 },
	},
	coconut = {
		{ asset = "rbxassetid://9117848644", start = 0, volume = 1.2, speed = 0.6 },
		{ asset = "rbxasset://sounds/action_jump_land.mp3", start = 0, volume = 1.3, speed = 0.9 },
	},
	arrow = {
		{ asset = "rbxasset://sounds/action_jump_land.mp3", start = 0, volume = 0.9, speed = 1.9 },
	},
	-- A monkey throws something. Each recording in two pitches.
	screech = {
		{ asset = "rbxassetid://9125438563", start = 0, volume = 0.8, speed = 1 },
		{ asset = "rbxassetid://9125438563", start = 0, volume = 0.8, speed = 1.18 },
		{ asset = "rbxassetid://9125438821", start = 0, volume = 0.8, speed = 1.08 },
		{ asset = "rbxassetid://9125438821", start = 0, volume = 0.8, speed = 1.3 },
	},
	-- A piranha jumps.
	splash = {
		{ asset = "rbxassetid://9125703162", start = 0, volume = 0.7, speed = 1 },
		{ asset = "rbxassetid://9125703162", start = 0, volume = 0.7, speed = 1.25 },
		{ asset = "rbxassetid://9125703162", start = 0, volume = 0.7, speed = 1.5 },
	},
	meteor = {
		{ asset = "rbxasset://sounds/impact_explosion_03.mp3", start = 0, volume = 1, speed = 0.8 },
	},
}

-- Sounds without a place in the world, see Sfx. Without `seconds` they play until they are stopped.
local UI: { [string]: { layers: { Layer }, seconds: number? } } = {
	click = {
		seconds = 0.4,
		layers = {
			{ asset = "rbxasset://sounds/clickfast.wav", start = 0, volume = 0.9, speed = 1.1 },
		},
	},
	-- One pop of a mouth.
	plop = {
		seconds = 0.22,
		layers = { { asset = "rbxassetid://9117848644", start = 0, volume = 1.1, speed = 1 } },
	},
	-- Short, soft cash register.
	perfect = {
		seconds = 0.9,
		layers = { { asset = "rbxassetid://9113728049", start = 0, volume = 0.45, speed = 1.15 } },
	},
	fail = {
		seconds = 0.7,
		layers = { { asset = "rbxassetid://9113085663", start = 0, volume = 0.5, speed = 0.6 } },
	},
	rebirth = {
		seconds = 6,
		layers = {
			{ asset = "rbxassetid://9048764286", start = 0, volume = 1, speed = 0.8 },
			{ asset = "rbxassetid://9126083117", start = 0, volume = 1.6, speed = 0.7 },
		},
	},
	-- The own rocket: a rising howl, roaring engines and a blow at the launch, a muffled rumble inside.
	launch = {
		seconds = 9,
		layers = {
			{ asset = "rbxassetid://9119413354", start = 0, volume = 1.5, speed = 1.25 },
			{ asset = "rbxassetid://9116225841", start = 0.22, volume = 1.2, speed = 0.3 },
			{ asset = "rbxassetid://9113066193", start = 0, volume = 1, speed = 0.8 },
			{ asset = "rbxassetid://9126083117", start = 0, volume = 1.3, speed = 0.5 },
		},
	},
	-- The UFO event. A siren out of space for everybody, wherever they are ...
	ufoCall = {
		seconds = 4.5,
		layers = {
			{ asset = "rbxassetid://9119807232", start = 0, volume = 0.8, speed = 1.9 },
			{ asset = "rbxassetid://9113804436", start = 0, volume = 0.35, speed = 0.45 },
		},
	},
	-- ... then the mothership in the lobby: it howls down and stops with a blow,
	ufoArrive = {
		seconds = 6,
		layers = {
			{ asset = "rbxassetid://9119420108", start = 6, volume = 1.2, speed = 1.5 },
			{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.8, speed = 0.4 },
		},
	},
	ufoStop = {
		seconds = 5,
		layers = {
			{ asset = "rbxassetid://1843025832", start = 0, volume = 0.8, speed = 0.9 },
			{ asset = "rbxassetid://9126083117", start = 0, volume = 1.2, speed = 0.45 },
		},
	},
	-- hums while it hangs there,
	ufoHum = {
		seconds = 10.5,
		layers = {
			{ asset = "rbxassetid://9119838740", start = 0, volume = 0.8, speed = 1 },
		},
	},
	-- opens the hatch for the small ones,
	ufoHatch = {
		seconds = 3.5,
		layers = {
			{ asset = "rbxassetid://9125787126", start = 0, volume = 0.9, speed = 0.8 },
			{ asset = "rbxassetid://9126080472", start = 0.9, volume = 1.6, speed = 1.5 },
		},
	},
	-- winds itself up and is gone with a bang.
	ufoCharge = {
		seconds = 1.8,
		layers = {
			{ asset = "rbxassetid://9112886174", start = 0, volume = 0.9, speed = 1.6 },
			{ asset = "rbxassetid://9119413354", start = 0, volume = 0.9, speed = 1.5 },
		},
	},
	ufoLeave = {
		seconds = 5,
		layers = {
			{ asset = "rbxassetid://1843025864", start = 0, volume = 0.8, speed = 1.1 },
			{ asset = "rbxassetid://9116417467", start = 1.5, volume = 1, speed = 0.9 },
			{ asset = "rbxassetid://9116225841", start = 0.22, volume = 0.9, speed = 0.5 },
		},
	},
	-- The horror planet: the church bell, then the wind out of the graves.
	ghostBell = {
		seconds = 7,
		layers = {
			{ asset = "rbxassetid://9113804436", start = 0, volume = 1.1, speed = 0.7 },
			{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.35, speed = 0.4 },
		},
	},
	ghostHour = {
		seconds = 7,
		layers = {
			{ asset = "rbxassetid://9114228774", start = 2, volume = 1.4, speed = 1.1 },
			{ asset = "rbxassetid://9118784956", start = 0.17, volume = 0.9, speed = 0.4 },
		},
	},
	flight = {
		layers = { { asset = "rbxassetid://9119413402", start = 0, volume = 0.45, speed = 1 } },
	},
}

-- By gun id. The layers of a gun play at the same time.
local SHOTS: { [string]: { Layer } } = {
	-- Short, bright crack.
	spark = {
		{ asset = "rbxassetid://9118782788", start = 0.19, volume = 1.7, speed = 1.2 },
	},
	-- Electric arc with a small blast.
	volt = {
		{ asset = "rbxassetid://9114277757", start = 0, volume = 1.5, speed = 1.15 },
		{ asset = "rbxassetid://9118801637", start = 0.16, volume = 1.5, speed = 1.5 },
	},
	-- High ray, then breaking ice.
	frost = {
		{ asset = "rbxassetid://9118792593", start = 0.2, volume = 0.7, speed = 1.45 },
		{ asset = "rbxassetid://9114857058", start = 0.38, volume = 1, speed = 1.3 },
	},
	-- Wobbling blast with a springy ring.
	plasma = {
		{ asset = "rbxassetid://9118784956", start = 0.17, volume = 1.5, speed = 0.85 },
	},
	-- Deep cannon with a long laser tail.
	photon = {
		{ asset = "rbxassetid://9118792735", start = 0.2, volume = 1.1, speed = 0.7 },
		{ asset = "rbxassetid://9116225841", start = 0.22, volume = 1.2, speed = 0.85 },
	},
	-- Space bends: falling metallic tone over a slow torpedo.
	quantum = {
		{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.75, speed = 0.8 },
		{ asset = "rbxassetid://9118789193", start = 0.21, volume = 0.9, speed = 0.75 },
	},
	-- From here on the recordings repeat, but every gun mixes and tunes them in its own way.
	-- High torpedo with a wobble: a hard clap of sound.
	sonic = {
		{ asset = "rbxassetid://9118789193", start = 0.21, volume = 0.9, speed = 1.6 },
		{ asset = "rbxassetid://9118784956", start = 0.17, volume = 1.1, speed = 1.5 },
	},
	-- Ringing splinters.
	crystal = {
		{ asset = "rbxassetid://9114857058", start = 0.38, volume = 0.9, speed = 1.9 },
		{ asset = "rbxassetid://9113804436", start = 0, volume = 0.7, speed = 2.2 },
	},
	-- Heavy arc with thunder right behind it.
	twin = {
		{ asset = "rbxassetid://9114277757", start = 0, volume = 1.5, speed = 0.8 },
		{ asset = "rbxassetid://9126082854", start = 0, volume = 0.8, speed = 1.6 },
	},
	-- A burst of fire with a cry above it.
	phoenix = {
		{ asset = "rbxassetid://9126083117", start = 0, volume = 1.2, speed = 1.35 },
		{ asset = "rbxassetid://9118792593", start = 0.2, volume = 0.6, speed = 0.85 },
	},
	-- Everything drops: very low tone and a dull blow.
	gravity = {
		{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.8, speed = 0.5 },
		{ asset = "rbxassetid://9118801637", start = 0.16, volume = 1.5, speed = 0.7 },
	},
	-- Growl and a breath of fire.
	dragon = {
		{ asset = "rbxassetid://9118784956", start = 0.17, volume = 1.4, speed = 0.5 },
		{ asset = "rbxassetid://9126083117", start = 0, volume = 1.3, speed = 0.85 },
	},
	-- Forge: hammer on metal, then the cannon.
	sun = {
		{ asset = "rbxassetid://9113804436", start = 0, volume = 1, speed = 1.1 },
		{ asset = "rbxassetid://9118792735", start = 0.2, volume = 1, speed = 1.1 },
	},
	-- The deepest pull, rocks break on the way in.
	hole = {
		{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.7, speed = 0.35 },
		{ asset = "rbxassetid://9116225841", start = 0.22, volume = 0.9, speed = 0.5 },
		{ asset = "rbxassetid://9118692384", start = 0, volume = 1.1, speed = 0.8 },
	},
	-- Long ray with a glittering tail.
	galaxy = {
		{ asset = "rbxassetid://9116225841", start = 0.22, volume = 0.9, speed = 1.5 },
		{ asset = "rbxassetid://9118792593", start = 0.2, volume = 0.6, speed = 0.6 },
		{ asset = "rbxassetid://9114857058", start = 0.38, volume = 0.7, speed = 0.75 },
	},
	-- Everything at once: cannon, thunder and a deep bell.
	bang = {
		{ asset = "rbxassetid://9118792735", start = 0.2, volume = 1.2, speed = 0.5 },
		{ asset = "rbxassetid://9126082657", start = 0, volume = 0.9, speed = 1.2 },
		{ asset = "rbxassetid://9113804436", start = 0, volume = 0.9, speed = 0.55 },
	},
}

-- The fusion show, see client Show.Score. `peak`: second of the recording that is its loudest one;
-- rising sounds are timed by it. With `variants` only one of the layers is played.
type Cue = { layers: { Layer }, seconds: number?, variants: boolean? }

local function layer(
	id: number,
	volume: number,
	speed: number?,
	start: number?,
	peak: number?
): Layer
	return {
		asset = `rbxassetid://{id}`,
		volume = volume,
		speed = speed or 1,
		start = start or 0,
		peak = peak,
	}
end

local SHOW: { [string]: Cue } = {
	-- Quiet floors under a scene.
	lab = { layers = { layer(1843739421, 0.5) } }, -- Heavy Drone 9
	space = { layers = { layer(1843756147, 0.7, 1, 4) } }, -- Low Drone 23
	choir = { layers = { layer(1843820494, 0.8, 1, 1), layer(1843756147, 0.4, 1, 4) } },

	-- Rising ones, a different one for each planet.
	riseMagma = { layers = { layer(1843028152, 0.8, 1, 0, 8) } }, -- Low Roller
	riseElectro = { layers = { layer(9048831414, 1, 1, 0, 8.7) } }, -- Early Grave Rise
	riseIce = { layers = { layer(1842461987, 0.9, 1, 0, 12.2) } }, -- Ancient Revival
	riseDesert = { layers = { layer(1837834517, 0.7, 1, 0, 9.9) } }, -- Tangled Riser
	riseWild = { layers = { layer(1842481608, 0.9, 1, 0, 9.4) } }, -- Hunger Run
	riseHuge = { layers = { layer(1843035422, 0.8, 1, 0, 13.4) } }, -- Noise Rise 13
	whoosh = { layers = { layer(9116417467, 0.7, 1, 0.6, 2), layer(9116416708, 0.8, 0.8, 1, 2.2) } },
	-- Everything is sucked in.
	suck = {
		layers = {
			layer(9114364772, 3, 0.8, 0.8, 3),
			layer(9126080472, 3, 0.8, 0.9, 1.8),
			layer(1843028140, 0.7, 1, 0, 8.1),
		},
	},

	-- A camera that is thrown around.
	whip = {
		variants = true,
		seconds = 1.6,
		layers = {
			layer(9116411685, 2.4, 1, 0.75),
			layer(9116415614, 2.4, 1, 0.55),
			layer(9116415881, 2.2, 1, 0.75),
		},
	},
	launch = {
		seconds = 4,
		layers = {
			layer(1843023670, 0.9), -- Rumble Slam
			layer(9116417467, 1, 0.9, 1.6),
			layer(9126083117, 2, 0.6),
		},
	},

	-- Blows, from small to huge.
	beat = { seconds = 0.45, layers = { layer(9043341776, 0.5, 0.9) } }, -- Sine Boom
	charge = {
		seconds = 1.4,
		layers = { layer(9126080472, 2.6, 1.2, 0.9), layer(9043342063, 0.35, 1.5) },
	},
	hit = { seconds = 3, layers = { layer(1843025542, 0.9), layer(9043341958, 0.25, 1.2) } },
	slam = { layers = { layer(1843025832, 0.9), layer(1843023670, 0.5) } }, -- Bikini Boom
	nova = {
		layers = {
			layer(1843025864, 1),
			layer(1843024924, 0.8), -- Distant Explosion
			layer(9043341958, 0.4, 0.8),
			layer(9126083117, 2.2, 0.5),
		},
	},
	drop = { seconds = 3, layers = { layer(1843027392, 0.9) } }, -- Power Out

	-- What the planets sound like.
	lava = {
		seconds = 5,
		layers = { layer(9126083117, 2.2, 0.6), layer(9118692384, 1.4, 0.6, 0.3) },
	},
	thunder = {
		variants = true,
		seconds = 5,
		layers = {
			layer(9126082657, 1.8),
			layer(9126082854, 1.4, 1.05),
			layer(9126083062, 1.4),
		},
	},
	ice = {
		seconds = 3,
		layers = { layer(9114857058, 1, 0.7, 0.38), layer(9114220520, 0.8, 1.2, 3.6) },
	},
	sand = {
		seconds = 4,
		layers = { layer(9118657596, 1.6, 1.1, 11), layer(9117933436, 0.8, 0.8) },
	},
	zap = { seconds = 0.9, layers = { layer(9114277757, 2, 0.9), layer(9114236059, 2.5, 1, 6.2) } },
	glass = { seconds = 2, layers = { layer(9114857058, 1.1, 0.9, 0.38) } },
	crack = { seconds = 1.2, layers = { layer(9114857058, 0.6, 1.5, 0.38) } },
	clank = { seconds = 3, layers = { layer(9113804436, 1, 0.5), layer(9043341776, 0.25, 1.2) } },
	bell = { seconds = 3, layers = { layer(9113804436, 0.8, 1.1) } },
	pop = { seconds = 1, layers = { layer(9117848644, 1.2, 0.7) } },

	-- The new creature: a tiger and a polar bear, slowed down until they are monsters.
	roar = {
		seconds = 5,
		layers = {
			layer(9120047949, 0.8, 0.6, 0.3),
			layer(9117733732, 0.9, 0.42, 0.25),
			layer(9043341958, 0.25, 1),
		},
	},
	stingMagma = { layers = { layer(1839895012, 0.75) } }, -- All Action Hero
	stingElectro = { layers = { layer(1848014986, 0.7) } }, -- The Ultimate Challenge
	stingIce = { layers = { layer(1842057131, 0.85) } }, -- Solar Lights
	stingDesert = { layers = { layer(1845310172, 0.85) } }, -- Middle East Journey
	stingTrait = { layers = { layer(9044820101, 0.85) } }, -- Spiral
}

-- Voices of the creatures for their gestures, see client Gestures; the names are used there.
export type Voice = Layer & { seconds: number }
local function voice(id: number, volume: number, seconds: number, speed: number?): Voice
	return {
		asset = `rbxassetid://{id}`,
		start = 0,
		volume = volume,
		speed = speed or 1,
		seconds = seconds,
	}
end
local GESTURES: { [string]: Voice } = {
	lionRoar = voice(9116302511, 0.5, 3),
	longRoar = voice(9125629454, 0.5, 4),
	wolfHowl = voice(9120790529, 0.4, 4.5),
	ravenCaw = voice(9118066673, 0.4, 2.5),
	horseWhinny = voice(609578817, 0.4, 3),
	catHiss = voice(71522230632243, 0.35, 2),
	snakeHiss = voice(71522230632243, 0.25, 1.2, 1.35),
	chimpCall = voice(9125438563, 0.4, 3.2),
}

Sounds.MUSIC = MUSIC
Sounds.SHOTS = SHOTS
Sounds.EFFECTS = EFFECTS
Sounds.SHOW = SHOW
Sounds.UI = UI
Sounds.GESTURES = GESTURES

return Sounds
