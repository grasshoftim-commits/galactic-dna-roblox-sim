--!strict
-- Two stories from the haunted village: a graveyard at midnight, where bats draw a monster on the
-- moon before it breaks out of a giant pumpkin, and a whistler who puts out all the lights and leaves
-- a sack behind in which something moves.

local Workspace = game:GetService("Workspace")

local Show = script.Parent.Parent
local Bolt = require(Show.Parent.Bolt)
local Cosmos = require(Show.Cosmos)
local Director = require(Show.Director)
local Kit = require(Show.Kit)
local Realm = require(Show.Realm)
local Score = require(Show.Score)
local Tale = require(Show.Tale)

type Story = Director.Story

local V = Vector3.new
local ZERO = Vector3.zero
local BASE, BLACK = Kit.BASE, Kit.BLACK
local TAU = math.pi * 2
local smooth, mix = Kit.smooth, Tale.mix
local beat, sound, shot, put = Tale.beat, Tale.sound, Tale.shot, Tale.put
local SMOOTH, COBBLE, WOOD, SLATE =
	Enum.Material.SmoothPlastic, Enum.Material.Cobblestone, Enum.Material.Wood, Enum.Material.Slate
local WEDGE, CYLINDER = Enum.PartType.Wedge, Enum.PartType.Cylinder
local AWAY = V(0, -3000, 0) -- where things wait that must not be seen

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local NIGHT = rgb(16, 18, 20)
local IRON = rgb(34, 36, 42)
local STONE = rgb(98, 106, 102)
local TIMBER = rgb(58, 46, 42)
local MOON, MOON_VEIL = rgb(255, 146, 54), rgb(255, 84, 20)
local UNLIT = rgb(26, 14, 8) -- the face of a pumpkin without a candle

local Horror = {}

-- The huge blood-orange moon with its craters.
local function moonOf(parent: Instance, at: Vector3, radius: number): (Cosmos.Orb, Kit.Rig)
	local orb = Cosmos.orb(parent, MOON, MOON_VEIL)
	orb.step(at, radius)
	local craters = Kit.rig(parent)
	put(craters, CFrame.new(at))
	for i, spot in
		{
			V(-0.5, 0.42, 0.3),
			V(0.42, 0.1, 0.2),
			V(-0.16, -0.36, 0.26),
			V(0.3, 0.62, 0.14),
			V(0.62, -0.42, 0.24),
		}
	do
		local out = V(spot.X, spot.Y, -math.sqrt(1 - spot.X ^ 2 - spot.Y ^ 2)) * radius
		local size = V(radius * 0.03, radius * spot.Z, radius * spot.Z)
		local place = CFrame.lookAt(out, out * 2) * CFrame.Angles(0, math.pi / 2, 0)
		local part = Kit.attach(craters, size, place, rgb(232, 96 + i * 5, 24))
		part.Shape = CYLINDER
	end
	return orb, craters
end

-- Two halves of a pointed roof, seen from the front as a triangle. `size`: wide, high, deep.
local function roof(rig: Kit.Rig, foot: CFrame, size: Vector3, color: Color3)
	for _, side in { -1, 1 } do
		local at = foot
			* CFrame.new(side * size.X / 4, size.Y / 2, 0)
			* CFrame.Angles(0, -side * math.pi / 2, 0)
		Kit.solid(rig, V(size.Z, size.Y, size.X / 2), at, color, SLATE, WEDGE)
	end
end

local function light(parts: { Part }, color: Color3)
	for _, part in parts do
		part.Color = Kit.dim(color)
	end
end

---------------------------------------------------------------------------
-- The clock strikes, the graves shake, one pumpkin after the other lights up. Then the bats come.

-- Right half of a monster with horns and wings, 1 is half of its width.
local MONSTER = {
	Vector2.new(0, 0.62),
	Vector2.new(0.12, 0.66),
	Vector2.new(0.28, 1),
	Vector2.new(0.35, 0.6),
	Vector2.new(0.34, 0.4),
	Vector2.new(0.24, 0.24),
	Vector2.new(0.52, 0.38),
	Vector2.new(1, 0.84),
	Vector2.new(0.92, 0.34),
	Vector2.new(1, -0.04),
	Vector2.new(0.72, 0.02),
	Vector2.new(0.58, -0.26),
	Vector2.new(0.4, -0.08),
	Vector2.new(0.36, -0.5),
	Vector2.new(0.52, -0.92),
	Vector2.new(0.2, -0.94),
	Vector2.new(0.12, -0.6),
	Vector2.new(0, -0.56),
}

-- Places on its outline, evenly spread, left and right by turns.
local function outline(count: number): { Vector2 }
	local whole = 0
	for i = 2, #MONSTER do
		whole += (MONSTER[i] - MONSTER[i - 1]).Magnitude
	end
	local pairsOf = count // 2
	local spots: { Vector2 } = {}
	for index = 1, pairsOf do
		local left = (index - 0.5) / pairsOf * whole
		for i = 2, #MONSTER do
			local from, to = MONSTER[i - 1], MONSTER[i]
			local long = (to - from).Magnitude
			if left <= long or i == #MONSTER then
				local at = from:Lerp(to, math.min(left / long, 1))
				table.insert(spots, at)
				table.insert(spots, Vector2.new(-at.X, at.Y))
				break
			end
			left -= long
		end
	end
	return spots
