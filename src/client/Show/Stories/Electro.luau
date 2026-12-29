--!strict
-- Three stories from the electric planet: a pulsar out of control, a jump through hyperspace, and
-- a galaxy full of lightning. See Show.Director for how they are told.

local Show = script.Parent.Parent
local Bolt = require(Show.Parent.Bolt)
local Cosmos = require(Show.Cosmos)
local Director = require(Show.Director)
local Helix = require(Show.Helix)
local Kit = require(Show.Kit)
local Realm = require(Show.Realm)
local Score = require(Show.Score)

type Story = Director.Story

local V = Vector3.new
local ZERO = Vector3.zero
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local smooth = Kit.smooth

local VIOLET = Color3.fromRGB(165, 70, 255)
local PINK = Color3.fromRGB(255, 70, 210)
local TEAL = Color3.fromRGB(40, 255, 220)

local Electro = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function bolt(from: Vector3, to: Vector3, width: number, color: Color3)
	Bolt.draw(BASE * from, BASE * to, {
		width = width,
		color = Kit.dim(color),
		seconds = 0.28,
		branches = 3,
		halo = true,
	})
end

---------------------------------------------------------------------------
-- A tiny dead star spins faster and faster, its beams cut through space, then it tears apart.

function Electro.pulsar(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local random = Random.new()
	local star: Cosmos.Orb
	local field: Kit.Rig
	local beams: Kit.Rig
	local disc: Cosmos.Swarm
	local debris: Cosmos.Globe
	local shocks: { Cosmos.Shock } = {}
	local angle, last = 0, 0
	local nextBolt = 0
	local BREAK = 0.74
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.85)
			stage.glow = 0.9
			star = Cosmos.orb(stage.folder, WHITE, realm.glow)
			-- Lines of the magnetic field: loops from pole to pole.
			field = Kit.rig(stage.folder)
			for loop = 1, 10 do
				local turn = CFrame.Angles(0, loop / 10 * TAU, 0)
				local wide = if loop % 2 == 0 then 46 else 74
				local before: Vector3? = nil
				for i = 0, 14 do
					local theta = mix(0.3, math.pi - 0.3, i / 14)
					local far = wide * math.sin(theta) ^ 2
					local at = turn * V(math.sin(theta) * far, math.cos(theta) * far * 1.25, 0)
					if before then
						local tint = if loop % 2 == 0 then realm.glow else VIOLET
						Kit.bar(field, before, at, 0.7, tint)
					end
					before = at
				end
			end
			beams = Kit.rig(stage.folder)
			for side = -1, 1, 2 do
				for i = 1, 3 do
					local wide = i * 3.2 - 2
					local size = V(wide, 640, wide)
					local tint = if i == 1
						then realm.pale
						elseif i == 2 then realm.glow
						else realm.hot
					local part = Kit.attach(beams, size, CFrame.new(0, side * 326, 0), tint)
					part.Transparency = (i - 1) * 0.38
				end
			end
			disc = Cosmos.swarm(stage.folder, 150, function(i)
				local tint = if i % 4 == 0 then PINK elseif i % 2 == 0 then realm.glow else realm.hot
				return Kit.part(stage.folder, V(0.8, 0.8, 5 + i % 5 * 2), tint)
			end)
			debris = Cosmos.globe(stage.folder, 9, 60, function(part, index)
				part.Material = Enum.Material.Metal
				part.Color = Color3.fromRGB(60, 70, 120):Lerp(BLACK, index % 4 * 0.15)
			end)
			for i = 1, 3 do
				shocks[i] = Cosmos.shock(
					stage.folder,
					CFrame.Angles(i * 0.9, 0, i * 1.3),
					260 + i * 80,
					seconds * 0.24,
					if i == 2 then PINK else realm.glow
				)
				shocks[i].step(0)
			end
			Score.rise("riseHuge", BREAK * seconds)
			Score.play("drop")
		end,
		shots = {
			{ at = 0, look = ZERO, far = 480, turn = -0.6, high = 260, lens = 60 },
			{ at = 0.16, look = ZERO, far = 62, turn = 0.2, high = 14, lens = 76, ease = "rush" },
			{ at = 0.19, look = ZERO, far = 88, turn = 0.5, high = 20, lens = 62, ease = "brake" },
			{ at = 0.44, look = ZERO, far = 128, turn = 1.9, high = -34, roll = 0.35 },
			{ at = 0.5, look = ZERO, far = 230, turn = 2.4, high = 90, lens = 74, ease = "brake" },
			{ at = 0.7, look = ZERO, far = 44, turn = 3.6, high = 3, lens = 58, roll = -0.3 },
			{ at = BREAK, look = ZERO, far = 26, turn = 3.7, lens = 40, ease = "rush" },
			{ at = 0.81, look = ZERO, far = 400, turn = 4, high = 100, lens = 78, ease = "brake" },
			{ at = 1, look = ZERO, far = 6, turn = 4.6, lens = 110, roll = 1, ease = "rush" },
		},
		beats = {
			{
				at = 0.17,
				run = function()
					Score.play("hit")
					Kit.hit(stage, 1)
				end,
			},
			{
				at = 0.3,
				run = function()
					Score.play("zap")
				end,
			},
			{
				at = 0.46,
				run = function()
					Score.play("thunder")
					Kit.hit(stage, 0.8)
				end,
			},
			{
				at = 0.6,
				run = function()
					Score.play("zap", 1.2)
				end,
			},
			{
				at = 0.67,
				run = function()
					Score.play("zap", 1.3)
				end,
			},
			{
				at = BREAK,
				run = function()
					Score.play("nova")
					Score.play("thunder")
					Cosmos.blast(stage, ZERO, realm, 400, 70)
					Cosmos.nebula(stage.folder, ZERO, V(260, 120, 260), realm.glow, VIOLET, 34)
				end,
			},
			{
				at = 0.79,
				run = function()
					Score.rise("suck", 0.21 * seconds)
				end,
			},
		},
		step = function(share, time)
			local passed = time - last
			last = time
			local wild = smooth(0, BREAK, share)
			angle += passed * (1.6 + wild ^ 2 * 11)
			local since = math.max(share - BREAK, 0) * seconds
			local axis = CFrame.Angles(0, angle, 0) * CFrame.Angles(0, 0, 0.55 + wild * 0.5)
			star.step(ZERO, if since > 0 then 3 else 9 + math.sin(time * 40) * wild * 2)
			field.hub.CFrame = BASE * CFrame.Angles(0, angle * 0.6, 0.2)
			beams.hub.CFrame = BASE * axis
			debris.step(ZERO, CFrame.Angles(angle, angle * 0.7, 0), function(index)
				return if since > 0
					then 200 * (1 - math.exp(-2.5 * since)) * (0.4 + index % 5 * 0.2)
					else wild * 2 * (index % 3)
			end)
			disc.step(time, CFrame.Angles(0.25, 0, 0.15), 130, 0.16 + wild * 0.4)
			if since > 0 then
				Kit.fade(field, math.clamp(since * 3, 0, 1))
				for _, part in beams.parts do
					part.Transparency = math.max(part.Transparency, math.clamp(since * 2, 0, 1))
				end
			end
			for i, shock in shocks do
				shock.step(math.max(since - (i - 1) * 0.12, 0))
			end
			if time >= nextBolt then
				nextBolt = time + mix(0.35, 0.07, wild)
				local to = random:NextUnitVector() * random:NextNumber(40, 110)
				bolt(ZERO, to, 0.8 + wild, if random:NextNumber() < 0.3 then PINK else realm.glow)
			end
			stage.tremble = wild * 0.8
		end,
		finish = function()
			Score.play("slam")
			Score.play("thunder", 0.8)
			Cosmos.blast(stage, ZERO, realm, 150, 40)
		end,
	}
