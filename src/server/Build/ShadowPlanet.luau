--!strict
-- The shadow planet: a black and violet plateau with glowing cracks, dead trees, broken portals and
-- eyes in the rock. ShadowMap decides where the large things are, small ones are scattered around
-- them. ShadowCitadel adds the landmark. The violet fog on the ground hurts, see Harm.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local ShadowCitadel = require(script.Parent.ShadowCitadel)
local ShadowMap = require(ReplicatedStorage.Shared.Util.ShadowMap)
local ShadowShapes = require(script.Parent.ShadowShapes)
local ShadowWonders = require(script.Parent.ShadowWonders)

local ShadowPlanet = {}

local NIGHT, ROCK, STONE = ShadowShapes.NIGHT, ShadowShapes.ROCK, ShadowShapes.STONE
local PALE = ShadowShapes.PALE
local VIOLET, MAGENTA = ShadowShapes.VIOLET, ShadowShapes.MAGENTA
local GHOST, AMBER = ShadowShapes.GHOST, ShadowShapes.AMBER
local GROUND = Color3.fromRGB(100, 84, 140)
local MOSS = Color3.fromRGB(134, 104, 186)

local BASALT = Enum.Material.Basalt
local SLATE = Enum.Material.Slate
local GRIT = Enum.Material.Ground
local NEON = Enum.Material.Neon

local RIM_SEGMENTS = 46
local HEART = 34 -- where the heart stands on the way to the citadel

local map = ShadowMap.map
local part, disc = Kit.part, Kit.disc
local ghost, up = DesertShapes.ghost, DesertShapes.up
local V = Vector3.new

-- Black cliffs with claws of rock behind them; none where the citadel stands.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = map.ORIGIN, map.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - map.LANDMARK.at).Magnitude > map.LANDMARK.radius - 16 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local height = rng:NextNumber(20, 44)
			local lean = CFrame.Angles(rng:NextNumber(-0.06, 0.1), rng:NextNumber(-0.1, 0.1), 0)
			local cliff = turn * CFrame.new(0, height / 2 - 6, -(radius - 2)) * lean
			local tint = if i % 3 == 0 then NIGHT else ROCK:Lerp(STONE, rng:NextNumber(0, 0.4))
			part(root, V(width, height + 6, 16), cliff, tint, BASALT)
			if i % 3 == 0 then
				local crack = cliff
					* CFrame.new(rng:NextNumber(-9, 9), 0, 8.2)
					* CFrame.Angles(0, 0, rng:NextNumber(-0.4, 0.4))
				local glow = if i % 2 == 0 then VIOLET else MAGENTA
				ghost(part(root, V(1.3, height * 0.76, 0.5), crack, glow, NEON))
			end
			-- Claws bend over the plateau, in two pieces.
			local tall = rng:NextNumber(46, 92)
			local claw = turn
				* CFrame.new(rng:NextNumber(-8, 8), -4, -(radius + 16))
				* CFrame.Angles(0, 0.4, rng:NextNumber(-0.12, 0.12))
			local thing = if i % 2 == 0 then "shadow_claw" else "shadow_fang"
			local group = Kit.look(root, thing, claw, V(1, tall / 70, 1))
			if i % 2 == 0 then
				part(group, V(17, tall, 17), claw * CFrame.new(0, tall / 2, 0), NIGHT, BASALT)
				local bend = claw * CFrame.new(0, tall - 3, 0) * CFrame.Angles(0.42, 0, 0)
				ShadowShapes.thorn(group, bend, 21, tall * 0.75, ROCK)
			else
				DesertShapes.pyramid(group, claw, 34, tall, ROCK:Lerp(NIGHT, 0.4), BASALT)
			end
			if i % 5 == 0 then
				-- Something looks out of the cliff.
				for _, side in { -1, 1 } do
					local eye = cliff
						* CFrame.new(side * 3.6, height * 0.24, 8.3)
						* CFrame.Angles(0, 0, side * 0.35)
					ghost(part(root, V(4.2, 1.5, 0.5), eye, ShadowShapes.AMBER, NEON))
				end
			end
		end
	end
end

local function buildHill(root: Instance, hill: PlanetMap.Hill, index: number)
	local at = map.ORIGIN + hill.at
	for layer = 1, hill.layers do
		local radius = PlanetMap.layerRadius(hill, layer)
		local y = (layer - 0.5) * PlanetMap.HILL_STEP
		local tint = ROCK:Lerp(MOSS, layer / hill.layers)
		local foot = CFrame.new(up(at, (layer - 1) * PlanetMap.HILL_STEP))
			* CFrame.Angles(0, layer * 1.3, 0)
		disc(
			Kit.look(root, "shadow_step", foot, V(radius / 20, 1, radius / 20)),
			radius,
			PlanetMap.HILL_STEP,
			up(at, y),
			tint,
			if layer % 2 == 0 then GRIT else SLATE
		)
	end
	-- A sign on top that everybody can walk over.
	local peak = up(at, hill.layers * PlanetMap.HILL_STEP + 0.08)
	local glow = if index % 2 == 0 then VIOLET else GHOST
	for i = 0, 2 do
		local bar = CFrame.new(peak) * CFrame.Angles(0, i * math.pi / 3 + index, 0)
		ghost(part(root, V(0.7, 0.2, 7), bar, glow, NEON))
	end
