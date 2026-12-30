--!strict
-- Two stories from the jungle: a tree that grows through a dead world and blooms among the stars,
-- and a snake as long as an ocean that crushes a planet.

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
local GRASS, WOOD, SLATE = Enum.Material.Grass, Enum.Material.Wood, Enum.Material.Slate

local LEAF = Color3.fromRGB(70, 200, 60)
local BARK = Color3.fromRGB(104, 68, 38)
local BLOSSOM = Color3.fromRGB(255, 80, 170)

local Jungle = {}

---------------------------------------------------------------------------
-- A seed falls onto a grey world, the tree breaks out on the other side, and its flower opens.

function Jungle.worldTree(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 34
	local top = V(0, 150, 0)
	local seed: Cosmos.Orb
	local world: Cosmos.Globe
	local heart: Cosmos.Orb
	local trunk: { { part: Part, place: CFrame, size: Vector3, at: number } } = {}
	local petals: { { rig: Kit.Rig, angle: number, row: number } } = {}
	local random = Random.new()
	local green: { boolean } = {}
	local function bough(from: Vector3, to: Vector3, wide: number, at: number, color: Color3)
		local part = Kit.part(stage.folder, V(0.05, 0.05, 0.05), color)
		part.Material, part.Color = if color == BARK then WOOD else GRASS, color
		local place = BASE * CFrame.lookAt((from + to) / 2, to, Vector3.xAxis)
		part.CFrame = place
		local size = V(wide, wide, (to - from).Magnitude * 1.15)
		table.insert(trunk, { part = part, place = place, size = size, at = at })
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.8)
			stage.glow = 0.8
			seed = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			heart = Cosmos.orb(stage.folder, realm.pale, BLOSSOM)
			world = Cosmos.globe(stage.folder, radius, 96, function(part, index)
				part.Material = SLATE
				part.Color = Color3.fromRGB(92, 92, 100):Lerp(BLACK, index % 5 * 0.1)
			end)
			-- Three strands wind around each other up to the flower.
			for strand = 0, 2 do
				local before = V(0, -radius, 0)
				for i = 1, 22 do
					local share = i / 22
					local turn = strand / 3 * TAU + share * 9
					local out = 9 * (1 - share * 0.75)
					local point = V(
						math.cos(turn) * out,
						mix(-radius, top.Y - 4, share),
						math.sin(turn) * out
					)
					bough(before, point, 7.5 - share * 5, 0.24 + share * 0.34, BARK)
					if share > 0.45 and i % 2 == strand % 2 then
						local side = V(math.cos(turn), 0.5, math.sin(turn)) * (34 - share * 14)
						bough(point, point + side, 1.6, 0.27 + share * 0.34, BARK)
						for leaf = 1, 3 do
							local from = point + side * (0.5 + leaf * 0.18)
							local to = from + random:NextUnitVector() * 9
							bough(from, to, 7, 0.3 + share * 0.34, LEAF)
						end
					end
					before = point
				end
			end
			for row = 1, 3 do
				for i = 1, 7 do
					local rig = Kit.rig(stage.folder)
					local long = 40 - row * 7
					local tint = BLOSSOM:Lerp(WHITE, (row - 1) * 0.28)
					for piece = 1, 4 do
						local wide = long * (0.24 + 0.2 * math.sin(piece / 4 * math.pi))
						local at = CFrame.new(0, piece * piece * 0.5, -long * (piece - 0.5) / 4)
							* CFrame.Angles(piece * 0.09, 0, 0)
						Kit.attach(rig, V(wide, 0.8, long / 4 + 1), at, tint)
					end
					local angle = (i + row * 0.5) / 7 * TAU
					table.insert(petals, { rig = rig, angle = angle, row = row })
				end
			end
			Kit.lamp(stage.folder, V(0, 60, -70), realm.glow, 60, 3)
			Score.rise("whoosh", 0.16 * seconds)
		end,
		shots = {
			shot(0, V(0, 170, 0), 26, -0.4, 6, 62),
			shot(0.16, V(0, 34, 0), 60, -0.2, 34, 70, "rush"),
			shot(0.24, ZERO, 125, 0.1, 16, 60, "brake"),
			shot(0.4, V(0, 50, 0), 120, 0.8, -10, 64),
			shot(0.6, V(0, 128, 0), 96, 1.8, -34, 66, "soft", 0.14),
			shot(0.68, top, 92, 2.1, 70, 60, "soft"),
			shot(0.82, top, 120, 2.7, 96, 58, "brake"),
			shot(1, top, 5, 3.3, 6, 106, "rush", 0.9),
		},
		beats = {
			beat(0.16, function()
				Score.play("slam")
				Cosmos.blast(stage, V(0, radius, 0), realm, 90, 30)
				Score.rise("riseWild", 0.52 * seconds)
			end),
			sound(0.26, "crack"),
			sound(0.36, "crack", 1, 1.2),
			sound(0.46, "crack", 1, 1.4),
			beat(0.7, function()
				Score.play("bell")
				Score.play("nova", 0.7)
				Score.bed("choir")
				Cosmos.blast(
					stage,
					top,
					{ hot = BLOSSOM, glow = realm.glow, pale = WHITE },
					170,
					60
				)
				Cosmos.nebula(stage.folder, top, V(180, 50, 180), BLOSSOM, realm.glow, 30)
			end),
		},
		step = function(share, time)
			local fall = math.clamp(share / 0.16, 0, 1)
			seed.step(V(0, mix(170, radius, fall ^ 2), 0), if fall < 1 then 2.6 else 0)
			-- Grass spreads from where the seed fell to the other side.
			local spread = smooth(0.18, 0.5, share)
			world.step(ZERO, CFrame.identity, function(index, out)
				if not green[index] and (1 - out.Y) / 2 < spread then
					green[index] = true
					world.parts[index].Material = GRASS
					world.parts[index].Color = LEAF:Lerp(BLACK, index % 4 * 0.14)
				end
				local near = math.abs((1 - out.Y) / 2 - spread)
				return if spread > 0 and spread < 1 then math.max(0.12 - near, 0) * 60 else 0
			end)
			for _, piece in trunk do
				local grown = Kit.overshoot(math.clamp((share - piece.at) / 0.07, 0, 1))
				if share > piece.at and share < piece.at + 0.1 then
					piece.part.Size = piece.size * math.max(grown, 0.02)
				end
			end
			local open = Kit.overshoot(math.clamp((share - 0.69) / 0.1, 0, 1))
			for _, petal in petals do
				local lift = if share < 0.6 then 0.02 else 1
				local bud = smooth(0.6, 0.68, share)
				local up = mix(1.45, 0.12 + petal.row * 0.28, open)
				put(
					petal.rig,
					CFrame.new(if lift < 1 then V(0, -2000, 0) else top - V(0, (1 - bud) * 20, 0))
						* CFrame.Angles(0, petal.angle + time * 0.25, 0)
						* CFrame.Angles(up, 0, 0)
				)
			end
			heart.step(top + V(0, 4, 0), smooth(0.66, 0.8, share) * 9 + smooth(0.9, 1, share) * 14)
			stage.tremble = if share > 0.16 and share < 0.6 then 0.3 else smooth(0.85, 1, share)
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 150, 40)
		end,
	}
