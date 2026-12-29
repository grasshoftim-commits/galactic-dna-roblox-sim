--!strict
-- Three stories from the lava planet: a red giant that explodes and is swallowed, a dive into the
-- core of a planet, and a comet that splits a world. See Show.Director for how they are told.

local Show = script.Parent.Parent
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
local LAVA, SLATE = Enum.Material.CrackedLava, Enum.Material.Slate

local ROCK = Color3.fromRGB(58, 34, 34)
local EMBER = Color3.fromRGB(255, 80, 20)
local PURPLE = Color3.fromRGB(150, 40, 160)

local Magma = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

local function crust(part: Part, index: number)
	local hot = index % 3 == 0
	part.Material = if hot then LAVA else SLATE
	part.Color = if hot then EMBER else ROCK:Lerp(BLACK, index % 5 * 0.12)
end

---------------------------------------------------------------------------
-- The red giant swells, bursts, and everything it was falls into the black hole that is left.

function Magma.supernova(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 28
	local sun: Cosmos.Orb
	local shell: Cosmos.Globe
	local hole: Cosmos.Hole
	local shocks: { Cosmos.Shock } = {}
	local tilt = CFrame.Angles(0.45, 0, 0.3)
	local burstAt = 0.46 * seconds
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.86)
			stage.glow = 0.9
			sun = Cosmos.orb(stage.folder, realm.pale:Lerp(realm.glow, 0.5), realm.glow)
			shell = Cosmos.globe(stage.folder, radius, 96, crust)
			hole = Cosmos.hole(stage.folder, 13, realm, tilt)
			for i = 1, 3 do
				local place = CFrame.Angles(i * 1.1, 0, i * 0.8)
				local tint = if i == 2 then realm.pale else realm.glow
				shocks[i] = Cosmos.shock(stage.folder, place, 330 + i * 60, seconds * 0.3, tint)
				shocks[i].step(0)
			end
			Kit.lamp(stage.folder, V(0, 10, -60), realm.glow, 60, 3)
			Score.rise("riseHuge", 0.42 * seconds)
		end,
		shots = {
			{ at = 0, look = V(0, 12, 0), far = 34, turn = -0.7, high = 4, lens = 70 },
			{ at = 0.1, look = ZERO, far = 175, turn = -0.5, high = 34, ease = "brake" },
			{ at = 0.3, look = ZERO, far = 96, turn = 0.2, high = -14, ease = "soft" },
			{ at = 0.42, look = ZERO, far = 74, turn = 0.5, lens = 44, roll = 0.12 },
			{ at = 0.46, look = ZERO, far = 30, turn = 0.6, lens = 34, ease = "rush" },
			{
				at = 0.54,
				look = ZERO,
				far = 430,
				turn = 0.8,
				high = 120,
				lens = 74,
				ease = "brake",
			},
			{ at = 0.78, look = ZERO, far = 170, turn = 1.7, high = 46, lens = 62, roll = 0.2 },
			{
				at = 1,
				look = ZERO,
				far = 4,
				turn = 3,
				high = 1,
				lens = 108,
				roll = 1.3,
				ease = "rush",
			},
		},
		beats = {
			{
				at = 0.12,
				run = function()
					Score.play("beat")
				end,
			},
			{
				at = 0.21,
				run = function()
					Score.play("beat", 1.2)
				end,
			},
			{
				at = 0.28,
				run = function()
					Score.play("beat", 1.4)
				end,
			},
			{
				at = 0.34,
				run = function()
					Score.play("beat", 1.6)
				end,
			},
			{
				at = 0.385,
				run = function()
					Score.play("beat", 1.8)
				end,
			},
			{
				at = 0.42,
				run = function()
					Score.hush(0.08)
				end,
			},
			{
				at = 0.46,
				run = function()
					Score.play("nova")
					Cosmos.blast(stage, ZERO, realm, 420, 70)
					Cosmos.nebula(stage.folder, ZERO, V(300, 120, 300), realm.glow, PURPLE, 46)
					Score.bed("choir")
				end,
			},
			{
				at = 0.6,
				run = function()
					Score.rise("suck", 0.4 * seconds)
				end,
			},
		},
		step = function(share, time)
			local swell = smooth(0, 0.42, share)
			local crush = smooth(0.42, 0.46, share)
			local beat = math.max(math.sin(time * mix(5, 13, swell)), 0) ^ 6 * 0.09
			local size = radius * (0.95 + swell * 0.5 + beat) * (1 - crush)
			local burst = math.max(time - burstAt, 0)
			local pull = smooth(0.6, 0.97, share)
			sun.step(ZERO, if burst > 0 then 0 else size, realm.glow:Lerp(realm.pale, swell))
			shell.step(ZERO, CFrame.Angles(0.3, time * 0.35 + pull ^ 2 * 8, 0), function(index)
				if burst <= 0 then
					return size - radius + swell * 7 * (index % 4) / 3
				end
				local fast = 0.4 + index % 7 * 0.13
				local out = 260 * fast * (1 - math.exp(-3.4 * burst / seconds * 6))
				return out * (1 - pull) - radius * pull
			end)
			hole.step(time, stage.eye or ZERO, smooth(0.54, 0.68, share) * (1 + pull * 0.5))
			for i, shock in shocks do
				shock.step(math.max(burst - (i - 1) * 0.12, 0))
			end
			stage.tremble = if share < 0.42 then swell * 0.5 elseif share > 0.6 then pull else 0
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 160, 40)
		end,
	}
