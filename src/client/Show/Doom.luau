--!strict
-- The end of the big city. The creature grows until it is as tall as the towers, its breath sweeps
-- over all of them, and then its element comes down from the sky: a sun of lava, a star of ice, the
-- heart of a thunderstorm or a planet of sand. What is left stays behind Show.Result.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local UserInputService = game:GetService("UserInputService")

local Types = require(Shared.Types)

local Bolt = require(script.Parent.Parent.Bolt)
local Breath = require(script.Parent.Breath)
local City = require(script.Parent.City)
local Cosmos = require(script.Parent.Cosmos)
local Director = require(script.Parent.Director)
local Fx = require(script.Parent.Fx)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Metro = require(script.Parent.Metro)
local Monuments = require(script.Parent.Monuments)
local Paint = require(script.Parent.Paint)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local GROUND, HEART = City.GROUND, Metro.HEART
local smooth = Kit.smooth

local BUDGET = 0.002 -- seconds of a frame that building may take
local SECONDS = { 11, 11, 11, 11, 11, 12, 13, 14.5, 16 } -- by rank
-- Shares of the scene.
local GROW, GROWN, CHARGE, FIRE, CEASE, HUSH, FALL, BLAST, BACK =
	0.09, 0.19, 0.24, 0.31, 0.6, 0.63, 0.71, 0.755, 0.93
local LARGE = 7 -- times its usual size
local STAND = V(0, GROUND, 58) -- where it stands then
local STREET = -16 -- and where Show.Result needs it
local JET_SPEED = 330
local REACH = 660 -- studs that the last shock wave travels
local WAVE = 2.1 -- seconds it takes
local MAX_GRIPS = 12 -- towers that hands from below pull into the ground

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- What an element does to a city.
type Look = {
	state: string, -- picture of the fronts afterwards
	kinds: number,
	sky: Color3,
	dust: Color3,
	star: string,
}
local LOOKS: { [string]: Look } = {
	magma = {
		state = "burnt",
		kinds = 2,
		sky = rgb(44, 13, 9),
		dust = rgb(52, 38, 38),
		star = "magma",
	},
	electro = {
		state = "dead",
		kinds = Paint.TOWERS,
		sky = rgb(12, 14, 50),
		dust = rgb(70, 84, 140),
		star = "electro",
	},
	ice = {
		state = "frozen",
		kinds = 2,
		sky = rgb(16, 32, 56),
		dust = rgb(214, 236, 250),
		star = "ice",
	},
	desert = {
		state = "sand",
		kinds = 2,
		sky = rgb(50, 29, 15),
		dust = rgb(206, 156, 88),
		star = "desert",
	},
	jungle = {
		state = "sand",
		kinds = 2,
		sky = rgb(12, 40, 22),
		dust = rgb(110, 150, 70),
		star = "jungle",
	},
	horror = {
		state = "haunted",
		kinds = 2,
		sky = rgb(24, 42, 34),
		dust = rgb(116, 140, 98),
		star = "horror",
	},
	olympus = {
		state = "dead",
		kinds = Paint.TOWERS,
		sky = rgb(44, 56, 110),
		dust = rgb(230, 222, 196),
		star = "olympus",
	},
	medieval = {
		state = "burnt",
		kinds = 2,
		sky = rgb(40, 18, 26),
		dust = rgb(96, 84, 84),
		star = "medieval",
	},
	shadow = {
		state = "dead",
		kinds = Paint.TOWERS,
		sky = rgb(24, 8, 48),
		dust = rgb(80, 50, 120),
		star = "shadow",
	},
	dino = {
		state = "burnt",
		kinds = 2,
		sky = rgb(56, 24, 12),
		dust = rgb(120, 92, 70),
		star = "dino",
	},
}

local SHOTS: { Director.Shot } = {
	-- The whole city, still at peace.
	{ at = 0, look = V(0, 30, 190), far = 470, turn = 0.75, high = 250, lens = 70 },
	{ at = GROW, look = V(0, 40, 120), far = 330, turn = 0.4, high = 150, lens = 62 },
	-- It grows.
	{
		at = GROW + 0.005,
		look = V(0, 40, 50),
		far = 150,
		turn = 0.25,
		high = -24,
		lens = 74,
		ease = "cut",
	},
	{ at = GROWN + 0.01, look = V(0, 62, 50), far = 215, turn = -0.1, high = -34, lens = 72 },
	{
		at = CHARGE,
		look = V(0, 62, 60),
		far = 190,
		turn = -0.5,
		high = 20,
		lens = 60,
		ease = "flow",
	},
	-- From behind: the jet shoots into the city.
	{
		at = FIRE,
		look = V(0, 50, 190),
		far = 330,
		turn = 0.42,
		high = 118,
		lens = 66,
		ease = "rush",
	},
	{
		at = 0.41,
		look = V(0, 44, 210),
		far = 370,
		turn = 0.24,
		high = 140,
		lens = 68,
		ease = "flow",
	},
	-- Between the towers, looking at its face.
	{ at = 0.412, look = V(0, 66, 70), far = 290, turn = 2.72, high = 12, lens = 66, ease = "cut" },
	{ at = 0.5, look = V(0, 72, 70), far = 225, turn = 2.95, high = 26, lens = 72, ease = "flow" },
	-- High above everything.
	{
		at = 0.502,
		look = V(0, 0, 200),
		far = 380,
		turn = -0.7,
		high = 320,
		lens = 72,
		ease = "cut",
	},
	{
		at = HUSH,
		look = V(0, 30, 210),
		far = 440,
		turn = -0.25,
		high = 230,
		lens = 70,
		ease = "flow",
	},
	-- Something appears in the sky.
	{
		at = HUSH + 0.003,
		look = V(0, 200, 246),
		far = 330,
		turn = 0.5,
		high = -178,
		lens = 78,
		ease = "cut",
	},
	{
		at = FALL,
		look = V(0, 190, 246),
		far = 300,
		turn = 0.36,
		high = -160,
		lens = 74,
		ease = "flow",
	},
	{
		at = BLAST - 0.004,
		look = V(0, 120, 246),
		far = 270,
		turn = 0.3,
		high = -60,
		lens = 66,
		ease = "rush",
	},
	{
		at = 0.8,
		look = V(0, 90, 246),
		far = 610,
		turn = 0.2,
		high = 190,
		lens = 76,
		ease = "brake",
	},
	{
		at = 0.87,
		look = V(0, 80, 230),
		far = 560,
		turn = -0.05,
		high = 150,
		lens = 72,
		ease = "flow",
	},
	{ at = BACK, look = V(0, 30, 110), far = 330, turn = -0.2, high = 70, lens = 66 },
	{ at = 1, look = V(0, 6, STREET), far = 44, turn = 0, high = 5, lens = 60, ease = "soft" },
}

