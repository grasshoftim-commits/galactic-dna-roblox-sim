--!strict
-- The dinosaur planet: a prehistoric valley between layered cliffs, with palm ferns, tar pits, nests,
-- geysers and bones as large as houses. No dinosaur stands here that is not a creature: players
-- would hunt it. DinoThings and DinoMap decide where the large things are,
-- small ones are scattered around them; DinoVolcano adds the landmark. The clients draw the
-- meteorites, see StrikeFx.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DinoMap = require(ReplicatedStorage.Shared.Util.DinoMap)
local DinoRelics = require(script.Parent.DinoRelics)
local DinoShapes = require(script.Parent.DinoShapes)
local DinoThings = require(ReplicatedStorage.Shared.Util.DinoThings)
local DinoVolcano = require(script.Parent.DinoVolcano)
local DinoWonders = require(script.Parent.DinoWonders)
local Kit = require(script.Parent.Kit)
local MapKit = require(ReplicatedStorage.Shared.Util.MapKit)
local WildShapes = require(script.Parent.WildShapes)

local DinoPlanet = {}

local rgb = Color3.fromRGB
local V = Vector3.new

local GROUND, DRY, GREEN = rgb(204, 166, 102), rgb(228, 194, 126), rgb(134, 164, 70)
local RED, TAR = rgb(166, 98, 58), rgb(20, 18, 28)
local RUST, CLAY, CREAM = DinoShapes.RUST, DinoShapes.CLAY, DinoShapes.CREAM
local BASALT, ASH, BONE = DinoShapes.BASALT, DinoShapes.ASH, DinoShapes.BONE
local FERN, OLIVE, LIME, JADE = DinoShapes.FERN, DinoShapes.OLIVE, DinoShapes.LIME, DinoShapes.JADE
local LAVA, HOT, AMBER = DinoShapes.LAVA, DinoShapes.HOT, DinoShapes.AMBER

local SOIL, GRASS = Enum.Material.Ground, Enum.Material.LeafyGrass
local STONE, SLATE = Enum.Material.Sandstone, Enum.Material.Slate
local CHALK, NEON = Enum.Material.Limestone, Enum.Material.Neon

local RIM_SEGMENTS = 50
local WATERFALLS = { [9] = true, [41] = true } -- pieces of the rim, left and right of the volcano; see DinoMap.SOFT

local part, disc = Kit.part, Kit.disc
local ghost, up = WildShapes.ghost, WildShapes.up