end

-- Cracks in the ground that glow. They are thin and harmless, unlike the fog.
local function buildCracks(root: Instance, rng: Random)
	for i = 1, 30 do
		local angle = i * 2.4
		local start = V(math.cos(angle), 0, math.sin(angle)) * (40 + i * 10.5)
		local way = rng:NextNumber(0, math.pi * 2)
		local glow = if i % 3 == 0 then MAGENTA else VIOLET
		for step = 1, 4 do
			way += rng:NextNumber(-0.8, 0.8)
			local length = rng:NextNumber(8, 15)
			local stop = start + V(math.cos(way), 0, math.sin(way)) * length
			if not map.isFree(start, 2) or not map.isFree(stop, 2) then
				break
			end
			local middle = map.ORIGIN + (start + stop) / 2
			local frame = CFrame.lookAt(up(middle, 0.03), up(map.ORIGIN + stop, 0.03))
			local wide = 1.5 - step * 0.2
			local fire = frame * CFrame.new(0, 0.05, 0)
			ghost(part(root, V(wide * 0.8, 0.16, length + 0.4), fire, glow, NEON))
			start = stop
		end
	end
end

-- Broken slabs lead from the rockets to the citadel.
local function buildPath(root: Instance, rng: Random)
	for z = map.RADIUS - 94, 86 - map.RADIUS, -12 do
		local around = math.abs(z - HEART)
		if around > 26 then
			for _, side in { -1, 1 } do
				local shift = side * 3.4 + rng:NextNumber(-0.7, 0.7)
				local at = CFrame.new(map.ORIGIN + V(shift, 0.05, z + side * 2))
					* CFrame.Angles(0, rng:NextNumber(-0.16, 0.16), 0)
				local free = true
				for _, fog in ShadowMap.FOGS do
					free = free and (fog.at - V(shift, 0, z)).Magnitude > fog.radius + 4
				end
				if free then
					local tint = ROCK:Lerp(PALE, rng:NextNumber(0.1, 0.55))
					ghost(part(root, V(6, 0.3, rng:NextNumber(8, 10.6)), at, tint, SLATE))
				end
			end
		end
	end
end

local function buildThing(root: Instance, thing: ShadowMap.Thing, index: number)
	local foot = map.ORIGIN + thing.at
	local frame = CFrame.new(foot) * CFrame.Angles(0, math.rad(thing.turn), 0)
	local kind, radius, height = thing.kind, thing.radius, thing.height
	if ShadowWonders.thing(root, frame, thing, index) then
		return
	elseif kind == "obelisk" then
		ShadowShapes.obelisk(root, frame, height, if index % 2 == 0 then MAGENTA else VIOLET)
	elseif kind == "tree" then
		ShadowShapes.tree(root, foot, height, math.rad(thing.turn), index % 2 == 0)
	elseif kind == "eye" then
		ShadowShapes.eye(root, frame, radius, height)
	elseif kind == "hand" then
		ShadowShapes.hand(root, frame, height)
	elseif kind == "ruin" then
		ShadowShapes.ruin(root, frame, radius, height)
	elseif kind == "floater" then
		ShadowShapes.floater(root, frame, radius, height)
	elseif kind == "heart" then
		ShadowShapes.heart(root, foot, radius, height)
	elseif kind == "mirror" then
		ShadowShapes.mirror(root, frame, height)
	elseif kind == "crystals" then
		ShadowShapes.crystals(root, foot, radius, height, math.rad(thing.turn))
	elseif kind == "clock" then
		ShadowShapes.clock(root, frame, height)
	elseif kind == "lantern" then
		ShadowShapes.lantern(root, frame, height, index % 2 == 0)
	else
		ShadowShapes.brazier(root, foot, height)
	end
end

