--!strict
-- How the creatures of the later planets wreck the city in Show.Rampage: the jungle grows over it,
-- ghosts and pumpkins haunt it, lightning, burning arrows, shadows and meteorites. Rampage lends
-- its tools.

local TweenService = game:GetService("TweenService")

local Bolt = require(script.Parent.Parent.Bolt)
local City = require(script.Parent.City)
local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)

export type Scene = {
	stage: Kit.Stage,
	city: City.City,
	random: Random,
	thrift: number, -- 1, less on phones
	time: number,
	runner: number, -- where the creature is on the street
	puff: (at: Vector3, size: number, count: number) -> (),
	later: (seconds: number, run: () -> ()) -> (),
}
export type Tools = {
	toss: (scene: any, chunk: City.Chunk, side: number, power: number, delay: number?) -> (),
	crush: (scene: any, block: City.Block, from: number, to: number, share: number) -> (),
	grow: (
		scene: any,
		size: Vector3,
		place: CFrame,
		color: Color3,
		material: Enum.Material
	) -> Part,
	weather: (scene: any, props: { [string]: any }) -> Part,
}
export type Element = {
	sky: Color3,
	dust: Color3,
	begin: (scene: Scene) -> (),
	wreck: (scene: Scene, block: City.Block) -> (),
	step: (scene: Scene) -> (),
	final: (scene: Scene) -> (),
	scorch: (scene: Scene, at: Vector3, ahead: Vector3) -> (),
	wet: Color3?,
}
type Look = {
	sky: Color3,
	dust: Color3,
	wall: Color3, -- what the houses turn into
	wallMaterial: Enum.Material?,
	window: Color3,
	road: Color3,
	roadMaterial: Enum.Material,
	drops: { from: Color3, to: Color3, texture: string, rate: number, speed: number, size: number },
	wet: Color3?,
}

local V = Vector3.new
local BASE, BLACK = Kit.BASE, Kit.BLACK
local TAU = math.pi * 2
local GROUND, FAR = City.GROUND, City.FAR
local NEON, SMOOTH = Enum.Material.Neon, Enum.Material.SmoothPlastic
local smooth = Kit.smooth

local Havoc = {}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local function middleOf(block: City.Block): Vector3
	return block.foot + V(0, block.height * 0.55, 0)
end

local function recolor(look: Look, block: City.Block)
	for _, chunk in block.chunks do
		for _, part in chunk.parts do
			if part.Material == NEON then
				part.Material, part.Color = SMOOTH, look.window
			else
				local color = part.Color:Lerp(look.wall, 0.6)
				if look.wallMaterial then
					part.Material = look.wallMaterial
				end
				part.Color = color
			end
		end
	end
end

-- The upper storeys fly away, the lower ones are crushed.
local function collapse(tools: Tools, scene: Scene, block: City.Block, power: number)
	local count = #block.chunks
	local keep = math.max(math.floor(count * 0.35), 1)
	for i = keep + 1, count do
		tools.toss(scene, block.chunks[i], block.side, power, (count - i) * 0.03)
	end
	tools.crush(scene, block, 1, keep, 0.7)
	scene.puff(middleOf(block), 20, 6)
end

-- Something falls from the sky or flies along; destroyed when it is there.
local function missile(
	scene: Scene,
	size: Vector3,
	color: Color3,
	material: Enum.Material?,
	from: Vector3,
	to: Vector3,
	seconds: number,
	land: () -> ()
): Part
	local part = Kit.part(scene.city.folder, size, color)
	if material then
		part.Material, part.Color = material, color
	end
	part.CFrame = BASE * CFrame.lookAt(from, to)
	TweenService:Create(
		part,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ CFrame = BASE * CFrame.lookAt(to, to + (to - from)) }
	):Play()
	scene.later(seconds, function()
		part:Destroy()
		land()
	end)
	return part
end

