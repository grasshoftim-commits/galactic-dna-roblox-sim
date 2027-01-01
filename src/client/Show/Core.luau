--!strict
-- The thread of the whole fusion show: a glowing ball with the two strands of DNA wound around it.
-- It is born when the DNA melts together, gains power with every rarity, takes up the element of its
-- home world, falls onto the city, and the creature hatches from it. Every scene moves this one
-- object, and the light inside it carries the eye over the cuts (see flood and open).

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Config = require(Shared.Config)
local Types = require(Shared.Types)

local Fx = require(script.Parent.Fx)
local Kit = require(script.Parent.Kit)
local Paint = require(script.Parent.Paint)
local Realm = require(script.Parent.Realm)

type Stage = Kit.Stage

export type Core = {
	folder: Folder,
	-- Where it is, seen from Kit.BASE, and how large. Brings it back after hide or burst.
	step: (at: Vector3, radius: number) -> (),
	glow: (color: Color3) -> (), -- of the ball and its light
	dress: (planet: string) -> (), -- takes up the element of this world
	wear: (trait: Types.Trait?, ufo: boolean, ultra: boolean) -> (), -- colours that stay
	tail: (on: boolean) -> (), -- fire behind it while it flies
	feed: (on: boolean) -> (), -- light streams into it
	crack: (share: number) -> (), -- the strands come loose, 1 is just before it bursts
	hide: () -> (),
	burst: () -> (), -- the shell flies apart
}

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local AWAY = V(0, -3000, 0)
local STRAND = 15 -- bricks in each of the two
local WOUND = 1.15 * TAU -- how far a strand runs around the ball
local BELT = 9 -- lights that circle around a special one
local SMOOTH = Enum.Material.SmoothPlastic

-- What the strands turn into on each world.
local SHELL: { [string]: { material: Enum.Material, color: Color3 } } = {
	magma = { material = Enum.Material.CrackedLava, color = Color3.fromRGB(255, 110, 40) },
	electro = { material = Enum.Material.Metal, color = Color3.fromRGB(70, 84, 150) },
	ice = { material = Enum.Material.Ice, color = Color3.fromRGB(150, 205, 240) },
	desert = { material = Enum.Material.Sandstone, color = Color3.fromRGB(214, 156, 80) },
	jungle = { material = Enum.Material.Wood, color = Color3.fromRGB(120, 82, 46) },
	horror = { material = SMOOTH, color = Color3.fromRGB(232, 108, 24) },
	olympus = { material = Enum.Material.Marble, color = Color3.fromRGB(238, 234, 224) },
	medieval = { material = Enum.Material.Metal, color = Color3.fromRGB(170, 178, 194) },
	shadow = { material = Enum.Material.Basalt, color = Color3.fromRGB(58, 34, 92) },
	dino = { material = Enum.Material.Slate, color = Color3.fromRGB(222, 206, 170) },
}
-- Mutations cover the strands, whatever world it comes from.
local COATS: { [string]: { material: Enum.Material, color: Color3 } } = {
	Gold = { material = Enum.Material.Metal, color = Color3.fromRGB(255, 185, 40) },
	Diamond = { material = Enum.Material.Ice, color = Color3.fromRGB(190, 240, 255) },
	Rainbow = { material = SMOOTH, color = WHITE },
}

local Core = {}

-- The light fills the screen: the end of a scene, right before the cut.
function Core.flood(stage: Stage, color: Color3, seconds: number)
	stage.flash.BackgroundColor3 = color
	TweenService:Create(
		stage.flash,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ BackgroundTransparency = 0 }
	):Play()
end

-- The next scene opens out of the same light.
function Core.open(stage: Stage, color: Color3, seconds: number)
	stage.flash.BackgroundColor3 = color
	stage.flash.BackgroundTransparency = 0
	TweenService:Create(
		stage.flash,
		TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ BackgroundTransparency = 1 }
	):Play()
end

