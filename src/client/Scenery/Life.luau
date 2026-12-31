--!strict
-- Everything of the scenery that moves: lanterns and baskets swing, plants bend in the wind, water
-- falls, and small animals fly around the player. Only what is close to the camera is moved.

local Workspace = game:GetService("Workspace")

local Themes = require(script.Parent.Themes)

type Theme = Themes.Theme
type Swing = { hook: CFrame, parts: { BasePart }, rest: { CFrame }, amount: number, seed: number }
type Plant = { foot: CFrame, part: BasePart, middle: Vector3, seed: number }
type Drop = { part: BasePart, x: number, z: number, speed: number, at: number }
type Fall = { foot: CFrame, height: number, drops: { Drop } }
type Flyer = {
	body: BasePart,
	wings: { BasePart },
	position: Vector3,
	velocity: Vector3,
	goal: Vector3,
	nextGoal: number,
	seed: number,
	size: number,
}
export type Life = {
	swings: { Swing },
	plants: { Plant },
	falls: { Fall },
	flyers: { Flyer },
	near: { Plant }, -- those that move right now
	nearSwings: { Swing },
	nextNear: number,
	theme: Theme,
	ground: number, -- height of the plateau
}

local PLANT_DISTANCE, SWING_DISTANCE, FALL_DISTANCE = 55, 150, 230
local MOST_PLANTS = 60
local NEAR_INTERVAL = 0.4
local FLYERS = 12
local FLY_NEAR, FLY_FAR = 14, 62 -- studs from the camera
local FLY_LOST = 120
local DROPS = 11

local Life = {}

function Life.new(theme: Theme, ground: number): Life
	return {
		swings = {},
		plants = {},
		falls = {},
		flyers = {},
		near = {},
		nearSwings = {},
		nextNear = 0,
		theme = theme,
		ground = ground,
	}
end

function Life.swing(life: Life, hook: CFrame, parts: { BasePart }, amount: number)
	local rest = {}
	for i, part in parts do
		rest[i] = hook:ToObjectSpace(part.CFrame)
	end
	table.insert(life.swings, {
		hook = hook,
		parts = parts,
		rest = rest,
		amount = amount,
		seed = hook.X * 0.7 + hook.Z,
	})
end

function Life.sway(life: Life, foot: CFrame, part: BasePart, middle: Vector3)
	table.insert(
		life.plants,
		{ foot = foot, part = part, middle = middle, seed = foot.X * 0.13 + foot.Z * 0.09 }
	)
end

local function newPart(
	parent: Instance,
	size: Vector3,
	color: Color3,
	material: Enum.Material?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
	part.CastShadow = false
	part.Material = material or Enum.Material.SmoothPlastic
	part.Color = color
	part.Size = size
	part.Parent = parent
	return part
end

-- Bright pieces that race down in front of the water, and spray where it lands.
function Life.fall(life: Life, foot: CFrame, height: number, theme: Theme, parent: Instance)
	local drops: { Drop } = {}
	for i = 1, DROPS do
		local size = Vector3.new(0.5 + i % 3 * 0.35, 3 + i % 4 * 1.4, 0.5)
		local color = theme.water[if i % 3 == 0 then 1 else 3]
		local part = newPart(parent, size, color, if theme.shines then Enum.Material.Neon else nil)
		part.Transparency = if theme.shines then 0.25 else 0.15
		table.insert(drops, {
			part = part,
			x = (i / (DROPS + 1) - 0.5) * 8,
			z = -0.75 - i % 2 * 0.2,
			speed = 26 + i % 4 * 5,
			at = i * 7.3 % height,
		})
	end
	table.insert(life.falls, { foot = foot, height = height, drops = drops })

	local spray = newPart(parent, Vector3.new(8, 0.4, 3), theme.water[3])
	spray.Transparency = 1
	spray.CFrame = foot * CFrame.new(0, 0.6, -1.5)
	local foam = Instance.new("ParticleEmitter")
	foam.Texture = "rbxasset://textures/particles/smoke_main.dds"
	foam.Color = ColorSequence.new(theme.water[3])
	foam.LightEmission = if theme.shines then 0.7 else 0.25
	foam.LightInfluence = if theme.shines then 0 else 0.7
	foam.Rate = 10
	foam.Lifetime = NumberRange.new(0.9, 1.7)
	foam.Speed = NumberRange.new(2, 5)
	foam.SpreadAngle = Vector2.new(35, 35)
	foam.Acceleration = Vector3.new(0, -2, 0)
	foam.Rotation = NumberRange.new(0, 360)
	foam.Size = NumberSequence.new(1.6, 4.6)
	foam.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.2, 0.62),
		NumberSequenceKeypoint.new(1, 1),
	})
	foam.Parent = spray
	if theme.shines then
		local light = Instance.new("PointLight")
		light.Color = theme.water[2]
		light.Range = 34
		light.Brightness = 1.6
		light.Parent = spray
	end
end

-- Butterflies, bats, doves: a body and two wings with coloured tips.
function Life.addFlyers(life: Life, parent: Instance, share: number)
	local look = life.theme.flyer
	local glow = if look.glows then Enum.Material.Neon else nil
	for i = 1, math.ceil(FLYERS * share) do
		local size = look.size * (0.8 + i % 4 * 0.14)
		local body = newPart(parent, Vector3.new(0.24, 0.24, 1) * size, look.body)
		local wings: { BasePart } = {}
		for k = 1, 4 do -- left, right, left tip, right tip
			local tip = k > 2
			table.insert(
				wings,
				newPart(
					parent,
					(if tip then Vector3.new(0.5, 0.07, 0.6) else Vector3.new(0.85, 0.08, 0.95))
						* size,
					if tip then look.tip else look.wing,
					glow
				)
			)
		end
		table.insert(life.flyers, {
			body = body,
			wings = wings,
			position = Vector3.new(0, -1000, 0),
			velocity = Vector3.zero,
			goal = Vector3.zero,
			nextGoal = 0,
			seed = i * 1.7,
			size = size,
		})
	end
