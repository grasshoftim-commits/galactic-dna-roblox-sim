--!strict
-- Shapes of the creatures; those living on the magma planet are in LavaBodies. Offsets are relative
-- to the middle of the hitbox; creatures face -Z.
-- Colour slots: main, light, dark, accent (glows), flame (glows and burns), and the fixed ones
-- eye, pupil, glint, bone.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new
local join, eye, claws = Body.join, Body.eye, Body.claws

local Bodies: { [string]: { BodyPart } } = {}

local CERBERUS_TAIL = V(0, 1, 4.4)
local FRONT, REAR = V(-1.7, 0, -1.8), V(-1.7, 0, 3.6)

Bodies.ember_cerberus = Body.build(
	{
		{ "Sphere", V(5, 4.2, 5.6), V(0, 0.7, -0.6), "main" },
		{ "Sphere", V(4, 3.4, 5), V(0, 0.4, 2.4), "main" },
		{ "Sphere", V(3.4, 2.4, 6), V(0, -0.5, 0.6), "light" },
		{ "Sphere", V(4.6, 4, 2.6), V(0, 1.3, -2), "dark" },
		{ "Sphere", V(2.4, 2.4, 2.8), V(0, 3, -3.6), "main", 0, "head" },
		{ "Sphere", V(1.6, 1.1, 2), V(0, 2.65, -5.2), "main", 0, "head" },
		{ "Sphere", V(1.4, 0.35, 1.7), V(0, 2.1, -5.1), "accent", 0, "head" },
		{ "Sphere", V(1.35, 0.5, 1.7), V(0, 1.8, -5), "dark", 0, "head" },
		{ "Sphere", V(0.6, 0.45, 0.4), V(0, 3, -6.15), "pupil", 0, "head" },
		{ "Wedge", V(0.6, 1.8, 1.6), V(0, 3.6, -1.2), "accent" },
		{ "Wedge", V(0.6, 1.6, 1.5), V(0, 3.1, 0.5), "accent" },
		{ "Wedge", V(0.5, 1.3, 1.4), V(0, 2.6, 2.2), "accent" },
		{ "Sphere", V(1, 1, 3.4), V(0, 1.4, 5.6), "main", 0, "tail", CERBERUS_TAIL },
		{ "Sphere", V(1.1, 1.1, 1.8), V(0, 1.6, 7.4), "flame", 0, "tail", CERBERUS_TAIL },
	},
	join(
		eye(V(-0.62, 3.45, -4.7), 0.72),
		eye(V(-3.25, 2.4, -4.25), 0.62),
		eye(V(-2.2, 2.4, -4.3), 0.62),
		claws(V(-1.7, -3.2, -3.1), 0.4, "legA", FRONT),
		claws(V(-1.7, -3.2, 2.3), 0.4, "legB", REAR),
		{
			{ "Wedge", V(0.7, 1.4, 0.8), V(-0.85, 4.4, -3.4), "main", 10, "head" },
			{ "Wedge", V(0.36, 0.9, 0.4), V(-0.85, 4.3, -3.65), "accent", 10, "head" },
			{ "Sphere", V(0.2, 0.7, 0.22), V(-0.5, 1.95, -5.8), "bone", 0, "head" },
			{ "Sphere", V(2.2, 2.2, 2.6), V(-2.7, 2, -3.2), "main", 0, "head" },
			{ "Sphere", V(1.4, 1, 1.8), V(-2.8, 1.65, -4.7), "main", 0, "head" },
			{ "Sphere", V(1.2, 0.35, 1.5), V(-2.8, 1.15, -4.6), "accent", 0, "head" },
			{ "Sphere", V(1.15, 0.45, 1.5), V(-2.8, 0.85, -4.5), "dark", 0, "head" },
			{ "Sphere", V(0.5, 0.4, 0.36), V(-2.8, 2, -5.55), "pupil", 0, "head" },
			{ "Sphere", V(0.18, 0.6, 0.2), V(-3.2, 1, -5.2), "bone", 0, "head" },
			{ "Sphere", V(0.18, 0.6, 0.2), V(-2.4, 1, -5.2), "bone", 0, "head" },
			{ "Wedge", V(0.6, 1.3, 0.7), V(-3.2, 3.3, -3), "main", 14, "head" },
			{ "Wedge", V(0.3, 0.8, 0.36), V(-3.2, 3.2, -3.22), "accent", 14, "head" },
			{ "Block", V(0.2, 1.8, 0.4), V(-2.3, 0.8, -0.4), "accent", 25 },
			{ "Block", V(0.2, 1.5, 0.4), V(-1.9, 0.6, 2.2), "accent", -20 },
			{ "Sphere", V(1.8, 3, 2.1), V(-1.7, -1.1, -1.8), "main", 0, "legA", FRONT },
			{ "Sphere", V(1.6, 1.2, 2.2), V(-1.7, -2.95, -2), "dark", 0, "legA", FRONT },
			{ "Sphere", V(1.8, 3, 2.3), V(-1.7, -1.1, 3.6), "main", 0, "legB", REAR },
			{ "Sphere", V(1.6, 1.2, 2.2), V(-1.7, -2.95, 3.4), "dark", 0, "legB", REAR },
		}
	)
)

