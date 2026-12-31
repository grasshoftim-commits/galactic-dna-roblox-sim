--!strict
-- The looks of the first four levels. They share the chassis: a slim hull with layered panels, a
-- cockpit, four boosters on the diagonals and three swept fins between them.

local Kit = require(script.Parent.Parent.Kit)
local Parts = require(script.Parent.Parent.RocketParts)

type Yard = Parts.Yard
type Paint = Parts.Paint

local out, disc, orb, engine = Parts.out, Parts.disc, Parts.orb, Parts.engine
local chassis, canards, halo = Parts.chassis, Parts.canards, Parts.halo
local crystal, blade, cone = Parts.crystal, Parts.blade, Parts.cone

local RADIUS = Parts.RADIUS
local TOP = 20 -- where the nose begins
local WHITE = Color3.fromRGB(238, 241, 248)
local STEEL = Color3.fromRGB(135, 142, 160)
local BLACK = Color3.new()
local BASALT = Color3.fromRGB(52, 42, 46)
local LAVA = Color3.fromRGB(255, 110, 25)
local PLASMA = Color3.fromRGB(90, 210, 255)
local ICE = Color3.fromRGB(175, 240, 255)
local TURQUOISE = Color3.fromRGB(60, 235, 215)
local LAPIS = Color3.fromRGB(28, 62, 160)
local METAL = Enum.Material.Metal
local NEON = Enum.Material.Neon

---------------------------------------------------------------------------
-- Level 1: white racer in the colour of the lab

local function buildMagma(yard: Yard)
	local color = yard.color
	local paint: Paint = {
		hull = WHITE,
		panel = Color3.fromRGB(196, 203, 220),
		stuff = METAL,
		nose = color,
		fin = color,
		plate = color:Lerp(BLACK, 0.45),
		metal = STEEL,
		glow = color,
		line = color,
	}
	chassis(yard, paint, Color3.fromRGB(70, 170, 235), color, METAL)
	canards(yard, paint)
	-- Lava runs over the edges of the fins and glows between dark plates on the boosters.
	for turn = 90, 270, 90 do
		local top = out(yard, turn, 4.3, 11.6).Position
		local low = out(yard, turn, 7.6, 6.4).Position
		Kit.beam(yard.model, top, low, 0.8, BASALT, Enum.Material.Basalt)
		for i = 0, 2 do
			local at = CFrame.new(top:Lerp(low, 0.2 + i * 0.3)) * yard.frame.Rotation
			Kit.neon(yard.model, Vector3.new(0.95, 0.5, 0.95), at, LAVA)
		end
	end
	for i = 0, 3 do
		local at = out(yard, 45 + 90 * i, 5.55, 5.7)
		Kit.part(yard.model, Vector3.new(1.3, 1.7, 0.3), at, BASALT, Enum.Material.Basalt)
		Kit.neon(yard.model, Vector3.new(0.3, 1.2, 0.36), at, LAVA)
	end
	-- The tip is a small volcano.
	cone(yard, yard.frame * CFrame.new(0, 26.6, 0), 1.9, 2.6, 4, BASALT, Enum.Material.Basalt)
	local fire = orb(yard, yard.frame * CFrame.new(0, 29, 0), 1.1, LAVA)
	Kit.light(fire, LAVA, 20, 1.2)
end

---------------------------------------------------------------------------
-- Level 2: midnight blue with plasma rings, lightning and engines on the fins

