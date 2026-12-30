--!strict
-- Two stories from the planet of the athletes: a dunk through the ring of a giant planet, and a kick
-- that sends a burning football through the goal at the end of the galaxy.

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
local PLASTIC = Enum.Material.SmoothPlastic

local ORANGE = Color3.fromRGB(240, 110, 30)
local GRASS = Color3.fromRGB(50, 170, 70)

local Sports = {}

local function basketball(parent: Instance, radius: number): Kit.Rig
	local rig = Kit.rig(parent)
	local ball = Kit.solid(rig, Vector3.one * radius * 2, CFrame.identity, ORANGE, PLASTIC)
	ball.Shape = Enum.PartType.Ball
	for _, turn in { CFrame.identity, CFrame.Angles(0, math.pi / 2, 0) } do
		local size = V(radius * 0.08, radius * 2.03, radius * 2.03)
		Kit.solid(rig, size, turn, BLACK, PLASTIC, Enum.PartType.Cylinder)
	end
	for _, side in { -1, 1 } do
		local at = CFrame.Angles(0, 0, math.pi / 2) * CFrame.new(side * radius * 0.6, 0, 0)
		local size = V(radius * 0.08, radius * 1.64, radius * 1.64)
		Kit.solid(rig, size, at, BLACK, PLASTIC, Enum.PartType.Cylinder)
	end
	return rig
end

local function football(parent: Instance, radius: number): Kit.Rig
	local rig = Kit.rig(parent)
	local ball = Kit.solid(rig, Vector3.one * radius * 2, CFrame.identity, WHITE, PLASTIC)
	ball.Shape = Enum.PartType.Ball
	for _, out in Cosmos.spread(12) do
		local patch = Vector3.one * radius * 1.6
		local at = CFrame.new(out * radius * 0.222)
		Kit.solid(rig, patch, at, Color3.fromRGB(22, 20, 28), PLASTIC, Enum.PartType.Ball)
	end
	return rig
end

---------------------------------------------------------------------------
-- The ball bounces from world to world and falls through the ring of the last one.