---------------------------------------------------------------------------
-- Creatures of the electric planet

-- Winding of a Tesla coil along Y: rings that alternate between metal and light.
local function winding(foot: Vector3, count: number, width: number, motion: string?): { BodyPart }
	local list: { BodyPart } = {}
	for index = 0, count - 1 do
		local slot = if index % 2 == 0 then "accent" else "dark"
		local at = foot + V(0, index * width * 0.32, 0)
		table.insert(list, { "Sphere", V(width, width * 0.34, width), at, slot, 0, motion })
	end
	return list
end

-- Zigzag made of three pieces, going up and back from `at`.
local function zigzag(
	at: Vector3,
	size: number,
	slot: string,
	motion: string,
	joint: Vector3
): { BodyPart }
	local function bar(y: number, z: number, tilt: number): BodyPart
		local turn = CFrame.Angles(math.rad(tilt), 0, 0)
		return {
			"Block",
			V(0.3, 1.5, 0.55) * size,
			at + V(0, y, z) * size,
			slot,
			turn,
			motion,
			joint,
		}
	end
	return { bar(0.5, 0.35, 40), bar(1.05, 0.75, -35), bar(1.8, 1.2, 40) }
end

local MOUSE_TAIL = V(0, -0.2, 2.2)
local MOUSE_EAR = V(-0.9, 1.3, -1.4)

Bodies.spark_mouse = Body.build(
	join({
		{ "Sphere", V(3.3, 2.7, 4.2), V(0, -0.1, 0.5), "main" },
		{ "Sphere", V(2.5, 1.7, 3.6), V(0, -0.65, 0.2), "light" },
		{ "Sphere", V(2.6, 2.3, 2.5), V(0, 0.3, -1.9), "main", 0, "head" },
		{ "Sphere", V(1.4, 1.1, 1.3), V(0, -0.05, -3), "light", 0, "head" },
		{ "Sphere", V(0.45, 0.4, 0.35), V(0, 0.2, -3.6), "pupil", 0, "head" },
		{ "Block", V(0.4, 0.4, 0.14), V(0, -0.55, -3.4), "bone", 0, "head" },
		-- Stripes on the back glow.
		{ "Sphere", V(2.2, 0.5, 0.5), V(0, 1.1, -0.1), "accent" },
		{ "Sphere", V(2.1, 0.5, 0.5), V(0, 1.05, 0.9), "accent" },
		{ "Sphere", V(1.7, 0.5, 0.5), V(0, 0.8, 1.8), "accent" },
	}, zigzag(MOUSE_TAIL, 1.25, "accent", "tail", MOUSE_TAIL)),
	join(eye(V(-0.72, 0.65, -2.85), 0.85), {
		{ "Sphere", V(1.7, 1.9, 0.5), V(-1.25, 1.9, -1.5), "main", 24, "ear", MOUSE_EAR },
		{ "Sphere", V(1.1, 1.3, 0.3), V(-1.25, 1.9, -1.72), "accent", 24, "ear", MOUSE_EAR },
		{ "Sphere", V(0.6, 0.6, 0.35), V(-1.05, -0.05, -2.75), "accent", 0, "head" },
		{ "Block", V(1.5, 0.07, 0.07), V(-1.2, 0.1, -3.2), "dark", 12, "head" },
		{ "Block", V(1.4, 0.07, 0.07), V(-1.2, -0.2, -3.2), "dark", -8, "head" },
		{ "Sphere", V(1.1, 1.4, 1.8), V(-1.25, -0.6, 1.4), "main" },
		{ "Sphere", V(0.7, 0.45, 1.3), V(-1.1, -1.25, 0.9), "dark", 0, "legA", V(-1.1, -0.6, 1.3) },
		{ "Sphere", V(0.6, 0.9, 0.7), V(-0.85, -1, -1.2), "dark", 0, "legB", V(-0.85, -0.6, -1.1) },
	})
)

