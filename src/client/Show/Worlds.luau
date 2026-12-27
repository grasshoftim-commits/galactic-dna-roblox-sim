--!strict
-- Scene: a small world, one half from the home of each parent. An electric beam hits it from the
-- sky, or a meteor that brings its lava to boil. Then it breaks apart.

local Bolt = require(script.Parent.Parent.Bolt)
local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Theme = Kit.Theme
type Rig = Kit.Rig

-- strike: it is only hit and sinks below the creature
-- split:  it breaks and the halves stay left and right of the creature
-- dive:   it breaks and the camera flies into the core
export type Mode = "strike" | "split" | "dive"

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local RADIUS = 12
local PLATES = 210
local MIDDLE = Vector3.new(0, -3, 0)
local SKY = 95
local HIT = 0.36 -- share of the scene
local BREAK = 0.6
local BARK = Color3.fromRGB(58, 44, 48)
local STEEL = Color3.fromRGB(20, 27, 58)

local Worlds = {}

-- The half on the side of `side` on the X axis: a crust of plates over a glowing inside.
local function buildHalf(parent: Instance, theme: Theme, side: number, random: Random): Rig
	local rig = Kit.rig(parent)
	for i = 1, PLATES do
		-- Evenly spread points on a ball.
		local y = 1 - 2 * (i - 0.5) / PLATES
		local around = i * 2.39996
		local flat = math.sqrt(1 - y * y)
		local out = Vector3.new(math.cos(around) * flat, y, math.sin(around) * flat)
		if out.X * side <= 0 then
			continue
		end
		local kind = random:NextNumber()
		local thick = if kind < 0.14
			then random:NextNumber(3.4, 5.2)
			else random:NextNumber(1.2, 2.2)
		local wide = if kind < 0.14 then 2.1 else 3.05
		local spot = CFrame.lookAt(out * RADIUS, out * RADIUS * 2, Vector3.new(0.1, 0.9, 0.4))
			* CFrame.Angles(0, 0, random:NextNumber(0, TAU))
			* CFrame.new(0, 0, 0.8 - thick / 2)
		local ground = if theme.electric then STEEL else BARK
		local plate = Kit.attach(
			rig,
			Vector3.new(wide, wide, thick),
			spot,
			ground:Lerp(theme.main, random:NextNumber(0, 0.22))
		)
		plate.Material = if theme.electric then Enum.Material.SmoothPlastic else Enum.Material.Slate
		if kind < 0.14 then
			-- Peak: glowing coil on the electric side, crater on the volcanic side.
			local tip = spot * CFrame.new(0, 0, -thick / 2 - 0.25)
			Kit.attach(rig, Vector3.new(1.2, 1.2, 0.5), tip, theme.glow)
		end
	end
	-- Discs instead of a ball, so that the cut is flat.
	local inner = RADIUS - 0.75
	local layers = 9
	for i = 1, layers do
		local depth = inner / layers
		local x = (i - 0.5) * depth
		local radius = math.sqrt(math.max(inner ^ 2 - x ^ 2, 1))
		local disc = Kit.attach(
			rig,
			Vector3.new(depth, radius * 2, radius * 2),
			CFrame.new(x * side, 0, 0),
			theme.accent:Lerp(theme.glow, 0.35)
		)
		disc.Shape = Enum.PartType.Cylinder
	end
	for i, share in { 0.68, 0.42, 0.2 } do
		local disc = Kit.attach(
			rig,
			Vector3.new(0.1, inner * 2 * share, inner * 2 * share),
			CFrame.new(-0.04 * i * side, 0, 0),
			theme.glow:Lerp(WHITE, i * 0.3)
		)
		disc.Shape = Enum.PartType.Cylinder
	end
	return rig
end

-- Jagged line from the top over the front to the bottom.
local function buildCrack(parent: Instance, color: Color3, random: Random): Rig
	local rig = Kit.rig(parent)
	local steps = 16
	local last: Vector3? = nil
	for i = 0, steps do
		local angle = math.rad(90 - i / steps * 180)
		local reach = RADIUS + 1.1
		local x = if i == 0 or i == steps then 0 else random:NextNumber(-1.2, 1.2)
		local point = Vector3.new(x, math.sin(angle) * reach, -math.cos(angle) * reach)
		if last then
			Kit.bar(rig, last, point, 0.55, color)
		end
		last = point
	end
	Kit.fade(rig, 1)
	return rig
end

type Beam = { layers: { Part }, widths: { number } }

