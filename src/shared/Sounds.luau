--!strict
-- Music and shot sounds. All of them come from the libraries that Roblox licensed for every
-- experience: APM Music and Pro Sound Effects.

export type Layer = {
	asset: string,
	start: number, -- seconds of silence at the beginning that are skipped
	volume: number, -- the recordings differ a lot in loudness, this evens them out
	speed: number, -- below 1 sounds deeper and heavier
}

export type Track = { asset: string, volume: number }

local Sounds = {}

-- "Lab" and the ids of the planets. During a flight the last track goes on.
local MUSIC: { [string]: Track } = {
	Lab = { asset = "rbxassetid://9038191756", volume = 0.45 }, -- Laboratory Research
	magma = { asset = "rbxassetid://9042558268", volume = 0.6 }, -- Toxic Space
	electro = { asset = "rbxassetid://1843748008", volume = 0.6 }, -- Moving Drone 78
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
}

Sounds.MUSIC = MUSIC
Sounds.SHOTS = SHOTS
Sounds.EFFECTS = EFFECTS

return Sounds
