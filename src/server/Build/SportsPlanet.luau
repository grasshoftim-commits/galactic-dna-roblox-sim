--!strict
-- The sports planet: a football pitch with a running track, basketball and tennis courts, a pool, a
-- boxing ring and giant sports gear between stands full of cheering fans. SportsMap decides where
-- the large things are, small ones are scattered around them. SportsStadium adds the landmark; the
-- rolling balls are drawn by the clients, see RoverFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local SportsMap = require(ReplicatedStorage.Shared.Util.SportsMap)
local SportsShapes = require(script.Parent.SportsShapes)
local SportsStadium = require(script.Parent.SportsStadium)

local SportsPlanet = {}

local rgb = Color3.fromRGB
local WHITE, NIGHT, STEEL = SportsShapes.WHITE, SportsShapes.NIGHT, SportsShapes.STEEL
local GOLD, ORANGE, BLUE = SportsShapes.GOLD, SportsShapes.ORANGE, SportsShapes.BLUE
local RED, LIME, CYAN = SportsShapes.RED, SportsShapes.LIME, SportsShapes.CYAN
local PINK, VIOLET = SportsShapes.PINK, SportsShapes.VIOLET
local TURF, TURF_DARK = rgb(74, 176, 74), rgb(58, 154, 66)
local PITCH, PITCH_DARK = rgb(62, 190, 70), rgb(44, 160, 60)
local TARTAN, TARTAN_DARK = rgb(222, 84, 58), rgb(198, 66, 50)
local PARQUET, PARQUET_DARK = rgb(238, 172, 98), rgb(222, 152, 80)
local CLAY = rgb(212, 104, 56)
local WATER = rgb(40, 170, 240)

local GRASS = Enum.Material.Grass
local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal
local CLOTH = Enum.Material.Fabric

local RIM_SEGMENTS = 36
local FANS = 3 -- in one row of a stand
local TEXTS = {
	"TOOOR!",
	"REKORD!",
	"HEIM 3 : 2 GAST",
	"NOCH 1 RUNDE",
	"WELTKLASSE!",
	"FINALE HEUTE",
}

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, paint, paintDisc = SportsShapes.ghost, SportsShapes.paint, SportsShapes.paintDisc

local function frameOf(at: Vector3, degrees: number): CFrame
	return CFrame.new(SportsMap.ORIGIN + at) * CFrame.Angles(0, math.rad(degrees), 0)
end

