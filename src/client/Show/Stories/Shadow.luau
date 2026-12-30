--!strict
-- Two stories from the shadow world: hands of darkness that put out a sun, and a mirror behind which
-- the same world is dead.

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
local INK = Color3.fromRGB(14, 6, 26)
local SMOOTH = Enum.Material.SmoothPlastic

local Shadow = {}

---------------------------------------------------------------------------
-- Ten fingers close around the sun. In the dark a pair of eyes opens.

function Shadow.hands(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 30
	local joints = 13
	local arms = 10
	local sun: Cosmos.Orb
	local hole: Cosmos.Hole
	local fingers: { BasePart } = {}
	local eyes: { Kit.Rig } = {}
	local shutAt, openAt = 0.52, 0.76
	local warm = Color3.fromRGB(255, 200, 90)
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.84)
			stage.glow = 0.9
			sun = Cosmos.orb(stage.folder, warm:Lerp(WHITE, 0.4), warm)
			hole = Cosmos.hole(stage.folder, 24, realm, CFrame.Angles(0.5, 0, 0.3))
			for arm = 1, arms do
				for joint = 1, joints do
					local wide = 11 * (1.15 - joint / joints * 0.8)
					local tip = joint == joints
					local part = Kit.part(stage.folder, V(wide, wide, 13), realm.glow)
					if not tip then
						part.Material = SMOOTH
						part.Color =
							INK:Lerp(realm.hot, if joint % 3 == 0 then 0.5 else 0.06 * (arm % 3))
					end
					table.insert(fingers, part)
				end
			end
			for _, x in { -1, 1 } do
				local rig = Kit.rig(stage.folder)
				local lean = CFrame.Angles(0, 0, x * 0.35)
				Kit.attach(rig, V(26, 9, 3), lean, realm.glow)
				Kit.attach(rig, V(15, 5.4, 3.4), lean, realm.pale)
				Kit.attach(rig, V(3, 9.4, 3.8), CFrame.identity, BLACK)
				eyes[if x < 0 then 1 else 2] = rig
			end
			Kit.lamp(stage.folder, V(0, 20, -60), realm.glow, 60, 3)
			Score.rise("riseHuge", shutAt * seconds)
		end,
		shots = {
			shot(0, ZERO, 120, -0.6, 20, 62),
			shot(0.2, ZERO, 200, -0.1, 50, 64),
			shot(0.42, ZERO, 120, 0.6, 10, 58, "soft", 0.12),
			shot(shutAt, ZERO, 80, 0.8, 0, 44, "rush"),
			shot(0.58, ZERO, 190, 0, 0, 60, "cut"),
			shot(openAt, ZERO, 150, 0, 2, 52),
			shot(0.84, ZERO, 230, -0.3, 60, 70, "brake"),
			shot(1, ZERO, 4, -1.6, 0, 108, "rush", 1.2),
		},
		beats = {
			sound(0.14, "beat", 1, 0.8),
			sound(0.25, "beat", 1.2, 0.8),
			sound(0.35, "beat", 1.4, 0.8),
			sound(0.44, "beat", 1.7, 0.8),
			beat(shutAt, function()
				Score.hush(0.1)
				Score.play("slam", 0.8, 0.6)
				Kit.hit(stage, 1.5)
			end),
			beat(0.64, function()
				Score.play("roar", 1.2, 0.5)
				Kit.flash(stage, realm.hot, 0.5)
			end),
			beat(openAt, function()
				Score.play("nova", 1, 0.8)
				Score.rise("suck", 0.24 * seconds)
				Cosmos.blast(stage, ZERO, realm, 330, 66)
				Cosmos.nebula(stage.folder, ZERO, V(280, 90, 280), realm.glow, realm.hot, 44)
			end),
		},
		step = function(share, time)
			local grab = smooth(0.06, shutAt, share)
			local burst = math.max(share - openAt, 0) * seconds
			local flicker = 1 - grab * 0.12 * (1 + math.noise(time * 9, 2))
			sun.step(
				ZERO,
				if share > shutAt then 0 else radius * flicker,
				warm:Lerp(realm.hot, grab)
			)
			local places: { CFrame } = {}
			for arm = 1, arms do
				local side = arm / arms * TAU
				local lean = CFrame.Angles(0, 0, side + math.sin(time * 0.7 + arm) * 0.08)
				local before = lean * V(0, 210, 60)
				for joint = 1, joints do
					local way = joint / joints
					-- From outside along a curve that ends on the front of the sun.
					local bend = mix(0.1, 2.75, grab) * way
						+ math.sin(time * 2 + arm + joint * 0.5) * 0.05
					local far = mix(200, radius + 9, math.min(way * mix(0.5, 1.8, grab), 1))
						+ burst * 170 * (0.4 + arm % 3 * 0.3)
					local point = lean
						* V(0, math.sin(bend) * far + (1 - way) * 26, math.cos(bend) * far)
					local index = (arm - 1) * joints + joint
					local up = if (point - before).Magnitude < 0.05 then V(0, 0.1, 0) else ZERO
					places[index] = BASE * CFrame.lookAt((point + before) / 2 + up, point)
					before = point
				end
			end
			Workspace:BulkMoveTo(fingers, places, Enum.BulkMoveMode.FireCFrameChanged)
			local shown = share > 0.6 and burst <= 0
			local open = smooth(0.63, 0.67, share)
			local blink = if math.abs(share - 0.71) < 0.008 then 0.08 else 1
			for i, rig in eyes do
				local x = (i - 1.5) * 42
				put(rig, CFrame.new(if shown then V(x, 8, -62) else V(0, -2500, 0)))
				for part, block in rig.parts do
					local full = ({ 9, 5.4, 9.4 })[part]
					block.Size = V(block.Size.X, math.max(full * open * blink, 0.1), block.Size.Z)
				end
			end
			hole.step(
				time,
				stage.eye or V(0, 0, -100),
				smooth(openAt, 0.84, share) * (1 + burst * 0.2)
			)
			stage.tremble = if share < shutAt then grab * 0.5 else 0.15 + smooth(openAt, 1, share)
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- Through a gate of shards into the other side, where both worlds crash into each other.

