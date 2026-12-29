--!strict
-- How every show starts: the DNA comes out of the machine, on every planet in its own street (see
-- Realm), is charged and trembles. Then it bursts, or it shoots up into space, where a story of
-- Show.Stories goes on.

local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Helix = require(script.Parent.Helix)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)

type Stage = Kit.Stage
type Act = Kit.Act
type Rig = Kit.Rig

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local FLOOR = Kit.FLOOR
local SMOOTH, NEON = Enum.Material.SmoothPlastic, Enum.Material.Neon
local CYLINDER = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.rad(90))

local Hatch = {}

local function between(from: number, to: number, share: number): number
	return from + (to - from) * share
end

---------------------------------------------------------------------------
-- Columns of light that shoot out of the ground

local COLUMN =
	{ { wide = 1, clear = 0 }, { wide = 1.9, clear = 0.55 }, { wide = 3.2, clear = 0.82 } }
local COLUMN_SECONDS = 0.95

type Column = { parts: { Part }, foot: Vector3, width: number, born: number }

local function newColumn(parent: Instance, foot: Vector3, width: number, realm: Realm.Realm): Column
	local parts: { Part } = {}
	for i in COLUMN do
		local tint = if i == 1 then realm.pale elseif i == 2 then realm.glow else realm.hot
		local part = Kit.part(parent, Vector3.one, tint)
		part.Shape = CYLINDER
		part.Transparency = 1
		parts[i] = part
	end
	return { parts = parts, foot = foot, width = width, born = os.clock() }
end

local function moveColumns(columns: { Column }, now: number)
	for index = #columns, 1, -1 do
		local column = columns[index]
		local share = (now - column.born) / COLUMN_SECONDS
		if share >= 1 then
			for _, part in column.parts do
				part:Destroy()
			end
			table.remove(columns, index)
			continue
		end
		local height = 110 * Kit.smooth(0, 0.14, share)
		local width = column.width
			* (1 - Kit.smooth(0.3, 1, share))
			* (0.4 + 0.6 * Kit.smooth(0, 0.1, share))
		for i, part in column.parts do
			local wide = math.max(width * COLUMN[i].wide, 0.05)
			part.Transparency = COLUMN[i].clear
			part.Size = V(math.max(height, 0.05), wide, wide)
			part.CFrame = BASE * CFrame.new(column.foot + V(0, height / 2, 0)) * STANDING
		end
	end
end

---------------------------------------------------------------------------
-- The DNA

-- The mouth of the fusion machine: a round base with rings of light and four claws around the DNA.
local function buildMachine(parent: Instance, realm: Realm.Realm)
	local rig = Kit.rig(parent)
	local dark = Color3.fromRGB(38, 40, 58)
	for i, layer in { { 30, 1.4 }, { 24, 1.4 }, { 18, 1.6 } } do
		local y = FLOOR + (i - 0.5) * 1.4
		local size = V(layer[2], layer[1], layer[1])
		Kit.solid(rig, size, CFrame.new(0, y, 0) * STANDING, dark, Enum.Material.Metal, CYLINDER)
		local lit = V(0.35, layer[1] + 0.5, layer[1] + 0.5)
		local ring = Kit.attach(rig, lit, CFrame.new(0, y, 0) * STANDING, realm.glow)
		ring.Shape = CYLINDER
	end
	local well =
		Kit.attach(rig, V(0.4, 11, 11), CFrame.new(0, FLOOR + 4.5, 0) * STANDING, realm.pale)
	well.Shape = CYLINDER
	for i = 1, 4 do
		local turn = CFrame.Angles(0, (i - 0.5) / 4 * TAU, 0)
		for piece = 1, 3 do
			local lean = (piece - 1) * 0.3
			local at = turn
				* CFrame.new(0, FLOOR + 2 + piece * 2.6, -13 - math.sin(piece * 0.9) * 1.6)
				* CFrame.Angles(lean, 0, 0)
			Kit.solid(rig, V(2.2, 3.2, 1.6), at, dark, Enum.Material.Metal)
			Kit.attach(rig, V(0.7, 2.4, 0.4), at * CFrame.new(0, 0, -0.85), realm.hot)
		end
	end
