--!strict
-- Short scenes for the everyday results: test tubes, an egg and a box of falling bricks.

local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Act = Kit.Act

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local GLASS = Color3.fromRGB(200, 230, 255)
local METAL = Color3.fromRGB(38, 42, 62)
local CYLINDER = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.rad(90)) -- the axis of a cylinder is X

local Gentle = {}

---------------------------------------------------------------------------
-- Two test tubes are poured together until the flask boils over

local TUBE, FLASK = 13, 13 -- heights
local FLASK_AT = Vector3.new(0, -8, 0)
local DROPS = 16

function Gentle.tubes(stage: Stage, seconds: number): Act
	local tubes: { Rig } = {}
	local fills: { Part } = {}
	local drops: { { Part } } = {}
	local liquid: Part
	local boiling: ParticleEmitter
	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, stage.themes[1].accent)
			for index, theme in stage.themes do
				local rig = Kit.rig(stage.folder)
				local fill = Kit.attach(rig, Vector3.new(TUBE - 1, 3.4, 3.4), STANDING, theme.glow)
				fill.Shape = CYLINDER
				local glass =
					Kit.solid(rig, Vector3.new(TUBE, 4.4, 4.4), STANDING, GLASS, nil, CYLINDER)
				glass.Transparency = 0.72
				for _, y in { TUBE / 2, -TUBE / 2 } do
					local cap = CFrame.new(0, y, 0) * STANDING
					Kit.solid(rig, Vector3.new(0.9, 5.2, 5.2), cap, METAL, nil, CYLINDER)
				end
				local mark = CFrame.new(0, 0, -2.4)
				for i = -1, 1 do
					Kit.attach(
						rig,
						Vector3.new(1.4, 0.3, 0.2),
						mark * CFrame.new(0, i * 2.4, 0),
						WHITE
					)
				end
				tubes[index], fills[index] = rig, fill
				drops[index] = {}
				for i = 1, DROPS do
					local tint = theme.glow:Lerp(theme.accent, i % 3 / 3)
					drops[index][i] = Kit.part(stage.folder, Vector3.one * 1.7, tint, true)
					drops[index][i].Transparency = 1
				end
			end
			local flask = Kit.rig(stage.folder)
			flask.hub.CFrame = BASE * CFrame.new(FLASK_AT)
			local glass =
				Kit.solid(flask, Vector3.new(FLASK, 12, 12), STANDING, GLASS, nil, CYLINDER)
			glass.Transparency = 0.75
			for _, y in { FLASK / 2, -FLASK / 2 } do
				local ring = CFrame.new(0, y, 0)
				Kit.ring(flask, ring, 5.7, 0.9, { stage.color, WHITE }, 28)
			end
			local foot = CFrame.new(0, -FLASK / 2 - 0.9, 0) * STANDING
			Kit.solid(flask, Vector3.new(1.4, 15, 15), foot, METAL, nil, CYLINDER)
			for i = 1, 10 do
				local turn = CFrame.Angles(0, i / 10 * TAU, 0)
				local spot = CFrame.new(0, -FLASK / 2 - 0.9, 0) * turn * CFrame.new(0, 0, -7.5)
				Kit.attach(flask, Vector3.new(1.6, 0.5, 0.4), spot, stage.color)
			end
			liquid = Kit.part(stage.folder, Vector3.new(0.5, 11, 11), stage.color)
			liquid.Shape = CYLINDER
			boiling = Kit.emitter(liquid, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(WHITE, stage.color),
				Rate = 0,
				Lifetime = NumberRange.new(0.4, 0.9),
				Speed = NumberRange.new(5, 12),
				EmissionDirection = Enum.NormalId.Right,
				SpreadAngle = Vector2.new(25, 25),
				Size = NumberSequence.new(1.6, 0.3),
			})
			Kit.boom("pour", 1)
		end,
		update = function(share, time)
			local tilt = Kit.smooth(0, 0.28, share) * math.rad(112)
			local poured = Kit.smooth(0.2, 0.85, share)
			local level = 0.6 + poured * (FLASK - 1.6)
			for index, rig in tubes do
				local side = if index == 1 then 1 else -1
				local wobble = math.sin(time * 9 + index) * 0.03
				rig.hub.CFrame = BASE
					* CFrame.new(side * (2.6 + 6.5 * math.sin(tilt)), 11 + 4 * (1 - share), 0)
					* CFrame.Angles(0, 0, side * (tilt + wobble))
				-- What is left gathers at the mouth.
				local left = math.max((TUBE - 1) * (1 - poured), 0.05)
				fills[index].Size = Vector3.new(left, 3.4, 3.4)
				local rest = (TUBE - 1 - left) / 2 * (Kit.smooth(0.1, 0.28, share) * 2 - 1)
				Kit.place(fills[index], CFrame.new(0, rest, 0) * STANDING)
				local mouth = Vector3.new(side * 2.6, 9 + 4 * (1 - share), 0)
				local surface = FLASK_AT.Y - FLASK / 2 + level
				for i, drop in drops[index] do
					local fall = (time * 2.2 + i / DROPS) % 1
					local from = 0.2 + fall * 0.08
					drop.Transparency = if share > from and share < 0.86 then 0 else 1
					local y = mouth.Y + (surface - mouth.Y) * fall ^ 1.8
					drop.CFrame = BASE
						* CFrame.new(mouth.X * (1 - fall * 0.55), y, math.sin(i * 2.4) * 0.5)
				end
			end
			local a, b = stage.themes[1].glow, stage.themes[2].glow
			local mixed = a:Lerp(b, 0.5 + 0.5 * math.sin(time * 6 + share * 20))
			liquid.Color = Kit.dim(mixed:Lerp(stage.color, Kit.smooth(0.5, 0.95, share)))
			liquid.Size = Vector3.new(level, 11, 11)
			liquid.CFrame = BASE
				* CFrame.new(FLASK_AT + Vector3.new(0, (level - FLASK) / 2, 0))
				* STANDING
			boiling.Rate = 10 + poured * 90
			stage.tremble = Kit.smooth(0.6, 1, share) * 0.25
			stage.push = share * 8
		end,
		finish = function()
			Kit.boom("glass", 0.9)
			Kit.boom("pop", 1)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.5), 0.5)
			Kit.hit(stage, 0.9)
			Kit.wave(stage, FLASK_AT, stage.color, 70, 0.7)
			Kit.burst(stage, FLASK_AT, 45, 50, function(i)
				local theme = stage.themes[i % 2 + 1]
				local size = Vector3.one * (0.6 + i % 4 * 0.35)
				return size, if i % 3 == 0 then stage.color else theme.glow
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- An egg of bricks; its shell flies off piece by piece

local CELL = 2.1
local EGG_LAYERS = 11
local EGG_AT = Vector3.new(0, -1, 0)
local SEAM = 6 -- the layer where it opens

local function eggRadius(layer: number): number
	local y = (layer - 0.5) / EGG_LAYERS * 2 - 1 -- -1 at the bottom, 1 on top
	return 4.3 * math.sqrt(math.max(1 - y * y, 0)) * (1 - y * 0.16)
end

function Gentle.egg(stage: Stage, seconds: number): Act
	local halves: { Rig } = {}
	local yolk: Part
	local loose: { Part } = {}
	local cracks = 0
	local CRACKS = 4
	local random = Random.new()
	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, stage.themes[1].accent)
			local a, b = stage.themes[1], stage.themes[2]
			halves = { Kit.rig(stage.folder), Kit.rig(stage.folder) }
			for layer = 1, EGG_LAYERS do
				local radius = eggRadius(layer)
				for x = -5, 5 do
					for z = -5, 5 do
						local far = math.sqrt(x * x + z * z)
						if
							far > radius
							or far < radius - 1.25 and layer > 1 and layer < EGG_LAYERS
						then
							continue
						end
						-- Spots of one parent on the colour of the other.
						local spot = math.noise(x * 0.42 + 7, layer * 0.42, z * 0.42) > 0.1
						local tint = if spot then b.accent else a.main:Lerp(WHITE, 0.25)
						tint = tint:Lerp(BLACK, 0.12 + (x + layer + z) % 2 * 0.14)
						local zigzag = (x + z) % 2
						local rig = if layer + zigzag > SEAM then halves[2] else halves[1]
						local at = Vector3.new(x, layer - EGG_LAYERS / 2, z) * CELL
						local size = Vector3.new(CELL - 0.06, CELL - 0.06, CELL - 0.06)
						local brick = Kit.solid(rig, size, CFrame.new(at), tint)
						if z < 0 and math.abs(layer - SEAM) <= 3 then
							table.insert(loose, brick)
						end
					end
				end
			end
			random:Shuffle(loose)
			yolk = Kit.part(stage.folder, Vector3.one * 12, stage.color:Lerp(WHITE, 0.3), true)
			Kit.lamp(stage.folder, Vector3.new(-14, 14, -28), WHITE, 60, 1.5)
		end,
		update = function(share, time)
			local grown = Kit.overshoot(share / 0.16)
			-- Rocks harder before every crack.
			local beat = share * (CRACKS + 1)
			local rock = math.sin(time * 22) * (beat % 1) ^ 3 * 0.17 * math.min(beat, 1)
			local open = Kit.smooth(0.84, 1, share)
			local foot = EGG_AT - Vector3.new(0, EGG_LAYERS * CELL / 2, 0)
			local frame = BASE
				* CFrame.new(foot + Vector3.new(0, (1 - grown) * -30, 0))
				* CFrame.Angles(0, math.sin(time) * 0.25, rock)
				* CFrame.new(EGG_AT - foot)
			halves[1].hub.CFrame = frame
			halves[2].hub.CFrame = frame
				* CFrame.new(open * 3, open * 15, 0)
				* CFrame.Angles(0, 0, open * -0.5)
			yolk.CFrame = frame
			yolk.Size = Vector3.one * (12 + math.sin(time * 14) * 0.5 + open * 8)
			local wanted = math.min(math.floor(beat), CRACKS)
			if wanted > cracks then
				cracks = wanted
				Kit.boom("crack", 0.7 + cracks * 0.15)
				Kit.hit(stage, 0.25 + cracks * 0.12)
				for _ = 1, 3 + cracks * 3 do
					local brick = table.remove(loose)
					if brick then
						local at = BASE:PointToObjectSpace(brick.Position)
						Kit.burst(stage, at, 2, 34, function()
							return Vector3.one * 1.2, brick.Color, Enum.Material.SmoothPlastic
						end)
						brick:Destroy()
					end
				end
			end
			stage.push = share * 9
			stage.orbit = math.sin(share * 3) * 0.18
		end,
		finish = function()
			Kit.boom("pop", 1.2)
			Kit.boom("crack", 1.2)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.6), 0.55)
			Kit.hit(stage, 1)
			Kit.wave(stage, EGG_AT, stage.color, 80, 0.7)
			Kit.burst(stage, EGG_AT, 46, 55, function(i)
				local theme = stage.themes[i % 2 + 1]
				local tint = if i % 2 == 0 then theme.accent else theme.main:Lerp(WHITE, 0.5)
				return Vector3.one * CELL * 0.8, tint, Enum.Material.SmoothPlastic
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- Bricks rain down and build a question mark

local MARK = {
	".###.",
	"##.##",
	"...##",
	"..##.",
	"..#..",
	".....",
	"..#..",
}
local BRICK = 3.6

type Falling = { hub: Part, goal: Vector3, from: Vector3, spin: Vector3, at: number, down: boolean }

function Gentle.bricks(stage: Stage, seconds: number): Act
	local bricks: { Falling } = {}
	local random = Random.new()
	local lastClick = 0
	return {
		seconds = seconds,
		begin = function()
			Kit.floor(stage, stage.themes[1].accent)
			local spots: { Vector3 } = {}
			for row = #MARK, 1, -1 do
				for column = 1, #MARK[row] do
					if MARK[row]:sub(column, column) == "#" then
						for depth = 0, 1 do
							-- Read from the camera, so the first column is on the +X side.
							local at = Vector3.new(3 - column, 4 - row, depth - 0.5) * BRICK
							table.insert(spots, at + Vector3.new(0, 1.5, 0))
						end
					end
				end
			end
			for index, goal in spots do
				local rig = Kit.rig(stage.folder)
				local theme = stage.themes[index % 2 + 1]
				local tint = if index % 3 == 0 then stage.color else theme.accent
				local size = Vector3.one * (BRICK - 0.1)
				Kit.solid(rig, size, CFrame.identity, tint)
				for _, side in { -1, 1 } do
					for _, front in { -1, 1 } do
						local stud = CFrame.new(side * 0.85, BRICK / 2 + 0.2, front * 0.85)
							* STANDING
						Kit.solid(rig, Vector3.new(0.5, 1.1, 1.1), stud, tint, nil, CYLINDER)
					end
				end
				local out = Vector3.new(random:NextNumber(-1, 1), random:NextNumber(0.4, 1), 0)
				table.insert(bricks, {
					hub = rig.hub,
					goal = goal,
					from = goal + out.Unit * 60 + Vector3.new(0, 0, random:NextNumber(-24, 10)),
					spin = random:NextUnitVector() * 7,
					at = 0.05 + (index - 1) / #spots * 0.6,
					down = false,
				})
			end
			Kit.lamp(stage.folder, Vector3.new(-14, 16, -28), WHITE, 60, 1.5)
		end,
		update = function(share, time)
			local squeeze = Kit.smooth(0.84, 1, share)
			for index, brick in bricks do
				local way = math.clamp((share - brick.at) / 0.14, 0, 1)
				local at = brick.from:Lerp(brick.goal, 1 - (1 - way) ^ 2)
				local spin = brick.spin * (1 - way)
				if way >= 1 and not brick.down then
					brick.down = true
					if time - lastClick > 0.07 then
						lastClick = time
						Kit.boom("click", 0.5 + index / #bricks * 0.4)
						Kit.hit(stage, 0.12)
					end
				end
				brick.hub.CFrame = BASE
					* CFrame.Angles(0, math.sin(time * 1.3) * 0.3 + squeeze ^ 2 * 7, 0)
					* CFrame.new(at * (1 - squeeze * 0.75))
					* CFrame.fromEulerAnglesXYZ(spin.X, spin.Y, spin.Z)
			end
			stage.tremble = squeeze * 0.3
			stage.push = share * 8
		end,
		finish = function()
			Kit.boom("pop", 1.2)
			Kit.boom("bang", 0.4)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.5), 0.5)
			Kit.hit(stage, 0.9)
			Kit.wave(stage, Vector3.zero, stage.color, 80, 0.7)
			Kit.burst(stage, Vector3.zero, 46, 60, function(i)
				local tint = if i % 3 == 0 then stage.color else stage.themes[i % 2 + 1].accent
				return Vector3.one * (1 + i % 3 * 0.6), tint, Enum.Material.SmoothPlastic
			end)
		end,
	}
end

return Gentle
