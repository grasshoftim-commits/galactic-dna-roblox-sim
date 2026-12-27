--!strict
-- Louder scenes for the middle rarities: a storm in the lab, a melting pot, a cage that bursts.

local Bolt = require(script.Parent.Parent.Bolt)
local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Act = Kit.Act

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local CYLINDER = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.rad(90))
local METAL = Color3.fromRGB(38, 42, 62)
local STONE = Color3.fromRGB(46, 38, 44)
local SLATE = Enum.Material.Slate
local FLOOR = Kit.FLOOR

local Wild = {}

---------------------------------------------------------------------------
-- A thunderstorm inside the lab feeds a ball of energy between two coils

function Wild.storm(stage: Stage, seconds: number): Act
	local tips: { Vector3 } = {}
	local ball: Part
	local shell: Rig
	local nextBolt, nextArc, struck = 0.3, 0, 0
	local random = Random.new()
	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, stage.color)
			for index, theme in stage.themes do
				local side = if index == 1 then 1 else -1
				local coil = Kit.rig(stage.folder)
				coil.hub.CFrame = BASE * CFrame.new(side * 23, FLOOR, 6)
				Kit.solid(coil, Vector3.new(11, 2.5, 11), CFrame.new(0, 1, 0), METAL)
				Kit.solid(coil, Vector3.new(8, 2, 8), CFrame.new(0, 3.2, 0), METAL)
				Kit.solid(coil, Vector3.new(3, 18, 3), CFrame.new(0, 12, 0), METAL)
				for i = 1, 6 do
					local wide = 6.4 - i * 0.45
					local at = CFrame.new(0, 4 + i * 2.5, 0)
					local tint = theme.glow:Lerp(theme.accent, i / 6)
					Kit.attach(coil, Vector3.new(wide, 0.9, wide), at, tint)
				end
				Kit.attach(coil, Vector3.one * 5, CFrame.new(0, 23, 0), theme.glow, true)
				tips[index] = Vector3.new(side * 23, FLOOR + 23, 6)
			end
			local cloud = Kit.part(stage.folder, Vector3.new(90, 5, 24), BLACK)
			cloud.Transparency = 1
			cloud.CFrame = BASE * CFrame.new(0, 24, 12)
			Kit.emitter(cloud, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(
					Color3.fromRGB(80, 85, 115),
					stage.color:Lerp(BLACK, 0.7)
				),
				LightEmission = 0.1,
				Rate = 55,
				Lifetime = NumberRange.new(1.6, 2.6),
				Speed = NumberRange.new(1, 3),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-20, 20),
				Size = NumberSequence.new(13, 18),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.25),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}):Emit(40)
			Kit.emitter(cloud, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(Color3.fromRGB(150, 190, 255)),
				Rate = 130,
				Lifetime = NumberRange.new(0.7),
				Speed = NumberRange.new(60),
				EmissionDirection = Enum.NormalId.Bottom,
				Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Squash = NumberSequence.new(3.5),
				Size = NumberSequence.new(0.35),
				Transparency = NumberSequence.new(0.4),
			})
			ball = Kit.part(stage.folder, Vector3.one, WHITE, true)
			shell = Kit.rig(stage.folder)
			Kit.ring(shell, CFrame.identity, 7, 0.7, { stage.color, WHITE }, 36)
			Kit.ring(shell, Kit.UPRIGHT, 8.4, 0.5, { stage.themes[1].glow, stage.color }, 36)
			Kit.boom("charge", 0.8)
		end,
		update = function(share, time)
			local size = 2 + share * 7
			ball.Size = Vector3.one * (size + math.sin(time * 16) * 0.4)
			ball.CFrame = BASE * CFrame.new(0, 0, 0)
			ball.Color = Kit.dim(WHITE:Lerp(stage.color, share))
			shell.hub.CFrame = BASE * CFrame.Angles(time * 1.3, time * 2, time * 0.7)
			if time >= nextArc then
				nextArc = time + 0.09
				local tip = tips[random:NextInteger(1, #tips)]
				local theme = if tip.X > 0 then stage.themes[1] else stage.themes[2]
				Bolt.draw(BASE * tip, BASE * (random:NextUnitVector() * size * 0.5), {
					width = 0.22 + share * 0.2,
					color = theme.glow,
					seconds = 0.2,
					halo = true,
				})
			end
			if time >= nextBolt then
				-- Lightning from the cloud, never more than three in a second.
				nextBolt = time + math.max(0.75 - share * 0.4, 0.36)
				struck += 1
				local goal = if struck % 3 == 0 then Vector3.zero else tips[struck % 2 + 1]
				local from = Vector3.new(goal.X * 0.6 + random:NextNumber(-12, 12), 27, 12)
				Bolt.draw(BASE * from, BASE * goal, {
					width = 0.7,
					color = stage.color:Lerp(WHITE, 0.4),
					seconds = 0.4,
					branches = 3,
					halo = true,
				})
				Kit.boom("thunder", 0.5 + share * 0.5)
				Kit.hit(stage, 0.4 + share * 0.8)
			end
			stage.tremble = share ^ 2 * 0.3
			stage.push = share * 10
			stage.orbit = math.sin(share * 4) * 0.12
		end,
		finish = function()
			Kit.impact(stage, 0.3)
			Kit.flash(stage, WHITE, 0.6)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("thunder", 1.2)
			Kit.boom("bang", 0.8)
			Kit.hit(stage, 2)
			Kit.wave(stage, Vector3.zero, stage.color, 110, 0.8)
			Kit.burst(stage, Vector3.zero, 60, 75, function(i)
				local theme = stage.themes[i % 2 + 1]
				local size = Vector3.new(0.35, 0.35, 1.5 + i % 4)
				return size, if i % 3 == 0 then stage.color else theme.glow
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- A ladle pours glowing metal into a pit; claws of stone rise out of it

local PIT = 17

function Wild.magma(stage: Stage, seconds: number): Act
	local ladle: Rig
	local stream: { Part } = {}
	local pool: Part
	local steam: ParticleEmitter
	local claws: { Rig } = {}
	local a, b = stage.themes[1], stage.themes[2]
	local hot = (if a.electric then b else a).glow:Lerp(stage.color, 0.35)
	local growled = false
	return {
		seconds = seconds,
		begin = function()
			ladle = Kit.rig(stage.folder)
			for i = 1, 12 do
				local turn = CFrame.Angles(0, i / 12 * TAU, 0)
				local plate = turn * CFrame.new(0, 0, -7) * CFrame.Angles(math.rad(-8), 0, 0)
				Kit.solid(ladle, Vector3.new(4.2, 11, 1.4), plate, METAL, Enum.Material.Metal)
				Kit.attach(ladle, Vector3.new(4.4, 0.7, 1.7), plate * CFrame.new(0, 3.4, 0), hot)
			end
			local inside = Kit.attach(
				ladle,
				Vector3.new(9, 12.5, 12.5),
				CFrame.new(0, 0.3, 0) * STANDING,
				hot:Lerp(WHITE, 0.35)
			)
			inside.Shape = CYLINDER
			for i, wide in { 3, 4.8, 7 } do
				local tint = if i == 1 then hot:Lerp(WHITE, 0.7) else hot
				local layer = Kit.part(stage.folder, Vector3.new(0.05, wide, wide), tint)
				layer.Shape = CYLINDER
				layer.Transparency = ({ 0, 0.45, 0.78 })[i]
				table.insert(stream, layer)
			end
			local rim = Kit.rig(stage.folder)
			rim.hub.CFrame = BASE * CFrame.new(0, FLOOR, 0)
			local random = Random.new()
			for i = 1, 22 do
				local turn = CFrame.Angles(0, i / 22 * TAU, 0)
				local high = random:NextNumber(4, 8.5)
				local size = Vector3.new(5.6, high, random:NextNumber(4, 6))
				local spot = turn
					* CFrame.new(0, high / 2 - 3, -PIT - 1.6)
					* CFrame.Angles(random:NextNumber(-0.2, 0.2), 0, random:NextNumber(-0.12, 0.12))
				Kit.solid(rim, size, spot, STONE:Lerp(BLACK, random:NextNumber(0, 0.35)), SLATE)
			end
			pool = Kit.part(stage.folder, Vector3.new(1, PIT * 2, PIT * 2), hot)
			pool.Shape = CYLINDER
			steam = Kit.emitter(pool, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(WHITE, hot),
				Rate = 50,
				Lifetime = NumberRange.new(0.8, 1.6),
				Speed = NumberRange.new(8, 22),
				EmissionDirection = Enum.NormalId.Right,
				SpreadAngle = Vector2.new(22, 22),
				Size = NumberSequence.new(1.3, 0.2),
			})
			-- Five claws around the middle, bent inwards.
			for i = 1, 5 do
				local claw = Kit.rig(stage.folder)
				local at, lean = CFrame.identity, 0
				for piece = 1, 5 do
					local wide = 4.4 - piece * 0.72
					lean = -0.24
					at = at * CFrame.Angles(lean, 0, 0) * CFrame.new(0, 3.1, 0)
					local size = Vector3.new(wide, 3.6, wide)
					if piece == 5 then
						Kit.attach(claw, size, at, stage.color:Lerp(WHITE, 0.25))
					else
						Kit.solid(claw, size, at, STONE, SLATE)
						local seam = at * CFrame.new(0, 1.8, 0)
						Kit.attach(claw, Vector3.new(wide * 0.86, 0.5, wide * 0.86), seam, hot)
					end
				end
				claws[i] = claw
			end
			Kit.lamp(stage.folder, Vector3.new(0, -6, -22), hot, 60, 4)
			Kit.boom("pour", 1.2)
			Kit.boom("eruption", 0.4)
		end,
		update = function(share, time)
			local tilt = Kit.smooth(0.02, 0.25, share) * 1.45
			local away = Kit.smooth(0.66, 0.85, share)
			ladle.hub.CFrame = BASE
				* CFrame.new(11 + away * 34, 17 + away * 12, 0)
				* CFrame.Angles(0, 0, tilt * (1 - away))
			local level = FLOOR - 3 + Kit.smooth(0.2, 0.7, share) * 6
			pool.CFrame = BASE * CFrame.new(0, level, 0) * STANDING
			pool.Color = Kit.dim(hot:Lerp(stage.color, Kit.smooth(0.5, 1, share)))
			steam.Rate = 40 + share * 160
			local top = 17 - Kit.smooth(0.64, 0.74, share) ^ 2 * (17 - level)
			local bottom = 17 - Kit.smooth(0.18, 0.3, share) ^ 2 * (17 - level)
			for i, layer in stream do
				local long = math.max(top - bottom, 0.05)
				local wide = ({ 3, 4.8, 7 })[i] * (1 + math.sin(time * 17 + i) * 0.08)
				layer.Size = Vector3.new(long, wide, wide)
				layer.CFrame = BASE * CFrame.new(2.6, (top + bottom) / 2, 0) * STANDING
				layer.Transparency = if long < 0.2 then 1 else ({ 0, 0.45, 0.78 })[i]
			end
			local rise = Kit.smooth(0.55, 0.92, share)
			if rise > 0 and not growled then
				growled = true
				Kit.boom("growl", 1)
				Kit.boom("rocks", 0.7)
			end
			for i, claw in claws do
				local wait = math.clamp(rise * 1.6 - i * 0.12, 0, 1)
				claw.hub.CFrame = BASE
					* CFrame.new(0, level - 17 + wait * 17, 0)
					* CFrame.Angles(0, i / 5 * TAU + 0.3, 0)
					* CFrame.new(0, 0, 12)
					* CFrame.Angles(math.sin(time * 5 + i) * 0.05 + 0.5 - rise * 0.3, 0, 0)
			end
			stage.tremble = 0.05 + rise * 0.3
			stage.push = share * 7
			stage.orbit = (share - 0.5) * 0.35
		end,
		finish = function()
			Kit.impact(stage, 0.25)
			Kit.flash(stage, hot:Lerp(WHITE, 0.4), 0.6)
			Kit.boom("eruption", 1.1)
			Kit.boom("rocks", 1)
			Kit.hit(stage, 2.2)
			Kit.wave(stage, Vector3.new(0, -8, 0), hot, 110, 0.8)
			Kit.burst(stage, Vector3.new(0, -8, 0), 64, 70, function(i)
				if i % 2 == 0 then
					return Vector3.one * (0.8 + i % 5 * 0.3),
						if i % 4 == 0 then stage.color else hot
				end
				return Vector3.one * (1 + i % 3 * 0.7), STONE, SLATE
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- Something rages in a cage until the bars give way

local BARS, CAGE, CAGE_HEIGHT = 18, 11, 24

function Wild.cage(stage: Stage, seconds: number): Act
	local bars: { Rig } = {}
	local bends: { number } = {}
	local lids: { Rig } = {}
	local beast: Rig
	local eyes: { Part } = {}
	local hits = 0
	local hitAt = -10
	local toward = Vector3.zero
	local HITS = math.clamp(math.round(seconds), 3, 6)
	local random = Random.new()
	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, stage.themes[1].glow)
			for i = 1, BARS do
				local rig = Kit.rig(stage.folder)
				-- The hub is at the foot, so that a bar bends outwards.
				local shape = Vector3.new(CAGE_HEIGHT, 1.5, 1.5)
				local up = CFrame.new(0, CAGE_HEIGHT / 2, 0) * STANDING
				Kit.solid(
					rig,
					shape,
					up,
					Color3.fromRGB(105, 112, 135),
					Enum.Material.Metal,
					CYLINDER
				)
				for _, y in { 5, CAGE_HEIGHT - 5 } do
					local cuff = CFrame.new(0, y, 0)
					Kit.attach(rig, Vector3.new(1.9, 0.6, 1.9), cuff, stage.themes[i % 2 + 1].glow)
				end
				bars[i], bends[i] = rig, 0
			end
			for i, y in { FLOOR, FLOOR + CAGE_HEIGHT } do
				local lid = Kit.rig(stage.folder)
				local size = Vector3.new(2.4, CAGE * 2 + 4, CAGE * 2 + 4)
				Kit.solid(lid, size, STANDING, METAL, Enum.Material.Metal, CYLINDER)
				Kit.ring(lid, CFrame.new(0, 1.25, 0), CAGE + 1, 0.6, { stage.color, WHITE }, 40)
				Kit.ring(lid, CFrame.new(0, -1.25, 0), CAGE + 1, 0.6, { stage.color, WHITE }, 40)
				lid.hub.CFrame = BASE * CFrame.new(0, y, 0)
				lids[i] = lid
			end
			beast = Kit.rig(stage.folder)
			local dark = stage.color:Lerp(BLACK, 0.72)
			-- A jagged lump of shadow with burning eyes.
			for _ = 1, 26 do
				local out = random:NextUnitVector() * random:NextNumber(1, 5.2)
				local size = Vector3.one * random:NextNumber(2.4, 4.6)
				local turn = CFrame.Angles(random:NextNumber(0, 3), random:NextNumber(0, 3), 0)
				Kit.attach(beast, size, CFrame.new(out) * turn, dark)
			end
			for _, side in { -1, 1 } do
				local place = CFrame.new(side * 2.8, 1.6, -7.6) * CFrame.Angles(0, 0, side * 0.35)
				local bright = stage.color
				table.insert(eyes, Kit.attach(beast, Vector3.new(4, 1.9, 0.4), place, bright))
				Kit.attach(beast, Vector3.new(0.7, 1.9, 0.5), place * CFrame.new(0, 0, -0.1), BLACK)
			end
			Kit.emitter(beast.hub, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(stage.color:Lerp(BLACK, 0.4), BLACK),
				LightEmission = 0.4,
				Rate = 60,
				Lifetime = NumberRange.new(0.6, 1.1),
				Speed = NumberRange.new(3, 7),
				SpreadAngle = Vector2.new(180, 180),
				Size = NumberSequence.new(6, 2),
				Transparency = NumberSequence.new(0.5, 1),
			})
			Kit.lamp(stage.folder, Vector3.new(-16, 14, -26), WHITE, 60, 2)
			Kit.boom("growl", 0.9)
		end,
		update = function(share, time)
			local wanted = math.min(math.floor(share * (HITS + 1)), HITS)
			if wanted > hits then
				hits = wanted
				hitAt = time
				-- Mostly towards the camera, where everybody sees it.
				local angle = random:NextNumber(-1.1, 1.1)
				toward = Vector3.new(math.sin(angle), 0, -math.cos(angle))
				Kit.boom("steel", 0.8 + hits / HITS * 0.6)
				if hits == HITS or hits % 2 == 1 then
					Kit.boom("growl", 0.7 + hits / HITS * 0.5)
				end
				Kit.hit(stage, 0.5 + hits / HITS)
				Kit.burst(stage, toward * CAGE + Vector3.new(0, -4, 0), 10, 45, function()
					return Vector3.new(0.25, 0.25, 1.6), Color3.fromRGB(255, 220, 130)
				end)
			end
			local since = time - hitAt
			local lunge = math.exp(-6 * since) * math.min(since * 25, 1)
			beast.hub.CFrame = BASE
				* CFrame.new(toward * lunge * 8)
				* CFrame.new(math.sin(time * 2.2) * 2, -4 + math.sin(time * 3.1), 0)
				* CFrame.Angles(0, -toward.X * lunge * 0.6, math.sin(time * 9) * 0.06)
			for i, rig in bars do
				local angle = (i + 0.5) / BARS * TAU
				local out = Vector3.new(math.sin(angle), 0, math.cos(angle))
				local goal = math.max(out:Dot(toward), 0) ^ 3 * hits / HITS * 0.34
				bends[i] = math.max(bends[i], goal * math.min(since * 12, 1))
				local shake = math.sin(time * 60 + i) * lunge * 0.02
				rig.hub.CFrame = BASE
					* CFrame.new(out * CAGE + Vector3.new(0, FLOOR, 0))
					* CFrame.Angles(0, angle, 0)
					* CFrame.Angles(bends[i] + shake, 0, 0)
			end
			local jump = lunge * hits / HITS * 2.4
			lids[2].hub.CFrame = BASE
				* CFrame.new(0, FLOOR + CAGE_HEIGHT + jump, 0)
				* CFrame.Angles(toward.Z * lunge * 0.12, 0, -toward.X * lunge * 0.12)
			for _, eye in eyes do
				eye.Color = Kit.dim(stage.color:Lerp(WHITE, lunge * 0.4))
			end
			stage.tremble = share ^ 2 * 0.18
			stage.push = share * 11
			stage.orbit = math.sin(share * 5) * 0.1
		end,
		finish = function()
			Kit.impact(stage, 0.3)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.6), 0.5)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("steel", 1.5)
			Kit.boom("bang", 0.8)
			Kit.boom("roar", 1.1)
			Kit.hit(stage, 2.6)
			Kit.wave(stage, Vector3.new(0, -4, 0), stage.color, 100, 0.7)
			Kit.burst(stage, Vector3.new(0, -4, 0), 50, 85, function(i)
				if i % 2 == 0 then
					local long = Vector3.new(1.2, 1.2, 5 + i % 5 * 2)
					return long, Color3.fromRGB(105, 112, 135), Enum.Material.Metal
				end
				return Vector3.new(0.4, 0.4, 2.4), stage.color
			end)
		end,
	}
end

return Wild
