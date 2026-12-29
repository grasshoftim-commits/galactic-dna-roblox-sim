--!strict
-- The new creature shows what it can do: it breaks through the tower at the end of a brick city and
-- runs up the street, and everything beside it is wrecked by its element. Lava sets the houses on
-- fire, lightning tears them apart, frost freezes and shatters them, a sandstorm carries them away.
-- What is left of the city stays behind the creature while its values are shown.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Types = require(Shared.Types)

local Bolt = require(script.Parent.Parent.Bolt)
local Breath = require(script.Parent.Breath)
local City = require(script.Parent.City)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Director = require(script.Parent.Director)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)

type Stage = Kit.Stage
type Block = City.Block
type Chunk = City.Chunk

-- Everything the elements work with.
type Scene = {
	stage: Stage,
	realm: Realm.Realm,
	city: City.City,
	random: Random,
	thrift: number, -- 1, less on phones
	time: number,
	passed: number, -- seconds since the last frame
	runner: number, -- where the creature is on the street
	puff: (at: Vector3, size: number, count: number) -> (),
	later: (seconds: number, run: () -> ()) -> (),
}
type Element = {
	sky: Color3,
	dust: Color3, -- of the smoke when something breaks
	begin: (scene: Scene) -> (),
	wreck: (scene: Scene, block: Block) -> (),
	step: (scene: Scene) -> (),
	final: (scene: Scene) -> (),
}

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local GROUND, FAR = City.GROUND, City.FAR
local NEON, SMOOTH, ICE, SAND, SLATE =
	Enum.Material.Neon,
	Enum.Material.SmoothPlastic,
	Enum.Material.Ice,
	Enum.Material.Sand,
	Enum.Material.Slate
local smooth = Kit.smooth

local NIGHT = Color3.fromRGB(16, 18, 46)
local BUDGET = 0.003 -- seconds of a frame that building the city may take
local LEAD = 26 -- studs that the destruction is ahead of the creature
local STOP = -16 -- where the creature stands at the end; Show.Result goes on there
-- By rank, see Catalog.
local SECONDS = { 5.5, 5.8, 6.2, 7, 7.6, 8.4, 9, 9.8, 10.6 }
-- Shares of the scene.
local BREAK, ROAR, RUN, LAST = 0.2, 0.25, 0.32, 0.86

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function paint(chunk: Chunk, brush: (part: Part, shines: boolean) -> ())
	for _, part in chunk.parts do
		brush(part, part.Material == NEON)
	end
end

local function toss(scene: Scene, chunk: Chunk, side: number, power: number, delay: number?)
	local random = scene.random
	local speed = V(
		side * random:NextNumber(3, 20) + random:NextNumber(-5, 5),
		random:NextNumber(16, 38),
		random:NextNumber(-20, 14)
	) * power
	local spin =
		V(random:NextNumber(-2.4, 2.4), random:NextNumber(-1.5, 1.5), random:NextNumber(-2.4, 2.4))
	scene.city.launch(chunk, City.thrown(chunk, speed, spin), delay)
end

-- The lower storeys are crushed: `share` of their height is left.
local function crush(scene: Scene, block: Block, from: number, to: number, share: number)
	local random = scene.random
	for i = from, to do
		local chunk = block.chunks[i]
		if chunk then
			local high = GROUND + (chunk.middle.Position.Y - GROUND) * share
			local lean = V(
				random:NextNumber(-0.16, 0.16),
				random:NextNumber(-0.2, 0.2),
				random:NextNumber(-0.16, 0.16)
			)
			scene.city.launch(chunk, City.sinking(chunk, high, lean, 0.45 + i * 0.07), 0.05)
		end
	end
end

local function middleOf(block: Block): Vector3
	return block.foot + V(0, block.height * 0.55, 0)
end

-- A part that grows out of the ground or a wall.
local function grow(
	scene: Scene,
	size: Vector3,
	place: CFrame,
	color: Color3,
	material: Enum.Material
)
	local part = Kit.part(scene.city.folder, size * 0.05, color)
	part.Material, part.Color = material, color
	part.CFrame = BASE * place
	TweenService:Create(
		part,
		TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Size = size }
	):Play()
	return part
end

-- Rain of particles over the whole street, around the creature.
local function weather(scene: Scene, props: { [string]: any }): Part
	local cloud = Kit.part(scene.city.folder, V(110, 1, 170), BLACK)
	cloud.Transparency = 1
	cloud.CFrame = BASE * CFrame.new(0, 60, 60)
	Kit.emitter(cloud, props)
	return cloud
end

---------------------------------------------------------------------------
-- Lava: meteors, burning houses, glowing cracks in the street