-- Long body in a wave that seems to swim through the air.
local EEL_TAIL = V(0, 0, 1.6)
local function eelBody(): { BodyPart }
	local list: { BodyPart } = {}
	for index = 0, 7 do
		local size = 2.3 - index * 0.2
		local at =
			V(math.sin(index * 0.9) * 0.55, math.cos(index * 0.8) * 0.35, -1.7 + index * 1.05)
		local motion = if index >= 4 then "tail" else nil
		local joint = if index >= 4 then EEL_TAIL else nil
		table.insert(list, { "Sphere", V(size, size * 1.05, 1.9), at, "main", 0, motion, joint })
		table.insert(list, {
			"Sphere",
			V(size * 0.75, size * 0.6, 1.7),
			at - V(0, size * 0.32, 0),
			"light",
			0,
			motion,
			joint,
		})
		table.insert(list, {
			"Sphere",
			V(size * 1.05, size * 1.1, 0.35),
			at + V(0, 0, 0.5),
			"accent",
			0,
			motion,
			joint,
		})
		table.insert(list, {
			"Wedge",
			V(0.2, size * 0.55, 1),
			at + V(0, size * 0.68, 0.1),
			"accent",
			0,
			motion,
			joint,
		})
	end
	return list
end

Bodies.shock_eel = Body.build(
	join(eelBody(), {
		{ "Sphere", V(2.5, 2.2, 2.7), V(0, 0.45, -3), "main", 0, "head" },
		{ "Sphere", V(2, 1.1, 1.9), V(0, 0, -3.8), "light", 0, "head" },
		{ "Sphere", V(1.7, 0.2, 1.2), V(0, 0.1, -4.2), "pupil", 0, "head" },
		-- Lamp on a stalk.
		{ "Block", V(0.16, 1.5, 0.16), V(0, 2, -3.3), "dark", 0, "head" },
		{ "Block", V(0.16, 0.16, 1.1), V(0, 2.7, -3.8), "dark", 0, "head" },
		{ "Sphere", V(0.8, 0.8, 0.8), V(0, 2.55, -4.4), "accent", 0, "head" },
		{ "Sphere", V(0.3, 2.1, 1.7), V(0, 0.2, 6.3), "accent", 0, "tail", EEL_TAIL },
	}),
	join(eye(V(-0.85, 0.85, -4), 0.85), {
		{ "Sphere", V(0.24, 0.5, 0.24), V(-0.5, 0.2, -4.6), "bone", 0, "head" },
		{
			"Sphere",
			V(2.3, 0.22, 1.5),
			V(-1.9, 0.2, -1.4),
			"accent",
			-16,
			"wingL",
			V(-0.9, 0.2, -1.4),
		},
		{
			"Sphere",
			V(1.6, 0.3, 0.9),
			V(-1.6, 0.2, -1.5),
			"dark",
			-16,
			"wingL",
			V(-0.9, 0.2, -1.4),
		},
		{ "Sphere", V(0.5, 0.5, 0.5), V(-1.2, 0.3, -2.7), "accent", 0, "head" },
	})
)

