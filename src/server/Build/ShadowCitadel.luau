--!strict
-- The ruined citadel at the far end of the shadow planet: black towers around a giant portal, a
-- shattered moon hangs above them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Kit = require(script.Parent.Kit)
local ShadowMap = require(ReplicatedStorage.Shared.Util.ShadowMap)
local ShadowShapes = require(script.Parent.ShadowShapes)

local ShadowCitadel = {}

local NIGHT, ROCK, STONE = ShadowShapes.NIGHT, ShadowShapes.ROCK, ShadowShapes.STONE
local PALE = ShadowShapes.PALE
local VIOLET, MAGENTA = ShadowShapes.VIOLET, ShadowShapes.MAGENTA
local GHOST, AMBER = ShadowShapes.GHOST, ShadowShapes.AMBER
local ABYSS = Color3.fromRGB(110, 30, 170)

local BASALT = Enum.Material.Basalt
local SLATE = Enum.Material.Slate
local NEON = Enum.Material.Neon

local FRONT = 84 - (ShadowMap.map.RADIUS + 58) -- z of the portal; steps and guards stand before it
local PORTAL = Vector3.new(0, 72, FRONT) -- its middle
local PORTAL_RADIUS = 58
local V = Vector3.new

local part, ghost = Kit.part, DesertShapes.ghost

-- Rings of towers. Degrees count from the landing zone; `gap` leaves room for the portal.
type Ring = { radius: number, gap: number, step: number, count: number, low: number, high: number }
local RINGS: { Ring } = {
	{ radius = 116, gap = 42, step = 19, count = 4, low = 62, high = 92 },
	{ radius = 84, gap = 58, step = 27, count = 3, low = 120, high = 160 },
	{ radius = 46, gap = 48, step = 60, count = 2, low = 176, high = 214 },
}

-- How tall the three towers out of Shared.WorldPlates are, without their roofs.
local HEIGHTS = { 80, 140, 200 }

-- Crooked tower; its upper half is shifted, some have lost their roof.
local function buildTower(
	parent: Instance,
	frame: CFrame,
	width: number,
	height: number,
	index: number,
	rng: Random
)
	local lean = frame * CFrame.Angles(rng:NextNumber(-0.04, 0.05), 0, rng:NextNumber(-0.05, 0.05))
	local low = height * 0.56
	-- Three designs: low ones, middle ones and needles.
	local design = if height < 100 then 1 elseif height < 168 then 2 else 3
	local size = V(width / 40, height / HEIGHTS[design], width / 40)
	local root = Kit.look(parent, `shadow_tower{design}`, lean, size)
	local tint = if index % 2 == 0 then NIGHT else ROCK
	part(root, V(width, low + 8, width * 0.86), lean * CFrame.new(0, low / 2 - 4, 0), tint, BASALT)
	part(root, V(width + 4, 4, width * 0.86 + 4), lean * CFrame.new(0, low, 0), STONE, SLATE)
	local upper = lean
		* CFrame.new(rng:NextNumber(-2, 2), low + 2, 0)
		* CFrame.Angles(0, 0, rng:NextNumber(-0.07, 0.07))
	local rest = height - low
	local slim = width * 0.78
	part(root, V(slim, rest, slim), upper * CFrame.new(0, rest / 2, 0), ROCK, BASALT)
	local top = upper * CFrame.new(0, rest, 0)
	if index % 4 == 3 then
		-- Broken off: jagged edge and stones that float away.
		for i = -1, 1 do
			local tooth = top * CFrame.new(i * slim * 0.32, -2, 0) * CFrame.Angles(0, i, i * 0.2)
			DesertShapes.pyramid(
				root,
				tooth,
				slim * 0.42,
				slim * (0.7 - math.abs(i) * 0.2),
				NIGHT,
				BASALT
			)
		end
		for i = 1, 4 do
			local at = top
				* CFrame.new(i * 5 - 10, slim * 0.6 + i * 7, i % 2 * 8 - 4)
				* CFrame.Angles(i, i, 0)
			ghost(part(root, V(8, 6, 7) * (1.1 - i * 0.13), at, STONE, SLATE))
		end
	else
		part(root, V(slim + 4, 3, slim + 4), top, STONE, SLATE)
		DesertShapes.pyramid(root, top, slim * 1.2, height * 0.42, NIGHT, BASALT)
		for _, side in { -1, 1 } do
			local horn = top
				* CFrame.new(side * slim * 0.5, 0, 0)
				* CFrame.Angles(0, 0, -side * 0.35)
			ShadowShapes.thorn(root, horn, slim * 0.3, height * 0.18, ROCK)
		end
	end
	-- Lit windows look at the landing zone.
	local glow = if index % 3 == 0 then AMBER elseif index % 3 == 1 then VIOLET else MAGENTA
	for i = -1, 1, 2 do
		local slit = lean * CFrame.new(i * width * 0.22, low * 0.66, -width * 0.43 - 0.2)
		ghost(part(root, V(width * 0.1, low * 0.24, 0.8), slit, glow, NEON))
	end
	local window = upper * CFrame.new(0, rest * 0.58, -slim / 2 - 0.2)
	ghost(part(root, V(slim * 0.24, rest * 0.34, 0.8), window, glow, NEON))
