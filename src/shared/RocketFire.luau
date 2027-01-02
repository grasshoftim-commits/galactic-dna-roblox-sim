--!strict
-- The fire of every rocket level: its colours and what flies around at the launch. The server
-- paints the engines with it, the clients draw jets, ground blast and trail from it.

export type Lump = {
	size: Vector3,
	color: Color3,
	stuff: Enum.Material,
}

export type Fire = {
	core: Color3, -- white-hot
	middle: Color3,
	outer: Color3,
	flecks: { Color3 }, -- sparks: young and old
	smoke: { Color3 }, -- near the engine, far away
	lumps: { Lump }, -- thrown out by the ground blast
	arcs: Color3?, -- lightning around the jet
}

local rgb = Color3.fromRGB
local NEON = Enum.Material.Neon

local RocketFire = {}

-- One row per level, in the order of the planets that they open.
RocketFire.LIST = {
	-- Magma: lava
	{
		core = rgb(255, 246, 210),
		middle = rgb(255, 150, 40),
		outer = rgb(255, 66, 12),
		flecks = { rgb(255, 225, 130), rgb(255, 80, 15) },
		smoke = { rgb(225, 165, 125), rgb(105, 100, 112) },
		lumps = {
			{
				size = Vector3.new(1.4, 1, 1.2),
				color = rgb(58, 40, 42),
				stuff = Enum.Material.Basalt,
			},
			{ size = Vector3.new(0.9, 0.8, 0.9), color = rgb(220, 60, 8), stuff = NEON },
		},
	},
	-- Electro: plasma lightning
	{
		core = rgb(238, 250, 255),
		middle = rgb(80, 205, 255),
		outer = rgb(105, 75, 255),
		flecks = { rgb(200, 245, 255), rgb(120, 90, 255) },
		smoke = { rgb(150, 175, 235), rgb(82, 82, 125) },
		lumps = {
			{
				size = Vector3.new(1.1, 0.3, 1.1),
				color = rgb(70, 80, 130),
				stuff = Enum.Material.Metal,
			},
			{ size = Vector3.new(0.3, 0.3, 1.8), color = rgb(40, 130, 200), stuff = NEON },
		},
		arcs = rgb(80, 190, 255),
	},
	-- Ice: crystals and frost
	{
		core = rgb(255, 255, 255),
		middle = rgb(135, 235, 255),
		outer = rgb(50, 130, 255),
		flecks = { rgb(255, 255, 255), rgb(130, 220, 255) },
		smoke = { rgb(240, 250, 255), rgb(150, 190, 225) },
		lumps = {
			{
				size = Vector3.new(0.7, 0.7, 2.2),
				color = rgb(175, 235, 255),
				stuff = Enum.Material.Ice,
			},
			{
				size = Vector3.new(1.2, 0.9, 1),
				color = rgb(245, 250, 255),
				stuff = Enum.Material.Snow,
			},
		},
	},
	-- Desert: golden sand
	{
		core = rgb(255, 252, 220),
		middle = rgb(255, 212, 85),
		outer = rgb(222, 140, 30),
		flecks = { rgb(255, 235, 150), rgb(60, 235, 215) },
		smoke = { rgb(240, 208, 145), rgb(190, 150, 98) },
		lumps = {
			{
				size = Vector3.new(1.4, 0.9, 0.9),
				color = rgb(222, 180, 110),
				stuff = Enum.Material.Sandstone,
			},
			{
				size = Vector3.new(0.9, 0.2, 0.9),
				color = rgb(240, 184, 62),
				stuff = Enum.Material.Metal,
			},
		},
	},
	-- Jungle: green leaves
	{
		core = rgb(250, 255, 215),
		middle = rgb(165, 240, 55),
		outer = rgb(25, 150, 50),
		flecks = { rgb(215, 255, 110), rgb(60, 185, 60) },
		smoke = { rgb(190, 215, 165), rgb(95, 118, 92) },
		lumps = {
			{
				size = Vector3.new(1.1, 0.15, 2),
				color = rgb(70, 165, 55),
				stuff = Enum.Material.Grass,
			},
			{
				size = Vector3.new(0.9, 0.15, 1.5),
				color = rgb(150, 205, 60),
				stuff = Enum.Material.Grass,
			},
			{
				size = Vector3.new(1.1, 0.9, 1),
				color = rgb(112, 122, 104),
				stuff = Enum.Material.Cobblestone,
			},
		},
	},
	-- Horror: ghost-green pumpkin fire
	{
		core = rgb(255, 250, 200),
		middle = rgb(95, 255, 140),
		outer = rgb(10, 145, 105),
		flecks = { rgb(255, 170, 60), rgb(90, 255, 130) },
		smoke = { rgb(140, 170, 160), rgb(62, 58, 82) },
		lumps = {
			{
				size = Vector3.new(1.3, 1.1, 1.3),
				color = rgb(238, 112, 24),
				stuff = Enum.Material.SmoothPlastic,
			},
			{
				size = Vector3.new(2, 0.2, 0.8),
				color = rgb(34, 28, 46),
				stuff = Enum.Material.Fabric,
			},
		},
	},
	-- Olympus: white and gold
	{
		core = rgb(255, 255, 255),
		middle = rgb(255, 230, 135),
		outer = rgb(150, 195, 255),
		flecks = { rgb(255, 250, 215), rgb(255, 200, 70) },
		smoke = { rgb(255, 252, 245), rgb(198, 208, 232) },
		lumps = {
			{
				size = Vector3.new(1.3, 1, 1.1),
				color = rgb(240, 238, 232),
				stuff = Enum.Material.Marble,
			},
			{
				size = Vector3.new(0.5, 0.15, 1.5),
				color = rgb(255, 205, 80),
				stuff = Enum.Material.Metal,
			},
		},
		arcs = rgb(255, 225, 130),
	},
	-- Medieval: royal red and blue
	{
		core = rgb(255, 244, 215),
		middle = rgb(255, 72, 48),
		outer = rgb(45, 80, 245),
		flecks = { rgb(255, 215, 100), rgb(255, 60, 50) },
		smoke = { rgb(205, 190, 195), rgb(98, 98, 116) },
		lumps = {
			{
				size = Vector3.new(1.3, 1.1, 1.2),
				color = rgb(128, 128, 138),
				stuff = Enum.Material.Cobblestone,
			},
			{
				size = Vector3.new(0.5, 0.3, 2.4),
				color = rgb(122, 80, 46),
				stuff = Enum.Material.WoodPlanks,
			},
		},
	},
	-- Shadow: violet void
	{
		core = rgb(248, 228, 255),
		middle = rgb(175, 70, 255),
		outer = rgb(62, 12, 140),
		flecks = { rgb(230, 160, 255), rgb(120, 30, 230) },
		smoke = { rgb(108, 72, 150), rgb(36, 26, 56) },
		lumps = {
			{
				size = Vector3.new(0.8, 0.8, 2.2),
				color = rgb(34, 24, 54),
				stuff = Enum.Material.Slate,
			},
			{ size = Vector3.new(0.4, 0.4, 1.4), color = rgb(110, 30, 170), stuff = NEON },
		},
		arcs = rgb(165, 60, 255),
	},
	-- Dino: burning amber
	{
		core = rgb(255, 248, 205),
		middle = rgb(255, 178, 28),
		outer = rgb(196, 62, 8),
		flecks = { rgb(255, 205, 70), rgb(120, 225, 80) },
		smoke = { rgb(222, 190, 145), rgb(108, 92, 82) },
		lumps = {
			{
				size = Vector3.new(0.5, 0.5, 2.4),
				color = rgb(240, 230, 200),
				stuff = Enum.Material.SmoothPlastic,
			},
			{
				size = Vector3.new(1, 0.9, 1),
				color = rgb(225, 125, 15),
				stuff = Enum.Material.Glass,
			},
			{
				size = Vector3.new(1.4, 1.1, 1.2),
				color = rgb(112, 84, 58),
				stuff = Enum.Material.Slate,
			},
		},
	},
} :: { Fire }

function RocketFire.of(level: any): Fire
	local list = RocketFire.LIST
	return list[if typeof(level) == "number" then math.clamp(level, 1, #list) else 1]
end

-- Neon is drawn much brighter than its colour; darker, purer colours come out as intended.
function RocketFire.deep(color: Color3): Color3
	local function channel(value: number): number
		return value ^ 1.6 * 0.7
	end
	return Color3.new(channel(color.R), channel(color.G), channel(color.B))
end

return RocketFire