-- Horn that curls around the ear, made of balls.
local function ramHorn(): { BodyPart }
	local list: { BodyPart } = {}
	for index = 0, 6 do
		local angle = math.rad(-60 + index * 48)
		local size = 1.25 - index * 0.12
		local at = V(-1.35 - index * 0.12, 2.35 + math.cos(angle) * 1, -3 + math.sin(angle) * 1)
		local slot = if index % 2 == 0 then "bone" else "accent"
		table.insert(list, { "Sphere", Vector3.one * size, at, slot, 0, "head" })
	end
	return list
end

local function ramLeg(z: number, motion: string): { BodyPart }
	local hip = V(-1.2, -0.3, z)
	return {
		{ "Sphere", V(1.4, 1.9, 1.7), V(-1.2, -0.7, z), "main", 0, motion, hip },
		{ "Block", V(0.65, 1.7, 0.65), V(-1.2, -1.8, z), "dark", 0, motion, hip },
		{ "Block", V(0.75, 0.2, 0.75), V(-1.2, -1.7, z), "accent", 0, motion, hip },
		{ "Block", V(0.9, 0.55, 1), V(-1.2, -2.45, z - 0.1), "pupil", 0, motion, hip },
	}
end

Bodies.thunder_ram = Body.build(
	join({
		-- Thundercloud of wool.
		{ "Sphere", V(3.9, 3.5, 5.2), V(0, 0.5, 0.5), "main" },
		{ "Sphere", V(2.6, 2.1, 2.6), V(0, 1.9, -0.3), "main" },
		{ "Sphere", V(2.4, 1.9, 2.4), V(0, 1.8, 1.7), "light" },
		{ "Sphere", V(2.7, 1.5, 4.4), V(0, -0.8, 0.4), "dark" },
		{ "Sphere", V(1.9, 2.1, 2.2), V(0, 1.8, -3.1), "dark", 0, "head" },
		{ "Sphere", V(1.4, 1.3, 1.6), V(0, 1.2, -4), "light", 0, "head" },
		{ "Sphere", V(0.6, 0.3, 0.3), V(0, 1.4, -4.75), "pupil", 0, "head" },
		{ "Sphere", V(1.7, 1.1, 1.5), V(0, 2.9, -2.8), "main", 0, "head" },
		{ "Sphere", V(1.3, 1.3, 1.3), V(0, 1, 3.3), "main", 0, "tail" },
		{ "Sphere", V(0.8, 0.8, 0.8), V(0, 1.2, 3.9), "accent", 0, "tail" },
	}, zigzag(V(0, 2.3, -0.6), 0.9, "accent", "ear", V(0, 2.3, -0.6))),
	join(eye(V(-0.62, 2.1, -4), 0.75), ramHorn(), ramLeg(-1.4, "legA"), ramLeg(2.2, "legB"), {
		{ "Sphere", V(2.2, 2.2, 2.4), V(-1.3, 1, -0.9), "light" },
		{ "Sphere", V(2.3, 2.3, 2.5), V(-1.4, 0.8, 1.4), "main" },
		{ "Sphere", V(1.6, 1.6, 1.8), V(-1.2, 1.8, 0.7), "main" },
		-- Bolts on both flanks.
		{
			"Block",
			V(0.25, 1.4, 0.45),
			V(-2.35, 1.2, 0.2),
			"accent",
			CFrame.Angles(math.rad(35), 0, 0),
		},
		{
			"Block",
			V(0.25, 1.4, 0.45),
			V(-2.45, 0.4, 0.5),
			"accent",
			CFrame.Angles(math.rad(-35), 0, 0),
		},
	})
)

local COLOSSUS_ARM = V(-3, 2.6, 0)
local COLOSSUS_HIP = V(-1.6, -1.8, 0)