end

-- A wing is a wedge that lies flat, wide at the body and pointed outside.
local function wingAt(side: number): CFrame
	return CFrame.fromMatrix(V(side * 3.2, 0, 0), V(0, -side, 0), V(0, 0, 1), V(-side, 0, 0))
end
local WINGS = { wingAt(-1), wingAt(1) }

function Horror.gate(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local heart = V(0, 20, 30) -- of the giant pumpkin
	local sign = V(0, 100, 120) -- the monster out of bats
	local reach = 62
	local strikes = { 0.05, 0.11, 0.17 }
	local wakeAt, flyAt, shownAt, diveAt, burstAt = 0.44, 0.47, 0.63, 0.715, 0.775
	local random = Random.new()
	local tower = CFrame.new(-78, 0, 70) * CFrame.Angles(0, 0, 0.07)
	local dial = tower * CFrame.new(0, 84, -13.4)
	local clock: { Kit.Rig } = {}
	local wings: { Kit.Rig } = {} -- of the gate
	local graves: { { rig: Kit.Rig, home: CFrame } } = {}
	local faces: { { Part } } = {}
	local giant: { BasePart } = {}
	local giantFace: { Part } = {}
	local homes: { CFrame } = {}
	local ways: { Vector3 } = {}
	local bats: { BasePart } = {}
	local spots = outline(60)
	local eyes: Kit.Rig
	local core: Cosmos.Orb
	local lamp: PointLight

	local beats: { Director.Beat } = {
		beat(0.2, function()
			Score.play("clank", 0.9, 0.7)
			Score.play("crack", 0.7, 0.5)
		end),
		beat(wakeAt, function()
			light(giantFace, realm.glow)
			lamp.Brightness = 5
			Score.play("slam", 0.9, 0.7)
			Score.play("roar", 0.9, 0.6)
			Kit.flash(stage, realm.glow, 0.4)
			Kit.hit(stage, 1.6)
			Score.rise("riseHuge", (burstAt - wakeAt) * seconds)
		end),
		sound(flyAt + 0.01, "whip", 1, 1.2),
		sound(0.54, "whip", 0.8, 1.4),
		beat(shownAt, function()
			Score.play("roar", 1.2, 0.5)
			Kit.hit(stage, 1.2)
		end),
		beat(diveAt, function()
			Score.play("whip", 1.2, 0.8)
		end),
		beat(burstAt, function()
			Score.play("nova")
			Score.play("crack", 1.4, 0.6)
			Score.bed("choir")
			Cosmos.blast(stage, heart, realm, 320, 70)
			Cosmos.nebula(stage.folder, heart, V(240, 90, 240), realm.glow, realm.hot, 40)
			Kit.burst(stage, heart, 36, 170, function(i)
				local size = V(2 + i % 4, 2 + i % 3, 3 + i % 4)
				return size,
					if i % 4 == 0 then realm.glow else rgb(232, 112, 26),
					if i % 4 == 0 then nil else SMOOTH
			end)
		end),
	}
	for index, at in strikes do
		table.insert(
			beats,
			beat(at, function()
				Score.play("bell", 1.3, 0.42)
				Score.play("beat", 1.2 + index * 0.2, 0.8)
				Kit.hit(stage, 0.7 + index * 0.15)
			end)
		)
	end
	-- From the gate to the giant, left and right by turns.
	for index = 1, 8 do
		table.insert(
			beats,
			beat(0.255 + index * 0.02, function()
				light(faces[index], realm.glow)
				Score.play("pop", 0.9, 0.6 + index * 0.07)
				Score.play("beat", 0.6 + index * 0.1, 0.9 + index * 0.05)
				Kit.hit(stage, 0.3)
			end)
		)
	end
	for index, at in { 0.655, 0.69 } do
		table.insert(
			beats,
			beat(at, function()
				local side = if index == 1 then -1 else 1
				Bolt.draw(BASE * V(side * 90, 260, 170), BASE * V(side * 46, 0, 70), {
					width = 3,
					color = realm.pale,
					seconds = 0.4,
					branches = 4,
					halo = true,
				})
				Score.play("thunder", 1.2)
				Kit.flash(stage, realm.pale, 0.35)
				Kit.hit(stage, 1.5)
			end)
		)
	end
	table.sort(beats, function(a, b)
		return a.at < b.at
	end)

	local function buildGround()
		local ground = Kit.rig(stage.folder)
		-- An island that gets narrower below, every layer a bit crooked.
		for i = 0, 4 do
			local wide = 224 - i * 40
			local at = CFrame.new(i * 3 - 6, -4 - i * 11, 18)
				* CFrame.Angles(i * 0.02, 0, math.pi / 2 + i * 0.03)
			local tint = rgb(46, 52, 38):Lerp(rgb(38, 32, 34), math.min(i, 1))
			Kit.solid(ground, V(if i == 0 then 8 else 16, wide, wide), at, tint, SLATE, CYLINDER)
		end
		for i = 0, 7 do
			local at = CFrame.new(math.sin(i * 1.3) * 3, 0.2, -76 + i * 12)
				* CFrame.Angles(0, i * 0.7, 0)
			Kit.solid(ground, V(17, 1.2, 9), at, STONE:Lerp(BLACK, 0.3 + i % 3 * 0.1), COBBLE)
		end
		for side = -1, 1, 2 do
			-- Pillars of the gate with a fence beside them.
			local foot = CFrame.new(side * 20, 0, -62)
			Kit.solid(ground, V(7, 34, 7), foot * CFrame.new(0, 17, 0), STONE, COBBLE)
			Kit.solid(ground, V(10, 3, 10), foot * CFrame.new(0, 35, 0), STONE, COBBLE)
			light(
				Realm.carve(ground, foot * CFrame.new(0, 40.6, 0), 6.4, 5, realm.hot),
				rgb(255, 190, 60)
			)
			for i = 1, 6 do
				local bar = foot
					* CFrame.new(side * (2 + i * 5.4), 9, i * i * 0.5)
					* CFrame.Angles(0, 0, math.sin(i * 5) * 0.1)
				Kit.solid(ground, V(1.1, 19, 1.1), bar, IRON, SMOOTH)
				Kit.solid(
					ground,
					V(2, 2, 2),
					bar * CFrame.new(0, 10.4, 0) * CFrame.Angles(0.78, 0, 0.78),
					IRON,
					SMOOTH
				)
			end
			-- Dead trees behind everything.
			local at = CFrame.new(side * 92, 0, if side < 0 then 6 else 62)
			for i = 1, 4 do
				local thick = 10 - i * 1.8
				at *= CFrame.Angles(0, 0, side * (0.1 + i % 2 * 0.16))
				Kit.solid(ground, V(thick, 18, thick), at * CFrame.new(0, 8, 0), TIMBER, WOOD)
				at *= CFrame.new(0, 16, 0)
				for branch = -1, 1, 2 do
					local arm = at * CFrame.Angles(branch * 0.3, 0, branch * 1.05)
					Kit.solid(ground, V(2.6, 24, 2.6), arm * CFrame.new(0, 12, 0), TIMBER, WOOD)
				end
			end
		end
	end

	local function buildTower()
		local rig = Kit.rig(stage.folder)
		put(rig, tower)
		for i = 0, 3 do
			local lean = CFrame.new(0, 12 + i * 23, 0) * CFrame.Angles(0, i * 0.06, 0)
			local wide = 24 - i * 1.6 + (if i == 3 then 6 else 0)
			local tint = STONE:Lerp(BLACK, 0.35 + i % 2 * 0.12)
			Kit.solid(rig, V(wide, 24, wide), lean, tint, COBBLE)
			if i == 1 or i == 2 then
				local window = CFrame.new(0, 12 + i * 23, -wide / 2)
				Kit.attach(rig, V(4, 10, 2), window, realm.hot)
			end
		end
		local face = CFrame.new(0, 84, -12) * CFrame.Angles(0, math.pi / 2, 0)
		Kit.solid(rig, V(2.4, 27, 27), face, TIMBER, WOOD, CYLINDER)
		Kit.attach(rig, V(3, 23, 23), face, rgb(255, 214, 120)).Shape = CYLINDER
		for i = 1, 12 do
			local tick = CFrame.new(0, 84, -13.6)
				* CFrame.Angles(0, 0, i / 12 * TAU)
				* CFrame.new(0, 9.6, 0)
			Kit.solid(rig, V(1, if i % 3 == 0 then 3.4 else 1.8, 0.8), tick, BLACK)
		end
		roof(rig, CFrame.new(0, 93, 0), V(38, 44, 36), rgb(44, 40, 52))
		for index, size in { V(2.2, 10.5, 0.8), V(3, 7, 0.8) } do
			local hand = Kit.rig(stage.folder)
			Kit.solid(hand, size, CFrame.new(0, size.Y / 2 - 1, -index * 0.5), BLACK)
			clock[index] = hand
		end
	end

	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.7)
			stage.glow = 0.75
			moonOf(stage.folder, V(0, 175, 330), 145)
			buildGround()
			buildTower()
			for index = 1, 2 do
				local side = index * 2 - 3
				local rig = Kit.rig(stage.folder)
				for i = 0, 5 do
					local tall = 24 + i * 1.6
					local x = -side * (0.8 + i * 3)
					Kit.solid(rig, V(1, tall, 1), CFrame.new(x, tall / 2 + 1, 0), IRON)
					local tip = CFrame.new(x, tall + 1.6, 0) * CFrame.Angles(0, 0, 0.78)
					Kit.attach(rig, V(1.8, 1.8, 1.2), tip, realm.hot)
				end
				for _, y in { 5, 19 } do
					Kit.solid(rig, V(16, 1.4, 1.4), CFrame.new(-side * 8.2, y, 0), IRON)
				end
				wings[index] = rig
			end
			for i = 1, 12 do
				local side = if i % 2 == 0 then 1 else -1
				local rig = Kit.rig(stage.folder)
				local wide = random:NextNumber(8, 12)
				local tint = STONE:Lerp(BLACK, random:NextNumber(0.05, 0.35))
				Kit.solid(rig, V(wide, wide, 3), CFrame.new(0, wide / 2, 0), tint, SLATE)
				local top = CFrame.new(0, wide, 0) * CFrame.Angles(0, math.pi / 2, 0)
				Kit.solid(rig, V(3, wide, wide), top, tint, SLATE, CYLINDER)
				Kit.solid(rig, V(wide * 0.6, 1, 0.8), CFrame.new(0, wide, -1.4), NIGHT)
				Kit.solid(rig, V(wide * 0.4, 1, 0.8), CFrame.new(0, wide * 0.78, -1.4), NIGHT)
				local spot = V(side * (52 + i * 17 % 38), 0, -34 + i * 23 % 96)
				local turn =
					CFrame.Angles(0, random:NextNumber(-0.4, 0.4), random:NextNumber(-0.16, 0.16))
				graves[i] = { rig = rig, home = CFrame.new(spot) * turn }
			end
			for i = 0, 7 do
				local row = i // 2
				local side = if i % 2 == 0 then -1 else 1
				local radius = 6.5 + row * 1.6
				local rig = Kit.rig(stage.folder)
				local at = V(side * (15 + row * 11), radius * 0.62, -24 + row * 19)
				put(rig, CFrame.new(at) * CFrame.Angles(0, side * 0.25, side * 0.08))
				faces[i + 1] = Realm.carve(rig, CFrame.identity, radius, 5, UNLIT)
			end
			for i, piece in Realm.pumpkin(28, 10) do
				local part = Kit.part(stage.folder, piece.size, UNLIT)
				if piece.shape then
					part.Shape = piece.shape
				end
				if piece.face then
					table.insert(giantFace, part)
				else
					part.Material, part.Color = SMOOTH, piece.color
				end
				giant[i] = part
				homes[i] = CFrame.new(heart) * piece.at
				ways[i] = (piece.at.Position + V(0, 6, 0)).Unit * random:NextNumber(0.7, 1.3)
			end
			for i = 1, #spots do
				bats[i * 3 - 2] = Kit.part(stage.folder, V(1.7, 1.7, 4), BLACK)
				for side = 1, 2 do
					local wing = Kit.part(stage.folder, V(0.5, 4.6, 6.4), BLACK)
					wing.Shape = WEDGE
					bats[i * 3 - 2 + side] = wing
				end
			end
			for _, part in bats do
				part.Material = SMOOTH
				part.Color = rgb(14, 10, 16)
			end
			eyes = Kit.rig(stage.folder)
			for _, side in { -1, 1 } do
				local lean = CFrame.new(side * 10, 0, 0) * CFrame.Angles(0, 0, side * 0.45)
				Kit.attach(eyes, V(12, 5.4, 2), lean, realm.glow)
				Kit.attach(eyes, V(6, 2.8, 2.6), lean, realm.pale)
			end
			put(eyes, CFrame.new(AWAY))
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			local fog = realm.glow:Lerp(rgb(110, 130, 110), 0.7)
			Cosmos.nebula(stage.folder, V(0, 4, 20), V(200, 8, 150), fog, realm.ground, 26, 46)
			Kit.lamp(stage.folder, V(0, 60, -70), rgb(255, 190, 120), 60, 4)
			Kit.lamp(stage.folder, V(-80, 90, 20), rgb(255, 180, 100), 60, 4)
			lamp = Kit.lamp(stage.folder, heart + V(0, 6, -40), realm.glow, 60, 1)
		end,
		shots = {
			shot(0, V(-84, 84, 58), 58, -0.3, -20, 60, nil, -0.06),
			shot(0.18, V(-84, 80, 58), 112, 0.2, -34, 62, "flow"),
			shot(0.245, V(0, 16, -10), 130, 0.18, 4, 62, "brake"),
			shot(0.42, V(0, 21, 30), 84, 0, 0, 62),
			shot(0.47, V(0, 21, 30), 66, 0, -6, 56, "brake"),
			shot(0.6, sign, 176, 0.06, -66, 64),
			shot(0.71, V(0, 92, 120), 162, -0.1, -58, 56, "flow", 0.05),
			shot(burstAt, heart, 72, 0, -4, 46, "rush"),
			shot(0.85, V(0, 32, 30), 220, -0.4, 50, 70, "brake"),
			shot(1, V(0, 34, 30), 4, -1.6, 0, 106, "rush", 0.7),
		},
		beats = beats,
		step = function(share, time)
			-- The long hand jumps to twelve with every stroke.
			local struck = 0
			local quake = 0
			for index, at in strikes do
				if share >= at then
					struck = index
				end
				quake += smooth(at, at + 0.004, share) * math.exp(
					-9 * math.max(share - at, 0) * seconds / 4
				)
			end
			put(clock[1], dial * CFrame.Angles(0, 0, (3 - struck) * 0.16))
			put(clock[2], dial * CFrame.Angles(0, 0, 0.02))
			local open = Kit.overshoot((share - 0.2) / 0.1) * 1.75
			for index, rig in wings do
				local side = index * 2 - 3
				local swing = if share < 0.2 then math.sin(time * 34) * quake * 0.03 else open
				put(rig, CFrame.new(side * 17, 0, -62) * CFrame.Angles(0, side * swing, 0))
			end
			-- The graves rattle, stronger and stronger, then something lifts them.
			local rattle = quake * 0.5 + smooth(0.2, wakeAt, share) * 0.6
			local gone = math.max(share - burstAt, 0) * seconds
			local out = 1 - math.exp(-1.7 * gone)
			for i, grave in graves do
				local shake = CFrame.Angles(
					math.sin(time * 27 + i * 2) * rattle * 0.09,
					0,
					math.sin(time * 31 + i) * rattle * 0.13
				)
				local hop = math.abs(math.sin(time * 9 + i * 1.7)) * rattle * 2.4
				local flung = V(grave.home.X, 60 + i * 7, grave.home.Z - 30) * out * 1.2
				put(
					grave.rig,
					CFrame.new(flung + V(0, hop - 0.6, 0))
						* grave.home
						* shake
						* CFrame.Angles(gone * (i % 3 - 1), 0, gone * (i % 2 - 0.5) * 2)
				)
			end

			-- The giant swells while the monster is inside, then it is in pieces.
			local places: { CFrame } = {}
			local swell = smooth(diveAt, burstAt, share)
			local throb = 1
				+ smooth(wakeAt, wakeAt + 0.01, share) * math.max(math.sin(time * 9), 0) ^ 4 * 0.03
				+ swell * 0.16
			local tremor = CFrame.new(
				math.sin(time * 47) * (0.2 + swell * 1.2),
				math.abs(math.sin(time * 39)) * swell * 1.4,
				0
			)
			for i, home in homes do
				local offset = (home.Position - heart) * throb
				local flung = ways[i] * out * 190 - V(0, 22, 0) * gone * gone * 0.4
				local spin = CFrame.Angles(gone * (i % 3 - 1) * 2, gone * (i % 4 - 1.5), 0)
				places[i] = BASE
					* tremor
					* CFrame.new(heart + offset + flung)
					* home.Rotation
					* spin
			end
			Workspace:BulkMoveTo(giant, places, Enum.BulkMoveMode.FireCFrameChanged)

			-- Bats pour out of its mouth, draw the monster on the moon and rush back into it.
			local flock: { CFrame } = {}
			local mouth = heart - V(0, 6, 34)
			local dive = math.clamp((share - diveAt) / (burstAt - diveAt - 0.004), 0, 1) ^ 2
			local grow = 1
				+ smooth(shownAt - 0.01, shownAt + 0.02, share) * 0.12
				+ math.sin(time * 5) * 0.02
			for i, spot in spots do
				local place: CFrame
				if share < flyAt then
					place = CFrame.new(AWAY)
				elseif gone > 0 then
					local turn = time * 2.6 + i * 2.4
					local far = 34 + i % 5 * 11 + out * 40
					local high = math.sin(time * 3 + i) * 12 + (i % 7 - 3) * 8
					place = CFrame.new(
						heart + V(math.cos(turn) * far, 14 + high, math.sin(turn) * far)
					) * CFrame.Angles(0, -turn + math.pi, 0)
				else
					local leave = flyAt + i / #spots * 0.05
					local way = smooth(leave, leave + 0.1, share)
					local goal = sign + V(spot.X, spot.Y, 0) * reach * grow
					local swirl = math.sin(way * math.pi) * 34
					local turn = i * 2.4 + way * 7
					local at = mouth:Lerp(goal, way)
						+ V(math.cos(turn), math.sin(turn), 0) * swirl
						+ V(math.sin(time * 7 + i * 3), math.cos(time * 6 + i * 5), 0) * 1.2
					place = CFrame.new(at:Lerp(heart, dive))
						* CFrame.Angles(-1.05, 0, math.sin(time * 4 + i) * 0.25)
				end
				local flap = math.sin(time * 19 + i * 1.3) * 0.7
				local body = BASE * place
				flock[i * 3 - 2] = body
				for side = 1, 2 do
					flock[i * 3 - 2 + side] = body
						* CFrame.Angles(0, 0, (side * 2 - 3) * flap)
						* WINGS[side]
				end
			end
			Workspace:BulkMoveTo(bats, flock, Enum.BulkMoveMode.FireCFrameChanged)
			local seen = share > shownAt - 0.02 and share < diveAt + 0.01
			put(eyes, CFrame.new(if seen then sign + V(0, 0.46 * reach * grow, -3) else AWAY))

			core.step(
				V(0, 34, 30),
				if gone > 0 then 13 + out * 8 + smooth(0.88, 1, share) * 22 else 0
			)
			if gone > 0 then
				light(giantFace, realm.pale)
			end
			stage.tremble = if gone > 0
				then math.exp(-1.5 * gone)
				else quake * 0.4 + smooth(0.24, wakeAt, share) * 0.2 + swell * 0.8
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- One lamp after the other goes out, and a melody comes closer. Then a sack lies in the street.

