--!strict
-- Music and shot sounds. All of them come from the libraries that Roblox licensed for every
-- experience: APM Music, Pro Sound Effects and DistroKid (desert).

export type Layer = {
	asset: string,
	start: number, -- seconds of silence at the beginning that are skipped
	volume: number, -- the recordings differ a lot in loudness, this evens them out
	speed: number, -- below 1 sounds deeper and heavier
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
	-- In the rocket: hard, driving machine rock.
	Flight = { asset = "rbxassetid://1846093377", volume = 0.7 }, -- Robot Attack (B)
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
	-- Fusion show: energy that builds up, the big bang, and the black hole.
	charge = {
		{ asset = "rbxassetid://9116225841", start = 0.22, volume = 1.1, speed = 0.45 },
	},
	bang = {
		{ asset = "rbxassetid://9126083117", start = 0, volume = 2.4, speed = 0.8 },
	},
	collapse = {
		{ asset = "rbxassetid://9116226996", start = 0.14, volume = 1.1, speed = 0.4 },
	},
	-- A world breaks, the clock in the black hole ticks and strikes, the screen cracks.
	rocks = {
		{ asset = "rbxassetid://9118692384", start = 0, volume = 1.8, speed = 0.7 },
	},
	tick = {
		{ asset = "rbxasset://sounds/clickfast.wav", start = 0, volume = 1.6, speed = 0.75 },
	},
	bell = {
		{ asset = "rbxassetid://9113804436", start = 0, volume = 1.3, speed = 0.7 },
	},
	glass = {
		{ asset = "rbxassetid://9114857058", start = 0.38, volume = 1.4, speed = 0.9 },
	},
	-- The animations of Show.Gentle, Show.Wild and Show.Dark.
	pop = { { asset = "rbxassetid://9117848644", start = 0, volume = 1.4, speed = 0.7 } },
	click = { { asset = "rbxasset://sounds/clickfast.wav", start = 0, volume = 1.4, speed = 1.3 } },
	crack = { { asset = "rbxassetid://9114857058", start = 0.38, volume = 0.9, speed = 1.6 } },
	pour = { { asset = "rbxassetid://9117864897", start = 0, volume = 1.6, speed = 1 } },
	steel = { { asset = "rbxassetid://9113804436", start = 0, volume = 1.4, speed = 0.45 } },
	tear = { { asset = "rbxassetid://9117933436", start = 0, volume = 2, speed = 1.3 } },
	heart = { { asset = "rbxassetid://9118801637", start = 0.16, volume = 2, speed = 0.4 } },
	stomp = { { asset = "rbxassetid://9118692384", start = 0, volume = 1.6, speed = 0.5 } },
	growl = { { asset = "rbxassetid://9113980319", start = 0, volume = 0.9, speed = 0.65 } },
	roar = { { asset = "rbxassetid://9113980319", start = 0, volume = 1.6, speed = 0.9 } },
	whisper = { { asset = "rbxassetid://9116226996", start = 0.14, volume = 0.6, speed = 0.3 } },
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
	-- The mothership: a deep tone that falls out of nowhere; then a howl and a blow when it leaves.
	ufoArrive = {
		seconds = 5,
		layers = {
			{ asset = "rbxassetid://9116226996", start = 0.14, volume = 0.8, speed = 0.4 },
			{ asset = "rbxassetid://9126083117", start = 0, volume = 0.8, speed = 0.5 },
		},
	},
	ufoLeave = {
		seconds = 4,
		layers = {
			{ asset = "rbxassetid://9119413354", start = 0, volume = 0.9, speed = 1.5 },
			{ asset = "rbxassetid://9116225841", start = 0.22, volume = 0.9, speed = 0.5 },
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

Sounds.MUSIC = MUSIC
Sounds.SHOTS = SHOTS
Sounds.EFFECTS = EFFECTS
Sounds.UI = UI

return Sounds