end

local function buildPortal(root: Instance, origin: Vector3, rng: Random)
	-- Looks at the landing zone.
	local middle = CFrame.new(origin + PORTAL) * CFrame.Angles(0, math.pi, 0)
	local flat = CFrame.Angles(0, math.pi / 2, 0)
	local r = PORTAL_RADIUS
	ghost(Kit.tube(root, 2, r * 0.98, middle * CFrame.new(0, 0, 2) * flat, ABYSS, NEON))
	ghost(Kit.tube(root, 2, r * 0.7, middle * CFrame.new(0, 0, 1.4) * flat, VIOLET, NEON)).Transparency =
		0.55
	-- Arms of a whirl that get thinner on the way to the bright middle.
	for arm = 1, 6 do
		for i = 1, 8 do
			local share = i / 8
			local angle = arm / 6 * math.pi * 2 + share * 2.5
			local out = r * (0.16 + share * 0.78)
			local at = middle
				* CFrame.Angles(0, 0, angle)
				* CFrame.new(0, out, 0.4 - arm * 0.05)
				* CFrame.Angles(0, 0, 0.95)
			local size = V(2 + share * 7, r * 0.2, 0.8)
			local tint = if arm % 3 == 0 then GHOST elseif arm % 3 == 1 then MAGENTA else VIOLET
			local p = ghost(part(root, size, at, tint, NEON))
			p.Transparency = share * 0.55
		end
	end
	local heart = ghost(Kit.tube(root, 2.6, r * 0.17, middle * flat, Color3.new(1, 0.9, 1), NEON))
	Kit.light(heart, VIOLET, 60, 5)
	Kit.emitter(heart, {
		Name = "Pull",
		Texture = Kit.SPARKLE,
		Rate = 30,
		Lifetime = NumberRange.new(2, 4),
		Speed = NumberRange.new(10, 26),
		SpreadAngle = Vector2.new(180, 180),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(4, 0),
		Color = ColorSequence.new(MAGENTA, VIOLET),
	})
	-- Frame of huge stones; two at the upper right have burst out.
	local ring = Kit.look(root, "shadow_gate", middle)
	local pieces = 20
	for i = 1, pieces do
		local angle = i / pieces * math.pi * 2
		local lost = i == 17 or i == 18
		local at = middle
			* CFrame.Angles(0, 0, angle)
			* CFrame.new(0, r + (if lost then 26 else 8), if lost then -8 else 0)
			* CFrame.Angles(0, 0, if lost then 0.5 else 0)
		local size = V(2 * math.pi * (r + 8) / pieces + 2, 17, 20 + i % 2 * 4)
		part(ring, size, at, if i % 2 == 0 then ROCK else NIGHT, BASALT)
		local front = at * CFrame.new(0, -4, -12.4)
		if i % 2 == 0 then
			ShadowShapes.runes(ring, front, 2, 7.4, 8, if i % 4 == 0 then MAGENTA else VIOLET)
		else
			ghost(part(ring, V(1.8, 15, 1), front * CFrame.new(0, 4, 2), VIOLET, NEON))
		end
		-- Thorns around the upper half.
		if (i <= 5 or i >= 15) and not lost and i % 2 == 1 then
			local thorn = at * CFrame.new(0, 7, 0)
			DesertShapes.pyramid(ring, thorn, 14, 30 - math.min(i, pieces - i) * 2, NIGHT, BASALT)
		end
	end
	-- Broad steps in front of it.
	local steps = Kit.look(root, "shadow_steps", CFrame.new(origin + V(0, 0, FRONT + 42)))
	for i = 0, 3 do
		local size = V(96 - i * 11, 3, 12)
		local at = CFrame.new(origin + V(0, i * 3 + 0.4, FRONT + 42 - i * 8))
		part(
			steps,
			size,
			at * CFrame.Angles(0, (i % 2 - 0.5) * 0.03, 0),
			if i % 2 == 0 then STONE else ROCK,
			SLATE
		)
		local edge = at * CFrame.new(0, 1.2, 6.1)
		ghost(part(steps, V(size.X, 0.6, 0.4), edge, VIOLET, NEON))
	end
	for _, side in { -1, 1 } do
		-- Guardians of stone with burning eyes.
		local base = CFrame.new(origin + V(side * 74, 0, FRONT + 22))
			* CFrame.Angles(0, math.pi + side * 0.3, 0)
		local guard = Kit.look(root, "shadow_guardian", base)
		part(guard, V(24, 12, 24), base * CFrame.new(0, 6, 0), ROCK, BASALT)
		part(guard, V(16, 28, 13), base * CFrame.new(0, 26, 0), NIGHT, BASALT)
		part(guard, V(26, 9, 15), base * CFrame.new(0, 40, 0), STONE, SLATE)
		part(guard, V(11, 12, 12), base * CFrame.new(0, 50, -2), NIGHT, BASALT)
		for _, x in { -1, 1 } do
			local horn = base * CFrame.new(x * 5, 54, 0) * CFrame.Angles(0, 0, -x * 0.5)
			DesertShapes.pyramid(guard, horn, 5, 17, STONE, BASALT)
			local eye = base * CFrame.new(x * 2.7, 51, -8.2) * CFrame.Angles(0, 0, x * 0.3)
			ghost(part(guard, V(3.6, 1.6, 0.8), eye, AMBER, NEON))
			part(guard, V(7, 26, 8), base * CFrame.new(x * 13, 26, -3), ROCK, BASALT)
		end
		-- They lean on swords of light.
		ghost(part(guard, V(3.4, 34, 1.6), base * CFrame.new(0, 20, -14), MAGENTA, NEON))
		part(guard, V(14, 3, 3), base * CFrame.new(0, 36, -14), STONE, SLATE)
		part(guard, V(3, 9, 3), base * CFrame.new(0, 41, -14), NIGHT, BASALT)
		-- Chains from the towers hold the ring.
		local hold = middle * CFrame.Angles(0, 0, -side * 1.05) * V(0, r + 14, 0)
		local tower = origin + V(side * 96, 128, FRONT - 42)
		ShadowShapes.chain(root, hold, tower, 9, 9, 5)
	end
	-- Ruins of the ring drift in front of the sky.
	for i = 1, 7 do
		local at = middle
			* CFrame.new(
				rng:NextNumber(-90, 90),
				r + rng:NextNumber(24, 66),
				rng:NextNumber(-6, 24)
			)
			* CFrame.Angles(0.1, i * 2, 0.14)
		local bulk = rng:NextNumber(5, 12)
		local group = Kit.look(root, "shadow_drift", at, Vector3.one * bulk / 9)
		ghost(part(group, V(bulk * 1.3, bulk, bulk), at, if i % 2 == 0 then STONE else ROCK, SLATE))
	end