end

---------------------------------------------------------------------------
-- The snake winds around a jungle world, tighter and tighter, and looks into the camera.

function Jungle.serpent(stage: Kit.Stage, realm: Realm.Realm, seconds: number): Story
	local radius = 40
	local count = 74
	local world: Cosmos.Globe
	local core: Cosmos.Orb
	local body: { BasePart } = {}
	local head: Kit.Rig
	local jaw: Kit.Rig
	local breakAt = 0.66 * seconds
	-- Where the snake is, `way` counts from the tail (0) to the head (1).
	local function spine(way: number, time: number, tight: number, dive: number): Vector3
		local turn = way * 15 + time * 0.9
		local high = mix(-0.95, 0.75, way)
		local out = math.sqrt(math.max(1 - high * high, 0)) * radius * tight + 5
		local coil = V(math.sin(turn) * out, high * radius * tight, -math.cos(turn) * out)
		local strike = V(0, 6, mix(0, -170, way))
			+ V(math.sin(way * 11 + time * 5) * 22, math.cos(way * 9 + time * 3) * 8, 0)
		return coil:Lerp(strike, smooth(0, 1, dive * 1.5 - (1 - way) * 0.5))
	end
	return {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.82)
			stage.glow = 0.8
			world = Cosmos.globe(stage.folder, radius, 100, function(part, index)
				part.Material = if index % 4 == 0 then SLATE else GRASS
				part.Color = if index % 4 == 0
					then BARK
					else LEAF:Lerp(BLACK, 0.2 + index % 5 * 0.12)
			end)
			core = Cosmos.orb(stage.folder, realm.pale, realm.glow)
			for i = 1, count do
				local share = i / count
				local wide = 9 * math.min(share * 3 + 0.12, 1)
				local bright = i % 6 == 0
				local part = Kit.part(stage.folder, V(wide, wide * 0.8, 6.6), realm.glow)
				if not bright then
					part.Material = Enum.Material.SmoothPlastic
					part.Color = if i % 2 == 0 then Color3.fromRGB(24, 92, 44) else LEAF
				end
				body[i] = part
			end
			head = Kit.rig(stage.folder)
			local skin = Color3.fromRGB(30, 116, 50)
			Kit.solid(head, V(15, 6, 18), CFrame.new(0, 2.5, -5), skin)
			Kit.solid(head, V(10, 4, 8), CFrame.new(0, 2.5, -16), LEAF)
			for _, x in { -1, 1 } do
				Kit.attach(head, V(2.6, 2.6, 4), CFrame.new(x * 6.6, 5, -8), realm.pale)
				Kit.attach(head, V(1, 2.8, 1.2), CFrame.new(x * 7.6, 5, -9), BLACK)
				local fang = CFrame.new(x * 3.4, -3, -17) * CFrame.Angles(0.15, 0, 0)
				Kit.solid(head, V(1.2, 7, 1.2), fang, WHITE)
			end
			jaw = Kit.rig(stage.folder)
			Kit.solid(jaw, V(13, 3, 20), CFrame.new(0, 0, -9), LEAF)
			Kit.attach(jaw, V(1.4, 0.6, 26), CFrame.new(0, 2, -14), Color3.fromRGB(255, 40, 80))
			Kit.lamp(stage.folder, V(0, 40, -90), realm.pale, 60, 4)
			Score.rise("riseWild", 0.6 * seconds)
		end,
		shots = {
			shot(0, V(0, 6, 0), 74, -0.9, -22, 72),
			shot(0.2, ZERO, 150, 0.1, 34, 60),
			shot(0.42, V(0, 14, 0), 104, 1.2, 40, 56, "soft", 0.12),
			shot(0.62, ZERO, 84, 1.7, 8, 46, "soft", -0.08),
			shot(0.7, ZERO, 250, 0, 34, 70, "brake"),
			shot(0.84, V(0, 4, -40), 190, 0, 14, 62),
			shot(1, V(0, 0, -150), 26, 0, 2, 100, "rush", 0.3),
		},
		beats = {
			sound(0.18, "crack"),
			sound(0.3, "beat", 1.2),
			sound(0.4, "crack", 1, 0.8),
			sound(0.48, "beat", 1.5),
			sound(0.55, "crack", 1.2, 0.7),
			beat(0.63, function()
				Score.hush(0.05)
			end),
			beat(0.66, function()
				Score.play("nova")
				Cosmos.blast(stage, ZERO, realm, 330, 64)
				Cosmos.nebula(stage.folder, ZERO, V(240, 90, 240), realm.glow, realm.hot, 40)
				Score.bed("choir")
			end),
			sound(0.8, "roar", 1.6, 0.6),
		},
		step = function(share, time)
			local squeeze = smooth(0.2, 0.64, share)
			local burst = math.max(time - breakAt, 0)
			local dive = smooth(0.68, 0.86, share)
			world.step(ZERO, CFrame.Angles(0, time * 0.1, 0), function(index, out)
				if burst > 0 then
					return (60 + index % 7 * 40) * (1 - math.exp(-2.4 * burst))
				end
				-- Squeezed in where the snake lies, bulging between its coils.
				return -squeeze * 7 * (0.5 + 0.5 * math.sin(out.Y * 16)) + squeeze * 2
			end)
			core.step(ZERO, if burst > 0 then 0 else radius * mix(0.78, 0.92, squeeze))
			local tight = mix(1.24, 0.98, squeeze)
			local places: { CFrame } = {}
			for i = 1, count do
				local way = i / count * smooth(-0.1, 0.24, share)
				local at = spine(way, time, tight, dive)
				places[i] = BASE * CFrame.lookAt(at, spine(way + 0.012, time, tight, dive))
			end
			Workspace:BulkMoveTo(body, places, Enum.BulkMoveMode.FireCFrameChanged)
			local place = BASE:ToObjectSpace(places[count])
			if dive > 0.5 then
				place = CFrame.lookAt(place.Position, place.Position - Vector3.zAxis)
			end
			local open = 0.1 + smooth(0.76, 0.84, share) * 0.75 + math.sin(time * 3) * 0.04
			put(head, place * CFrame.Angles(open * 0.4, 0, 0))
			put(jaw, place * CFrame.new(0, -2.5, 0) * CFrame.Angles(-open * 0.7, 0, 0))
			stage.tremble = if burst > 0
				then 0.8 * math.exp(-2 * burst) + dive * 0.5
				else squeeze * 0.7
		end,
		finish = function()
			Score.play("slam")
			Cosmos.blast(stage, ZERO, realm, 150, 40)
		end,
	}
end

return Jungle