function Shadow.mirror(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 26
	local light: Cosmos.Globe
	local dark: Cosmos.Globe
	local cores: { Cosmos.Orb } = {}
	local gates: { Kit.Rig } = {}
	local shards: { BasePart } = {}
	local spots: { Vector3 } = {}
	local random = Random.new()
	local breakAt, crashAt = 0.3, 0.76
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.85
			light = Cosmos.globe(stage.folder, radius, 80, function(part, index)
				part.Material = if index % 3 == 0 then Enum.Material.Grass else SMOOTH
				part.Color = if index % 3 == 0
					then Color3.fromRGB(90, 200, 90)
					else Color3.fromRGB(50, 140, 240)
			end)
			dark = Cosmos.globe(stage.folder, radius, 80, function(part, index)
				part.Material = if index % 3 == 0 then Enum.Material.CrackedLava else SMOOTH
				part.Color = if index % 3 == 0 then realm.hot else INK
			end)
			cores[1] = Cosmos.orb(stage.folder, WHITE, Color3.fromRGB(150, 220, 255))
			cores[2] = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			-- The mirror stands across the way, it is a pane out of many shards.
			for x = -4, 4 do
				for y = -4, 4 do
					local at = V(x * 17 + random:NextNumber(-3, 3), y * 17, 0)
					if at.Magnitude < 80 then
						local size = V(17, 17, 0.6)
						local part = Kit.part(stage.folder, size, realm.glow)
						part.Material = Enum.Material.Glass
						part.Color = realm.glow:Lerp(WHITE, 0.4)
						part.Transparency = 0.45
						part.Reflectance = 0.3
						table.insert(shards, part)
						table.insert(spots, at)
					end
				end
			end
			for i = 1, 14 do
				local rig = Kit.rig(stage.folder)
				local tint = if i % 2 == 0 then realm.glow else realm.hot
				Cosmos.polygon(rig, CFrame.identity, 6, 40, 2.4, tint)
				gates[i] = rig
			end
			Kit.lamp(stage.folder, V(0, 30, -150), WHITE, 60, 4)
			Kit.lamp(stage.folder, V(0, 30, 330), realm.glow, 60, 4)
			Score.rise("whoosh", breakAt * seconds)
		end,
		shots = {
			shot(0, V(0, 0, -110), 110, -0.7, 26, 62),
			shot(0.16, V(0, 0, -40), 120, 0, 6, 58),
			shot(breakAt, V(0, 0, 10), 14, 0, 0, 88, "rush"),
			shot(0.52, V(0, 0, 250), 60, 0, 0, 96, "flow", 1.6),
			shot(0.6, V(0, 0, 340), 190, 0.2, 50, 62, "brake", 0),
			shot(crashAt, V(0, 0, 340), 120, 0.7, 10, 52),
			shot(0.84, V(0, 0, 340), 300, 1, 110, 70, "brake"),
			shot(1, V(0, 0, 340), 4, 2.2, 0, 108, "rush", 1),
		},
		beats = {
			beat(breakAt, function()
				Score.play("glass", 1.4)
				Score.play("slam")
				Kit.flash(stage, realm.pale, 0.5)
				Kit.hit(stage, 1.4)
				Score.rise("riseHuge", (crashAt - breakAt) * seconds)
			end),
			sound(0.44, "whip", 1, 0.7),
			sound(0.62, "beat", 1.4, 0.8),
			sound(0.7, "beat", 1.8, 0.8),
			beat(crashAt, function()
				Score.play("nova")
				Score.play("glass", 1, 0.7)
				Score.bed("choir")
				Cosmos.blast(stage, V(0, 0, 340), realm, 340, 70)
				Cosmos.nebula(
					stage.folder,
					V(0, 0, 340),
					V(260, 90, 260),
					realm.glow,
					realm.hot,
					40
				)
			end),
		},
		step = function(share, time)
			local through = share > breakAt
			local meet = smooth(0.58, crashAt, share)
			local gone = math.max(share - crashAt, 0) * seconds
			local function away(index: number): number
				return (30 + index % 6 * 30) * (1 - math.exp(-2.4 * gone))
			end
			local circle = CFrame.Angles(0, meet ^ 2 * 9, 0)
			local far = mix(90, radius * 0.9, meet)
			local middle = V(0, 0, 340)
			local a = if through then middle + circle * V(far, 0, 0) else V(0, 0, -110)
			local b = if through then middle + circle * V(-far, 0, 0) else V(0, 0, 110)
			light.step(a, CFrame.Angles(0, time * 0.5, 0), away)
			dark.step(b, CFrame.Angles(0, -time * 0.5, 0), away)
			local size = if gone > 0 then 0 else radius * 0.82
			cores[1].step(a, size)
			cores[2].step(b, if gone > 0 then 14 + smooth(0.86, 1, share) * 26 else size)
			if gone > 0 then
				cores[2].step(middle, 14 + smooth(0.86, 1, share) * 26)
			end
			local blown = math.max(share - breakAt, 0) * seconds
			local places: { CFrame } = {}
			for i, spot in spots do
				local out = spot * (1 + blown * 1.4) + V(0, 0, blown * (90 + i % 5 * 40))
				local ripple = if through
					then 0
					else math.sin(time * 6 - spot.Magnitude * 0.1) * 1.2
				local turn = CFrame.Angles(blown * (i % 3 - 1) * 2, blown * (i % 4 - 1.5), 0)
				places[i] = BASE * CFrame.new(out + V(0, 0, ripple)) * turn
			end
			Workspace:BulkMoveTo(shards, places, Enum.BulkMoveMode.FireCFrameChanged)
			for i, rig in gates do
				put(rig, CFrame.new(0, 0, 20 + i * 18) * CFrame.Angles(0, 0, time * 1.4 + i * 0.3))
				if share > 0.58 then
					Kit.fade(rig, 1)
				end
			end
			stage.tremble = if gone > 0 then math.exp(-1.4 * gone) else meet * 0.6
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Shadow