-- Table mountains in layers; bones stick out of some, ferns grow on others.
local function buildRim(root: Instance, rng: Random)
	local origin, radius = DinoMap.ORIGIN, DinoMap.RADIUS
	local width = 2 * math.pi * radius / RIM_SEGMENTS + 5
	for i = 1, RIM_SEGMENTS do
		local angle = i / RIM_SEGMENTS * math.pi * 2
		local at = V(-math.sin(angle), 0, -math.cos(angle)) * radius
		if (at - DinoMap.LANDMARK.at).Magnitude > DinoMap.LANDMARK.radius - 14 then
			local turn = CFrame.new(origin) * CFrame.Angles(0, angle, 0)
			local low = rng:NextNumber(12, 20)
			local high = rng:NextNumber(10, 20)
			local tall = rng:NextNumber(50, 82)
			if WATERFALLS[i] then
				local wall = turn * CFrame.new(0, 32, -(radius + 18))
				part(root, V(width, 76, 22), wall, RUST, STONE)
				DinoWonders.waterfall(root, turn * CFrame.new(0, 0, -(radius + 7)))
				continue
			end
			local foot = turn * CFrame.new(0, low / 2 - 4, -(radius - 3))
			part(root, V(width, low + 4, 17), foot, if i % 5 == 0 then BASALT else RUST, STONE)
			local middle = turn * CFrame.new(0, low + high / 2 - 3, -(radius + 1))
			part(root, V(width, high, 16), middle, CLAY:Lerp(CREAM, rng:NextNumber(0, 0.5)), STONE)
			local cap = turn * CFrame.new(0, low + high - 2, -(radius + 1))
			ghost(
				part(
					root,
					V(width + 1, 2.6, 18),
					cap,
					if i % 3 == 0 then OLIVE else CREAM,
					if i % 3 == 0 then GRASS else STONE
				)
			)
			local wall = turn * CFrame.new(0, tall / 2 - 6, -(radius + 18))
			part(root, V(width, tall, 22), wall, RUST:Lerp(ASH, rng:NextNumber(0, 0.6)), STONE)
			ghost(
				part(
					root,
					V(width + 1, tall * 0.16, 23),
					wall * CFrame.new(0, tall * 0.24, 0),
					CREAM,
					STONE
				)
			)
			-- The clients cover only the two lower walls with cliffs, see Cliffs.
			local base = low + high - 4
			local tallness = (tall - 5 - base) / 30
			for side = -1, 1, 2 do
				local hang = turn
					* CFrame.new(side * (width - 5) / 4, base, -(radius + 7))
					* CFrame.Angles(0, math.pi, 0)
				local name = if (i * 2 + side) % 5 < 2 then "dino_high2" else "dino_high1"
				Kit.look(root, name, hang, V(1, tallness, 1))
			end
			if i % 4 == 0 then
				local place = (turn * CFrame.new(
					rng:NextNumber(-8, 8),
					low + high - 3,
					-(radius - 1)
				)).Position
				DinoShapes.palmFern(root, place, rng:NextNumber(22, 30), i, i)
			elseif i % 4 == 2 then
				-- Fossil: a spine and ribs in the rock.
				local slab = middle * CFrame.new(0, -high * 0.3, 8.6)
				ghost(part(root, V(20, 1.6, 1), slab * CFrame.Angles(0, 0, 0.12), BONE, CHALK))
				for k = -1, 1 do
					ghost(
						part(
							root,
							V(1.3, 9, 1),
							slab * CFrame.new(k * 5, 0, 0) * CFrame.Angles(0, 0, 0.3),
							BONE,
							CHALK
						)
					)
				end
			elseif i % 4 == 1 then
				local crack = foot
					* CFrame.new(rng:NextNumber(-8, 8), 1, 8.6)
					* CFrame.Angles(0, 0, rng:NextNumber(-0.5, 0.5))
				ghost(part(root, V(1.4, low * 0.8, 0.8), crack, LAVA, NEON))
			end
		end
	end
end

-- Black, shiny pit with bubbles; something has sunk into it.
local function buildTar(root: Instance, pit: MapKit.Circle, index: number)
	local at = DinoMap.ORIGIN + pit.at
	ghost(disc(root, pit.radius, 0.2, up(at, 0.04), RED:Lerp(TAR, 0.5), SOIL))
	local tar = ghost(disc(root, pit.radius * 0.88, 0.2, up(at, 0.09), TAR, Enum.Material.Glass))
	tar.Reflectance = 0.18
	local stand = CFrame.new(at) * CFrame.Angles(0, index * 1.3, 0)
	local group = Kit.look(root, "dino_tar", stand, Vector3.one * pit.radius / 22)
	for i = 1, 3 do
		local angle = i * 2.2 + index
		local place = at + V(math.sin(angle), 0, math.cos(angle)) * pit.radius * (0.2 + i * 0.13)
		local size = 2 + i % 3 * 1.4
		local bubble = Kit.ellipsoid(
			group,
			V(size, size * 0.8, size),
			CFrame.new(up(place, 0.2)),
			TAR:Lerp(rgb(110, 70, 160), 0.35),
			Enum.Material.Glass
		)
		ghost(bubble).Reflectance = 0.2
		ghost(
			disc(
				group,
				size * 0.8,
				0.1,
				up(place, 0.18 + i * 0.01),
				rgb(120, 80, 170),
				Enum.Material.Glass
			)
		)
	end
	-- Ribs stick out of the edge.
	local frame = CFrame.new(at)
		* CFrame.Angles(0, index * 1.3, 0)
		* CFrame.new(pit.radius * 0.45, 0, 0)
	for i = -1, 1 do
		local knee = frame * V(i * 0.6, 6.4 - math.abs(i) * 1.4, i * 4)
		ghost(Kit.beam(group, frame * V(3, -0.5, i * 4), knee, 1.1, BONE, CHALK))
		ghost(
			Kit.beam(group, knee, knee + frame:VectorToWorldSpace(V(-4, 0.6, 0)), 0.8, BONE, CHALK)
		)
	end
end

