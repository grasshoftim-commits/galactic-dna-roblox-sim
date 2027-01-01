--!strict
-- What makes the horror planet rich: a ghost ship over the dead forest, friendly ghosts, bony
-- hands, a cobweb with its owner, old coffins, scarecrows, gargoyles and crooked towers behind the
-- rim. HorrorExtras says where the solid ones are. What looks somewhere looks along -Z of its frame.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DesertShapes = require(script.Parent.DesertShapes)
local HorrorExtras = require(ReplicatedStorage.Shared.Util.HorrorExtras)
local HorrorMap = require(ReplicatedStorage.Shared.Util.HorrorMap)
local HorrorShapes = require(script.Parent.HorrorShapes)
local Kit = require(script.Parent.Kit)
local WonderShapes = require(script.Parent.WonderShapes)

local HorrorWonders = {}

local rgb = Color3.fromRGB
local NIGHT, IRON, BONE = HorrorShapes.NIGHT, HorrorShapes.IRON, HorrorShapes.BONE
local PLANK, PLANK_DARK = HorrorShapes.PLANK, HorrorShapes.PLANK_DARK
local STONE, STONE_DARK, ROOF = HorrorShapes.STONE, HorrorShapes.STONE_DARK, HorrorShapes.ROOF
local GLOW, WINDOW, EMBER = HorrorShapes.GLOW, HorrorShapes.WINDOW, HorrorShapes.EMBER
local MOSS = HorrorShapes.MOSS
local SAIL, SPIRIT = rgb(150, 206, 184), rgb(196, 255, 226)
local WEB, SPIDER = rgb(226, 238, 240), rgb(92, 58, 130)
local EARTH, FAR = rgb(74, 82, 74), rgb(48, 82, 88)

local PLANKS, TIMBER = Enum.Material.WoodPlanks, Enum.Material.Wood
local CLOTH, METAL = Enum.Material.Fabric, Enum.Material.Metal
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local COBBLE = Enum.Material.Cobblestone

-- The ship floats over the trees and looks to +X, so that the rockets see its side.
local SHIP = CFrame.new(-225, 78, -136) * CFrame.Angles(0, math.rad(-96), 0)
local SHIP_LEAN = CFrame.Angles(0.05, 0, -0.07)

local V = Vector3.new
local part, trim, beam = Kit.part, Kit.trim, Kit.beam
local ghost = DesertShapes.ghost

-- Skull that looks along -Z, about 5 * `s` wide.
local function skull(root: Instance, frame: CFrame, s: number)
	trim(root, V(5, 4.4, 4.6) * s, frame * CFrame.new(0, 0.6 * s, 0), BONE)
	trim(root, V(3.4, 1.8, 3.6) * s, frame * CFrame.new(0, -2.2 * s, -0.4 * s), BONE)
	for _, side in { -1, 1 } do
		local eye = frame * CFrame.new(side * 1.2 * s, 0.6 * s, -2.3 * s)
		trim(root, V(1.3, 1.5, 0.4) * s, eye, GLOW, NEON)
	end
end

-- Sail in strips that are torn off at different heights; its top hangs at `frame`.
local function sail(root: Instance, frame: CFrame, width: number, height: number, index: number)
	ghost(
		beam(
			root,
			frame * V(-width * 0.58, 0, 0),
			frame * V(width * 0.58, 0, 0),
			1.6,
			NIGHT,
			TIMBER
		)
	)
	for i = -1, 1 do
		local long = height * (0.62 + (index * 3 + i * 5) % 7 * 0.06)
		local strip = frame
			* CFrame.new(i * width / 3, 0, 0)
			* CFrame.Angles(0.12 + i * 0.05, 0, i * 0.04)
			* CFrame.new(0, -long / 2, 0)
		local tint = SAIL:Lerp(NIGHT, (index + i) % 3 * 0.16)
		trim(root, V(width / 3 - 0.8, long, 0.5), strip, tint, CLOTH).Transparency = 0.12
	end
end