local function buildPlasma(yard: Yard)
	local model = yard.model
	local paint: Paint = {
		hull = Color3.fromRGB(38, 42, 84),
		panel = Color3.fromRGB(74, 58, 150),
		stuff = METAL,
		nose = Color3.fromRGB(52, 48, 120),
		fin = Color3.fromRGB(46, 50, 104),
		plate = Kit.VIOLET:Lerp(BLACK, 0.3),
		metal = Color3.fromRGB(120, 130, 175),
		glow = PLASMA,
		line = yard.color,
	}
	chassis(yard, paint, PLASMA, Kit.VIOLET, METAL)
	canards(yard, paint)
	-- Plasma ring on four spokes.
	halo(yard, 23.5, 5.3, 16, Vector2.new(0.4, 0.5), function(i)
		return if i % 4 == 0 then Kit.VIOLET else PLASMA
	end)
	for i = 0, 3 do
		local spoke = out(yard, 45 + 90 * i, 4.1, 23.5)
		Kit.part(model, Vector3.new(0.35, 0.35, 2.2), spoke, Kit.GOLD, METAL)
	end
	-- Lightning on both sides of the cockpit.
	for _, side in { -1, 1 } do
		local last: Vector3? = nil
		for i = 0, 4 do
			local turn = side * (if i % 2 == 0 then 24 else 38)
			local to = out(yard, turn, 3.85, 10.8 + i * 2.1).Position
			if last then
				Kit.beam(model, last, to, 0.36, PLASMA, NEON)
			end
			last = to
		end
	end
	-- An engine at the end of every fin.
	for turn = 90, 270, 90 do
		local axis = out(yard, turn, 8.2, 0)
		Kit.disc(model, 0.85, 5.6, axis * Vector3.new(0, 5.2, 0), paint.hull, METAL)
		Kit.ellipsoid(model, Vector3.new(1.7, 4, 1.7), axis * CFrame.new(0, 8, 0), PLASMA, NEON)
		Kit.disc(model, 1, 0.3, axis * Vector3.new(0, 7.2, 0), Kit.VIOLET, NEON)
		engine(yard, axis * Vector3.new(0, 1.5, 0), 0.9, 0.35, 2)
	end
	-- Tesla coil on the tip.
	for i = 0, 2 do
		disc(yard, 28 + i * 0.55, 0.95 - i * 0.18, 0.24, Kit.GOLD, METAL)
	end
	Kit.light(orb(yard, yard.frame * CFrame.new(0, 30, 0), 1.5, PLASMA), PLASMA, 26, 1.6)
end

---------------------------------------------------------------------------
-- Level 3: chrome that ice crystals grow out of, under northern lights

local AURORA = {
	Color3.fromRGB(70, 255, 160),
	Color3.fromRGB(80, 235, 255),
	Color3.fromRGB(150, 130, 255),
}