-- What all of them have in common; the planet adds the rest.
local function base(tools: Tools, look: Look): Element
	return {
		sky = look.sky,
		dust = look.dust,
		wet = look.wet,
		begin = function(scene)
			local drops = look.drops
			tools.weather(scene, {
				Texture = drops.texture,
				Color = ColorSequence.new(drops.from, drops.to),
				EmissionDirection = Enum.NormalId.Bottom,
				Rate = drops.rate * scene.thrift,
				Lifetime = NumberRange.new(1.6, 3),
				Speed = NumberRange.new(drops.speed * 0.6, drops.speed),
				Acceleration = V(-8, 0, -6),
				SpreadAngle = Vector2.new(30, 30),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-120, 120),
				Size = NumberSequence.new(drops.size, drops.size * 0.5),
			})
		end,
		wreck = function(scene, block)
			recolor(look, block)
			collapse(tools, scene, block, 1.15)
		end,
		step = function(scene)
			local done = smooth(FAR, 50, scene.runner)
			scene.city.road.Color = rgb(26, 27, 38):Lerp(look.road, done)
			scene.city.ground.Color = rgb(38, 40, 52):Lerp(look.road, done)
			if done > 0.4 and scene.city.road.Material ~= look.roadMaterial then
				scene.city.road.Material = look.roadMaterial
				scene.city.ground.Material = look.roadMaterial
			end
		end,
		final = function() end,
		scorch = function(scene, at)
			scene.puff(at + V(0, 2, 0), 10, 1)
		end,
	}
end

---------------------------------------------------------------------------
-- The jungle takes the city back: roots, vines and trees break out of the houses

local function jungle(tools: Tools): Element
	local LEAF, WOOD = rgb(60, 180, 56), rgb(100, 68, 38)
	local own = base(tools, {
		sky = rgb(14, 48, 28),
		dust = rgb(130, 160, 90),
		wall = rgb(78, 110, 58),
		wallMaterial = Enum.Material.Grass,
		window = rgb(24, 46, 26),
		road = rgb(60, 104, 46),
		roadMaterial = Enum.Material.Grass,
		drops = {
			from = rgb(200, 255, 110),
			to = rgb(60, 200, 60),
			texture = Kit.SPARKLE,
			rate = 60,
			speed = 16,
			size = 1.1,
		},
	})
	local function tree(scene: Scene, at: Vector3, tall: number)
		local random = scene.random
		local lean = CFrame.new(at)
			* CFrame.Angles(random:NextNumber(-0.2, 0.2), random:NextNumber(0, TAU), 0.1)
		local trunk = V(tall * 0.16, tall, tall * 0.16)
		tools.grow(scene, trunk, lean * CFrame.new(0, tall / 2, 0), WOOD, Enum.Material.Wood)
		for i = 1, 4 do
			local turn = lean * CFrame.new(0, tall, 0) * CFrame.Angles(0, i / 4 * TAU, 0.2)
			local tint = LEAF:Lerp(rgb(170, 240, 80), random:NextNumber(0, 0.6))
			local size = V(tall * 0.5, tall * 0.13, tall * 0.42)
			tools.grow(scene, size, turn * CFrame.new(tall * 0.24, 0, 0), tint, Enum.Material.Grass)
		end
	end
	local wreck = own.wreck
	own.wreck = function(scene, block)
		wreck(scene, block)
		tree(scene, block.foot, scene.random:NextNumber(22, 38))
		for i = 1, 3 do
			local root = CFrame.new(block.foot + V(-block.side * i * 4, 1, (i - 2) * 9))
				* CFrame.Angles(0, scene.random:NextNumber(0, TAU), 0.3)
			tools.grow(scene, V(20, 3.4, 3.4), root, WOOD, Enum.Material.Wood)
		end
		Score.play("crack", 0.5, 0.8)
	end
	own.scorch = function(scene, at, ahead)
		if scene.random:NextNumber() < 0.3 then
			tree(scene, at + ahead * 5, scene.random:NextNumber(5, 12))
		end
	end
	own.final = function(scene)
		for i = 1, 8 do
			local x = (i - 4.5) * 14
			if math.abs(x) > 12 then
				tree(scene, V(x, GROUND, scene.random:NextNumber(10, 44)), 34)
			end
		end
		Kit.burst(scene.stage, V(0, 14, 30), math.round(40 * scene.thrift), 60, function(i)
			local tint = if i % 5 == 0 then rgb(255, 80, 170) else LEAF
			return V(2, 0.3, 1.2), tint, if i % 5 == 0 then nil else Enum.Material.Grass
		end)
		Score.play("roar", 1, 0.8)
	end
	return own