local function buildThing(root: Instance, thing: DinoThings.Thing, index: number, rng: Random)
	local foot = DinoMap.ORIGIN + thing.at
	local turn = math.rad(thing.turn)
	local frame = CFrame.new(foot) * CFrame.Angles(0, turn, 0)
	if thing.kind == "shell" then
		DinoRelics.shell(root, frame)
	elseif thing.kind == "camp" then
		DinoRelics.camp(root, frame)
	elseif thing.kind == "outpost" then
		DinoRelics.outpost(root, frame)
	elseif thing.kind == "lookout" then
		DinoRelics.lookout(root, frame)
	elseif thing.kind == "arch" then
		DinoRelics.arch(root, frame)
	elseif thing.kind == "grove" then
		DinoShapes.grove(root, foot, thing.radius, thing.height, turn, rng)
	elseif thing.kind == "monkeytail" then
		DinoShapes.monkeytail(root, foot, thing.height, turn)
	elseif thing.kind == "remains" then
		DinoShapes.remains(root, frame)
	elseif thing.kind == "skull" then
		DinoShapes.skull(root, frame, thing.height)
	elseif thing.kind == "nest" then
		DinoShapes.nest(root, foot, thing.radius, turn)
	elseif thing.kind == "geyser" then
		DinoShapes.geyser(root, foot, thing.radius, thing.height)
	elseif thing.kind == "hoodoo" then
		DinoShapes.hoodoo(root, foot, thing.radius, thing.height, turn)
	elseif thing.kind == "crater" then
		DinoShapes.crater(root, frame, thing.radius)
	elseif thing.kind == "palm" then
		DinoShapes.palmFern(root, foot, thing.height, turn, index)
	elseif thing.kind == "shroom" then
		DinoWonders.shroom(root, frame, thing.radius)
	elseif thing.kind == "dig" then
		DinoWonders.dig(root, frame)
	elseif thing.kind == "mudspring" then
		DinoWonders.mudspring(root, foot, thing.radius, turn)
	elseif thing.kind == "log" then
		DinoWonders.log(root, frame, thing.height)
	else
		DinoShapes.amber(root, frame, thing.radius, thing.height)
	end
end

-- The chest of the titan, joined by its spine.
local function buildTitan(root: Instance)
	local last: Vector3? = nil
	local function joint(to: Vector3, wide: number)
		if last then
			local frame = CFrame.lookAt((last + to) / 2, to)
			local scale = V(wide, wide, (to - last).Magnitude / 28)
			Kit.beam(Kit.look(root, "dino_spine", frame, scale), last, to, 6 * wide, BONE, CHALK)
		end
		last = to
	end
	for _, rib in DinoThings.RIBS do
		local foot = DinoMap.ORIGIN + rib.at
		DinoShapes.ribs(root, foot, rib.span, rib.height, rib.radius * 1.5)
		joint(up(foot, rib.height + 1) - V(0, 0, 4), 1)
	end
	for i, bone in DinoThings.TAIL do
		joint(up(DinoMap.ORIGIN + bone.at, bone.height), 1 - i * 0.14)
	end
end

-- Footprint of a giant with three toes; it leads to the skull.
local function buildFootprint(root: Instance, frame: CFrame, size: number)
	root = Kit.look(root, "dino_footprint", frame, Vector3.one * size / 14)
	ghost(
		part(root, V(size * 0.62, 0.2, size * 0.7), frame * CFrame.new(0, 0, size * 0.2), RED, SOIL)
	)
	for i = -1, 1 do
		local toe = frame * CFrame.Angles(0, -i * 0.5, 0) * CFrame.new(0, 0.02, -size * 0.45)
		ghost(part(root, V(size * 0.24, 0.2, size * 0.7), toe, RED, SOIL))
	end
end

