--!strict
-- Scenes: the DNA of both parents winds into one, their galaxies collide, a black hole is born.

local Types = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Types)

local Bolt = require(script.Parent.Parent.Bolt)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Kit = require(script.Parent.Kit)

type CreatureDef = Types.CreatureDef
type Stage = Kit.Stage
type Theme = Kit.Theme
type Rig = Kit.Rig
type Act = Kit.Act

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK

local Classics = {}

-- Both parents float inside their own DNA, then the strands wind into each other.
function Classics.dna(stage: Stage, parents: { CreatureDef }, seconds: number): Act
	local strands: { Rig } = {}
	local models: { Model } = {}
	local scales: { number } = {}
	local waiting: { { CreatureModel.Sculpt } } = {}
	return {
		seconds = seconds,
		begin = function()
			for index, def in parents do
				local theme = stage.themes[index]
				local rig = Kit.rig(stage.folder)
				local steps, height, radius = 30, 46, 5
				local function point(i: number, side: number): Vector3
					local angle = i * 0.38
					return Vector3.new(
						math.cos(angle) * radius * side,
						(i / steps - 0.5) * height,
						math.sin(angle) * radius * side
					)
				end
				for i = 0, steps do
					for _, side in { -1, 1 } do
						local tint = if side < 0 then theme.accent else theme.glow
						Kit.attach(rig, Vector3.one, CFrame.new(point(i, side)), tint, true)
						if i > 0 then
							Kit.bar(rig, point(i - 1, side), point(i, side), 0.4, tint)
						end
					end
					if i % 3 == 0 then
						local rung = theme.main:Lerp(WHITE, 0.3)
						Kit.bar(rig, point(i, 1), point(i, -1), 0.18, rung)
					end
				end
				local model, sculpts = Kit.creature(stage.folder, def, nil, Kit.PARENT_SIZE)
				table.insert(waiting, sculpts)
				table.insert(strands, rig)
				table.insert(models, model)
				table.insert(scales, model:GetScale())
			end
			Kit.boom("charge", 0.8)
		end,
		update = function(share, time)
			for index = #waiting, 1, -1 do
				if Kit.brickUp(waiting[index]) then
					table.remove(waiting, index)
				end
			end
			local near = Kit.smooth(0.15, 1, share) ^ 2
			local spin = time * 1.8 + share ^ 3 * 15
			for index, rig in strands do
				local side = if index == 1 then -1 else 1
				local place = BASE * CFrame.new(side * 13 * (1 - near), 0, 0)
				-- Both turn the same way at the end, a quarter apart, so they interlock.
				rig.hub.CFrame = place
					* CFrame.Angles(0, 0, side * 0.16 * (1 - near))
					* CFrame.Angles(0, spin + index * math.pi / 2, 0)
				local left = 1 - Kit.smooth(0.5, 0.9, share)
				local model = models[index]
				if left > 0.03 then
					model:ScaleTo(scales[index] * left)
					model:PivotTo(place * CFrame.Angles(0, side * (time * 0.4 - 0.5), 0))
				elseif model.Parent then
					model.Parent = nil
				end
			end
			stage.tremble = share ^ 5 * 0.3
			stage.push = share ^ 2 * 14
		end,
		finish = function()
			for index, model in models do
				model:Destroy()
				local theme = stage.themes[index]
				Kit.wave(stage, Vector3.zero, theme.glow, 60 + index * 30, 0.5 + index * 0.2)
			end
			Kit.flash(stage, WHITE, 0.55)
			Kit.boom("thunder", 0.8)
			Kit.hit(stage, 0.8)
		end,
	}
end

local function buildGalaxy(folder: Folder, theme: Theme, random: Random): Rig
	local rig = Kit.rig(folder)
	local hot = theme.glow:Lerp(WHITE, 0.6)
	Kit.attach(rig, Vector3.one * 4.5, CFrame.identity, hot, true)
	for i = 1, 3 do
		local halo = Kit.attach(rig, Vector3.one * (4.5 + i * 2), CFrame.identity, theme.glow, true)
		halo.Transparency = 0.66 + i * 0.09
	end
	for arm = 0, 1 do
		for i = 1, 95 do
			local share = i / 95
			local loose = 0.25 + share * 0.9
			local angle = arm * math.pi + share * 5.4 + random:NextNumber(-0.14, 0.14)
			local radius = 3 + share * 15 + random:NextNumber(-loose, loose)
			local lift = random:NextNumber(-0.7, 0.7) * (1.2 - share)
			local at = Vector3.new(math.cos(angle) * radius, lift, math.sin(angle) * radius)
			local tint = hot:Lerp(theme.accent, math.min(share * 1.6, 1))
			local size = random:NextNumber(0.3, 1.05) * (1.25 - share * 0.6)
			Kit.attach(rig, Vector3.one * size, CFrame.new(at), tint, true)
		end
	end
	local disc = Kit.attach(rig, Vector3.new(30, 0.5, 30), CFrame.identity, BLACK)
	disc.Transparency = 1
	Kit.emitter(disc, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(theme.accent:Lerp(theme.glow, 0.5)),
		Rate = 40,
		Lifetime = NumberRange.new(1, 1.6),
		Speed = NumberRange.new(0, 0.5),
		LockedToPart = true,
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(7, 9),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.3, 0.76),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	return rig
end

local function bang(stage: Stage)
	Kit.flash(stage, WHITE, 0.9)
	Kit.impact(stage, 0.3)
	Kit.speedLines(stage.root, stage.themes[1].glow)
	Kit.boom("bang", 1)
	Kit.boom("thunder", 1.2)
	Kit.hit(stage, 3)
	for index, theme in stage.themes do
		Kit.wave(stage, Vector3.zero, theme.glow, 190, 0.8 + index * 0.4)
	end
	local random = Random.new()
	Kit.burst(stage, Vector3.zero, 110, 115, function(i)
		local theme = stage.themes[i % 2 + 1]
		local tint = if i % 3 == 0 then theme.glow:Lerp(WHITE, 0.5) else theme.accent
		return Vector3.new(0.3, 0.3, random:NextNumber(1.5, 5)), tint
	end)