end

---------------------------------------------------------------------------
-- A haunted night: giant ghost hands pull the houses into the ground, and it rains pumpkins

local function horror(tools: Tools): Element
	local GREEN, RIND = rgb(166, 255, 58), rgb(236, 112, 24)
	local nextDrop, wrecked = 0, 0
	local look: Look = {
		sky = rgb(26, 44, 38),
		dust = rgb(120, 146, 100),
		wall = rgb(54, 56, 58),
		wallMaterial = Enum.Material.WoodPlanks,
		window = rgb(196, 92, 24),
		road = rgb(44, 48, 36),
		roadMaterial = Enum.Material.Cobblestone,
		drops = {
			from = rgb(170, 225, 110),
			to = rgb(40, 80, 50),
			texture = Kit.SMOKE,
			rate = 22,
			speed = 8,
			size = 10,
		},
		wet = rgb(120, 230, 60),
	}
	local own = base(tools, look)

	-- A carved pumpkin with a green tail of fire that bursts where it lands.
	local function pumpkin(scene: Scene, to: Vector3, size: number, land: (() -> ())?)
		local random = scene.random
		local rig = Kit.rig(scene.city.folder)
		Realm.carve(rig, CFrame.identity, size / 2, 5, GREEN)
		local from = to + V(random:NextNumber(-30, 30), 105, random:NextNumber(-34, 10))
		local spin = CFrame.Angles(random:NextNumber(-0.7, 0.7), 0, random:NextNumber(-1.4, 1.4))
		rig.hub.CFrame = BASE * CFrame.new(from) * spin
		TweenService:Create(
			rig.hub,
			TweenInfo.new(0.42, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ CFrame = BASE * CFrame.new(to) }
		):Play()
		Kit.emitter(rig.hub, {
			Texture = Kit.FIRE,
			Color = ColorSequence.new(rgb(244, 255, 190), rgb(70, 210, 30)),
			Rate = 60 * scene.thrift,
			Lifetime = NumberRange.new(0.25, 0.5),
			Speed = NumberRange.new(2, 8),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(size * 1.2, 0),
		})
		scene.later(0.42, function()
			rig.hub:Destroy()
			Kit.wave(scene.stage, to, GREEN, size * 4.4, 0.45)
			Kit.burst(scene.stage, to, math.round(size * scene.thrift), 30 + size * 2.4, function(i)
				local thick = size * (0.08 + i % 3 * 0.05)
				if i % 3 == 0 then
					return V(thick * 0.5, thick * 0.5, thick * 2.4), GREEN, nil
				end
				return V(thick, thick * 0.7, thick * 1.6), RIND, SMOOTH
			end)
			if land then
				land()
			end
		end)
	end

	-- Shoots out of the ground, closes and drags down what it holds.
	local function hand(scene: Scene, place: CFrame, tall: number, hold: number)
		local rig = Kit.rig(scene.city.folder)
		Realm.hand(rig, tall, GREEN)
		local below = place * CFrame.new(0, -tall * 1.1, 0)
		rig.hub.CFrame = BASE * below
		TweenService:Create(
			rig.hub,
			TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ CFrame = BASE * place }
		):Play()
		scene.later(hold, function()
			TweenService:Create(
				rig.hub,
				TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
				{ CFrame = BASE * below }
			):Play()
		end)
		scene.later(hold + 1.05, function()
			rig.hub:Destroy()
		end)
	end

	local function grave(scene: Scene, at: Vector3, tall: number)
		local random = scene.random
		local tint = rgb(112, 120, 116):Lerp(BLACK, random:NextNumber(0, 0.3))
		local lean = CFrame.new(at)
			* CFrame.Angles(
				random:NextNumber(-0.16, 0.16),
				random:NextNumber(-0.4, 0.4),
				random:NextNumber(-0.2, 0.2)
			)
		local slab, slate = V(tall * 0.8, tall, tall * 0.24), Enum.Material.Slate
		tools.grow(scene, slab, lean * CFrame.new(0, tall / 2, 0), tint, slate)
		local top = lean * CFrame.new(0, tall, 0) * CFrame.Angles(0, math.pi / 2, 0)
		local round = V(tall * 0.24, tall * 0.8, tall * 0.8)
		tools.grow(scene, round, top, tint, slate).Shape = Enum.PartType.Cylinder
	end

	local wreck, step = own.wreck, own.step
	own.wreck = function(scene, block)
		wrecked += 1
		local random = scene.random
		if wrecked % 2 == 0 then
			local at = middleOf(block)
			pumpkin(scene, at, 19, function()
				wreck(scene, block)
				Score.play("hit", 0.8, 0.85)
				Score.play("pop", 0.7, 0.5)
			end)
			return
		end
		recolor(look, block)
		local foot = V(block.foot.X, GROUND, block.foot.Z)
		local tall = math.clamp(block.height * 0.9, 24, 48)
		for _, side in { -1, 1 } do
			local spot = foot + V(-block.side * 9, 0, side * 13)
			hand(scene, CFrame.lookAt(spot, V(foot.X, GROUND, foot.Z)), tall, 0.42)
		end
		Score.play("whip", 0.6, 0.6)
		scene.later(0.42, function()
			for i, chunk in block.chunks do
				local lean = V(
					random:NextNumber(-0.4, 0.4),
					random:NextNumber(-0.6, 0.6),
					block.side * random:NextNumber(0.1, 0.4)
				)
				local path = City.sinking(chunk, GROUND - 18, lean, 0.8 + i * 0.08)
				scene.city.launch(chunk, path, i * 0.02)
			end
			scene.puff(middleOf(block), 22, 5)
			Kit.wave(scene.stage, foot, GREEN, 48, 0.5)
			Score.play("slam", 0.5, 0.7)
			Score.play("suck", 0.3)
		end)
		scene.later(1.3, function()
			scene.puff(foot + V(0, 4, 0), 18, 3)
			for i = 1, 2 do
				local at = foot + V(-block.side * random:NextNumber(0, 8), 0, (i - 1.5) * 14)
				grave(scene, at, random:NextNumber(6, 11))
			end
		end)
	end
	own.step = function(scene)
		step(scene)
		if scene.time > nextDrop then
			local random = scene.random
			nextDrop = scene.time + random:NextNumber(0.35, 0.65)
			local x = random:NextNumber(14, 50) * (if random:NextNumber() < 0.5 then -1 else 1)
			local at = V(x, GROUND + 3, scene.runner + random:NextNumber(10, 80))
			pumpkin(scene, at, random:NextNumber(7, 11), function()
				scene.puff(at, 13, 2)
			end)
		end
	end
	own.scorch = function(scene, at, ahead)
		scene.puff(at + V(0, 2, 0), 10, 1)
		if scene.random:NextNumber() < 0.14 then
			grave(scene, V(at.X, GROUND, at.Z) + ahead * 4, scene.random:NextNumber(3, 6))
		end
	end
	own.final = function(scene)
		local centre = V(0, GROUND, 34)
		for i = 1, 8 do
			local angle = (i - 0.5) / 8 * TAU
			local spot = centre + V(math.cos(angle) * 44, 0, math.sin(angle) * 34)
			scene.later(i * 0.03, function()
				hand(scene, CFrame.lookAt(spot, centre), 42, 1.6)
			end)
		end
		for i = 1, 7 do
			scene.later(0.1 + i * 0.06, function()
				local at = V((i - 4) * 15, GROUND + 4, scene.random:NextNumber(18, 56))
				pumpkin(scene, at, 13, function()
					scene.puff(at, 20, 3)
				end)
			end)
		end
		Score.play("bell", 1, 0.45)
		Score.play("roar", 1, 0.6)
	end
	return own