end

local ARMS, PIECES = 11, 6

type Fissure = { part: Part, core: Part, wide: number, long: number, piece: number }

-- The ground tears open around the machine, first invisible.
local function buildFissures(parent: Instance, realm: Realm.Realm, random: Random): { Fissure }
	local list: { Fissure } = {}
	for arm = 1, ARMS do
		local angle = (arm + random:NextNumber(-0.25, 0.25)) / ARMS * TAU
		local last = V(math.sin(angle) * 13, FLOOR + 0.1, math.cos(angle) * 13)
		for piece = 1, PIECES do
			angle += random:NextNumber(-0.4, 0.4)
			local step = 5 + piece * 2.4
			local point = last + V(math.sin(angle), 0, math.cos(angle)) * step
			local wide = random:NextNumber(1.6, 2.6)
			local place = BASE * CFrame.lookAt((last + point) / 2, point)
			local part = Kit.part(parent, V(0.05, 0.2, step + 1), realm.hot)
			part.CFrame, part.Transparency = place, 1
			local core =
				Kit.part(parent, V(0.05, 0.3, step + 0.6), realm.pale:Lerp(realm.glow, 0.5))
			core.CFrame, core.Transparency = place, 1
			table.insert(
				list,
				{ part = part, core = core, wide = wide, long = step, piece = piece }
			)
			last = point
		end
	end
	return list
end

