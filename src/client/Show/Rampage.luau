--!strict
-- The core falls like a meteor onto a brick city and breaks the tower at the end of its street. The
-- creature hatches right out of it and runs up the street, and everything beside it is wrecked by its
-- element. Lava sets the houses on fire, lightning tears them apart, frost freezes and shatters them,
-- a sandstorm carries them away. What is left of the city stays behind the creature.

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Parent.Bolt)
local Breath = require(script.Parent.Breath)
local City = require(script.Parent.City)
local Core = require(script.Parent.Core)
local Director = require(script.Parent.Director)
local Havoc = require(script.Parent.Havoc)
local Fx = require(script.Parent.Fx)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)
local Title = require(script.Parent.Title)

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
	-- The breath of the creature hits the street here; about 14 times a second.
	scorch: (scene: Scene, at: Vector3, ahead: Vector3) -> (),
	wet: Color3?, -- what the puddles mirror afterwards, nil when they are gone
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
local BUDGET = 0.004 -- seconds of a frame that building the city may take
local LEAD = 26 -- studs that the destruction is ahead of the creature
local REACH = 40 -- the same while it breathes
local STOP = -16 -- where the creature stands at the end; Show.Result goes on there
-- Moments in seconds: the core hits the tower, the creature hatches, runs, breathes in, breathes, and
-- ends with one leap.
local AT = Timing.STREET
local VIEW = AT.impact - 0.35 -- from here the camera waits at the tower
local FALL_FROM, GATE = V(0, 210, -160), V(0, 14, FAR) -- way of the core
local NEST = V(0, GROUND + 7, FAR - 17) -- where it lies and breaks open
local EGG = 8 -- its radius
-- How much of the street lies behind it at which time.
local PACE = {
	{ AT.run, 0 },
	{ AT.fire, 0.13 },
	{ AT.cease, 0.6 },
	{ AT.leap, 0.65 },
	{ AT.land, 1 },
}

local function paceAt(now: number): number
	local before = PACE[1]
	if now <= before[1] then
		return 0
	end
	for i = 2, #PACE do
		local entry = PACE[i]
		if now <= entry[1] then
			-- The speed changes gently from one stretch to the next.
			local wide = entry[1] - before[1]
			local slope = (entry[2] - before[2]) / wide
			local function speedAt(index: number): number
				local a, b, c = PACE[index - 1], PACE[index], PACE[index + 1]
				if not a or not c then
					return slope
				end
				local left = (b[2] - a[2]) / (b[1] - a[1])
				local right = (c[2] - b[2]) / (c[1] - b[1])
				return 2 * left * right / (left + right)
			end
			local t = (now - before[1]) / wide
			local from, to = speedAt(i - 1) * wide, speedAt(i) * wide
			local t2, t3 = t * t, t * t * t
			return before[2] * (2 * t3 - 3 * t2 + 1)
				+ from * (t3 - 2 * t2 + t)
				+ entry[2] * (3 * t2 - 2 * t3)
				+ to * (t3 - t2)
		end
		before = entry
	end
	return 1