local function magma(): Element
	local cracks: { Part } = {}
	local fires = 0
	local cloud: Part
	local EMBER = rgb(255, 110, 20)
	-- Flames as wide as the house, `up`: from its roof, otherwise along its front.
	local function burn(scene: Scene, block: Block, up: boolean)
		if fires >= 22 * scene.thrift then
			return
		end
		fires += 1
		local base = block.chunks[1].size
		local wide = math.min(base.X, base.Z)
		local hearth =
			Kit.part(scene.city.folder, if up then V(base.X, 1, base.Z) else V(1, 1, base.Z), BLACK)
		hearth.Transparency = 1
		local at = if up
			then V(0, block.height * 0.55, 0)
			else V(-block.side * (base.X / 2 + 1), 1, 0)
		hearth.CFrame = BASE * CFrame.new(block.foot + at)
		Kit.emitter(hearth, {
			Texture = Kit.FIRE,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, rgb(255, 240, 170)),
				ColorSequenceKeypoint.new(0.35, rgb(255, 140, 30)),
				ColorSequenceKeypoint.new(1, rgb(150, 20, 0)),
			}),
			Rate = 34 * scene.thrift,
			Lifetime = NumberRange.new(0.6, 1.2),
			Speed = NumberRange.new(12, 24),
			SpreadAngle = Vector2.new(14, 14),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(wide * (if up then 0.75 else 0.5), wide * 0.12),
			Transparency = NumberSequence.new(0.25, 1),
			ZOffset = 4,
		})
	end
	local function explode(scene: Scene, block: Block)
		local count = #block.chunks
		for i, chunk in block.chunks do
			paint(chunk, function(part, shines)
				if shines or part.Material == Enum.Material.Glass then
					local hot = scene.random:NextNumber() < 0.6
					part.Material = if hot then NEON else SMOOTH
					part.Color = if hot then Kit.dim(EMBER) else rgb(20, 14, 14)
				else
					part.Color = part.Color:Lerp(rgb(30, 20, 20), 0.72)
				end
			end)
			if i >= count - 1 then
				toss(scene, chunk, block.side, 1)
			end
		end
		crush(scene, block, 2, count - 2, 0.62)
		if block.side ~= 0 then
			burn(scene, block, true)
			burn(scene, block, false)
		end
		local at = middleOf(block)
		scene.puff(at, 20, 9)
		Kit.wave(scene.stage, at, EMBER, 44, 0.5)
		Kit.burst(scene.stage, at, math.round(9 * scene.thrift), 40, function(i)
			return Vector3.one * (0.7 + i % 3 * 0.5),
				if i % 2 == 0 then EMBER else rgb(255, 200, 70),
				nil
		end)
	end
	return {
		sky = rgb(78, 18, 8),
		dust = rgb(70, 45, 40),
		begin = function(scene)
			-- The street is torn open behind the creature, first invisible.
			local random = scene.random
			for i = 1, 34 do
				local z = -10 + i * 5.4
				local x = math.sin(i * 1.7) * 5 + random:NextNumber(-3, 3)
				local crack = Kit.part(
					scene.city.folder,
					V(random:NextNumber(0.7, 2.2), 0.2, 8),
					if i % 3 == 0 then rgb(255, 200, 80) else EMBER
				)
				crack.CFrame = BASE
					* CFrame.new(x, GROUND + 0.06, z)
					* CFrame.Angles(0, random:NextNumber(-0.8, 0.8), 0)
				crack.Transparency = 1
				cracks[i] = crack
			end
			cloud = weather(scene, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(rgb(255, 200, 90), rgb(255, 60, 10)),
				EmissionDirection = Enum.NormalId.Bottom,
				Rate = 70 * scene.thrift,
				Lifetime = NumberRange.new(2, 3.4),
				Speed = NumberRange.new(14, 28),
				SpreadAngle = Vector2.new(25, 25),
				Size = NumberSequence.new(1.3, 0.2),
			})
		end,
		wreck = function(scene, block)
			-- A burning rock falls out of the sky onto every second house.
			if block.side == 0 or scene.random:NextNumber() < 0.45 then
				explode(scene, block)
				return
			end
			local rock = Kit.part(scene.city.folder, V(6, 6, 6), EMBER)
			rock.Material, rock.Color = Enum.Material.CrackedLava, EMBER
			local goal = middleOf(block)
			rock.CFrame = BASE * CFrame.new(goal + V(-block.side * 46, 95, -30))
			Kit.emitter(rock, {
				Texture = Kit.FIRE,
				Color = ColorSequence.new(rgb(255, 220, 120), rgb(255, 60, 10)),
				Rate = 90 * scene.thrift,
				Lifetime = NumberRange.new(0.3, 0.6),
				Speed = NumberRange.new(0, 4),
				Size = NumberSequence.new(9, 1),
				Transparency = NumberSequence.new(0.1, 1),
			})
			TweenService:Create(
				rock,
				TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ CFrame = BASE * CFrame.new(goal) * CFrame.Angles(4, 3, 2) }
			):Play()
			scene.later(0.42, function()
				rock:Destroy()
				explode(scene, block)
				Kit.hit(scene.stage, 0.9)
			end)
		end,
		step = function(scene)
			for i, crack in cracks do
				if crack.Transparency > 0 and scene.runner < -10 + i * 5.4 then
					crack.Transparency = 0
				end
			end
			cloud.CFrame = BASE * CFrame.new(0, 55, scene.runner - 10)
		end,
		final = function(scene)
			for i = 1, 9 do
				local at = V((i - 5) * 9, GROUND, scene.random:NextNumber(14, 60))
				scene.later(i * 0.04, function()
					scene.puff(at + V(0, 8, 0), 16, 5)
					Kit.burst(scene.stage, at, 3, 60, function(k)
						return Vector3.one * (1 + k % 2), EMBER, nil
					end)
				end)
			end
			Score.play("lava")
		end,
	}
