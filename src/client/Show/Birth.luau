--!strict
-- Between space and the city: the stars of both parents circle around each other, crash, and a new
-- star is born from them. The shape of the creature appears inside it, the star collapses, bursts,
-- and what is left races as a comet towards a planet full of city lights.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local UserInputService = game:GetService("UserInputService")

local Types = require(Shared.Types)

local Bolt = require(script.Parent.Parent.Bolt)
local Cosmos = require(script.Parent.Cosmos)
local Director = require(script.Parent.Director)
local Fx = require(script.Parent.Fx)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Paint = require(script.Parent.Paint)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)

local V = Vector3.new
local ZERO = Vector3.zero
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local smooth = Kit.smooth

-- Shares of the scene.
local CRASH, SHAPE, HUSH, NOVA, FLIGHT = 0.24, 0.5, 0.71, 0.755, 0.83
local RADIUS = 19
local WORLD, WORLD_SIZE = V(0, -46, 600), 250 -- the planet with the city
local SECONDS = { 7, 7, 7, 7, 7.5, 8.5, 9.5, 10.5, 11.5 }

-- Rings of light lock the star in on these planets, spikes grow out of it on the others.
local CAGED: { [string]: true } = { electro = true, desert = true, olympus = true }
type Spike = {
	color: Color3?, -- else the one of the planet
	to: Color3,
	wide: number, -- of its length
	thin: number,
	material: Enum.Material,
}
local SPIKES: { [string]: Spike } = {
	ice = { to = WHITE, wide = 0.2, thin = 0.2, material = Enum.Material.Ice },
	jungle = {
		color = Color3.fromRGB(88, 60, 34),
		to = Color3.fromRGB(70, 170, 50),
		wide = 0.16,
		thin = 0.16,
		material = Enum.Material.Wood,
	},
	medieval = {
		color = Color3.fromRGB(150, 158, 172),
		to = Color3.fromRGB(236, 240, 248),
		wide = 0.2,
		thin = 0.05,
		material = Enum.Material.Metal,
	},
	shadow = {
		color = Color3.fromRGB(14, 6, 26),
		to = Color3.fromRGB(70, 30, 120),
		wide = 0.13,
		thin = 0.13,
		material = Enum.Material.Basalt,
	},
	-- Claws, dark at the root and glowing like embers at the tip.
	horror = {
		color = Color3.fromRGB(34, 28, 34),
		to = Color3.fromRGB(255, 128, 28),
		wide = 0.22,
		thin = 0.1,
		material = Enum.Material.Slate,
	},
	dino = {
		color = Color3.fromRGB(190, 170, 130),
		to = Color3.fromRGB(246, 236, 210),
		wide = 0.24,
		thin = 0.18,
		material = Enum.Material.SmoothPlastic,
	},
}

local Birth = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- What circles around the new star.
local DEBRIS: { [string]: { material: Enum.Material, color: Color3, hot: Enum.Material } } = {
	magma = {
		material = Enum.Material.Slate,
		color = Color3.fromRGB(74, 46, 40),
		hot = Enum.Material.CrackedLava,
	},
	electro = {
		material = Enum.Material.Metal,
		color = Color3.fromRGB(48, 54, 92),
		hot = Enum.Material.Neon,
	},
	ice = {
		material = Enum.Material.Ice,
		color = Color3.fromRGB(150, 205, 240),
		hot = Enum.Material.Glass,
	},
	desert = {
		material = Enum.Material.Sandstone,
		color = Color3.fromRGB(190, 134, 70),
		hot = Enum.Material.Neon,
	},
	jungle = {
		material = Enum.Material.Wood,
		color = Color3.fromRGB(104, 70, 40),
		hot = Enum.Material.Grass,
	},
	horror = {
		material = Enum.Material.SmoothPlastic,
		color = Color3.fromRGB(232, 108, 24),
		hot = Enum.Material.Neon,
	},
	olympus = {
		material = Enum.Material.Marble,
		color = Color3.fromRGB(238, 234, 224),
		hot = Enum.Material.Neon,
	},
	medieval = {
		material = Enum.Material.Cobblestone,
		color = Color3.fromRGB(128, 126, 136),
		hot = Enum.Material.CrackedLava,
	},
	shadow = {
		material = Enum.Material.Basalt,
		color = Color3.fromRGB(34, 20, 54),
		hot = Enum.Material.Neon,
	},
	dino = {
		material = Enum.Material.Slate,
		color = Color3.fromRGB(222, 206, 170),
		hot = Enum.Material.CrackedLava,
	},
}
local SHAPES = { Enum.PartType.Wedge, Enum.PartType.CornerWedge, Enum.PartType.Block }

