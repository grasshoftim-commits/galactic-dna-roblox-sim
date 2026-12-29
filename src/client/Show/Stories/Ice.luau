--!strict
-- Three stories from the ice planet: an explosion that freezes in the middle, a planet with rings
-- that opens like a flower, and a crystal that grows around a black hole until it turns white.
-- See Show.Director for how they are told.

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
local ICE = Enum.Material.Ice

local FIRE = Color3.fromRGB(255, 120, 30)
local EMBER = Color3.fromRGB(255, 60, 20)
local GREEN = Color3.fromRGB(70, 255, 170)
local VIOLET = Color3.fromRGB(150, 90, 255)

local Ice = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

---------------------------------------------------------------------------
-- Absolute zero: a star explodes, and in the middle of it time freezes. The camera flies through the
-- standing explosion, then all of it shatters.

function Ice.zero(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local COUNT = 330
	local BANG, FREEZE, BREAK = 0.2, 0.29, 0.82
	local random = Random.new()
	local parts: { BasePart } = {}
	local out: { Vector3 } = {}
	local far: { number } = {}
	local warm: { Color3 } = {}
	local star: Cosmos.Orb
	local dna: Helix.Dna
	local front: { Cosmos.Shock } = {}
	local frozen = 0 -- how many are ice already
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = Color3.fromRGB(26, 8, 8)
			stage.glow = 0.9
			star = Cosmos.orb(stage.folder, Color3.fromRGB(255, 225, 150), FIRE)
			for i = 1, COUNT do
				local long = random:NextNumber(3, 15)
				local wide = random:NextNumber(0.8, 3.2)
				warm[i] = if i % 3 == 0
					then Color3.fromRGB(255, 220, 130)
					elseif i % 3 == 1 then FIRE
					else EMBER
				parts[i] = Kit.part(stage.folder, V(wide, wide, long), warm[i])
				out[i] = random:NextUnitVector()
				far[i] = random:NextNumber(0.2, 1) ^ 0.7 * 130
			end
			for i = 1, 3 do
				local place = CFrame.Angles(0.5 * i, 0, 0.9 * i)
				front[i] = Cosmos.shock(stage.folder, place, 170, seconds * 0.16, realm.pale)
				front[i].step(0)
			end
			dna = Helix.build(stage.folder, stage, realm.glow)
			Kit.lamp(stage.folder, V(0, 30, -40), realm.pale, 60, 3)
			Kit.lamp(stage.folder, V(0, -30, 40), realm.glow, 60, 3)
			Score.rise("riseWild", BANG * seconds)
		end,
		shots = {
			{ at = 0, look = ZERO, far = 90, turn = 0.6, high = 30, lens = 62 },
			{ at = BANG, look = ZERO, far = 36, turn = 0.2, high = 4, lens = 42, ease = "rush" },
			{ at = 0.26, look = ZERO, far = 260, turn = 0, high = 40, lens = 78, ease = "brake" },
			{ at = 0.36, look = ZERO, far = 235, turn = 0.25, high = 34, lens = 66 },
			-- Slowly through the frozen fire, then a whip to the other side.
			{
				at = 0.56,
				look = V(0, 0, 10),
				far = 74,
				turn = 1.8,
				high = 12,
				lens = 62,
				roll = 0.3,
				ease = "flow",
			},
			{
				at = 0.6,
				look = ZERO,
				far = 48,
				turn = 4.1,
				high = -16,
				lens = 72,
				roll = -0.3,
				ease = "brake",
			},
			{ at = 0.78, look = ZERO, far = 32, turn = 5.2, high = 6, lens = 56, roll = 0 },
			{ at = BREAK, look = ZERO, far = 27, turn = 5.3, high = 5, lens = 42 },
			{ at = 0.88, look = ZERO, far = 200, turn = 5.6, high = 44, lens = 82, ease = "brake" },
			{ at = 1, look = ZERO, far = 14, turn = 6.2, lens = 104, ease = "rush" },
		},
		beats = {
			{
				at = BANG,
				run = function()
					Score.play("nova", 0.9)
					Kit.flash(stage, Color3.fromRGB(255, 230, 170), 0.35)
					Kit.hit(stage, 1.8)
				end,
			},
			{
				at = FREEZE,
				run = function()
					Score.hush(0.06)
					Score.play("ice", 1.2)
					Score.play("drop")
					Kit.flash(stage, realm.pale, 0.5)
				end,
			},
			{
				at = 0.4,
				run = function()
					Score.bed("choir", 0.8)
				end,
			},
			{
				at = 0.48,
				run = function()
					Score.play("crack", 0.6)
				end,
			},
			{
				at = 0.6,
				run = function()
					Score.play("crack", 0.8)
					Score.rise("riseIce", 0.22 * seconds)
				end,
			},
			{
				at = 0.68,
				run = function()
					Score.play("crack", 1)
					Kit.hit(stage, 0.4)
				end,
			},
			{
				at = 0.74,
				run = function()
					Score.play("ice", 0.7)
					Kit.hit(stage, 0.6)
				end,
			},
			{
				at = 0.78,
				run = function()
					Score.play("crack", 1.3)
					Kit.hit(stage, 0.7)
				end,
			},
			{
				at = BREAK,
				run = function()
					Score.play("slam")
					Score.play("glass", 1.4)
					Score.play("ice", 1.2)
					Cosmos.blast(stage, ZERO, realm, 260, 70)
				end,
			},
		},
		step = function(share, time)
			local since = math.max(share - BANG, 0) / (FREEZE - BANG)
			local gone = math.min(since, 1)
			-- Almost still, but not quite: it creeps on.
			local creep = math.max(share - FREEZE, 0) * 0.12
			local blast = 1 - math.exp(-2.2 * gone) + creep
			local burst = math.max(share - BREAK, 0) * seconds
			local cold = smooth(FREEZE, FREEZE + 0.1, share)
			star.step(
				ZERO,
				if share < BANG then 14 + math.sin(time * 26) * share * 8 else mix(20, 9, cold),
				Color3.fromRGB(255, 225, 150):Lerp(realm.pale, cold)
			)
			stage.sky = Color3.fromRGB(26, 8, 8):Lerp(realm.sky:Lerp(BLACK, 0.6), cold)
			local wanted = math.floor(cold * COUNT)
			while frozen < wanted do
				frozen += 1
				local part = parts[frozen]
				if frozen % 5 ~= 0 then
					part.Material = ICE
					part.Color = realm.glow:Lerp(WHITE, frozen % 4 * 0.2)
				else
					part.Color = Kit.dim(realm.glow)
				end
			end
			local places: { CFrame } = {}
			for i in parts do
				local at = out[i] * (far[i] * blast + 4)
				local spin = CFrame.identity
				if burst > 0 then
					local speed = 0.6 + i % 5 * 0.3
					at += out[i] * burst * 120 * speed - V(0, 30 * burst ^ 2, 0)
					spin = CFrame.Angles(burst * 5 * speed, burst * 4, 0)
				end
				places[i] = BASE * CFrame.lookAt(at, at + out[i]) * spin
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			for i, shock in front do
				shock.step(math.max((share - FREEZE) * seconds - i * 0.08, 0))
			end
			dna.rig.hub.CFrame = BASE * CFrame.Angles(0.3, time * mix(6, 0.4, cold), 0)
			stage.tremble = if share < FREEZE then share * 2 else smooth(0.6, BREAK, share) * 0.7
		end,
		finish = function()
			Score.play("slam", 0.8)
			Cosmos.blast(stage, ZERO, realm, 120, 40)
		end,
	}
