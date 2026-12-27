--!strict
-- Scenes from the planets themselves, only if a parent comes from there: a volcano that erupts
-- and a thunderstorm that strikes its towers one by one.

local Bolt = require(script.Parent.Parent.Bolt)
local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Theme = Kit.Theme
type Rig = Kit.Rig
type Act = Kit.Act

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local FLOOR = Kit.FLOOR
local CYLINDER = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.rad(90))
local ROCK = Color3.fromRGB(52, 42, 46)
local METAL = Color3.fromRGB(38, 42, 62)
local SLATE = Enum.Material.Slate

local Homes = {}

-- The parent from this planet and the other one; the first one if both or none come from there.
local function order(stage: Stage, planet: string): (Theme, Theme)
	local a, b = stage.themes[1], stage.themes[2]
	if a.planet ~= planet and b.planet == planet then
		return b, a
	end
	return a, b
end

-- Column of light: a bright core inside of two pale layers.
local COLUMN = { { wide = 1, clear = 0 }, { wide = 1.7, clear = 0.5 }, { wide = 2.7, clear = 0.8 } }

local function buildColumn(parent: Instance, color: Color3): { Part }
	local layers: { Part } = {}
	for i in COLUMN do
		local part = Kit.part(parent, Vector3.one, color:Lerp(WHITE, if i == 1 then 0.7 else 0))
		part.Shape = CYLINDER
		part.Transparency = 1
		layers[i] = part
	end
	return layers
end

local function placeColumn(layers: { Part }, foot: Vector3, height: number, width: number)
	for i, part in layers do
		local look = COLUMN[i]
		part.Transparency = if width < 0.05 or height < 0.05 then 1 else look.clear
		local wide = math.max(width * look.wide, 0.05)
		part.Size = Vector3.new(math.max(height, 0.05), wide, wide)
		part.CFrame = BASE * CFrame.new(foot + Vector3.new(0, height / 2, 0)) * STANDING
	end
end

---------------------------------------------------------------------------
-- A volcano pushes out of the ground, spits, falls silent and blows itself apart

local LAYERS = 9
local LAYER_HEIGHT = 2.9
local CRATER = 5.5
local MOUNTAIN = Vector3.new(0, FLOOR - 4, 12) -- its foot
local RIVERS = 7
local BELCHES = { 0.22, 0.36, 0.48, 0.58, 0.66 } -- shares of the scene

local function mountainRadius(layer: number): number
	return CRATER + (1 - layer / LAYERS) ^ 1.5 * 21
end