local function buildIce(yard: Yard)
	local chrome = Color3.fromRGB(205, 222, 240)
	local paint: Paint = {
		hull = chrome,
		panel = Color3.fromRGB(110, 185, 235),
		stuff = Enum.Material.Ice,
		nose = Color3.fromRGB(150, 215, 250),
		fin = Color3.fromRGB(120, 195, 240),
		plate = Color3.fromRGB(235, 248, 255),
		metal = chrome,
		glow = ICE,
		line = yard.color,
	}
	chassis(yard, paint, Color3.fromRGB(40, 110, 200), ICE, Enum.Material.Ice)
	canards(yard, paint)
	-- Crown of crystals around the nose; the cockpit stays free.
	for i = 0, 5 do
		local root = out(yard, 55 + 50 * i, 3.1, 20.4) * CFrame.Angles(math.rad(-20), 0, 0)
		crystal(yard, root, if i % 2 == 0 then 6 else 4.4, 1, ICE)
	end
	-- Shards on the slopes of the fins.
	for turn = 90, 270, 90 do
		crystal(yard, out(yard, turn, 5.2, 9.6) * CFrame.Angles(math.rad(-24), 0, 0), 4.6, 0.9, ICE)
		crystal(yard, out(yard, turn, 7.3, 6.2) * CFrame.Angles(math.rad(-16), 0, 0), 3.4, 0.7, ICE)
	end
	halo(yard, 24.6, 5.5, 18, Vector2.new(0.16, 1.1), function(i)
		return AURORA[(i - 1) // 2 % #AURORA + 1]
	end)
	-- The tip is one large crystal.
	crystal(yard, yard.frame * CFrame.new(0, 26.4, 0), 5.6, 1.3, ICE)
	Kit.light(orb(yard, yard.frame * CFrame.new(0, 27.4, 0), 1.6, ICE), ICE, 28, 1.6)
end

---------------------------------------------------------------------------
-- Level 4: golden ship of a pharaoh with sun disc, wings and glowing runes

local function buildPharaoh(yard: Yard)
	local model, frame = yard.model, yard.frame
	local gold = Color3.fromRGB(240, 184, 62)
	local paint: Paint = {
		hull = gold,
		panel = LAPIS,
		stuff = METAL,
		nose = gold,
		fin = gold,
		plate = LAPIS,
		metal = Color3.fromRGB(255, 222, 130),
		glow = TURQUOISE,
		line = yard.color,
	}
	chassis(yard, paint, Color3.fromRGB(20, 120, 140), LAPIS, METAL)
	-- Blue stripes on the nose, like the headdress of a pharaoh.
	for _, y in { 21.2, 22.3, 24.6 } do
		local width = RADIUS * math.sqrt(1 - ((y - TOP) / 7.5) ^ 2)
		disc(yard, y, width + 0.1, 0.5, LAPIS, METAL)
	end
	-- The sun between two horns, behind the tip.
	local sun = frame * CFrame.new(0, 28.6, 1.3) * CFrame.Angles(0, math.rad(90), 0)
	Kit.tube(model, 0.4, 3, sun, TURQUOISE, NEON)
	Kit.tube(model, 0.6, 2.6, sun, gold, METAL).Reflectance = 0.2
	for _, side in { -1, 1 } do
		local low = frame * Vector3.new(side * 1.6, 24.6, 1.3)
		local middle = frame * Vector3.new(side * 4, 28, 1.3)
		Kit.beam(model, low, middle, 0.6, paint.metal, METAL)
		Kit.beam(model, middle, frame * Vector3.new(side * 3.7, 32.6, 1.3), 0.4, paint.metal, METAL)
	end
	-- Cobra above the cockpit.
	Kit.beam(
		model,
		out(yard, 0, 2.8, 22).Position,
		out(yard, 0, 4, 23.6).Position,
		0.5,
		gold,
		METAL
	)
	Kit.ellipsoid(model, Vector3.new(1.8, 2.2, 0.6), out(yard, 0, 4, 24.4), LAPIS, METAL)
	Kit.ellipsoid(model, Vector3.new(0.8, 0.8, 1.2), out(yard, 0, 4.3, 25.4), gold, METAL)
	orb(yard, out(yard, 0, 4.4, 24.3), 0.5, Color3.fromRGB(255, 60, 60))
	-- Wings of three feathers on both sides.
	for turn = 90, 270, 180 do
		for i = 0, 2 do
			local from = out(yard, turn, 3.3, 13.6 + i * 1.5).Position
			local to = out(yard, turn, 9 - i * 1.1, 16.4 + i * 2.6).Position
			blade(yard, from, to, 1.5, if i == 1 then LAPIS else gold)
			orb(yard, CFrame.new(to), 0.8, TURQUOISE)
		end
	end
	-- Runes on the plates, every one a little different.
	for i = 1, 7 do
		local plate = out(yard, 45 * i, 3.62, 15.4)
		Kit.neon(model, Vector3.new(0.24, 3, 0.12), plate, TURQUOISE)
		local y = 0.9 - i % 3 * 0.8
		local lean = CFrame.Angles(0, 0, math.rad((i % 2) * 45))
		Kit.neon(model, Vector3.new(1.1, 0.24, 0.12), plate * CFrame.new(0, y, 0) * lean, TURQUOISE)
	end
	-- Lights on the boosters.
	for i = 0, 3 do
		orb(yard, out(yard, 45 + 90 * i, 4.35, 14.4), 0.8, TURQUOISE)
	end
	local heart = orb(yard, frame * CFrame.new(0, 28.6, 0.9), 1.6, Color3.fromRGB(255, 225, 120))
	Kit.light(heart, Color3.fromRGB(255, 205, 100), 30, 1.8)
end

return { magma = buildMagma, electro = buildPlasma, ice = buildIce, desert = buildPharaoh }
