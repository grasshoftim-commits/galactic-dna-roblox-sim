--!strict
-- Two stories from the time of the dinosaurs: the asteroid that ended it, and an egg as large as a
-- moon that hatches.

local Workspace = game:GetService("Workspace")

local Show = script.Parent.Parent
local Cosmos = require(Show.Cosmos)
local Director = require(Show.Director)
local Kit = require(Show.Kit)
local Realm = require(Show.Realm)
local Score = require(Show.Score)
local Tale = require(Show.Tale)

type Story = Director.Story

local V = Vector3.new
local ZERO = Vector3.zero
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local smooth = Kit.smooth
local beat, sound, shot, put = Tale.beat, Tale.sound, Tale.shot, Tale.put
local SLATE, LAVA, GRASS = Enum.Material.Slate, Enum.Material.CrackedLava, Enum.Material.Grass

local ROCK = Color3.fromRGB(70, 54, 50)
local FERN = Color3.fromRGB(84, 150, 60)
local EMBER = Color3.fromRGB(255, 110, 30)
local SHELL = Color3.fromRGB(236, 222, 190)

local Dino = {}

---------------------------------------------------------------------------
-- Riding on the asteroid until it hits; a wall of fire runs around the world.

function Dino.impact(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 70
	local from, spot = V(-300, 260, -520), V(-20, 44, -52)
	local world: Cosmos.Globe
	local heart: Cosmos.Orb
	local asteroid: Cosmos.Globe
	local glow: Cosmos.Orb
	local tail: Part
	local moon: Cosmos.Globe
	local shocks: { Cosmos.Shock } = {}
	local hitAt = 0.56
	local burnt: { boolean } = {}
	local moonAt = from:Lerp(spot, 0.42)
	local function rockAt(share: number): Vector3
		return from:Lerp(spot, math.clamp(share / hitAt, 0, 1) ^ 1.7)
	end
	return {
		seconds = seconds,
		bed = "space",
		focus = function(time)
			local share = time / seconds
			return (rockAt(share)):Lerp(ZERO, smooth(hitAt - 0.02, hitAt + 0.05, share))
		end,
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.84)
			stage.glow = 0.8
			world = Cosmos.globe(stage.folder, radius, 130, function(part, index)
				part.Material = GRASS
				part.Color = if index % 3 == 0
					then Color3.fromRGB(50, 120, 190)
					else FERN:Lerp(BLACK, index % 4 * 0.1)
			end)
			heart = Cosmos.orb(stage.folder, realm.pale, EMBER)
			asteroid = Cosmos.globe(stage.folder, 15, 40, function(part, index)
				local hot = index % 4 == 0
				part.Material = if hot then LAVA else SLATE
				part.Color = if hot then EMBER else ROCK:Lerp(BLACK, index % 3 * 0.15)
			end)
			glow = Cosmos.orb(stage.folder, realm.pale, EMBER)
			moon = Cosmos.globe(stage.folder, 13, 30, function(part)
				part.Color = Color3.fromRGB(150, 150, 160)
			end)
			tail = Cosmos.tail(stage.folder, Kit.FIRE, realm.pale, EMBER, 30, 80)
			local face = CFrame.lookAt(spot, spot * 2) * CFrame.Angles(math.pi / 2, 0, 0)
			for i = 1, 3 do
				shocks[i] =
					Cosmos.shock(stage.folder, face, 190 + i * 90, seconds * 0.3, realm.glow)
				shocks[i].step(0)
			end
			Kit.lamp(stage.folder, V(0, 80, -110), realm.pale, 60, 5)
			Score.rise("riseMagma", hitAt * seconds)
		end,
		shots = {
			shot(0, ZERO, 60, 1.6, 10, 64),
			shot(0.2, ZERO, 54, 2.6, 18, 66),
			shot(0.42, ZERO, 60, 3.6, 24, 76, "soft", 0.1),
			shot(0.55, ZERO, 34, 3.7, 16, 96, "rush"),
			shot(0.62, ZERO, 330, 0.2, 100, 70, "brake", 0),
			shot(0.84, ZERO, 240, -0.4, 50, 60),
			shot(1, ZERO, 5, -1.4, 0, 106, "rush", 0.8),
		},
		beats = {
			beat(0.355, function()
				Score.play("crack", 1.2)
				Score.play("hit")
				Cosmos.blast(stage, moonAt, realm, 90, 30)
			end),
			sound(0.45, "roar", 1, 0.7),
			beat(hitAt - 0.02, function()
				Score.hush(0.05)
			end),
			beat(hitAt, function()
				Score.play("nova")
				Score.play("lava", 1.3)
				Score.bed("choir")
				Cosmos.blast(stage, spot, realm, 380, 76)
				Cosmos.nebula(stage.folder, spot, V(220, 160, 220), EMBER, ROCK, 40)
			end),
			sound(0.72, "lava", 1.4, 0.8),
			sound(0.86, "crack", 1.3, 0.6),
		},
		step = function(share, time)
			local at = rockAt(share)
			local hit = math.max(share - hitAt, 0) * seconds
			asteroid.step(at, CFrame.Angles(time * 1.6, time, 0), function(index)
				return if hit > 0 then hit * 200 else (index % 3) * 1.4
			end)
			glow.step(at, if hit > 0 then 0 else 12.5)
			tail.CFrame = BASE * CFrame.new(if hit > 0 then V(0, 3000, 0) else at)
			local moonGone = math.max(share - 0.355, 0) * seconds
			moon.step(moonAt, CFrame.identity, function(index)
				return moonGone * (40 + index % 5 * 30)
			end)
			-- The fire runs from the place of the impact to the other side.
			local front = smooth(hitAt, 0.86, share) * 2.2
			local way = spot.Unit
			local split = smooth(0.84, 1, share)
			world.step(ZERO, CFrame.identity, function(index, out)
				local far = 1 - out:Dot(way)
				if far < front and not burnt[index] and hit > 0 then
					burnt[index] = true
					local part = world.parts[index]
					part.Material = if index % 2 == 0 then LAVA else SLATE
					part.Color = if index % 2 == 0 then EMBER else ROCK
				end
				local edge = math.max(0.25 - math.abs(far - front), 0) * (if hit > 0 then 50 else 0)
				local crater = if hit > 0 and far < 0.12 then -16 else 0
				return edge + crater + split * (12 + index % 5 * 10)
			end)
			heart.step(ZERO, radius * 0.84 + split * 10)
			for i, shock in shocks do
				shock.step(math.max(hit - (i - 1) * 0.16, 0))
			end
			stage.tremble = if hit > 0
				then math.exp(-1.2 * hit) + split
				else smooth(0.2, hitAt, share) * 0.6
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 170, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- It beats inside the shell, cracks run over it, and the light of a whole galaxy comes out.

function Dino.egg(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 30
	local plates: { BasePart } = {}
	local outs: { Vector3 } = {}
	local count = 120
	local light: Cosmos.Orb
	local nest: { Kit.Rig } = {}
	local galaxy: Kit.Rig
	local claws: { Kit.Rig } = {}
	local hatchAt = 0.68
	local knocks = { 0.16, 0.28, 0.38, 0.46, 0.53, 0.59 }
	local beats = {
		beat(0.64, function()
			Score.hush(0.06)
		end),
		beat(hatchAt, function()
			Score.play("nova")
			Score.play("roar", 1.7, 0.6)
			Score.bed("choir")
			Cosmos.blast(stage, ZERO, realm, 330, 70)
		end),
	}
	for index, at in knocks do
		table.insert(
			beats,
			index,
			beat(at, function()
				Score.play("crack", 0.8 + index * 0.12, 1.2 - index * 0.06)
				Score.play("beat", 0.8 + index * 0.15)
				Kit.hit(stage, 0.4 + index * 0.12)
			end)
		)
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.84)
			stage.glow = 0.9
			light = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			outs = Cosmos.spread(count)
			local wide = radius * math.sqrt(4 * math.pi / count) * 1.24
			for i in outs do
				local part = Kit.part(stage.folder, V(wide, wide * 1.2, 2.6), SHELL)
				local spotted = i % 5 == 0 or i % 7 == 0
				part.Material = Enum.Material.SmoothPlastic
				part.Color = if spotted then FERN else SHELL:Lerp(BLACK, i % 3 * 0.04)
				plates[i] = part
			end
			-- A nest out of broken moons.
			for ring = 1, 3 do
				local rig = Kit.rig(stage.folder)
				for i = 1, 16 do
					local angle = i / 16 * TAU + ring
					local at = V(math.cos(angle), 0, math.sin(angle)) * (34 + ring * 9)
					local turn = CFrame.Angles(i, i * 2, i * 3)
					Kit.solid(rig, V(13, 9, 11), CFrame.new(at) * turn, ROCK, SLATE)
				end
				nest[ring] = rig
			end
			for i = 1, 6 do
				local rig = Kit.rig(stage.folder)
				for joint = 1, 4 do
					local at = CFrame.new(0, joint * joint * -0.9, -joint * 6)
						* CFrame.Angles(-joint * 0.24, 0, 0)
					local size = V(7 - joint * 1.4, 6 - joint, 7.5)
					Kit.solid(rig, size, at, if joint == 4 then WHITE else FERN)
				end
				claws[i] = rig
			end
			galaxy = Cosmos.galaxy(stage.folder, 190, 3, 170, { realm.glow, realm.hot, realm.pale })
			Kit.lamp(stage.folder, V(-20, 50, -70), WHITE, 60, 3)
			Score.rise("riseWild", hatchAt * seconds)
		end,
		shots = {
			shot(0, V(0, 6, 0), 200, -1, 60, 60),
			shot(0.2, V(0, 6, 0), 100, -0.3, 16, 58),
			shot(0.44, V(0, 10, 0), 76, 0.4, -4, 54, "soft", 0.06),
			shot(0.62, V(0, 12, 0), 52, 0.8, 4, 44, "soft", -0.05),
			shot(0.74, ZERO, 330, 1.2, 150, 72, "brake"),
			shot(0.88, ZERO, 240, 1.7, 90, 64),
			shot(1, ZERO, 5, 2.8, 3, 106, "rush", 0.9),
		},
		beats = beats,
		step = function(share, time)
			local gone = math.max(share - hatchAt, 0) * seconds
			local jolt = 0
			local cracked = 0
			for index, at in knocks do
				local since = (share - at) * seconds
				if since >= 0 then
					cracked = index / #knocks
					jolt += math.exp(-7 * since) * math.sin(since * 34)
				end
			end
			local lean = CFrame.Angles(jolt * 0.05, time * 0.12, jolt * 0.09)
			local places: { CFrame } = {}
			for i, out in outs do
				-- Egg-shaped: longer towards the top, and slimmer.
				local slim = 1 - 0.22 * math.max(out.Y, 0)
				local tall = if out.Y > 0 then 1.5 else 1.05
				local at = V(out.X * slim, out.Y * tall, out.Z * slim) * radius
				local loose = if i % 11 < cracked * 9 and out.Y > -0.4 then cracked * 2.6 else 0
				local fly = gone * (90 + i % 7 * 30)
				local spin = CFrame.Angles(gone * (i % 3 - 1) * 2, gone * (i % 5 - 2), loose * 0.05)
				places[i] = BASE
					* lean
					* CFrame.lookAt(at + out * (loose + fly), at + out * (loose + fly + 10))
					* spin
			end
			Workspace:BulkMoveTo(plates, places, Enum.BulkMoveMode.FireCFrameChanged)
			local pulse = 1 + math.abs(jolt) * 0.06
			light.step(
				V(0, 4, 0),
				radius * (0.72 + cracked * 0.12) * pulse * (if gone > 0 then 0.8 else 1)
					+ smooth(0.88, 1, share) * 20
			)
			for ring, rig in nest do
				local turn =
					CFrame.Angles(0.06 * ring, time * 0.1 * (if ring == 2 then -1 else 1), 0)
				put(rig, CFrame.new(0, -32 - ring * 3 - gone * 30, 0) * turn)
			end
			-- Claws push out through the cracks before it bursts.
			local push = smooth(0.5, 0.66, share)
			for i, rig in claws do
				local angle = (i - 0.5) / 6 * TAU
				local place = CFrame.new(0, 16, 0) * CFrame.Angles(0, angle, 0)
				put(rig, place * CFrame.new(0, 0, 4 - push * 26 - gone * 160))
				Kit.fade(rig, if gone > 0.5 or push <= 0 then 1 else 0)
			end
			local size = smooth(hatchAt, 0.8, share)
			put(
				galaxy,
				CFrame.new(if gone > 0 then ZERO else V(0, -4000, 0))
					* CFrame.Angles(0.35, time * 0.8 + size * 2, 0.1)
			)
			stage.tremble = if gone > 0
				then math.exp(-1.5 * gone)
				else cracked * 0.35 + math.abs(jolt) * 0.4
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Dino
