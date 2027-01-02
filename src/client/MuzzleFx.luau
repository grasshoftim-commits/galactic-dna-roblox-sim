--!strict
-- What happens at the muzzle of a gun when it fires, and the glowing thing that flies along the
-- shot: fire for the phoenix, splinters for the crystal gun, a tiny black hole for the hole gun.
-- Everything sticks to the gun, because players shoot while they run.

local Debris = game:GetService("Debris")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Bolt = require(script.Parent.Bolt)

type Sparks = {
	texture: string,
	count: number,
	size: number,
	speed: number,
	spread: number, -- degrees
	second: Color3?, -- they fade to it
}
export type Look = {
	color: Color3?, -- of the whole shot, else that of the gun
	ball: number?, -- size of the flash
	heart: Color3?, -- inside the flash
	discs: number?, -- waves in front of the muzzle, one after the other
	wave: number?, -- their size
	shut: boolean?, -- the waves close instead of opening
	sparks: Sparks?,
	flying: number?, -- size of the ball that flies to the target
	wait: number?, -- seconds from the flash to the shot
}

local STARS = "rbxasset://textures/particles/sparkles_main.dds"
local FIRE = "rbxasset://textures/particles/fire_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local rgb = Color3.fromRGB

local FLASH_SECONDS = 0.22
local WAVE_SECONDS = 0.26
local WAVE_GAP = 0.05
local FLIGHT_SECONDS = 0.12
local SHRINK_SECONDS = 0.18

local function sparks(
	texture: string,
	count: number,
	size: number,
	speed: number,
	spread: number,
	second: Color3?
): Sparks
	return {
		texture = texture,
		count = count,
		size = size,
		speed = speed,
		spread = spread,
		second = second,
	}
end

-- By gun id.
local LOOKS: { [string]: Look } = {
	spark = { ball = 0.5, sparks = sparks(STARS, 8, 0.5, 14, 35) },
	volt = { ball = 0.6, discs = 1, wave = 1, sparks = sparks(STARS, 12, 0.5, 20, 60) },
	frost = {
		ball = 0.5,
		heart = WHITE,
		sparks = sparks(SMOKE, 10, 1.1, 9, 25, WHITE),
		flying = 0.5,
	},
	plasma = { ball = 0.9, sparks = sparks(SMOKE, 6, 0.9, 7, 30), flying = 0.9 },
	photon = { ball = 0.8, heart = WHITE, discs = 2, wave = 1.4 },
	quantum = { ball = 0.7, discs = 3, wave = 1.6, shut = true, flying = 0.5 },
	sonic = { discs = 5, wave = 2.6 },
	crystal = {
		ball = 0.6,
		sparks = sparks(STARS, 18, 0.7, 22, 40, rgb(190, 120, 255)),
		flying = 0.5,
	},
	twin = {
		ball = 0.9,
		heart = WHITE,
		discs = 2,
		wave = 1.6,
		sparks = sparks(STARS, 16, 0.6, 26, 80),
	},
	phoenix = {
		ball = 0.8,
		sparks = sparks(FIRE, 18, 1.6, 16, 22, rgb(255, 60, 20)),
		flying = 1,
	},
	gravity = { ball = 0.7, heart = BLACK, discs = 4, wave = 2.8, shut = true, flying = 0.7 },
	dragon = {
		ball = 0.9,
		sparks = sparks(FIRE, 24, 2, 20, 26, rgb(255, 230, 80)),
		flying = 1.1,
	},
	sun = {
		ball = 1.3,
		heart = WHITE,
		discs = 2,
		wave = 2.4,
		sparks = sparks(FIRE, 14, 1.4, 12, 60, rgb(255, 110, 20)),
		flying = 1.2,
	},
	hole = {
		color = rgb(160, 60, 255),
		ball = 0.75,
		heart = BLACK,
		discs = 3,
		wave = 1.7,
		shut = true,
		sparks = sparks(STARS, 14, 0.4, 5, 180, rgb(70, 10, 140)),
		flying = 0.6,
		wait = 0.16,
	},
	galaxy = {
		ball = 0.8,
		heart = WHITE,
		discs = 3,
		wave = 2.2,
		sparks = sparks(STARS, 26, 0.8, 14, 90, rgb(255, 120, 220)),
		flying = 0.8,
	},
	bang = {
		ball = 1.8,
		heart = WHITE,
		discs = 4,
		wave = 3.6,
		sparks = sparks(STARS, 36, 1, 30, 180, rgb(255, 195, 70)),
		flying = 1.4,
	},
}

local MuzzleFx = {}

MuzzleFx.LOOKS = LOOKS

local function glowing(shape: Enum.PartType, size: Vector3, color: Color3): Part
	local part = Instance.new("Part")
	part.Name = "MuzzleFx"
	part.Shape = shape
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Massless = true
	part.Material = Enum.Material.Neon
	part.Color = color
	part.Size = size
	return part
end

local function tween(target: Instance, seconds: number, goal: { [string]: any }, delay: number?)
	local out = Enum.EasingDirection.Out
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, out, 0, false, delay or 0)
	TweenService:Create(target, info, goal):Play()
end

-- Colour of everything that belongs to a shot of this gun.
function MuzzleFx.color(gunId: string, own: Color3): Color3
	local look = LOOKS[gunId]
	return Bolt.deep(look and look.color or own)
