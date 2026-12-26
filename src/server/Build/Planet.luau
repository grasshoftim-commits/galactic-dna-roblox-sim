--!strict
-- The magma planet: plateau with lava lakes, vents, crystals and rocks, and a live volcano.

local Kit = require(script.Parent.Kit)

local Planet = {}

local BASALT = Color3.fromRGB(98, 76, 78)
local LAVA = Color3.fromRGB(255, 85, 20)
local ROCK = Enum.Material.Basalt
local NEON = Enum.Material.Neon
local FREE_EDGE = 90 -- nothing but floor beyond this Z offset: the landing zone

local function spray(parent: Instance, rate: number, size: number, speed: number)
	Kit.emitter(parent, {
		Name = "Embers",
		Texture = Kit.SPARKLE,
		Rate = rate,
		Lifetime = NumberRange.new(1.5, 3),
		Speed = NumberRange.new(speed * 0.5, speed),
		SpreadAngle = Vector2.new(25, 25),
		EmissionDirection = Enum.NormalId.Top,
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(size, 0),
		Color = ColorSequence.new(Color3.fromRGB(255, 210, 110), Color3.fromRGB(255, 70, 20)),
	})
end

local function smoke(parent: Instance, rate: number, size: number, speed: number, seconds: number)
	Kit.emitter(parent, {
		Name = "Smoke",
		Texture = Kit.SMOKE,
		Rate = rate,
		Lifetime = NumberRange.new(seconds * 0.7, seconds),
		Speed = NumberRange.new(speed * 0.7, speed),
		SpreadAngle = Vector2.new(12, 12),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-20, 20),
		LightInfluence = 0.6,
		Size = NumberSequence.new(size, size * 3.5),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.15, 0.55),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Color = ColorSequence.new(Color3.fromRGB(150, 80, 60), Color3.fromRGB(60, 52, 58)),
	})
end

