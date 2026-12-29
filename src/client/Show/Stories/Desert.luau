--!strict
-- Three stories from the desert planet: an hourglass that turns time around, a pyramid under a solar
-- eclipse, and a gate of golden rings between the galaxies. See Show.Director for how they are told.

local Workspace = game:GetService("Workspace")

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
local SAND, METAL = Enum.Material.Sandstone, Enum.Material.Metal

local STONE = Color3.fromRGB(205, 150, 78)
local GOLD = Color3.fromRGB(235, 165, 45)
local TEAL = Color3.fromRGB(60, 235, 215)
local PURPLE = Color3.fromRGB(150, 60, 190)

local Desert = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

---------------------------------------------------------------------------
-- An hourglass as big as a world. It is turned over, faster and faster, until time breaks and the
-- sand becomes a galaxy that falls into itself.

function Desert.hourglass(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local COUNT = 320
	local BREAK = 0.62
	local HEIGHT = 62 -- of one half
	local random = Random.new()
	local glass: Kit.Rig
	local panes: { Vector3 } = {}
	local grains: { BasePart } = {}
	local seed: { Vector3 } = {}
	local hole: Cosmos.Hole
	local dna: Helix.Dna
	local flips = { 0.2, 0.36, 0.46, 0.53, 0.58 }
	local tilt = CFrame.Angles(0.35, 0, 0.2)
	local function turned(share: number): number
		local angle = 0
		for i, at in flips do
			angle += math.pi * smooth(at, at + 0.09 - i * 0.012, share)
		end
		return angle
	end
	-- The inside of the glass at a height of -1 to 1.
	local function wideAt(y: number): number
		return 3 + 33 * math.abs(y) ^ 0.75
	end
	local shell: { Part } = {}
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.78)
			stage.glow = 0.8
			glass = Kit.rig(stage.folder)
			for _, side in { -1, 1 } do
				for layer = 0, 1 do
					local size = V(5, 88 - layer * 12, 88 - layer * 12)
					local place = CFrame.new(0, side * (HEIGHT + 3 + layer * 5), 0)
						* CFrame.Angles(0, 0, math.rad(90))
					Kit.solid(
						glass,
						size,
						place,
						if layer == 0 then GOLD else STONE,
						METAL,
						Enum.PartType.Cylinder
					)
				end
				Kit.ring(
					glass,
					CFrame.new(0, side * (HEIGHT + 0.5), 0),
					43,
					1.6,
					{ realm.glow, TEAL },
					40
				)
			end
			for i = 1, 6 do
				local place = CFrame.Angles(0, i / 6 * TAU, 0) * CFrame.new(0, 0, -41)
				Kit.solid(glass, V(3.4, HEIGHT * 2, 3.4), place, GOLD, METAL)
				for k = -2, 2 do
					Kit.attach(
						glass,
						V(4, 1.2, 4),
						place * CFrame.new(0, k * 22, 0),
						if k % 2 == 0 then TEAL else realm.glow
					)
				end
			end
			for level = -8, 8 do
				if level ~= 0 then
					local y = (level - math.sign(level) * 0.5) / 8
					local wide = wideAt(y)
					for i = 1, 12 do
						local place = CFrame.new(0, y * HEIGHT, 0)
							* CFrame.Angles(0, i / 12 * TAU, 0)
							* CFrame.new(0, 0, -wide)
							* CFrame.Angles(math.sign(y) * -0.42, 0, 0)
						local size = V(wide * 0.54, HEIGHT / 8 + 1, 0.5)
						local pane = Kit.attach(glass, size, place, Color3.fromRGB(150, 225, 235))
						pane.Material = Enum.Material.Glass
						pane.Transparency = 0.72
						table.insert(shell, pane)
						table.insert(panes, place.Position)
					end
				end
			end
			for i = 1, COUNT do
				local size = Vector3.one * random:NextNumber(1.1, 2.8)
				local tint = if i % 4 == 0
					then realm.pale
					elseif i % 4 == 1 then realm.hot
					else realm.glow
				grains[i] = Kit.part(stage.folder, size, tint)
				seed[i] =
					V(random:NextNumber(), random:NextNumber(0, TAU), random:NextNumber() ^ 0.5)
			end
			hole = Cosmos.hole(
				stage.folder,
				13,
				{ pale = realm.pale, glow = realm.glow, hot = PURPLE },
				tilt
			)
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(0.9)
			Kit.lamp(stage.folder, V(0, 0, -60), realm.pale, 60, 3)
			Kit.lamp(stage.folder, V(-50, 50, -30), realm.glow, 60, 3)
			Score.rise("riseDesert", BREAK * seconds)
		end,
		shots = {
			{ at = 0, look = V(0, 0, 0), far = 22, turn = 0.5, high = 3, lens = 52 },
			{ at = 0.1, look = ZERO, far = 230, turn = 0.2, high = 40, lens = 60, ease = "brake" },
			{ at = 0.34, look = ZERO, far = 165, turn = -0.5, high = -20, lens = 62, roll = 0.2 },
			{ at = 0.55, look = ZERO, far = 200, turn = -1, high = 14, lens = 66, roll = -0.3 },
			{ at = BREAK, look = ZERO, far = 62, turn = -1.2, lens = 46, ease = "rush" },
			{
				at = 0.69,
				look = ZERO,
				far = 420,
				turn = -1.4,
				high = 230,
				lens = 72,
				ease = "brake",
			},
			{ at = 0.86, look = ZERO, far = 200, turn = -2.6, high = 90, lens = 64, roll = 0.3 },
			{
				at = 1,
				look = ZERO,
				far = 4,
				turn = -3.6,
				high = 1,
				lens = 112,
				roll = 1.6,
				ease = "rush",
			},
		},
		beats = {
			{
				at = 0.04,
				run = function()
					Score.play("sand", 0.8)
				end,
			},
			{
				at = 0.2,
				run = function()
					Score.play("whip")
					Score.play("clank", 0.6)
				end,
			},
			{
				at = 0.29,
				run = function()
					Score.play("hit")
					Kit.hit(stage, 1)
				end,
			},
			{
				at = 0.36,
				run = function()
					Score.play("whip", 1.1)
					Score.play("clank", 0.7, 1.15)
				end,
			},
			{
				at = 0.46,
				run = function()
					Score.play("whip", 1.2)
					Score.play("clank", 0.8, 1.3)
				end,
			},
			{
				at = 0.53,
				run = function()
					Score.play("whip", 1.3)
					Score.play("clank", 0.9, 1.45)
				end,
			},
			{
				at = BREAK,
				run = function()
					Score.play("nova")
					Score.play("glass", 1.4)
					Score.play("sand")
					Cosmos.blast(stage, ZERO, realm, 330, 60)
					Score.bed("choir")
				end,
			},
			{
				at = 0.74,
				run = function()
					Score.rise("suck", 0.26 * seconds)
				end,
			},
		},
		step = function(share, time)
			local after = math.max(share - BREAK, 0) * seconds
			local place = CFrame.Angles(0, time * 0.25, 0) * CFrame.Angles(0, 0, turned(share))
			glass.hub.CFrame = BASE * place
			if after > 0 then
				local gone = math.clamp(after * 1.2, 0, 1)
				for i, pane in shell do
					local weld = pane:FindFirstChildOfClass("Weld")
					if weld then
						local out = panes[i]
						weld.C0 = CFrame.new(out + out.Unit * after * (60 + i % 5 * 30))
							* CFrame.Angles(after * (1 + i % 3), after * 2, 0)
					end
				end
				Kit.fade(glass, gone)
			end
			local toGalaxy = smooth(0, 1, after / (0.12 * seconds))
			local pull = smooth(0.78, 0.98, share)
			local places: { CFrame } = {}
			local flow = time * 0.28
			for i in grains do
				local s = seed[i]
				-- In the glass: the upper half empties through the neck.
				local fall = (s.X + flow) % 1
				local y = 0.92 - fall * 1.84
				local wide = wideAt(y) * 0.82 * s.Z * (if y < 0 then math.min(-y * 1.3, 1) else 1)
				local inside = place * V(math.cos(s.Y) * wide, y * HEIGHT, math.sin(s.Y) * wide)
				-- After it: two arms of a galaxy.
				local far = (16 + s.X * 165) * (1 - pull) + 2
				local angle = (i % 2) * math.pi
					+ s.X * 5
					+ (s.Z - 0.5) * 0.9
					+ time * (0.7 + pull * 3)
				local outside = tilt
					* V(math.cos(angle) * far, (s.Z - 0.5) * 8, math.sin(angle) * far)
				places[i] = BASE
					* CFrame.new(inside:Lerp(outside, toGalaxy))
					* CFrame.Angles(time + i, i, 0)
			end
			Workspace:BulkMoveTo(grains, places, Enum.BulkMoveMode.FireCFrameChanged)
			hole.step(time, stage.eye or ZERO, smooth(BREAK + 0.03, BREAK + 0.14, share))
			dna.rig.hub.CFrame = BASE
				* CFrame.new(0, if after > 0 then -900 else 0, 0)
				* CFrame.Angles(0, time * 3, 0)
			stage.tremble = smooth(0.3, BREAK, share) * 0.6 + pull * 0.6
		end,
		finish = function()
			Score.play("slam")
			Score.play("sand")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- The moon slides in front of the sun, the pyramid wakes up and shoots its light into a galaxy.