end

---------------------------------------------------------------------------
-- Lightning: every strike tears a house apart, and the whole city goes dark

local function electro(): Element
	local nextBolt = 0
	local BLUE = rgb(90, 200, 255)
	local function strike(scene: Scene, at: Vector3, width: number)
		local random = scene.random
		local from = at + V(random:NextNumber(-22, 22), 120, random:NextNumber(-10, 30))
		Bolt.draw(BASE * from, BASE * at, {
			width = width,
			color = BLUE,
			seconds = 0.38,
			branches = 4,
			halo = true,
			pieces = 14,
		})
	end
	return {
		sky = rgb(14, 20, 84),
		dust = rgb(80, 100, 150),
		begin = function(scene)
			weather(scene, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(rgb(40, 50, 110), rgb(20, 24, 60)),
				EmissionDirection = Enum.NormalId.Bottom,
				Rate = 12 * scene.thrift,
				LightEmission = 0.2,
				Lifetime = NumberRange.new(3, 4),
				Speed = NumberRange.new(0, 3),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-14, 14),
				Size = NumberSequence.new(36, 46),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.3, 0.5),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}).CFrame = BASE
				* CFrame.new(0, 82, 90)
		end,
		wreck = function(scene, block)
			local top = block.foot + V(0, block.height + 2, 0)
			strike(scene, top, 1.9)
			strike(scene, top + V(4, 0, 3), 0.9)
			local count = #block.chunks
			local keep = math.ceil(count * 0.35)
			for i, chunk in block.chunks do
				paint(chunk, function(part, shines)
					if shines then
						-- No power any more, only a few windows flash blue.
						local spark = scene.random:NextNumber() < 0.25
						part.Material = if spark then NEON else SMOOTH
						part.Color = if spark then Kit.dim(BLUE) else rgb(16, 20, 34)
					else
						part.Color = part.Color:Lerp(rgb(24, 28, 46), 0.5)
					end
				end)
				if i > keep then
					toss(scene, chunk, block.side, 1.25, (count - i) * 0.03)
				end
			end
			local at = middleOf(block)
			Kit.wave(scene.stage, at, BLUE, 50, 0.4)
			scene.puff(at, 18, 6)
			Kit.burst(scene.stage, at, math.round(12 * scene.thrift), 60, function(i)
				return V(0.4, 0.4, 2 + i % 3), if i % 2 == 0 then BLUE else WHITE, nil
			end)
		end,
		step = function(scene)
			if scene.time < nextBolt then
				return
			end
			nextBolt = scene.time + scene.random:NextNumber(0.07, 0.24)
			local random = scene.random
			local side = if random:NextNumber() < 0.5 then -1 else 1
			local foot = V(
				side * random:NextNumber(5, 60),
				GROUND,
				scene.runner + random:NextNumber(-30, 60)
			)
			strike(scene, foot, random:NextNumber(0.4, 1))
			scene.stage.sky = scene.stage.sky:Lerp(rgb(110, 140, 255), 0.3)
		end,
		final = function(scene)
			for i = 1, 12 do
				local angle = i / 12 * TAU
				scene.later(i * 0.025, function()
					local at =
						V(math.cos(angle) * 24, GROUND, scene.runner + 14 + math.sin(angle) * 24)
					strike(scene, at, 1.5)
				end)
			end
			Score.play("thunder")
			Score.play("zap")
		end,
	}
end

---------------------------------------------------------------------------
-- Frost: the houses turn to ice, crystals break out of them, and at last they shatter