Bodies.tesla_colossus = Body.build(
	join({
		{ "Block", V(5.4, 4.2, 3.6), V(0, 1.6, 0), "main" },
		{ "Block", V(4.2, 1.2, 3), V(0, -1, 0), "dark" },
		{ "Block", V(3, 1.4, 2.8), V(0, -1.9, 0), "main" },
		-- Reactor in the chest.
		{ "Sphere", V(2.7, 2.7, 0.8), V(0, 1.7, -1.7), "dark" },
		{ "Sphere", V(2, 2, 0.8), V(0, 1.7, -1.9), "accent" },
		{ "Sphere", V(1, 1, 0.8), V(0, 1.7, -2.05), "glint" },
		{ "Block", V(2.5, 1.9, 2.3), V(0, 4.6, -0.4), "main", 0, "head" },
		{ "Block", V(2.1, 0.75, 0.3), V(0, 4.75, -1.6), "pupil", 0, "head" },
		{ "Block", V(1.4, 0.3, 0.3), V(0, 4, -1.6), "dark", 0, "head" },
		{ "Block", V(0.3, 1.1, 0.3), V(0, 6, -0.4), "dark", 0, "head" },
		{ "Sphere", V(0.9, 0.9, 0.9), V(0, 6.6, -0.4), "accent", 0, "head" },
		-- Coil on the back.
		{ "Sphere", V(2.2, 1, 2.2), V(0, 5.6, 1.9), "light" },
		{ "Sphere", V(1.1, 1.1, 1.1), V(0, 6.4, 1.9), "accent" },
	}, winding(V(0, 2.4, 1.9), 7, 1.5)),
	join(winding(V(-3.4, 3.7, 0), 4, 1.7, "crawlA"), {
		{ "Sphere", V(0.6, 0.5, 0.3), V(-0.55, 4.75, -1.75), "accent", 0, "head" },
		{ "Sphere", V(0.7, 1, 1), V(-1.45, 4.6, -0.4), "accent", 0, "head" },
		{ "Sphere", V(2.6, 2.3, 2.6), V(-3.3, 2.9, 0), "main", 0, "legA", COLOSSUS_ARM },
		{ "Block", V(1.2, 2.4, 1.2), V(-3.8, 1.2, 0), "dark", 0, "legA", COLOSSUS_ARM },
		{ "Block", V(1.9, 2.4, 2), V(-3.9, -0.8, -0.2), "main", 0, "legA", COLOSSUS_ARM },
		{ "Block", V(2, 0.35, 2.1), V(-3.9, -0.4, -0.2), "accent", 0, "legA", COLOSSUS_ARM },
		{ "Block", V(1.6, 1, 1.7), V(-3.9, -2.3, -0.3), "dark", 0, "legA", COLOSSUS_ARM },
		{ "Block", V(1.5, 1.8, 1.6), V(-1.6, -2.9, 0), "dark", 0, "legB", COLOSSUS_HIP },
		{ "Block", V(1.6, 0.3, 1.7), V(-1.6, -3.2, 0), "accent", 0, "legB", COLOSSUS_HIP },
		{ "Block", V(2.1, 1.3, 2.9), V(-1.6, -4.3, -0.4), "main", 0, "legB", COLOSSUS_HIP },
		{ "Block", V(0.4, 1.8, 0.2), V(-2.1, 0.7, -1.85), "accent" },
	})
)

local DRAGON_WING = V(-1.2, 0.9, 0)
local DRAGON_TAIL = V(0, 0.1, 2.4)

-- Bones like fingers with skin between them.
local function dragonWing(): { BodyPart }
	local list: { BodyPart } = {
		{ "Sphere", V(3.2, 0.55, 0.7), V(-2.6, 1.7, -0.6), "dark", -30, "wingL", DRAGON_WING },
		{ "Sphere", V(3.2, 0.45, 0.6), V(-5, 2.5, -0.4), "dark", -8, "wingL", DRAGON_WING },
		{ "Wedge", V(0.3, 0.9, 0.5), V(-3.9, 2.9, -0.7), "bone", 0, "wingL", DRAGON_WING },
	}
	for index = 0, 4 do
		local x = -1.9 - index * 1.05
		local y = 1.2 + index * 0.32
		local length = 4.4 - index * 0.5
		table.insert(list, {
			"Sphere",
			V(1.3, 0.16, length),
			V(x, y, length / 2 - 0.6),
			"main",
			-18,
			"wingL",
			DRAGON_WING,
		})
		table.insert(list, {
			"Sphere",
			V(0.24, 0.24, length),
			V(x - 0.55, y + 0.22, length / 2 - 0.6),
			"accent",
			-18,
			"wingL",
			DRAGON_WING,
		})
	end
	return list