function Sports.dunk(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	-- Where the ball touches something, and when.
	local stops = {
		{ at = 0, spot = V(-150, 90, -160) },
		{ at = 0.2, spot = V(-90, 0, -60) },
		{ at = 0.36, spot = V(-20, 14, 60) },
		{ at = 0.5, spot = V(60, 4, 0) },
		{ at = 0.76, spot = V(0, 30, 180) },
		{ at = 1, spot = V(0, -90, 180) },
	}
	local HIGH = { 0, 0, 46, 52, 170, 0 } -- of the arc that ends there
	local colors = { Color3.fromRGB(80, 150, 255), GRASS, Color3.fromRGB(190, 90, 255) }
	local worlds: { Cosmos.Globe } = {}
	local ball: Kit.Rig
	local hoop: Kit.Rig
	local net: { Kit.Rig } = {}
	local tail: Part
	local giant: Cosmos.Orb
	local shocks: { Cosmos.Shock } = {}
	local function ballAt(share: number): Vector3
		for i = 2, #stops do
			local a, b = stops[i - 1], stops[i]
			if share <= b.at then
				local t = (share - a.at) / (b.at - a.at)
				if i == #stops then
					return a.spot:Lerp(b.spot, t ^ 1.6)
				end
				return a.spot:Lerp(b.spot, t) + V(0, HIGH[i] * 4 * t * (1 - t), 0)
			end
		end
		return stops[#stops].spot
	end
	return {
		seconds = seconds,
		bed = "space",
		focus = function(time)
			local share = time / seconds
			local close = 1 - smooth(0.52, 0.62, share)
			return (ballAt(math.min(share, 1)) * close):Lerp(V(0, 34, 180), 1 - close)
		end,
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.7
			for i, color in colors do
				worlds[i] = Cosmos.globe(stage.folder, 20, 48, function(part, index)
					part.Material = PLASTIC
					part.Color = color:Lerp(if index % 3 == 0 then WHITE else BLACK, 0.25)
				end)
				shocks[i] = Cosmos.shock(
					stage.folder,
					CFrame.new(stops[i + 1].spot),
					120,
					seconds * 0.16,
					color
				)
				shocks[i].step(0)
			end
			ball = basketball(stage.folder, 8)
			tail = Cosmos.tail(stage.folder, Kit.FIRE, realm.pale, realm.hot, 14, 60)
			hoop = Kit.rig(stage.folder)
			Kit.ring(hoop, CFrame.identity, 26, 3.4, { ORANGE, Color3.fromRGB(255, 60, 20) }, 40)
			Kit.ring(hoop, CFrame.new(0, 1.4, 0), 27, 1.4, { WHITE, realm.glow }, 40)
			put(hoop, CFrame.new(0, 0, 180))
			-- The net is made of light, every row is narrower.
			for row = 1, 6 do
				local rig = Kit.rig(stage.folder)
				local wide = 25 - row * 1.9
				for i = 1, 16 do
					local a = (i + row % 2 * 0.5) / 16 * TAU
					local b = a + TAU / 32 * (if i % 2 == 0 then 1 else -1)
					local from = V(math.cos(a) * (wide + 1.9), 3.5, math.sin(a) * (wide + 1.9))
					local to = V(math.cos(b) * wide, -3.5, math.sin(b) * wide)
					Kit.bar(rig, from, to, 0.5, WHITE)
				end
				net[row] = rig
			end
			giant = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			Kit.lamp(stage.folder, V(0, 80, 100), WHITE, 60, 4)
			Score.rise("whoosh", 0.2 * seconds)
		end,
		shots = {
			shot(0, ZERO, 40, 2.6, 10, 70),
			shot(0.2, ZERO, 56, 2.0, 22, 66, "rush"),
			shot(0.36, ZERO, 60, 1.2, 26, 64),
			shot(0.5, ZERO, 62, 0.4, 18, 62, "soft", 0.1),
			shot(0.64, ZERO, 118, 0.1, 62, 58, "soft"),
			shot(0.75, ZERO, 74, -0.2, 58, 46),
			shot(0.84, V(0, -30, 0), 84, -0.5, -20, 72, "brake"),
			shot(1, V(0, -120, 0), 10, -0.8, 4, 104, "rush", 0.6),
		},
		beats = {
			beat(0.2, function()
				Score.play("hit", 1.2)
				Cosmos.blast(stage, stops[2].spot, realm, 90, 24)
			end),
			beat(0.36, function()
				Score.play("hit", 1.4, 1.1)
				Cosmos.blast(stage, stops[3].spot, realm, 100, 28)
			end),
			beat(0.5, function()
				Score.play("slam")
				Cosmos.blast(stage, stops[4].spot, realm, 120, 34)
				Score.rise("riseWild", 0.26 * seconds)
			end),
			beat(0.77, function()
				Score.play("nova")
				Score.bed("choir")
				Cosmos.blast(stage, V(0, 0, 180), realm, 230, 60)
			end),
		},
		step = function(share, time)
			local at = ballAt(share)
			put(ball, CFrame.new(at) * CFrame.Angles(time * 9, 0, time * 4))
			tail.CFrame = BASE * CFrame.new(at)
			for i, world in worlds do
				local gone = math.max(time - stops[i + 1].at * seconds, 0)
				local at0 = stops[i + 1].spot - V(0, 28, 0)
				world.step(at0, CFrame.Angles(0, time * 0.4, 0), function(index)
					return (30 + index % 6 * 24) * (1 - math.exp(-3 * gone))
				end)
				shocks[i].step(gone)
			end
			-- The net swings when the ball rushes through.
			local pull = smooth(0.76, 0.8, share) * math.exp(-6 * math.max(share - 0.8, 0))
			for row, rig in net do
				local sway = math.sin(time * 14 - row) * pull * 3
				put(rig, CFrame.new(sway, -row * (7 + pull * 5) + 3.5, 180))
			end
			giant.step(V(0, -120, 180), smooth(0.5, 0.8, share) * 26 + smooth(0.86, 1, share) * 40)
			stage.tremble = smooth(0.76, 0.8, share) * 0.7
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- A stadium around a star: the run-up, the kick, and the net of the goal bursts.

function Sports.kick(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local goal = V(0, 30, 420)
	local ball: Kit.Rig
	local tail: Part
	local stands: { Kit.Rig } = {}
	local frame: Kit.Rig
	local net: { BasePart } = {}
	local rests: { Vector3 } = {}
	local wall: { Kit.Rig } = {}
	local kickAt, hitAt = 0.36, 0.72
	local function ballAt(share: number): Vector3
		local t = math.clamp((share - kickAt) / (hitAt - kickAt), 0, 1)
		-- It bends around the wall.
		local bend = math.sin(t * math.pi) * 74
		local past = math.max(share - hitAt, 0) * 500
		return V(0, 0, 0):Lerp(goal, t ^ 1.3) + V(bend, math.sin(t * math.pi) * 24, past)
	end
	return {
		seconds = seconds,
		bed = "space",
		focus = function(time)
			return ballAt(math.min(time / seconds, 0.86))
		end,
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.76)
			stage.glow = 0.7
			ball = football(stage.folder, 6)
			tail = Cosmos.tail(stage.folder, Kit.FIRE, realm.pale, realm.hot, 13, 0)
			-- Rings of seats with thousands of lights, like the ring of a planet.
			for ring = 1, 4 do
				local rig = Kit.rig(stage.folder)
				local colors = { realm.glow, if ring % 2 == 0 then realm.hot else WHITE }
				Kit.ring(rig, CFrame.identity, 100 + ring * 24, 9, colors, 54)
				stands[ring] = rig
			end
			for i = 1, 5 do
				local rig = Kit.rig(stage.folder)
				local tint = if i % 2 == 0 then realm.hot else Color3.fromRGB(60, 90, 220)
				Kit.solid(rig, V(6, 10, 3.4), CFrame.new(0, 11, 0), tint)
				Kit.solid(rig, V(2.7, 9, 3), CFrame.new(-1.6, 1.6, 0), WHITE)
				Kit.solid(rig, V(2.7, 9, 3), CFrame.new(1.6, 1.6, 0), WHITE)
				Kit.solid(rig, V(4, 4, 4), CFrame.new(0, 18.2, 0), Color3.fromRGB(210, 150, 110))
				wall[i] = rig
			end
			frame = Kit.rig(stage.folder)
			for _, x in { -62, 62 } do
				Kit.attach(frame, V(5, 74, 5), CFrame.new(x, 0, 0), WHITE)
			end
			Kit.attach(frame, V(129, 5, 5), CFrame.new(0, 37, 0), WHITE)
			put(frame, CFrame.new(goal))
			for x = -5, 5 do
				local part = Kit.part(stage.folder, V(0.7, 72, 0.7), realm.glow)
				table.insert(net, part)
				table.insert(rests, V(x * 11.5, 0, 16))
			end
			for y = -3, 3 do
				local part = Kit.part(stage.folder, V(124, 0.7, 0.7), realm.glow)
				table.insert(net, part)
				table.insert(rests, V(0, y * 11, 16))
			end
			Kit.lamp(stage.folder, V(-20, 40, -40), WHITE, 60, 4)
			Cosmos.streaks(stage.folder, 60, 60, 380, 60, { realm.glow, WHITE, realm.hot })
		end,
		shots = {
			shot(0, ZERO, 230, -1.4, 120, 66),
			shot(0.2, ZERO, 34, -0.3, 5, 58),
			shot(0.34, ZERO, 24, 0, 2, 44, "soft"),
			shot(0.42, ZERO, 60, 0, 10, 90, "brake"),
			shot(0.6, ZERO, 46, 0.6, 14, 78, "soft", 0.24),
			shot(0.7, ZERO, 60, 0.1, 8, 60),
			shot(0.78, ZERO, 150, 2.6, 30, 70, "brake"),
			shot(1, V(0, 0, 40), 8, 3.4, 2, 106, "rush", 0.7),
		},
		beats = {
			sound(0.16, "beat", 1.2),
			sound(0.23, "beat", 1.4),
			sound(0.29, "beat", 1.6),
			beat(kickAt, function()
				Score.play("slam")
				Score.play("launch")
				Cosmos.blast(stage, ZERO, realm, 90, 34)
				local fire = tail:FindFirstChildOfClass("ParticleEmitter")
				if fire then
					fire.Rate = 90
				end
				Score.rise("riseWild", (hitAt - kickAt) * seconds)
			end),
			beat(0.54, function()
				Score.play("whip")
			end),
			beat(hitAt, function()
				Score.play("nova")
				Score.play("glass")
				Score.bed("choir")
				Cosmos.blast(stage, goal, realm, 300, 70)
				Kit.fade(frame, 0.1)
			end),
		},
		step = function(share, time)
			local at = ballAt(share)
			local spin = if share < kickAt then time * 0.6 else time * 16
			put(ball, CFrame.new(at) * CFrame.Angles(spin, spin * 0.3, 0))
			tail.CFrame = BASE * CFrame.new(at)
			for i, rig in stands do
				local lift = math.sin(time * 5 + i * 1.2) * 5 + i * 13 - 30
				local tilt = CFrame.Angles(math.sin(time * 1.4 + i) * 0.05, time * 0.12 * i, 0)
				put(rig, CFrame.new(0, lift, 0) * tilt)
			end
			for i, rig in wall do
				local jump = smooth(0.4, 0.5, share)
					* math.sin(math.clamp((share - 0.4) * 5, 0, 1) * math.pi)
				put(rig, CFrame.new((i - 3) * 9 - 8, jump * 20 - 8, 190))
			end
			-- The net bulges, tears and flies on with the ball.
			local gone = math.max(share - hitAt, 0) * seconds
			local places: { CFrame } = {}
			for i, rest in rests do
				local near = math.exp(-(rest.X * rest.X + rest.Y * rest.Y) / 1800)
				local out = gone * (30 + near * 160)
				local turn = CFrame.Angles(gone * (i % 3 - 1), gone * (i % 5 - 2) * 0.6, gone * 0.5)
				places[i] = BASE * CFrame.new(goal + rest * (1 + gone * 0.5) + V(0, 0, out)) * turn
			end
			Workspace:BulkMoveTo(net, places, Enum.BulkMoveMode.FireCFrameChanged)
			stage.tremble = smooth(0.2, kickAt, share) * 0.3
				+ smooth(hitAt, hitAt + 0.03, share) * 0.5
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Sports