function ShadowPlanet.build(parent: Instance)
	local origin, radius = map.ORIGIN, map.RADIUS
	local root = Instance.new("Folder")
	root.Name = "ShadowPlanet"
	local rng = Random.new(13)

	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 40 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = V(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = map.isFree(offset, gap * 0.3) and math.abs(offset.X) > 9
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

	disc(root, radius, 6, origin - V(0, 3, 0), GROUND, GRIT)
	-- Darker and lighter ground; each a little higher than the last, so that none of them flicker.
	for i = 1, 26 do
		local at = spot(30)
		if at then
			local tint = if i % 3 == 0 then MOSS else ROCK:Lerp(GROUND, rng:NextNumber(0, 0.6))
			local material = if i % 2 == 0 then SLATE else GRIT
			ghost(disc(root, rng:NextNumber(8, 19), 0.1, up(at, -0.04 + i * 0.002), tint, material)).Name =
				Contract.GROUND_PATCH
		end
	end
	table.clear(taken)

	buildRim(root, rng)
	ShadowCitadel.build(root)
	ShadowWonders.build(root)
	buildCracks(root, rng)
	buildPath(root, rng)
	for index, fog in ShadowMap.FOGS do
		ShadowShapes.fog(root, origin + fog.at, fog.radius, index, rng)
	end
	for index, hill in map.HILLS do
		buildHill(root, hill, index)
	end
	for index, thing in ShadowMap.THINGS do
		buildThing(root, thing, index)
	end
	for index, portal in ShadowMap.PORTALS do
		local frame = CFrame.new(origin + portal.at) * CFrame.Angles(0, math.rad(portal.turn), 0)
		if index == 1 then
			ShadowShapes.thorns(root, frame, portal.span, portal.height, portal.radius)
		else
			ShadowShapes.portal(root, frame, portal.span, portal.height, portal.radius)
		end
	end

	-- Rocks that have lost their weight drift high above the plateau.
	for i = 1, 26 do
		local angle = i * 2.4
		local out = 90 + i * 11
		local at = origin + V(math.cos(angle) * out, rng:NextNumber(58, 118), math.sin(angle) * out)
		local bulk = rng:NextNumber(6, 15)
		local frame = CFrame.new(at) * CFrame.Angles(0.12, i * 0.7, 0.1)
		local group = Kit.look(root, "shadow_drift", frame, Vector3.one * bulk / 9)
		local tint = if i % 3 == 0 then STONE else ROCK
		ghost(part(group, V(bulk * 1.5, bulk, bulk * 1.2), frame, tint, BASALT))
		if i % 3 == 0 then
			local seam = V(bulk * 1.54, bulk * 0.12, bulk * 1.24)
			ghost(part(group, seam, frame, VIOLET, NEON))
		end
	end

	-- Small things: glowing mushrooms, thorns, tilted stones with runes, eyes that peep out.
	for i = 1, 66 do
		local at = spot(17)
		if at then
			local frame = CFrame.new(at) * CFrame.Angles(0, rng:NextNumber(0, 6), 0)
			local kind = i % 5
			if kind == 0 then
				local group =
					Kit.look(root, "shadow_bloom", frame, Vector3.one * (1.4 + i % 3 * 0.3))
				for k = 0, 2 do
					local tall = 1.6 + k * 1.1
					local stem = frame * CFrame.new(k * 1.5 - 1.5, tall / 2, k % 2 * 1.6)
					ghost(part(group, V(0.5, tall, 0.5), stem, PALE))
					local cap = stem * CFrame.new(0, tall / 2, 0) * CFrame.Angles(0.1, k, 0.1)
					local glow = if k == 1 then GHOST else MAGENTA
					ghost(part(group, V(2, 0.8, 2), cap, glow, NEON))
				end
			elseif kind == 1 then
				local group =
					Kit.look(root, "shadow_thorns", frame, Vector3.one * (0.9 + i % 3 * 0.2))
				for k = 1, 3 do
					local thorn = frame
						* CFrame.Angles(0, k * 2.1, 0)
						* CFrame.new(0, -0.4, -1.2)
						* CFrame.Angles(-0.5, 0, 0)
					ShadowShapes.thorn(group, thorn, 1.7, rng:NextNumber(4, 8), NIGHT)
				end
			elseif kind == 2 then
				local group = Kit.look(root, "shadow_runestone", frame)
				local stone = frame * CFrame.new(0, 2.6, 0) * CFrame.Angles(0.14, 0, 0.12)
				part(group, V(4.2, 6.4, 1.6), stone, STONE, SLATE)
				local sign = stone * CFrame.new(0, -0.8, -0.9)
				ShadowShapes.runes(group, sign, 2, 2.4, 2.6, VIOLET)
			elseif kind == 3 then
				local bulk = rng:NextNumber(3, 6)
				local group = Kit.look(root, "shadow_peeper", frame, Vector3.one * bulk / 3)
				local rock = frame * CFrame.new(0, bulk * 0.3, 0) * CFrame.Angles(0.3, 0, 0.2)
				part(group, V(bulk * 1.3, bulk, bulk), rock, ROCK, BASALT)
				for _, side in { -1, 1 } do
					local eye = frame * CFrame.new(side * bulk * 0.2, bulk * 0.45, -bulk * 0.62)
					ghost(part(group, V(0.9, 0.5, 0.6), eye, AMBER, NEON))
				end
			else
				local group = Kit.look(root, "shadow_glowshard", frame)
				local shard = frame * CFrame.Angles(0.2, 0, 0.2) * CFrame.new(0, 1.6, 0)
				ghost(
					part(group, V(1.2, 5, 1.2), shard, if i % 2 == 0 then VIOLET else GHOST, NEON)
				)
				part(group, V(4, 1.4, 3), frame * CFrame.new(0, 0.4, 0), NIGHT, BASALT)
			end
		end
	end
	root.Parent = parent
end

return ShadowPlanet
