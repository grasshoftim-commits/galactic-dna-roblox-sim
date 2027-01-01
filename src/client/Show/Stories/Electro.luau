--!strict
-- Two stories from the electric planet: a pulsar out of control, and a galaxy full of lightning.
-- See Show.Director for how they are told.

local Show = script.Parent.Parent
local Bolt = require(Show.Parent.Bolt)
local Cosmos = require(Show.Cosmos)
local Director = require(Show.Director)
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
		end,
		shots = {
			{ at = 0.5, look = ZERO, far = 230, turn = 2.4, high = 90, lens = 74, ease = "brake" },
			{ at = 0.7, look = ZERO, far = 44, turn = 3.6, high = 3, lens = 58, roll = -0.3 },
			{ at = BREAK, look = ZERO, far = 26, turn = 3.7, lens = 40, ease = "rush" },
			{ at = 0.81, look = ZERO, far = 400, turn = 4, high = 100, lens = 78, ease = "brake" },
			{ at = 1, look = ZERO, far = 6, turn = 4.6, lens = 110, roll = 1, ease = "rush" },
		},
		beats = {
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
		end,
		shots = {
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
				at = 0.58,
				run = function()
					Score.play("thunder")
					Kit.hit(stage, 0.8)
				end,
			},
			{
				at = 0.72,
				run = function()
					Score.play("nova")
					Cosmos.blast(stage, ZERO, realm, 320, 60)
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
	}
end

return Electro