end

local function flyGoal(life: Life, camera: CFrame, far: number): Vector3
	-- Mostly in front of the camera, where they are seen.
	local look = math.atan2(-camera.LookVector.X, -camera.LookVector.Z)
	local angle = look + (math.random() - 0.5) * 2.6
	local spot = camera.Position + CFrame.Angles(0, angle, 0) * Vector3.new(0, 0, -far)
	local low = math.max(life.ground + 3, camera.Y - 9)
	return Vector3.new(spot.X, low + math.random() * 14, spot.Z)
end

local function fly(
	life: Life,
	camera: CFrame,
	time: number,
	dt: number,
	parts: { BasePart },
	frames: { CFrame }
)
	local beat = life.theme.flyer.beat
	for _, flyer in life.flyers do
		if (flyer.position - camera.Position).Magnitude > FLY_LOST then
			flyer.position = flyGoal(life, camera, FLY_FAR + 20)
			flyer.nextGoal = 0
		end
		if time >= flyer.nextGoal or (flyer.goal - flyer.position).Magnitude < 4 then
			flyer.goal = flyGoal(life, camera, FLY_NEAR + math.random() * (FLY_FAR - FLY_NEAR))
			flyer.nextGoal = time + 2.5 + math.random() * 4
		end
		local wanted = (flyer.goal - flyer.position).Unit * (8 + flyer.size * 3)
		flyer.velocity = flyer.velocity:Lerp(wanted, 1 - math.exp(-1.6 * dt))
		flyer.position += flyer.velocity * dt
		local phase = time * beat + flyer.seed
		local flutter =
			Vector3.new(0, math.sin(phase * 0.5) * 0.35 + math.sin(time * 2.3 + flyer.seed), 0)
		local at = flyer.position + flutter
		local ahead = flyer.velocity + Vector3.new(0.01, 0, 0)
		local frame = CFrame.lookAt(at, at + ahead * Vector3.new(1, 0.6, 1))
		-- Beats a few times, then glides.
		local power = 0.45 + 0.55 * math.clamp(math.sin(time * 1.3 + flyer.seed) * 2 + 1, 0, 1)
		local lift = 0.2 + math.sin(phase) * 0.95 * power
		local late = math.sin(phase - 0.9) * 0.6 * power
		table.insert(parts, flyer.body)
		table.insert(frames, frame)
		for side = -1, 1, 2 do
			local shoulder = frame
				* CFrame.new(side * 0.1 * flyer.size, 0, 0)
				* CFrame.Angles(0, 0, side * lift)
			local elbow = shoulder
				* CFrame.new(side * 0.85 * flyer.size, 0, 0.12 * flyer.size)
				* CFrame.Angles(0, 0, side * late)
			local first = if side < 0 then 1 else 2
			table.insert(parts, flyer.wings[first])
			table.insert(frames, shoulder * CFrame.new(side * 0.43 * flyer.size, 0, 0))
			table.insert(parts, flyer.wings[first + 2])
			table.insert(frames, elbow * CFrame.new(side * 0.24 * flyer.size, 0, 0))
		end
	end
end

local function choose(life: Life, eye: Vector3)
	table.clear(life.near)
	table.clear(life.nearSwings)
	for _, plant in life.plants do
		if #life.near < MOST_PLANTS and (plant.foot.Position - eye).Magnitude < PLANT_DISTANCE then
			table.insert(life.near, plant)
		end
	end
	for _, swing in life.swings do
		if (swing.hook.Position - eye).Magnitude < SWING_DISTANCE then
			table.insert(life.nearSwings, swing)
		end
	end
end

-- Every frame.
function Life.update(life: Life, camera: CFrame, time: number, dt: number)
	local parts: { BasePart }, frames: { CFrame } = {}, {}
	local eye = camera.Position
	if time >= life.nextNear then
		life.nextNear = time + NEAR_INTERVAL
		choose(life, eye)
	end
	-- Gusts run over the ground like waves.
	for _, plant in life.near do
		local gust = 0.55 + 0.45 * math.sin(time * 0.7 + plant.seed)
		local bend = CFrame.Angles(
			math.sin(time * 2.1 + plant.seed * 5) * 0.1 * gust,
			0,
			math.sin(time * 1.6 + plant.seed * 3) * 0.13 * gust
		)
		table.insert(parts, plant.part)
		table.insert(frames, plant.foot * bend * CFrame.new(plant.middle))
	end
	for _, swing in life.nearSwings do
		local turned = swing.hook
			* CFrame.Angles(
				math.sin(time * 1.7 + swing.seed) * swing.amount,
				0,
				math.sin(time * 1.3 + swing.seed * 2) * swing.amount * 1.2
			)
		for i, part in swing.parts do
			table.insert(parts, part)
			table.insert(frames, turned * swing.rest[i])
		end
	end
	for _, fall in life.falls do
		if (fall.foot.Position - eye).Magnitude < FALL_DISTANCE then
			for _, drop in fall.drops do
				drop.at = (drop.at + drop.speed * dt) % fall.height
				table.insert(parts, drop.part)
				table.insert(frames, fall.foot * CFrame.new(drop.x, fall.height - drop.at, drop.z))
			end
		end
	end
	fly(life, camera, time, dt, parts, frames)
	if #parts > 0 then
		Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return table.freeze(Life)