end

---------------------------------------------------------------------------
-- Low over the rings of an ice planet, through curtains of polar light, and the planet opens.

function Ice.rings(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local BLOOM = 0.68
	local random = Random.new()
	local planet: Cosmos.Globe
	local core: Cosmos.Orb
	local belt: { Kit.Rig } = {}
	local curtains: { BasePart } = {}
	local beam: Kit.Rig
	local dna: Helix.Dna
	local tilt = CFrame.Angles(0.12, 0, 0.22)
	local STRIPS, WIDE = 3, 46
	local function onRing(angle: number, far: number, high: number): Vector3
		return tilt * V(math.sin(angle) * far, high, -math.cos(angle) * far)
	end
	return {
		seconds = seconds,
		bed = "choir",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.75)
			stage.glow = 0.75
			planet = Cosmos.globe(stage.folder, 52, 130, function(part, index)
				part.Material = ICE
				part.Color = Color3.fromRGB(95, 170, 225):Lerp(WHITE, index % 5 * 0.16)
			end)
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			for band = 1, 3 do
				local rig = Kit.rig(stage.folder)
				for i = 1, 110 do
					local far = 74 + band * 24 + random:NextNumber(-10, 10)
					local size = random:NextNumber(1, 4.6)
					local place = CFrame.Angles(
						0,
						i / 110 * TAU + random:NextNumber(-0.03, 0.03),
						0
					) * CFrame.new(0, random:NextNumber(-1.6, 1.6), -far) * CFrame.Angles(
						i,
						i * 2,
						0
					)
					local tint = Color3.fromRGB(150, 205, 240)
						:Lerp(WHITE, random:NextNumber(0, 0.6))
					if i % 6 == 0 then
						Kit.attach(rig, Vector3.one * size * 0.6, place, realm.glow)
					else
						Kit.solid(rig, V(size, size * 0.7, size * 1.4), place, tint, ICE)
					end
				end
				belt[band] = rig
			end
			for strip = 1, STRIPS do
				for i = 1, WIDE do
					local tint = GREEN:Lerp(if strip == 2 then VIOLET else realm.glow, i / WIDE)
					local part = Kit.part(stage.folder, V(9, 70 + strip * 12, 0.6), tint)
					part.Transparency = 0.62
					curtains[(strip - 1) * WIDE + i] = part
				end
			end
			beam = Kit.rig(stage.folder)
			for i = 1, 3 do
				local size = V(i * 9 - 4, 700, i * 9 - 4)
				local tint = if i == 1 then WHITE else realm.glow
				Kit.attach(beam, size, tilt * CFrame.new(0, 360, 0), tint)
			end
			Kit.fade(beam, 1)
			dna = Helix.build(stage.folder, stage, realm.glow)
			dna.model:ScaleTo(1.8)
			Kit.lamp(stage.folder, V(-40, 50, -70), realm.pale, 60, 3)
			Score.play("launch", 0.7)
			Score.rise("riseIce", BLOOM * seconds)
		end,
		shots = {
			{ at = 0, look = ZERO, far = 480, turn = 1.4, high = 170, lens = 56, roll = -0.2 },
			{
				at = 0.14,
				look = onRing(0.9, 122, 6),
				far = 60,
				turn = 1.9,
				high = 16,
				lens = 84,
				ease = "rush",
			},
			-- Skims over the blocks of the ring.
			{
				at = 0.28,
				look = onRing(0, 122, 7),
				far = 40,
				turn = 0.9,
				high = 5,
				lens = 104,
				roll = 0.35,
				ease = "flow",
			},
			{
				at = 0.42,
				look = onRing(-1.2, 112, 8),
				far = 44,
				turn = 0.1,
				high = 7,
				lens = 104,
				roll = -0.25,
				ease = "flow",
			},
			{
				at = 0.47,
				look = ZERO,
				far = 250,
				turn = -0.5,
				high = 60,
				lens = 66,
				ease = "brake",
			},
			{ at = BLOOM, look = ZERO, far = 145, turn = 0.3, high = 70, lens = 50 },
			{
				at = 0.74,
				look = V(0, 26, 0),
				far = 330,
				turn = 0.6,
				high = 190,
				lens = 72,
				ease = "brake",
			},
			{ at = 0.88, look = ZERO, far = 170, turn = 1.4, high = 130, lens = 60, roll = 0.3 },
			{
				at = 1,
				look = ZERO,
				far = 10,
				turn = 2,
				high = 14,
				lens = 106,
				roll = 1.2,
				ease = "rush",
			},
		},
		beats = {
			{
				at = 0.14,
				run = function()
					Score.play("whip", 1.3)
				end,
			},
			{
				at = 0.22,
				run = function()
					Score.play("whip")
				end,
			},
			{
				at = 0.31,
				run = function()
					Score.play("whip", 1.2)
				end,
			},
			{
				at = 0.38,
				run = function()
					Score.play("whip")
				end,
			},
			{
				at = 0.47,
				run = function()
					Score.play("hit", 0.8)
				end,
			},
			{
				at = 0.55,
				run = function()
					Score.play("crack")
					Kit.hit(stage, 0.5)
				end,
			},
			{
				at = 0.61,
				run = function()
					Score.play("ice", 0.8)
					Kit.hit(stage, 0.8)
				end,
			},
			{
				at = 0.65,
				run = function()
					Score.play("crack", 1.4)
				end,
			},
			{
				at = BLOOM,
				run = function()
					Score.play("nova")
					Score.play("ice", 1.3)
					Cosmos.blast(stage, ZERO, realm, 300, 60)
				end,
			},
			{
				at = 0.78,
				run = function()
					Score.rise("suck", 0.22 * seconds)
				end,
			},
		},
		step = function(share, time)
			local since = math.max(share - BLOOM, 0) / (1 - BLOOM)
			local strain = smooth(0.5, BLOOM, share)
			local quake = strain * math.sin(time * 50) * 0.8
			planet.step(ZERO, tilt * CFrame.Angles(0, time * 0.15, 0), function(index, out)
				if since <= 0 then
					return quake + strain * (index % 4) * 1.4
				end
				-- From the top down, like petals.
				local go = math.max(since * 3 - (1 - out.Y) * 0.7, 0)
				return (1 - math.exp(-2 * go)) * (56 + index % 4 * 12)
			end)
			core.step(ZERO, 44 - 24 * smooth(0, 0.4, since))
			for band, rig in belt do
				local quick = if since > 0 then 1 + since * 7 else 1
				rig.hub.CFrame = BASE
					* tilt
					* CFrame.Angles(0, time * (0.34 - band * 0.06) * quick, 0)
			end
			local places: { CFrame } = {}
			for strip = 1, STRIPS do
				for i = 1, WIDE do
					local angle = (i / WIDE - 0.5) * 3.4 + strip * 2.1 + time * 0.12
					local sway = math.sin(i * 0.35 + time * 2 + strip) * 16
					local far = 165 + strip * 22 + sway
					local high = 34 + math.sin(i * 0.22 - time * 1.6) * 12
					local at = V(math.sin(angle) * far, high, math.cos(angle) * far)
					places[(strip - 1) * WIDE + i] = BASE
						* CFrame.lookAt(at, V(0, high, 0))
						* CFrame.Angles(0, math.cos(i * 0.35 + time * 2 + strip) * 0.6, 0)
				end
			end
			Workspace:BulkMoveTo(curtains, places, Enum.BulkMoveMode.FireCFrameChanged)
			if since > 0 then
				local shown = smooth(0, 0.12, since)
				for i, part in beam.parts do
					part.Transparency = 1 - shown * (1.05 - i * 0.3)
				end
				beam.hub.CFrame = BASE * CFrame.Angles(0, time * 2, 0)
			end
			dna.rig.hub.CFrame = BASE
				* CFrame.new(0, smooth(0.05, 0.6, since) * 60 * (1 - smooth(0.7, 1, since)), 0)
				* CFrame.Angles(0, time * 4, 0)
			stage.tremble = if share < 0.45 then 0.35 else strain * 0.8
		end,
		finish = function()
			Score.play("slam")
			Score.play("glass")
			Cosmos.blast(stage, ZERO, realm, 150, 44)
		end,
	}