local function frost(): Element
	local frozen: { Block } = {}
	local cloud: Part
	local PALE, DEEP = rgb(158, 200, 224), rgb(62, 134, 200)
	local function freeze(scene: Scene, chunk: Chunk)
		paint(chunk, function(part, shines)
			if shines then
				part.Color = Kit.dim(rgb(150, 230, 255))
			else
				part.Material = ICE
				part.Color =
					part.Color:Lerp(if scene.random:NextNumber() < 0.5 then PALE else DEEP, 0.8)
				part.Reflectance = 0.08
			end
		end)
	end
	local function crystal(scene: Scene, at: Vector3, long: number)
		local random = scene.random
		local lean = CFrame.Angles(random:NextNumber(-0.5, 0.5), 0, random:NextNumber(-0.5, 0.5))
		local wide = long * 0.24
		local place = CFrame.new(at)
			* lean
			* CFrame.new(0, long * 0.3, 0)
			* CFrame.Angles(0, 0.78, 0)
		grow(scene, V(wide, long, wide), place, DEEP:Lerp(WHITE, random:NextNumber(0, 0.6)), ICE)
	end
	return {
		sky = rgb(26, 58, 100),
		dust = rgb(225, 245, 255),
		begin = function(scene)
			cloud = weather(scene, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(WHITE, PALE),
				EmissionDirection = Enum.NormalId.Bottom,
				Rate = 190 * scene.thrift,
				LightEmission = 0.7,
				Lifetime = NumberRange.new(1.6, 2.6),
				Speed = NumberRange.new(26, 44),
				Acceleration = V(-14, 0, -10),
				SpreadAngle = Vector2.new(20, 20),
				Size = NumberSequence.new(1.1, 0.7),
			})
		end,
		wreck = function(scene, block)
			local random = scene.random
			for i, chunk in block.chunks do
				scene.later(i * 0.05, function()
					freeze(scene, chunk)
				end)
			end
			for i = 1, if scene.thrift < 1 then 2 else 4 do
				local along = random:NextNumber(-8, 8)
				crystal(
					scene,
					block.foot + V(-block.side * random:NextNumber(6, 10), 0, along),
					random:NextNumber(9, 18) * (if i == 1 then 1.4 else 1)
				)
			end
			crystal(scene, block.foot + V(0, block.height, 0), random:NextNumber(10, 18))
			scene.puff(middleOf(block), 20, 8)
			table.insert(frozen, block)
			if #frozen % 3 == 0 or block.side == 0 then
				-- Some cannot stand it and break at once.
				scene.later(0.35, function()
					for i = 2, #block.chunks do
						toss(scene, block.chunks[i], block.side, 0.7)
					end
					Score.play("glass", 0.7)
				end)
			end
		end,
		step = function(scene)
			cloud.CFrame = BASE * CFrame.new(10, 50, scene.runner - 5)
			local cold = smooth(FAR, 60, scene.runner)
			scene.city.road.Color = rgb(52, 54, 62):Lerp(rgb(104, 146, 176), cold)
			scene.city.ground.Color = rgb(58, 92, 62):Lerp(rgb(146, 168, 190), cold)
			if cold > 0.35 and scene.city.road.Material ~= ICE then
				scene.city.road.Material = ICE
				scene.city.ground.Material = Enum.Material.Snow
			end
		end,
		final = function(scene)
			-- One roar and all the ice bursts.
			for index, block in frozen do
				for i = 2, #block.chunks do
					if (index + i) % 4 ~= 0 then
						toss(
							scene,
							block.chunks[i],
							block.side,
							0.9,
							scene.random:NextNumber(0, 0.15)
						)
					end
				end
				if index % 2 == 0 then
					scene.puff(middleOf(block), 18, 5)
				end
			end
			Kit.burst(scene.stage, V(0, 14, 30), math.round(40 * scene.thrift), 70, function(i)
				return V(0.6, 0.6, 2 + i % 4), if i % 2 == 0 then PALE else DEEP, ICE
			end)
			Score.play("glass")
			Score.play("ice")
		end,
	}
end

---------------------------------------------------------------------------
-- Sand: a storm rolls over the city, a whirlwind carries the storeys away, dunes bury the rest