local MELODY = { 0, 3, 7, 6, 3, 8, 7, -1 } -- half tones

function Horror.whistler(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local rows = 6
	local darkAt, landAt, tearAt = 0.47, 0.575, 0.775
	local middle = V(0, 19, 40) -- of the sack
	local top = V(0, 80, 14) -- where the creature leaps to
	local radius = 19
	local random = Random.new()
	local lamps: { { heads: { Part }, halo: PointLight? } } = {}
	local windows: { { Part } } = {}
	local moon: Cosmos.Orb
	local craters: Kit.Rig
	local man: Kit.Rig
	local eyes: { { rig: Kit.Rig, at: Vector3, opens: number } } = {}
	local sack: Cosmos.Globe
	local neck: Kit.Rig
	local inside: Cosmos.Orb
	local core: Cosmos.Orb
	local look: Kit.Rig
	local tail: Part
	local lit = rgb(255, 176, 70)

	local function noteAt(index: number): number
		return 0.09 + index * 0.044
	end
	-- Row 1 is next to the camera and the last one to go out.
	local function rowOut(row: number): number
		return noteAt((rows - row) + 2) + 0.012
	end
	local function leapAt(share: number): Vector3
		local t = math.clamp((share - tearAt) / 0.075, 0, 1)
		local up = 1 - (1 - t) ^ 2
		return middle:Lerp(top, t) + V(0, (up - t) * 90, 0)
	end

	local beats: { Director.Beat } = {
		beat(0.05, function()
			Score.play("clank", 0.35, 0.6)
		end),
		beat(darkAt, function()
			-- The moon was the last light.
			Score.hush(0.25)
			Score.play("drop", 1, 0.8)
			moon.fade(1)
			Kit.fade(craters, 1)
			Kit.hit(stage, 0.6)
		end),
		sound(0.505, "beat", 1.4, 0.7),
		sound(0.53, "beat", 1.6, 0.7),
		beat(landAt, function()
			Score.play("slam", 1.2, 0.6)
			Score.play("launch", 0.5, 0.7)
			Score.bed("lab")
			Kit.hit(stage, 2)
			Kit.wave(stage, V(0, 2, 40), realm.glow, 130, 0.6)
			Kit.burst(stage, V(0, 3, 40), 26, 80, function(i)
				return V(2, 1.4, 2.4) * (0.6 + i % 3 * 0.4), STONE:Lerp(BLACK, 0.3), COBBLE
			end)
			Score.rise("riseHuge", (tearAt - landAt) * seconds)
		end),
		sound(0.62, "hit", 0.6, 1.3),
		sound(0.665, "hit", 0.8, 1.1),
		beat(0.7, function()
			Score.play("roar", 0.9, 0.7)
			Kit.hit(stage, 0.9)
		end),
		sound(0.735, "crack", 1, 0.7),
		beat(tearAt, function()
			Score.play("nova")
			Score.play("roar", 1, 0.85)
			Score.bed("choir")
			Cosmos.blast(stage, middle, realm, 300, 66)
			Cosmos.nebula(stage.folder, middle, V(220, 90, 220), realm.glow, realm.hot, 36)
			for _, item in tail:GetChildren() do
				if item:IsA("ParticleEmitter") then
					item.Enabled = true
				end
			end
			for _, row in lamps do
				light(row.heads, realm.glow)
				if row.halo then
					row.halo.Color, row.halo.Enabled = realm.glow, true
				end
			end
			for _, panes in windows do
				light(panes, realm.glow)
			end
		end),
		beat(0.86, function()
			Score.play("lava", 0.8, 1.2)
		end),
	}
	for index, tone in MELODY do
		-- Quiet at first, far away; the last note is right behind you.
		table.insert(
			beats,
			beat(noteAt(index), function()
				local speed = 2 ^ (tone / 12)
				local near = index / #MELODY
				Score.play("bell", 0.3 + near * 0.8, 1.5 * speed)
				Score.play("beat", 0.5 + near * 0.9, 0.8)
			end)
		)
	end
	for row = 1, rows do
		table.insert(
			beats,
			beat(rowOut(row), function()
				local entry = lamps[row]
				light(entry.heads, NIGHT)
				if entry.halo then
					entry.halo.Enabled = false
				end
				if windows[row] then
					light(windows[row], NIGHT)
				end
				Score.play("pop", 0.6 + (rows - row) * 0.1, 0.5)
				Score.play("glass", 0.15 + (rows - row) * 0.06, 0.8)
			end)
		)
	end
	table.sort(beats, function(a, b)
		return a.at < b.at
	end)

	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.72)
			stage.glow = 0.8
			moon, craters = moonOf(stage.folder, V(0, 130, 430), 118)
			local street = Kit.rig(stage.folder)
			for i = 0, 9 do
				local at = CFrame.new(math.sin(i * 2) * 1.5, -3 - i % 2 * 0.3, -40 + i * 30)
					* CFrame.Angles(0, math.sin(i * 3) * 0.04, math.sin(i * 5) * 0.015)
				local tint = rgb(52, 54, 58):Lerp(BLACK, i % 3 * 0.1)
				Kit.solid(street, V(56, 6, 31), at, tint, COBBLE)
				for _, side in { -1, 1 } do
					local grass = at * CFrame.new(side * 56, -1, 0)
					Kit.solid(street, V(60, 5, 31), grass, rgb(36, 42, 30), SLATE)
				end
			end
			for row = 1, rows do
				local heads: { Part } = {}
				local z = -12 + row * 34
				for _, side in { -1, 1 } do
					local foot = CFrame.new(side * 25, 0, z)
						* CFrame.Angles(0, 0, side * (0.03 + row % 3 * 0.04))
					Kit.solid(street, V(2, 30, 2), foot * CFrame.new(0, 15, 0), IRON)
					Kit.solid(street, V(5, 3, 5), foot * CFrame.new(0, 1.5, 0), IRON)
					Kit.solid(street, V(9, 1.8, 1.8), foot * CFrame.new(-side * 4, 29, 0), IRON)
					local head = foot * CFrame.new(-side * 8, 25.4, 0)
					table.insert(heads, Kit.attach(street, V(4, 5.6, 4), head, lit))
					roof(street, head * CFrame.new(0, 2.8, 0), V(6.4, 3.4, 6.4), IRON)
				end
				local halo: PointLight? = nil
				if row <= 4 then
					halo = Kit.lamp(stage.folder, V(0, 24, z - 4), lit, 56, 3)
				end
				lamps[row] = { heads = heads, halo = halo }
				if row >= 2 then
					local panes: { Part } = {}
					for _, side in { -1, 1 } do
						local house = Kit.rig(stage.folder)
						local at = CFrame.new(side * 58, -1, z + 6)
							* CFrame.Angles(0, side * 0.9, 0)
						realm.build(house, at, random:NextNumber(46, 66), random)
						for _, part in house.parts do
							if part.Material == Enum.Material.Neon then
								table.insert(panes, part)
							end
						end
					end
					windows[row] = panes
				end
			end
			-- Long coat, a hat with a wide brim, and never a face.
			man = Kit.rig(stage.folder)
			for i = 0, 3 do
				local wide = 13 - i * 1.7
				local at = CFrame.new(0, 4 + i * 7.4, 0) * CFrame.Angles(0, 0, (i % 2 - 0.5) * 0.06)
				Kit.solid(man, V(wide, 8, wide * 0.6), at, NIGHT)
			end
			for _, side in { -1, 1 } do
				local arm = CFrame.new(side * 6.4, 20, -1) * CFrame.Angles(0, 0, side * 0.3)
				Kit.solid(man, V(2.6, 17, 2.6), arm, NIGHT)
				local eye = CFrame.new(side * 1.7, 34, -3) * CFrame.Angles(0, 0, side * 0.35)
				Kit.attach(man, V(2.3, 1, 0.8), eye, realm.glow)
			end
			Kit.solid(man, V(6, 7, 5.4), CFrame.new(0, 34, 0), NIGHT)
			local brim = CFrame.new(0, 37.6, 0) * CFrame.Angles(0.08, 0, math.pi / 2 + 0.1)
			Kit.solid(man, V(1.2, 17, 17), brim, NIGHT, SMOOTH, CYLINDER)
			Kit.solid(man, V(8, 8, 8), CFrame.new(0.4, 41.6, 0) * CFrame.Angles(0, 0, 0.12), NIGHT)
			Kit.attach(man, V(8.4, 1.4, 8.4), CFrame.new(0.2, 39.2, 0), realm.hot)

			for i = 1, 14 do
				local rig = Kit.rig(stage.folder)
				local size = 2.2 + i % 4 * 0.9
				local tint = if i % 4 == 0 then realm.hot else realm.glow
				for _, side in { -1, 1 } do
					local lean = CFrame.new(side * size * 1.2, 0, 0)
						* CFrame.Angles(0, 0, side * (0.2 + i % 3 * 0.18))
					Kit.attach(rig, V(size * 1.7, size, 0.6), lean, tint)
				end
				local turn = (i - 7.5) / 14 * 2.5
				local at = V(
					math.sin(turn) * (30 + i * 7 % 15),
					8 + i * 13 % 42,
					26 + math.cos(turn) * (50 + i * 29 % 60)
				)
				-- The nearest ones open last.
				local opens = 0.3 + (i * 5 % 14) / 14 * 0.19
				eyes[i] = { rig = rig, at = at, opens = opens }
			end

			local cloth = rgb(150, 112, 70)
			sack = Cosmos.globe(stage.folder, radius, 72, function(part, index)
				part.Material = Enum.Material.Fabric
				part.Color = if index % 11 == 0
					then rgb(196, 84, 30)
					elseif index % 13 == 0 then rgb(86, 110, 60)
					else cloth:Lerp(BLACK, index % 4 * 0.09)
			end)
			neck = Kit.rig(stage.folder)
			for i = 1, 7 do
				local turn = CFrame.Angles(0, i / 7 * TAU, 0)
				local low = turn * CFrame.new(0, 2, -5) * CFrame.Angles(0.5, 0, 0)
				Kit.solid(neck, V(6, 9, 2.4), low, cloth, Enum.Material.Fabric)
				local high = turn * CFrame.new(0, 11, -6.4) * CFrame.Angles(-0.6, 0, 0)
				local tint = cloth:Lerp(BLACK, i % 2 * 0.2)
				Kit.solid(neck, V(6.4, 9, 1.8), high, tint, Enum.Material.Fabric)
			end
			Kit.ring(neck, CFrame.new(0, 6.6, 0), 4.6, 2.2, { realm.hot, realm.glow }, 12)
			inside = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			tail = Cosmos.tail(stage.folder, Kit.FIRE, realm.pale, realm.glow, 24, 80)
			for _, item in tail:GetChildren() do
				if item:IsA("ParticleEmitter") then
					item.Enabled = false
				end
			end
			-- Eyes and claws of what leaps out, black in front of its own fire.
			look = Kit.rig(stage.folder)
			for _, side in { -1, 1 } do
				local lean = CFrame.new(side * 6, 3, -13) * CFrame.Angles(0, 0, side * 0.5)
				Kit.solid(look, V(9, 5, 2), lean, BLACK)
				local horn = CFrame.new(side * 9, 15, 0) * CFrame.Angles(0, 0, -side * 0.5)
				Kit.solid(look, V(4, 15, 4), horn, NIGHT)
				for i = 1, 3 do
					local claw = CFrame.new(side * (13 + i * 3), -6 + i * 3, -9)
						* CFrame.Angles(0.5, 0, -side * 0.7)
					Kit.solid(look, V(2, 13, 2), claw, NIGHT)
				end
			end
			for i = -2, 2 do
				local tooth = CFrame.new(i * 3.4, -5.6 + math.abs(i) * 0.9, -13)
					* CFrame.Angles(0, 0, 0.78)
				Kit.solid(look, V(3, 3, 2), tooth, BLACK)
			end
			Kit.lamp(stage.folder, V(0, 50, -40), rgb(170, 200, 160), 60, 1)
			local fog = realm.glow:Lerp(rgb(100, 116, 104), 0.75)
			Cosmos.nebula(stage.folder, V(0, 4, 90), V(130, 8, 230), fog, NIGHT, 26, 42)
		end,
		shots = {
			shot(0, V(0, 30, 90), 176, 0.32, 44, 62),
			shot(0.2, V(0, 24, 60), 116, 0.06, 4, 58),
			shot(0.42, V(0, 25, 34), 74, -0.08, 0, 50, "flow", 0.05),
			shot(0.555, V(0, 26, 34), 80, 0.1, -4, 54, "flow", -0.05),
			shot(0.6, V(0, 22, 40), 118, 0, 8, 62, "brake", 0),
			shot(0.76, V(0, 21, 40), 66, -0.12, -2, 46),
			shot(0.86, V(0, 58, 24), 190, -0.45, 6, 72, "brake"),
			shot(1, top, 4, -1.7, 0, 106, "rush", 0.7),
		},
		beats = beats,
		step = function(share, time)
			-- He is never seen walking: with every note he just stands closer.
			local step = 0
			for index = 1, #MELODY do
				if share >= noteAt(index) then
					step = index
				end
			end
			local z = mix(232, 46, (step - 1) / (#MELODY - 1))
			local shown = step > 0 and share < darkAt + 0.012
			local sway = CFrame.Angles(0, 0, math.sin(time * 2.2) * 0.04)
			put(man, if shown then CFrame.new(0, 0, z) * sway else CFrame.new(AWAY))

			-- Eyes open all around and blink; they flinch when the sack comes down.
			for i, pair in eyes do
				local open = smooth(pair.opens, pair.opens + 0.02, share)
					* (1 - smooth(landAt - 0.004, landAt, share) * (1 - smooth(0.6, 0.63, share)))
					* (1 - smooth(tearAt, tearAt + 0.02, share))
				local blink = if (time * 0.7 + i * 0.37) % 1 < 0.07 then 0.1 else 1
				put(pair.rig, if open > 0.02 then CFrame.new(pair.at) else CFrame.new(AWAY))
				for _, part in pair.rig.parts do
					local size = part.Size
					part.Size = V(size.X, math.max(size.X / 1.7 * open * blink, 0.1), size.Z)
				end
			end

			-- The sack falls, lies there, and something pushes from inside.
			local gone = math.max(share - tearAt, 0) * seconds
			local out = 1 - math.exp(-1.8 * gone)
			local fall = math.clamp((share - 0.545) / (landAt - 0.545), 0, 1)
			local since = math.max(share - landAt, 0) * seconds
			local rage = smooth(0.6, tearAt, share)
			local at = middle + V(0, 260 * (1 - fall ^ 2), 0)
			if share < 0.545 then
				at = AWAY
			elseif share >= landAt and gone <= 0 then
				at += V(
					math.sin(time * 13) * rage * 2.4,
					math.abs(math.sin(since * 9)) * math.exp(-3 * since) * 7
						+ math.abs(math.sin(time * 10)) * rage * 3,
					0
				)
			end
			local twist = CFrame.Angles(0, 0, math.sin(time * 11) * rage * 0.13)
			sack.step(at, twist, function(index, way)
				if gone > 0 then
					return out * (50 + index % 6 * 24)
				end
				local push = math.noise(way.X * 1.6 + time * 1.7, way.Y * 1.6, way.Z * 1.6 + time)
				return math.max(push, 0) * rage * 17
			end)
			local flung = V(30, 150, 40) * out
			put(
				neck,
				CFrame.new(at + flung)
					* twist
					* CFrame.new(0, radius * 0.88, 0)
					* CFrame.Angles(gone * 3, 0, gone * 2)
			)
			inside.step(at, if gone > 0 or share < landAt then 0 else radius * (0.5 + rage * 0.4))

			-- Out it comes, in green fire, and hangs above the street.
			local spot = leapAt(share)
			core.step(
				spot,
				if gone > 0
					then 11 + smooth(tearAt, 0.85, share) * 6 + smooth(0.9, 1, share) * 22
					else 0
			)
			tail.CFrame = BASE * CFrame.new(spot)
			local eye = stage.eye or V(0, 40, -120)
			local ahead = V(eye.X - spot.X, 0, eye.Z - spot.Z)
			if gone > 0 and share < 0.95 and ahead.Magnitude > 1 then
				local wild = CFrame.Angles(math.sin(time * 6) * 0.1, 0, math.sin(time * 9) * 0.14)
				put(look, CFrame.lookAt(spot, spot + ahead) * wild * CFrame.new(0, 0, -5))
			else
				put(look, CFrame.new(AWAY))
			end
			stage.tremble = if gone > 0
				then math.exp(-1.4 * gone)
				else rage * 0.6 + smooth(0.545, landAt, share) * (1 - smooth(
					landAt,
					0.61,
					share
				)) * 0.6
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Horror