end

-- Moon that has burst; its light makes the towers stand out.
local function buildMoon(root: Instance, middle: Vector3, rng: Random)
	local r = 62
	local flat = CFrame.Angles(0, math.pi / 2, 0)
	local halo = CFrame.new(middle - V(0, 0, 40)) * flat
	ghost(Kit.tube(root, 1, r * 1.55, halo, VIOLET, NEON)).Transparency = 0.82
	ghost(Kit.tube(root, 1.6, r * 1.22, halo, MAGENTA, NEON)).Transparency = 0.8
	local group = Kit.look(root, "shadow_moon", CFrame.new(middle) * CFrame.Angles(0, math.pi, 0))
	local ball = ghost(part(group, Vector3.one * r * 2, CFrame.new(middle), PALE, SLATE)) :: Part
	ball.Shape = Enum.PartType.Ball
	-- Cracks run over its front.
	local last = V(-r * 0.5, r * 0.75, 0)
	for i = 1, 7 do
		local at = V(-r * 0.5 + i * r * 0.17, r * (0.75 - i * 0.2), 0) + V(i % 2 * 9 - 4, 0, 0)
		local function onBall(point: Vector3): Vector3
			return middle
				+ V(point.X, point.Y, math.sqrt(math.max(r * r - point.X ^ 2 - point.Y ^ 2, 1)))
		end
		ghost(Kit.beam(group, onBall(last), onBall(at), 4, MAGENTA, NEON))
		last = at
	end
	for _ = 1, 6 do
		local way = V(rng:NextNumber(-0.7, 0.5), rng:NextNumber(-0.7, 0.7), 1).Unit
		local dent = CFrame.lookAt(middle + way * (r - 1), middle) * flat
		ghost(Kit.tube(group, 4, rng:NextNumber(6, 13), dent, STONE, SLATE))
	end
	-- A third of it has come off.
	for i = 1, 9 do
		local angle = rng:NextNumber(-0.7, 1.1)
		local out = r * rng:NextNumber(1.05, 1.75)
		local at = CFrame.new(
			middle + V(math.cos(angle) * out, math.sin(angle) * out, rng:NextNumber(0, 30))
		) * CFrame.Angles(i, i * 1.7, i * 0.6)
		local bulk = rng:NextNumber(6, 20) * (2 - out / r)
		ghost(
			part(
				group,
				V(bulk * 1.4, bulk, bulk * 1.1),
				at,
				if i % 3 == 0 then STONE else PALE,
				SLATE
			)
		)
	end