end

---------------------------------------------------------------------------
-- Judgement from above: golden lightning turns the houses to marble, then they break

local function olympus(tools: Tools): Element
	local GOLD, STONE = rgb(255, 205, 70), rgb(236, 232, 222)
	local nextBolt = 0
	local own = base(tools, {
		sky = rgb(62, 74, 142),
		dust = rgb(236, 226, 196),
		wall = STONE,
		wallMaterial = Enum.Material.Marble,
		window = rgb(196, 156, 70),
		road = rgb(214, 210, 204),
		roadMaterial = Enum.Material.Marble,
		drops = {
			from = rgb(255, 244, 190),
			to = GOLD,
			texture = Kit.SPARKLE,
			rate = 90,
			speed = 12,
			size = 1.1,
		},
		wet = rgb(255, 200, 90),
	})
	local function strike(scene: Scene, at: Vector3, width: number)
		local from = at + V(scene.random:NextNumber(-16, 16), 130, 20)
		Bolt.draw(BASE * from, BASE * at, {
			width = width,
			color = GOLD,
			seconds = 0.42,
			branches = 3,
			halo = true,
			pieces = 12,
		})
	end
	local wreck, step = own.wreck, own.step
	own.wreck = function(scene, block)
		local top = block.foot + V(0, block.height, 0)
		strike(scene, top, 2.4)
		wreck(scene, block)
		Kit.wave(scene.stage, top, GOLD, 50, 0.4)
		-- A column stays where the house was.
		local tall = scene.random:NextNumber(12, 26)
		local foot = CFrame.new(block.foot + V(-block.side * 5, tall / 2, 0))
			* CFrame.Angles(0, 0, scene.random:NextNumber(-0.12, 0.12))
		tools.grow(scene, V(5, tall, 5), foot, STONE, Enum.Material.Marble)
	end
	own.step = function(scene)
		step(scene)
		if scene.time > nextBolt then
			local random = scene.random
			nextBolt = scene.time + random:NextNumber(0.12, 0.3)
			local x = random:NextNumber(5, 60) * (if random:NextNumber() < 0.5 then -1 else 1)
			strike(scene, V(x, GROUND, scene.runner + random:NextNumber(-20, 60)), 0.8)
		end
	end
	own.final = function(scene)
		for i = 1, 14 do
			local angle = i / 14 * TAU
			scene.later(i * 0.025, function()
				local at = V(math.cos(angle) * 26, GROUND, scene.runner + 16 + math.sin(angle) * 26)
				strike(scene, at, 1.8)
			end)
		end
		Score.play("thunder")
		Score.play("bell")
	end
	return own