function Planet.build(parent: Instance, origin: Vector3, radius: number)
	local root = Instance.new("Folder")
	root.Name = "MagmaPlanet"
	root.Parent = parent
	local rng = Random.new(7)

	local function shade(): Color3
		return BASALT:Lerp(Color3.new(0, 0, 0), rng:NextNumber(0, 0.35))
	end
	-- Random spot on the plateau, outside the landing zone and away from earlier spots.
	local taken: { Vector3 } = {}
	local function spot(gap: number): Vector3?
		for _ = 1, 20 do
			local angle = rng:NextNumber(0, math.pi * 2)
			local distance = math.sqrt(rng:NextNumber()) * (radius - 25)
			local offset = Vector3.new(math.cos(angle) * distance, 0, math.sin(angle) * distance)
			local free = offset.Z < FREE_EDGE
			for _, other in taken do
				free = free and (other - offset).Magnitude >= gap
			end
			if free then
				table.insert(taken, offset)
				return origin + offset
			end
		end
		return nil
	end
	local function boulder(at: Vector3, size: number)
		local rock = Kit.part(
			root,
			Vector3.new(size, size * rng:NextNumber(0.7, 1.2), size * rng:NextNumber(0.7, 1.1)),
			CFrame.new(at + Vector3.new(0, size * 0.2, 0))
				* CFrame.Angles(
					rng:NextNumber(-0.5, 0.5),
					rng:NextNumber(0, 6),
					rng:NextNumber(-0.5, 0.5)
				),
			shade(),
			ROCK
		)
		rock.CastShadow = size > 3
	end

	Kit.disc(root, radius, 6, origin - Vector3.new(0, 3, 0), BASALT, ROCK)

	-- Rock rim keeps players on the plateau; a second, higher row gives it depth.
	local segments = 48
	for i = 1, segments do
		for row = 0, 1 do
			local height = rng:NextNumber(22, 40) + row * 16
			Kit.part(
				root,
				Vector3.new(33, height, 14),
				CFrame.new(origin)
					* CFrame.Angles(0, (i + row * 0.5) / segments * math.pi * 2, 0)
					* CFrame.new(0, height / 2 - 1, -(radius - 5 + row * 13))
					* CFrame.Angles(0, rng:NextNumber(-0.15, 0.15), 0),
				shade(),
				ROCK
			)
		end
	end

	-- Lava lakes with a crusty shore.
	for index = 1, 12 do
		local at = spot(30)
		if at then
			local size = rng:NextNumber(6, 13)
			Kit.disc(root, size + 1.4, 0.16, at, Color3.fromRGB(110, 30, 15), ROCK).CanCollide =
				false
			local pool = Kit.disc(root, size, 0.24, at, LAVA, NEON)
			pool.CanCollide = false
			local hot = Kit.disc(root, size * 0.55, 0.3, at, Color3.fromRGB(255, 165, 50), NEON)
			hot.CanCollide = false
			local stones = math.floor(size * 0.9)
			for i = 1, stones do
				local angle = i / stones * math.pi * 2 + rng:NextNumber(-0.2, 0.2)
				local shore = Vector3.new(math.cos(angle), 0, math.sin(angle)) * (size + 0.8)
				boulder(at + shore, rng:NextNumber(1.2, 2.6))
			end
			-- An upright helper: cylinders lie on their side, so their "top" points sideways.
			local source = Kit.part(root, Vector3.new(size, 0.2, size), CFrame.new(at), LAVA)
			source.Transparency = 1
			source.CanCollide = false
			source.CanQuery = false
			spray(source, 7, 0.7, 9)
			if index <= 8 then
				Kit.light(source, LAVA, 26, 2)
			end
		end
	end

	-- Glowing cracks: short chains of thin neon strips.
	for _ = 1, 16 do
		local at = spot(12)
		if at then
			local frame = CFrame.new(at + Vector3.new(0, 0.05, 0))
				* CFrame.Angles(0, rng:NextNumber(0, 6), 0)
			for step = 1, 5 do
				local length = rng:NextNumber(3, 6)
				frame *= CFrame.Angles(0, rng:NextNumber(-0.8, 0.8), 0)
				Kit.neon(
					root,
					Vector3.new(0.9 - step * 0.13, 0.1, length),
					frame * CFrame.new(0, 0, -length / 2),
					LAVA
				)
				frame *= CFrame.new(0, 0, -length)
			end
		end
	end

	-- Smoking vents.
	for _ = 1, 9 do
		local at = spot(22)
		if at then
			for i = 0, 3 do
				Kit.disc(
					root,
					4 - i * 0.8,
					1.2,
					at + Vector3.new(0, 0.6 + i * 1.1, 0),
					shade(),
					ROCK
				)
			end
			local mouth = Kit.part(
				root,
				Vector3.new(2, 0.2, 2),
				CFrame.new(at + Vector3.new(0, 4.6, 0)),
				LAVA,
				NEON
			)
			smoke(mouth, 5, 2.5, 7, 5)
			spray(mouth, 5, 0.5, 14)
		end
	end

	-- Fire crystals.
	local crystals =
		{ Color3.fromRGB(255, 120, 50), Color3.fromRGB(255, 60, 110), Color3.fromRGB(255, 190, 70) }
	for index = 1, 14 do
		local at = spot(16)
		if at then
			local color = crystals[index % #crystals + 1]
			for i = 1, 5 do
				local height = rng:NextNumber(3, 8)
				local shard = Kit.part(
					root,
					Vector3.new(height * 0.22, height, height * 0.22),
					CFrame.new(at)
						* CFrame.Angles(0, i / 5 * math.pi * 2, 0)
						* CFrame.Angles(rng:NextNumber(0.15, 0.55), 0, 0)
						* CFrame.new(0, height * 0.4, 0),
					color,
					NEON
				)
				shard.Transparency = 0.15
				shard.CastShadow = false
			end
			boulder(at, 2.5)
		end
	end

	-- Loose rocks give cover.
	for _ = 1, 30 do
		local at = spot(9)
		if at then
			local size = rng:NextNumber(3.5, 8.5)
			boulder(at, size)
			boulder(at + Vector3.new(size * 0.6, 0, rng:NextNumber(-2, 2)), size * 0.5)
		end
	end

	-- Volcano behind the rim, with lava running down and an erupting crater.
	local volcano = origin + Vector3.new(0, 0, -radius - 75)
	for i = 0, 15 do
		Kit.disc(root, 95 - i * 5, 7, volcano + Vector3.new(0, i * 6.5, 0), shade(), ROCK)
	end
	for _, angle in { 145, 180, 220 } do
		for i = 0, 15 do
			local slope = CFrame.new(volcano)
				* CFrame.Angles(0, math.rad(angle + math.sin(i * 1.3) * 5), 0)
			local edge = 95 - i * 5
			Kit.neon(
				root,
				Vector3.new(4 + (15 - i) * 0.4, 9, 3),
				slope
					* CFrame.new(0, i * 6.5 + 3.5, -(edge - 2))
					* CFrame.Angles(math.atan2(5, 6.5), 0, 0),
				LAVA
			)
		end
	end
	local crater = Kit.disc(root, 17, 3, volcano + Vector3.new(0, 101, 0), LAVA, NEON)
	crater.CastShadow = false
	local mouth =
		Kit.part(root, Vector3.new(24, 1, 24), CFrame.new(volcano + Vector3.new(0, 102, 0)), LAVA)
	mouth.Transparency = 1
	smoke(mouth, 7, 30, 32, 9)
	Kit.emitter(mouth, {
		Name = "Eruption",
		Texture = Kit.FIRE,
		Rate = 26,
		Lifetime = NumberRange.new(1.2, 2.4),
		Speed = NumberRange.new(30, 65),
		Acceleration = Vector3.new(0, -26, 0),
		SpreadAngle = Vector2.new(22, 22),
		EmissionDirection = Enum.NormalId.Top,
		Rotation = NumberRange.new(0, 360),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(14, 3),
		Transparency = NumberSequence.new(0, 1),
		Color = ColorSequence.new(Color3.fromRGB(255, 215, 110), Color3.fromRGB(230, 50, 15)),
	})
end

return Planet