function Birth.act(stage: Kit.Stage, def: Types.CreatureDef, rank: number): Kit.Act
	local realm = Realm.of(def.planet)
	local seconds = SECONDS[rank]
	local random = Random.new()
	local thrift = if UserInputService.TouchEnabled then 0.5 else 1
	local kind = if DEBRIS[def.planet] then def.planet else "electro"
	local debris = DEBRIS[kind]

	local twins: { BasePart } = {}
	local star: BasePart
	local veil: BasePart
	local corona: { ParticleEmitter } = {}
	local discs: { Paint.Disc } = {}
	local halo: Paint.Disc
	local rays: Paint.Disc
	local shocks: { Paint.Disc } = {}
	local cage: { Paint.Disc } = {}
	local swarm: Cosmos.Swarm
	local flares: { Beam } = {}
	local flareHub: Part
	local spikes: Kit.Rig?
	local model: Model
	local limbs: any
	local shade: Highlight
	local bricks: () -> boolean
	local bricked = false
	local scale = 1
	local comet: Part
	local world: BasePart
	local air: Paint.Disc
	local nextBolt = 0

	local function clearAt(from: number, to: number, share: number): number
		return 1 - smooth(from, to, share)
	end

	return Director.act(stage, {
		seconds = seconds,
		bed = "space",
		begin = function()
			stage.sky = realm.sky:Lerp(BLACK, 0.9)
			stage.glow = 0.7
			local folder = stage.folder
			for index, theme in stage.themes do
				local ball = Paint.ball(folder, Paint.star(theme.planet), theme.glow)
				ball.Size = Vector3.one * 15
				twins[index] = ball
				local a, b = Instance.new("Attachment"), Instance.new("Attachment")
				a.Position, b.Position = V(0, 6, 0), V(0, -6, 0)
				a.Parent, b.Parent = ball, ball
				local trail = Instance.new("Trail")
				trail.Attachment0, trail.Attachment1 = a, b
				trail.Color = ColorSequence.new(theme.glow, theme.accent)
				trail.LightEmission, trail.LightInfluence = 1, 0
				trail.FaceCamera = true
				trail.Lifetime = 0.8
				trail.Transparency = NumberSequence.new(0.35, 1)
				trail.WidthScale = NumberSequence.new(1, 0.1)
				trail.Parent = ball
				Fx.film(ball, Fx.JET, {
					Color = ColorSequence.new(theme.glow:Lerp(WHITE, 0.35), theme.glow),
					Rate = 50 * thrift,
					Lifetime = NumberRange.new(0.35, 0.7),
					Speed = NumberRange.new(2, 7),
					SpreadAngle = Vector2.new(180, 180),
					Rotation = NumberRange.new(0, 360),
					Size = NumberSequence.new(9, 3),
					Transparency = NumberSequence.new(0.35, 1),
				})
			end

			star = Paint.ball(folder, Paint.star(kind), realm.glow)
			star.Size = Vector3.one * 0.1
			-- The same picture as a shell of light, turning the other way.
			veil = Paint.ball(folder, Paint.star(kind), realm.glow)
			veil.Material = Enum.Material.ForceField
			veil.Size = Vector3.one * 0.1
			local hot = ColorSequence.new({
				ColorSequenceKeypoint.new(0, realm.pale),
				ColorSequenceKeypoint.new(0.4, realm.glow),
				ColorSequenceKeypoint.new(1, realm.hot),
			})
			corona[1] = Fx.film(veil, Fx.JET, {
				Enabled = false,
				Color = hot,
				Shape = Enum.ParticleEmitterShape.Sphere,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward,
				LockedToPart = true,
				Rate = 130 * thrift,
				Lifetime = NumberRange.new(0.5, 1),
				Speed = NumberRange.new(3, 11),
				Rotation = NumberRange.new(0, 360),
				RotSpeed = NumberRange.new(-60, 60),
				Size = Fx.keys({ { 0, 4 }, { 0.4, 8 }, { 1, 3 } }),
				Transparency = Fx.keys({ { 0, 1 }, { 0.25, 0.45 }, { 1, 1 } }),
				ZOffset = -6,
			})
			corona[2] = Kit.emitter(veil, {
				Enabled = false,
				Texture = Kit.SPARKLE,
				Color = hot,
				Shape = Enum.ParticleEmitterShape.Sphere,
				ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
				Rate = 70 * thrift,
				Lifetime = NumberRange.new(0.8, 1.8),
				Speed = NumberRange.new(8, 30),
				Drag = 0.8,
				Size = NumberSequence.new(1.3, 0),
			})
			for index = 1, 2 do
				discs[index] = Paint.disc(
					folder,
					"swirl",
					if index == 1 then realm.glow else realm.hot:Lerp(realm.glow, 0.3),
					1.7
				)
			end
			halo = Paint.disc(folder, "glow", realm.glow, 1.8, true)
			rays = Paint.disc(folder, "rays", realm.pale:Lerp(realm.glow, 0.5), 1.8, true)
			for index = 1, 4 do
				shocks[index] =
					Paint.disc(folder, "ring", if index % 2 == 0 then realm.pale else realm.glow, 3)
			end
			if CAGED[kind] then
				for index = 1, 3 do
					cage[index] = Paint.disc(
						folder,
						"ring",
						if index == 2 then realm.hot else realm.glow,
						2.4
					)
				end
			end
			local spike = SPIKES[kind]
			if spike then
				-- Crystals, thorns, swords or bones grow out of its surface.
				local rig = Kit.rig(folder)
				for _, out in Cosmos.spread(math.round(46 * thrift)) do
					local long = random:NextNumber(5, 15)
					local place = CFrame.lookAt(out * (RADIUS * 0.8 + long / 2), out * RADIUS * 3)
						* CFrame.Angles(0, 0, random:NextNumber(0, TAU))
					local tint = (spike.color or realm.hot):Lerp(
						spike.to,
						random:NextNumber(0.4, 0.95)
					)
					local size = V(long * spike.wide, long * spike.thin, long)
					Kit.solid(rig, size, place, tint, spike.material)
				end
				Kit.fade(rig, 1)
				spikes = rig
			end

			swarm = Cosmos.swarm(folder, math.round(90 * thrift), function(index)
				local size = random:NextNumber(0.8, 3.4)
				if index % 9 == 0 then
					size *= 2.1
				end
				local part = Kit.part(
					folder,
					V(size, size * random:NextNumber(0.6, 1.1), size * random:NextNumber(0.7, 1.3)),
					realm.glow
				)
				part.Shape = SHAPES[index % #SHAPES + 1]
				if index % 5 == 0 then
					part.Material = debris.hot
				else
					part.Material = debris.material
					part.Color = debris.color:Lerp(BLACK, random:NextNumber(0, 0.5))
				end
				return part
			end)

			-- Arcs of fire above the surface.
			flareHub = Kit.part(folder, Vector3.one, BLACK)
			flareHub.Transparency = 1
			for index = 1, 6 do
				local a, b = Instance.new("Attachment"), Instance.new("Attachment")
				local turn = CFrame.Angles(index * 1.3, index * 2.1, 0)
				a.CFrame = turn * CFrame.Angles(0, 0, 0.3) * CFrame.new(RADIUS, 0, 0)
				b.CFrame = turn * CFrame.Angles(0, 0, -0.3) * CFrame.new(RADIUS, 0, 0)
				a.Parent, b.Parent = flareHub, flareHub
				local beam = Instance.new("Beam")
				beam.Attachment0, beam.Attachment1 = a, b
				beam.CurveSize0, beam.CurveSize1 = 16, -16
				beam.Width0, beam.Width1 = 1.6, 1.6
				beam.Segments = 24
				beam.FaceCamera = true
				beam.LightEmission, beam.LightInfluence = 1, 0
				beam.Color = ColorSequence.new(realm.pale, realm.glow)
				beam.Transparency = NumberSequence.new(1)
				beam.Parent = flareHub
				flares[index] = beam
			end

			local sculpts
			model, sculpts, limbs = Kit.creature(folder, def, nil, Kit.RESULT_SIZE)
			scale = Kit.fit(model)
			model:ScaleTo(scale * 0.05)
			bricks = function()
				return Kit.brickUp(sculpts)
			end
			shade = Instance.new("Highlight")
			shade.FillColor = BLACK
			shade.OutlineColor = realm.pale
			shade.FillTransparency, shade.OutlineTransparency = 1, 1
			shade.Parent = model

			comet = Kit.part(folder, Vector3.one * 5, BLACK)
			comet.Transparency = 1
			for index, wide in { 15, 24 } do
				Fx.film(comet, Fx.JET, {
					Enabled = false,
					Name = "Tail",
					Color = if index == 1
						then ColorSequence.new(realm.pale, realm.glow)
						else ColorSequence.new(realm.glow, realm.hot),
					Rate = 130 * thrift,
					Lifetime = NumberRange.new(0.3 * index, 0.55 * index),
					Speed = NumberRange.new(1, 8),
					SpreadAngle = Vector2.new(180, 180),
					Rotation = NumberRange.new(0, 360),
					Size = NumberSequence.new(wide, wide * 0.2),
					Transparency = NumberSequence.new(0.2, 1),
				})
			end
			world = Paint.ball(folder, "planet", Color3.fromRGB(20, 40, 110))
			world.Size = Vector3.one * WORLD_SIZE
			air = Paint.disc(folder, "ring", Color3.fromRGB(80, 150, 255), 1.6)
			Score.rise("riseWild", CRASH * seconds, 0.9)
		end,
		shots = {
			{ at = 0, look = ZERO, far = 170, turn = -0.9, high = 70, lens = 58, roll = -0.16 },
			{ at = CRASH, look = ZERO, far = 74, turn = -0.2, high = 16, lens = 50, ease = "rush" },
			{ at = 0.29, look = ZERO, far = 215, turn = 0.1, high = 50, lens = 66, ease = "brake" },
			{ at = SHAPE, look = ZERO, far = 98, turn = 0.75, high = 26, lens = 56, roll = 0.1 },
			{ at = HUSH, look = ZERO, far = 60, turn = 1.15, high = 3, lens = 48, ease = "soft" },
			{ at = NOVA, look = ZERO, far = 44, turn = 1.2, high = 2, lens = 40, ease = "flow" },
			{ at = 0.79, look = ZERO, far = 270, turn = 0.8, high = 60, lens = 78, ease = "brake" },
			{ at = FLIGHT, look = V(0, 0, 10), far = 190, turn = 0.45, high = 46, lens = 70 },
			{
				at = 0.9,
				look = V(0, -6, 110),
				far = 64,
				turn = 0.3,
				high = 14,
				lens = 74,
				ease = "soft",
			},
			{
				at = 1,
				look = V(0, -34, 440),
				far = 30,
				turn = 0.02,
				high = 5,
				lens = 104,
				roll = 0.7,
				ease = "rush",
			},
		},
		beats = {
			{
				at = CRASH,
				run = function()
					Score.play("nova", 0.9)
					Score.play(realm.voice, 0.9)
					Cosmos.blast(stage, ZERO, realm, 220, 50)
					Kit.flash(stage, realm.pale, 0.4)
					Kit.hit(stage, 2)
					Score.bed("choir")
					Score.rise(realm.rise, (HUSH - CRASH) * seconds)
					for _, twin in twins do
						twin:Destroy()
					end
					for _, emitter in corona do
						emitter.Enabled = true
					end
				end,
			},
			{
				at = 0.36,
				run = function()
					Score.play("beat", 1.4)
					Kit.hit(stage, 0.5)
				end,
			},
			{
				at = 0.44,
				run = function()
					Score.play("beat", 1.6)
					Kit.hit(stage, 0.6)
				end,
			},
			{
				at = SHAPE,
				run = function()
					Score.play("drop", 0.8)
					Kit.hit(stage, 0.9)
				end,
			},
			{
				at = 0.6,
				run = function()
					Score.play("roar", 0.8, 0.75)
					Kit.hit(stage, 1.2)
				end,
			},
			{
				at = HUSH,
				run = function()
					Score.hush(0.1)
					Score.play("suck", 0.7)
				end,
			},
			{
				at = NOVA,
				run = function()
					Score.play("nova")
					Score.play("slam")
					Score.play(realm.sting, 0.8)
					Kit.flash(stage, WHITE, 0.55)
					Kit.hit(stage, 3)
					Kit.speedLines(stage.root, realm.pale)
					Cosmos.blast(stage, ZERO, realm, 420, 90)
					for _, emitter in corona do
						emitter.Enabled = false
					end
					Kit.burst(stage, ZERO, math.round(60 * thrift), 190, function(index)
						local size = Vector3.one * (1 + index % 5)
						if index % 3 == 0 then
							return size * 0.5, realm.glow, nil
						end
						return size, debris.color, debris.material
					end)
				end,
			},
			{
				at = FLIGHT,
				run = function()
					Score.rise("whoosh", (1 - FLIGHT) * seconds)
					for _, item in comet:GetChildren() do
						if item:IsA("ParticleEmitter") then
							item.Enabled = true
						end
					end
				end,
			},
		},
		step = function(share, time)
			local eye = stage.eye or V(0, 0, -50)
			if not bricked then
				bricked = bricks()
			end

			-- Two stars that dance around each other, closer and faster.
			if share < CRASH then
				local near = share / CRASH
				local far = mix(74, 7, near ^ 1.5)
				local angle = 1.5 + near * 4 + near ^ 4 * 13
				for index, twin in twins do
					local turn = angle + index * math.pi
					local at =
						V(math.cos(turn) * far, math.sin(turn) * far * 0.3, math.sin(turn) * far)
					twin.Size = Vector3.one * (15 + near * 5)
					twin.CFrame = BASE * CFrame.new(at) * CFrame.Angles(0.3, time * 3, 0)
				end
				halo.step(Paint.facing(ZERO, eye), 40 + near * 150, 1 - near ^ 3 * 0.7)
				rays.step(Paint.facing(ZERO, eye, time), 30 + near * 160, 1 - near ^ 4 * 0.8)
				stage.tremble = near ^ 3
			end

			-- The new star swells with every beat of its heart.
			local born = Kit.overshoot((share - CRASH) / 0.13)
			local crush = smooth(HUSH, NOVA - 0.004, share)
			local beat = math.max(math.sin(time * mix(4, 11, share)), 0) ^ 6
			local size = if share < CRASH or share >= NOVA
				then 0
				else RADIUS
					* born
					* (1 + beat * 0.07 + smooth(0.3, HUSH, share) * 0.16)
					* (1 - crush * 0.93)
			local lit = size > 0.1
			star.Transparency = if lit then smooth(SHAPE, 0.62, share) * 0.25 else 1
			veil.Transparency = if lit then 0 else 1
			star.Size = Vector3.one * math.max(size * 2, 0.1)
			veil.Size = Vector3.one * math.max(size * 2.16, 0.1)
			star.CFrame = BASE * CFrame.Angles(0.25, time * 0.5, 0.1)
			veil.CFrame = BASE * CFrame.Angles(-0.3, -time * 0.8, 0.4)
			local tilt = CFrame.Angles(0.34, 0, 0.22)
			if share >= CRASH then
				local open = smooth(CRASH, 0.42, share) * (1 - crush)
				local gone = if share >= NOVA then 1 else 0
				for index, disc in discs do
					local spin = tilt * CFrame.Angles(0, time * (if index == 1 then 1.7 else 1), 0)
					disc.step(
						CFrame.new(0, index * 0.4, 0) * spin,
						open * (if index == 1 then 150 else 250),
						math.max(0.12 + (1 - open) * 0.5, gone)
					)
				end
				halo.step(Paint.facing(ZERO, eye), size * 7.5, math.max(0.3, gone))
				if share < NOVA then
					rays.step(Paint.facing(ZERO, eye, time * 0.12), size * (8 + beat * 2), 0.45)
				else
					local out = (share - NOVA) / 0.1
					rays.step(
						Paint.facing(ZERO, eye, time * 0.3),
						120 + 900 * (1 - (1 - math.min(out, 1)) ^ 3),
						math.clamp(out ^ 1.5, 0, 1)
					)
				end
			end
			for index, ring in cage do
				local spin = CFrame.Angles(time * 1.3 + index * 2, time * 0.7 * index, index * 1.1)
				ring.step(
					spin,
					size * (3.2 + index * 0.35),
					if lit then 0.15 + clearAt(0.32, 0.4, share) * 0.85 else 1
				)
			end
			if spikes then
				local long = smooth(0.38, 0.6, share)
				Kit.fade(spikes, if lit and long > 0.02 then 0 else 1)
				spikes.hub.CFrame = star.CFrame
				for index, part in spikes.parts do
					local weld = part:FindFirstChildOfClass("Weld")
					if weld then
						local out = weld.C0.LookVector
						local tall = part.Size.Z
						local at = out * (size * 0.92 + tall * (long * 0.75 - 0.5))
						weld.C0 = CFrame.new(at) * weld.C0.Rotation
						if index % 7 == 0 then
							part.Material = Enum.Material.Neon
						end
					end
				end
			end

			-- Rocks fall into it; when it bursts they are thrown away.
			local reach = if share < CRASH
				then 170
				elseif share < NOVA then 120 - crush * 60
				else 120 + (share - NOVA) * 4200
			swarm.step(time, tilt, reach, if share < NOVA then 0.13 + share * 0.22 else 0)

			flareHub.CFrame = BASE * CFrame.Angles(time * 0.12, time * 0.3, 0)
			for index, beam in flares do
				local wave = math.max(math.sin(time * 1.7 + index * 1.9), 0)
				beam.Transparency = NumberSequence.new(
					if lit and share > 0.32 and crush < 0.1 then 1 - wave * 0.85 else 1
				)
				beam.CurveSize0, beam.CurveSize1 = 8 + wave * 24, -8 - wave * 24
			end
			if
				(kind == "electro" or kind == "olympus")
				and lit
				and share > 0.3
				and time > nextBolt
			then
				nextBolt = time + 0.07
				local out = random:NextUnitVector()
				local to = (out + random:NextUnitVector() * 0.5).Unit * size * 2.6
				Bolt.draw(BASE * (out * size), BASE * to, {
					width = 0.7,
					color = realm.glow,
					seconds = 0.18,
					branches = 3,
					halo = true,
				})
			end

			-- The creature: only a black shape that stirs inside.
			local seen = smooth(SHAPE, 0.6, share)
			local flight = math.clamp((share - FLIGHT) / (1 - FLIGHT), 0, 1)
			local at = V(0, -34, 440) * flight ^ 2.6
			local large = if share < NOVA
				then scale * 1.15 * math.max(seen * (1 - crush * 0.9), 0.05)
				else scale * 0.7 * math.max(smooth(FLIGHT - 0.03, FLIGHT, share), 0.02)
			if share > SHAPE and math.abs(large - model:GetScale()) > 0.004 then
				model:ScaleTo(large)
			end
			shade.FillTransparency = 1 - seen
			shade.OutlineTransparency = 1 - seen
			local roar = smooth(0.59, 0.62, share) * (1 - smooth(0.66, 0.69, share))
			local toEye = math.atan2(-eye.X, -eye.Z)
			model:PivotTo(
				BASE
					* CFrame.new(at)
					* CFrame.Angles(
						if flight > 0 then -0.2 else 0,
						if share < NOVA then toEye + 0.5 - seen * 0.35 else math.pi,
						if flight > 0 then time * 5 else 0
					)
			)
			Gait.move(limbs, {
				phase = time * 3,
				time = time,
				moving = 0.3,
				awake = 1,
				roar = roar,
				floats = true,
				rear = 0.35 + roar * 0.5,
				thrust = if flight > 0 then 1 else 0,
			}, model:GetScale())
			comet.CFrame = BASE * CFrame.new(at)

			-- After the burst.
			for index, shock in shocks do
				local first = if share >= NOVA then NOVA else CRASH
				local since = (share - first) * seconds - (index - 1) * 0.1
				local grown = math.clamp(since / 1.1, 0, 1)
				local place = if index == 1
					then Paint.facing(ZERO, eye)
					else CFrame.Angles(index * 0.9, 0, index * 0.7)
				shock.step(
					place,
					(1 - (1 - grown) ^ 3) * (if first == NOVA then 760 else 330),
					if share < CRASH or since <= 0 then 1 else grown ^ 1.4
				)
			end
			world.CFrame = BASE * CFrame.new(WORLD) * CFrame.Angles(0.5, 2.2 + time * 0.03, 0)
			air.step(Paint.facing(WORLD, eye), WORLD_SIZE * 1.24, 0.35)
			if share >= CRASH then
				stage.tremble = if share < HUSH
					then 0.15 + seen * 0.35
					elseif share < NOVA then crush * 1.2
					else 0.3 + flight * 1.4
			end
		end,
		finish = function()
			Score.play("slam")
			Kit.flash(stage, realm.pale, 0.5)
			Kit.hit(stage, 2)
		end,
	})
end

return Birth
