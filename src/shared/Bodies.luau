--!strict
-- Shapes of all creatures. Offsets are relative to the middle of the hitbox; creatures face -Z.
-- Colour slots: main, light, dark, accent (glows), flame (glows and burns), and the fixed ones
-- eye, pupil, glint, bone.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new

local Bodies: { [string]: { BodyPart } } = {}

local function join(...: { BodyPart }): { BodyPart }
	local all: { BodyPart } = {}
	for _, list in { ... } do
		table.move(list, 1, #list, #all + 1, all)
	end
	return all
end

-- Shiny eye with iris, pupil and a reflection; `at` is its middle on the surface of the head.
local function eye(at: Vector3, size: number): { BodyPart }
	return {
		{ "Sphere", V(1, 1.15, 0.6) * size, at, "eye", 0, "head" },
		{ "Sphere", V(0.66, 0.78, 0.3) * size, at + V(0.04, 0, -0.2) * size, "accent", 0, "head" },
		{ "Sphere", V(0.36, 0.52, 0.16) * size, at + V(0.05, 0, -0.3) * size, "pupil", 0, "head" },
		{ "Sphere", V(0.2, 0.2, 0.1) * size, at + V(-0.1, 0.22, -0.34) * size, "glint", 0, "head" },
	}
end

-- Jointed leg of an insect.
local function insectLeg(z: number, motion: string): { BodyPart }
	local joint = V(-1.8, -0.2, z)
	return {
		{ "Sphere", V(1.7, 0.6, 0.7), V(-2.5, -0.4, z), "main", 8, motion, joint },
		{ "Sphere", V(1.6, 0.38, 0.45), V(-3.35, -0.85, z), "dark", 48, motion, joint },
		{ "Sphere", V(0.6, 0.3, 0.75), V(-3.8, -1.38, z - 0.1), "accent", 0, motion, joint },
	}
end

-- Three claws in front of a paw.
local function claws(at: Vector3, step: number, motion: string, joint: Vector3): { BodyPart }
	local list: { BodyPart } = {}
	for index = -1, 1 do
		local claw = V(0.2, 0.24, 0.5) * (step / 0.34)
		local spot = at + V(index * step, 0, 0)
		table.insert(list, { "Sphere", claw, spot, "bone", 0, motion, joint })
	end
	return list
end

Bodies.ember_beetle = Body.build(
	{
		{ "Sphere", V(5, 2.7, 5.5), V(0, -0.05, 0.5), "dark" },
		{ "Sphere", V(3.4, 1.5, 4.6), V(0, -0.72, 0.3), "light" },
		{ "Block", V(0.22, 0.4, 4.4), V(0, 1.6, 0.7), "accent" },
		{ "Sphere", V(3.6, 2.4, 2.2), V(0, 0.15, -1.8), "main" },
		{ "Sphere", V(2.9, 2.1, 0.7), V(0, 0.1, -2.55), "accent" },
		{ "Sphere", V(2.6, 2.1, 2.2), V(0, 0, -3.2), "dark", 0, "head" },
		{ "Sphere", V(1.7, 0.9, 0.9), V(0, -0.5, -3.85), "light", 0, "head" },
		{ "Sphere", V(0.8, 0.12, 0.2), V(0, -0.42, -4.28), "pupil", 0, "head" },
		-- Horn in three pieces.
		{ "Sphere", V(0.95, 1.2, 1), V(0, 1, -3.4), "main", 0, "head" },
		{ "Wedge", V(0.5, 1.7, 1.1), V(0, 1.9, -3.55), "accent", 0, "head" },
		{ "Sphere", V(1.6, 1, 1), V(0, -0.1, 3), "accent" },
	},
	join(
		eye(V(-0.78, 0.4, -3.95), 0.9),
		insectLeg(-1.4, "crawlA"),
		insectLeg(0.4, "crawlB"),
		insectLeg(2.1, "crawlA"),
		{
			{ "Sphere", V(2.6, 2.7, 5.2), V(-1.15, 0.45, 0.8), "main", 10 },
			-- Glowing dots with dark rims.
			{ "Sphere", V(1.25, 0.5, 1.25), V(-1.4, 1.53, -0.2), "dark", 25 },
			{ "Sphere", V(0.9, 0.5, 0.9), V(-1.43, 1.6, -0.2), "accent", 25 },
			{ "Sphere", V(1, 0.5, 1), V(-1.75, 1.3, 1.2), "dark", 32 },
			{ "Sphere", V(0.7, 0.5, 0.7), V(-1.78, 1.37, 1.2), "accent", 32 },
			{ "Sphere", V(0.85, 0.4, 0.85), V(-1.2, 1.38, 2.3), "dark", 20 },
			{ "Sphere", V(0.6, 0.4, 0.6), V(-1.22, 1.44, 2.3), "accent", 20 },
			{ "Sphere", V(0.45, 0.3, 0.2), V(-1.05, -0.3, -4), "accent", 0, "head" },
			{ "Sphere", V(0.4, 0.45, 1.2), V(-0.62, -0.65, -4.4), "main", 0, "head" },
			{ "Sphere", V(0.25, 0.3, 0.6), V(-0.42, -0.65, -5), "bone", 0, "head" },
			{ "Block", V(0.12, 0.12, 1.5), V(-0.75, 1.15, -4.1), "dark", 0, "head" },
			{ "Sphere", V(0.38, 0.38, 0.38), V(-0.75, 1.15, -4.9), "accent", 0, "head" },
		}
	)
)

local EAR = V(-0.6, 2, -0.5)

Bodies.ash_hopper = Body.build(
	{
		{ "Sphere", V(3.8, 3.4, 3.7), V(0, -0.8, 0.3), "main" },
		{ "Sphere", V(2.7, 2.5, 1.6), V(0, -1, -1), "light" },
		{ "Sphere", V(2.3, 1.2, 1.3), V(0, 0.05, -1.05), "light" },
		{ "Sphere", V(1.4, 1.4, 1.4), V(0, -0.9, 2.2), "accent", 0, "tail" },
		{ "Sphere", V(1, 1, 1), V(0, -0.45, 2.6), "light", 0, "tail" },
		{ "Sphere", V(2.9, 2.5, 2.6), V(0, 1, -0.7), "main", 0, "head" },
		{ "Sphere", V(1.6, 1, 0.9), V(0, 0.55, -1.75), "light", 0, "head" },
		{ "Sphere", V(0.46, 0.34, 0.3), V(0, 0.88, -2.16), "accent", 0, "head" },
		{ "Block", V(0.08, 0.3, 0.1), V(0, 0.6, -2.17), "pupil", 0, "head" },
		{ "Block", V(0.42, 0.36, 0.14), V(0, 0.28, -2.06), "bone", 0, "head" },
		-- Tuft between the ears.
		{ "Sphere", V(0.5, 1, 0.7), V(0, 2.4, -1), "accent", 0, "head" },
		{ "Sphere", V(0.45, 0.8, 0.6), V(-0.3, 2.3, -0.9), "accent", 30, "head" },
		{ "Sphere", V(0.45, 0.8, 0.6), V(0.3, 2.3, -0.9), "accent", -30, "head" },
	},
	join(eye(V(-0.76, 1.3, -1.72), 0.95), {
		{ "Sphere", V(0.55, 0.32, 0.25), V(-1.12, 0.68, -1.58), "accent", 0, "head" },
		{ "Sphere", V(0.95, 3.4, 0.6), V(-0.85, 3.4, -0.3), "main", 10, "ear", EAR },
		{ "Sphere", V(0.52, 2.5, 0.3), V(-0.87, 3.4, -0.52), "accent", 10, "ear", EAR },
		{ "Sphere", V(0.72, 1, 0.66), V(-1.1, 4.7, -0.3), "dark", 10, "ear", EAR },
		{ "Sphere", V(1.1, 1, 1.2), V(-1.35, 0.1, 1), "dark", 30 },
		{ "Sphere", V(0.7, 0.6, 0.8), V(-0.8, 0.55, 1.5), "dark", 20 },
		{ "Sphere", V(1.3, 2, 2.4), V(-1.6, -1.2, 0.7), "main" },
		{ "Sphere", V(1.2, 0.8, 2.8), V(-1.2, -2.12, -0.4), "light" },
		{ "Sphere", V(0.34, 0.3, 0.4), V(-1.5, -2.05, -1.65), "accent" },
		{ "Sphere", V(0.34, 0.3, 0.4), V(-0.95, -2.05, -1.7), "accent" },
		{ "Sphere", V(0.75, 1.2, 0.8), V(-0.8, -0.95, -1.75), "main", -15 },
		{ "Sphere", V(0.6, 0.5, 0.6), V(-0.68, -1.45, -1.95), "dark" },
	})
)

-- `hip` is the joint of the leg.
local function wolfLeg(hip: Vector3, motion: string): { BodyPart }
	local x, z = hip.X, hip.Z
	return join({
		{ "Sphere", V(1.2, 2.3, 1.7), V(x, -0.6, z), "main", 0, motion, hip },
		{ "Sphere", V(0.8, 1.9, 0.85), V(x, -1.55, z + 0.05), "dark", 0, motion, hip },
		{ "Sphere", V(0.92, 0.3, 0.95), V(x, -1.6, z), "accent", 0, motion, hip },
		{ "Sphere", V(1.1, 0.7, 1.5), V(x, -2.18, z - 0.2), "main", 0, motion, hip },
	}, claws(V(x, -2.3, z - 0.95), 0.3, motion, hip))
end

local WOLF_TAIL = V(0, 0.9, 3.5)

Bodies.lava_wolf = Body.build(
	{
		{ "Sphere", V(3, 3, 4.4), V(0, 0.5, -0.8), "main" },
		{ "Sphere", V(2.5, 2.4, 4.4), V(0, 0.4, 1.7), "main" },
		{ "Sphere", V(2, 1.7, 5), V(0, -0.35, 0.1), "light" },
		{ "Sphere", V(2.6, 2.9, 2.4), V(0, 1.1, -2.1), "dark" },
		{ "Sphere", V(1.6, 1.8, 1), V(0, 0.2, -2.95), "light" },
		{ "Sphere", V(2.3, 2.1, 2.3), V(0, 1.8, -3.5), "main", 0, "head" },
		{ "Sphere", V(1.3, 1, 2.1), V(0, 1.55, -4.7), "main", 0, "head" },
		{ "Sphere", V(1.25, 0.6, 1.9), V(0, 1.2, -4.6), "light", 0, "head" },
		{ "Sphere", V(1.1, 0.3, 1.7), V(0, 0.98, -4.6), "accent", 0, "head" },
		{ "Sphere", V(1.05, 0.5, 1.7), V(0, 0.72, -4.45), "dark", 0, "head" },
		{ "Sphere", V(0.52, 0.42, 0.42), V(0, 1.9, -5.6), "pupil", 0, "head" },
		{ "Wedge", V(0.4, 0.9, 0.9), V(0, 3, -3.4), "accent", 0, "head" },
		{ "Wedge", V(0.5, 1.7, 1.4), V(0, 2.8, -1.7), "accent" },
		{ "Wedge", V(0.5, 1.5, 1.4), V(0, 2.4, -0.4), "accent" },
		{ "Wedge", V(0.45, 1.2, 1.3), V(0, 2, 0.9), "accent" },
		{ "Wedge", V(0.4, 0.9, 1.2), V(0, 1.7, 2.1), "accent" },
		{ "Sphere", V(1, 1, 2.2), V(0, 1.2, 4.3), "main", 0, "tail", WOLF_TAIL },
		{ "Sphere", V(1.15, 1.15, 1.3), V(0, 1.45, 5.2), "dark", 0, "tail", WOLF_TAIL },
		{ "Sphere", V(0.95, 0.95, 2.2), V(0, 1.8, 6.1), "flame", 0, "tail", WOLF_TAIL },
	},
	join(
		eye(V(-0.62, 2.15, -4.32), 0.68),
		wolfLeg(V(-1, 0.2, -1.8), "legA"),
		wolfLeg(V(-0.95, 0.2, 2.8), "legB"),
		{
			{ "Sphere", V(0.8, 0.24, 0.4), V(-0.62, 2.58, -4.4), "dark", -20, "head" },
			{ "Wedge", V(0.7, 1.4, 0.7), V(-0.75, 3.1, -3.2), "main", 8, "head" },
			{ "Wedge", V(0.36, 0.9, 0.4), V(-0.75, 3, -3.42), "accent", 8, "head" },
			{ "Sphere", V(0.8, 1.2, 1), V(-1.05, 1.35, -3.5), "light", 18, "head" },
			{ "Sphere", V(0.18, 0.6, 0.2), V(-0.38, 0.85, -5.3), "bone", 0, "head" },
			{ "Sphere", V(0.15, 0.4, 0.18), V(-0.45, 0.9, -4.85), "bone", 0, "head" },
			-- Shaggy mane.
			{ "Sphere", V(0.9, 1.9, 1.2), V(-1.15, 1.5, -2.2), "dark", 28 },
			{ "Sphere", V(0.9, 1.7, 1.2), V(-1.25, 0.6, -1.9), "dark", 10 },
			{ "Sphere", V(0.7, 1.4, 1), V(-0.75, 2.3, -2.1), "dark", 42 },
			{ "Block", V(0.15, 1.2, 0.3), V(-1.42, 0.6, -0.7), "accent", 20 },
			{ "Block", V(0.15, 0.8, 0.25), V(-1.42, 0.7, -0.1), "accent", -25 },
			{ "Block", V(0.15, 1, 0.3), V(-1.2, 0.5, 1.4), "accent", -20 },
		}
	)
)

local ARM = V(-3.4, 3, 0)
local LEG = V(-1.5, -1.2, 0)

Bodies.magma_golem = Body.build({
	{ "Block", V(5.4, 3.4, 3.8), V(0, 2, 0), "main", 4 },
	{ "Block", V(4.6, 1, 3), V(0, 3.8, 0.4), "light", 3 },
	{ "Block", V(4.2, 2.4, 3.2), V(0, -0.6, 0), "dark", -5 },
	{ "Block", V(3.1, 0.7, 3.4), V(0, -1.4, 0), "main", 3 },
	-- Molten core in a rim of stone.
	{ "Sphere", V(3.2, 3.2, 1), V(0, 1.7, -1.7), "dark" },
	{ "Sphere", V(2.5, 2.5, 1.3), V(0, 1.7, -1.8), "accent" },
	{ "Sphere", V(1.3, 1.3, 0.5), V(0, 1.7, -2.35), "glint" },
	{ "Block", V(3.6, 0.3, 0.3), V(0, -0.1, -1.65), "accent", 12 },
	{ "Block", V(2.7, 2, 2.4), V(0, 4.6, -0.5), "main", 0, "head" },
	{ "Block", V(2.3, 0.8, 1.6), V(0, 3.6, -1), "dark", 3, "head" },
	{ "Block", V(2.9, 0.6, 1), V(0, 5.25, -1.5), "dark", 0, "head" },
	{ "Block", V(1.8, 0.4, 0.3), V(0, 3.95, -1.75), "accent", 0, "head" },
	{ "Block", V(0.6, 0.6, 0.4), V(0, 4.45, -1.8), "light", 45, "head" },
	{ "Wedge", V(1, 1.8, 1.4), V(0, 4, 1.7), "accent" },
}, {
	{ "Sphere", V(0.9, 0.6, 0.3), V(-0.68, 4.72, -1.75), "accent", -15, "head" },
	{ "Sphere", V(0.32, 0.42, 0.16), V(-0.6, 4.7, -1.9), "pupil", 0, "head" },
	{ "Sphere", V(0.16, 0.16, 0.1), V(-0.72, 4.82, -1.96), "glint", 0, "head" },
	{ "Block", V(0.26, 0.36, 0.2), V(-0.4, 3.82, -1.86), "bone", 0, "head" },
	{ "Block", V(0.7, 1.5, 0.7), V(-1.1, 6, -0.2), "accent", 20, "head" },
	{ "Block", V(0.45, 0.9, 0.45), V(-1.35, 5.5, 0.4), "accent", 38, "head" },
	{ "Block", V(1.7, 1.5, 0.7), V(-1.75, 3, -1.85), "light", -12 },
	{ "Block", V(1.1, 1, 0.6), V(-1.9, 0.7, -1.8), "main", 15 },
	{ "Block", V(0.6, 2, 0.6), V(-1.3, 4.6, 1.3), "accent", 22 },
	{ "Block", V(0.45, 1.3, 0.45), V(-2.1, 4.2, 1.5), "accent", 40 },
	{ "Block", V(2.8, 2.2, 3), V(-3.6, 3.2, 0), "dark", 18, "legB", ARM },
	{ "Block", V(1.9, 0.8, 2.2), V(-3.7, 4.3, 0.1), "light", 22, "legB", ARM },
	{ "Wedge", V(0.9, 1.4, 1.4), V(-4, 5, 0.2), "accent", 12, "legB", ARM },
	{ "Block", V(1.8, 2.8, 2), V(-4.2, 1, -0.2), "main", 5, "legB", ARM },
	{ "Block", V(1.2, 1.3, 0.5), V(-4.25, 1.2, -1.25), "light", -8, "legB", ARM },
	{ "Block", V(2, 0.5, 2.2), V(-4.3, -0.6, -0.3), "accent", 5, "legB", ARM },
	{ "Block", V(2.6, 2.4, 2.8), V(-4.4, -1.9, -0.5), "main", -8, "legB", ARM },
	{ "Block", V(1.8, 0.25, 0.2), V(-4.4, -1.6, -1.95), "accent", 14, "legB", ARM },
	{ "Block", V(0.7, 1, 0.9), V(-5.2, -3.3, -1), "dark", -6, "legB", ARM },
	{ "Block", V(0.7, 1.1, 0.9), V(-4.45, -3.4, -1.1), "dark", 0, "legB", ARM },
	{ "Block", V(0.7, 1, 0.9), V(-3.7, -3.3, -1), "dark", 6, "legB", ARM },
	{ "Block", V(2, 2, 2.2), V(-1.5, -2.2, 0), "main", 4, "legA", LEG },
	{ "Block", V(1.4, 1, 0.5), V(-1.5, -2.2, -1.2), "light", -10, "legA", LEG },
	{ "Block", V(1.8, 0.35, 2), V(-1.5, -3.3, 0), "accent", 0, "legA", LEG },
	{ "Block", V(2.4, 1.5, 3), V(-1.6, -4.2, -0.2), "dark", 0, "legA", LEG },
	{ "Block", V(0.65, 0.7, 0.8), V(-2.35, -4.6, -1.9), "main", 5, "legA", LEG },
	{ "Block", V(0.65, 0.7, 0.8), V(-1.6, -4.6, -2), "main", -4, "legA", LEG },
	{ "Block", V(0.65, 0.7, 0.8), V(-0.85, -4.6, -1.9), "main", 3, "legA", LEG },
})

local WING = V(-1.1, 0.7, 0)
local PLUME = V(0, 0, 2.2)

-- Long feathers behind the arm, short ones on top of it.
local function phoenixWing(): { BodyPart }
	local list: { BodyPart } = {
		{ "Sphere", V(4.2, 0.9, 1.9), V(-2.6, 0.95, -0.5), "main", -8, "wingL", WING },
		{ "Sphere", V(4, 0.7, 1.6), V(-5.2, 1.45, -0.6), "main", -14, "wingL", WING },
		{ "Sphere", V(3, 0.5, 0.6), V(-2.7, 1.25, -1.1), "accent", -8, "wingL", WING },
	}
	for index = 0, 6 do
		local x = -1.7 - index * 0.88
		local y = 0.75 - (x + 1.7) * 0.16
		local length = 3.3 + math.sin(index / 6 * math.pi) * 1.1
		local slot = if index % 2 == 0 then "accent" else "main"
		local at = V(x, y, length / 2 - 0.2)
		table.insert(list, { "Sphere", V(1.15, 0.24, length), at, slot, -10, "wingL", WING })
		if index < 6 then
			local cover = V(x - 0.4, y + 0.28, 0.6)
			table.insert(list, { "Sphere", V(1, 0.24, 1.9), cover, "light", -10, "wingL", WING })
		end
	end
	return list
end

Bodies.solar_phoenix = Body.build(
	{
		{ "Sphere", V(2.8, 3.2, 5.2), V(0, 0, 0), "main" },
		{ "Sphere", V(2.1, 2.5, 2.1), V(0, -0.15, -1.65), "light" },
		{ "Sphere", V(1.5, 2.4, 1.6), V(0, 1.4, -2), "main" },
		{ "Sphere", V(1.75, 0.45, 1.8), V(0, 1.05, -2), "accent" },
		{ "Sphere", V(1.9, 1.8, 2), V(0, 2.45, -2.6), "main", 0, "head" },
		{ "Sphere", V(1.3, 0.9, 0.7), V(0, 2.05, -3.3), "light", 0, "head" },
		{ "Wedge", V(0.7, 0.6, 1.4), V(0, 2.4, -4.05), "bone", 0, "head" },
		{ "Block", V(0.45, 0.2, 0.9), V(0, 2, -3.85), "dark", 0, "head" },
		{ "Wedge", V(0.28, 2.2, 1.2), V(0, 4, -2.3), "accent", 0, "head" },
		{ "Wedge", V(0.24, 1.6, 1.2), V(0, 3.6, -1.4), "main", 0, "head" },
		{ "Sphere", V(0.9, 0.3, 6.4), V(0, 0, 5), "main", 0, "tail", PLUME },
		{ "Sphere", V(1.3, 0.4, 2), V(0, 0, 8.3), "flame", 0, "tail", PLUME },
		{ "Sphere", V(0.55, 0.45, 0.8), V(0, 0.1, 8.1), "dark", 0, "tail", PLUME },
	},
	join(eye(V(-0.62, 2.7, -3.32), 0.7), phoenixWing(), {
		{ "Wedge", V(0.22, 1.5, 0.9), V(-0.45, 3.6, -2), "accent", 22, "head" },
		{ "Sphere", V(0.7, 0.2, 0.35), V(-0.62, 3.12, -3.3), "dark", -14, "head" },
		-- Scales on the chest.
		{ "Sphere", V(0.6, 0.8, 0.35), V(-0.4, 0.4, -2.6), "accent", 8 },
		{ "Sphere", V(0.6, 0.8, 0.35), V(-0.4, -0.45, -2.6), "accent", 8 },
		{ "Sphere", V(0.8, 0.24, 5.4), V(-0.9, -0.1, 4.5), "accent", 0, "tail", PLUME },
		{ "Sphere", V(1, 0.34, 1.4), V(-0.95, -0.1, 7), "light", 0, "tail", PLUME },
		{ "Sphere", V(0.7, 0.22, 4.2), V(-1.65, -0.2, 3.8), "main", 0, "tail", PLUME },
		{ "Sphere", V(0.85, 0.32, 1.1), V(-1.7, -0.2, 5.8), "accent", 0, "tail", PLUME },
		{ "Sphere", V(0.9, 1.1, 1.2), V(-0.6, -1.4, 0.4), "main" },
		{ "Block", V(0.25, 1.1, 0.25), V(-0.6, -2.2, 0.4), "dark" },
		{ "Sphere", V(0.2, 0.2, 1), V(-0.82, -2.72, 0), "bone", 0 },
		{ "Sphere", V(0.2, 0.2, 1.1), V(-0.6, -2.72, -0.05), "bone", 0 },
		{ "Sphere", V(0.2, 0.2, 1), V(-0.38, -2.72, 0), "bone", 0 },
	})
)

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