local function desert(): Element
	local whirl: { BasePart } = {}
	local luck: { number } = {}
	local storm: Part
	local TAN, GOLD = rgb(214, 160, 86), rgb(255, 205, 110)
	local eyeAt = V(0, 0, FAR)
	local function carried(scene: Scene, chunk: Chunk, seconds: number): City.Path
		local from = chunk.middle.Position
		local flat = (from - eyeAt) * V(1, 0, 1)
		local angle = math.atan2(flat.X, flat.Z)
		local reach = scene.random:NextNumber(13, 24)
		local top = scene.random:NextNumber(26, 58)
		local fallFrom: Vector3? = nil
		return function(time)
			local share = math.min(time / seconds, 1)
			local turn = CFrame.Angles(time * 1.6, time * 2.2, time)
			if share < 1 then
				local far = flat.Magnitude + (reach - flat.Magnitude) * smooth(0, 0.35, share)
				local now = angle + time * 3.4
				local high = from.Y + (top - from.Y) * share ^ 0.8
				local at = eyeAt + V(math.sin(now) * far, 0, math.cos(now) * far)
				return CFrame.new(at.X, high, at.Z) * turn, false
			end
			local start = fallFrom or chunk.middle.Position
			fallFrom = start
			local left = time - seconds
			local y = start.Y - 40 * left * left
			local rest = GROUND + 1.5
			-- Thrown out of the whirlwind, away from the street.
			local out = (start - eyeAt) * V(1, 0, 1)
			local away = if out.Magnitude > 0.1 then out.Unit * 26 * left else Vector3.zero
			return CFrame.new(start.X + away.X, math.max(y, rest), start.Z + away.Z) * turn,
				y <= rest
		end
	end
	local function dune(scene: Scene, at: Vector3, size: Vector3)
		local random = scene.random
		local lean = CFrame.Angles(random:NextNumber(-0.2, 0.2), random:NextNumber(0, TAU), 0.12)
		grow(scene, size, CFrame.new(at) * lean, TAN:Lerp(GOLD, random:NextNumber(0, 0.4)), SAND)
	end
	return {
		sky = rgb(150, 92, 36),
		dust = rgb(230, 180, 105),
		begin = function(scene)
			local random = scene.random
			for i = 1, math.round(70 * scene.thrift) do
				local size = random:NextNumber(0.8, 3)
				local part = Kit.part(
					scene.city.folder,
					V(size * 2.6, size * 0.4, size),
					TAN:Lerp(GOLD, i % 4 / 4)
				)
				part.Material, part.Color = SAND, TAN:Lerp(GOLD, i % 4 / 4)
				part.CFrame = BASE * CFrame.new(0, -500, 0)
				whirl[i], luck[i] = part, random:NextNumber()
			end
			storm = Kit.part(scene.city.folder, V(150, 60, 20), BLACK)
			storm.Transparency = 1
			Kit.emitter(storm, {
				Texture = Kit.SMOKE,
				Color = ColorSequence.new(rgb(240, 190, 110), rgb(170, 110, 50)),
				Rate = 55 * scene.thrift,
				LightEmission = 0.15,
				Lifetime = NumberRange.new(1.4, 2.2),
				Speed = NumberRange.new(4, 16),
				SpreadAngle = Vector2.new(180, 180),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-50, 50),
				Size = NumberSequence.new(20, 34),
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.25, 0.4),
					NumberSequenceKeypoint.new(1, 1),
				}),
			})
			weather(scene, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(GOLD, TAN),
				EmissionDirection = Enum.NormalId.Bottom,
				Rate = 130 * scene.thrift,
				LightEmission = 0.4,
				Lifetime = NumberRange.new(1, 2),
				Speed = NumberRange.new(20, 40),
				Acceleration = V(-50, 0, -30),
				SpreadAngle = Vector2.new(40, 40),
				Size = NumberSequence.new(0.9, 0.4),
			})
		end,
		wreck = function(scene, block)
			local random = scene.random
			local count = #block.chunks
			local keep = math.max(math.floor(count * 0.35), 1)
			for i, chunk in block.chunks do
				paint(chunk, function(part, shines)
					if shines then
						part.Material, part.Color = SMOOTH, rgb(92, 66, 40)
					else
						part.Material = SAND
						part.Color = part.Color:Lerp(TAN, 0.7)
					end
				end)
				if i > keep then
					local delay = (count - i) * 0.09
					scene.later(delay, function()
						scene.city.launch(chunk, carried(scene, chunk, random:NextNumber(1, 1.7)))
					end)
				end
			end
			for _ = 1, 2 do
				local at = block.foot
					+ V(-block.side * random:NextNumber(3, 10), 0, random:NextNumber(-8, 8))
				dune(scene, at, V(random:NextNumber(14, 22), random:NextNumber(4, 9), 14))
			end
			scene.puff(middleOf(block), 24, 7)
		end,
		step = function(scene)
			local time = scene.time
			eyeAt = V(math.sin(time * 1.2) * 9, GROUND, scene.runner + 34)
			storm.CFrame = BASE * CFrame.new(0, 22, scene.runner + 52)
			local places: { CFrame } = {}
			for i in whirl do
				local share = (luck[i] + time * 0.35) % 1
				local far = 4 + share ^ 1.5 * 22
				local angle = luck[i] * TAU * 7 + time * (7 - share * 3)
				local at = eyeAt + V(math.sin(angle) * far, share * 62, math.cos(angle) * far)
				places[i] = BASE * CFrame.new(at) * CFrame.Angles(0.2, angle, 0.15)
			end
			Workspace:BulkMoveTo(whirl, places, Enum.BulkMoveMode.FireCFrameChanged)
			local dry = smooth(FAR, 50, scene.runner)
			scene.city.road.Color = rgb(52, 54, 62):Lerp(TAN, dry)
			scene.city.ground.Color = rgb(58, 92, 62):Lerp(TAN, dry)
			if dry > 0.4 and scene.city.road.Material ~= SAND then
				scene.city.road.Material, scene.city.ground.Material = SAND, SAND
			end
		end,
		final = function(scene)
			for i = 1, 9 do
				local x = (i - 5) * 13
				if math.abs(x) > 12 then
					local at = V(x, GROUND, scene.random:NextNumber(4, 40))
					dune(scene, at, V(20, 8 + math.abs(i - 5) * 2, 18))
				end
				scene.puff(V(x, 6, 10), 26, 5)
			end
			Score.play("sand")
			Score.rise("whoosh", 0.4)
		end,
	}
end

-- By planet id. Other planets borrow the one of the electric planet.
local ELEMENTS: { [string]: () -> Element } = {
	magma = magma,
	electro = electro,
	ice = frost,
	desert = desert,
}

---------------------------------------------------------------------------
-- Cameras. Up to RUN they look at the city, then along with the creature.