function DinoPlanet.build(parent: Instance)
	local origin, radius = DinoMap.ORIGIN, DinoMap.RADIUS
	local root = Instance.new("Folder")
	root.Name = "DinoPlanet"
	local rng = Random.new(65)

	disc(root, radius, 6, origin - V(0, 3, 0), GROUND, SOIL)
	WildShapes.patches(root, DinoMap, rng, 32, {
		{ tint = GREEN, material = Enum.Material.Grass },
		{ tint = DRY, material = Enum.Material.Sand },
		{ tint = RED, material = SOIL },
	})
	buildRim(root, rng)
	DinoVolcano.build(root)
	DinoWonders.build(root)
	for index, pit in DinoMap.SOFT do
		buildTar(root, pit, index)
	end
	for index, hill in DinoMap.HILLS do
		local tints = if index % 2 == 0
			then { BASALT, RUST, CLAY, CREAM, OLIVE }
			else { RUST, CLAY, OLIVE, GREEN, LIME:Lerp(GREEN, 0.5) }
		WildShapes.hill(
			root,
			DinoMap,
			hill,
			tints,
			if index % 2 == 0 then STONE else Enum.Material.Grass,
			"dino"
		)
	end
	for index, thing in DinoThings.OBSTACLES do
		buildThing(root, thing, index, rng)
	end
	buildTitan(root)
	for i = 0, math.floor((radius * 2 - 230) / 38) do
		local z = radius - 104 - i * 38
		local side = if i % 2 == 0 then -9 else 9
		local spot = V(side + math.sin(i) * 5, 0.07, z)
		if DinoMap.isFree(spot, 4) then
			buildFootprint(root, CFrame.new(origin + spot), 14)
		end
	end

	-- Small things. They stay close to large ones and to the edge, so that creatures stand out on the
	-- open ground.
	local anywhere = WildShapes.scatter(DinoMap, rng)
	local function spot(gap: number): Vector3?
		for _ = 1, 12 do
			local at = anywhere(gap)
			if not at then
				return nil
			end
			local offset = at - origin
			if DinoMap.isBlocked(offset, 16) or offset.Magnitude > radius - 44 then
				return at
			end
		end
		return nil
	end
	for i = 1, 26 do
		local at = spot(20)
		if at then
			local size = rng:NextNumber(4, 8)
			local frame = CFrame.new(at) * CFrame.Angles(0, i, 0)
			WildShapes.fern(
				Kit.look(root, "dino_fern", frame, Vector3.one * size / 2.5),
				at,
				size,
				i,
				4,
				if i % 2 == 0 then { JADE, FERN } else { OLIVE, LIME }
			)
		end
	end
	for i = 1, 13 do
		local at = spot(22)
		if at then
			DinoShapes.cycad(root, at, rng:NextNumber(6, 10), i)
		end
	end
	for i = 1, 20 do
		local at = spot(16)
		if at then
			local size = rng:NextNumber(3, 7)
			local frame = CFrame.new(up(at, size * 0.2)) * CFrame.Angles(0.2, i, 0.3)
			local stand = CFrame.new(at) * CFrame.Angles(0, i, 0)
			local group = Kit.look(root, "dino_boulder", stand, Vector3.one * size / 5.4)
			part(
				group,
				V(size * 1.2, size * 0.9, size),
				frame,
				if i % 2 == 0 then RUST else BASALT,
				SLATE
			)
			if i % 4 == 0 then
				-- Steams from a hot crack.
				local crack =
					ghost(part(group, V(size * 0.3, size * 0.94, size * 1.04), frame, LAVA, NEON))
				DinoShapes.smoke(crack, 2, 3, rgb(210, 195, 185), 6)
			end
		end
	end
	for i = 1, 13 do
		local at = spot(16)
		if at then
			-- Lost bones.
			local frame = CFrame.new(up(at, 0.8)) * CFrame.Angles(0.1, i * 1.7, 0)
			local stand = CFrame.new(at) * CFrame.Angles(0, i * 1.7 + math.pi / 2, 0)
			local group = Kit.look(root, "dino_bone", stand, Vector3.one * 2.7)
			ghost(part(group, V(1.2, 1.2, 8), frame, BONE, CHALK))
			for _, side in { -1, 1 } do
				ghost(
					part(group, V(2.8, 1.5, 1.7), frame * CFrame.new(0, 0, side * 4), BONE, CHALK)
				)
			end
		end
	end
	for i = 1, 8 do
		local at = spot(18)
		if at then
			-- Splinters of meteorites, still hot.
			local stand = CFrame.new(at) * CFrame.Angles(0, i * 2, 0)
			local group = Kit.look(root, "dino_meteor", stand, Vector3.one * (0.9 + i % 4 * 0.15))
			ghost(disc(group, 3.4, 0.2, up(at, 0.09), ASH, SLATE))
			local frame = CFrame.new(up(at, 0.8)) * CFrame.Angles(i, i * 2, 0.4)
			ghost(part(group, V(2.4, 2.4, 2.4), frame, BASALT, Enum.Material.Basalt))
			ghost(part(group, V(2.7, 1, 1), frame, if i % 2 == 0 then HOT else AMBER, NEON))
		end
	end
	root.Parent = parent
end

return DinoPlanet
