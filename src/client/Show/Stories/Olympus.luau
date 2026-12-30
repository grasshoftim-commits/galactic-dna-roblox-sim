--!strict
-- Two stories from the gods: a temple of lightning around a golden sun, and the bolt that is thrown
-- from the clouds and splits a world.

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
local smooth, mix = Kit.smooth, Tale.mix
local beat, sound, shot, put = Tale.beat, Tale.sound, Tale.shot, Tale.put
local Bolt = require(Show.Parent.Bolt)
local MARBLE = Enum.Material.Marble

local STONE = Color3.fromRGB(240, 236, 226)
local GOLD = Color3.fromRGB(255, 200, 60)

local Olympus = {}

---------------------------------------------------------------------------
-- Columns fly in from everywhere, stand in a circle, and feed the sun with lightning.

function Olympus.temple(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local count, reach = 12, 62
	local columns: { { rig: Kit.Rig, from: Vector3, spin: Vector3, at: number } } = {}
	local roof: { Kit.Rig } = {}
	local sun: Cosmos.Orb
	local random = Random.new()
	local nextBolt = 0
	local shocks: { Cosmos.Shock } = {}
	return {
		seconds = seconds,
		bed = "choir",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.74)
			stage.glow = 0.9
			sun = Cosmos.orb(stage.folder, realm.pale, GOLD)
			for i = 1, count do
				local rig = Kit.rig(stage.folder)
				Kit.solid(rig, V(12, 5, 12), CFrame.new(0, -38, 0), STONE, MARBLE)
				Kit.solid(rig, V(13, 4, 13), CFrame.new(0, 38, 0), GOLD, Enum.Material.Metal)
				for side = 0, 3 do
					local turn = CFrame.Angles(0, side * math.pi / 8, 0)
					Kit.solid(rig, V(6.6, 74, 6.6), turn, STONE:Lerp(BLACK, side * 0.05), MARBLE)
				end
				Kit.attach(rig, V(1, 66, 0.6), CFrame.new(0, 0, 4.6), realm.glow)
				columns[i] = {
					rig = rig,
					from = random:NextUnitVector() * random:NextNumber(260, 420),
					spin = random:NextUnitVector() * 9,
					at = 0.05 + i / count * 0.28,
				}
			end
			for level = 1, 3 do
				local rig = Kit.rig(stage.folder)
				local colors = { STONE, if level == 2 then GOLD else STONE }
				Kit.ring(rig, CFrame.identity, reach + 4 - level * 7, 14, colors, 36)
				for _, part in rig.parts do
					part.Size = Vector3.new(part.Size.X, 5, part.Size.Z)
				end
				roof[level] = rig
			end
			for i = 1, 3 do
				local place = CFrame.Angles(i * 0.9, 0, i * 0.7)
				shocks[i] = Cosmos.shock(stage.folder, place, 260 + i * 70, seconds * 0.24, GOLD)
				shocks[i].step(0)
			end
			Kit.lamp(stage.folder, ZERO, realm.pale, 60, 5)
			Score.rise("riseHuge", 0.74 * seconds)
		end,
		shots = {
			shot(0, V(0, 10, 0), 40, -0.6, 4, 74),
			shot(0.18, ZERO, 170, -0.1, 60, 64),
			shot(0.4, ZERO, 180, 0.7, 28, 58),
			shot(0.52, V(0, 4, 0), 34, 1.2, -16, 84, "rush", 0.1),
			shot(0.7, ZERO, 150, 2.1, -30, 62, "soft"),
			shot(0.8, ZERO, 330, 2.4, 130, 72, "brake"),
			shot(1, ZERO, 5, 3.4, 2, 106, "rush", 0.9),
		},
		beats = {
			sound(0.1, "slam", 0.5, 1.3),
			sound(0.18, "slam", 0.6, 1.2),
			sound(0.26, "slam", 0.7, 1.1),
			sound(0.34, "slam", 0.9),
			beat(0.42, function()
				Score.play("bell")
				Score.play("thunder")
				Kit.flash(stage, realm.pale, 0.5)
				Kit.hit(stage, 1.2)
			end),
			sound(0.55, "thunder", 0.9, 1.1),
			sound(0.66, "thunder", 1.1, 1.2),
			beat(0.76, function()
				Score.play("nova")
				Score.play("thunder", 1.4, 0.8)
				Cosmos.blast(stage, ZERO, realm, 340, 70)
				Cosmos.nebula(stage.folder, ZERO, V(260, 80, 260), GOLD, realm.hot, 40)
			end),
		},
		step = function(share, time)
			local feed = smooth(0.42, 0.74, share)
			local burst = math.max(share - 0.76, 0) * seconds
			local size = 7 + smooth(0, 0.3, share) * 6 + feed * 17
			local tremor = math.sin(time * 26) * feed * 0.8
			sun.step(ZERO, (size + tremor) * (if burst > 0 then math.max(1 - burst, 0.3) else 1))
			local turn = time * 0.24
			for i, column in columns do
				local t = math.clamp((share - column.at) / 0.1, 0, 1)
				local angle = i / count * TAU + turn
				local home = V(math.sin(angle) * reach, 0, math.cos(angle) * reach)
				local out = home.Unit * burst * 150 + V(0, (i % 3 - 1) * burst * 50, 0)
				local at = column.from:Lerp(home, 1 - (1 - t) ^ 3) + out
				local spin = column.spin * (1 - t) + column.spin * burst * 0.3
				local face = CFrame.Angles(0, angle, 0)
				put(column.rig, CFrame.new(at) * CFrame.Angles(spin.X, spin.Y, spin.Z) * face)
			end
			for level, rig in roof do
				local down = 1 - smooth(0.32, 0.41, share)
				local high = 38 + level * 5 + down * 300 + burst * (70 + level * 60)
				put(rig, CFrame.new(0, high, 0) * CFrame.Angles(burst * 0.4 * level, turn, 0))
			end
			for i, shock in shocks do
				shock.step(math.max(burst - (i - 1) * 0.14, 0))
			end
			if share > 0.42 and share < 0.76 and time > nextBolt then
				nextBolt = time + mix(0.2, 0.05, feed)
				local angle = random:NextInteger(1, count) / count * TAU + turn
				local from = V(math.sin(angle) * reach, 36, math.cos(angle) * reach)
				Bolt.draw(BASE * from, BASE * ZERO, {
					width = 0.8 + feed,
					color = GOLD,
					seconds = 0.3,
					pieces = 12,
					branches = 2,
					halo = true,
				})
			end
			stage.tremble = feed * 0.7 * (if burst > 0 then math.exp(-2 * burst) else 1)
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- Up through the storm clouds to the golden bolt, and down with it onto the world.

function Olympus.spear(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local top = V(0, 330, 0)
	local radius = 42
	local halves: { Cosmos.Globe } = {}
	local core: Cosmos.Orb
	local spear: Kit.Rig
	local rings: { Kit.Rig } = {}
	local random = Random.new()
	local throwAt, hitAt = 0.52, 0.68
	local nextBolt = 0
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.72)
			stage.glow = 0.9
			local wide = realm.hot
			for half = 1, 2 do
				halves[half] = Cosmos.globe(stage.folder, radius, 110, function(part, index, out)
					-- Each globe only shows its own side.
					local mine = (out.X > 0) == (half == 1)
					part.Transparency = if mine then 0 else 1
					part.Material = if index % 3 == 0 then Enum.Material.Grass else MARBLE
					part.Color = if index % 3 == 0
						then Color3.fromRGB(104, 160, 90)
						else Color3.fromRGB(70, 130, 220):Lerp(wide, 0.15)
				end)
			end
			core = Cosmos.orb(stage.folder, realm.pale, GOLD)
			spear = Kit.rig(stage.folder)
			-- The classic zigzag, pointing down.
			local points = {
				V(10, 70, 0),
				V(-9, 22, 0),
				V(8, 16, 0),
				V(-6, -24, 0),
				V(6, -30, 0),
				V(0, -76, 0),
			}
			for i = 2, #points do
				local thick = 9 - i * 1.1
				Kit.bar(spear, points[i - 1], points[i], thick, GOLD)
				Kit.bar(spear, points[i - 1], points[i], thick * 0.5, WHITE).Size += V(
					0,
					thick * 0.6,
					0
				)
			end
			for level = 1, 7 do
				local y = 60 + level * 34
				Cosmos.nebula(stage.folder, V(0, y, 0), V(190, 14, 190), WHITE, realm.glow, 12, 60)
				local rig = Kit.rig(stage.folder)
				Kit.ring(rig, CFrame.identity, 44 + level % 2 * 10, 2, { GOLD, WHITE }, 40)
				rings[level] = rig
			end
			Kit.lamp(stage.folder, top + V(0, 0, -30), realm.pale, 60, 5)
			Kit.lamp(stage.folder, V(0, 30, -80), realm.pale, 60, 4)
			Score.rise("riseElectro", throwAt * seconds)
		end,
		shots = {
			shot(0, V(0, 10, 0), 130, -0.7, 20, 66),
			shot(0.1, V(0, 60, 0), 90, -0.5, -40, 74),
			shot(0.34, V(0, 300, 0), 60, 0.6, -50, 82, "rush"),
			shot(0.42, top, 150, 0.9, 10, 56, "brake"),
			shot(throwAt, top, 120, 1.1, -20, 50),
			shot(hitAt, V(0, 40, 0), 110, 1.3, 50, 84, "rush", 0.16),
			shot(0.8, ZERO, 230, 1.9, 40, 64, "brake"),
			shot(1, ZERO, 4, 2.8, 0, 106, "rush", -0.8),
		},
		beats = {
			sound(0.14, "thunder", 0.6, 1.2),
			sound(0.27, "thunder", 0.8, 1.1),
			beat(0.4, function()
				Score.play("bell")
				Score.play("zap")
				Kit.flash(stage, realm.pale, 0.4)
				Score.bed("choir")
			end),
			beat(throwAt, function()
				Score.play("launch")
				Kit.speedLines(stage.root, GOLD)
			end),
			beat(hitAt, function()
				Score.play("nova")
				Score.play("thunder", 1.5, 0.8)
				Cosmos.blast(stage, V(0, 20, 0), realm, 320, 70)
			end),
			sound(0.84, "crack", 1.2, 0.7),
		},
		step = function(share, time)
			local fall = math.clamp((share - throwAt) / (hitAt - throwAt), 0, 1) ^ 2
			local apart = math.max(share - hitAt, 0) * seconds
			local gone = 1 - math.exp(-1.4 * apart)
			for half, world in halves do
				local side = if half == 1 then 1 else -1
				local at = V(side * gone * 46, 0, 0)
				local turn = CFrame.Angles(0, 0, -side * gone * 0.5)
				world.step(at, turn, function(index)
					return gone * (index % 5) * 5
				end)
			end
			core.step(ZERO, 20 + gone * 12 + smooth(0.88, 1, share) * 20)
			local charge = smooth(0.4, throwAt, share)
			local shiver = V(math.sin(time * 60), 0, math.cos(time * 53))
				* charge
				* (1 - fall)
				* 1.5
			local grown = V(0, mix(top.Y, 20, fall), 0) + shiver
			local spin = CFrame.Angles(0, time * 1.4 * (1 - fall), 0)
			put(spear, CFrame.new(if share < 0.34 then V(0, 2000, 0) else grown) * spin)
			if apart > 0 then
				Kit.fade(spear, smooth(0.7, 0.8, share))
			end
			for level, rig in rings do
				local y = 60 + level * 34
				put(rig, CFrame.new(0, y, 0) * CFrame.Angles(0.1, time * (level % 2 - 0.5), 0.08))
			end
			if time > nextBolt and share < 0.95 then
				nextBolt = time + 0.13
				local way = random:NextUnitVector()
				if share < throwAt then
					local from = V(way.X * 80, 80 + random:NextNumber() * 240, way.Z * 80)
					local to = from + V(way.Z * 60, -50, way.X * 60)
					Bolt.draw(BASE * from, BASE * to, {
						width = 0.9,
						color = realm.glow,
						seconds = 0.3,
						branches = 3,
						halo = true,
					})
				elseif apart > 0 then
					local from = V(gone * 30, way.Y * 34, way.Z * 24)
					Bolt.draw(BASE * from, BASE * (from * V(-1, 1, 1)), {
						width = 1,
						color = GOLD,
						seconds = 0.25,
						halo = true,
					})
				end
			end
			stage.tremble = charge * 0.4 + (if apart > 0 then math.exp(-1.5 * apart) else 0)
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Olympus