local function openFissures(list: { Fissure }, share: number)
	for _, gap in list do
		local open = math.clamp(share * (PIECES + 1) - gap.piece * 0.75, 0, 1)
		if open <= 0 then
			continue
		end
		gap.part.Transparency, gap.core.Transparency = 0.1, 0
		local info =
			TweenInfo.new(0.25 + gap.piece * 0.06, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		local wide = gap.wide * open * (0.5 + share)
		TweenService:Create(gap.part, info, { Size = V(wide, 0.2, gap.long + 1) }):Play()
		TweenService:Create(gap.core, info, { Size = V(wide * 0.35, 0.3, gap.long + 0.6) }):Play()
	end
end

local function buildStreet(parent: Instance, realm: Realm.Realm, random: Random)
	local ground = Kit.part(parent, V(420, 2, 320), realm.ground)
	ground.Material, ground.Color = realm.material, realm.ground
	ground.CFrame = BASE * CFrame.new(0, FLOOR - 1, 90)
	local rig = Kit.rig(parent)
	for _, side in { -1, 1 } do
		for i = 0, 5 do
			local x = side * (31 + random:NextNumber(0, 6) + i * 2.5)
			local place = CFrame.new(x, FLOOR - 0.5, -6 + i * 23 + random:NextNumber(-4, 4))
				* CFrame.Angles(0, side * 0.3, 0)
			realm.build(rig, place, random:NextNumber(20, 34) + i * 3, random)
		end
	end
	-- One far away at the end of the street.
	realm.build(rig, CFrame.new(0, FLOOR - 0.5, 175), 62, random)
	Kit.lamp(parent, V(0, 2, -14), realm.glow, 60, 2.2)
	Kit.lamp(parent, V(-30, 10, 10), realm.hot, 60, 2)
	Kit.lamp(parent, V(30, 10, 10), realm.hot, 60, 2)
	Kit.lamp(parent, V(0, 14, 70), realm.hot, 60, 2)
end

local SIZES = { 0.7, 1.1, 1.5 } -- of the DNA after every charge
local ROCKS = 26
local LAUNCH = 0.45 -- share of the last seconds that belongs to the flight

-- `charges`: how often the DNA is charged, 1 to 3. Then it trembles for `burst` seconds and bursts,
-- or with `launch` it takes off and the camera is torn along.
function Hatch.grow(
	stage: Stage,
	realm: Realm.Realm,
	charges: number,
	each: number,
	burst: number,
	launch: boolean
): Act
	local seconds = charges * each + burst
	local random = Random.new()
	local dna: Helix.Dna
	local fissures: { Fissure }
	local columns: { Column } = {}
	local rocks: { BasePart } = {}
	local rockAt: { Vector3 } = {}
	local beams: Rig
	local dust: ParticleEmitter
	local charge, chargedAt = 0, 0
	local spin = 0
	local last = 0
	local nextWhite = 0
	local launched = false

	local function chargeUp(index: number, time: number)
		charge, chargedAt = index, time
		openFissures(fissures, index / #SIZES)
		dust:Emit(20 + index * 25)
		Score.play("charge", 0.6 + index * 0.13, 0.8 + index * 0.16)
		if index == 1 then
			Kit.hit(stage, 0.5)
			return
		end
		local power = index / 3
		for i = 1, 3 + index * 2 do
			local side = if i % 2 == 0 then 1 else -1
			local foot = V(side * random:NextNumber(12, 40), FLOOR, random:NextNumber(-8, 60))
			table.insert(columns, newColumn(stage.folder, foot, random:NextNumber(1, 2.6), realm))
		end
		table.insert(columns, newColumn(stage.folder, V(0, FLOOR, 5), 4 + index * 1.6, realm))
		Kit.hit(stage, 0.8 + power)
		Kit.wave(stage, V(0, FLOOR + 6, 0), realm.glow, 60 + index * 25, 0.7)
		Kit.speedLines(stage.root, realm.glow)
		Score.play("hit", 0.5 + power * 0.3)
		Score.play(realm.voice, 0.4 + power * 0.3)
	end

	return {
		seconds = seconds,
		begin = function()
			stage.sky = realm.sky
			stage.glow = 0.9
			Score.bed("lab")
			Score.rise(realm.rise, seconds, 0.8)
			buildStreet(stage.folder, realm, random)
			buildMachine(stage.folder, realm)
			fissures = buildFissures(stage.folder, realm, random)
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(0.05)
			for i = 1, ROCKS do
				local size = V(1, 1, 1) * random:NextNumber(0.5, 1.9)
				local rock = Kit.part(stage.folder, size, realm.glow)
				if i % 3 ~= 0 then
					rock.Material, rock.Color = realm.material, realm.ground:Lerp(WHITE, 0.12)
				end
				rocks[i] = rock
				local side = if i % 2 == 0 then 1 else -1
				rockAt[i] = V(
					side * random:NextNumber(9, 34),
					random:NextNumber(0, 40),
					random:NextNumber(-12, 45)
				)
			end
			beams = Kit.rig(stage.folder)
			for i = 1, 14 do
				local turn = CFrame.Angles(random:NextNumber(0, TAU), 0, i / 14 * TAU)
				local size = V(random:NextNumber(0.5, 1.6), 60, 0.4)
				Kit.attach(
					beams,
					size,
					turn * CFrame.new(0, 30, 0),
					if i % 2 == 0 then realm.pale else realm.glow
				)
			end
			Kit.fade(beams, 1)
			local well = Kit.part(stage.folder, V(18, 1, 18), BLACK)
			well.Transparency = 1
			well.CFrame = BASE * CFrame.new(0, FLOOR + 4, 0)
			dust = Kit.emitter(well, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(realm.pale, realm.hot),
				Rate = 45,
				Lifetime = NumberRange.new(0.8, 1.8),
				Speed = NumberRange.new(14, 34),
				SpreadAngle = Vector2.new(24, 24),
				Size = NumberSequence.new(1.4, 0),
			})
			stage.lift, stage.push, stage.orbit = -9, -4, -0.16
		end,
		update = function(_, time)
			local passed = math.max(time - last, 0)
			last = time
			local wanted = math.min(math.floor(time / each) + 1, charges)
			if wanted > charge then
				chargeUp(wanted, time)
			end
			local swell = Kit.smooth(0, 1, (time - charges * each) / burst)
			local since = time - chargedAt
			local before = if charge > 1 then SIZES[charge - 1] else 0.05
			local grown = between(before, SIZES[charge], math.max(Kit.overshoot(since / 0.42), 0))
			local shiver = swell * math.sin(time * 70) * 0.05
			grown *= 1 + math.sin(time * 9) * 0.02 + swell * 0.28 + shiver
			dna.model:ScaleTo(math.max(grown, 0.03))
			spin += passed * (1.4 + charge * 0.9 + swell * 16)
			local rest = FLOOR + 5.5 + Helix.HEIGHT * grown * 0.53
			local left = seconds - time
			local flight = if launch then math.clamp(1 - left / (burst * LAUNCH), 0, 1) else 0
			local high = rest + flight ^ 2.4 * 300
			dna.rig.hub.CFrame = BASE
				* CFrame.new(random:NextNumber(-1, 1) * swell * 0.5, high, 0)
				* CFrame.Angles(0, spin, math.sin(time * 2.2) * 0.05 * charge)
			if flight > 0 then
				if not launched then
					launched = true
					Score.play("launch")
					Kit.flash(stage, realm.pale, 0.25)
					Kit.hit(stage, 1.6)
					Kit.speedLines(stage.root, realm.pale)
					for i = 1, 3 do
						local foot = V((i - 2) * 9, FLOOR, 2)
						table.insert(columns, newColumn(stage.folder, foot, 9, realm))
					end
				end
				-- Thrown back into the neck, then pulled up behind it.
				local climb = flight ^ 3
				stage.eye = V(0, between(-7, 215, climb), between(-40, -26, climb))
				stage.look = V(0, between(rest, high + 25, math.min(flight * 2, 1)), 0)
				stage.lens = between(56, 96, flight)
				stage.roll = flight * 0.5
			end

			local places: { CFrame } = {}
			for i, at in rockAt do
				local speed = (0.5 + i % 5 * 0.25) * (charge + swell * 8)
				rockAt[i] = V(at.X, (at.Y + speed * passed) % 44, at.Z)
				places[i] = BASE
					* CFrame.new(at.X, FLOOR + rockAt[i].Y, at.Z)
					* CFrame.Angles(time * 0.7 + i, time * 0.5 + i, 0)
			end
			Workspace:BulkMoveTo(rocks, places, Enum.BulkMoveMode.FireCFrameChanged)
			moveColumns(columns, os.clock())

			stage.push = -4 + charge * 4 + swell * 7
			stage.orbit = (-0.16 + time / seconds * 0.5) * (if stage.mirror then -1 else 1)
			stage.lift = -9 + swell * 3
			stage.zoom = -swell * 9
			stage.tremble = (charge - 1) * 0.05 + swell * 0.55
			if swell > 0 then
				if time >= nextWhite then
					nextWhite = time + 0.05
					for i, part in dna.rig.parts do
						part.Material = NEON
						part.Color = dna.colors[i]:Lerp(realm.pale, math.min(swell * 1.4, 1))
					end
				end
				beams.hub.CFrame = BASE
					* CFrame.new(0, high, 0)
					* CFrame.Angles(time, time * 1.4, 0)
				Kit.fade(beams, 1 - Kit.smooth(0.15, 1, swell) * 0.75)
			end
		end,
		finish = function()
			stage.tremble, stage.zoom, stage.roll = 0, 0, 0
			stage.eye = nil
			Kit.flash(stage, realm.pale, if launch then 0.35 else 0.7)
			if launch then
				return
			end
			local at = V(0, 2, 0)
			Kit.hit(stage, 1.2 + charges * 0.3)
			Score.play("slam", 0.5 + charges * 0.12)
			Score.play(realm.voice, 0.6)
			Kit.wave(stage, at, realm.glow, 120, 0.8)
			Kit.burst(stage, at, 20 + charges * 12, 34 + charges * 9, function(i)
				local tint = dna.colors[(i * 7) % #dna.colors + 1]
				return Vector3.one * random:NextNumber(0.7, 1.7),
					tint,
					if i % 2 == 0 then SMOOTH else nil
			end)
		end,
	}
end

return Hatch