end

---------------------------------------------------------------------------
-- Down onto a planet, through a shaft of glowing rock into its core, and the core breaks.

function Magma.dive(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local entry = V(0, 0, -640)
	local core = V(0, 0, 250)
	local rings = 34
	local first, last = -520, 170
	local world: Cosmos.Globe
	local glow: Cosmos.Orb
	local heart: Cosmos.Orb
	local cage: Cosmos.Globe
	local tunnel: { Kit.Rig } = {}
	local dna: Helix.Dna
	local rocks: { BasePart } = {}
	local lamps: { PointLight } = {}
	local random = Random.new()
	local openAt = 0.84 * seconds
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.8
			world = Cosmos.globe(stage.folder, 60, 110, crust)
			glow = Cosmos.orb(stage.folder, realm.glow, realm.hot)
			heart = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			cage = Cosmos.globe(stage.folder, 36, 70, crust)
			for i = 1, rings do
				local rig = Kit.rig(stage.folder)
				local wide = 17 + i % 3 * 2
				for k = 1, 9 do
					local turn = CFrame.Angles(0, 0, k / 9 * TAU + i * 0.3)
					local size = V(14, random:NextNumber(4, 11), random:NextNumber(12, 21))
					local place = turn
						* CFrame.new(0, wide + 3, 0)
						* CFrame.Angles(
							random:NextNumber(-0.3, 0.3),
							0,
							random:NextNumber(-0.3, 0.3)
						)
					local tint = ROCK:Lerp(BLACK, random:NextNumber(0, 0.5))
					Kit.solid(rig, size, place, tint, SLATE)
				end
				if i % 2 == 0 then
					local tint = if i % 4 == 0 then realm.glow else realm.hot
					Kit.ring(rig, Kit.UPRIGHT, wide - 1.5, 1.6, { tint, realm.hot }, 20)
				end
				tunnel[i] = rig
			end
			for i = 1, 40 do
				local size = V(1, 1, 1) * random:NextNumber(0.6, 2.2)
				rocks[i] =
					Kit.part(stage.folder, size, if i % 2 == 0 then realm.glow else realm.pale)
			end
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(1.3)
			for i = 1, 3 do
				lamps[i] =
					Kit.lamp(stage.folder, entry, if i == 2 then realm.pale else realm.glow, 60, 5)
			end
			Score.rise("whoosh", 0.2 * seconds)
		end,
		shots = {
			{ at = 0, look = entry, far = 250, turn = -0.9, high = 70, lens = 56, roll = 0.25 },
			{ at = 0.12, look = entry, far = 190, turn = -0.2, high = 20, lens = 60 },
			{ at = 0.22, look = entry, far = 62, turn = 0, lens = 105, ease = "rush" },
			{ at = 0.221, look = V(0, 0, first + 24), far = 24, lens = 105, ease = "cut" },
			{ at = 0.4, look = V(0, 0, -300), far = 30, lens = 92, roll = 1.2, ease = "flow" },
			{ at = 0.58, look = V(0, 0, last), far = 34, lens = 112, roll = 3.1, ease = "flow" },
			{
				at = 0.64,
				look = core,
				far = 118,
				turn = 0.3,
				high = 24,
				lens = 62,
				roll = 6.28,
				ease = "brake",
			},
			{ at = 0.84, look = core, far = 66, turn = 1.1, high = 4, lens = 46, roll = 6.4 },
			{
				at = 0.9,
				look = core,
				far = 230,
				turn = 1.4,
				high = 60,
				lens = 80,
				roll = 6.28,
				ease = "brake",
			},
			{ at = 1, look = core, far = 12, turn = 1.7, lens = 100, roll = 6.9, ease = "rush" },
		},
		beats = {
			{
				at = 0.221,
				run = function()
					Score.play("slam")
					Score.play("lava", 0.8)
					Kit.flash(stage, realm.pale, 0.35)
					Kit.hit(stage, 1.6)
					Score.rise("riseWild", 0.42 * seconds)
				end,
			},
			{
				at = 0.34,
				run = function()
					Score.play("whip")
				end,
			},
			{
				at = 0.46,
				run = function()
					Score.play("whip", 1.2)
				end,
			},
			{
				at = 0.64,
				run = function()
					Score.play("drop")
					Kit.hit(stage, 1.2)
					Score.rise("riseMagma", 0.2 * seconds)
				end,
			},
			{
				at = 0.68,
				run = function()
					Score.play("beat", 1.5)
				end,
			},
			{
				at = 0.74,
				run = function()
					Score.play("beat", 1.7)
				end,
			},
			{
				at = 0.79,
				run = function()
					Score.play("beat", 1.9)
				end,
			},
			{
				at = 0.82,
				run = function()
					Score.play("beat", 2)
				end,
			},
			{
				at = 0.84,
				run = function()
					Score.play("nova")
					Cosmos.blast(stage, core, realm, 260, 60)
				end,
			},
		},
		step = function(share, time)
			local outside = share < 0.221
			local far = if outside then entry else V(0, -850, 0)
			glow.step(far, if outside then 57 else 0)
			world.step(far, CFrame.Angles(0.2, time * 0.3, 0), function(index)
				return if index % 9 == 0 then 3 else index % 4 * 0.7
			end)
			for i, rig in tunnel do
				local z = mix(first, last, (i - 1) / (rings - 1))
				local bend = V(math.sin(i * 0.5) * 2.5, math.cos(i * 0.4) * 2.5, z)
				rig.hub.CFrame = BASE
					* CFrame.new(bend)
					* CFrame.Angles(0, 0, time * (if i % 2 == 0 then 0.5 else -0.4))
			end
			local places: { CFrame } = {}
			for i in rocks do
				local way = (i / #rocks + time * 0.9) % 1
				local angle = i * 2.4 + time
				local at = V(math.cos(angle) * 11, math.sin(angle) * 11, mix(last, first, way))
				places[i] = BASE * CFrame.new(at)
			end
			workspace:BulkMoveTo(rocks, places, Enum.BulkMoveMode.FireCFrameChanged)

			local hot = smooth(0.6, 0.84, share)
			local open = math.max(time - openAt, 0) / seconds * 10
			local beat = math.max(math.sin(time * mix(6, 15, hot)), 0) ^ 4
			heart.step(core, 21 + hot * 9 + beat * 3 - math.min(open, 1) * 16)
			cage.step(core, CFrame.Angles(time * 0.4, time * 0.6, 0), function(index)
				return beat * 3
					+ hot * (index % 5) * 3.4
					+ 120 * (1 - math.exp(-2.4 * open)) * (0.5 + index % 4 * 0.2)
			end)
			dna.rig.hub.CFrame = BASE
				* CFrame.new(if share < 0.6 then V(0, 0, stage.look.Z + 34) else core)
				* CFrame.Angles(time * 3, time * 5, 0)
			for i, lamp in lamps do
				-- One beside the camera, one ahead, one far ahead; they circle around the core later.
				local angle = i * 2.1 + time
				local at = if share < 0.6
					then V(0, 0, stage.look.Z - 40 + i * 35)
					else core + V(math.sin(angle) * 58, 16, math.cos(angle) * 58)
				local holder = lamp.Parent :: Part
				holder.CFrame = BASE * CFrame.new(at)
			end
			stage.tremble = if share > 0.22 and share < 0.6 then 0.8 else hot * 0.7
		end,
		finish = function()
			Score.play("slam")
			Score.play("lava")
			Cosmos.blast(stage, core, realm, 140, 40)
		end,
	}
end

---------------------------------------------------------------------------
-- The DNA is a comet: out of a galaxy, across space, into a planet that breaks in two.

function Magma.comet(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local start = V(-120, 90, -560)
	local goal = V(0, 0, 330)
	local galaxy: Kit.Rig
	local planet: Cosmos.Globe
	local inside: Cosmos.Orb
	local head: Cosmos.Orb
	local dna: Helix.Dna
	local tails: { Part } = {}
	local shocks: { Cosmos.Shock } = {}
	local HIT = 0.6
	local way = (goal - start).Unit
	local surface = goal - way * 58
	local function cometAt(time: number): Vector3
		local share = time / seconds
		local t = math.clamp((share - 0.1) / (HIT - 0.1), 0, 1)
		return start:Lerp(surface, t ^ 1.9)
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.9)
			stage.glow = 0.9
			galaxy = Cosmos.galaxy(stage.folder, 210, 3, 260, { realm.hot, realm.glow, PURPLE })
			planet = Cosmos.globe(stage.folder, 54, 120, function(part, index)
				part.Material = if index % 6 == 0 then LAVA else SLATE
				part.Color = if index % 6 == 0
					then EMBER
					else Color3.fromRGB(96, 74, 88):Lerp(BLACK, index % 4 * 0.13)
			end)
			inside = Cosmos.orb(stage.folder, realm.pale, realm.hot)
			head = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			dna = Helix.build(stage.folder, stage, realm.glow)
			for i, texture in { Kit.FIRE, Kit.SPARKLE, Kit.SMOKE } do
				local tint = if i == 3 then realm.hot else realm.glow
				tails[i] = Cosmos.tail(stage.folder, texture, realm.pale, tint, 13 - i * 2, 130)
			end
			for i = 1, 2 do
				local place = CFrame.new(surface) * CFrame.lookAt(ZERO, way) * Kit.UPRIGHT
				shocks[i] = Cosmos.shock(
					stage.folder,
					place,
					200 + i * 90,
					seconds * 0.24,
					if i == 1 then realm.pale else realm.glow
				)
				shocks[i].step(0)
			end
			Cosmos.streaks(
				stage.folder,
				90,
				-470,
				250,
				46,
				{ realm.glow, realm.hot, PURPLE, WHITE }
			)
			Kit.lamp(stage.folder, goal + V(-50, 40, -50), realm.pale, 60, 3)
			Score.rise("riseWild", 0.5 * seconds)
			Score.play("launch", 0.7)
		end,
		focus = function(time)
			return if time / seconds < 0.52 then cometAt(time) else ZERO
		end,
		shots = {
			{ at = 0, look = ZERO, far = 8, turn = -0.4, high = 2, lens = 60 },
			{
				at = 0.12,
				look = ZERO,
				far = 300,
				turn = 0.5,
				high = 190,
				lens = 72,
				ease = "brake",
			},
			{ at = 0.22, look = ZERO, far = 34, turn = -0.2, high = 9, lens = 74, ease = "rush" },
			{ at = 0.4, look = ZERO, far = 26, turn = 0.3, high = 4, lens = 96, roll = 0.6 },
			{ at = 0.52, look = ZERO, far = 40, turn = -0.25, high = 7, lens = 116, roll = -0.5 },
			{ at = 0.521, look = goal, far = 210, turn = 1.5, high = 20, lens = 60, ease = "cut" },
			{ at = HIT, look = goal, far = 160, turn = 1.62, high = 8, lens = 52, ease = "rush" },
			{ at = 0.66, look = goal, far = 330, turn = 1.5, high = 90, lens = 70, ease = "brake" },
			{ at = 0.86, look = goal, far = 150, turn = 0.6, high = 40, lens = 58, roll = 0.2 },
			{ at = 1, look = goal, far = 8, turn = 0.2, lens = 104, roll = 0.8, ease = "rush" },
		},
		beats = {
			{
				at = 0.3,
				run = function()
					Score.play("whip")
				end,
			},
			{
				at = 0.42,
				run = function()
					Score.play("whip", 1.2)
				end,
			},
			{
				at = 0.525,
				run = function()
					Score.hush(0.15)
				end,
			},
			{
				at = HIT,
				run = function()
					Score.play("nova")
					Score.play("lava")
					Cosmos.blast(stage, surface, realm, 260, 80)
					Score.bed("choir")
				end,
			},
			{
				at = 0.67,
				run = function()
					Score.rise("suck", 0.33 * seconds)
				end,
			},
		},
		step = function(share, time)
			local at = cometAt(time)
			local since = math.max(share - HIT, 0) / (1 - HIT)
			galaxy.hub.CFrame = BASE * CFrame.new(start) * CFrame.Angles(0.3, time * 0.5, 0.2)
			head.step(at, if since > 0 then 0 else 6 + math.sin(time * 30) * 0.5)
			dna.rig.hub.CFrame = BASE
				* CFrame.new(if since > 0 then goal else at)
				* CFrame.Angles(time * 6, time * 8, 0)
			for _, tail in tails do
				tail.CFrame = BASE * CFrame.new(at)
				if since > 0 then
					(tail:FindFirstChildOfClass("ParticleEmitter") :: ParticleEmitter).Enabled =
						false
				end
			end
			inside.step(goal, mix(52, 24, smooth(0, 0.5, since)))
			local local_ = CFrame.Angles(0, time * 0.12, 0)
			local from = local_:VectorToObjectSpace(-way)
			planet.step(goal, local_, function(index, out)
				if since <= 0 then
					return 0
				end
				-- The blow runs around the planet; the side that was hit flies farthest.
				local near = (out:Dot(from) + 1) / 2
				local go = math.max(since * 3.2 - (1 - near) * 1.1, 0)
				return (1 - math.exp(-1.6 * go)) * (30 + 110 * near ^ 2 + index % 5 * 9)
			end)
			for i, shock in shocks do
				shock.step(math.max((share - HIT) * seconds - (i - 1) * 0.15, 0))
			end
			stage.tremble = if share < 0.52 then share * 1.4 else since * 0.7
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, goal, realm, 140, 40)
		end,
	}
end

return Magma
