--!strict
-- The laboratory of Professor Mutano: everything in it can break. It stands in pieces that fly away,
-- rubble falls and bounces, lamps swing and flicker, and the light changes from calm to dark to alarm.
-- The things come from tools/worlds/intro.py.

local Lighting = game:GetService("Lighting")

local Client = script.Parent.Parent
local Curve = require(script.Parent.Curve)
local Kit = require(Client.Show.Kit)
local Props = require(Client.Show.Props)

type Prop = Props.Prop
-- A piece that flies away when the beast hits it.
type Piece = {
	prop: Prop,
	rest: CFrame,
	at: number, -- when it is hit
	push: Vector3, -- studs per second
	spin: Vector3, -- radians per second
	still: boolean, -- already in its place, or gone
}
type Lump = {
	prop: Prop,
	at: Vector3,
	speed: Vector3,
	turn: CFrame,
	spin: Vector3,
	big: number,
	on: boolean,
}
type Lamp = { prop: Prop, from: Vector3, x: Curve.Spring, z: Curve.Spring, light: PointLight? }
-- All shares from 0 to 1; whoever directs sets them, and the lab shows them.
export type Mood = {
	day: number, -- the ordinary light is on
	alarm: number, -- the red one turns
	power: number, -- lightning runs into the tank
	murk: number, -- the fluid is dark
	night: number, -- the roof is gone
	blaze: number, -- fires
}
export type Lab = {
	mood: Mood,
	pull: number, -- of the lever, 0 to 1
	knob: Vector3, -- of the lever, where a hand can hold it
	shock: (power: number) -> (), -- the lamps swing and dust falls
	crack: (count: number) -> (), -- so many of the cracks in the glass are there
	shatter: () -> (), -- the glass
	sparks: (at: Vector3, count: number) -> (),
	rubble: (from: Vector3, speed: Vector3) -> (),
	puff: (at: Vector3, count: number) -> (), -- dust from the floor
	step: (time: number, dt: number) -> (),
	close: () -> (),
}
-- When which part is hit.
export type Times = { burst: number, roof: number, wreck: number }

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local Angles = CFrame.Angles
local rgb = Color3.fromRGB
local GRAVITY = 42
local AWAY = CFrame.new(0, -3000, 0)
local FLUID = rgb(99, 255, 122)
local MURK = rgb(16, 40, 34)
local PINK, CYAN = rgb(255, 90, 184), rgb(82, 232, 255)
local RED = rgb(255, 40, 44)
local ARC_PIECES = 7
local CRACKS = 15
local LUMPS = 14
local GONE = 6 -- seconds until a piece has fallen out of sight

-- The same surroundings in different light: what all things get, the sky, and the sun.
type Light = { near: Color3, far: Color3, sun: number }
local CALM: Light = { near = rgb(112, 106, 146), far = rgb(104, 100, 146), sun = 1.7 }
local DARK: Light = { near = rgb(20, 20, 40), far = rgb(18, 18, 38), sun = 0.16 }
local OUTSIDE: Light = { near = rgb(78, 62, 104), far = rgb(74, 66, 120), sun = 1.1 }
local ALARM = rgb(104, 20, 30)

local Lab = {}

Lab.TANK = Vector3.new(0, 0, 9)
Lab.GLASS_HIGH = 14
Lab.GLASS_RADIUS = 6.6
Lab.NAMES = {
	"intro_floor",
	"intro_tank",
	"intro_ring",
	"intro_wall",
	"intro_wall_pipes",
	"intro_wall_screens",
	"intro_wall_sign",
	"intro_cap",
	"intro_desk",
	"intro_flaska",
	"intro_flaskb",
	"intro_console",
	"intro_lever",
	"intro_board",
	"intro_brain",
	"intro_jars",
	"intro_shelf",
	"intro_coil",
	"intro_cable",
	"intro_barrel",
	"intro_lamp",
	"intro_siren",
	"intro_roof",
	"intro_claw",
	"intro_chunk",
	"intro_girder",
}