end

-- A galaxy for each parent; they circle each other and crash.
function Classics.galaxies(stage: Stage, seconds: number): Act
	local galaxies: { Rig } = {}
	local nextArc = 0
	return {
		seconds = seconds,
		begin = function()
			local random = Random.new()
			for _, theme in stage.themes do
				table.insert(galaxies, buildGalaxy(stage.folder, theme, random))
			end
			Kit.boom("charge", 1)
		end,
		update = function(share, time)
			local fall = share ^ 2.6
			local radius = 38 * (1 - fall)
			local turn = fall * 4 + share * 0.7
			for index, rig in galaxies do
				local side = if index == 1 then -1 else 1
				local at = Vector3.new(
					math.cos(turn) * radius * side,
					math.sin(turn) * radius * 0.45 * side,
					math.sin(turn) * radius * 0.5 * side + 12 * (1 - share)
				)
				rig.hub.CFrame = BASE
					* CFrame.new(at)
					* CFrame.Angles(math.rad(-52 + index * 14), 0, side * math.rad(24))
					* CFrame.Angles(0, -(time * 1.4 + share ^ 3 * 9), 0)
			end
			if time >= nextArc then
				nextArc = time + 0.1
				for index, theme in stage.themes do
					if theme.electric then
						local parts = galaxies[index].parts
						local a, b = parts[math.random(#parts)], parts[math.random(#parts)]
						Bolt.draw(a.Position, b.Position, {
							width = 0.25,
							color = theme.glow,
							seconds = 0.25,
							halo = true,
						})
					end
				end
			end
			stage.tremble = share ^ 6 * 0.7
			stage.push = share * 6
			stage.orbit = (share - 1) * 0.25
		end,
		finish = function()
			bang(stage)
		end,
	}
end

-- Nothing but the debris of the bang for a moment.
function Classics.pause(stage: Stage, seconds: number): Act
	return {
		seconds = seconds,
		begin = function()
			stage.tremble, stage.orbit, stage.push = 0, 0, 0
		end,
		update = function() end,
	}
end

-- What is left of both galaxies falls together into a black hole. It stays for the reveal.
function Classics.hole(stage: Stage, seconds: number): Act
	local radius = 8
	return {
		seconds = seconds,
		keep = true,
		begin = function()
			local a, b = stage.themes[1], stage.themes[2]
			stage.hole = true
			local hole = Kit.part(stage.folder, Vector3.one, BLACK, true)
			hole.CFrame = BASE
			local rings: { Rig } = {}
			for i = 1, 6 do
				local rig = Kit.rig(stage.folder)
				local heat = 1 - (i - 1) / 5 -- the innermost ring is white hot
				Kit.ring(rig, CFrame.identity, radius + 0.6 + i * 1.75, 1.35, {
					a.accent:Lerp(a.glow, heat):Lerp(BLACK, 0.55 * (1 - heat)),
					b.accent:Lerp(b.glow, heat):Lerp(BLACK, 0.55 * (1 - heat)),
				})
				table.insert(rings, rig)
			end
			-- Light bent around the hole, always facing the camera.
			local halo = Kit.rig(stage.folder)
			Kit.ring(halo, Kit.UPRIGHT, radius + 0.5, 0.4, { WHITE, WHITE }, 60)
			Kit.ring(halo, Kit.UPRIGHT, radius + 1.2, 0.7, { a.glow, b.glow }, 60)
			local cloud = Kit.part(stage.folder, Vector3.one * 56, BLACK, true)
			cloud.Transparency = 1
			cloud.CFrame = BASE
			for _, theme in stage.themes do
				Kit.emitter(cloud, {
					Texture = Kit.SPARKLE,
					Color = ColorSequence.new(theme.glow, WHITE),
					Rate = 45,
					Lifetime = NumberRange.new(0.8, 1.1),
					Speed = NumberRange.new(24, 28),
					Shape = Enum.ParticleEmitterShape.Sphere,
					ShapeInOut = Enum.ParticleEmitterShapeInOut.Inward,
					ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface,
					Size = NumberSequence.new(1.1, 0.1),
				})
			end
			Kit.boom("collapse", 1)
			local since = os.clock()
			table.insert(stage.movers, function(now, flowed)
				local age = now - since
				local grown = Kit.smooth(0, 1, age)
				hole.Size = Vector3.one * math.max(radius * 2 * grown, 0.05)
				for i, rig in rings do
					local shown = Kit.smooth(0.2 + i * 0.11, 0.7 + i * 0.11, age)
					rig.hub.CFrame = BASE
						* CFrame.Angles(
							math.rad(-15 - 75 * stage.tilt),
							0,
							math.rad(11) * (1 - stage.tilt)
						)
						* CFrame.Angles(0, flowed * (3.4 - i * 0.42), 0)
					if shown < 1 or rig.parts[1].Transparency > 0 then
						Kit.fade(rig, 1 - shown)
					end
				end
				halo.hub.CFrame = BASE * CFrame.Angles(0, 0, flowed * 1.2)
				local dark = 1 - Kit.smooth(0.6, 1.1, age)
				if dark > 0 or halo.parts[1].Transparency > 0 then
					Kit.fade(halo, dark)
				end
			end)
		end,
		update = function(share)
			stage.tremble = share ^ 3 * 0.2
			stage.push = share * 4
			stage.orbit = (1 - share) * -0.2
		end,
	}
end

return Classics