end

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
	local trail: Part
	local lit = 0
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
		local hearth = Kit.part(
			scene.city.folder,
			if up then V(base.X * 0.7, 1, base.Z * 0.7) else V(1, block.height * 0.4, base.Z * 0.8),
			BLACK
		)
		hearth.Transparency = 1
		local at = if up
			then V(0, block.height * 0.6 + wide * 0.3, 0)
			else V(-block.side * (base.X / 2 + 1.5), block.height * 0.22, 0)
		hearth.CFrame = BASE * CFrame.new(block.foot + at)
		if up then
			Fx.fire(hearth, wide * 1.15, scene.thrift, true)
		else
			Fx.fire(hearth, wide * 0.7, scene.thrift * 0.8, false)
		end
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
		wet = rgb(255, 110, 20),
		-- The street burns where the jet has been.
		scorch = function(scene, at, _)
			trail.CFrame = BASE * CFrame.new(at + V(0, 3.4, 0))
			for _, child in trail:GetChildren() do
				if child:IsA("ParticleEmitter") then
					child:Emit(1)
				end
			end
			lit += 1
			if lit % 5 == 0 then
				Kit.burst(scene.stage, at, 2, 34, function(i)
					return Vector3.one * (0.5 + i * 0.3), EMBER, nil
				end)
			end
		end,
		sky = rgb(44, 13, 9),
		dust = rgb(70, 45, 40),
		begin = function(scene)
			trail = Kit.part(scene.city.folder, V(5, 1, 5), BLACK)
			trail.Transparency = 1
			Fx.fire(trail, 9, 1, true)
			for _, child in trail:GetChildren() do
				if child:IsA("ParticleEmitter") then
					child.Enabled = false
				end
			end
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
			Fx.film(rock, Fx.JET, {
				Color = ColorSequence.new(rgb(255, 220, 120), rgb(255, 60, 10)),
				Rate = 70 * scene.thrift,
				Brightness = 1.4,
				Lifetime = NumberRange.new(0.4, 0.8),
				Speed = NumberRange.new(0, 5),
				Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(12, 3),
				Transparency = NumberSequence.new(0.05, 1),
			})
			Fx.smoke(rock, 9, rgb(40, 28, 28), 26 * scene.thrift)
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
		sky = rgb(12, 15, 52),
		wet = rgb(60, 130, 255),
		scorch = function(scene, at, ahead)
			local random = scene.random
			local to = at + ahead * 10 + V(random:NextNumber(-9, 9), 0.3, random:NextNumber(-9, 9))
			Bolt.draw(BASE * (at + V(0, 0.4, 0)), BASE * to, {
				width = 0.45,
				color = BLUE,
				seconds = 0.45,
				branches = 3,
				halo = true,
			})
			if random:NextNumber() < 0.3 then
				Kit.burst(scene.stage, at, 3, 45, function()
					return V(0.3, 0.3, 2.4), BLUE, nil
				end)
			end
		end,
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
	-- A house disappears in a block of clear ice, with icicles on its edges and snow on top.
	local function encase(scene: Scene, block: Block, chunk: Chunk, isRoof: boolean)
		local random = scene.random
		local function stick(
			size: Vector3,
			at: CFrame,
			color: Color3,
			material: Enum.Material
		): Part
			local part = Kit.part(scene.city.folder, size, color)
			part.Material, part.Color = material, color
			part.CFrame = BASE * chunk.middle * at
			table.insert(chunk.parts, part)
			table.insert(chunk.offsets, at)
			return part
		end
		local size = chunk.size
		if isRoof then
			local snow = V(size.X + 2.2, 1.6, size.Z + 2.2)
			stick(snow, CFrame.new(0, 1.1, 0), rgb(226, 238, 248), Enum.Material.Snow)
		else
			local shell = stick(
				size + V(1.6, -0.1, 1.6),
				CFrame.identity,
				rgb(120, 196, 236),
				Enum.Material.Glass
			)
			shell.Reflectance = 0.12
			shell.Transparency = 1
			TweenService:Create(shell, TweenInfo.new(0.35), { Transparency = 0.42 }):Play()
		end
		if block.side == 0 then
			return
		end
		for i = 1, if scene.thrift < 1 then 1 else 3 do
			local long = random:NextNumber(1.6, 4.4)
			local at = CFrame.new(
				-block.side * (size.X / 2 + 0.9),
				size.Y / 2 - long / 2,
				(i - 2) * size.Z * 0.3 + random:NextNumber(-1.5, 1.5)
			)
			local tint = rgb(196, 232, 250)
			stick(V(0.7, long * 0.6, 0.7), at * CFrame.new(0, long * 0.2, 0), tint, ICE)
			stick(V(0.35, long, 0.35), at, tint, ICE)
		end
	end
	-- A spike of ice that gets thinner towards its tip and shoots up along `up`.
	local function crystal(scene: Scene, at: Vector3, long: number, up: Vector3?)
		local random = scene.random
		local way = up or V(random:NextNumber(-0.5, 0.5), 1, random:NextNumber(-0.5, 0.5))
		local place = CFrame.lookAt(at, at + way, Vector3.zAxis)
			* CFrame.Angles(-TAU / 4, 0, 0)
			* CFrame.Angles(0, random:NextNumber(0, 1.5), 0)
		local tint = DEEP:Lerp(rgb(214, 240, 255), random:NextNumber(0.25, 0.85))
		local wide = long * 0.24
		for i = 0, 2 do
			local thick = wide * (1 - i * 0.32)
			local tall = long * (0.5 + i * 0.25)
			local part = grow(
				scene,
				V(thick, tall, thick),
				place * CFrame.new(0, tall / 2 - 1, 0) * CFrame.Angles(0, i * 0.5, 0),
				tint,
				if i == 0 then Enum.Material.Glass else ICE
			)
			part.Transparency = if i == 0 then 0.25 else 0
		end
	end
	local mist: Part
	local spikes = 0
	return {
		sky = rgb(16, 34, 60),
		-- Spikes shoot out of the street where the jet hits it.
		scorch = function(scene, at, ahead)
			spikes += 1
			if spikes % 2 == 0 and spikes < 90 then
				local random = scene.random
				local side = V(random:NextNumber(-5, 5), 0, random:NextNumber(-3, 3))
				local way = ahead * 0.6 + V(random:NextNumber(-0.4, 0.4), 1, 0)
				crystal(scene, at + side, random:NextNumber(5, 11), way)
			end
			scene.puff(at + V(0, 2, 0), 9, 1)
		end,
		dust = rgb(225, 245, 255),
		begin = function(scene)
			mist = Kit.part(scene.city.folder, V(60, 1, 70), BLACK)
			mist.Transparency = 1
			Fx.mist(mist, 20, rgb(190, 226, 250), 20 * scene.thrift)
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
					encase(scene, block, chunk, i == #block.chunks)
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
			mist.CFrame = BASE * CFrame.new(0, GROUND + 2, scene.runner + 6)
			local cold = smooth(FAR, 60, scene.runner)
			scene.city.road.Color = rgb(26, 27, 38):Lerp(rgb(104, 146, 176), cold)
			scene.city.ground.Color = rgb(38, 40, 52):Lerp(rgb(146, 168, 190), cold)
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
		sky = rgb(58, 34, 17),
		scorch = function(scene, at, ahead)
			scene.puff(at + V(0, 3, 0), 13, 2)
			if scene.random:NextNumber() < 0.14 then
				dune(scene, at + ahead * 4, V(scene.random:NextNumber(8, 14), 3, 9))
			end
		end,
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
			scene.city.road.Color = rgb(26, 27, 38):Lerp(TAN, dry)
			scene.city.ground.Color = rgb(38, 40, 52):Lerp(TAN, dry)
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

-- By planet id. The later planets are in Show.Havoc and use the tools of this file.
local ELEMENTS: { [string]: () -> Element } = {
	magma = magma,
	electro = electro,
	ice = frost,
	desert = desert,
}
local TOOLS: Havoc.Tools = { toss = toss, crush = crush, grow = grow, weather = weather }
for planet, make in Havoc.MAKE do
	ELEMENTS[planet] = function()
		return make(TOOLS) :: any
	end
end

---------------------------------------------------------------------------
-- Cameras, `at` in seconds. Behind the falling core, at the tower where it hits, then along with the
-- creature.

-- Out of the light of the core, which flies ahead into the picture.
local FLIGHTS: { { Director.Shot } } = {
	{
		{ at = 0, look = V(0, 0, 0), far = 15, turn = 0.1, high = 4, lens = 84 },
		{ at = VIEW, look = V(0, -4, 10), far = 64, turn = 0, high = 22, lens = 70 },
	},
	{
		{ at = 0, look = V(0, 0, 0), far = 15, turn = -0.3, high = 3, lens = 86, roll = 0.2 },
		{ at = VIEW, look = V(0, -4, 10), far = 58, turn = 0.15, high = 26, lens = 72 },
	},
	{
		{ at = 0, look = V(0, 0, 0), far = 15, turn = 0.35, high = -2, lens = 86, roll = -0.15 },
		{ at = VIEW, look = V(0, -2, 10), far = 60, turn = -0.1, high = 14, lens = 74 },
	},
}
local ENTRANCE: { Director.Shot } = {
	{ at = VIEW, look = GATE, far = 88, high = -9, lens = 62, ease = "cut" },
	{ at = AT.hatch, look = V(0, 8, FAR - 12), far = 58, high = -6, lens = 58, ease = "soft" },
	{
		at = AT.run - 0.01,
		look = V(0, 7, FAR - 18),
		far = 40,
		high = -4,
		lens = 56,
		ease = "brake",
	},
}
-- Beside its face while it breathes, or behind its back so that the jet shoots into the city. The
-- leap is always seen from the front, because it ends there.
local CHASES: { { Director.Shot } } = {
	{
		{
			at = AT.run,
			look = V(0, 5, 0),
			far = 46,
			turn = 0.12,
			high = 4,
			lens = 64,
			ease = "cut",
		},
		{
			at = AT.fire,
			look = V(0, 6, -3),
			far = 33,
			turn = 0.3,
			high = -3,
			lens = 70,
			ease = "brake",
		},
		{ at = AT.cease, look = V(0, 6, -8), far = 38, turn = -0.3, high = 0, ease = "flow" },
		{
			at = AT.cease + 0.01,
			look = V(0, 6, 6),
			far = 60,
			turn = 0.4,
			high = 46,
			lens = 62,
			ease = "cut",
		},
		{ at = AT.land, look = V(0, 4, 0), far = 44, turn = -0.1, high = 24, ease = "soft" },
	},
	{
		{
			at = AT.run,
			look = V(0, 6, 0),
			far = 34,
			turn = -0.2,
			high = -6,
			lens = 78,
			ease = "cut",
		},
		{ at = AT.fire, look = V(0, 6, 0), far = 30, turn = -0.1, high = -5, ease = "flow" },
		{
			at = AT.fire + 0.01,
			look = V(0, 8, -22),
			far = 44,
			turn = math.pi + 0.3,
			high = 17,
			lens = 66,
			ease = "cut",
		},
		{
			at = AT.cease,
			look = V(0, 7, -26),
			far = 50,
			turn = math.pi + 0.45,
			high = 19,
			ease = "flow",
		},
		{
			at = AT.cease + 0.01,
			look = V(0, 8, 0),
			far = 36,
			turn = 0.2,
			high = -6,
			lens = 76,
			ease = "cut",
		},
		{ at = AT.land, look = V(0, 5, 0), far = 34, turn = -0.1, high = -3, ease = "soft" },
	},
	{
		{
			at = AT.run,
			look = V(0, 6, 4),
			far = 60,
			turn = -0.3,
			high = 44,
			lens = 58,
			ease = "cut",
		},
		{
			at = AT.fire,
			look = V(0, 6, -4),
			far = 40,
			turn = 0.28,
			high = 8,
			lens = 64,
			ease = "rush",
		},
		{ at = AT.cease, look = V(0, 5, -10), far = 44, turn = 0.1, high = 12, ease = "flow" },
		{
			at = AT.cease + 0.01,
			look = V(0, 7, -2),
			far = 40,
			turn = 0.32,
			high = -5,
			lens = 74,
			ease = "cut",
		},
		{ at = AT.land, look = V(0, 6, 0), far = 34, turn = 0, high = -3, ease = "soft" },
	},
}

---------------------------------------------------------------------------

local Rampage = {}

-- How large the houses are. Beside the smallest creatures they are giants.
local function grainOf(tier: number): number
	return math.clamp(1.8 - (tier - 1) * 0.09, 0.9, 1.8)
end

-- `shown` is called when the city appears. Also returns what removes the houses behind the street.
function Rampage.act(
	stage: Stage,
	core: Core.Core,
	pet: Look.Pet,
	rank: number,
	shown: () -> ()
): (Kit.Act, () -> ())
	local def = pet.def
	local realm = Realm.of(def.planet)
	local element = (ELEMENTS[def.planet] or electro)()
	local last = rank < Timing.RUIN_RANK -- the landing is the climax, nothing bigger comes
	local seconds = AT.land + (if last then Timing.AFTERMATH else Timing.HANDOVER)
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.6 else 1

	-- The city is built little by little during the scenes before.
	local frame = 0
	local city: City.City
	local worker = coroutine.create(function()
		city = City.build(stage.home, grainOf(def.tier), function()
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

	local beast: Look.Creature
	local hatched, flooded = false, false
	local title: Title.Handle? = nil
	local breath: Breath.Breath
	local phase, lastStep = 0, 0
	local roar, rear, thrust, facing = 0, 0, 0, 0
	local nextScorch = 0
	local queue: { { at: number, run: () -> () } } = {}
	local puffs: { ParticleEmitter } = {}
	local nextPuff = 1
	local scene: Scene
	local floats = def.motion == "Float"
	local wrecked = 0

	local function runnerAt(time: number): number
		-- After the leap it slides to a stop.
		return NEST.Z
			+ (-4 - NEST.Z) * paceAt(time)
			+ (STOP + 4) * smooth(0, 1, (time - AT.land) / (seconds - AT.land))
	end
	local function coreAt(time: number): Vector3
		if time < AT.impact then
			return FALL_FROM:Lerp(GATE, (time / AT.impact) ^ 1.6)
		end
		return GATE:Lerp(NEST, smooth(0, 0.16, time - AT.impact))
	end
	local function beat(at: number, run: () -> ()): Director.Beat
		return { at = at / seconds, run = run }
	end

	local function wreck(block: Block)
		block.hit = true
		wrecked += 1
		if block.bridge then
			for i, chunk in block.chunks do
				local side = if chunk.middle.X > 0 then 1 else -1
				toss(scene, chunk, side, 0.8, i * 0.02)
			end
			scene.puff(V(0, City.TRACKS, block.foot.Z), 26, 10)
			Score.play("slam", 0.8, 0.8)
		else
			element.wreck(scene, block)
		end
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
			city.show()
			shown()
			Core.open(stage, realm.glow, 0.45)
			core.dress(def.planet)
			core.tail(true)
			stage.ground = GROUND
			stage.sky = NIGHT
			stage.glow = 0.24
			Score.bed("space")
			Score.rise("whoosh", AT.impact)
			Score.rise(realm.rise, AT.land, 0.8)
			Kit.lamp(city.folder, V(-20, 26, -14), rgb(190, 200, 255), 60, 0.6)
			Kit.lamp(city.folder, V(20, 26, 40), rgb(190, 200, 255), 60, 0.6)

			beast = Look.creature(stage.folder, pet)
			breath = Breath.new(stage.folder, realm, beast.model, beast.sculpts, beast.limbs)
			local front = Kit.lamp(beast.model, Vector3.zero, realm.glow:Lerp(WHITE, 0.5), 40, 1.1)
			front.Name = "Front"
			beast.model:PivotTo(BASE * CFrame.new(0, -900, 0))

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
				runner = NEST.Z,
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
			if time / seconds < VIEW / seconds then
				return coreAt(time)
			end
			return if time / seconds < AT.run / seconds
				then Vector3.zero
				else V(0, 0, runnerAt(time))
		end,
		shots = {},
		beats = {
			beat(0.1, function()
				city.alarm = true
			end),
			beat(AT.impact, function()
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
				Score.play("slam", 0.9, 0.8)
				core.tail(false)
			end),
			beat(AT.hatch, function()
				hatched = true
				core.burst()
				Kit.cue(stage, "out", 1)
				Kit.flash(stage, realm.pale, 0.3)
				Kit.hit(stage, 1.5)
				Kit.speedLines(stage.root, realm.glow)
				scene.puff(NEST, 24, 8)
				Score.play("roar")
				local trait = pet.trait
				if trait then
					-- The colours that the core has worn all the time get their name.
					local text = Title.new(stage.root)
					text.set(`{trait.name:upper()}!`, "MUTATION", trait.color)
					title = text
					Score.play("stingTrait", 0.8)
				end
			end),
			beat(AT.fire, function()
				Score.play("roar", 0.8, 1.1)
				Score.play(realm.breath.sound, 0.9)
				Kit.hit(stage, 1.1)
				Kit.speedLines(stage.root, realm.glow)
			end),
			beat(AT.cease, function()
				if title then
					title.close()
				end
			end),
			beat(AT.leap, function()
				Score.rise("whoosh", AT.land - AT.leap, 0.8)
			end),
			beat(AT.land, function()
				local at = V(0, GROUND, scene.runner)
				Kit.wave(stage, at, realm.glow, 60, 0.5)
				scene.puff(at + V(0, 2, 0), 18, 8)
				Kit.burst(stage, at, math.round(16 * thrift), 44, function(i)
					return Vector3.one * (0.6 + i % 3 * 0.5), rgb(60, 60, 74), SLATE
				end)
				Score.play("slam", 0.9, 0.75)
				-- The blow takes everything that still stands.
				for index, block in city.blocks do
					if not block.hit then
						block.hit = true
						scene.later(index * 0.02, function()
							wreck(block)
						end)
					end
				end
				blowProps(true)
				Kit.hit(stage, 2.4)
				if last then
					element.final(scene)
					Kit.wave(stage, at, realm.glow, 190, 0.9)
					Kit.flash(stage, realm.pale, 0.35)
					Kit.speedLines(stage.root, realm.glow)
					Score.play("nova")
					Score.play("roar")
				end
			end),
		},
		step = function(_, time)
			local passed = math.min(time - scene.time, 0.1)
			local before = scene.runner
			scene.time, scene.passed = time, passed
			scene.runner = runnerAt(time)
			local pace = math.abs(before - scene.runner) / math.max(passed, 0.001)
			if not hatched then
				local cracked = smooth(AT.impact, AT.hatch, time)
				core.crack(cracked)
				local swell = 1 + cracked * 0.25
				core.step(coreAt(time), EGG * swell)
			end
			if title then
				title.step()
			end

			-- It breathes in, then the jet sweeps over the houses.
			local blowing = time >= AT.fire and time < AT.cease
			local charge = if time < AT.fire then smooth(AT.charge, AT.fire, time) else 0
			local swept = (time - AT.fire) / (AT.cease - AT.fire)
			local sweep = if blowing then math.cos(swept * math.pi * 1.5) * -0.55 else 0
			local roaring = hatched and time < AT.run
			local upright = if charge > 0 then 1 elseif roaring then 0.7 else 0
			rear += (upright - rear) * math.min(passed * 9, 1)
			thrust += ((if blowing then 1 else 0) - thrust) * math.min(passed * 14, 1)
			facing += (sweep - facing) * math.min(passed * 8, 1)

			-- The faster it is, the quicker its steps, and each of them shakes the street.
			local running = time >= AT.run and time < AT.land
			phase += passed * (if running then math.clamp(pace * 0.3, 5, 18) else 4)
			local steps = math.floor(phase / math.pi)
			if steps ~= lastStep then
				lastStep = steps
				if running and not floats then
					Kit.hit(stage, 0.45)
					Score.play("beat", 0.7, 0.8)
				end
			end

			-- The creature itself.
			local loud = if roaring or (last and time >= AT.land and time < AT.land + 0.7)
				then 1
				else 0
			roar += (loud - roar) * math.min(passed * 10, 1)
			local moving = if running then math.clamp(pace / 34, 0.35, 1) else 0.12
			local leap = math.clamp((time - AT.leap) / (AT.land - AT.leap), 0, 1)
			local air = math.sin(leap * math.pi)
			local jump = air * 13
				+ (
					if floats
						then 3 + math.sin(phase * 0.5) * 1.2
						else math.abs(math.sin(phase)) * 1.3 * moving * (1 - air)
				)
			local free = if running then 1 - math.max(thrust, rear) else 0
			local sway = math.sin(time * 1.9)
				* 4
				* smooth(AT.run, AT.fire, time)
				* (1 - smooth(AT.cease, AT.land, time))
			local look = math.sin(time * 2.6) * 0.3 * math.max(free, 0) + facing * 0.45
			-- It jumps up out of the hole that the core has made.
			local climb = Kit.overshoot((time - AT.hatch) / 0.3)
			local high = if hatched then GROUND - beast.feet - (1 - climb) * 9 else -900
			beast.model:PivotTo(
				BASE
					* CFrame.new(sway, high + jump, scene.runner)
					* CFrame.Angles(0, look, 0)
					* CFrame.Angles(
						-- Nose up when it takes off, down when it lands.
						math.cos(leap * math.pi)
							* 0.32 * (if leap > 0 and leap < 1 then 1 else 0)
							- (if running then 0.05 else 0),
						0,
						-look * 0.25 * moving
					)
			)
			Gait.move(beast.limbs, {
				phase = phase,
				time = time,
				moving = moving * (1 - air * 0.6),
				awake = 1,
				roar = roar,
				floats = floats,
				rear = math.max(rear, air * 0.35),
				thrust = thrust,
				turn = facing * 1.2,
			}, beast.model:GetScale())
			beast.step(time)
			local lamp = beast.model:FindFirstChild("Front", true)
			local bulb = lamp and lamp.Parent
			if bulb and bulb:IsA("BasePart") then
				bulb.CFrame = beast.model:GetPivot() * CFrame.new(0, 8, -17)
			end
			breath.step(beast.model, blowing, time, {
				turn = facing * 0.6,
				pitch = -0.1,
				charge = charge,
			})
			if blowing and time >= nextScorch then
				nextScorch = time + 0.07
				-- Where the jet reaches the street.
				local from = BASE:ToObjectSpace(breath.mouth.CFrame)
				local way = from.LookVector
				local far = math.clamp((from.Position.Y - GROUND) / math.max(-way.Y, 0.05), 12, 44)
				local at = from.Position + way * far
				element.scorch(scene, V(at.X, GROUND, at.Z), (way * V(1, 0, 1)).Unit)
			end

			if time >= AT.impact then
				for _, block in city.blocks do
					if
						not block.hit
						and hatched
						and block.foot.Z > scene.runner - (if blowing then REACH else LEAD)
					then
						wreck(block)
					end
				end
				blowProps(false)
				for _, light in city.gloss do
					if BASE:PointToObjectSpace(light.Position).Z > scene.runner - 24 then
						light.Color = Kit.dim(element.wet or BLACK)
						light.Transparency = if element.wet then 0.7 else 1
					end
				end
				element.step(scene)
				stage.sky = stage.sky:Lerp(
					NIGHT:Lerp(element.sky, smooth(AT.impact, AT.fire, time)),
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
			stage.tremble = if time < AT.impact
				then 0.2 + 0.4 * time / AT.impact
				elseif blowing then 0.45
				elseif running then 0.28
				else 0.15
			if not last and not flooded and time >= seconds - Timing.FLOOD then
				flooded = true
				Core.flood(stage, realm.glow, Timing.FLOOD)
			end
		end,
		finish = function()
			if title then
				title.close()
			end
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
	local ending: { Director.Shot } = if last
		then {
			{
				at = AT.land + 0.3,
				look = V(0, 8, 0),
				far = 62,
				high = 16,
				lens = 66,
				ease = "brake",
			},
			-- Show.Result goes on from here.
			{ at = seconds, look = V(0, 3, 0), far = 30, high = 1, lens = 60, ease = "soft" },
		}
		-- Closer and closer, then it grows.
		else {
			{ at = seconds, look = V(0, 6, 0), far = 26, high = 0, lens = 72, ease = "rush" },
		}
	local flight = FLIGHTS[random:NextInteger(1, #FLIGHTS)]
	local chase = CHASES[random:NextInteger(1, #CHASES)]
	for _, list in { flight, ENTRANCE, chase, ending } do
		for _, shot in list do
			local timed = table.clone(shot)
			timed.at = shot.at / seconds
			table.insert(story.shots, timed)
		end
	end

	local act = Director.act(stage, story)
	act.prepare = function()
		work(false)
	end
	return act, function()
		city.raze()
	end
end

return Rampage