local function buildBeam(parent: Instance, color: Color3): Beam
	local layers: { Part } = {}
	for i, transparency in { 0, 0.55, 0.82 } do
		local part = Kit.part(parent, Vector3.one, color:Lerp(WHITE, if i == 1 then 0.85 else 0))
		part.Shape = Enum.PartType.Cylinder
		part.Transparency = transparency
		table.insert(layers, part)
	end
	return { layers = layers, widths = { 1, 1.8, 3 } }
end

local function placeBeam(beam: Beam, bottom: number, top: number, width: number)
	for i, part in beam.layers do
		local wide = width * beam.widths[i]
		if wide < 0.05 then
			part.CFrame = BASE * CFrame.new(0, 0, -200) -- behind the camera
			continue
		end
		part.Size = Vector3.new(math.max(top - bottom, 0.05), wide, wide)
		part.CFrame = BASE
			* CFrame.new(MIDDLE + Vector3.new(0, (top + bottom) / 2, 0))
			* CFrame.Angles(0, 0, math.rad(90))
	end
end

function Worlds.act(stage: Stage, mode: Mode, seconds: number, goal: number): Kit.Act
	local a, b = stage.themes[1], stage.themes[2]
	local electric = a.electric or b.electric
	local volcanic = not (a.electric and b.electric)
	local power = if a.electric then a else b -- whose colour the beam has
	local halves: { Rig } = {}
	local crack: Rig
	local beam: Beam
	local meteor: Part?
	local sun: Part
	local struck, broken = false, false
	local nextBolt = 0
	local random = Random.new()

	local function placeHalves(open: number, spin: number, sink: number, grown: number)
		for index, rig in halves do
			local side = if index == 1 then 1 else -1
			local apart = side * (open * (if mode == "split" then 25 else 17))
			rig.hub.CFrame = BASE
				* CFrame.new(MIDDLE + Vector3.new(apart, -sink * 21, 130 * (1 - grown) + sink * 6))
				* CFrame.Angles(0, spin - side * open * 0.95, -side * open * 0.22)
		end
	end

	local function onHit()
		struck = true
		Kit.impact(stage, 0.28)
		Kit.hit(stage, 2.2)
		Kit.flash(stage, power.glow:Lerp(WHITE, 0.6), 0.45)
		Kit.speedLines(stage.root, power.glow)
		Kit.boom("thunder", 1.1)
		Kit.boom(if volcanic then "eruption" else "bang", 0.8)
		local top = MIDDLE + Vector3.new(0, RADIUS, 0)
		Kit.wave(stage, top, power.glow, 46, 0.7)
		Kit.burst(stage, top, 34, 46, function(i)
			local theme = stage.themes[i % 2 + 1]
			return Vector3.new(0.3, 0.3, random:NextNumber(1, 3)), theme.glow
		end)
		if meteor then
			meteor:Destroy()
			meteor = nil
		end
	end

	local function onBreak()
		broken = true
		Kit.fade(crack, 1)
		Kit.hit(stage, 3)
		Kit.boom("rocks", 1)
		Kit.boom("bang", 1)
		Kit.flash(stage, WHITE, 0.4)
		Kit.wave(stage, MIDDLE, a.glow, 90, 0.9)
		Kit.burst(stage, MIDDLE, 60, 62, function(i)
			local theme = stage.themes[i % 2 + 1]
			if i % 3 == 0 then
				return Vector3.new(0.35, 0.35, random:NextNumber(2, 4)), theme.glow
			end
			local size = Vector3.one * random:NextNumber(0.8, 2.6)
			return size, if theme.electric then STEEL else BARK, Enum.Material.Slate
		end)
	end

	return {
		seconds = seconds,
		goal = goal,
		keep = mode ~= "dive",
		begin = function()
			table.insert(halves, buildHalf(stage.folder, a, 1, random))
			table.insert(halves, buildHalf(stage.folder, b, -1, random))
			crack = buildCrack(stage.folder, power.glow:Lerp(WHITE, 0.6), random)
			beam = buildBeam(stage.folder, power.glow)
			placeBeam(beam, 0, 0, 0)
			sun = Kit.part(stage.folder, Vector3.one, WHITE, true)
			sun.CFrame = BASE * CFrame.new(MIDDLE)
			sun.Transparency = 1
			local lamp = Kit.part(stage.folder, Vector3.one, BLACK)
			lamp.Transparency = 1
			lamp.CFrame = BASE * CFrame.new(-14, 16, -30)
			local light = Instance.new("PointLight")
			light.Range = 60
			light.Brightness = 4
			light.Color = power.glow:Lerp(WHITE, 0.6)
			light.Parent = lamp
			if not electric then
				local rock = Kit.part(stage.folder, Vector3.one * 5, a.glow, true)
				rock.Material = Enum.Material.CrackedLava
				Kit.emitter(rock, {
					Texture = Kit.SMOKE,
					Color = ColorSequence.new(a.glow:Lerp(WHITE, 0.4), a.accent),
					Rate = 120,
					Lifetime = NumberRange.new(0.35, 0.6),
					Speed = NumberRange.new(0, 2),
					Size = NumberSequence.new(6, 1),
					Transparency = NumberSequence.new(0.2, 1),
				})
				meteor = rock
			end
			placeHalves(0, 0, 0, 0)
			Kit.boom("charge", 0.9)
		end,
		update = function(share, time)
			local arrived = 1 - (1 - math.clamp(share / (HIT * 0.8), 0, 1)) ^ 3
			local calm = 1 - Kit.smooth(0, HIT, share)
			if share < HIT then
				if meteor then
					local fall = (share / HIT) ^ 3
					local from = Vector3.new(46, 62, 34)
					meteor.CFrame = BASE
						* CFrame.new(from:Lerp(MIDDLE + Vector3.new(0, RADIUS, 0), fall))
						* CFrame.Angles(time * 6, time * 4, 0)
				elseif share > HIT * 0.45 then
					-- Thin line that shows where it will strike.
					placeBeam(beam, RADIUS, SKY, 0.14)
				end
			elseif not struck then
				onHit()
			end
			if struck then
				local since = share - HIT
				local thick = Kit.overshoot(since / 0.06)
				local gone = Kit.smooth(BREAK + 0.04, BREAK + 0.2, share)
				local width = (3 + math.sin(time * 40) * 0.25) * thick * (1 - gone)
				if electric then
					placeBeam(beam, 0, SKY, width)
				else
					-- The lava shoots out of the hole that the meteor has made.
					placeBeam(beam, 0, RADIUS + SKY * math.min(since / 0.12, 1), width)
				end
				local shown = Kit.smooth(HIT, BREAK - 0.04, share) * #crack.parts
				if not broken then
					for i, part in crack.parts do
						part.Transparency = if i <= shown then 0 else 1
					end
				end
				if time >= nextBolt and share < BREAK + 0.15 then
					nextBolt = time + 0.06
					local out = random:NextUnitVector()
					local ground = MIDDLE + out * (RADIUS + 0.5)
					local above = MIDDLE + Vector3.new(0, RADIUS + random:NextNumber(6, 26), 0)
					Bolt.draw(BASE * above, BASE * ground, {
						width = 0.28,
						color = power.glow,
						seconds = 0.22,
						branches = if electric then 1 else 0,
						halo = true,
					})
				end
			end

			local open, sink = 0, 0
			if mode == "strike" then
				sink = Kit.smooth(0.7, 1, share)
				if share > 0.72 then
					Kit.fade(crack, 1)
				end
			elseif share >= BREAK then
				if not broken then
					onBreak()
				end
				open = 1 - (1 - (share - BREAK) / (1 - BREAK)) ^ 3
				sun.Transparency = 0
				sun.Size = Vector3.one * (5 + open * 6 + math.sin(time * 18) * 0.4)
			end
			placeHalves(open, calm ^ 2 * 2.6, sink, arrived)
			crack.hub.CFrame = halves[1].hub.CFrame
			stage.tremble = if struck and not broken then 0.35 else 0.03
			stage.orbit = (1 - share) * 0.22
			stage.push = share * 5
			if mode == "dive" then
				stage.push += Kit.smooth(0.84, 1, share) ^ 2 * 34
				stage.zoom = Kit.smooth(0.8, 1, share) * 24
			end
		end,
		finish = function()
			stage.zoom = 0
			for _, part in beam.layers do
				part:Destroy()
			end
			if mode == "dive" then
				Kit.flash(stage, WHITE, 0.7)
				return
			end
			-- The world goes on turning slowly behind the creature.
			sun:Destroy()
			crack.hub:Destroy()
			local places: { CFrame } = {}
			for index, rig in halves do
				places[index] = rig.hub.CFrame
			end
			local since = os.clock()
			table.insert(stage.movers, function(now)
				local age = now - since
				for index, rig in halves do
					local side = if index == 1 then 1 else -1
					if mode == "split" then
						rig.hub.CFrame = places[index]
							* CFrame.Angles(
								math.sin(age * 0.6 + index) * 0.06,
								side * age * -0.05,
								0
							)
					else
						rig.hub.CFrame = places[index] * CFrame.Angles(0, age * 0.12, 0)
					end
				end
			end)
		end,
	}
end

return Worlds