-- Stands with fans all around, none where the stadium is.
local function buildRim(root: Instance, rng: Random)
	local radius = SportsMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 4
	local fan, board = 0, 0
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - SportsMap.STADIUM.at).Magnitude > SportsMap.STADIUM.radius - 14 then
			local turn = CFrame.new(SportsMap.ORIGIN) * CFrame.Angles(0, angle, 0)
			local shade = if i % 2 == 0 then BLUE else rgb(24, 84, 200)
			local fence = turn * CFrame.new(0, 3, -(radius - 9))
			part(root, V(width, 8, 2), fence, WHITE)
			local tint = if i % 3 == 0 then ORANGE elseif i % 3 == 1 then CYAN else PINK
			trim(root, V(width, 1.6, 2.4), fence * CFrame.new(0, 3.4, 0), tint, NEON)
			for row = 0, 2 do
				local y = 8 + row * 9
				local step = turn * CFrame.new(0, y / 2 - 3, -(radius + row * 11))
				part(root, V(width + row * 2, y + 6, 12), step, shade)
				if row < 2 then
					for k = 1, FANS do
						fan += 1
						local x = (k - (FANS + 1) / 2) * width / FANS + rng:NextNumber(-1.5, 1.5)
						local seat = step
							* CFrame.new(x, y / 2 + 3, 0)
							* CFrame.Angles(0, math.pi, 0)
						SportsShapes.fan(root, seat, fan, rng)
					end
				end
			end
			local wall = turn * CFrame.new(0, 21, -(radius + 34))
			part(root, V(width + 7, 54, 5), wall, NIGHT)
			trim(root, V(width + 7, 1.6, 5.6), wall * CFrame.new(0, 27, 0), tint, NEON)
			if i % 4 == 0 then
				-- Scoreboard above the upper row.
				board += 1
				local screen = wall * CFrame.new(0, 46, 3) * CFrame.Angles(0.12, math.pi, 0)
				trim(root, V(52, 25, 3), screen, STEEL, METAL)
				local text = TEXTS[(board - 1) % #TEXTS + 1]
				local glass = screen * CFrame.new(0, 0, -1.8)
				SportsShapes.sign(root, V(48, 21, 0.6), glass, text, tint, rgb(12, 14, 30))
			elseif i % 4 == 2 then
				local pole = wall * CFrame.new(0, 42, 0)
				trim(root, V(1.2, 34, 1.2), pole, STEEL, METAL)
				trim(root, V(17, 11, 0.6), pole * CFrame.new(8.5, 11, 0), tint, CLOTH)
			end
		end
	end
end

-- Shape of the running track: two circles and a rectangle between them.
local function oval(root: Instance, radius: number, top: number, color: Color3)
	local track = SportsMap.TRACK
	local frame = CFrame.new(SportsMap.ORIGIN + track.at)
	paint(root, frame, radius * 2, track.half * 2, top, color)
	for _, side in { -1, 1 } do
		paintDisc(root, frame * V(0, 0, side * track.half), radius, top, color)
	end
end

local function buildPitch(root: Instance)
	local track, pitch, goal = SportsMap.TRACK, SportsMap.PITCH, SportsMap.GOAL
	local lanes = 4
	local width = (track.outer - track.inner) / lanes
	for i = 0, lanes - 1 do
		local radius = track.outer - i * width
		oval(root, radius, 0.12 + i * 0.06, WHITE)
		oval(root, radius - 0.7, 0.15 + i * 0.06, if i % 2 == 0 then TARTAN else TARTAN_DARK)
	end
	oval(root, track.inner, 0.38, WHITE)
	oval(root, track.inner - 0.8, 0.41, PITCH_DARK)

	local frame = CFrame.new(SportsMap.ORIGIN + pitch.at)
	local stripes = 10
	local long = pitch.length / stripes
	for i = 1, stripes, 2 do
		local z = -pitch.length / 2 + (i - 0.5) * long
		paint(root, frame * CFrame.new(0, 0, z), pitch.width, long, 0.44, PITCH)
	end
	local top = 0.48
	SportsShapes.outline(root, frame, pitch.width, pitch.length, 1, top, WHITE)
	paint(root, frame, pitch.width, 1, top, WHITE)
	SportsShapes.circle(root, frame.Position, 15, 1, top, WHITE)
	paintDisc(root, frame.Position, 1.6, top, WHITE)
	for _, side in { -1, 1 } do
		local turned = frame * CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		local line = turned * CFrame.new(0, 0, -pitch.length / 2)
		SportsShapes.outline(root, line * CFrame.new(0, 0, 13), 74, 26, 1, top, WHITE)
		SportsShapes.outline(root, line * CFrame.new(0, 0, 6), 62, 12, 1, top, WHITE)
		paintDisc(root, line * V(0, 0, 19), 1.2, top, WHITE)
		-- The net hangs away from the pitch.
		local mouth = line * CFrame.Angles(0, math.pi, 0)
		SportsShapes.goal(root, mouth, V(goal.width, goal.height, goal.depth), goal.post)
		for _, x in { -1, 1 } do
			local corner = line * CFrame.new(x * pitch.width / 2, 0, 0)
			trim(root, V(0.6, 10, 0.6), corner * CFrame.new(0, 5, 0), GOLD)
			trim(root, V(4, 3, 0.4), corner * CFrame.new(2, 8.4, 0), RED, CLOTH)
		end
	end
	-- Start and finish of the race.
	local straight = CFrame.new(SportsMap.ORIGIN + V(78, 0, 118))
	paint(root, straight * CFrame.new(0.1, 0, 1.5), 24, 6, 0.44, WHITE)
	for x = 0, 7 do
		local tile = straight * CFrame.new(-10.4 + x * 3, 0, x % 2 * 3)
		paint(root, tile, 3, 3, 0.46, NIGHT)
	end
	for lane = 1, lanes do
		local x = track.inner + (lane - 0.5) * width
		local spot = CFrame.new(SportsMap.ORIGIN + V(x, 0.36, 128))
			* CFrame.Angles(math.pi / 2, 0, 0)
		local size = V(4, 5, 0.1)
		SportsShapes.sign(root, size, spot, tostring(lane), WHITE, TARTAN)
		for row = 0, 1 do
			local hurdle = CFrame.new(SportsMap.ORIGIN + V(-x, 0, 60 + row * 46))
			trim(
				root,
				V(5, 1.1, 0.5),
				hurdle * CFrame.new(0, 4, 0),
				if lane % 2 == 0 then RED else WHITE
			)
			for _, side in { -1, 1 } do
				trim(root, V(0.5, 4, 2), hurdle * CFrame.new(side * 2.2, 2, 0), STEEL, METAL)
			end
		end
	end
end

local function buildCourt(root: Instance, court: SportsMap.Court, inner: Color3, border: Color3)
	-- Always along Z of this frame.
	local lying = court.width > court.length
	local width = math.min(court.width, court.length)
	local length = math.max(court.width, court.length)
	local frame = frameOf(court.at, if lying then 90 else 0)
	paint(root, frame, width + 12, length + 12, 0.14, border)
	local street = inner ~= PARQUET
	paint(root, frame, width, length, 0.18, inner)
	if not street then
		for i = 0, 3 do
			local plank = frame * CFrame.new(-width / 2 + (i * 2 + 1) * width / 8, 0, 0)
			paint(root, plank, width / 16, length, 0.21, PARQUET_DARK)
		end
	end
	local line = if street then GOLD else WHITE
	SportsShapes.outline(root, frame, width, length, 1, 0.26, line)
	paint(root, frame, width, 1, 0.26, line)
	paintDisc(root, frame.Position, 9, 0.28, line)
	paintDisc(root, frame.Position, 8, 0.31, border)
	SportsShapes.star(
		root,
		frame * CFrame.new(0, 0.3, 0) * CFrame.Angles(math.pi / 2, 0, 0),
		9,
		line
	)
	for _, side in { -1, 1 } do
		local turned = frame * CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		local zone = turned * CFrame.new(0, 0, -length / 2 + length * 0.12)
		paint(root, zone, width * 0.32, length * 0.24, 0.27, border)
		SportsShapes.outline(root, zone, width * 0.32, length * 0.24, 0.8, 0.29, line)
		-- The far line, out of straight pieces.
		local last: Vector3? = nil
		for i = 0, 8 do
			local angle = i / 8 * math.pi
			local x, z = -math.cos(angle) * width * 0.42, math.sin(angle) * length * 0.33
			local point = turned * V(x, 0.28, z - length / 2)
			if last then
				local arc = ghost(Kit.beam(root, last, point, 0.9, line))
				arc.Size = V(0.9, 0.1, arc.Size.Z + 0.4)
			end
			last = point
		end
	end
end

local function buildTennis(root: Instance)
	local court = SportsMap.TENNIS
	local frame = CFrame.new(SportsMap.ORIGIN + court.at)
	paint(root, frame, court.width + 12, court.length + 12, 0.14, rgb(34, 120, 92))
	paint(root, frame, court.width - 6, court.length - 14, 0.18, CLAY)
	local wide, long = court.width - 14, court.length - 26
	SportsShapes.outline(root, frame, wide, long, 1, 0.24, WHITE)
	SportsShapes.outline(root, frame, wide * 0.76, long, 1, 0.26, WHITE)
	SportsShapes.outline(root, frame, wide * 0.76, long * 0.54, 1, 0.28, WHITE)
	paint(root, frame, 1, long * 0.54, 0.3, WHITE)
	-- The net is a wall for everybody.
	local net = part(root, V(court.width, 6, 0.5), frame * CFrame.new(0, 3.4, 0), NIGHT)
	net.Transparency = 0.45
	trim(root, V(court.width, 1, 0.9), frame * CFrame.new(0, 6.6, 0), WHITE)
	for _, side in { -1, 1 } do
		local post = frame * CFrame.new(side * court.width / 2, 4, 0)
		part(root, V(1.4, 8, 1.4), post, GOLD, METAL)
	end
	for i = 1, 5 do
		local ball = frame * CFrame.new(i * 9 - 30, 1.2, 26 + i * 37 % 17)
		trim(root, Vector3.one * 2, ball, LIME).Shape = Enum.PartType.Ball
	end
end

local function buildPool(root: Instance)
	local pool = SportsMap.POOL
	local frame = CFrame.new(SportsMap.ORIGIN + pool.at)
	paint(root, frame, pool.width + 12, pool.length + 12, 0.14, WHITE)
	paint(root, frame, pool.width + 4, pool.length + 4, 0.18, rgb(20, 110, 200))
	local water = paint(root, frame, pool.width, pool.length, 0.22, WATER, Enum.Material.Glass)
	water.Reflectance = 0.25
	local lanes = 5
	for i = 1, lanes do
		local x = (i - (lanes + 1) / 2) * pool.width / lanes
		local stripe = frame * CFrame.new(x, 0, 0)
		paint(root, stripe, 1.8, pool.length * 0.86, 0.25, rgb(14, 76, 170))
		local block = frame * CFrame.new(x, 1.6, pool.length / 2 + 4)
		part(root, V(6, 3.2, 5), block, WHITE)
		local label = block * CFrame.new(0, 0, 2.7) * CFrame.Angles(0, math.pi, 0)
		SportsShapes.sign(root, V(3, 2.6, 0.2), label, tostring(i), WHITE, BLUE)
		if i < lanes then
			local rope = frame * CFrame.new(x + pool.width / lanes / 2, 0.5, 0)
			trim(root, V(1, 1, pool.length), rope, if i % 2 == 0 then RED else GOLD)
		end
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = SportsMap.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = if layer % 2 == 0 then PITCH else TURF_DARK
		disc(root, radius, PlanetMap.HILL_STEP, at + V(0, y, 0), tint, GRASS)
	end
	-- A golf green with its flag.
	local top = at + V(0, hill.layers * PlanetMap.HILL_STEP, 0)
	paintDisc(root, top, 1.8, 0.12, NIGHT)
	trim(root, V(0.6, 20, 0.6), CFrame.new(top + V(0, 10, 0)), WHITE)
	local tints = { RED, GOLD, CYAN, PINK, ORANGE }
	local flag = CFrame.new(top + V(4.4, 17, 0))
	trim(root, V(8.6, 5.4, 0.4), flag, tints[index % #tints + 1], CLOTH)
	local bunker = at + V(hill.radius * 0.5, 0, hill.radius * 1.12)
	local offset = bunker - SportsMap.ORIGIN
	if SportsMap.isFree(offset, 1) then
		paintDisc(root, bunker, 7, 0.1, rgb(246, 220, 150), Enum.Material.Sand)
	end
end

local function buildThing(root: Instance, thing: SportsMap.Thing, index: number)
	local frame = frameOf(thing.at, thing.turn)
	local kind, height = thing.kind, thing.height
	if kind == "hoop" then
		SportsShapes.hoop(root, frame, height)
	elseif kind == "mast" then
		SportsShapes.mast(root, frame, height, index % 2 == 0)
	elseif kind == "podium" then
		SportsShapes.podium(root, frame, height)
	elseif kind == "ring" then
		SportsShapes.boxingRing(root, frame)
	elseif kind == "diving" then
		SportsShapes.diving(root, frame, height)
	elseif kind == "halfpipe" then
		SportsShapes.halfpipe(root, frame, height)
	elseif kind == "racket" then
		SportsShapes.racket(root, frame, height)
	elseif kind == "pins" then
		SportsShapes.pins(root, frame, height)
	elseif kind == "barbell" then
		SportsShapes.barbell(root, frame, height)
	elseif kind == "kart" then
		SportsShapes.kart(root, frame, if index % 2 == 0 then RED else CYAN, tostring(index))
	elseif kind == "sneaker" then
		SportsShapes.sneaker(root, frame, height)
	elseif kind == "umpire" then
		SportsShapes.umpire(root, frame, height)
	else
		SportsShapes.monument(root, frame, thing.radius, height, kind)
	end
end

-- The gate everybody walks through on the way from the rockets, with balloons on both sides.
local function buildArch(root: Instance)
	local arch = SportsMap.ARCH
	local frame = CFrame.new(SportsMap.ORIGIN + arch.at) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local foot = frame * CFrame.new(side * arch.half, 0, 0)
		part(root, V(8, arch.height, 8), foot * CFrame.new(0, arch.height / 2, 0), RED)
		for i = 0, 3 do
			local y = 6 + i * 11
			trim(root, V(8.6, 5, 8.6), foot * CFrame.new(0, y, 0), WHITE)
		end
		for i = 1, 4 do
			local angle = i * 1.7
			local out = V(math.cos(angle) * 5, arch.height + 9 + i * 3.4, math.sin(angle) * 4)
			local tint = SportsShapes.SHIRTS[(i * 3 + side) % #SportsShapes.SHIRTS + 1]
			local balloon = trim(root, V(6, 6, 6), foot * CFrame.new(out), tint)
			balloon.Shape = Enum.PartType.Ball
			local knot = foot * V(0, arch.height, 0)
			ghost(Kit.beam(root, knot, balloon.Position, 0.2, WHITE))
		end
	end
	local beam = frame * CFrame.new(0, arch.height, 0)
	part(root, V(arch.half * 2 + 8, 14, 7), beam, NIGHT)
	trim(root, V(arch.half * 2 + 9, 1.4, 7.6), beam * CFrame.new(0, 7.4, 0), GOLD, NEON)
	trim(root, V(arch.half * 2 + 9, 1.4, 7.6), beam * CFrame.new(0, -7.4, 0), GOLD, NEON)
	for _, side in { -1, 1 } do
		local board = beam * CFrame.Angles(0, if side < 0 then 0 else math.pi, 0)
		local text = if side < 0 then "PLANET DER LEGENDEN" else "ZIEL"
		local size = V(arch.half * 2 - 6, 11, 0.5)
		SportsShapes.sign(root, size, board * CFrame.new(0, 0, -3.7), text, WHITE, BLUE)
	end
	paint(root, frame, 80, 10, 0.58, WHITE)
	for x = 0, 15 do
		local tile = frame * CFrame.new(-37.5 + x * 5, 0, (x % 2 - 0.5) * 5)
		paint(root, tile, 5, 5, 0.6, NIGHT)
	end
end

local function buildSmallThings(root: Instance, rng: Random)
	local origin, radius = SportsMap.ORIGIN, SportsMap.RADIUS
	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 60 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 28)
			local offset = V(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = SportsMap.isFree(offset, gap * 0.3)
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return origin + offset
			end
		end
		return nil
	end
	local function each(count: number, gap: number, build: (frame: CFrame, index: number) -> ())
		for i = 1, count do
			local at = spot(gap)
			if at then
				build(CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6.28), 0), i)
			end
		end
	end

	-- Traffic cones, benches with bottles, medals and small cups; nobody trips over them.
	each(8, 24, function(frame, i)
		for k = 0, 2 do
			local cone = frame * CFrame.new(k * 4 - 4, 0, (i + k) % 2 * 3)
			trim(root, V(2.2, 2.4, 2.2), cone * CFrame.new(0, 1.2, 0), ORANGE)
			trim(root, V(1.2, 1.4, 1.2), cone * CFrame.new(0, 3, 0), WHITE)
		end
	end)
	each(5, 40, function(frame, i)
		trim(root, V(14, 0.8, 3.4), frame * CFrame.new(0, 2.6, 0), if i % 2 == 0 then BLUE else RED)
		for _, x in { -5.4, 5.4 } do
			trim(root, V(0.8, 2.6, 3), frame * CFrame.new(x, 1.3, 0), STEEL, METAL)
		end
		trim(root, V(1, 2.4, 1), frame * CFrame.new(3, 4.2, 0), CYAN)
		trim(root, V(3, 1.2, 2.4), frame * CFrame.new(-2, 3.6, 0), WHITE, CLOTH)
	end)
	each(3, 60, function(frame)
		SportsShapes.cup(root, frame.Position, rng:NextNumber(7, 11), GOLD, 0)
	end)
	each(9, 24, function(frame, i)
		-- A pennant on a pole.
		local tint = SportsShapes.SHIRTS[i % #SportsShapes.SHIRTS + 1]
		trim(root, V(0.6, 15, 0.6), frame * CFrame.new(0, 7.5, 0), WHITE)
		trim(root, V(4.6, 9, 0.4), frame * CFrame.new(2.6, 10, 0), tint, CLOTH)
	end)
	each(7, 30, function(frame, i)
		SportsShapes.ball(
			root,
			frame.Position + V(0, 1.8, 0),
			2,
			if i % 2 == 0 then "tennis" else "basketball"
		)
	end)
end

function SportsPlanet.build(parent: Instance)
	local origin, radius = SportsMap.ORIGIN, SportsMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "SportsPlanet"
	local rng = Random.new(23)

	disc(root, radius, 6, origin - V(0, 3, 0), TURF, GRASS)
	-- Mown in circles, each a little higher than the last, so that none of them flicker.
	for i = 1, 9 do
		local tint = if i % 2 == 0 then TURF else TURF_DARK
		paintDisc(root, origin, radius - i * 34 + 14, 0.01 * i, tint, GRASS)
	end
	-- The road from the finish to the stadium.
	for i = 0, 3 do
		local way = CFrame.new(origin + V(0, 0, -72 - i * 26 - (if i > 1 then 60 else 0)))
		paint(root, way, 26 - i, 22, 0.13, if i % 2 == 0 then ORANGE else GOLD)
	end

	buildRim(root, rng)
	SportsStadium.build(root, rng)
	buildPitch(root)
	buildCourt(root, SportsMap.COURTS[1], PARQUET, VIOLET)
	buildCourt(root, SportsMap.COURTS[2], rgb(40, 60, 150), PINK)
	buildTennis(root)
	buildPool(root)
	buildArch(root)
	for index, hill in SportsMap.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in SportsMap.THINGS do
		buildThing(root, thing, index)
	end
	buildSmallThings(root, rng)
	root.Parent = parent
end

return SportsPlanet