end

---------------------------------------------------------------------------
-- Hyperspace: gate after gate of light, faster and faster, then a wall of lightning.

function Electro.warp(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local COUNT = 32
	local FIRST, LAST = -640, 420
	local random = Random.new()
	local gates: { Kit.Rig } = {}
	local wall: Kit.Rig
	local dna: Helix.Dna
	local tail: Part
	local tints = { realm.glow, VIOLET, PINK, TEAL }
	local nextBolt = 0
	local passedGate = 0
	local function flown(share: number): number
		-- Slow start, a stop in the middle that whips around, then flat out.
		if share < 0.5 then
			return mix(FIRST - 90, -110, (share / 0.5) ^ 1.7)
		elseif share < 0.62 then
			return mix(-110, -80, (share - 0.5) / 0.12)
		end
		return mix(-80, LAST + 60, ((share - 0.62) / 0.38) ^ 1.8)
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.82)
			stage.glow = 0.6
			for i = 1, COUNT do
				local rig = Kit.rig(stage.folder)
				local sides = if i % 8 == 0 then 16 else 3 + math.floor((i - 1) / 8)
				local tint = tints[math.floor((i - 1) / 4) % #tints + 1]
				local wide = if i % 8 == 0 then 30 else 21
				Cosmos.polygon(rig, CFrame.identity, sides, wide, 0.9, tint)
				Cosmos.polygon(rig, CFrame.new(0, 0, 3), sides, wide * 1.22, 0.35, realm.hot)
				gates[i] = rig
			end
			Cosmos.streaks(stage.folder, 230, FIRST - 60, LAST + 200, 36, {
				WHITE,
				realm.glow,
				realm.hot,
				VIOLET,
				PINK,
			})
			-- The last thing in the way: a wall of glowing plates.
			wall = Kit.rig(stage.folder)
			for x = -6, 6 do
				for y = -6, 6 do
					local place = CFrame.new(x * 9, y * 9, random:NextNumber(-3, 3))
					local tint = if (x + y) % 3 == 0 then realm.pale else realm.hot
					Kit.attach(wall, V(8.4, 8.4, 1), place, tint).Transparency = 0.25
				end
			end
			wall.hub.CFrame = BASE * CFrame.new(0, 0, LAST + 110)
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(0.8)
			tail = Cosmos.tail(stage.folder, Kit.SPARKLE, WHITE, realm.glow, 3, 70)
			Score.rise("riseElectro", 0.48 * seconds)
			Score.play("launch", 0.8)
		end,
		focus = function(time)
			return V(0, 0, flown(time / seconds))
		end,
		shots = {
			{ at = 0, look = ZERO, far = 90, turn = 0.9, high = 40, lens = 50, roll = 0.4 },
			{ at = 0.12, look = ZERO, far = 30, turn = 0, high = 4, lens = 66 },
			{ at = 0.32, look = ZERO, far = 26, turn = 0.2, high = -4, lens = 88, roll = 1.4 },
			{ at = 0.5, look = ZERO, far = 34, high = 2, lens = 118, roll = 3.14, ease = "rush" },
			{
				at = 0.55,
				look = ZERO,
				far = 22,
				turn = 2.7,
				high = 5,
				lens = 54,
				roll = 6.28,
				ease = "brake",
			},
			{ at = 0.62, look = ZERO, far = 19, turn = 3.3, high = 2, lens = 48, roll = 6.28 },
			{
				at = 0.66,
				look = ZERO,
				far = 30,
				turn = 6.28,
				high = 3,
				lens = 90,
				roll = 6.28,
				ease = "brake",
			},
			{ at = 1, look = ZERO, far = 36, turn = 6.28, lens = 120, roll = 9.4, ease = "rush" },
		},
		beats = {
			{
				at = 0.5,
				run = function()
					Score.hush(0.05)
					Score.play("drop")
					Score.play("hit")
					Kit.hit(stage, 1.4)
				end,
			},
			{
				at = 0.56,
				run = function()
					Score.play("beat", 1.6)
				end,
			},
			{
				at = 0.6,
				run = function()
					Score.play("beat", 1.9)
				end,
			},
			{
				at = 0.63,
				run = function()
					Score.play("launch")
					Score.play("thunder")
					Kit.flash(stage, realm.pale, 0.3)
					Kit.hit(stage, 1.6)
					Score.rise("riseWild", 0.36 * seconds)
				end,
			},
			{
				at = 0.8,
				run = function()
					Score.play("whip", 1.1)
				end,
			},
		},
		step = function(share, time)
			local z = flown(share)
			local quick = if share > 0.62 then smooth(0.62, 0.9, share) else smooth(0, 0.5, share)
			local index = 0
			for i, rig in gates do
				local at = mix(FIRST, LAST, (i - 1) / (COUNT - 1))
				if at < z then
					index = i
				end
				-- They open when the DNA comes near.
				local near = smooth(190, 30, math.abs(at - z))
				local spin = time * (if i % 2 == 0 then 1.4 else -1.1) + i * 0.4
				rig.hub.CFrame = BASE
					* CFrame.new(0, 0, at)
					* CFrame.Angles(0, 0, spin + near * 1.5)
			end
			if index > passedGate then
				passedGate = index
				if index % 4 == 0 then
					Score.play("beat", 0.9, 1 + index / COUNT)
					Kit.hit(stage, 0.3)
				end
			end
			dna.rig.hub.CFrame = BASE
				* CFrame.new(0, 0, z)
				* CFrame.Angles(math.rad(90), 0, 0)
				* CFrame.Angles(0, time * (6 + quick * 14), 0)
			tail.CFrame = BASE * CFrame.new(0, 0, z - 4)
			if time >= nextBolt and (quick > 0.4 or (share > 0.5 and share < 0.62)) then
				nextBolt = time + 0.08
				local angle = random:NextNumber(0, TAU)
				local edge =
					V(math.cos(angle) * 22, math.sin(angle) * 22, z + random:NextNumber(0, 60))
				bolt(edge, V(0, 0, z), 0.5, tints[random:NextInteger(1, #tints)])
			end
			stage.tremble = quick * 0.9
		end,
		finish = function()
			local at = V(0, 0, LAST + 110)
			Score.play("nova")
			Score.play("glass")
			Score.play("thunder")
			Cosmos.blast(stage, at, realm, 180, 60)
		end,
	}
end

---------------------------------------------------------------------------
-- From one spark out to a whole galaxy of storms, and headlong into the hole in its middle.

function Electro.storm(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local random = Random.new()
	local galaxy: Kit.Rig
	local dust: Kit.Rig
	local hole: Cosmos.Hole
	local home: Cosmos.Orb
	local moons: Kit.Rig
	local dna: Helix.Dna
	local swarm: Cosmos.Swarm
	local spot = V(210, 8, -90) -- the star that everything starts at
	local tilt = CFrame.Angles(0.16, 0, 0.1)
	local spin, last, nextBolt = 0, 0, 0
	return {
		seconds = seconds,
		bed = "choir",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.88)
			stage.glow = 0.9
			galaxy = Cosmos.galaxy(stage.folder, 330, 4, 400, { realm.glow, realm.hot, VIOLET })
			dust = Cosmos.galaxy(stage.folder, 250, 2, 120, { PINK, WHITE, TEAL })
			hole = Cosmos.hole(
				stage.folder,
				20,
				{ pale = realm.pale, glow = realm.glow, hot = VIOLET },
				tilt
			)
			swarm = Cosmos.swarm(stage.folder, 120, function(i)
				local tint = if i % 3 == 0 then PINK else realm.glow
				return Kit.part(stage.folder, V(1, 1, 8 + i % 4 * 4), tint)
			end)
			home = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			moons = Kit.rig(stage.folder)
			for i = 1, 4 do
				Kit.ring(moons, CFrame.identity, 12 + i * 5, 0.35, { realm.glow, VIOLET }, 36)
				local place = CFrame.Angles(0, i * 1.9, 0) * CFrame.new(0, 0, -12 - i * 5)
				Kit.attach(
					moons,
					Vector3.one * (1.4 + i * 0.5),
					place,
					if i % 2 == 0 then PINK else TEAL,
					true
				)
			end
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(0.35)
			Score.play("charge")
		end,
		shots = {
			{ at = 0, look = spot, far = 9, turn = -0.3, high = 1, lens = 50 },
			{ at = 0.09, look = spot, far = 9.5, turn = 0.2, high = 2, lens = 50 },
			{ at = 0.15, look = spot, far = 80, turn = 0.4, high = 36, lens = 60, ease = "brake" },
			{ at = 0.26, look = spot, far = 86, turn = 0.8, high = 40 },
			{
				at = 0.33,
				look = ZERO,
				far = 560,
				turn = 0.6,
				high = 430,
				lens = 66,
				ease = "brake",
			},
			{ at = 0.56, look = ZERO, far = 500, turn = 1.7, high = 250, roll = 0.25 },
			{ at = 0.7, look = ZERO, far = 150, turn = 2.6, high = 36, lens = 82, roll = -0.5 },
			{
				at = 0.86,
				look = ZERO,
				far = 120,
				turn = 4.4,
				high = 58,
				lens = 74,
				roll = 0.2,
				ease = "flow",
			},
			{ at = 1, look = ZERO, far = 3, turn = 5.2, lens = 118, roll = 2, ease = "rush" },
		},
		beats = {
			{
				at = 0.09,
				run = function()
					Score.play("hit", 0.7)
				end,
			},
			{
				at = 0.27,
				run = function()
					Score.play("slam", 0.8)
				end,
			},
			{
				at = 0.36,
				run = function()
					Score.rise("riseElectro", 0.36 * seconds)
				end,
			},
			{
				at = 0.45,
				run = function()
					Score.play("thunder", 0.8)
				end,
			},
			{
				at = 0.58,
				run = function()
					Score.play("thunder")
					Kit.hit(stage, 0.8)
				end,
			},
			{
				at = 0.72,
				run = function()
					Score.play("hit")
					Score.rise("suck", 0.28 * seconds)
				end,
			},
		},
		step = function(share, time)
			local passed = time - last
			last = time
			local wild = smooth(0.3, 0.9, share)
			spin -= passed * (0.12 + wild ^ 2 * 2.6)
			galaxy.hub.CFrame = BASE * CFrame.Angles(0, spin, 0)
			dust.hub.CFrame = BASE * CFrame.new(0, 4, 0) * CFrame.Angles(0, spin * 1.35, 0)
			hole.step(time, stage.eye or ZERO, 0.9 + wild * 0.4)
			swarm.step(time, tilt, 170, 0.12 + wild * 0.45)
			local leaving = smooth(0.4, 0.5, share)
			home.step(spot, 4 * (1 - leaving))
			moons.hub.CFrame = BASE * CFrame.new(spot) * CFrame.Angles(0.3, time * 1.2, 0)
			Kit.fade(moons, leaving)
			dna.rig.hub.CFrame = BASE
				* CFrame.new(spot + V(0, 0, -4.5))
				* CFrame.Angles(0, time * 4, 0.3)
			if time >= nextBolt and share > 0.33 then
				nextBolt = time + mix(0.16, 0.05, wild)
				local angle = random:NextNumber(0, TAU)
				local far = random:NextNumber(0.2, 0.95) * 300
				local a = V(math.cos(angle) * far, 4, math.sin(angle) * far)
				local b = V(math.cos(angle + 0.5) * far * 0.8, 6, math.sin(angle + 0.5) * far * 0.8)
				bolt(
					a,
					if share > 0.8 then ZERO else b,
					2.4,
					if random:NextNumber() < 0.4 then PINK else realm.pale
				)
			end
			stage.tremble = wild * 0.7
		end,
		finish = function()
			Score.play("slam")
			Score.play("thunder")
			Cosmos.blast(stage, ZERO, realm, 170, 44)
		end,
	}
end

return Electro