local function buildShip(parent: Instance)
	local frame = CFrame.new(HorrorMap.ORIGIN) * SHIP * SHIP_LEAN
	local root = Kit.look(parent, "horror_ship", frame)
	local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material?): Part
		return trim(root, size, frame * at, color, material)
	end
	-- Hull in three steps, a high stern and a bow that comes to a point.
	box(V(12, 8, 66), CFrame.new(0, 4, 4), NIGHT, PLANKS)
	box(V(20, 8, 78), CFrame.new(0, 11, 2), PLANK_DARK, PLANKS)
	box(V(27, 9, 82), CFrame.new(0, 19, 2), PLANK, PLANKS)
	box(V(24, 1, 80), CFrame.new(0, 23.8, 2), PLANK_DARK, TIMBER)
	for _, side in { -1, 1 } do
		for i, y in { 5, 12, 20 } do
			local wide = 3 + i * 3.4
			local from, to =
				frame * V(side * wide, y, -24 - i * 3), frame * V(0, y + 2 + i, -46 - i * 6)
			local plank = beam(root, from, to, 3, if i == 3 then PLANK else PLANK_DARK, PLANKS)
			plank.Size = V(3, 8.6, plank.Size.Z + 2)
			ghost(plank)
		end
		-- Railing, openings with light behind them, and holes that glow.
		box(V(1.2, 3, 82), CFrame.new(side * 13, 25, 2), NIGHT, TIMBER)
		for i = 0, 3 do
			box(V(0.8, 3.4, 3.4), CFrame.new(side * 13.5, 19, -24 + i * 15), WINDOW, NEON)
		end
		box(V(0.8, 5, 9), CFrame.new(side * 10, 11, 12) * CFrame.Angles(0.3, 0, 0), GLOW, NEON)
		HorrorShapes.hanging(parent, frame * V(side * 12, 56, 42), 1.5, 2, GLOW)
	end
	box(V(3, 30, 4), CFrame.new(0, 15.5, -58) * CFrame.Angles(-0.67, 0, 0), NIGHT, TIMBER)
	box(V(28, 20, 22), CFrame.new(0, 33, 34), PLANK_DARK, PLANKS)
	box(V(31, 2, 25), CFrame.new(0, 43.6, 34), NIGHT, TIMBER)
	for i = -1, 1 do
		box(V(5, 7, 0.8), CFrame.new(i * 8.4, 34, 45.2), WINDOW, NEON)
		box(V(5, 7, 0.8), CFrame.new(i * 8.4, 34, 22.8), if i == 0 then GLOW else WINDOW, NEON)
	end
	-- Masts with torn sails.
	for i, mast in { { z = -24, high = 62 }, { z = 2, high = 80 }, { z = 34, high = 60 } } do
		local foot = V(0, 22, mast.z)
		local top = V(i - 2, 22 + mast.high, mast.z + 3)
		ghost(beam(root, frame * foot, frame * top, 3 - i % 2 * 0.4, NIGHT, TIMBER))
		-- Turned to the rockets, otherwise they would be seen from the side.
		local brace = CFrame.Angles(0, -0.6, 0)
		sail(root, frame * CFrame.new(0, 14 + mast.high, mast.z - 1.6) * brace, 34, 25, i)
		if i < 3 then
			sail(
				root,
				frame * CFrame.new(0, 46 + (i - 1) * 12, mast.z - 1.8) * brace,
				44,
				24,
				i + 3
			)
		end
	end
	local flag = frame * CFrame.new(0, 99, 13) * CFrame.Angles(0, -math.pi / 2, 0)
	trim(root, V(17, 11, 0.5), flag, NIGHT, CLOTH)
	-- The skull on it is seen from the rockets, a larger one leads the ship.
	skull(root, flag * CFrame.new(0, 0, -0.1), 1.1)
	ghost(beam(root, frame * V(0, 24, -48), frame * V(0, 36, -76), 2.2, NIGHT, TIMBER))
	skull(root, frame * CFrame.new(0, 21, -71), 2)

	-- Green haze drips from the keel.
	local keel = box(V(12, 1, 60), CFrame.new(0, -1, 4), GLOW)
	keel.Transparency = 1
	Kit.light(keel, GLOW, 60, 2)
	Kit.emitter(keel, {
		Name = "Haze",
		Texture = Kit.SMOKE,
		Rate = 7,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(3, 7),
		EmissionDirection = Enum.NormalId.Bottom,
		SpreadAngle = Vector2.new(20, 20),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(8, 22),
		Transparency = NumberSequence.new(0.7, 1),
		Color = ColorSequence.new(GLOW, rgb(40, 130, 100)),
		LightInfluence = 0,
	})