local STREET: { Director.Shot } = {
	{ at = 0, look = V(0, 10, 70), far = 104, high = 40, turn = 0.12, lens = 62 },
	{ at = 0.185, look = V(0, 8, 118), far = 96, high = 4, lens = 56, ease = "soft" },
}
local ABOVE: { Director.Shot } = {
	{ at = 0, look = V(0, 2, 60), far = 74, high = 118, turn = 0.5, lens = 60, roll = 0.12 },
	{ at = 0.185, look = V(0, 12, 120), far = 82, high = 12, turn = -0.06, lens = 58 },
}
local LOW: { Director.Shot } = {
	{ at = 0, look = V(-9, 3, 40), far = 40, high = 0.5, turn = 0.1, lens = 74 },
	{ at = 0.185, look = V(0, 14, 130), far = 86, high = -9, turn = 0.04, lens = 60 },
}
-- It breaks through the tower.
local ENTRANCE: { Director.Shot } = {
	{ at = 0.19, look = V(0, 14, FAR), far = 84, high = -8, lens = 60, ease = "cut" },
	{ at = RUN - 0.01, look = V(0, 7, FAR - 8), far = 42, high = -4, lens = 56, ease = "brake" },
}
local CHASES: { { Director.Shot } } = {
	{
		{ at = RUN, look = V(0, 5, 0), far = 46, turn = 0.12, high = 4, lens = 64, ease = "cut" },
		{ at = 0.5, look = V(0, 5, 0), far = 34, turn = -0.16, high = 1, lens = 68, ease = "flow" },
		{ at = 0.505, look = V(0, 6, 6), far = 66, turn = 0.4, high = 78, lens = 62, ease = "cut" },
		{ at = 0.68, look = V(0, 4, 0), far = 58, turn = -0.2, high = 58, ease = "soft" },
		{
			at = 0.685,
			look = V(0, 8, 0),
			far = 30,
			turn = -0.25,
			high = -7,
			lens = 82,
			ease = "cut",
		},
	},
	{
		{ at = RUN, look = V(0, 6, 0), far = 30, turn = -0.2, high = -6, lens = 80, ease = "cut" },
		{ at = 0.48, look = V(0, 6, 0), far = 40, turn = 0.2, high = 3, lens = 66, ease = "flow" },
		{ at = 0.485, look = V(0, 8, -24), far = 46, turn = math.pi, high = 22, ease = "cut" },
		{
			at = 0.67,
			look = V(0, 6, -20),
			far = 40,
			turn = math.pi - 0.15,
			high = 14,
			ease = "flow",
		},
		{ at = 0.675, look = V(0, 5, 0), far = 44, turn = 0.16, high = 5, lens = 64, ease = "cut" },
	},
	{
		{ at = RUN, look = V(0, 6, 4), far = 74, turn = -0.3, high = 70, lens = 58, ease = "cut" },
		{ at = 0.47, look = V(0, 6, 0), far = 40, turn = 0, high = 6, lens = 66, ease = "rush" },
		{
			at = 0.62,
			look = V(0, 5, 0),
			far = 30,
			turn = 0.25,
			high = -2,
			lens = 76,
			ease = "flow",
		},
		{
			at = 0.625,
			look = V(0, 9, -20),
			far = 44,
			turn = math.pi + 0.1,
			high = 26,
			ease = "cut",
		},
		{ at = 0.76, look = V(0, 6, -16), far = 34, turn = math.pi, high = 12, ease = "flow" },
		{
			at = 0.765,
			look = V(0, 6, 0),
			far = 34,
			turn = -0.2,
			high = -5,
			lens = 78,
			ease = "cut",
		},
	},
}
-- The same for all, because Show.Result goes on from here.
local ENDING: { Director.Shot } = {
	{
		at = LAST - 0.01,
		look = V(0, 5, 0),
		far = 36,
		turn = 0.1,
		high = 1,
		lens = 66,
		ease = "flow",
	},
	{ at = 0.92, look = V(0, 8, 0), far = 62, high = 16, lens = 66, ease = "brake" },
	{ at = 1, look = V(0, 3, 0), far = 30, high = 1, lens = 60, ease = "soft" },
}

---------------------------------------------------------------------------

local Rampage = {}

-- How large the houses are. Beside the smallest creatures they are giants.
local function grainOf(def: Types.CreatureDef): number
	return math.clamp(1.8 - (def.tier - 1) * 0.09, 0.9, 1.8)
end