end

---------------------------------------------------------------------------
-- A siege: volleys of burning arrows, then boulders

local function medieval(tools: Tools): Element
	local FLAME = rgb(255, 140, 40)
	local own = base(tools, {
		sky = rgb(52, 24, 30),
		dust = rgb(120, 108, 104),
		wall = rgb(104, 96, 98),
		wallMaterial = Enum.Material.Cobblestone,
		window = rgb(255, 130, 40),
		road = rgb(92, 86, 84),
		roadMaterial = Enum.Material.Cobblestone,
		drops = {
			from = rgb(255, 210, 110),
			to = rgb(255, 60, 10),
			texture = Kit.SPARKLE,
			rate = 100,
			speed = 14,
			size = 0.9,
		},
	})
	local nextVolley = 0
	local function arrow(scene: Scene, to: Vector3)
		local random = scene.random
		local from = to + V(random:NextNumber(-26, 26), 70, -80)
		missile(scene, V(0.6, 0.6, 9), FLAME, nil, from, to, 0.32, function()
			local stuck = CFrame.lookAt(to, to + (to - from)) * CFrame.new(0, 0, 3)
			tools.grow(scene, V(0.4, 0.4, 8), stuck, rgb(120, 80, 46), Enum.Material.Wood)
		end)
	end
	local wreck, step = own.wreck, own.step
	own.wreck = function(scene, block)
		local at = middleOf(block)
		local from = at + V(-block.side * 40, 60, -110)
		local stone = Vector3.one * 15
		missile(scene, stone, rgb(86, 78, 78), Enum.Material.Slate, from, at, 0.3, function()
			wreck(scene, block)
			Kit.wave(scene.stage, at, FLAME, 44, 0.4)
			Kit.burst(scene.stage, at, math.round(12 * scene.thrift), 55, function(i)
				if i % 2 == 0 then
					return V(2.4, 2, 2.2), rgb(86, 78, 78), Enum.Material.Slate
				end
				return V(0.4, 0.4, 2.4), FLAME, nil
			end)
			Score.play("clank", 0.5, 0.6)
		end)
	end
	own.step = function(scene)
		step(scene)
		if scene.time > nextVolley then
			local random = scene.random
			nextVolley = scene.time + 0.16
			for _ = 1, if scene.thrift < 1 then 1 else 2 do
				local x = random:NextNumber(-30, 30)
				arrow(scene, V(x, GROUND + 2, scene.runner + random:NextNumber(10, 70)))
			end
		end
	end
	own.final = function(scene)
		for i = 1, 26 do
			scene.later(i * 0.016, function()
				local x = scene.random:NextNumber(-46, 46)
				arrow(scene, V(x, GROUND + 2, scene.random:NextNumber(8, 60)))
			end)
		end
		Score.play("whip")
		Score.play("hit")
	end
	return own