end

-- It hangs on a chain from the ship and has dug itself into the ground.
local function buildAnchor(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_anchor", frame)
	local lean = frame * CFrame.Angles(0.16, 0, 0.14)
	part(root, V(2, height, 2), lean * CFrame.new(0, height * 0.5, 0), IRON, METAL)
	part(root, V(8, 1.6, 1.6), lean * CFrame.new(0, height * 0.86, 0), IRON, METAL)
	for _, side in { -1, 1 } do
		Kit.beam(root, lean * V(0, 1, 0), lean * V(side * 5, 4.6, 0), 2, IRON, METAL)
		local tip = lean * CFrame.new(side * 5, 5.4, 0) * CFrame.Angles(0, 0, 0.785)
		trim(root, V(2.6, 2.6, 1.4), tip, IRON, METAL)
	end
	local mound = frame * CFrame.new(0, 0.5, 0) * CFrame.Angles(0.05, 0.4, 0)
	part(root, V(9, 1.8, 7), mound, EARTH, Enum.Material.Ground)
	local ship = CFrame.new(HorrorMap.ORIGIN) * SHIP * SHIP_LEAN
	-- From the side of the hull that is closest.
	local side = if (ship:Inverse() * frame.Position).X < 0 then -1 else 1
	local z = math.clamp((ship:Inverse() * frame.Position).Z, -34, 34)
	local from, to = lean * V(0, height, 0), ship * V(side * 13, 16, z)
	for i = 0, 7 do
		-- Every second link is turned.
		local a, b = from:Lerp(to, i / 8), from:Lerp(to, (i + 0.86) / 8)
		local link = beam(parent, a, b, 0.9, if i % 2 == 0 then IRON else NIGHT, METAL)
		link.Size = V(if i % 2 == 0 then 2 else 0.7, if i % 2 == 0 then 0.7 else 2, link.Size.Z)
		ghost(link)
	end
end

-- Giant bony hand that reaches out of the ground, with a ring on one finger.
local function buildHand(parent: Instance, frame: CFrame, height: number)
	local s = height / 24
	local root = Kit.look(parent, "horror_hand", frame, Vector3.one * s)
	local mound = frame * CFrame.new(0, 0.4, 0) * CFrame.Angles(0.04, 0.5, 0)
	part(root, V(13, 2.4, 11) * s, mound, EARTH, Enum.Material.Ground)
	part(root, V(3, 8, 2.4) * s, frame * CFrame.new(-1.5 * s, 3 * s, 0), BONE)
	part(root, V(2, 8, 2) * s, frame * CFrame.new(1.8 * s, 3 * s, 0.4 * s), BONE)
	part(root, V(9, 6, 3) * s, frame * CFrame.new(0, 9 * s, 0), BONE)
	for i = -2, 1 do
		local long = 6.4 - math.abs(i + 0.5) * 0.8
		local base = V(i * 2.5 + 1.2, 11.6, 0)
		local knee = base + V(i * 0.7 + 0.3, long, -1.4)
		local tip = knee + V(i * 0.2, long * 0.62, -3.6)
		beam(root, frame * (base * s), frame * (knee * s), 1.7 * s, BONE)
		ghost(beam(root, frame * (knee * s), frame * (tip * s), 1.4 * s, BONE))
		if i == 0 then
			local ring = CFrame.new(frame * (base:Lerp(knee, 0.5) * s)) * frame.Rotation
			trim(root, V(2.5, 1.2, 2.5) * s, ring, GLOW, NEON)
		end
	end
	local thumb = V(8.4, 12.6, -2)
	ghost(beam(root, frame * (V(3.6, 8, 0) * s), frame * (thumb * s), 1.8 * s, BONE))
	ghost(beam(root, frame * (thumb * s), frame * (V(8.6, 16.6, -4) * s), 1.5 * s, BONE))
end

local function buildWeb(parent: Instance, frame: CFrame, height: number)
	local root = Kit.look(parent, "horror_web", frame)
	for _, side in { -1, 1 } do
		local foot, top = frame * V(side * 10, -1, 0), frame * V(side * 9, height, 0)
		Kit.beam(root, foot, top, 2.6, NIGHT, TIMBER)
		ghost(beam(root, top - V(0, 4, 0), frame * V(side * 15, height + 5, 1), 1.4, NIGHT, TIMBER))
	end
	-- Eight threads and two rings.
	local middle = V(0, height * 0.52, 0)
	local spokes: { Vector3 } = {}
	for i = 0, 7 do
		local angle = i * math.pi / 4 + 0.2
		table.insert(spokes, V(math.cos(angle) * 9, math.sin(angle) * height * 0.44, 0))
	end
	for i, spoke in spokes do
		local after = spokes[i % #spokes + 1]
		local thread = frame * (middle + spoke)
		ghost(beam(root, frame * middle, thread, 0.25, WEB))
		for _, share in { 0.5, 0.86 } do
			local a, b = frame * (middle + spoke * share), frame * (middle + after * share)
			ghost(beam(root, a, b, 0.22, WEB))
		end
	end
	local body = frame * CFrame.new(1.4, height * 0.56, -1.4)
	trim(root, V(4, 4.4, 3), body * CFrame.new(0, 1.6, 0), SPIDER)
	trim(root, V(2.8, 2.6, 2.6), body * CFrame.new(0, -1.8, -0.2), SPIDER:Lerp(NIGHT, 0.4))
	for _, side in { -1, 1 } do
		trim(root, V(0.8, 0.8, 0.3), body * CFrame.new(side * 0.7, -2, -1.6), EMBER, NEON)
		for i = -1, 1 do
			local knee = body * V(side * 4, i * 2.6 + 0.6, -1.4)
			ghost(beam(root, body * V(side, i * 0.8, 0), knee, 0.6, SPIDER))
			ghost(beam(root, knee, body * V(side * 5.6, i * 4 - 0.6, 1.2), 0.5, NIGHT))
		end
	end
end

-- Three coffins, one of them is open and shines.
local function buildCoffins(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "horror_coffins", frame)
	for i, place in
		{
			CFrame.new(-3, 1.6, 0),
			CFrame.new(3.6, 1.6, 0.6) * CFrame.Angles(0, 0.24, 0),
			CFrame.new(-1.6, 4.6, 0.2) * CFrame.Angles(0, -0.5, 0.05),
		}
	do
		local at = frame * place
		part(root, V(4.6, 2.8, 11), at, if i == 2 then PLANK_DARK else PLANK, PLANKS)
		if i == 2 then
			trim(root, V(3.6, 0.3, 9.8), at * CFrame.new(0, 1.4, 0), GLOW, NEON)
			local lid = at * CFrame.new(3.6, 0.4, 0) * CFrame.Angles(0, 0, -1)
			trim(root, V(5, 0.8, 11.4), lid, NIGHT, PLANKS)
		else
			trim(root, V(5, 0.6, 11.4), at * CFrame.new(0, 1.6, 0), NIGHT, PLANKS)
			trim(root, V(0.7, 0.3, 5), at * CFrame.new(0, 2, 0), BONE)
			trim(root, V(2.6, 0.3, 0.7), at * CFrame.new(0, 2, -1), BONE)
		end
	end
end

-- A monster that has swallowed the rails of the ghost train. Its mouth leads to a tunnel, and that
-- to the other side.
local function buildGhostTrain(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "horror_ghosttrain", frame)
	for _, side in { -1, 1 } do
		part(root, V(8, 15, 28), frame * CFrame.new(side * 11.4, 7, 1), MOSS, PLANKS)
		part(root, V(7, 9, 5), frame * CFrame.new(side * 11.2, 9, -14), MOSS)
		trim(root, V(8, 7, 2), frame * CFrame.new(side * 7.2, 24.4, -14), WINDOW, NEON)
	end
	part(root, V(30, 14, 11), frame * CFrame.new(0, 21.4, -8), MOSS)
	part(root, V(30, 7, 18), frame * CFrame.new(0, 17.6, 6), PLANK_DARK, PLANKS)
	part(root, V(19, 4, 18), frame * CFrame.new(0, 22.8, 6), PLANK, PLANKS)
	local glow = trim(root, V(2, 1, 12), frame * CFrame.new(0, 13, 5), GLOW, NEON)
	Kit.light(glow, GLOW, 36, 2.2)
	local board = frame * CFrame.new(0, 38, -8) * CFrame.Angles(0.06, 0, 0.05)
	HorrorShapes.sign(root, V(23, 5, 0.8), board, "GEISTERBAHN")
	for _, side in { -1, 1 } do
		local foot, top = frame * V(side * 8, 27, -6), board * V(side * 8, 2, 0.8)
		ghost(beam(root, foot, top, 1, NIGHT, TIMBER)):SetAttribute("Keep", true)
	end
end

-- A giant toy whose jester has jumped out.
local function buildJackBox(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "horror_jackbox", frame)
	part(root, V(16, 14.8, 16), frame * CFrame.new(0, 7.4, 0), PLANK, PLANKS)
	local lid = frame * CFrame.new(0, 21.2, 10.4) * CFrame.Angles(math.rad(-68), 0, 0)
	part(root, V(16, 1.6, 15.4), lid, PLANK_DARK, PLANKS)
	local spring = frame * CFrame.new(0, 20, 0)
	trim(root, V(6, 11, 6), spring, IRON, METAL)
	local head = frame * CFrame.new(0.9, 31, 0)
	trim(root, V(10, 10, 9), head, BONE)
	local lamp = trim(root, Vector3.one, frame * CFrame.new(0, 32, -9), WINDOW)
	lamp.Transparency = 1
	Kit.light(lamp, EMBER, 36, 1.8)
end

-- The hut of the witch stands on the legs of a chicken; one can walk below it.
local function buildWitchHut(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "horror_witchhut", frame)
	for _, side in { -1, 1 } do
		local hip, knee = frame * V(side * 4.6, 18, 0), frame * V(side * 6, 10.6, 4.4)
		beam(root, hip, knee, 3.4, EMBER)
		beam(root, knee, frame * V(side * 5.4, 0, -0.4), 2.2, EMBER)
	end
	local hut = frame * CFrame.new(0, 17, 0) * CFrame.Angles(0, 0, -0.07)
	part(root, V(18, 2, 16), hut, PLANK_DARK, PLANKS)
	part(root, V(16.4, 12, 14.4), hut * CFrame.new(0, 7, 0), PLANK, PLANKS)
	WonderShapes.peak(root, hut * CFrame.new(0, 12.6, 0), 24, 24, ROOF, PLANKS)
	local door = trim(root, V(4, 7, 0.6), hut * CFrame.new(-2.8, 4.6, -8), GLOW, NEON)
	Kit.light(door, GLOW, 32, 1.8)
	local chimney = trim(root, V(3, 1, 3), frame * CFrame.new(8.4, 41, 3), GLOW)
	chimney.Transparency = 1
	Kit.emitter(chimney, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = 4,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(4, 7),
		SpreadAngle = Vector2.new(12, 12),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(2.4, 8),
		Transparency = NumberSequence.new(0.5, 1),
		Color = ColorSequence.new(GLOW, rgb(40, 110, 90)),
		LightInfluence = 0,
	})
	HorrorShapes.hanging(parent, hut * V(8.6, 12.4, -8.6), 2.4, 1.1, EMBER)
end

-- A little ghost that means no harm, it floats over the ground.
local function buildGhost(parent: Instance, frame: CFrame, s: number)
	local root = Kit.look(parent, "horror_ghost", frame, Vector3.one * s)
	local function box(size: Vector3, at: CFrame, color: Color3, material: Enum.Material): Part
		return trim(
			root,
			size * s,
			frame * (CFrame.new(at.Position * s) * at.Rotation),
			color,
			material
		)
	end
	box(V(3.4, 4.6, 2.8), CFrame.new(0, 6, 0), SPIRIT, SMOOTH).Transparency = 0.35
	box(V(2.6, 2.6, 2.2), CFrame.new(0.3, 2.8, 0.7) * CFrame.Angles(-0.4, 0, 0.1), SPIRIT, SMOOTH).Transparency =
		0.5
	box(V(6, 1.1, 1.2), CFrame.new(0, 5.6, -0.6) * CFrame.Angles(0, 0, 0.16), SPIRIT, SMOOTH).Transparency =
		0.4
	box(V(1.8, 0.8, 0.3), CFrame.new(0, 6.8, -1.45), NIGHT, SMOOTH)
	box(V(0.8, 1, 0.3), CFrame.new(0, 5.4, -1.45), NIGHT, SMOOTH)
end

local function buildScarecrow(parent: Instance, frame: CFrame)
	local root = Kit.look(parent, "horror_scarecrow", frame)
	trim(root, V(0.9, 13, 0.9), frame * CFrame.new(0, 6.5, 0), PLANK_DARK, TIMBER)
	trim(root, V(12, 0.9, 0.9), frame * CFrame.new(0, 9, 0) * CFrame.Angles(0, 0, 0.1), PLANK_DARK)
	trim(root, V(4, 5.4, 2.2), frame * CFrame.new(0, 7.6, 0), rgb(120, 70, 130), CLOTH)
	trim(
		root,
		V(8.6, 1.9, 1.9),
		frame * CFrame.new(0, 9, 0) * CFrame.Angles(0, 0, 0.1),
		MOSS,
		CLOTH
	)
	HorrorShapes.lamp(parent, frame * CFrame.new(0, 10.8, 0), 2)
	trim(root, V(6, 0.5, 6), frame * CFrame.new(0, 14, 0) * CFrame.Angles(0.1, 0, 0.1), NIGHT)
	trim(root, V(2.8, 3, 2.8), frame * CFrame.new(0.2, 15.4, 0) * CFrame.Angles(0.1, 0, 0.1), NIGHT)
	HorrorShapes.crow(parent, frame * CFrame.new(4.6, 9.9, 0), 1)
end

-- Winged beasts of stone at both sides of the stairs to the mansion.
local function buildGargoyles(parent: Instance)
	local look = CFrame.new(HorrorMap.ORIGIN + HorrorMap.MANSION.at) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local frame = look * CFrame.new(side * 42, 8, -117)
		local root = Kit.look(parent, "horror_gargoyle", frame)
		part(root, V(8, 14, 8), frame * CFrame.new(0, 7, 0), STONE_DARK, COBBLE)
		local body = frame * CFrame.new(0, 14, 0)
		trim(root, V(5, 6, 6), body * CFrame.new(0, 3, 0.6) * CFrame.Angles(-0.4, 0, 0), STONE)
		trim(root, V(4, 3.6, 4.4), body * CFrame.new(0, 7, -2), STONE)
		trim(root, V(3, 0.8, 0.4), body * CFrame.new(0, 7.5, -4.3), EMBER, NEON)
		for _, x in { -1, 1 } do
			local a, b = body * V(x * 2, 5, 2), body * V(x * 9, 13, 4)
			WonderShapes.triangle(root, a, b, body * V(x * 7, 3, 3), 0.8, STONE_DARK)
			trim(root, V(0.9, 3, 0.9), body * CFrame.new(x * 1.5, 9.6, -1.4), STONE_DARK)
		end
	end
end

-- Black, crooked towers far behind the cliffs, with a light in each.
local function buildHorizon(parent: Instance)
	for i, place in
		{
			{ 40, 110, 150 },
			{ 76, 90, 124 },
			{ 108, 100, 140 },
			{ -48, 100, 132 },
			{ -80, 100, 156 },
		}
	do
		local lean = CFrame.Angles(0, i, 0) * CFrame.Angles(0, 0, i % 2 * 0.14 - 0.07)
		local at = WonderShapes.outside(HorrorMap.ORIGIN, place[1], HorrorMap.RADIUS + place[2])
		local height = place[3]
		local root = Kit.look(parent, "horror_fartower", at, V(1, height / 150, 1))
		WonderShapes.peak(root, at * CFrame.new(0, -10, 0), 150, height * 0.8, FAR, SMOOTH)
		local tower = at * CFrame.new(0, 0, -8) * lean
		trim(root, V(17, height, 17), tower * CFrame.new(0, height / 2, 0), NIGHT)
		trim(root, V(22, 5, 22), tower * CFrame.new(0, height, 0), ROOF)
		WonderShapes.peak(root, tower * CFrame.new(0, height, 0), 26, 42, ROOF, SMOOTH)
		-- A band of windows, so that every side has one.
		local glow = if i % 2 == 0 then GLOW else WINDOW
		trim(root, V(6, 10, 17.8), tower * CFrame.new(0, height * 0.86, 0), glow, NEON)
	end
end

-- Lights that dance over the graves and in the forest.
local function buildWisps(root: Instance)
	for i, at in { V(-180, 5, 65), V(-157, 5, -125), V(157, 5, -105), V(-73, 5, 63) } do
		local tint = if i % 2 == 0 then GLOW else SPIRIT
		local cloud = trim(root, V(60, 6, 50), CFrame.new(HorrorMap.ORIGIN + at), tint)
		cloud.Transparency = 1
		Kit.emitter(cloud, {
			Name = "Wisps",
			Texture = Kit.SPARKLE,
			Rate = 4,
			Lifetime = NumberRange.new(4, 7),
			Speed = NumberRange.new(0.6, 2),
			SpreadAngle = Vector2.new(180, 180),
			LightEmission = 1,
			LightInfluence = 0,
			Size = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(0.3, 1.4),
				NumberSequenceKeypoint.new(1, 0),
			}),
			Color = ColorSequence.new(tint),
		})
	end
