--!strict
-- The name above the head of a player: every rebirth brings a mightier one.

export type Title = {
	name: string,
	colors: { Color3 }, -- from top to bottom, or running through the letters
	icon: string,
	rank: number, -- 0 to 8, decides how much it shines
}

local BEST_RANK = 8

local function rgb(...: number): Color3
	return Color3.fromRGB(...)
end

local Titles = {}

-- First without a rebirth, then one for every rebirth.
Titles.LIST = {
	{ name = "DNA-Neuling", icon = "🧪", colors = { rgb(215, 225, 240), rgb(150, 165, 190) } },
	{ name = "Gen-Jäger", icon = "🧬", colors = { rgb(190, 255, 170), rgb(60, 200, 90) } },
	{ name = "Zellen-Bastler", icon = "🔬", colors = { rgb(175, 255, 225), rgb(20, 190, 150) } },
	{
		name = "Mutanten-Meister",
		icon = "⚗️",
		colors = { rgb(150, 235, 255), rgb(40, 140, 255) },
	},
	{ name = "Vulkan-Bändiger", icon = "🌋", colors = { rgb(255, 200, 120), rgb(255, 80, 20) } },
	{ name = "Blitz-Reiter", icon = "⚡", colors = { rgb(255, 255, 170), rgb(70, 160, 255) } },
	{
		name = "Planeten-Plünderer",
		icon = "🪐",
		colors = { rgb(255, 215, 130), rgb(255, 120, 30) },
	},
	{ name = "Eis-Brecher", icon = "❄️", colors = { rgb(235, 255, 255), rgb(90, 190, 255) } },
	{
		name = "Kometen-Fänger",
		icon = "☄️",
		colors = { rgb(200, 240, 255), rgb(70, 100, 255) },
	},
	{ name = "Pharao der Gene", icon = "🏺", colors = { rgb(255, 240, 150), rgb(215, 140, 20) } },
	{
		name = "Sternen-Kommandant",
		icon = "⭐",
		colors = { rgb(255, 250, 170), rgb(255, 190, 20) },
	},
	{ name = "Dschungel-König", icon = "🌴", colors = { rgb(200, 255, 120), rgb(20, 150, 50) } },
	{ name = "Bestien-Zähmer", icon = "🐾", colors = { rgb(255, 205, 165), rgb(200, 90, 40) } },
	{ name = "Albtraum-Fürst", icon = "🎃", colors = { rgb(255, 185, 70), rgb(120, 30, 170) } },
	{
		name = "Galaxie-Bezwinger",
		icon = "🌌",
		colors = { rgb(235, 170, 255), rgb(125, 50, 255) },
	},
	{
		name = "Olymp-Stürmer",
		icon = "🏛️",
		colors = { rgb(255, 255, 235), rgb(255, 205, 70) },
	},
	{ name = "Kosmos-Titan", icon = "💥", colors = { rgb(255, 150, 150), rgb(225, 15, 50) } },
	{
		name = "Drachen-König",
		icon = "🐉",
		colors = { rgb(255, 235, 130), rgb(235, 40, 60), rgb(120, 10, 60) },
	},
	{
		name = "Schatten-Kaiser",
		icon = "🌑",
		colors = { rgb(200, 255, 245), rgb(30, 190, 180), rgb(75, 30, 150) },
	},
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
	title.rank = math.floor((index - 1) / (#Titles.LIST - 1) * BEST_RANK)
end

function Titles.of(rebirths: number): Title
	return Titles.LIST[math.clamp(rebirths + 1, 1, #Titles.LIST)]
end

return Titles