end

---------------------------------------------------------------------------
-- A crystal grows around a black hole, in perfect symmetry, until the hole turns white and gives
-- everything back.

function Ice.crystal(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local ARMS = 6
	local TURN = 0.7
	local hole: Cosmos.Hole
	local white: Cosmos.Orb
	local swarm: Cosmos.Swarm
	local pieces: { { part: Part, at: CFrame, born: number, from: Vector3 } } = {}
	local parts: { BasePart } = {}
	local shocks: { Cosmos.Shock } = {}
	local random = Random.new()
	local dna: Helix.Dna
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.85
			hole = Cosmos.hole(
				stage.folder,
				15,
				{ pale = realm.pale, glow = realm.glow, hot = VIOLET },
				Kit.UPRIGHT
			)
			white = Cosmos.orb(stage.folder, WHITE, realm.glow)
			swarm = Cosmos.swarm(stage.folder, 110, function(i)
				return Kit.part(
					stage.folder,
					V(0.9, 0.9, 5 + i % 5 * 2),
					if i % 3 == 0 then VIOLET else realm.glow
				)
			end)
			-- One arm of a snowflake, six times.
			local function grow(
				place: CFrame,
				size: Vector3,
				born: number,
				tint: Color3,
				clear: boolean
			)
				for arm = 1, ARMS do
					local at = CFrame.Angles(0, 0, arm / ARMS * TAU) * place
					local part = Kit.part(stage.folder, size, tint)
					if clear then
						part.Material, part.Color, part.Reflectance = ICE, tint, 0.12
					end
					table.insert(pieces, {
						part = part,
						at = at,
						born = born + arm * 0.004,
						from = at.Position.Unit * 330 + V(0, 0, random:NextNumber(-200, 200)),
					})
					table.insert(parts, part)
				end
			end
			for i = 1, 9 do
				local far = 30 + i * 11
				local born = 0.1 + i * 0.05
				grow(
					CFrame.new(0, far, 0),
					V(6.5 - i * 0.4, 12, 6),
					born,
					Color3.fromRGB(140, 210, 250),
					true
				)
				grow(CFrame.new(0, far, -3.6), V(1.4, 10, 0.6), born + 0.03, realm.pale, false)
				if i % 2 == 1 or i > 6 then
					for side = -1, 1, 2 do
						local long = 34 - i * 2.4
						local lean = CFrame.new(0, far, 0) * CFrame.Angles(0, 0, side * 1.05)
						local place = lean * CFrame.new(0, long / 2, 0)
						grow(place, V(4, long, 4), born + 0.05, Color3.fromRGB(175, 225, 255), true)
						local tip = lean * CFrame.new(0, long, 0) * CFrame.Angles(0, 0, 0.78)
						grow(tip, V(4.6, 4.6, 4.6), born + 0.08, realm.glow, false)
					end
				end
			end
			for i = 1, 3 do
				shocks[i] = Cosmos.shock(
					stage.folder,
					if i == 1 then Kit.UPRIGHT else CFrame.Angles(i, 0, i),
					240 + i * 60,
					seconds * 0.24,
					if i == 2 then VIOLET else realm.pale
				)
				shocks[i].step(0)
			end
			dna = Helix.build(stage.folder, stage, realm.glow)
			Score.rise("suck", 0.26 * seconds)
		end,
		shots = {
			{ at = 0, look = ZERO, far = 420, turn = -1.2, high = 160, lens = 70 },
			{
				at = 0.18,
				look = ZERO,
				far = 70,
				turn = -0.3,
				high = 10,
				lens = 84,
				roll = -0.6,
				ease = "rush",
			},
			{ at = 0.24, look = ZERO, far = 118, turn = 0, lens = 72, roll = 0, ease = "brake" },
			{ at = 0.58, look = ZERO, far = 262, turn = 0, lens = 70, roll = 2.1, ease = "flow" },
			{ at = TURN, look = ZERO, far = 90, turn = 0.6, high = 20, lens = 44, roll = 3.14 },
			{
				at = 0.77,
				look = ZERO,
				far = 380,
				turn = 1,
				high = 80,
				lens = 80,
				roll = 3.4,
				ease = "brake",
			},
			{ at = 0.88, look = ZERO, far = 300, turn = 0.4, high = 30, lens = 66, roll = 5 },
			{ at = 1, look = ZERO, far = 8, turn = 0, lens = 112, roll = 6.28, ease = "rush" },
		},
		beats = {
			{
				at = 0.19,
				run = function()
					Score.play("slam", 0.7)
					Kit.hit(stage, 1)
					Score.bed("choir")
				end,
			},
			{
				at = 0.26,
				run = function()
					Score.play("crack", 0.7)
				end,
			},
			{
				at = 0.34,
				run = function()
					Score.play("bell", 0.4)
				end,
			},
			{
				at = 0.42,
				run = function()
					Score.play("crack", 0.9)
					Score.rise("riseIce", (TURN - 0.42) * seconds)
				end,
			},
			{
				at = 0.5,
				run = function()
					Score.play("bell", 0.5, 1.2)
				end,
			},
			{
				at = 0.58,
				run = function()
					Score.play("ice", 0.7)
					Kit.hit(stage, 0.7)
				end,
			},
			{
				at = TURN - 0.03,
				run = function()
					Score.hush(0.05)
				end,
			},
			{
				at = TURN,
				run = function()
					Score.play("nova")
					Score.play("glass", 1.3)
					Cosmos.blast(stage, ZERO, realm, 330, 70)
				end,
			},
			{
				at = 0.82,
				run = function()
					Score.rise("whoosh", 0.18 * seconds)
				end,
			},
		},
		step = function(share, time)
			local after = math.max(share - TURN, 0) * seconds
			hole.step(
				time,
				stage.eye or ZERO,
				if after > 0 then 0 else 1 + smooth(0.5, TURN, share) * 0.4
			)
			white.step(ZERO, if after > 0 then 17 + math.sin(time * 9) * 1.5 else 0)
			-- After the turn the same stream flows outwards.
			swarm.step(if after > 0 then 60 - time * 1.6 else time, Kit.UPRIGHT, 190, 0.3)
			local places: { CFrame } = {}
			local turn = CFrame.Angles(0, 0, time * 0.12)
			for i, piece in pieces do
				local come = smooth(piece.born, piece.born + 0.11, share)
				local at = piece.from:Lerp(piece.at.Position, come)
				if after > 0 then
					at += piece.at.Position.Unit * after * (24 + i % 5 * 10) + V(
						0,
						0,
						(i % 7 - 3) * after * 9
					)
				end
				places[i] = BASE
					* turn
					* CFrame.new(at)
					* piece.at.Rotation
					* CFrame.Angles((1 - come) * 6 + after * (i % 3) * 0.7, (1 - come) * 4, 0)
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			for i, shock in shocks do
				shock.step(math.max(after - (i - 1) * 0.13, 0))
			end
			dna.rig.hub.CFrame = BASE
				* CFrame.new(if after > 0 then V(0, 0, -26) else V(0, 0, -900))
				* CFrame.Angles(0, time * 5, 0.4)
			stage.tremble = smooth(0.4, TURN, share) * 0.6
		end,
		finish = function()
			Score.play("slam")
			Score.play("ice")
			Cosmos.blast(stage, ZERO, realm, 160, 44)
		end,
	}
end

return Ice