end

---------------------------------------------------------------------------
-- The shadows swallow the houses: black pools open, and everything sinks or is pulled in

local function shadow(tools: Tools): Element
	local GLOW, INK = rgb(190, 80, 255), rgb(16, 8, 28)
	local own = base(tools, {
		sky = rgb(26, 8, 52),
		dust = rgb(86, 44, 140),
		wall = INK,
		window = rgb(120, 30, 210),
		road = rgb(20, 12, 34),
		roadMaterial = Enum.Material.Basalt,
		drops = {
			from = GLOW,
			to = rgb(70, 0, 170),
			texture = Kit.SMOKE,
			rate = 26,
			speed = 9,
			size = 9,
		},
		wet = rgb(150, 60, 255),
	})
	local function pool(scene: Scene, at: Vector3, wide: number)
		for i, color in { GLOW, BLACK } do
			local size = wide * (1.12 - i * 0.1)
			local part = Kit.part(scene.city.folder, V(0.2, 0.2, 0.2), color)
			part.Shape = Enum.PartType.Cylinder
			if i == 2 then
				part.Material, part.Color = SMOOTH, BLACK
			end
			part.CFrame = BASE
				* CFrame.new(at + V(0, 0.1 + i * 0.12, 0))
				* CFrame.Angles(0, 0, math.pi / 2)
			local info = TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
			TweenService:Create(part, info, { Size = V(0.24, size, size) }):Play()
		end
	end
	own.wreck = function(scene, block)
		recolor({ wall = INK, window = rgb(120, 30, 210) } :: any, block)
		pool(scene, V(block.foot.X, GROUND, block.foot.Z), 34)
		local random = scene.random
		for i, chunk in block.chunks do
			local lean = V(random:NextNumber(-0.7, 0.7), random:NextNumber(-1, 1), block.side * 0.5)
			local seconds = 0.8 + i * 0.12
			scene.city.launch(chunk, City.sinking(chunk, GROUND - 16, lean, seconds), i * 0.03)
		end
		-- Fingers reach out of the pool.
		for i = 1, 4 do
			local angle = i / 4 * TAU + random:NextNumber()
			local foot = CFrame.new(block.foot + V(math.cos(angle) * 14, 0, math.sin(angle) * 14))
				* CFrame.Angles(0, -angle, 0.5)
			local tall = random:NextNumber(16, 30)
			tools.grow(scene, V(2.8, tall, 2.8), foot * CFrame.new(0, tall / 2, 0), INK, SMOOTH)
			local tip = foot
				* CFrame.new(0, tall, 0)
				* CFrame.Angles(0, 0, 0.8)
				* CFrame.new(0, 5, 0)
			tools.grow(scene, V(1.6, 11, 1.6), tip, Kit.dim(GLOW), NEON)
		end
		scene.puff(middleOf(block), 22, 6)
		Score.play("suck", 0.4)
	end
	own.scorch = function(scene, at, ahead)
		scene.puff(at + V(0, 2, 0), 11, 1)
		if scene.random:NextNumber() < 0.16 then
			pool(scene, V(at.X, GROUND, at.Z) + ahead * 4, scene.random:NextNumber(6, 12))
		end
	end
	own.final = function(scene)
		pool(scene, V(0, GROUND, 34), 90)
		for i = 1, 14 do
			local angle = i / 14 * TAU
			local foot = CFrame.new(math.cos(angle) * 42, GROUND, 34 + math.sin(angle) * 36)
				* CFrame.Angles(0, -angle, 0.35)
			tools.grow(scene, V(3.4, 44, 3.4), foot * CFrame.new(0, 20, 0), INK, SMOOTH)
		end
		Score.play("suck")
		Score.play("slam", 0.9, 0.6)
	end
	return own
