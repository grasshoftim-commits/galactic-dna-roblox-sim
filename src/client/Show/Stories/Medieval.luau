--!strict
-- Two stories from the age of knights: a sword that is forged at a star and cuts a world in two,
-- and the siege of a castle that flies through space.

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
local smooth, mix = Kit.smooth, Tale.mix
local beat, sound, shot, put = Tale.beat, Tale.sound, Tale.shot, Tale.put
local METAL, COBBLE = Enum.Material.Metal, Enum.Material.Cobblestone

local STEEL = Color3.fromRGB(205, 214, 228)
local GOLD = Color3.fromRGB(255, 190, 60)
local STONE = Color3.fromRGB(130, 128, 136)
local HEAT = Color3.fromRGB(255, 120, 30)

local Medieval = {}

---------------------------------------------------------------------------
-- Hammer blows on a glowing blade, then one cut.

function Medieval.sword(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 44
	local forge = V(0, 210, 0)
	local sword: Kit.Rig
	local blade: { Part } = {}
	local hammer: Kit.Rig
	local star: Cosmos.Orb
	local halves: { Cosmos.Globe } = {}
	local core: Cosmos.Orb
	local blows = { 0.12, 0.2, 0.27, 0.33 }
	local liftAt, cutAt = 0.42, 0.64
	local beats = {
		beat(0.42, function()
			Score.play("bell")
			Score.play("ice", 0.6, 1.4)
			Kit.flash(stage, WHITE, 0.4)
			Score.bed("choir")
			Score.rise("riseHuge", (cutAt - liftAt) * seconds)
		end),
		beat(cutAt, function()
			Score.play("whip")
			Score.play("clank", 1.6, 0.7)
			Score.play("nova")
			Cosmos.blast(stage, ZERO, realm, 300, 60)
		end),
		sound(0.78, "crack", 1.2, 0.6),
	}
	for index, at in blows do
		table.insert(
			beats,
			index,
			beat(at, function()
				Score.play("clank", 1 + index * 0.15, 1 - index * 0.05)
				Kit.hit(stage, 1)
				Kit.flash(stage, HEAT, 0.2)
				Kit.burst(stage, forge + V(0, 5, 0), 26, 90, function(i)
					return V(0.5, 0.5, 2 + i % 4), if i % 2 == 0 then HEAT else realm.pale, nil
				end)
			end)
		)
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.8
			sword = Kit.rig(stage.folder)
			-- Along Y with the point down; the middle of the blade is the pivot.
			for i = 1, 9 do
				local wide = if i < 9 then 11 - i * 0.3 else 5
				for side = 0, 1 do
					local at = CFrame.new(0, 44 - i * 10, 0) * CFrame.Angles(0, side * math.pi, 0)
					local edge = at * CFrame.new(wide / 4, 0, 0)
					table.insert(blade, Kit.attach(sword, V(wide / 2, 10.1, 2.4), edge, HEAT))
				end
				Kit.attach(sword, V(1.4, 10.1, 2.8), CFrame.new(0, 44 - i * 10, 0), realm.pale)
			end
			Kit.solid(sword, V(34, 5, 6), CFrame.new(0, 42, 0), GOLD, METAL)
			for _, x in { -18, 18 } do
				Kit.solid(sword, V(6, 9, 7), CFrame.new(x, 42, 0), GOLD, METAL)
			end
			for i = 1, 5 do
				local tint = if i % 2 == 0 then Color3.fromRGB(110, 30, 40) else BLACK
				Kit.solid(sword, V(4.4, 4, 4.4), CFrame.new(0, 43 + i * 4, 0), tint)
			end
			Kit.attach(sword, Vector3.one * 8, CFrame.new(0, 69, 0), realm.glow, true)
			hammer = Kit.rig(stage.folder)
			Kit.solid(hammer, V(26, 18, 18), CFrame.new(0, 9, 0), STEEL, METAL)
			Kit.solid(hammer, V(27, 4, 19), CFrame.new(0, 9, 0), GOLD, METAL)
			Kit.solid(hammer, V(5, 5, 74), CFrame.new(0, 10, 44), Color3.fromRGB(96, 62, 36))
			star = Cosmos.orb(stage.folder, realm.pale, HEAT)
			for half = 1, 2 do
				halves[half] = Cosmos.globe(stage.folder, radius, 110, function(part, index, out)
					part.Transparency = if (out.Y > 0) == (half == 1) then 0 else 1
					part.Material = if index % 3 == 0 then COBBLE else Enum.Material.Grass
					part.Color = if index % 3 == 0
						then STONE
						else Color3.fromRGB(80, 130, 60):Lerp(BLACK, index % 4 * 0.1)
				end)
			end
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			Kit.lamp(stage.folder, forge + V(0, 30, -40), HEAT, 60, 5)
			Kit.lamp(stage.folder, V(0, 60, -70), realm.pale, 60, 4)
		end,
		shots = {
			shot(0, forge, 64, -0.8, 14, 60),
			shot(0.3, forge, 82, 0.1, 30, 62, "flow"),
			shot(0.41, forge, 74, 0.5, 6, 56),
			shot(0.5, forge, 170, 0.8, -40, 66, "brake"),
			shot(0.62, V(0, 40, 0), 210, 0.1, 40, 60, "rush"),
			shot(0.7, ZERO, 190, -0.2, 14, 58, "brake"),
			shot(0.84, ZERO, 170, -0.6, 8, 56),
			shot(1, ZERO, 4, -1.4, 0, 106, "rush", 0.6),
		},
		beats = beats,
		step = function(share, time)
			local cool = smooth(liftAt - 0.02, liftAt + 0.05, share)
			for index, part in blade do
				part.Color = Kit.dim(HEAT:Lerp(if index % 2 == 0 then STEEL else WHITE, cool))
			end
			-- Lies on the anvil star, rises, then swings through the world from the side.
			local lie = CFrame.new(forge) * CFrame.Angles(0, 0, math.pi / 2)
			local raise = CFrame.new(-60, 150, 0) * CFrame.Angles(0, 0, math.rad(150))
			local swing = math.clamp((share - 0.56) / (cutAt + 0.03 - 0.56), 0, 1) ^ 2
			local angle = math.rad(mix(150, 285, swing))
			local place = lie:Lerp(raise, smooth(liftAt, 0.56, share))
			if share > 0.56 then
				local hand = V(-96, mix(180, 0, swing), 0)
				place = CFrame.new(hand)
					* CFrame.Angles(0, 0, angle - math.pi / 2)
					* CFrame.new(0, -60, 0)
				place = raise:Lerp(place, smooth(0.56, 0.59, share))
			end
			put(sword, place)
			local up = 1
			for _, at in blows do
				if share >= at - 0.05 and share < at then
					up = 1 - ((share - at + 0.05) / 0.05) ^ 2
				elseif share >= at and share < at + 0.03 then
					up = (share - at) / 0.03
				end
			end
			local away = smooth(0.34, 0.42, share) * 160
			put(
				hammer,
				CFrame.new(forge + V(10, 3 + away, 78))
					* CFrame.Angles(up * 0.7, 0, 0)
					* CFrame.new(0, 0, -78)
			)
			star.step(forge - V(0, 26, 0), 22 * (1 - smooth(0.42, 0.5, share)))
			local apart = math.max(share - cutAt, 0) * seconds
			local gone = 1 - math.exp(-1.2 * apart)
			for half, world in halves do
				local side = if half == 1 then 1 else -1
				local slide = V(side * gone * 22, side * gone * 40, 0)
				world.step(slide, CFrame.Angles(0, 0, side * gone * 0.25), function(index)
					return gone * (index % 4) * 4
				end)
			end
			core.step(ZERO, 24 + gone * 9 + smooth(0.88, 1, share) * 18)
			stage.tremble = if apart > 0 then math.exp(-1.6 * apart) else swing * 0.5
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- Thousands of burning arrows, a boulder from the dark, and the castle falls.

function Medieval.siege(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local random = Random.new()
	local rock: { Kit.Rig } = {} -- the towers
	local homes: { CFrame } = {}
	local ground: Cosmos.Globe
	local boulder: Cosmos.Globe
	local tail: Part
	local arrows: { BasePart } = {}
	local flights: { { from: Vector3, to: Vector3, at: number } } = {}
	local core: Cosmos.Orb
	local hitAt = 0.7
	local function tower(place: CFrame, high: number, wide: number, tint: Color3)
		local rig = Kit.rig(stage.folder)
		Kit.solid(rig, V(wide, high, wide), CFrame.new(0, high / 2, 0), STONE, COBBLE)
		for i = 0, 3 do
			local turn = CFrame.Angles(0, i * math.pi / 2, 0)
			for _, x in { -0.4, 0, 0.4 } do
				local at = turn * CFrame.new(x * wide * 1.15, high + 1.5, -wide * 0.58)
				Kit.solid(rig, V(wide * 0.24, 4, wide * 0.16), at, STONE:Lerp(BLACK, 0.2), COBBLE)
			end
			local window = turn * CFrame.new(0, high * 0.7, -wide / 2 - 0.1)
			Kit.attach(rig, V(wide * 0.16, wide * 0.4, 0.4), window, realm.glow)
		end
		for i = 1, 5 do
			local size = wide * (1.05 - i * 0.18)
			local at = CFrame.new(0, high + i * wide * 0.2, 0)
			Kit.solid(rig, V(size, wide * 0.21, size), at, tint)
		end
		table.insert(rock, rig)
		table.insert(homes, place)
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.75
			ground = Cosmos.globe(stage.folder, 38, 90, function(part, index, out)
				part.Material = if out.Y > 0.3 then Enum.Material.Grass else Enum.Material.Slate
				part.Color = if out.Y > 0.3
					then Color3.fromRGB(80, 130, 60)
					else Color3.fromRGB(84, 74, 72):Lerp(BLACK, index % 4 * 0.12)
			end)
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			tower(CFrame.new(0, 33, 0), 44, 17, realm.hot)
			for i = 1, 5 do
				local angle = i / 5 * TAU
				local at = V(math.sin(angle) * 23, 26, math.cos(angle) * 23)
				tower(CFrame.new(at), 24 + i % 2 * 7, 9, if i % 2 == 0 then realm.hot else GOLD)
			end
			boulder = Cosmos.globe(stage.folder, 15, 34, function(part, index)
				local hot = index % 3 == 0
				part.Material = if hot then Enum.Material.CrackedLava else Enum.Material.Slate
				part.Color = if hot then HEAT else Color3.fromRGB(58, 48, 46)
			end)
			tail = Cosmos.tail(stage.folder, Kit.FIRE, realm.pale, HEAT, 26, 60)
			for i = 1, 90 do
				arrows[i] =
					Kit.part(stage.folder, V(0.7, 0.7, 13), if i % 3 == 0 then WHITE else HEAT)
				local side = random:NextNumber(-1, 1)
				flights[i] = {
					from = V(side * 190, random:NextNumber(-60, 90), -330),
					to = random:NextUnitVector() * 34 + V(0, 26, 0),
					at = random:NextNumber(0.1, 0.52),
				}
			end
			Kit.lamp(stage.folder, V(0, 90, -80), realm.pale, 60, 5)
			Score.rise("riseDesert", hitAt * seconds)
		end,
		shots = {
			shot(0, V(0, 40, 0), 84, -0.8, 6, 62),
			shot(0.16, V(0, 34, 0), 190, 0, 40, 62),
			shot(0.3, V(0, 36, 0), 110, 0.7, 34, 70, "soft", 0.08),
			shot(0.46, V(0, 40, 0), 74, 1.3, 10, 66),
			shot(0.54, V(-60, 84, -110), 240, 2.62, 24, 74, "brake"),
			shot(0.68, V(0, 40, 0), 130, 2.9, 60, 74, "rush"),
			shot(0.78, V(0, 20, 0), 280, 3.2, 90, 68, "brake"),
			shot(1, ZERO, 4, 4.2, 0, 106, "rush", 0.7),
		},
		beats = {
			sound(0.12, "whip"),
			sound(0.2, "whip", 1, 1.2),
			sound(0.28, "hit", 0.8, 1.3),
			sound(0.36, "hit", 0.9, 1.2),
			sound(0.44, "hit", 1, 1.1),
			beat(0.53, function()
				Score.play("launch")
				Score.play("roar", 0.8, 0.6)
			end),
			beat(hitAt, function()
				Score.play("nova")
				Score.play("crack", 1.4, 0.6)
				Score.bed("choir")
				Cosmos.blast(stage, V(0, 40, 0), realm, 320, 70)
				Cosmos.nebula(stage.folder, ZERO, V(240, 100, 240), HEAT, realm.hot, 36)
			end),
		},
		step = function(share, time)
			local gone = math.max(share - hitAt, 0) * seconds
			local out = 1 - math.exp(-1.6 * gone)
			ground.step(ZERO, CFrame.identity, function(index)
				return out * (40 + index % 6 * 26)
			end)
			core.step(ZERO, 20 + smooth(0.85, 1, share) * 24)
			for i, rig in rock do
				local home = homes[i]
				local way = (home.Position + V(0, 20, 0)).Unit
				local turn = CFrame.Angles(gone * (i % 3 - 1) * 1.3, 0, gone * (i % 2 - 0.5) * 2)
				put(rig, CFrame.new(home.Position + way * out * 130) * turn)
			end
			local t = math.clamp((share - 0.53) / (hitAt - 0.53), 0, 1)
			local at = V(-190, 190, -330):Lerp(V(0, 46, 0), t ^ 1.4)
			if share < 0.53 or gone > 0 then
				at = V(0, 3000, 0)
			end
			boulder.step(at, CFrame.Angles(time * 3, time * 2, 0), function()
				return 0
			end)
			tail.CFrame = BASE * CFrame.new(at)
			local places: { CFrame } = {}
			for i, flight in flights do
				local own = (share - flight.at) / 0.13
				if own < 0 or gone > 0 then
					places[i] = CFrame.new(0, -3000, 0)
				else
					local way = math.min(own, 1)
					local lift = V(0, 70 * 4 * way * (1 - way), 0)
					local spot = flight.from:Lerp(flight.to, way) + lift
					local slope = V(0, 280 * (1 - 2 * way), 0)
					local ahead = (flight.to - flight.from) + slope
					places[i] = BASE * CFrame.lookAt(spot, spot + ahead)
				end
			end
			Workspace:BulkMoveTo(arrows, places, Enum.BulkMoveMode.FireCFrameChanged)
			stage.tremble = smooth(0.2, 0.5, share) * 0.25
				+ (if gone > 0 then math.exp(-gone) else t * 0.4)
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Medieval