function Core.new(stage: Stage): Core
	local thrift = if UserInputService.TouchEnabled then 0.5 else 1
	local folder = Instance.new("Folder")
	folder.Name = "Core"
	folder.Parent = stage.home

	local heart = Kit.part(folder, Vector3.one, WHITE, true)
	local sun = Paint.ball(folder, "star electro", WHITE) -- the picture of its world, once it has one
	sun.Transparency = 1
	local halo = Paint.disc(folder, "glow", WHITE, 1.8, true)
	local rays = Paint.disc(folder, "rays", WHITE, 1.6, true)
	local lamp = Kit.lamp(folder, AWAY, WHITE, 60, 2)
	local jet = Kit.part(folder, Vector3.one, BLACK)
	jet.Transparency = 1
	local field = Kit.part(folder, Vector3.one, BLACK, true)
	field.Transparency = 1

	local flames: { ParticleEmitter } = {}
	for index = 1, 2 do
		flames[index] = Fx.film(jet, Fx.JET, {
			Enabled = false,
			Rate = 110 * thrift,
			Lifetime = NumberRange.new(0.25 * index, 0.5 * index),
			Speed = NumberRange.new(1, 8),
			SpreadAngle = Vector2.new(180, 180),
			Rotation = NumberRange.new(0, 360),
			Transparency = NumberSequence.new(0.25, 1),
		})
	end
	local stream = Kit.emitter(field, {
		Enabled = false,
		Texture = Kit.SPARKLE,
		Shape = Enum.ParticleEmitterShape.Sphere,
		ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
		ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
		LockedToPart = true,
		Rate = 110 * thrift,
		Lifetime = NumberRange.new(0.5, 0.6),
	})

	local bricks: { Part } = {}
	local out: { CFrame } = {} -- on a ball with the radius 1, looking along the strand
	local long = 0
	for index, theme in stage.themes do
		local function at(step: number): Vector3
			local share = (step - 0.5) / STRAND
			local y = (0.5 - share) * 1.76
			local angle = index * math.pi + share * WOUND
			local flat = math.sqrt(1 - y * y)
			return V(math.cos(angle) * flat, y, math.sin(angle) * flat)
		end
		for step = 1, STRAND do
			local color = if step % 2 == 0 then theme.accent else theme.glow
			local brick = Kit.part(folder, Vector3.one, color)
			brick.Material, brick.Color, brick.Reflectance = SMOOTH, color, 0.08
			local here, ahead = at(step), at(step + 1)
			long = math.max(long, (ahead - here).Magnitude)
			table.insert(bricks, brick)
			table.insert(out, CFrame.lookAt(here, ahead, here))
		end
	end

	local belt: { Part } = {}
	local every: { BasePart } = {}
	for _, part in { heart, sun, jet, field, lamp.Parent :: BasePart } do
		table.insert(every, part)
	end
	for _, brick in bricks do
		table.insert(every, brick)
	end

	local color = WHITE
	local coat: { material: Enum.Material, color: Color3 }? = nil
	local rainbow = false
	local dressedAt: number? = nil
	local flying, feeding, hidden = false, false, false
	local loose = 0
	local made, fireFor = 0, 0 -- the radius that the parts and the flames have now
	local now, turn, nextPaint = os.clock(), 0, 0
	local place = AWAY

	local function setGlow(tint: Color3)
		color = tint
		heart.Color = Kit.dim(tint:Lerp(WHITE, 0.45))
		halo.tint(tint)
		rays.tint(tint:Lerp(WHITE, 0.4))
		lamp.Color = tint:Lerp(WHITE, 0.3)
		flames[1].Color = ColorSequence.new(tint:Lerp(WHITE, 0.6), tint)
		flames[2].Color = ColorSequence.new(tint, tint:Lerp(BLACK, 0.3))
		stream.Color = ColorSequence.new(tint, WHITE)
	end

	local function resize(radius: number)
		made = radius
		heart.Size = Vector3.one * radius * 1.96
		sun.Size = Vector3.one * radius * 2.02
		for _, brick in bricks do
			brick.Size = V(0.36, 0.24, long * 1.06) * radius
		end
		for _, light in belt do
			light.Size = V(0.14, 0.14, 0.42) * radius
		end
	end

	-- Particles cannot be scaled smoothly, they follow in steps.
	local function refuel(radius: number)
		fireFor = radius
		jet.Size = Vector3.one * radius
		field.Size = Vector3.one * radius * 9
		for index, flame in flames do
			local wide = radius * (1.6 + index * 0.9)
			flame.Size = NumberSequence.new(wide, wide * 0.25)
		end
		stream.Size = NumberSequence.new(radius * 0.2, radius * 0.5)
		stream.Speed = NumberRange.new(radius * 5.5, radius * 6.5)
	end

	local function hide()
		if hidden then
			return
		end
		hidden = true
		loose = 0
		lamp.Enabled = false
		stream.Enabled = false
		for _, flame in flames do
			flame.Enabled = false
		end
		halo.step(CFrame.new(AWAY), 1, 1)
		rays.step(CFrame.new(AWAY), 1, 1)
		for _, part in every do
			part.CFrame = BASE * CFrame.new(AWAY)
		end
	end

	setGlow(stage.themes[1].glow:Lerp(stage.themes[2].glow, 0.5))
	resize(1)
	refuel(1)
	hide()

	return {
		folder = folder,
		step = function(at, radius)
			if hidden then
				hidden = false
				now = os.clock()
				lamp.Enabled = true
			end
			local passed = math.min(os.clock() - now, 0.1)
			now += passed
			turn += passed * (2.2 + loose * 6)
			place = at
			if math.abs(radius - made) > made * 0.004 then
				resize(radius)
			end
			if math.abs(radius - fireFor) > fireFor * 0.15 then
				refuel(radius)
			end
			for _, flame in flames do
				flame.Enabled = flying
			end
			stream.Enabled = feeding
			if dressedAt then
				sun.Transparency = 1 - math.clamp((now - dressedAt) / 0.3, 0, 1)
			end
			if rainbow and now >= nextPaint then
				nextPaint = now + 0.08
				for index, brick in bricks do
					brick.Color = Color3.fromHSV((now * 0.5 + index / STRAND) % 1, 0.75, 1)
				end
			end

			local middle = BASE * CFrame.new(at)
			local beat = math.max(math.sin(now * (5 + loose * 9)), 0) ^ 6
			local places: { CFrame } = {}
			local ball = middle * CFrame.Angles(0.3, turn * 0.5, 0.2)
			for index = 1, #every do
				if index <= 2 then
					places[index] = ball
				elseif index <= 5 then
					places[index] = middle
				elseif index <= 5 + #bricks then
					local spot = out[index - 5]
					local far = radius * (1.02 + beat * 0.04 + loose * (0.16 + index % 4 * 0.1))
					places[index] = middle
						* CFrame.Angles(0.35, turn, 0.25)
						* CFrame.new(spot.Position * far)
						* spot.Rotation
				else
					local share = (index - 5 - #bricks) / #belt
					places[index] = middle
						* CFrame.Angles(0.5, 0, -0.3)
						* CFrame.Angles(0, share * TAU - turn * 1.4, 0)
						* CFrame.new(radius * 1.75, 0, 0)
				end
			end
			Workspace:BulkMoveTo(every, places, Enum.BulkMoveMode.FireCFrameChanged)

			local eye = BASE:PointToObjectSpace(Workspace.CurrentCamera.CFrame.Position)
			halo.step(Paint.facing(at, eye), radius * (7 + beat), 0.35)
			rays.step(
				Paint.facing(at, eye, now * 0.4),
				radius * (8.5 + loose * 6),
				0.6 - loose * 0.3
			)
			lamp.Brightness = 2 + beat + loose * 3
		end,
		glow = setGlow,
		dress = function(planet)
			if dressedAt then
				return
			end
			dressedAt = now
			Paint.wear(sun, Paint.star(planet))
			local realm = Realm.of(planet)
			if not sun:IsA("MeshPart") then
				sun.Color = Kit.dim(realm.glow) -- the plain ball has no picture
			end
			setGlow(realm.glow)
			if coat then
				return
			end
			local shell = SHELL[planet]
			for index, brick in bricks do
				if index % 3 == 0 or not shell then
					brick.Material, brick.Color = Enum.Material.Neon, Kit.dim(realm.hot)
				else
					brick.Material = shell.material
					brick.Color = shell.color:Lerp(BLACK, index % 2 * 0.2)
				end
			end
		end,
		wear = function(trait, ufo, ultra)
			local found = if trait and trait.look then COATS[trait.look] else nil
			if found and not coat then
				coat = found
				rainbow = (trait :: Types.Trait).look == "Rainbow"
				for index, brick in bricks do
					brick.Material = found.material
					brick.Color = found.color:Lerp(BLACK, index % 2 * 0.15)
					brick.Reflectance = 0.2
				end
			end
			if (ufo or ultra) and #belt == 0 then
				for index = 1, BELT do
					local tint = if ufo and (not ultra or index % 2 == 0)
						then Config.UFO_COLOR
						else stage.color
					local light = Kit.part(folder, Vector3.one, tint)
					light.CFrame = BASE * CFrame.new(AWAY)
					table.insert(belt, light)
					table.insert(every, light)
				end
				resize(made)
			end
		end,
		tail = function(on)
			flying = on
		end,
		feed = function(on)
			feeding = on
		end,
		crack = function(share)
			loose = share
		end,
		hide = hide,
		burst = function()
			local tint = color
			hide()
			Kit.wave(stage, place, tint, made * 14, 0.7)
			Kit.burst(stage, place, math.round(34 * thrift), made * 9, function(index)
				local brick = bricks[index % #bricks + 1]
				local neon = brick.Material == Enum.Material.Neon
				return brick.Size,
					if neon then tint else brick.Color,
					if neon then nil else brick.Material
			end)
		end,
	}
end

return Core