end

---------------------------------------------------------------------------
-- The last day of the dinosaurs: burning rocks fall slanting onto the houses

local function dino(tools: Tools): Element
	local HOT, ROCK = rgb(255, 130, 40), rgb(70, 52, 46)
	local nextRock = 0
	local own = base(tools, {
		sky = rgb(74, 32, 16),
		dust = rgb(130, 100, 78),
		wall = rgb(66, 48, 40),
		wallMaterial = Enum.Material.Slate,
		window = rgb(255, 110, 30),
		road = rgb(74, 58, 44),
		roadMaterial = Enum.Material.Ground,
		drops = {
			from = rgb(255, 200, 100),
			to = rgb(255, 60, 0),
			texture = Kit.SPARKLE,
			rate = 100,
			speed = 20,
			size = 1,
		},
	})
	local function meteor(scene: Scene, to: Vector3, size: number, land: () -> ())
		local from = to + V(-64, 110, 46)
		local part =
			missile(scene, Vector3.one * size, HOT, Enum.Material.CrackedLava, from, to, 0.42, land)
		Kit.emitter(part, {
			Texture = Kit.FIRE,
			Color = ColorSequence.new(rgb(255, 240, 180), rgb(255, 70, 0)),
			Rate = 60 * scene.thrift,
			Lifetime = NumberRange.new(0.25, 0.5),
			Speed = NumberRange.new(2, 8),
			Rotation = NumberRange.new(0, 360),
			Size = NumberSequence.new(size * 1.1, 0),
		})
	end
	local wreck, step = own.wreck, own.step
	own.wreck = function(scene, block)
		local at = middleOf(block)
		meteor(scene, at, 12, function()
			wreck(scene, block)
			Kit.wave(scene.stage, at, HOT, 56, 0.45)
			Kit.burst(scene.stage, at, math.round(14 * scene.thrift), 60, function(i)
				return V(1.8, 1.6, 2),
					if i % 2 == 0 then HOT else ROCK,
					if i % 2 == 0 then nil else Enum.Material.Slate
			end)
			Score.play("hit", 0.7, 0.8)
		end)
	end
	own.step = function(scene)
		step(scene)
		if scene.time > nextRock then
			local random = scene.random
			nextRock = scene.time + random:NextNumber(0.25, 0.5)
			local x = random:NextNumber(14, 54) * (if random:NextNumber() < 0.5 then -1 else 1)
			local at = V(x, GROUND, scene.runner + random:NextNumber(10, 80))
			meteor(scene, at, random:NextNumber(4, 7), function()
				scene.puff(at + V(0, 2, 0), 13, 3)
				tools.grow(scene, V(9, 0.4, 9), CFrame.new(at + V(0, 0.2, 0)), HOT, NEON)
			end)
		end
	end
	own.final = function(scene)
		for i = 1, 10 do
			scene.later(i * 0.05, function()
				local at = V((i - 5.5) * 13, GROUND, scene.random:NextNumber(16, 56))
				meteor(scene, at, 9, function()
					scene.puff(at + V(0, 4, 0), 24, 5)
				end)
			end)
		end
		Score.play("lava")
		Score.play("roar", 1, 0.7)
	end
	return own
end

-- By planet id.
Havoc.MAKE = {
	jungle = jungle,
	horror = horror,
	olympus = olympus,
	medieval = medieval,
	shadow = shadow,
	dino = dino,
} :: { [string]: (tools: Tools) -> Element }

return Havoc