function Rampage.act(stage: Stage, def: Types.CreatureDef, rank: number): Kit.Act
	local realm = Realm.of(def.planet)
	local element = (ELEMENTS[def.planet] or electro)()
	local seconds = SECONDS[rank]
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.6 else 1

	-- The city is built little by little during the scenes before.
	local frame = 0
	local city: City.City
	local worker = coroutine.create(function()
		city = City.build(grainOf(def), function()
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

	local model: Model
	local sculpts: { CreatureModel.Sculpt }
	local limbs: { CreatureModel.Limb }
	local bricked = false
	local feet = 0
	local breath: Breath.Breath
	local phase, lastStep = 0, 0
	local roar = 0
	local queue: { { at: number, run: () -> () } } = {}
	local puffs: { ParticleEmitter } = {}
	local nextPuff = 1
	local scene: Scene
	local floats = def.motion == "Float"
	local wrecked = 0

	local function runnerAt(share: number): number
		if share < BREAK then
			return FAR + 22
		elseif share < RUN then
			return FAR + 22 - smooth(BREAK, ROAR, share) * 40
		end
		local way = math.clamp((share - RUN) / (LAST - RUN), 0, 1)
		local start = FAR - 18
		local slow = math.clamp((share - LAST) / (1 - LAST), 0, 1)
		return start + (-4 - start) * way + (STOP + 4) * smooth(0, 1, slow)
	end

	local function wreck(block: Block)
		block.hit = true
		wrecked += 1
		element.wreck(scene, block)
		Kit.hit(stage, 0.75)
		Score.play(
			if wrecked % 2 == 0 then "slam" else "hit",
			0.3 + rank * 0.03,
			0.9 + random:NextNumber() * 0.2
		)
		if wrecked % 3 == 1 then
			Score.play(realm.voice, 0.6)
		end
	end

	local function blowProps(all: boolean)
		for _, prop in city.props do
			if not prop.hit and (all or prop.at.Z > scene.runner - 12) then
				prop.hit = true
				local side = if prop.at.X > 0 then 1 else -1
				local speed = V(
					side * random:NextNumber(10, 34),
					random:NextNumber(20, 46),
					random:NextNumber(-20, 16)
				)
				local spin =
					V(random:NextNumber(-7, 7), random:NextNumber(-4, 4), random:NextNumber(-7, 7))
				city.launch(prop.chunk, City.thrown(prop.chunk, speed, spin))
			end
		end
	end

	local story: Director.Story = {
		seconds = seconds,
		plain = true,
		begin = function()
			work(true)
			city.folder.Parent = stage.home
			stage.ground = GROUND
			stage.sky = NIGHT
			stage.glow = 0.24
			Score.rise(realm.rise, seconds * LAST, 0.8)
			Kit.lamp(city.folder, V(-20, 26, -14), rgb(190, 200, 255), 60, 0.6)
			Kit.lamp(city.folder, V(20, 26, 40), rgb(190, 200, 255), 60, 0.6)

			model, sculpts, limbs = Kit.creature(stage.folder, def, nil, Kit.RESULT_SIZE)
			local _, _, low = Kit.fit(model)
			feet = GROUND - low
			bricked = Kit.brickUp(sculpts)
			breath = Breath.new(stage.folder, realm, model, sculpts)
			local front = Kit.lamp(model, Vector3.zero, realm.glow:Lerp(WHITE, 0.5), 40, 1.1)
			front.Name = "Front"

			for i = 1, 8 do
				local spot = Kit.part(city.folder, V(8, 8, 8), BLACK)
				spot.Transparency = 1
				puffs[i] = Kit.emitter(spot, {
					Enabled = false,
					Texture = Kit.SMOKE,
					Color = ColorSequence.new(element.dust, element.dust:Lerp(BLACK, 0.4)),
					LightEmission = 0.1,
					Lifetime = NumberRange.new(0.9, 1.8),
					Speed = NumberRange.new(6, 22),
					Drag = 1.5,
					SpreadAngle = Vector2.new(180, 180),
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-40, 40),
					Transparency = NumberSequence.new(0.35, 1),
				})
			end
			scene = {
				stage = stage,
				realm = realm,
				city = city,
				random = random,
				thrift = thrift,
				time = 0,
				passed = 0,
				runner = FAR,
				puff = function(at, size, count)
					local emitter = puffs[nextPuff]
					nextPuff = nextPuff % #puffs + 1
					(emitter.Parent :: Part).CFrame = BASE * CFrame.new(at)
					emitter.Size = NumberSequence.new(size * 0.5, size)
					emitter:Emit(math.max(math.round(count * thrift), 1))
				end,
				later = function(wait, run)
					table.insert(queue, { at = os.clock() + wait, run = run })
				end,
			}
			local lands = 0
			city.landed = function(at, size)
				lands += 1
				if lands % 3 == 0 and size > 8 then
					scene.puff(at, 11, 3)
				end
			end
			element.begin(scene)
		end,
		focus = function(time)
			local share = time / seconds
			return if share < RUN then Vector3.zero else V(0, 0, runnerAt(share))
		end,
		shots = {},
		beats = {
			{
				at = BREAK,
				run = function()
					-- The tower at the end of the street bursts.
					local gate = city.blocks[#city.blocks]
					gate.hit = true
					for i, chunk in gate.chunks do
						if i > 1 then
							toss(scene, chunk, if i % 2 == 0 then 1 else -1, 1.35, i * 0.02)
						else
							city.launch(chunk, City.sinking(chunk, GROUND - 2, V(0.1, 0, 0), 0.4))
						end
					end
					scene.puff(V(0, 14, FAR), 34, 16)
					scene.puff(V(0, 30, FAR), 30, 10)
					Kit.wave(stage, V(0, 12, FAR), realm.glow, 90, 0.7)
					Kit.burst(stage, V(0, 14, FAR - 6), math.round(30 * thrift), 60, function(i)
						return Vector3.one * (0.8 + i % 4 * 0.6),
							if i % 3 == 0 then realm.glow else rgb(70, 80, 110),
							if i % 3 == 0 then nil else SLATE
					end)
					Kit.hit(stage, 2)
					Score.play("nova", 0.7)
				end,
			},
			{
				at = ROAR,
				run = function()
					Score.play("roar")
					Kit.hit(stage, 1.2)
				end,
			},
			{
				at = RUN + 0.02,
				run = function()
					Score.play(realm.breath.sound, 0.8)
				end,
			},
			{
				at = 0.62,
				run = function()
					Score.play("roar", 0.7, 1.1)
					Score.play(realm.breath.sound, 0.7)
				end,
			},
			{
				at = LAST + 0.02,
				run = function()
					-- The last blow takes everything that still stands.
					for index, block in city.blocks do
						if not block.hit then
							block.hit = true
							scene.later(index * 0.02, function()
								element.wreck(scene, block)
							end)
						end
					end
					blowProps(true)
					element.final(scene)
					local at = V(0, GROUND + 4, scene.runner)
					Kit.wave(stage, at, realm.glow, 190, 0.9)
					Kit.flash(stage, realm.pale, 0.35)
					Kit.speedLines(stage.root, realm.glow)
					Kit.hit(stage, 2.6)
					Score.play("nova")
					Score.play("roar")
				end,
			},
		},
		step = function(share, time)
			local passed = math.min(time - scene.time, 0.1)
			scene.time, scene.passed = time, passed
			scene.runner = runnerAt(share)
			if not bricked then
				bricked = Kit.brickUp(sculpts)
			end

			-- Before it is seen, its steps already shake the street and the lamps flicker.
			local running = share >= RUN and share < 0.97
			phase += passed * (if running then 13 else 5)
			local steps = math.floor((if share < BREAK then time * 2.2 else phase / math.pi))
			if steps ~= lastStep then
				lastStep = steps
				local near = if share < BREAK then 0.3 + share * 3 else 0.45
				if share < BREAK or (running and not floats) then
					Kit.hit(stage, near)
					Score.play("beat", if share < BREAK then 1.2 else 0.7, 0.8)
				end
				if share < BREAK then
					for _, lamp in city.lamps do
						lamp.Brightness = if random:NextNumber() < 0.4 then 0.1 else 0.9
					end
				end
			end

			-- The creature itself.
			local loud = (if share >= ROAR and share < RUN then 1 else 0)
				+ (if share >= LAST and share < 0.95 then 1 else 0)
			roar += (loud - roar) * math.min(passed * 10, 1)
			local moving = if running then 1 else 0.15
			local jump = if floats
				then 3 + math.sin(phase * 0.5) * 1.2
				else math.abs(math.sin(phase)) * 1.6 * moving
			local sway = if running and share < LAST then math.sin(time * 1.9) * 4 else 0
			local look = if running and share < LAST then math.sin(time * 2.6) * 0.42 else 0
			model:PivotTo(
				BASE
					* CFrame.new(sway, feet + jump, scene.runner)
					* CFrame.Angles(0, look, 0)
					* CFrame.Angles(
						roar * 0.16 - (if running then 0.08 else 0),
						0,
						math.sin(phase) * 0.05 * moving
					)
			)
			local angles = Gait.angles({
				phase = phase,
				time = time,
				moving = moving,
				awake = 1,
				roar = roar,
				floats = floats,
			})
			for _, limb in limbs do
				limb.weld.C0 = limb.pivot * angles[limb.motion]
			end
			local lamp = model:FindFirstChild("Front", true)
			local bulb = lamp and lamp.Parent
			if bulb and bulb:IsA("BasePart") then
				bulb.CFrame = model:GetPivot() * CFrame.new(0, 8, -17)
			end
			breath.step(model, running and share < LAST, time, math.sin(time * 2.6) * 0.5)

			if share >= BREAK then
				for _, block in city.blocks do
					if not block.hit and share > ROAR and share < LAST then
						if block.foot.Z > scene.runner - LEAD then
							wreck(block)
						end
					end
				end
				blowProps(false)
				element.step(scene)
				stage.sky = stage.sky:Lerp(
					NIGHT:Lerp(element.sky, smooth(BREAK, 0.5, share)),
					math.min(passed * 5, 1)
				)
			end
			local now = os.clock()
			for index = #queue, 1, -1 do
				if now >= queue[index].at then
					local run = queue[index].run
					table.remove(queue, index)
					run()
				end
			end
			city.step()
			stage.tremble = if share < BREAK then 0.05 elseif running then 0.32 else 0.15
		end,
		finish = function()
			-- What still flies comes down while the creature is shown.
			stage.backdrop = function()
				local now = os.clock()
				for index = #queue, 1, -1 do
					if now >= queue[index].at then
						local run = queue[index].run
						table.remove(queue, index)
						run()
					end
				end
				city.step()
			end
		end,
	}
	local opening = { STREET, ABOVE, LOW }
	for _, list in
		{
			opening[random:NextInteger(1, #opening)],
			ENTRANCE,
			CHASES[random:NextInteger(1, #CHASES)],
			ENDING,
		}
	do
		for _, shot in list do
			table.insert(story.shots, shot)
		end
	end

	local act = Director.act(stage, story)
	act.prepare = function()
		work(false)
	end
	return act
end

return Rampage