end

function HorrorWonders.build(root: Instance)
	local origin = HorrorMap.ORIGIN
	buildShip(root)
	buildHorizon(root)
	buildGargoyles(root)
	buildWisps(root)
	for _, extra in HorrorExtras do
		local frame = CFrame.new(origin + extra.at) * CFrame.Angles(0, math.rad(extra.turn), 0)
		if extra.kind == "anchor" then
			buildAnchor(root, frame, extra.height)
		elseif extra.kind == "hand" then
			buildHand(root, frame, extra.height)
		elseif extra.kind == "web" then
			buildWeb(root, frame, extra.height)
		elseif extra.kind == "ghosttrain" then
			buildGhostTrain(root, frame)
		elseif extra.kind == "jackbox" then
			buildJackBox(root, frame)
		elseif extra.kind == "witchhut" then
			buildWitchHut(root, frame)
		else
			buildCoffins(root, frame)
		end
	end
	-- They look to the rockets, more or less.
	for i, at in
		{
			V(-144, 2, 128),
			V(-205, 2, 77),
			V(-215, 2, -21),
			V(38, 2, 128),
			V(-105, 2, -123),
			V(74, 2, 138),
			V(40, 2, -196),
		}
	do
		local frame = CFrame.new(origin + at) * CFrame.Angles(0, math.pi + math.sin(i * 2), 0)
		buildGhost(root, frame, 1.1 + i % 3 * 0.3)
	end
	for i, at in { V(178, 0, -90), V(123, 0, -109) } do
		buildScarecrow(root, CFrame.new(origin + at) * CFrame.Angles(0, math.pi + i * 0.4 - 0.6, 0))
	end
end

return table.freeze(HorrorWonders)