local TANK = Lab.TANK
local HIGH = Lab.GLASS_HIGH
local RADIUS = Lab.GLASS_RADIUS

-- Lightning between two places, another one in every frame.
local function buildArc(folder: Instance, color: Color3): (from: Vector3?, to: Vector3?) -> ()
	local bars: { Part } = {}
	for index = 1, ARC_PIECES do
		bars[index] = Kit.part(folder, Vector3.new(0.3, 0.3, 1), color:Lerp(WHITE, 0.4))
		bars[index].Transparency = 1
	end
	return function(from, to)
		if not from or not to then
			for _, bar in bars do
				bar.Transparency = 1
			end
			return
		end
		local last: Vector3 = from
		for index, bar in bars do
			local share = index / ARC_PIECES
			local point = from:Lerp(to, share)
			if index < ARC_PIECES then
				local wild = math.sin(share * math.pi) * 2.4
				point += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * wild
			end
			bar.Transparency = 0
			bar.Size = Vector3.new(0.28, 0.28, (point - last).Magnitude + 0.15)
			bar.CFrame = BASE * CFrame.lookAt((last + point) / 2, point + Vector3.new(0, 1e-3, 0))
			last = point
		end
	end
end

function Lab.new(home: Folder, props: Props.Props, times: Times): Lab
	local random = Random.new(11)
	local usual = {
		near = Lighting.Ambient,
		far = Lighting.OutdoorAmbient,
		sun = Lighting.Brightness,
	}

	-----------------------------------------------------------------------
	-- What stands around

	local pieces: { Piece } = {}
	local function piece(name: string, rest: CFrame, at: number, push: Vector3, scale: number?)
		table.insert(pieces, {
			prop = props.move(name, scale or 1),
			rest = rest,
			at = at,
			push = push,
			spin = random:NextUnitVector() * random:NextNumber(1.5, 4),
			still = false,
		})
	end
	local never, nowhere = math.huge, Vector3.zero
	piece("intro_floor", CFrame.identity, never, nowhere)
	piece("intro_floor", CFrame.new(0, -0.02, -52), never, nowhere) -- he runs a long way
	piece("intro_tank", CFrame.new(TANK), never, nowhere)
	piece("intro_ring", CFrame.new(TANK), never, nowhere)
	piece(
		"intro_cap",
		CFrame.new(TANK + Vector3.yAxis * (3 + HIGH)),
		times.burst,
		Vector3.new(14, 74, 20)
	)
	local wreck = times.wreck
	local behind = {
		"intro_wall_sign",
		"intro_wall_screens",
		"intro_wall",
		"intro_wall_pipes",
		"intro_wall_screens",
	}
	for index = -2, 2 do
		local push = Vector3.new(index * 9, random:NextNumber(12, 26), random:NextNumber(38, 60))
		piece(
			behind[index + 3],
			CFrame.new(index * 12, 0, 25.5),
			wreck + math.abs(index) * 0.12,
			push
		)
	end
	local beside = { "intro_wall", "intro_wall_sign", "intro_wall_pipes", "intro_wall" }
	for _, side in { -1, 1 } do
		for index = 0, 3 do
			local rest = CFrame.new(side * 30.5, 0, index * 12 - 17)
				* Angles(0, side * math.pi / 2, 0)
			local push =
				Vector3.new(side * random:NextNumber(36, 58), random:NextNumber(10, 24), index * 5)
			local name = beside[(index + (if side > 0 then 2 else 0)) % 4 + 1]
			piece(name, rest, wreck + 0.25 + (3 - index) * 0.14, push)
		end
	end
	for x = -2, 2 do
		for z = -1, 1 do
			local away = Vector3.new(x, 0, z)
			local push = away * 17 + Vector3.new(0, random:NextNumber(46, 74), 8)
			piece(
				"intro_roof",
				CFrame.new(x * 12, 24, z * 17),
				times.roof + away.Magnitude * 0.07,
				push
			)
		end
	end
	local function thing(name: string, rest: CFrame, late: number, push: Vector3, scale: number?)
		piece(name, rest, wreck + late, push, scale)
	end
	thing("intro_desk", CFrame.new(-17, 0, 3), 0.5, Vector3.new(-30, 34, 12))
	thing("intro_brain", CFrame.new(-19.2, 4.3, 3.2), 0.5, Vector3.new(-20, 44, 16), 0.85)
	thing(
		"intro_board",
		CFrame.new(-23.5, 0, 11) * Angles(0, math.rad(-14), 0),
		0.3,
		Vector3.new(-30, 28, 24)
	)
	thing("intro_jars", CFrame.new(-17, 0, 22), 0.1, Vector3.new(-16, 30, 34))
	thing("intro_shelf", CFrame.new(20, 0, 22), 0.2, Vector3.new(20, 34, 30))
	thing("intro_coil", CFrame.new(-13, 0, 16), 0.15, Vector3.new(-26, 40, 22))
	thing("intro_coil", CFrame.new(13, 0, 16), 0.3, Vector3.new(28, 44, 18))
	thing("intro_barrel", CFrame.new(23.5, 0, 9), 0.35, Vector3.new(26, 42, 8))
	thing("intro_barrel", CFrame.new(26.6, 0, 6.6) * Angles(0, 0.8, 0), 0.4, Vector3.new(32, 30, 0))
	thing("intro_barrel", CFrame.new(-27, 0, 3) * Angles(0, -0.6, 0), 0.45, Vector3.new(-30, 38, 4))
	local console = CFrame.new(17, 0, 0) * Angles(0, math.rad(-35), 0)
	thing("intro_console", console, 0.6, Vector3.new(34, 30, 6))
	-- Cables over the floor into the tank.
	for _, side in { -1, 1 } do
		thing(
			"intro_cable",
			CFrame.new(side * 20, 0, -1.5) * Angles(0, side * math.rad(118), 0),
			0.25,
			Vector3.new(side * 20, 24, 10)
		)
		thing(
			"intro_siren",
			CFrame.new(side * 18, 21.4, 23.6) * Angles(-math.pi / 2, 0, 0),
			0.15,
			Vector3.new(side * 20, 30, 40),
			1.6
		)
	end
	local leverFoot = console * CFrame.new(-5, 3.2, -0.5)
	local lever = props.move("intro_lever", 1)

	local function movePieces(time: number)
		for _, one in pieces do
			local age = time - one.at
			if age <= 0 then
				if not one.still then
					one.still = true
					one.prop.put(one.rest)
				end
			elseif age < GONE then
				-- It falls past the floor and is never seen again.
				local at = one.rest.Position
					+ one.push * age
					- Vector3.yAxis * GRAVITY / 2 * age ^ 2
				local turn = one.spin * age
				one.prop.put(CFrame.new(at) * Angles(turn.X, turn.Y, turn.Z) * one.rest.Rotation)
			end
		end
	end

	-----------------------------------------------------------------------
	-- Rubble that stays on the floor

	local lumps: { Lump } = {}
	for index = 1, LUMPS do
		local isLong = index % 4 == 0
		local big = random:NextNumber(0.6, 1.5)
		table.insert(lumps, {
			prop = props.move(if isLong then "intro_girder" else "intro_chunk", big),
			at = Vector3.zero,
			speed = Vector3.zero,
			turn = CFrame.identity,
			spin = Vector3.zero,
			big = big * (if isLong then 0.5 else 0.85),
			on = false,
		})
	end
	local nextLump = 1

	-----------------------------------------------------------------------
	-- Light, glass and particles

	local lamps: { Lamp } = {}
	for index, x in { -15, 9.5 } do
		table.insert(lamps, {
			prop = props.move("intro_lamp", 1.25),
			from = Vector3.new(x, 23.4, -6),
			x = Curve.spring(0.06 * index),
			z = Curve.spring(),
			light = Kit.lamp(home, Vector3.new(x, 15, -9), rgb(255, 226, 196), 44, 0),
		})
	end
	local glow = Kit.lamp(home, TANK + Vector3.new(0, 9, -9), FLUID, 42, 0)
	local beacon = Kit.lamp(home, Vector3.new(0, 15, -6), RED, 46, 0)
	local fireLight = Kit.lamp(home, Vector3.new(0, 7, 14), rgb(255, 130, 50), 58, 0)

	local glass = Kit.part(home, Vector3.new(HIGH, RADIUS * 2, RADIUS * 2), FLUID)
	glass.Shape = Enum.PartType.Cylinder
	glass.Material = Enum.Material.SmoothPlastic
	glass.CFrame = BASE
		* CFrame.new(TANK + Vector3.yAxis * (3 + HIGH / 2))
		* Angles(0, 0, math.pi / 2)
	local whole = true
	local bubbles = Kit.part(home, Vector3.new(9, 1, 9), FLUID)
	bubbles.Transparency = 1
	bubbles.CFrame = BASE * CFrame.new(TANK + Vector3.yAxis * 3.5)
	local foam = Kit.emitter(bubbles, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(FLUID, WHITE),
		EmissionDirection = Enum.NormalId.Top,
		Lifetime = NumberRange.new(1.2, 2),
		Rate = 14,
		Size = NumberSequence.new(0.9, 0.2),
		Speed = NumberRange.new(5, 8),
	})
	local arcs = { buildArc(home, CYAN), buildArc(home, CYAN), buildArc(home, PINK) }

	-- They start where the claw hits and run out from there.
	local cracks: { Part } = {}
	for index = 1, CRACKS do
		local ring = (index - 1) // 5
		local ray = (index - 1) % 5 / 5 * math.pi * 2 + ring * 0.5
		local way = Vector2.new(math.cos(ray), math.sin(ray))
		local middle = way * (1.6 + ring * 2.3)
		local angle = math.pi + 0.28 + middle.X / RADIUS
		local crack = Kit.part(home, Vector3.new(0.2, 2.6, 0.2), WHITE)
		crack.CFrame = BASE
			* CFrame.new(TANK)
			* Angles(0, angle, 0)
			* CFrame.new(0, 9.4 + middle.Y, RADIUS + 0.06)
			* Angles(0, 0, ray - math.pi / 2 + random:NextNumber(-0.4, 0.4))
		crack.Transparency = 1
		cracks[index] = crack
	end

	local dustSpot = Kit.part(home, Vector3.new(5, 0.5, 5), BLACK)
	dustSpot.Transparency = 1
	local dust = Kit.emitter(dustSpot, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(rgb(128, 112, 140), rgb(64, 54, 92)),
		Enabled = false,
		Drag = 3,
		Lifetime = NumberRange.new(0.9, 1.8),
		LightEmission = 0,
		LightInfluence = 0.6,
		EmissionDirection = Enum.NormalId.Top,
		RotSpeed = NumberRange.new(-40, 40),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(3, 9),
		Speed = NumberRange.new(5, 16),
		SpreadAngle = Vector2.new(85, 85),
		Transparency = NumberSequence.new(0.4, 1),
	})
	-- Falls from the ceiling whenever something heavy hits the floor.
	local ceiling = Kit.part(home, Vector3.new(44, 1, 30), BLACK)
	ceiling.Transparency = 1
	ceiling.CFrame = BASE * CFrame.new(0, 22, 0)
	local crumbs = Kit.emitter(ceiling, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(rgb(150, 140, 168)),
		Enabled = false,
		Acceleration = Vector3.new(0, -22, 0),
		EmissionDirection = Enum.NormalId.Bottom,
		Lifetime = NumberRange.new(0.9, 1.5),
		LightEmission = 0,
		LightInfluence = 0.7,
		Size = NumberSequence.new(0.5, 1.6),
		Speed = NumberRange.new(0, 3),
		Transparency = NumberSequence.new(0.35, 1),
	})
	local sparkSpot = Kit.part(home, Vector3.one * 0.5, BLACK)
	sparkSpot.Transparency = 1
	local glints = Kit.emitter(sparkSpot, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(rgb(255, 250, 200), rgb(255, 130, 30)),
		Enabled = false,
		Acceleration = Vector3.new(0, -46, 0),
		Lifetime = NumberRange.new(0.35, 0.8),
		Orientation = Enum.ParticleOrientation.VelocityParallel,
		Size = NumberSequence.new(0.9, 0),
		Speed = NumberRange.new(10, 26),
		SpreadAngle = Vector2.new(180, 180),
		Squash = NumberSequence.new(1.6),
	})
	local fires: { ParticleEmitter } = {}
	for _, at in { Vector3.new(-17, 0.5, 12), Vector3.new(16, 0.5, 15), Vector3.new(-7, 0.5, 23) } do
		local hearth = Kit.part(home, Vector3.new(6, 1, 4), BLACK)
		hearth.Transparency = 1
		hearth.CFrame = BASE * CFrame.new(at)
		table.insert(
			fires,
			Kit.emitter(hearth, {
				Texture = Kit.FIRE,
				Color = ColorSequence.new(rgb(255, 180, 60), rgb(220, 40, 20)),
				Enabled = false,
				EmissionDirection = Enum.NormalId.Top,
				Lifetime = NumberRange.new(0.6, 1.1),
				Rate = 20,
				RotSpeed = NumberRange.new(-60, 60),
				Rotation = NumberRange.new(0, 360),
				Size = NumberSequence.new(5, 0.5),
				Speed = NumberRange.new(7, 13),
				SpreadAngle = Vector2.new(14, 14),
				Transparency = NumberSequence.new(0.25, 1),
			})
		)
	end

	local mood: Mood = { day = 1, alarm = 0, power = 0, murk = 0, night = 0, blaze = 0 }
	local nextSpark = 0
	local self: Lab
	local function spray(at: Vector3, count: number)
		sparkSpot.CFrame = BASE * CFrame.new(at)
		glints:Emit(count)
	end
	self = {
		mood = mood,
		pull = 0,
		knob = Vector3.zero,
		shock = function(power)
			for index, lamp in lamps do
				lamp.x.speed += power * 1.5 * (if index == 1 then 1 else -1)
				lamp.z.speed += power * random:NextNumber(-1.6, 1.6)
			end
			if mood.night < 0.5 then
				crumbs:Emit(math.floor(power * 9))
			end
		end,
		crack = function(count)
			for index, crack in cracks do
				crack.Transparency = if index <= count then 0 else 1
			end
		end,
		shatter = function()
			whole = false
			glass.Transparency = 1
			foam.Enabled = false
			for _, crack in cracks do
				crack.Transparency = 1
			end
		end,
		sparks = spray,
		rubble = function(from, speed)
			local lump = lumps[nextLump]
			nextLump = nextLump % #lumps + 1
			lump.on = true
			lump.at, lump.speed = from, speed
			lump.turn = Angles(random:NextNumber(0, 6), random:NextNumber(0, 6), 0)
			lump.spin = random:NextUnitVector() * random:NextNumber(3, 9)
		end,
		puff = function(at, count)
			dustSpot.CFrame = BASE * CFrame.new(at + Vector3.yAxis * 0.5)
			dust:Emit(count)
		end,
		step = function(time, dt)
			movePieces(time)

			for _, lump in lumps do
				if not lump.on then
					continue
				end
				lump.speed -= Vector3.yAxis * GRAVITY * 1.3 * dt
				lump.at += lump.speed * dt
				local spin = lump.spin * dt
				lump.turn = Angles(spin.X, spin.Y, spin.Z) * lump.turn
				if lump.at.Y < lump.big and lump.speed.Y < 0 then
					lump.at = Vector3.new(lump.at.X, lump.big, lump.at.Z)
					if lump.speed.Y < -9 then
						dustSpot.CFrame = BASE * CFrame.new(lump.at)
						dust:Emit(2)
					end
					lump.speed *= Vector3.new(0.55, -0.32, 0.55)
					lump.spin *= 0.45
					if lump.speed.Magnitude < 2 then
						lump.on = false
					end
				end
				lump.prop.put(CFrame.new(lump.at) * lump.turn.Rotation)
			end

			-- The lever
			local foot = leverFoot * Angles(-0.7 + 1.5 * self.pull, 0, 0)
			self.knob = foot * Vector3.new(0, 3.4, 0)
			lever.put(if time < wreck + 0.6 then foot else AWAY)

			-- The lamps: the left one is broken and goes out now and then.
			local open = time > times.roof
			for index, lamp in lamps do
				Curve.follow(lamp.x, 0, 2.6, 0.06, dt)
				Curve.follow(lamp.z, 0, 2.9, 0.06, dt)
				local swing = Angles(
					math.clamp(lamp.x.at, -0.9, 0.9) + math.sin(time * 1.3 + index) * 0.03,
					0,
					math.clamp(lamp.z.at, -0.9, 0.9)
				)
				lamp.prop.put(if open then AWAY else CFrame.new(lamp.from) * swing)
				local light = lamp.light
				if light then
					local flicker = if index == 1 and math.noise(time * 9, 4) > 0.28
						then 0.25
						else 1
					light.Brightness = if open then 0 else 1.3 * mood.day * flicker
				end
			end
			if time > nextSpark and not open then
				nextSpark = time + random:NextNumber(0.9, 2.2)
				spray(lamps[1].from + Vector3.new(0, -6, 0), 9)
			end

			-- Lightning into the tank
			local running = mood.power > 0.02 and math.random() < mood.power * 1.4
			local top = TANK + Vector3.yAxis * (HIGH + 4)
			arcs[1](if running then Vector3.new(-13, 12, 16) else nil, top)
			arcs[2](if running then Vector3.new(13, 12, 16) else nil, top)
			arcs[3](
				if running then TANK + Vector3.yAxis * (HIGH + 2) else nil,
				TANK + Vector3.yAxis * 5
			)

			if whole then
				local boil = mood.power
				foam.Rate = 12 + 60 * boil
				glass.Color = rgb(150, 255, 190):Lerp(MURK, mood.murk)
				glass.Transparency = 0.7 - 0.22 * mood.murk
				glow.Brightness = (1.2 + boil * (2.4 + math.sin(time * 23)))
					* (1 - mood.murk * 0.92)
			else
				glow.Brightness = math.max(glow.Brightness - dt * 4, 0)
			end

			-- The alarm goes round and round.
			local turn = time * 4.6
			local around = Vector3.new(math.sin(turn) * 19, 16, -4 + math.cos(turn) * 13)
			local holder = beacon.Parent :: BasePart
			holder.CFrame = BASE * CFrame.new(around)
			beacon.Brightness = 3.4 * mood.alarm
			for index, fire in fires do
				fire.Enabled = mood.blaze > index / (#fires + 1)
			end
			fireLight.Brightness = mood.blaze * (2 + math.noise(time * 7, 9) * 1.4)

			local beat = 0.5 + 0.5 * math.sin(turn)
			local function blend(key: string): any
				local calm, dark, out =
					(CALM :: any)[key], (DARK :: any)[key], (OUTSIDE :: any)[key]
				if key == "sun" then
					local inside = dark + (calm - dark) * mood.day
					return inside + (out - inside) * mood.night
				end
				return dark:Lerp(calm, mood.day)
					:Lerp(ALARM, mood.alarm * (0.3 + 0.4 * beat))
					:Lerp(out, mood.night)
			end
			Lighting.Ambient = blend("near")
			Lighting.OutdoorAmbient = blend("far")
			Lighting.Brightness = blend("sun")
		end,
		close = function()
			Lighting.Ambient = usual.near
			Lighting.OutdoorAmbient = usual.far
			Lighting.Brightness = usual.sun
		end,
	}
	return self
end

return Lab