local Doom = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

function Doom.act(
	stage: Kit.Stage,
	def: Types.CreatureDef,
	rank: number,
	raze: () -> ()
): (Kit.Act, () -> ())
	local realm = Realm.of(def.planet)
	local planet = if LOOKS[def.planet] then def.planet else "electro"
	local stormy = planet == "electro" or planet == "olympus" -- lightning all the time
	local look = LOOKS[planet]
	local seconds = SECONDS[rank]
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.5 else 1
	local floats = def.motion == "Float"
	for kind = 1, look.kinds do
		Paint.order({ `{look.state} {kind}` })
	end

	-- Built little by little during the scenes before.
	local frame = 0
	local metro: Metro.Metro
	local worker = coroutine.create(function()
		metro = Metro.build(stage.home, function()
			if os.clock() - frame > BUDGET then
				coroutine.yield()
			end
		end)
	end)
	local function work(finish: boolean)
		while coroutine.status(worker) ~= "dead" do
			frame = if finish then math.huge else os.clock()
			local worked, problem = coroutine.resume(worker)
			if not worked then
				error(problem)
			elseif not finish then
				return
			end
		end
	end

	local home: Folder -- what stays until the show is over
	local model: Model
	local sculpts, limbs
	local full, low = 1, 0
	local bricked = false
	local breath: Breath.Breath
	local muzzle: Part
	local jets: { ParticleEmitter } = {}
	local core: { Beam } = {}
	local aimAt: Attachment
	local impact: Part
	local glare: Paint.Disc
	local vortex: Paint.Disc
	local cracks: Paint.Disc
	local rings: { Paint.Disc } = {}
	local star: BasePart
	local starFire: ParticleEmitter
	local pillar: Part
	local front: { Part } = {}
	local hearths: { Part } = {}
	local nextHearth = 1
	local puffs: { ParticleEmitter } = {}
	local nextPuff = 1
	local clouds: { ParticleEmitter } = {}
	local fountain: Part? = nil
	local monument: { { part: BasePart, from: CFrame, to: CFrame, wait: number, size: Vector3 } } =
		{}
	local spikes: { { part: Part, foot: CFrame, tall: number, born: number } } = {}
	local hands: { { rig: Kit.Rig, foot: CFrame, tall: number, born: number } } = {}
	local grips = 0
	local queue: { { at: number, run: () -> () } } = {}
	local nextBolt, nextCrash, lastTime = 0, 0, 0
	local blastAt: number? = nil
	local rear, thrust, facing = 0, 0, 0
	local doomed: { [Metro.Tower]: boolean } = {}

	local function later(wait: number, run: () -> ())
		table.insert(queue, { at = os.clock() + wait, run = run })
	end
	local function puff(at: Vector3, size: number, count: number)
		local emitter = puffs[nextPuff]
		nextPuff = nextPuff % #puffs + 1
		(emitter.Parent :: Part).CFrame = BASE * CFrame.new(at)
		emitter.Size = NumberSequence.new(size * 0.5, size)
		emitter:Emit(math.max(math.round(count * thrift), 1))
	end
	local function crash(volume: number)
		local now = os.clock()
		if now >= nextCrash then
			nextCrash = now + 0.16
			Score.play(
				if random:NextNumber() < 0.5 then "slam" else "hit",
				volume,
				random:NextNumber(0.7, 1)
			)
		end
	end
	local function splinters(at: Vector3, count: number, speed: number, large: number)
		Kit.burst(stage, at, math.round(count * thrift), speed, function(index)
			local size = Vector3.one * large * (0.4 + index % 4 * 0.35)
			if index % 3 == 0 then
				return size * 0.6, realm.glow, nil
			end
			return size, look.dust:Lerp(BLACK, 0.35), realm.material
		end)
	end
	-- The place keeps burning, freezing, sparking or blowing.
	local function settle(at: Vector3, wide: number)
		local hearth = hearths[nextHearth]
		if not hearth then
			return
		end
		nextHearth += 1
		hearth.Size = V(wide, 2, wide)
		hearth.CFrame = BASE * CFrame.new(at)
		for _, emitter in hearth:GetChildren() do
			if emitter:IsA("ParticleEmitter") then
				emitter.Enabled = true
			end
		end
	end
	local function spike(foot: Vector3, tall: number, way: Vector3)
		local part = Kit.part(home, V(tall * 0.2, 0.1, tall * 0.2), realm.hot:Lerp(WHITE, 0.6))
		part.Material = Enum.Material.Ice
		part.Color = realm.hot:Lerp(WHITE, random:NextNumber(0.35, 0.9))
		local lean = CFrame.fromAxisAngle(
			(V(0, 1, 0):Cross(way) + V(0.001, 0, 0)).Unit,
			random:NextNumber(0.1, 0.6)
		)
		table.insert(spikes, {
			part = part,
			foot = BASE * CFrame.new(foot) * lean * CFrame.Angles(0, random:NextNumber(0, TAU), 0),
			tall = tall,
			born = os.clock(),
		})
	end

	-- Two ghostly hands grab a tower and drag it down; the floors stay together on the way.
	local function grab(tower: Metro.Tower, side: Vector3)
		grips += 1
		local foot = V(tower.foot.X, GROUND, tower.foot.Z)
		local tall = math.clamp(tower.height * 0.85, 60, 150)
		for _, way in { -1, 1 } do
			local rig = Kit.rig(home)
			Realm.hand(rig, tall, realm.glow)
			local spot = foot + side * way * (tower.wide * 0.6 + tall * 0.14)
			table.insert(hands, {
				rig = rig,
				foot = BASE * CFrame.lookAt(spot, foot),
				tall = tall,
				born = os.clock(),
			})
		end
		for _, floor in tower.floors do
			metro.fly(floor, 0.55, Metro.sink(floor, tower.height * 0.8, Vector3.zero, 2))
		end
		later(0.55, function()
			puff(foot + V(0, 10, 0), 70, 4)
			crash(0.5)
		end)
	end

	local function dress(tower: Metro.Tower)
		for index, floor in tower.floors do
			for i, part in floor.parts do
				if i == 1 then
					Paint.wear(part, `{look.state} {(tower.kind + index) % look.kinds + 1}`)
				else
					part.Material = Enum.Material.Slate
					part.Color = look.dust:Lerp(BLACK, 0.55)
				end
			end
		end
	end

	-- The breath has reached a tower.
	local function strike(tower: Metro.Tower)
		if tower.hit then
			return
		end
		tower.hit = true
		dress(tower)
		local away = V(tower.foot.X - STAND.X, 0, tower.foot.Z - STAND.Z).Unit
		local side = (away + V(random:NextNumber(-0.7, 0.7), 0, random:NextNumber(-0.7, 0.7))).Unit
		local top = tower.floors[#tower.floors]
		local count = #tower.floors
		splinters(top.middle.Position, 5, 110, 5)
		puff(tower.foot + V(0, tower.height * 0.6, 0), 62, 3)
		crash(0.4)
		if planet == "horror" and grips < MAX_GRIPS * thrift and random:NextNumber() < 0.5 then
			grab(tower, side)
		elseif planet == "ice" then
			for _ = 1, 2 do
				local turn = random:NextNumber(0, TAU)
				local way = V(math.cos(turn), 0, math.sin(turn))
				spike(tower.foot + way * tower.wide * 0.55, random:NextNumber(34, 80), way)
			end
			if random:NextNumber() < 0.4 then
				metro.fly(top, random:NextNumber(0.2, 1), Metro.topple(top, side, 1.3, 6))
			end
		elseif planet == "electro" then
			-- Torn off, the pieces hang in the storm.
			for index, floor in tower.floors do
				if index == 1 and count > 1 then
					continue
				end
				local start, lift = floor.middle, random:NextNumber(14, 40) + index * 14
				local spin = V(
					random:NextNumber(-0.4, 0.4),
					random:NextNumber(-0.8, 0.8),
					random:NextNumber(-0.4, 0.4)
				)
				metro.fly(floor, random:NextNumber(0, 0.4), function(time)
					local up = 1 - math.exp(-time * 0.9)
					return CFrame.new(0, lift * up + math.sin(time * 1.6 + index) * 3 * up, 0)
						* start
						* CFrame.Angles(spin.X * time, spin.Y * time, spin.Z * time),
						false
				end)
			end
		else
			for index = count, 1, -1 do
				local floor = tower.floors[index]
				local wait = random:NextNumber(0.05, 0.35) + (count - index) * 0.22
				if index > 1 or random:NextNumber() < 0.45 then
					metro.fly(
						floor,
						wait,
						Metro.topple(floor, side, random:NextNumber(1, 1.7), floor.size.X * 0.3)
					)
					later(wait + 1.4, function()
						puff(floor.middle.Position, 54, 2)
						crash(0.3)
					end)
				else
					-- The lowest one melts or trickles away.
					local lean =
						V(random:NextNumber(-0.16, 0.16), 0, random:NextNumber(-0.16, 0.16))
					local depth = floor.size.Y * random:NextNumber(0.3, 0.65)
					metro.fly(floor, wait, Metro.sink(floor, depth, lean, 3.4))
				end
			end
		end
		if random:NextNumber() < 0.6 then
			settle(tower.foot + V(0, tower.floors[1].size.Y * 0.5, 0), tower.wide * 0.8)
		end
	end

	-- The last shock wave has reached it.
	local function shatter(tower: Metro.Tower, distance: number)
		tower.gone = true
		if not tower.hit then
			tower.hit = true
			dress(tower)
			if random:NextNumber() < 0.3 then
				settle(tower.foot + V(0, 8, 0), tower.wide * 0.8)
			end
		end
		local way = V(tower.foot.X - HEART.X, 0, tower.foot.Z - HEART.Z)
		way = if way.Magnitude < 1 then Vector3.zAxis else way.Unit
		local force = 1.25 - distance / REACH * 0.7
		for index, floor in tower.floors do
			local down = floor.middle.Position.Y < GROUND + floor.size.Y * 0.35
			if
				(index == 1 and random:NextNumber() < 0.75) or (down and random:NextNumber() < 0.7)
			then
				local lean = V(way.Z, 0, -way.X) * random:NextNumber(0.05, 0.3)
				metro.fly(
					floor,
					0,
					Metro.sink(floor, floor.size.Y * random:NextNumber(0.15, 0.45), lean, 0.5)
				)
				continue
			end
			local speed = way * random:NextNumber(60, 190) * force
				+ V(
					random:NextNumber(-30, 30),
					random:NextNumber(40, 135) * force,
					random:NextNumber(-30, 30)
				)
			local spin =
				V(random:NextNumber(-3, 3), random:NextNumber(-2, 2), random:NextNumber(-3, 3))
			metro.fly(floor, 0, Metro.thrown(floor, speed, spin))
		end
		if random:NextNumber() < 0.35 then
			puff(tower.foot + V(0, 14, 0), 76, 3)
		end
		if planet == "ice" and random:NextNumber() < 0.6 then
			spike(tower.foot, random:NextNumber(50, 120) * force, way)
		end
	end

	-- Rises where the tallest tower stood.
	local function buildMonument()
		local function rise(part: BasePart, to: CFrame, depth: number, wait: number)
			local place = BASE * CFrame.new(HEART) * to
			part.CFrame = place * CFrame.new(0, -depth - 500, 0)
			table.insert(monument, {
				part = part,
				from = place - V(0, depth, 0),
				to = place,
				wait = wait,
				size = part.Size,
			})
		end
		if planet == "magma" then
			-- A volcano, rough rings of rock with lava between them.
			for level = 0, 8 do
				local wide = 82 - level * 7.4
				local count = 9
				for i = 1, count do
					local turn = (i + level % 2 * 0.5) / count * TAU
					local size = V(wide * 0.78, 17, 26) * random:NextNumber(0.9, 1.15)
					local part = Kit.part(home, size, rgb(44, 32, 32))
					local hot = (i + level * 2) % 3 == 0
					part.Material = if hot then Enum.Material.CrackedLava else Enum.Material.Basalt
					part.Color = if hot
						then rgb(255, 110, 30)
						else rgb(44, 32, 32):Lerp(BLACK, random:NextNumber(0, 0.4))
					local at = CFrame.Angles(0, turn, 0)
						* CFrame.new(0, level * 13, wide)
						* CFrame.Angles(
							-0.5,
							random:NextNumber(-0.2, 0.2),
							random:NextNumber(-0.12, 0.12)
						)
					rise(part, at, 170, level * 0.03)
				end
			end
			local mouth = Kit.part(home, V(6, 40, 40), rgb(255, 190, 70))
			mouth.Shape = Enum.PartType.Cylinder
			rise(mouth, CFrame.new(0, 100, 0) * CFrame.Angles(0, 0, math.pi / 2), 170, 0.2)
			local crater = Kit.part(home, V(24, 4, 24), BLACK)
			crater.Transparency = 1
			crater.CFrame = BASE * CFrame.new(HEART + V(0, 122, 0))
			Fx.fire(crater, 74, 0.9, true)
			Kit.emitter(crater, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(realm.pale, realm.glow),
				Rate = 90 * thrift,
				Lifetime = NumberRange.new(2, 3.4),
				Speed = NumberRange.new(90, 190),
				SpreadAngle = Vector2.new(26, 26),
				Acceleration = V(0, -95, 0),
				Size = NumberSequence.new(12, 3),
			})
			for _, emitter in crater:GetChildren() do
				(emitter :: ParticleEmitter).Enabled = false
			end
			fountain = crater
		elseif planet == "desert" then
			for level = 0, 11 do
				local wide = 170 - level * 14
				local part = Kit.part(home, V(wide, 11, wide), rgb(214, 164, 88))
				part.Material = Enum.Material.Sandstone
				part.Color = rgb(222, 172, 94):Lerp(rgb(150, 100, 50), level % 2 * 0.3)
				rise(part, CFrame.new(0, 5 + level * 11, 0), 180, 0)
				if level % 3 == 2 then
					rise(
						Kit.part(home, V(wide + 1, 1.4, wide + 1), realm.glow),
						CFrame.new(0, level * 11, 0),
						180,
						0
					)
				end
			end
			rise(
				Kit.part(home, V(15, 15, 15), realm.pale),
				CFrame.new(0, 142, 0) * CFrame.Angles(0.6, 0.7, 0),
				180,
				0
			)
		elseif planet == "ice" then
			for i = 1, 26 do
				local out = i / 26
				local tall = 230 * (1 - out) ^ 1.2 + random:NextNumber(40, 70)
				local turn = i * 2.4
				local part = Kit.part(home, V(tall * 0.17, tall, tall * 0.17), WHITE)
				part.Material = if i % 6 == 0 then Enum.Material.Neon else Enum.Material.Ice
				part.Color = if i % 6 == 0
					then Kit.dim(realm.glow)
					else realm.hot:Lerp(WHITE, random:NextNumber(0.3, 0.85))
				local at = CFrame.Angles(0, turn, 0)
					* CFrame.new(0, 0, out * 74)
					* CFrame.Angles(out * 0.75, random:NextNumber(0, 1), 0)
					* CFrame.new(0, tall * 0.42, 0)
				rise(part, at, 260, out * 0.25)
			end
		else
			Monuments.build(planet, realm, home, random, rise)
		end
	end

	local act = Director.act(stage, {
		seconds = seconds,
		plain = true,
		shots = SHOTS,
		begin = function()
			work(true)
			raze()
			metro.show(true)
			home = Instance.new("Folder")
			home.Name = "Doom"
			home.Parent = stage.home
			stage.glow = 0.4
			Score.bed("choir")
			Score.rise("riseWild", GROWN * seconds, 0.8)

			model, sculpts, limbs = Kit.creature(stage.folder, def, nil, Kit.RESULT_SIZE)
			local scale, _, feet = Kit.fit(model)
			full, low = scale, feet
			bricked = Kit.brickUp(sculpts)
			breath = Breath.new(stage.folder, realm, model, sculpts, limbs)
			Kit.lamp(stage.folder, V(-70, 130, -60), realm.glow:Lerp(WHITE, 0.6), 60, 2)

			pillar = Kit.part(stage.folder, V(900, 1, 1), realm.pale)
			pillar.Shape = Enum.PartType.Cylinder

			-- The giant jet.
			muzzle = Kit.part(stage.folder, Vector3.one * 4, BLACK)
			muzzle.Transparency = 1
			impact = Kit.part(stage.folder, V(40, 4, 40), BLACK)
			impact.Transparency = 1
			local lips = Instance.new("Attachment")
			lips.CFrame = CFrame.Angles(0, math.pi / 2, 0)
			lips.Parent = muzzle
			aimAt = Instance.new("Attachment")
			aimAt.Parent = impact
			for index = 1, 2 do
				local beam = Instance.new("Beam")
				beam.Attachment0, beam.Attachment1 = lips, aimAt
				beam.FaceCamera = true
				beam.Segments = 10
				beam.LightEmission, beam.LightInfluence = 1, 0
				beam.Texture = Kit.SMOKE -- its edges are soft
				beam.TextureLength = 0.2
				beam.TextureSpeed = 4
				beam.Width0, beam.Width1 = 12 * index, 36 * index
				beam.Color = if index == 1
					then ColorSequence.new(WHITE, realm.pale)
					else ColorSequence.new(realm.glow, realm.hot)
				beam.Transparency = NumberSequence.new(if index == 1 then 0.1 else 0.35)
				beam.Enabled = false
				beam.Parent = muzzle
				core[index] = beam
			end
			local colors = ColorSequence.new({
				ColorSequenceKeypoint.new(0, realm.pale),
				ColorSequenceKeypoint.new(0.35, realm.glow),
				ColorSequenceKeypoint.new(1, realm.hot),
			})
			jets[1] = Fx.film(muzzle, Fx.JET, {
				Enabled = false,
				EmissionDirection = Enum.NormalId.Front,
				Color = colors,
				Rate = 120 * thrift,
				Speed = NumberRange.new(JET_SPEED * 0.92, JET_SPEED),
				SpreadAngle = Vector2.new(3, 3),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-90, 90),
				Size = Fx.keys({ { 0, 9 }, { 0.3, 24 }, { 1, 62 } }),
				Transparency = Fx.keys({ { 0, 0.3 }, { 0.7, 0.3 }, { 1, 1 } }),
			})
			jets[2] = Kit.emitter(muzzle, {
				Enabled = false,
				EmissionDirection = Enum.NormalId.Front,
				Texture = Kit.SPARKLE,
				Color = colors,
				Rate = 80 * thrift,
				Speed = NumberRange.new(JET_SPEED * 0.7, JET_SPEED * 1.1),
				SpreadAngle = Vector2.new(7, 7),
				Size = NumberSequence.new(7, 0),
			})
			-- Where it hits, everything is thrown up.
			jets[3] = Fx.film(impact, if planet == "magma" then Fx.FLAMES else Fx.JET, {
				Enabled = false,
				Color = if planet == "magma" then ColorSequence.new(WHITE) else colors,
				Rate = 60 * thrift,
				Lifetime = NumberRange.new(0.8, 1.6),
				Speed = NumberRange.new(20, 90),
				SpreadAngle = Vector2.new(40, 40),
				Rotation = NumberRange.new(-20, 20),
				Size = Fx.keys({ { 0, 30 }, { 0.4, 80 }, { 1, 50 } }),
				Transparency = Fx.keys({ { 0, 0.5 }, { 0.5, 0.25 }, { 1, 1 } }),
				ZOffset = 8,
			})
			jets[4] = Fx.film(impact, Fx.JET, {
				Enabled = false,
				Color = ColorSequence.new(look.dust),
				LightEmission = 0.05,
				Rate = 26 * thrift,
				Lifetime = NumberRange.new(2, 3.4),
				Speed = NumberRange.new(20, 60),
				SpreadAngle = Vector2.new(60, 60),
				Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(40, 110),
				Transparency = Fx.keys({ { 0, 1 }, { 0.2, 0.35 }, { 1, 1 } }),
			})
			for index = 1, 10 do
				local spot = Kit.part(home, V(14, 10, 14), BLACK)
				spot.Transparency = 1
				puffs[index] = Fx.film(spot, Fx.JET, {
					Enabled = false,
					Color = ColorSequence.new(look.dust, look.dust:Lerp(BLACK, 0.4)),
					LightEmission = 0.08,
					Lifetime = NumberRange.new(1.4, 2.8),
					Speed = NumberRange.new(14, 50),
					Drag = 1.4,
					SpreadAngle = Vector2.new(180, 180),
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-30, 30),
					Transparency = NumberSequence.new(0.3, 1),
				})
			end
			for index = 1, math.round(38 * thrift) do
				local hearth = Kit.part(home, V(30, 2, 30), BLACK)
				hearth.Transparency = 1
				hearth.CFrame = BASE * CFrame.new(0, -900, 0)
				if planet == "magma" then
					Fx.fire(hearth, random:NextNumber(38, 62), 0.55, index % 2 == 0)
				elseif planet == "ice" then
					Fx.mist(hearth, 60, realm.pale, 4)
				elseif planet == "desert" then
					Fx.mist(hearth, 70, look.dust, 5)
				else
					Kit.emitter(hearth, {
						Texture = Kit.SPARKLE,
						Color = ColorSequence.new(realm.pale, realm.glow),
						Rate = 16,
						Lifetime = NumberRange.new(0.6, 1.8),
						Speed = NumberRange.new(20, 60),
						SpreadAngle = Vector2.new(50, 50),
						Size = NumberSequence.new(5, 0),
					})
					if index % 2 == 0 then
						Fx.smoke(hearth, 44, look.dust:Lerp(BLACK, 0.4), 2)
					end
				end
				for _, emitter in hearth:GetChildren() do
					if emitter:IsA("ParticleEmitter") then
						emitter.Enabled = false
					end
				end
				hearths[index] = hearth
			end

			-- What comes down from the sky.
			star = Paint.ball(stage.folder, `star {look.star}`, realm.glow)
			star.Size = Vector3.one * 0.1
			star.CFrame = BASE * CFrame.new(0, -900, 0)
			starFire = Fx.film(star, Fx.JET, {
				Enabled = false,
				Color = colors,
				Shape = Enum.ParticleEmitterShape.Sphere,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				LockedToPart = true,
				Rate = 110 * thrift,
				Lifetime = NumberRange.new(0.5, 1),
				Speed = NumberRange.new(8, 30),
				Rotation = NumberRange.new(0, 360),
				Size = Fx.keys({ { 0, 14 }, { 0.4, 34 }, { 1, 12 } }),
				Transparency = Fx.keys({ { 0, 1 }, { 0.25, 0.45 }, { 1, 1 } }),
			})
			glare = Paint.disc(stage.folder, "glow", realm.glow, 2, true)
			vortex = Paint.disc(home, "swirl", realm.glow, 1.7)
			cracks = Paint.disc(home, "cracks", realm.glow, 2.4, true)
			for index = 1, 3 do
				rings[index] =
					Paint.disc(stage.folder, "ring", if index == 2 then WHITE else realm.pale, 3)
			end
			for index = 1, math.round(30 * thrift) do
				local part = Kit.part(stage.folder, V(30, 6, 30), BLACK)
				part.Transparency = 1
				part.CFrame = BASE * CFrame.new(0, -900, 0)
				Fx.film(part, if planet == "magma" and index % 2 == 0 then Fx.FLAMES else Fx.JET, {
					Enabled = false,
					Color = if planet == "magma" and index % 2 == 0
						then ColorSequence.new(WHITE)
						else colors,
					Rate = 26,
					Lifetime = NumberRange.new(0.5, 1.1),
					Speed = NumberRange.new(10, 50),
					SpreadAngle = Vector2.new(20, 20),
					Rotation = NumberRange.new(-15, 15),
					Size = Fx.keys({ { 0, 40 }, { 0.5, 84 }, { 1, 50 } }),
					Transparency = Fx.keys({ { 0, 0.5 }, { 0.5, 0.35 }, { 1, 1 } }),
				})
				front[index] = part
			end
			buildMonument()
			-- The cloud of the explosion, a stem with a wide head.
			for index = 1, 5 do
				local head = index > 2
				local spot = Kit.part(home, if head then V(90, 24, 90) else V(26, 60, 26), BLACK)
				spot.Transparency = 1
				spot.CFrame = BASE * CFrame.new(HEART + V(0, if head then 60 else 20, 0))
				clouds[index] = Fx.film(spot, Fx.JET, {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, realm.pale),
						ColorSequenceKeypoint.new(0.14, realm.glow),
						ColorSequenceKeypoint.new(0.4, look.dust:Lerp(realm.hot, 0.35)),
						ColorSequenceKeypoint.new(1, look.dust:Lerp(BLACK, 0.45)),
					}),
					LightEmission = 0.2,
					Rate = 0,
					Lifetime = NumberRange.new(4, 7),
					Speed = if head then NumberRange.new(150, 210) else NumberRange.new(20, 150),
					Drag = 1.15,
					SpreadAngle = if head then Vector2.new(24, 24) else Vector2.new(5, 5),
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-16, 16),
					Size = if head
						then Fx.keys({ { 0, 40 }, { 0.2, 120 }, { 1, 190 } })
						else Fx.keys({ { 0, 40 }, { 1, 90 } }),
					Transparency = Fx.keys({ { 0, 0.1 }, { 0.5, 0.25 }, { 1, 1 } }),
				})
			end
		end,
		beats = {
			{
				at = GROW,
				run = function()
					Score.play("suck", 0.7)
					Score.play(realm.sting, 0.7)
					Kit.flash(stage, realm.pale, 0.3)
				end,
			},
			{
				at = GROWN,
				run = function()
					Score.play("slam", 1, 0.65)
					Score.play("roar", 1, 0.7)
					Kit.hit(stage, 2.4)
					Kit.speedLines(stage.root, realm.glow)
					Kit.wave(stage, STAND, realm.glow, 330, 0.8)
					splinters(STAND + V(0, 6, 0), 26, 170, 6)
					puff(STAND + V(-30, 8, 0), 90, 5)
					puff(STAND + V(30, 8, 0), 90, 5)
				end,
			},
			{
				at = CHARGE,
				run = function()
					Score.rise(realm.rise, (FIRE - CHARGE) * seconds)
				end,
			},
			{
				at = FIRE,
				run = function()
					Score.play("nova", 0.9)
					Score.play("roar", 1, 0.8)
					Score.play(realm.breath.sound, 1, 0.8)
					Kit.flash(stage, realm.pale, 0.35)
					Kit.hit(stage, 2.4)
					Kit.speedLines(stage.root, realm.glow)
					for _, item in jets do
						item.Enabled = true
					end
					for _, beam in core do
						beam.Enabled = true
					end
				end,
			},
			{
				at = 0.412,
				run = function()
					Score.play("roar", 0.8, 0.75)
					Score.play(realm.breath.sound, 0.9, 0.7)
				end,
			},
			{
				at = 0.502,
				run = function()
					Score.play(realm.voice, 0.9)
					Kit.hit(stage, 1.6)
				end,
			},
			{
				at = CEASE,
				run = function()
					for _, item in jets do
						item.Enabled = false
					end
					for _, beam in core do
						beam.Enabled = false
					end
				end,
			},
			{
				at = HUSH,
				run = function()
					Score.hush(0.25)
					Score.play("drop", 0.9, 0.8)
					Score.rise("riseHuge", (BLAST - HUSH) * seconds)
					starFire.Enabled = true
				end,
			},
			{
				at = FALL,
				run = function()
					Score.play(realm.voice, 1, 0.7)
				end,
			},
			{
				at = BLAST,
				run = function()
					blastAt = os.clock()
					starFire.Enabled = false
					star.Transparency = 1
					Score.play("nova", 1)
					Score.play("slam", 1, 0.6)
					Score.play(realm.sting, 0.9)
					Kit.flash(stage, WHITE, 0.8)
					Kit.hit(stage, 4)
					Kit.speedLines(stage.root, realm.pale)
					Cosmos.blast(stage, HEART + V(0, 40, 0), realm, 520, math.round(70 * thrift))
					splinters(HEART + V(0, 30, 0), 60, 330, 9)
					for _, part in front do
						for _, emitter in part:GetChildren() do
							(emitter :: ParticleEmitter).Enabled = true
						end
					end
					for index, cloud in clouds do
						cloud:Emit(math.round((if index > 2 then 14 else 18) * thrift))
					end
					if fountain then
						for _, emitter in fountain:GetChildren() do
							(emitter :: ParticleEmitter).Enabled = true
						end
					end
				end,
			},
			{
				at = 0.81,
				run = function()
					Score.play("slam", 0.8, 0.7)
					Score.play(realm.voice, 0.8, 0.8)
				end,
			},
			{
				at = BACK,
				run = function()
					Score.rise("whoosh", (1 - BACK) * seconds)
				end,
			},
		},
		step = function(share, time)
			local now = os.clock()
			local passed = math.min(time - lastTime, 0.1)
			lastTime = time
			local eye = stage.eye or V(0, 100, -200)
			if not bricked then
				bricked = Kit.brickUp(sculpts)
			end

			-- Sweeps from one end of the city to the other and back again.
			local firing = share >= FIRE and share < CEASE
			local sweep = math.clamp((share - FIRE) / (CEASE - FIRE), 0, 1)
			local swing = -math.cos(sweep * TAU * 1.25) * mix(1.15, 0.5, sweep)
			local reach = mix(170, 400, 0.5 - 0.5 * math.cos(sweep * TAU * 1.9))
			local target = STAND + V(math.sin(swing) * reach, 6, math.cos(swing) * reach)

			-- The creature. First it looks at us, then at the city.
			local grown = smooth(GROW, GROWN, share) * (1 - smooth(BACK - 0.02, 0.985, share))
			local bulk = 1
				+ (LARGE - 1) * grown * (1 + math.sin(math.min(grown, 1) * math.pi) * 0.12)
			if math.abs(model:GetScale() - full * bulk) > 0.002 * full then
				model:ScaleTo(full * bulk)
			end
			local away = smooth(GROWN + 0.015, CHARGE + 0.03, share)
				- smooth(BACK - 0.02, 0.98, share)
			local want = if share >= CHARGE and share < CEASE then swing else 0
			facing += (want - facing) * math.min(passed * 7, 1)
			local charge = smooth(CHARGE, FIRE - 0.005, share) * (if firing then 0 else 1)
			if share >= CEASE then
				charge = 0
			end
			local loud = math.max(
				smooth(GROWN - 0.01, GROWN, share) * (1 - smooth(CHARGE - 0.02, CHARGE, share)),
				smooth(FALL, BLAST, share) * (1 - smooth(0.84, 0.87, share))
			)
			rear += (math.max(charge, loud * 0.8) - rear) * math.min(passed * 7, 1)
			thrust += ((if firing then 1 else 0) - thrust) * math.min(passed * 12, 1)
			local spot = V(0, 0, STREET):Lerp(V(STAND.X, 0, STAND.Z), grown)
			local hover = if floats then (2 + math.sin(time * 1.6)) * bulk * 0.8 else 0
			model:PivotTo(
				BASE
					* CFrame.new(spot.X, GROUND - low * bulk + hover, spot.Z)
					* CFrame.Angles(0, math.pi * away - facing * 0.75, 0)
			)
			Gait.move(limbs, {
				phase = time * 2.4,
				time = time * 0.7,
				moving = 0.14,
				awake = 1,
				roar = math.max(loud, thrust),
				floats = floats,
				rear = rear * 0.8,
				thrust = thrust,
				turn = facing * 0.4,
			}, model:GetScale())
			breath.step(model, false, time, { charge = 0 })
			local mouth = BASE:PointToObjectSpace(breath.mouth.Position)
			muzzle.CFrame = BASE * CFrame.lookAt(mouth, target)
			impact.CFrame = BASE * CFrame.new(target)
			local length = (target - mouth).Magnitude
			jets[1].Lifetime = NumberRange.new(length / JET_SPEED * 0.9, length / JET_SPEED)
			jets[2].Lifetime = NumberRange.new(length / JET_SPEED * 0.6, length / JET_SPEED)

			pillar.Size = V(
				900,
				60 * (1 - math.abs(share - GROW) / 0.06),
				60 * (1 - math.abs(share - GROW) / 0.06)
			):Max(Vector3.one * 0.1)
			pillar.Transparency = if math.abs(share - GROW) < 0.055 then 0.35 else 1
			pillar.CFrame = BASE * CFrame.new(0, 440, spot.Z) * CFrame.Angles(0, 0, math.pi / 2)

			if charge > 0 or firing then
				local power = if firing then 0.8 + math.sin(time * 40) * 0.12 else charge
				glare.step(Paint.facing(mouth, eye), 20 + power * 110, 1 - power * 0.85)
			end
			if firing then
				local wait = length / JET_SPEED * 0.7
				for _, tower in metro.towers do
					if not doomed[tower] then
						local gap = V(tower.foot.X - target.X, 0, tower.foot.Z - target.Z).Magnitude
						-- Also what stands in the way.
						local way = V(target.X - STAND.X, 0, target.Z - STAND.Z)
						local to = V(tower.foot.X - STAND.X, 0, tower.foot.Z - STAND.Z)
						local along = math.clamp(to:Dot(way) / way:Dot(way), 0.2, 1)
						local beside = (to - way * along).Magnitude
						if gap < 62 or beside < 30 then
							doomed[tower] = true
							later(wait, function()
								strike(tower)
							end)
						end
					end
				end
				if random:NextNumber() < passed * 7 then
					splinters(target, 6, 150, 5)
				end
				if stormy and time > nextBolt then
					nextBolt = time + 0.06
					local to = target + V(random:NextNumber(-60, 60), 0, random:NextNumber(-60, 60))
					Bolt.draw(BASE * mouth, BASE * to, {
						width = 3.4,
						color = realm.glow,
						seconds = 0.2,
						branches = 4,
						halo = true,
					})
				end
			end

			-- The end comes from above.
			if share >= HUSH and share < BLAST then
				local near = smooth(HUSH, FALL, share)
				local fall = math.clamp((share - FALL) / (BLAST - FALL), 0, 1) ^ 2.4
				local at = HEART + V(0, mix(330, 40, fall), 0)
				local size = (46 + near * 114) * (1 + math.sin(time * 14) * 0.03)
				star.Size = Vector3.one * size
				star.CFrame = BASE * CFrame.new(at) * CFrame.Angles(0.3, time * 0.9, 0.1)
				glare.step(Paint.facing(at, eye), size * 4.4, 0.25)
				vortex.step(
					CFrame.new(at) * CFrame.Angles(0.16, time * 1.9, 0.08),
					near * 640,
					0.2 + fall * 0.3
				)
				if time > nextBolt then
					nextBolt = time + (if stormy then 0.07 else 0.3)
					if stormy then
						local turn = random:NextNumber(0, TAU)
						local to = HEART
							+ V(math.cos(turn), 0, math.sin(turn)) * random:NextNumber(60, 260)
						Bolt.draw(BASE * at, BASE * to, {
							width = 3,
							color = realm.glow,
							seconds = 0.25,
							branches = 3,
							halo = true,
						})
					end
				end
			elseif blastAt then
				local since = now - blastAt
				local grow = 1 - (1 - math.clamp(since / WAVE, 0, 1)) ^ 2
				local radius = grow * REACH
				glare.step(
					Paint.facing(HEART + V(0, 70, 0), eye),
					420 + since * 200,
					math.clamp(since / 2.2, 0.05, 1)
				)
				for index, ring in rings do
					local t = 1 - (1 - math.clamp((since - index * 0.09) / WAVE, 0, 1)) ^ 2
					local place = CFrame.new(HEART + V(0, (index - 1) * 60 * t + 4, 0))
					ring.step(place, math.max(t * REACH * (2.3 - index * 0.35), 0.1), t ^ 2)
				end
				for index, part in front do
					local turn = index / #front * TAU
					if since < WAVE * 0.8 then
						local at = HEART + V(math.cos(turn) * radius, 8, math.sin(turn) * radius)
						part.CFrame = BASE * CFrame.new(at)
					elseif
						part.Transparency == 1 and part:FindFirstChildOfClass("ParticleEmitter")
					then
						for _, emitter in part:GetChildren() do
							(emitter :: ParticleEmitter).Enabled = false
						end
					end
				end
				for _, tower in metro.towers do
					if not tower.gone then
						local far = V(tower.foot.X - HEART.X, 0, tower.foot.Z - HEART.Z).Magnitude
						if far <= radius then
							shatter(tower, far)
						end
					end
				end
				if since > 0.4 then
					for _, piece in monument do
						local t = Kit.overshoot((since - 0.4 - piece.wait) / 1.1)
						piece.part.CFrame = piece.from:Lerp(piece.to, t)
					end
				end
				if stormy then
					vortex.step(
						CFrame.new(HEART + V(0, 300, 0)) * CFrame.Angles(0.1, time * 1.2, 0),
						760,
						0.3
					)
					if time > nextBolt then
						nextBolt = time + 0.09
						local turn = random:NextNumber(0, TAU)
						local to = HEART
							+ V(math.cos(turn), 0, math.sin(turn)) * random:NextNumber(0, 330)
						Bolt.draw(
							BASE * (V(to.X * 0.6, 300, HEART.Z + (to.Z - HEART.Z) * 0.6)),
							BASE * to,
							{
								width = 4,
								color = realm.glow,
								seconds = 0.3,
								branches = 4,
								halo = true,
							}
						)
					end
				else
					vortex.step(CFrame.new(HEART + V(0, 300, 0)), 700, math.min(0.4 + since, 1))
				end
			end
			local open = smooth(FIRE, CEASE, share) * 0.5
				+ (if blastAt then math.min((now - blastAt) / 1.2, 1) * 0.5 else 0)
			cracks.step(
				CFrame.new(HEART.X, GROUND + 0.6, HEART.Z),
				open * 1000,
				1 - math.min(open * 2, 0.9)
			)

			stage.sky = stage.sky:Lerp(
				if share < GROW
					then rgb(16, 18, 46)
					else rgb(16, 18, 46):Lerp(look.sky, smooth(GROWN, 0.5, share)),
				math.min(passed * 4, 1)
			)
			for _, thorn in spikes do
				local t = Kit.overshoot((now - thorn.born) / 0.5)
				if t < 0.9999 or thorn.part.Size.Y < thorn.tall * 0.99 then
					local tall = math.max(thorn.tall * t, 0.1)
					thorn.part.Size = V(thorn.tall * 0.2, tall, thorn.tall * 0.2)
					thorn.part.CFrame = thorn.foot * CFrame.new(0, tall * 0.45, 0)
				end
			end
			for index = #hands, 1, -1 do
				local hand = hands[index]
				local age = now - hand.born
				if age > 2.8 then
					hand.rig.hub:Destroy()
					table.remove(hands, index)
				else
					local up = Kit.overshoot(age / 0.45) - smooth(0.55, 2.7, age) - 1
					hand.rig.hub.CFrame = hand.foot * CFrame.new(0, up * hand.tall * 1.1, 0)
				end
			end
			if stage.backdrop then
				stage.backdrop()
			end
			stage.tremble = if share < GROWN
				then smooth(0.04, GROWN, share) * 0.5
				elseif firing then 0.7
				elseif share < HUSH then 0.25
				elseif share < BLAST then smooth(HUSH, BLAST, share) * 1.4
				else math.max(1.3 - (share - BLAST) * 8, 0.15)
		end,
		finish = function() end,
	})
	act.prepare = function()
		work(false)
	end
	local begin = act.begin
	act.begin = function()
		-- The queue and the ruins go on after this scene as well.
		local before = stage.backdrop
		stage.backdrop = function()
			if before then
				before()
			end
			local now = os.clock()
			for index = #queue, 1, -1 do
				if now >= queue[index].at then
					local run = queue[index].run
					table.remove(queue, index)
					run()
				end
			end
			metro.step(stage.look)
		end
		begin()
	end
	return act, function()
		work(true)
		metro.show(false)
	end
end

return Doom
