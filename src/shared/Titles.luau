--!strict
-- The name above the head of a player: every rebirth brings a mightier one.

export type Title = {
	name: string,
	colors: { Color3 }, -- from top to bottom, or running through the letters
	icon: string,
	rank: number, -- 0 to 8, decides how much it shines
}

local rgb = Color3.fromRGB

local Titles = {}

-- First without a rebirth, then one for every rebirth.
Titles.LIST = {
	{ name = "DNA-Neuling", icon = "🧪", colors = { rgb(215, 225, 240), rgb(150, 165, 190) } },
	{ name = "Gen-Jäger", icon = "🧬", colors = { rgb(190, 255, 170), rgb(60, 200, 90) } },
	{
		name = "Mutanten-Meister",
		icon = "⚗️",
		colors = { rgb(150, 235, 255), rgb(40, 140, 255) },
	},
	{
		name = "Planeten-Plünderer",
		icon = "🪐",
		colors = { rgb(255, 215, 130), rgb(255, 120, 30) },
	},
	{
		name = "Sternen-Kommandant",
		icon = "⭐",
		colors = { rgb(255, 250, 170), rgb(255, 190, 20) },
	},
	{
		name = "Galaxie-Bezwinger",
		icon = "🌌",
		colors = { rgb(235, 170, 255), rgb(125, 50, 255) },
	},
	{ name = "Kosmos-Titan", icon = "☄️", colors = { rgb(255, 150, 150), rgb(225, 15, 50) } },
	{
		name = "Herrscher der Zeit",
		icon = "⏳",
		colors = { rgb(255, 255, 255), rgb(90, 255, 240), rgb(40, 90, 255) },
	},
	{
		name = "GOTT DES UNIVERSUMS",
		icon = "👑",
		colors = {
			rgb(255, 80, 120),
			rgb(255, 210, 60),
			rgb(90, 255, 150),
			rgb(80, 190, 255),
			rgb(220, 100, 255),
		},
	},
} :: { any }

for index, title in Titles.LIST do
	title.rank = index - 1
end

function Titles.of(rebirths: number): Title
	return Titles.LIST[math.clamp(rebirths + 1, 1, #Titles.LIST)]
end

return Titles