end

function MuzzleFx.wait(gunId: string): number
	local look = LOOKS[gunId]
	return look and look.wait or 0
end

-- `handle` is the gun, if somebody holds it, `muzzle` the place of its tip. -Z is the direction.
function MuzzleFx.flash(handle: BasePart?, muzzle: CFrame, gunId: string, color: Color3)
	local look = LOOKS[gunId]
	if not look then
		return
	end
	local offset = if handle then handle.CFrame:ToObjectSpace(muzzle) else muzzle
	local function stick(part: Part, at: CFrame, seconds: number)
		part.CFrame = muzzle * at
		if handle then
			local weld = Instance.new("Weld")
			weld.Part0 = handle
			weld.Part1 = part
			weld.C0 = offset * at
			weld.Parent = part
		else
			part.Anchored = true
		end
		part.Parent = Workspace
		Debris:AddItem(part, seconds)
	end

	local hold = look.wait or 0
	if look.ball then
		local size = look.ball
		local at = CFrame.new(0, 0, -size / 2)
		local seconds = hold + FLASH_SECONDS
		-- Grows out of nothing, stays while the shot waits, then shrinks away.
		local function flash(share: number, tint: Color3, clear: number)
			local ball = glowing(Enum.PartType.Ball, Vector3.one * 0.05, tint)
			ball.Transparency = clear
			if tint == BLACK then
				ball.Material = Enum.Material.SmoothPlastic
			end
			stick(ball, at, seconds + 0.1)
			tween(ball, 0.06 + hold * 0.5, { Size = Vector3.one * size * share })
			task.delay(seconds - SHRINK_SECONDS + 0.02, function()
				tween(ball, SHRINK_SECONDS, { Size = Vector3.one * 0.05, Transparency = 1 })
			end)
		end
		if look.heart then
			flash(1.35, color, 0.55)
			flash(0.8, look.heart, 0)
		else
			flash(1, color:Lerp(WHITE, 0.35), 0.1)
		end
	end

	local wave = look.wave or 1.5
	for index = 1, look.discs or 0 do
		local small, big = Vector3.new(0.05, 0.2, 0.2), Vector3.new(0.05, wave, wave)
		if look.shut then
			small, big = big, small
		end
		-- The axis of a cylinder is X, the waves lie across the barrel.
		local at = CFrame.new(0, 0, -0.35 * index)
			* CFrame.Angles(0, math.rad(90), if look.shut then math.rad(20 * index) else 0)
		local wait = (index - 1) * WAVE_GAP
		local disc = glowing(Enum.PartType.Cylinder, small, color)
		disc.Transparency = if look.shut then 0.85 else 0.45
		stick(disc, at, wait + WAVE_SECONDS + 0.1)
		local clear = if look.shut then 0.2 else 1
		tween(disc, WAVE_SECONDS, { Size = big, Transparency = clear }, wait)
	end

	local dust = look.sparks
	local source = glowing(Enum.PartType.Block, Vector3.one * 0.1, color)
	source.Transparency = 1
	stick(source, CFrame.identity, 1.2)
	local light = Instance.new("PointLight")
	light.Color = color
	light.Brightness = 4
	light.Range = 10
	light.Parent = source
	tween(light, hold + 0.25, { Brightness = 0 })
	if dust then
		local emitter = Instance.new("ParticleEmitter")
		emitter.Enabled = false
		emitter.Texture = dust.texture
		emitter.Color = ColorSequence.new(color, dust.second or color)
		emitter.LightEmission = 1
		emitter.EmissionDirection = Enum.NormalId.Front
		emitter.Lifetime = NumberRange.new(0.2, 0.45)
		emitter.Speed = NumberRange.new(dust.speed * 0.5, dust.speed)
		emitter.SpreadAngle = Vector2.one * dust.spread
		emitter.Drag = 3
		emitter.Rotation = NumberRange.new(0, 360)
		emitter.Size = NumberSequence.new(dust.size, 0)
		emitter.Transparency = NumberSequence.new(0.1, 1)
		emitter.Parent = source
		emitter:Emit(dust.count)
	end
end

-- The ball that flies to the target ahead of the fading ray.
function MuzzleFx.fly(from: Vector3, to: Vector3, gunId: string, color: Color3)
	local look = LOOKS[gunId]
	local size = look and look.flying
	if not look or not size then
		return
	end
	local dark = look.heart == BLACK
	local ball = glowing(Enum.PartType.Ball, Vector3.one * size, color:Lerp(WHITE, 0.4))
	if dark then
		ball.Color = BLACK
		ball.Material = Enum.Material.SmoothPlastic
	end
	ball.Anchored = true
	ball.CFrame = CFrame.new(from)
	ball.Parent = Workspace
	local linear = TweenInfo.new(FLIGHT_SECONDS, Enum.EasingStyle.Linear)
	TweenService:Create(ball, linear, { CFrame = CFrame.new(to) }):Play()
	tween(ball, 0.15, { Size = Vector3.one * 0.1, Transparency = 1 }, FLIGHT_SECONDS)
	Debris:AddItem(ball, FLIGHT_SECONDS + 0.3)
end

return MuzzleFx