end

local function dragonTail(): { BodyPart }
	local list: { BodyPart } = {}
	for index = 0, 5 do
		local size = 1.7 - index * 0.2
		local at = V(0, 0.1 + index * 0.08, 2.9 + index * 0.95)
		table.insert(list, { "Sphere", V(size, size, 1.5), at, "main", 0, "tail", DRAGON_TAIL })
		table.insert(list, {
			"Wedge",
			V(0.22, 0.75, 0.7),
			at + V(0, size * 0.6, 0),
			"accent",
			0,
			"tail",
			DRAGON_TAIL,
		})
	end
	return list
end

Bodies.storm_dragon = Body.build(
	join({
		{ "Sphere", V(2.9, 2.9, 5), V(0, 0, 0.3), "main" },
		{ "Sphere", V(2.2, 2.2, 4.4), V(0, -0.5, 0), "light" },
		{ "Sphere", V(1.8, 2, 2), V(0, 0.9, -2.2), "main" },
		{ "Sphere", V(1.6, 1.8, 1.8), V(0, 1.8, -2.9), "main" },
		{ "Sphere", V(2, 1.7, 2.1), V(0, 2.7, -3.4), "main", 0, "head" },
		{ "Sphere", V(1.4, 1, 1.8), V(0, 2.45, -4.7), "main", 0, "head" },
		{ "Sphere", V(1.2, 0.4, 1.6), V(0, 1.95, -4.5), "accent", 0, "head" },
		{ "Sphere", V(1.2, 0.5, 1.6), V(0, 1.65, -4.3), "dark", 0, "head" },
		{ "Wedge", V(0.26, 1, 1), V(0, 3.8, -3.2), "accent", 0, "head" },
		{ "Wedge", V(0.26, 1.1, 1), V(0, 2, -1), "accent" },
		{ "Wedge", V(0.26, 1.1, 1), V(0, 1.8, 0.4), "accent" },
		{ "Wedge", V(0.26, 0.9, 0.9), V(0, 1.4, 1.7), "accent" },
		{ "Block", V(1.5, 0.25, 1.5), V(0, 0.6, 9), "flame", 45, "tail", DRAGON_TAIL },
	}, dragonTail()),
	join(eye(V(-0.72, 3, -4.1), 0.7), dragonWing(), {
		{ "Sphere", V(0.45, 0.45, 1.6), V(-0.6, 3.6, -2.6), "bone", 0, "head" },
		{ "Sphere", V(0.35, 0.35, 1.3), V(-0.75, 4, -1.5), "accent", 0, "head" },
		{ "Sphere", V(0.2, 0.55, 0.22), V(-0.4, 1.95, -5.2), "bone", 0, "head" },
		{ "Sphere", V(0.25, 0.2, 0.2), V(-0.3, 2.75, -5.5), "accent", 0, "head" },
		{ "Sphere", V(1.2, 1.5, 1.7), V(-1.1, -1.1, 1.2), "main" },
		{ "Sphere", V(0.7, 1.2, 0.8), V(-1.1, -2.1, 1.1), "dark" },
		{ "Sphere", V(0.8, 1.2, 0.9), V(-0.9, -1.2, -1.5), "main" },
		{ "Sphere", V(0.2, 0.25, 0.7), V(-1.3, -2.7, 0.6), "bone" },
		{ "Sphere", V(0.2, 0.25, 0.7), V(-0.9, -2.7, 0.6), "bone" },
	})
)

return Bodies