function Homes.volcano(stage: Stage, seconds: number): Act
	local own, other = order(stage, "magma")
	local hot = own.glow:Lerp(Color3.fromRGB(255, 70, 20), 0.45)
	local mountain: Rig
	local rivers: { { Part } } = {}
	local lake: Part
	local column: { Part }
	local smoke: ParticleEmitter
	local fountain: ParticleEmitter
	local belched, silent, open = 0, false, false
	local belchAt = -10
	local nextBolt = 0
	local random = Random.new()
	local top = MOUNTAIN + Vector3.new(0, LAYERS * LAYER_HEIGHT, 0)

	return {
		seconds = seconds,
		begin = function()
			mountain = Kit.rig(stage.folder)
			for layer = 0, LAYERS - 1 do
				local radius = mountainRadius(layer)
				local lean = math.atan2(radius - mountainRadius(layer + 1), LAYER_HEIGHT)
				local count = math.ceil(radius * 0.7) + 5
				for i = 1, count do
					local angle = (i + layer % 2 / 2) / count * TAU
					if math.cos(angle) < -0.45 then
						continue -- nobody sees the back
					end
					local size = Vector3.new(
						TAU * radius / count * 1.2,
						LAYER_HEIGHT / math.cos(lean) * 1.15,
						random:NextNumber(2.4, 4)
					)
					local spot = CFrame.Angles(0, angle, 0)
						* CFrame.new(0, (layer + 0.5) * LAYER_HEIGHT, -radius)
						* CFrame.Angles(lean, random:NextNumber(-0.12, 0.12), 0)
					local tint = ROCK:Lerp(BLACK, random:NextNumber(0, 0.45))
					Kit.solid(mountain, size, spot, tint, SLATE)
				end
			end
			-- Rivers down the front; every other one in the colour of the other parent.
			for river = 1, RIVERS do
				local parts: { Part } = {}
				local angle = ((river - 0.5) / RIVERS - 0.5) * 2.5
				local tint = if river % 2 == 0 then other.glow else hot
				local last: Vector3? = nil
				for layer = LAYERS, 0, -1 do
					angle += random:NextNumber(-0.09, 0.09)
					local radius = mountainRadius(layer) + 1.9
					local point = Vector3.new(
						-math.sin(angle) * radius,
						layer * LAYER_HEIGHT + 0.6,
						-math.cos(angle) * radius
					)
					if last then
						local wide = random:NextNumber(0.7, 1.5)
						local part = Kit.bar(mountain, last, point, wide, tint)
						part.Transparency = 1
						table.insert(parts, part)
					end
					last = point
				end
				rivers[river] = parts
			end
			lake = Kit.part(stage.folder, Vector3.one, hot:Lerp(WHITE, 0.3))
			lake.Shape = CYLINDER
			column = buildColumn(stage.folder, hot)
			local mouth = Kit.part(stage.folder, Vector3.new(CRATER * 1.6, 1, CRATER * 1.6), BLACK)
			mouth.Transparency = 1
			mouth.CFrame = BASE * CFrame.new(top)
			smoke = Kit.emitter(mouth, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(hot:Lerp(BLACK, 0.35), Color3.fromRGB(45, 42, 55)),
				LightEmission = 0.15,
				Rate = 0,
				Lifetime = NumberRange.new(1.8, 2.8),
				Speed = NumberRange.new(9, 16),
				SpreadAngle = Vector2.new(18, 18),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-25, 25),
				Size = NumberSequence.new(7, 20),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.6),
					NumberSequenceKeypoint.new(0.3, 0.35),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			fountain = Kit.emitter(mouth, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(WHITE, hot),
				Rate = 0,
				Lifetime = NumberRange.new(1, 1.8),
				Speed = NumberRange.new(20, 38),
				SpreadAngle = Vector2.new(26, 26),
				Acceleration = Vector3.new(0, -34, 0),
				Size = NumberSequence.new(1.8, 0.4),
			})
			Kit.lamp(stage.folder, Vector3.new(-18, 12, -28), own.glow:Lerp(WHITE, 0.5), 60, 2.2)
			Kit.lamp(stage.folder, Vector3.new(0, top.Y + 4, 2), hot, 45, 4)
			Kit.boom("rocks", 1)
			Kit.boom("eruption", 0.4)
		end,
		update = function(share, time)
			local risen = Kit.smooth(0, 0.18, share)
			local swell = Kit.smooth(0.7, 1, share)
			local shake = (if risen < 1 then 0.35 else 0.05) + swell ^ 2 * 0.5
			local jitter = Vector3.new(math.noise(time * 15, 3), 0, math.noise(time * 15, 8))
				* shake
			local sunk = Vector3.new(0, (risen - 1) * LAYERS * LAYER_HEIGHT * 1.1, 0)
			mountain.hub.CFrame = BASE
				* CFrame.new(MOUNTAIN + sunk + jitter)
				* CFrame.Angles(0, math.sin(share * 3) * 0.08, 0)
			lake.Size = Vector3.new(0.8, CRATER * 2, CRATER * 2)
			lake.CFrame = BASE * CFrame.new(top + sunk + jitter - Vector3.new(0, 0.4, 0)) * STANDING

			for index, river in rivers do
				local shown = Kit.smooth(0.18 + index % 3 * 0.05, 0.62, share) * #river
				for i, part in river do
					part.Transparency = 1 - math.clamp(shown - i + 1, 0, 1)
				end
			end

			local wanted = BELCHES[belched + 1]
			if wanted and share >= wanted then
				belched += 1
				belchAt = time
				local power = belched / #BELCHES
				Kit.boom("eruption", 0.5 + power * 0.5)
				Kit.hit(stage, 0.7 + power * 0.9)
				Kit.wave(stage, top, hot, 26 + power * 24, 0.6)
				fountain:Emit(20 + belched * 8)
				Kit.burst(stage, top, 7 + belched, 36 + power * 20, function(i)
					if i % 2 == 0 then
						return Vector3.one * random:NextNumber(0.8, 2), ROCK, SLATE
					end
					return Vector3.one * random:NextNumber(0.6, 1.4), hot
				end)
			end
			local puff = math.exp(-3 * (time - belchAt))

			if not silent and share >= 0.72 then
				silent = true
				Kit.boom("collapse", 0.8)
				Kit.boom("growl", 0.6)
			end
			if not open and share >= 0.84 then
				open = true
				Kit.boom("eruption", 1.2)
				Kit.hit(stage, 2)
				Kit.wave(stage, top, own.glow, 60, 0.7)
				Kit.speedLines(stage.root, hot)
			end
			smoke.Rate = if silent then 0 else 6 + risen * 12 + puff * 20
			if open then
				local since = (share - 0.84) / 0.16
				local width = 4 * Kit.overshoot(since / 0.25) + since * 4
				placeColumn(column, top, 70, width + math.sin(time * 36) * 0.4)
				fountain.Rate = 130
			else
				placeColumn(column, top, puff * 16, puff * 2.6)
				fountain.Rate = if silent then 0 else risen * (25 + puff * 60)
			end
			-- Volcanic lightning in the cloud of ash.
			if other.electric and not silent and share > 0.25 and time >= nextBolt then
				nextBolt = time + 0.4
				local from = top + Vector3.new(random:NextNumber(-12, 12), 17, 2)
				local to = top + Vector3.new(random:NextNumber(-7, 7), 3, -2)
				Bolt.draw(BASE * from, BASE * to, {
					width = 0.3,
					color = other.glow,
					seconds = 0.3,
					branches = 1,
					halo = true,
				})
			end
			stage.tremble = if risen < 1
				then 0.3
				elseif open then 0.6
				elseif silent then swell * 0.15
				else 0.08
			stage.push = share * 7 + swell * 4
			stage.orbit = (share - 0.5) * 0.3
		end,
		finish = function()
			local middle = Vector3.new(0, -4, 6)
			Kit.impact(stage, 0.35)
			Kit.flash(stage, hot:Lerp(WHITE, 0.5), 0.7)
			Kit.speedLines(stage.root, own.glow)
			Kit.boom("eruption", 1.3)
			Kit.boom("rocks", 1.2)
			Kit.boom("bang", 1)
			Kit.hit(stage, 3)
			Kit.wave(stage, middle, hot, 150, 0.9)
			Kit.wave(stage, middle, stage.color, 100, 0.7)
			Kit.burst(stage, middle, 84, 90, function(i)
				if i % 2 == 0 then
					local size = Vector3.one * random:NextNumber(1.2, 4)
					return size, ROCK:Lerp(BLACK, random:NextNumber(0, 0.4)), SLATE
				end
				local tint = if i % 3 == 0 then other.glow else hot
				return Vector3.new(0.7, 0.7, random:NextNumber(1, 4)), tint
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- The storm strikes six towers one after the other; together they feed the last lightning

local STRIKES = { 0.1, 0.26, 0.4, 0.51, 0.6, 0.67 } -- shares of the scene, one for every tower
local TOWER_HEIGHT = 13
local ORB = Vector3.new(0, -3, 6)
local EYE_OF_STORM = Vector3.new(0, 25, 14)

type Tower = { coils: { Part }, tip: Vector3, theme: Theme }

function Homes.tempest(stage: Stage, seconds: number): Act
	local own, other = order(stage, "electro")
	local towers: { Tower } = {}
	local eye: Rig
	local orb: Part
	local shell: Rig
	local column: { Part }
	local rain: ParticleEmitter
	local lit = 0
	local still, falling = false, false
	local nextArc = 0
	local random = Random.new()

	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, own.glow)
			for i in STRIKES do
				-- Left, right, left, ... from the back to the front.
				local side = if i % 2 == 0 then -1 else 1
				local row = (i - 1) // 2
				local foot = Vector3.new(side * (15 + row * 6), FLOOR, 24 - row * 13)
				local theme = if i % 4 < 2 then own else other
				local rig = Kit.rig(stage.folder)
				rig.hub.CFrame = BASE * CFrame.new(foot)
				Kit.solid(rig, Vector3.new(6, 1.6, 6), CFrame.new(0, 0.8, 0), METAL)
				local shaft = CFrame.new(0, TOWER_HEIGHT / 2, 0)
				Kit.solid(rig, Vector3.new(2, TOWER_HEIGHT, 2), shaft, METAL)
				local coils: { Part } = {}
				for ring = 1, 5 do
					local wide = 4.6 - ring * 0.45
					local at = CFrame.new(0, 1 + ring * 2.1, 0)
					local size = Vector3.new(wide, 0.7, wide)
					table.insert(coils, Kit.attach(rig, size, at, theme.glow))
				end
				local tip = CFrame.new(0, TOWER_HEIGHT + 1, 0)
				table.insert(coils, Kit.attach(rig, Vector3.one * 2.6, tip, theme.glow, true))
				for _, coil in coils do
					coil.Transparency = 1
				end
				towers[i] = {
					coils = coils,
					tip = foot + Vector3.new(0, TOWER_HEIGHT + 1, 0),
					theme = theme,
				}
			end

			-- The clouds turn around the glowing eye of the storm.
			eye = Kit.rig(stage.folder)
			Kit.ring(eye, CFrame.identity, 9, 0.8, { own.glow, other.glow }, 32)
			Kit.ring(eye, CFrame.new(0, 1.5, 0), 6.5, 1.4, { own.accent, own.glow }, 28)
			local disc = Kit.attach(eye, Vector3.new(74, 3, 40), CFrame.new(0, 2, 0), BLACK)
			disc.Transparency = 1
			Kit.emitter(disc, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(Color3.fromRGB(70, 78, 112), own.glow:Lerp(BLACK, 0.7)),
				LightEmission = 0.1,
				Rate = 38,
				Lifetime = NumberRange.new(1.6, 2.6),
				Speed = NumberRange.new(0, 2),
				LockedToPart = true,
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-20, 20),
				Size = NumberSequence.new(13, 18),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.2, 0.3),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}):Emit(30)
			local sky = Kit.part(stage.folder, Vector3.new(90, 1, 40), BLACK)
			sky.Transparency = 1
			sky.CFrame = BASE * CFrame.new(0, 26, 4)
			rain = Kit.emitter(sky, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(own.glow:Lerp(WHITE, 0.4)),
				Rate = 90,
				Lifetime = NumberRange.new(0.8),
				Speed = NumberRange.new(55),
				EmissionDirection = Enum.NormalId.Bottom,
				Orientation = Enum.ParticleOrientation.FacingCameraWorldUp,
				Squash = NumberSequence.new(3.5),
				Size = NumberSequence.new(0.35),
				Transparency = NumberSequence.new(0.4),
			})
			orb = Kit.part(stage.folder, Vector3.one, WHITE, true)
			shell = Kit.rig(stage.folder)
			Kit.ring(shell, CFrame.identity, 6, 0.6, { own.glow, WHITE }, 32)
			Kit.ring(shell, Kit.UPRIGHT, 7.2, 0.5, { other.glow, stage.color }, 32)
			column = buildColumn(stage.folder, own.glow)
			Kit.lamp(stage.folder, Vector3.new(-16, 14, -26), own.glow:Lerp(WHITE, 0.6), 60, 2.2)
			Kit.boom("charge", 0.8)
			Kit.boom("thunder", 0.4)
		end,
		update = function(share, time)
			eye.hub.CFrame = BASE
				* CFrame.new(EYE_OF_STORM)
				* CFrame.Angles(math.rad(-22), 0, 0)
				* CFrame.Angles(0, time * 0.6 + share ^ 2 * 8, 0)
			local wanted = STRIKES[lit + 1]
			if wanted and share >= wanted then
				lit += 1
				local tower = towers[lit]
				for _, coil in tower.coils do
					coil.Transparency = 0
				end
				Bolt.draw(BASE * EYE_OF_STORM, BASE * tower.tip, {
					width = 0.8,
					color = tower.theme.glow,
					seconds = 0.45,
					branches = 3,
					halo = true,
				})
				Kit.boom("thunder", 0.6 + lit / #towers * 0.6)
				Kit.hit(stage, 0.7 + lit / #towers)
				Kit.wave(stage, tower.tip, tower.theme.glow, 22, 0.5)
				Kit.burst(stage, tower.tip, 9, 34, function()
					return Vector3.new(0.3, 0.3, random:NextNumber(1, 2.6)), tower.theme.glow
				end)
			end

			-- Every tower that has been struck feeds the ball in the middle.
			local charge = lit / #towers
			local size = 1 + charge * 6.5 + math.sin(time * 15) * 0.35 * charge
			orb.Size = Vector3.one * size
			orb.CFrame = BASE * CFrame.new(ORB)
			orb.Color = Kit.dim(WHITE:Lerp(stage.color, share * 0.6))
			orb.Transparency = if lit > 0 then 0 else 1
			shell.hub.CFrame = BASE
				* CFrame.new(ORB)
				* CFrame.Angles(time * 1.2, time * 1.9, time * 0.8)
			Kit.fade(shell, 1 - math.min(charge * 1.5, 1))

			if not still and share >= 0.74 then
				-- Silence: even the rain hangs in the air.
				still = true
				rain.TimeScale = 0.04
				Kit.boom("collapse", 0.8)
			end
			if not falling and share >= 0.86 then
				falling = true
				rain.TimeScale = 1
				Kit.boom("thunder", 1.4)
				Kit.hit(stage, 2.2)
				Kit.wave(stage, ORB, own.glow, 60, 0.7)
				Kit.speedLines(stage.root, own.glow)
			end
			if lit > 0 and (falling or not still) and time >= nextArc then
				nextArc = time + 0.1
				local tower = towers[random:NextInteger(1, lit)]
				Bolt.draw(BASE * tower.tip, BASE * (ORB + random:NextUnitVector() * size / 2), {
					width = 0.2 + charge * 0.2,
					color = tower.theme.glow,
					seconds = 0.2,
					halo = true,
				})
			end
			if falling then
				local since = (share - 0.86) / 0.14
				local width = 2.4 * Kit.overshoot(since / 0.25) + since * 4
				placeColumn(column, ORB, 70, width + math.sin(time * 40) * 0.3)
			end
			stage.tremble = if falling then 0.6 elseif still then 0 else share ^ 2 * 0.25
			stage.push = share * 9
			stage.orbit = math.sin(share * 4) * 0.14
		end,
		finish = function()
			Kit.impact(stage, 0.35)
			Kit.flash(stage, WHITE, 0.7)
			Kit.speedLines(stage.root, own.glow)
			Kit.boom("thunder", 1.3)
			Kit.boom("bang", 1.1)
			Kit.hit(stage, 3)
			Kit.wave(stage, ORB, own.glow, 150, 0.9)
			Kit.wave(stage, ORB, stage.color, 100, 0.7)
			Kit.burst(stage, ORB, 80, 90, function(i)
				if i % 4 == 0 then
					return Vector3.one * random:NextNumber(1, 2.6), METAL, Enum.Material.Metal
				end
				local tint = if i % 3 == 0 then other.glow else own.glow
				return Vector3.new(0.35, 0.35, random:NextNumber(1.5, 5)), tint
			end)
		end,
	}
end

return Homes