function Desert.eclipse(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local DARK, FIRE_AT = 0.36, 0.52
	local STEPS = 13
	local PYRAMID = 44 -- its height
	local sunAt = V(0, 78, 420)
	local heaven = V(0, 520, 0)
	local random = Random.new()
	local sun: Cosmos.Orb
	local moon: Part
	local corona: Kit.Rig
	local levels: { Kit.Rig } = {}
	local signs: { Part } = {}
	local tip: Kit.Rig
	local beam: Kit.Rig
	local galaxy: Kit.Rig
	local rocks: Cosmos.Globe
	local dna: Helix.Dna
	local climbed = FIRE_AT + 0.17
	return {
		seconds = seconds,
		bed = "choir",
		begin = function()
			stage.glow = 0.85
			sun = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			moon = Kit.part(stage.folder, Vector3.one * 126, BLACK, true)
			corona = Kit.rig(stage.folder)
			for i = 1, 40 do
				local long = random:NextNumber(18, 70)
				local place = CFrame.Angles(0, 0, i / 40 * TAU) * CFrame.new(0, 58 + long / 2, 0)
				local tint = if i % 3 == 0
					then realm.pale
					elseif i % 3 == 1 then realm.glow
					else realm.hot
				Kit.attach(corona, V(random:NextNumber(1.5, 5), long, 0.6), place, tint)
			end
			-- An island in space with a stepped pyramid on it.
			local ground = Kit.rig(stage.folder)
			for i = 1, 6 do
				local wide = 170 - i * 24
				local size = V(wide, 9, wide)
				Kit.solid(
					ground,
					size,
					CFrame.new(0, 4 - i * 8.4, 0) * CFrame.Angles(0, i * 0.3, 0),
					STONE:Lerp(BLACK, 0.25 + i * 0.09),
					SAND
				)
			end
			for i = 1, STEPS do
				local rig = Kit.rig(stage.folder)
				local wide = 78 * (1 - (i - 1) / STEPS)
				local thick = PYRAMID / STEPS
				Kit.solid(
					rig,
					V(wide, thick, wide),
					CFrame.identity,
					STONE:Lerp(BLACK, i % 2 * 0.14),
					SAND
				)
				for side = 1, 4 do
					local place = CFrame.Angles(0, side / 4 * TAU, 0)
						* CFrame.new(0, 0, -wide / 2 - 0.1)
					local line = Kit.attach(rig, V(wide * 0.9, 0.7, 0.4), place, TEAL)
					line.Transparency = 1
					table.insert(signs, line)
				end
				levels[i] = rig
			end
			for i = 1, 8 do
				local place = CFrame.Angles(0, (i + 0.5) / 8 * TAU, 0) * CFrame.new(0, 0, -66)
				realm.build(ground, place, 26, random)
			end
			tip = Kit.rig(stage.folder)
			for i = 0, 2 do
				Kit.attach(
					tip,
					Vector3.one * 6,
					CFrame.Angles(i * 0.8, i * 0.5, 0.78),
					if i == 0 then WHITE else realm.glow
				)
			end
			beam = Kit.rig(stage.folder)
			for i = 1, 3 do
				local part = Kit.attach(
					beam,
					V(i * 5 - 2, 480, i * 5 - 2),
					CFrame.new(0, 240, 0),
					if i == 1 then WHITE elseif i == 2 then realm.glow else TEAL
				)
				part.Transparency = 1
			end
			galaxy =
				Cosmos.galaxy(stage.folder, 190, 4, 240, { realm.glow, realm.hot, PURPLE, TEAL })
			galaxy.hub.CFrame = BASE * CFrame.new(heaven)
			rocks = Cosmos.globe(stage.folder, 80, 34, function(part, index)
				part.Material, part.Color = SAND, STONE:Lerp(BLACK, 0.2 + index % 4 * 0.12)
				part.Size *= 0.16
			end)
			dna = Helix.build(stage.folder, stage, realm.glow)
			Kit.lamp(stage.folder, V(0, 60, -70), realm.glow, 60, 2.5)
			Score.rise("riseHuge", FIRE_AT * seconds)
		end,
		shots = {
			{ at = 0, look = V(0, 30, 0), far = 330, turn = 0.8, high = 60, lens = 60 },
			{
				at = 0.12,
				look = V(0, 30, 0),
				far = 150,
				turn = 0.35,
				high = -6,
				lens = 66,
				ease = "brake",
			},
			{ at = DARK, look = V(0, 56, 0), far = 142, turn = 0, high = -34, lens = 62 },
			{ at = 0.44, look = V(0, 60, 0), far = 120, turn = 0, high = -36, lens = 58 },
			{
				at = FIRE_AT,
				look = V(0, PYRAMID, 0),
				far = 34,
				turn = 0.2,
				high = 6,
				lens = 48,
				ease = "rush",
			},
			{
				at = 0.55,
				look = V(0, PYRAMID + 10, 0),
				far = 120,
				turn = 0.4,
				high = -10,
				lens = 84,
				ease = "brake",
			},
			-- Up along the beam.
			{
				at = climbed,
				look = heaven - V(0, 60, 0),
				far = 70,
				turn = 1.6,
				high = -90,
				lens = 104,
				roll = 0.8,
				ease = "rush",
			},
			{
				at = 0.75,
				look = heaven,
				far = 330,
				turn = 2,
				high = 200,
				lens = 72,
				roll = 0,
				ease = "brake",
			},
			{ at = 0.87, look = heaven, far = 260, turn = 2.8, high = 130, lens = 62, roll = 0.2 },
			{
				at = 1,
				look = heaven,
				far = 6,
				turn = 3.6,
				high = 2,
				lens = 110,
				roll = 1,
				ease = "rush",
			},
		},
		beats = {
			{
				at = 0.18,
				run = function()
					Score.play("beat", 1.2)
				end,
			},
			{
				at = 0.25,
				run = function()
					Score.play("beat", 1.4)
				end,
			},
			{
				at = 0.31,
				run = function()
					Score.play("beat", 1.6)
				end,
			},
			{
				at = DARK,
				run = function()
					Score.play("slam", 0.8)
					Score.play("sand", 0.8)
					Kit.hit(stage, 1.2)
				end,
			},
			{
				at = 0.42,
				run = function()
					Score.play("clank", 0.6)
				end,
			},
			{
				at = 0.46,
				run = function()
					Score.play("clank", 0.7, 1.2)
				end,
			},
			{
				at = 0.49,
				run = function()
					Score.play("clank", 0.8, 1.4)
				end,
			},
			{
				at = FIRE_AT,
				run = function()
					Score.play("nova")
					Score.play("launch")
					Cosmos.blast(stage, V(0, PYRAMID, 0), realm, 200, 50)
				end,
			},
			{
				at = climbed,
				run = function()
					Score.play("hit")
					Kit.flash(stage, realm.pale, 0.35)
				end,
			},
			{
				at = 0.77,
				run = function()
					Score.rise("suck", 0.23 * seconds)
				end,
			},
		},
		step = function(share, time)
			local cover = smooth(0.06, DARK, share)
			local lit = smooth(DARK, FIRE_AT, share)
			local fire = math.max(share - FIRE_AT, 0) * seconds
			local day = realm.sky:Lerp(realm.hot, 0.1)
			stage.sky = day:Lerp(BLACK, math.min(0.35 + cover * 0.55, 0.92))
			sun.step(sunAt, 55, realm.pale)
			moon.CFrame = BASE * CFrame.new(sunAt + V(mix(-230, 0, cover), mix(90, 0, cover), -70))
			corona.hub.CFrame = BASE
				* CFrame.new(sunAt + V(0, 0, -20))
				* CFrame.Angles(0, 0, time * 0.1)
			Kit.fade(corona, 1 - smooth(0.9, 1, cover) * 0.9)
			for i, rig in levels do
				-- The steps turn against each other like a lock and snap back.
				local twist = lit
					* (1 - smooth(FIRE_AT - 0.02, FIRE_AT, share))
					* (if i % 2 == 0 then 0.8 else -0.8)
				local gap = lit * i * 0.9 * (1 - smooth(FIRE_AT - 0.02, FIRE_AT, share))
				rig.hub.CFrame = BASE
					* CFrame.new(0, 8 + (i - 0.5) * PYRAMID / STEPS + gap, 0)
					* CFrame.Angles(0, twist, 0)
			end
			for i, line in signs do
				line.Transparency = 1 - smooth((i / #signs) * 0.7, (i / #signs) * 0.7 + 0.2, lit)
			end
			tip.hub.CFrame = BASE
				* CFrame.new(0, PYRAMID + 13 + lit * 12, 0)
				* CFrame.Angles(time * 2, time * 3, 0)
			beam.hub.CFrame = BASE * CFrame.new(0, PYRAMID + 6, 0) * CFrame.Angles(0, time * 3, 0)
			if fire > 0 then
				for i, part in beam.parts do
					part.Transparency = (i - 1) * 0.3 + 0.1 * math.sin(time * 30)
				end
			end
			galaxy.hub.CFrame = BASE
				* CFrame.new(heaven)
				* CFrame.Angles(0.2, -time * (0.3 + smooth(climbed, 1, share) * 3), 0)
			rocks.step(V(0, 20, 0), CFrame.Angles(0, time * 0.2, 0), function(index)
				return 10 + math.sin(time + index) * 5 + fire * 20
			end)
			local rise = smooth(FIRE_AT, climbed, share)
			dna.rig.hub.CFrame = BASE
				* CFrame.new(V(0, PYRAMID + 26, 0):Lerp(heaven, rise ^ 1.6))
				* CFrame.Angles(0, time * (3 + rise * 12), 0)
			stage.tremble = lit * 0.7
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, heaven, realm, 160, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- Golden rings turn around each other and lock, one by one. Then the gate opens.

function Desert.gate(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local LOCKS = { 0.2, 0.29, 0.37, 0.44 }
	local OPEN = 0.52
	local THROUGH = 0.7
	local EXIT = V(0, 0, 640)
	local random = Random.new()
	local rings: { Kit.Rig } = {}
	local surface: { BasePart } = {}
	local surfaceAt: { Vector3 } = {}
	local hoops: { Kit.Rig } = {}
	local galaxy: Kit.Rig
	local dna: Helix.Dna
	local hole: Cosmos.Hole
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.85
			for ring = 1, 4 do
				local rig = Kit.rig(stage.folder)
				local radius = 38 + ring * 13
				local pieces = 24 + ring * 4
				for i = 1, pieces do
					local place = CFrame.Angles(0, 0, i / pieces * TAU) * CFrame.new(0, radius, 0)
					local wide = TAU * radius / pieces * 1.04
					Kit.solid(
						rig,
						V(wide, 7, 9),
						place,
						if i % 4 == 0 then STONE else GOLD:Lerp(BLACK, i % 2 * 0.18),
						if i % 4 == 0 then SAND else METAL
					)
					local sign = V(wide * random:NextNumber(0.25, 0.7), 1.3, 0.5)
					for _, front in { -4.7, 4.7 } do
						Kit.attach(
							rig,
							sign,
							place * CFrame.new(0, 0, front),
							if i % 3 == 0 then TEAL else realm.glow
						)
					end
				end
				rings[ring] = rig
			end
			for i = 1, 170 do
				local far = math.sqrt(i / 170) * 44
				local angle = i * 2.39996
				surfaceAt[i] = V(math.cos(angle) * far, math.sin(angle) * far, 0)
				local tint = if i % 5 == 0 then WHITE elseif i % 2 == 0 then TEAL else realm.glow
				surface[i] = Kit.part(stage.folder, V(6.4, 6.4, 0.6), tint)
				surface[i].Transparency = 0.15
			end
			for i = 1, 22 do
				local rig = Kit.rig(stage.folder)
				local tint = if i % 3 == 0 then TEAL elseif i % 3 == 1 then realm.glow else PURPLE
				Cosmos.polygon(rig, CFrame.identity, 4, 25 + i % 4 * 3, 2, tint)
				hoops[i] = rig
			end
			Cosmos.streaks(stage.folder, 130, 40, 520, 20, { realm.glow, realm.pale, TEAL, PURPLE })
			galaxy = Cosmos.galaxy(stage.folder, 210, 3, 240, { realm.glow, realm.hot, PURPLE })
			hole = Cosmos.hole(
				stage.folder,
				16,
				{ pale = realm.pale, glow = realm.glow, hot = realm.hot },
				CFrame.Angles(0.5, 0, 0.2)
			)
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(1.2)
			Kit.lamp(stage.folder, V(0, 0, -50), realm.pale, 60, 3)
			Kit.lamp(stage.folder, V(0, 70, -40), realm.glow, 60, 3)
			Score.rise("riseDesert", OPEN * seconds)
		end,
		shots = {
			{ at = 0, look = ZERO, far = 30, turn = 1, high = 4, lens = 58 },
			{ at = 0.12, look = ZERO, far = 320, turn = 0.8, high = 70, lens = 62, ease = "brake" },
			{ at = 0.3, look = ZERO, far = 200, turn = -0.6, high = 30, lens = 64, roll = 0.2 },
			{ at = 0.45, look = ZERO, far = 230, turn = -0.2, high = -30, lens = 58, roll = 0 },
			{ at = OPEN, look = ZERO, far = 130, turn = 0, lens = 50 },
			{ at = 0.56, look = ZERO, far = 215, turn = 0, high = 6, lens = 74, ease = "brake" },
			{ at = 0.62, look = V(0, 0, 30), far = 30, turn = 0, lens = 104, ease = "rush" },
			{
				at = THROUGH,
				look = V(0, 0, 330),
				far = 34,
				turn = 0,
				lens = 116,
				roll = 1.6,
				ease = "flow",
			},
			{
				at = 0.76,
				look = V(0, 0, 500),
				far = 40,
				turn = 0,
				lens = 120,
				roll = 3.14,
				ease = "flow",
			},
			{
				at = 0.81,
				look = EXIT,
				far = 330,
				turn = 0.7,
				high = 170,
				lens = 70,
				roll = 6.28,
				ease = "brake",
			},
			{ at = 0.88, look = EXIT, far = 240, turn = 1.2, high = 100, lens = 62, roll = 6.4 },
			{
				at = 1,
				look = EXIT,
				far = 5,
				turn = 2.4,
				high = 1,
				lens = 112,
				roll = 7.6,
				ease = "rush",
			},
		},
		beats = {
			{
				at = LOCKS[1],
				run = function()
					Score.play("clank", 0.9)
					Score.play("hit", 0.7)
					Kit.hit(stage, 0.8)
				end,
			},
			{
				at = LOCKS[2],
				run = function()
					Score.play("clank", 1, 1.12)
					Score.play("hit", 0.8)
					Kit.hit(stage, 0.9)
				end,
			},
			{
				at = LOCKS[3],
				run = function()
					Score.play("clank", 1.1, 1.26)
					Score.play("hit", 0.9)
					Kit.hit(stage, 1)
				end,
			},
			{
				at = LOCKS[4],
				run = function()
					Score.play("clank", 1.2, 1.5)
					Score.play("hit", 1)
					Kit.hit(stage, 1.2)
				end,
			},
			{
				at = OPEN,
				run = function()
					Score.play("nova")
					Cosmos.blast(stage, ZERO, realm, 240, 50)
					Score.rise("whoosh", 0.1 * seconds)
				end,
			},
			{
				at = 0.62,
				run = function()
					Score.play("launch")
					Kit.flash(stage, TEAL, 0.35)
					Kit.hit(stage, 1.4)
				end,
			},
			{
				at = 0.7,
				run = function()
					Score.play("whip", 1.2)
				end,
			},
			{
				at = 0.77,
				run = function()
					Score.play("slam", 0.8)
				end,
			},
			{
				at = 0.82,
				run = function()
					Score.rise("suck", 0.18 * seconds)
				end,
			},
		},
		step = function(share, time)
			for ring, rig in rings do
				local locked = LOCKS[ring]
				local free = 1 - smooth(locked - 0.07, locked, share)
				local wild = CFrame.Angles(
					time * (1.1 + ring * 0.3) * free,
					time * (1.6 - ring * 0.2) * free,
					0
				)
				local spin = if ring % 2 == 0 then 0.5 else -0.4
				rig.hub.CFrame = BASE
					* wild
					* CFrame.Angles(0, 0, time * spin * (1 + smooth(LOCKS[4], OPEN, share) * 5))
			end
			local open = smooth(OPEN - 0.01, OPEN + 0.03, share)
			local splash = math.exp(-5 * math.max(share - OPEN, 0) * seconds) * open
			local places: { CFrame } = {}
			for i, at in surfaceAt do
				local far = at.Magnitude
				-- Water standing upright, that shoots out once and then ripples.
				local wave = math.sin(far * 0.4 - time * 9) * 2.4 - splash * (90 - far * 2)
				places[i] = BASE
					* CFrame.new(at.X * open, at.Y * open, if open > 0 then wave else -900)
					* CFrame.Angles(math.sin(time * 4 + i) * 0.4, math.cos(time * 3 + i) * 0.4, 0)
			end
			Workspace:BulkMoveTo(surface, places, Enum.BulkMoveMode.FireCFrameChanged)
			for i, rig in hoops do
				rig.hub.CFrame = BASE
					* CFrame.new(0, 0, 30 + i * 22)
					* CFrame.Angles(0, 0, time * (if i % 2 == 0 then 1.2 else -1.2) + i * 0.3)
			end
			galaxy.hub.CFrame = BASE * CFrame.new(EXIT) * CFrame.Angles(0.5, -time * 0.8, 0.2)
			hole.step(time, stage.eye or ZERO, 1, EXIT)
			local gone = smooth(0.56, 0.62, share)
			dna.rig.hub.CFrame = BASE
				* CFrame.new(0, 0, if share < 0.62 then gone * 60 else stage.look.Z + 40)
				* CFrame.Angles(time * 2, time * 4, 0)
			stage.tremble = if share > 0.6 and share < 0.78
				then 0.9
				else smooth(0.3, OPEN, share) * 0.5
		end,
		finish = function()
			Score.play("slam")
			Score.play("sand", 0.8)
			Cosmos.blast(stage, EXIT, realm, 160, 44)
		end,
	}
end

return Desert