end

function ShadowCitadel.build(root: Instance)
	local origin = ShadowMap.map.ORIGIN
	local middle = origin + ShadowMap.map.LANDMARK.at
	local rng = Random.new(5)
	local index = 0
	for _, ring in RINGS do
		local width = math.min(2 * ring.radius * math.tan(math.rad(ring.step) / 2) + 4, 40)
		for _, side in { -1, 1 } do
			for i = 0, ring.count - 1 do
				index += 1
				-- Turned by half a circle, because the landing zone lies towards +Z.
				local frame = CFrame.new(middle)
					* CFrame.Angles(0, math.pi + side * math.rad(ring.gap + i * ring.step), 0)
					* CFrame.new(0, 0, -ring.radius)
				buildTower(root, frame, width, rng:NextNumber(ring.low, ring.high), index, rng)
			end
		end
	end
	-- The keep behind the portal.
	local keep = CFrame.new(middle + V(0, 0, 10)) * CFrame.Angles(0, math.pi, 0)
	local hall = Kit.look(root, "shadow_keep", keep)
	part(hall, V(150, 118, 60), keep * CFrame.new(0, 55, 0), NIGHT, BASALT)
	part(hall, V(156, 5, 66), keep * CFrame.new(0, 114, 0), STONE, SLATE)
	for i = -4, 4 do
		local tooth = keep * CFrame.new(i * 17, 122, -30)
		part(hall, V(9, 12, 6), tooth, if i % 2 == 0 then ROCK else NIGHT, BASALT)
	end
	buildTower(root, keep * CFrame.new(0, 0, 4), 46, 232, 1, rng)
	-- Cliffs from which it all grows.
	for i = -6, 6 do
		if math.abs(i) > 2 then
			local angle = math.rad(i * 15)
			local at = CFrame.new(middle)
				* CFrame.Angles(0, math.pi + angle, 0)
				* CFrame.new(0, -4, -122)
				* CFrame.Angles(0.16, i, 0)
			local tall = rng:NextNumber(34, 62)
			DesertShapes.pyramid(
				Kit.look(root, "shadow_fang", at, V(1.1, tall / 70, 1.1)),
				at,
				38,
				tall,
				if i % 2 == 0 then ROCK else NIGHT,
				BASALT
			)
		end
	end
	buildPortal(root, origin, rng)
	buildMoon(root, middle + V(74, 252, -110), rng)
end

return ShadowCitadel
