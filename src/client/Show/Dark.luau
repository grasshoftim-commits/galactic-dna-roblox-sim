--!strict
-- Scary scenes for the rare results: eyes in the dark, claws, a haunted heart, a giant in the fog.
-- Spooky like a ghost train: no blood, and the light never flickers.

local Types = require(game:GetService("ReplicatedStorage"):WaitForChild("Shared").Types)

local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Act = Kit.Act

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local FLOOR = -16

local Dark = {}

---------------------------------------------------------------------------
-- Eyes open in the dark, more and more. Then all of them close, and a huge pair is right here

type Eye = {
	rig: Rig,
	lids: { Part },
	pupil: Part,
	wide: number,
	high: number,
	side: number,
	from: number, -- share of the scene when it opens and closes
	to: number,
	blink: number,
}

local function buildEye(
	parent: Instance,
	at: Vector3,
	wide: number,
	side: number,
	color: Color3,
	core: Color3
): Eye
	local rig = Kit.rig(parent)
	rig.hub.CFrame = BASE * CFrame.new(at)
	local high, deep = wide * 0.62, wide * 0.05
	Kit.attach(rig, Vector3.new(wide, high, deep), CFrame.identity, color)
	local inner = Vector3.new(wide * 0.46, high, deep)
	Kit.attach(rig, inner, CFrame.new(0, 0, -deep), core)
	local pupil = Kit.attach(rig, Vector3.new(wide * 0.16, high, deep), CFrame.identity, BLACK)
	local lids: { Part } = {}
	for i = 1, 2 do
		lids[i] = Kit.attach(rig, Vector3.new(wide * 1.5, high * 1.3, deep), CFrame.identity, BLACK)
	end
	return {
		rig = rig,
		lids = lids,
		pupil = pupil,
		wide = wide,
		high = high,
		side = side,
		from = 0,
		to = 1,
		blink = math.random() * 3,
	}
end

-- open: 0 closed, 1 wide open; look: -1 to 1, where the pupil is.
local function setEye(eye: Eye, open: number, look: number, slit: number)
	local deep = eye.wide * 0.05
	local gap = open * eye.high * 0.42
	for i, lid in eye.lids do
		local up = if i == 1 then 1 else -1
		-- The upper lids slope towards the nose, that looks angry.
		local slope = eye.side * (if i == 1 then 0.3 else 0.52) * math.min(open * 1.5, 1)
		local lift = up * (gap + eye.high * 0.62)
		Kit.place(lid, CFrame.new(0, lift, -deep * 3) * CFrame.Angles(0, 0, slope))
	end
	eye.pupil.Size = Vector3.new(eye.wide * slit, eye.high, deep)
	Kit.place(eye.pupil, CFrame.new(look * eye.wide * 0.13, 0, -deep * 2))
end

function Dark.eyes(stage: Stage, seconds: number): Act
	local pairs_: { { Eye } } = {}
	local huge: { Eye } = {}
	local opened, shut, awake = 0, false, false
	return {
		seconds = seconds,
		begin = function()
			local random = Random.new()
			local spots = {
				Vector3.new(17, 7, 12),
				Vector3.new(-20, -4, 14),
				Vector3.new(2, 13, 24),
				Vector3.new(-9, -12, 6),
				Vector3.new(30, -9, 20),
				Vector3.new(-32, 13, 22),
				Vector3.new(11, -4, 20),
				Vector3.new(-11, 5, 26),
				Vector3.new(24, 19, 30),
				Vector3.new(-3, -5, 34),
			}
			for index, spot in spots do
				local theme = stage.themes[index % 2 + 1]
				local wide = random:NextNumber(3.4, 5.6)
				local pair: { Eye } = {}
				for _, side in { -1, 1 } do
					local at = spot + Vector3.new(side * wide * 0.72, 0, 0)
					local core = theme.glow:Lerp(WHITE, 0.55)
					local eye = buildEye(stage.folder, at, wide, side, theme.glow, core)
					eye.from = 0.04 + index * 0.045
					eye.to = 0.6
					eye.blink = index * 0.7
					table.insert(pair, eye)
				end
				table.insert(pairs_, pair)
			end
			for _, side in { -1, 1 } do
				local at = Vector3.new(side * 13, 1.5, -4)
				local core = stage.color:Lerp(WHITE, 0.4)
				table.insert(huge, buildEye(stage.folder, at, 21, side, stage.color, core))
			end
			for _, eye in huge do
				eye.rig.hub.CFrame += Vector3.new(0, -500, 0)
			end
			Kit.boom("whisper", 0.9)
		end,
		update = function(share, time)
			local look = math.sin(time * 1.7)
			for index, pair in pairs_ do
				for _, eye in pair do
					local open = Kit.overshoot((share - eye.from) / 0.05)
					if share < eye.from then
						open = 0
					end
					local blink = (time + eye.blink) % 2.4
					if blink < 0.16 then
						open *= math.abs(blink / 0.08 - 1)
					end
					open *= 1 - Kit.smooth(eye.to, eye.to + 0.025, share)
					setEye(eye, open, look, 0.16)
				end
				if index > opened and share >= pair[1].from then
					opened = index
					Kit.boom("tick", 0.5)
				end
			end
			if not shut and share > 0.6 then
				shut = true
				Kit.boom("heart", 1.2)
			end
			if share > 0.7 then
				if not awake then
					awake = true
					for _, eye in huge do
						eye.rig.hub.CFrame += Vector3.new(0, 500, 0)
					end
					Kit.boom("growl", 1.3)
					Kit.hit(stage, 0.8)
				end
				local open = Kit.smooth(0.7, 0.78, share)
				local slit = 0.34 - Kit.smooth(0.8, 0.88, share) * 0.24
				for _, eye in huge do
					setEye(
						eye,
						open,
						math.sin(time * 2.3) * 0.5 * (1 - Kit.smooth(0.82, 0.9, share)),
						slit
					)
				end
			end
			stage.tremble = Kit.smooth(0.75, 1, share) * 0.35
			stage.push = Kit.smooth(0, 0.6, share) * 5 + Kit.smooth(0.78, 1, share) * 11
			stage.orbit = math.sin(share * 5) * 0.06
		end,
		finish = function()
			Kit.impact(stage, 0.3)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.6), 0.6)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("roar", 1.4)
			Kit.boom("bang", 0.8)
			Kit.hit(stage, 2.6)
			Kit.wave(stage, Vector3.zero, stage.color, 120, 0.8)
		end,
	}
end

---------------------------------------------------------------------------
-- Claws tear the wall between you and the creature

local PLATE_X, PLATE_Y = 11, 8
local WALL_Z = -10
local GASH_STEPS = 12

type Gash = {
	parts: { Part }, -- the light inside
	rims: { Part }, -- the dark edge around it
	a: Vector3,
	b: Vector3,
	bow: Vector3,
	wide: number,
}
type Swipe = { at: number, gashes: { Gash }, claws: { Rig }, heard: boolean }

local function gashPoint(gash: Gash, share: number): Vector3
	return gash.a:Lerp(gash.b, share) + gash.bow * math.sin(share * math.pi)
end

function Dark.claws(stage: Stage, seconds: number): Act
	local plates: { BasePart } = {}
	local homes: { Vector3 } = {}
	local swipes: { Swipe } = {}
	local TEAR = 0.075
	return {
		seconds = seconds,
		begin = function()
			for column = -5, 5 do
				for row = -4, 4 do
					local shade = 0.75 + (column * 3 + row * 5) % 4 * 0.12
					local tint = BLACK:Lerp(Color3.fromRGB(44, 48, 72), shade)
					local plate = Kit.part(
						stage.folder,
						Vector3.new(PLATE_X - 0.22, PLATE_Y - 0.22, 1.6),
						tint
					)
					plate.Material = Enum.Material.Metal
					plate.Color = tint
					table.insert(plates, plate)
					table.insert(homes, Vector3.new(column * PLATE_X, row * PLATE_Y, WALL_Z))
				end
			end
			-- Its light shines through the joints of the wall.
			local behind = Kit.part(stage.folder, Vector3.new(130, 80, 0.2), stage.color)
			behind.CFrame = BASE * CFrame.new(0, 0, WALL_Z + 1.4)
			Kit.lamp(stage.folder, Vector3.new(-12, 14, -34), WHITE, 60, 2.5)
			local ways = {
				{ at = 0.16, a = Vector3.new(-25, 19, 0), b = Vector3.new(12, -17, 0) },
				{ at = 0.38, a = Vector3.new(26, 18, 0), b = Vector3.new(-12, -18, 0) },
				{ at = 0.62, a = Vector3.new(-6, 24, 0), b = Vector3.new(6, -24, 0) },
			}
			for index, way in ways do
				local swipe: Swipe = { at = way.at, gashes = {}, claws = {}, heard = false }
				local along = (way.b - way.a).Unit
				local across = Vector3.new(-along.Y, along.X, 0)
				for i = 1, 4 do
					local shift = across * (i - 2.5) * 7 + along * math.abs(i - 2.4) * -2.5
					local gash: Gash = {
						parts = {},
						rims = {},
						a = way.a + shift,
						b = way.b + shift,
						bow = across * (if index == 2 then -4 else 4),
						wide = 1.2 + index * 0.25 - math.abs(i - 2.5) * 0.25,
					}
					for step = 1, GASH_STEPS do
						local rim = stage.color:Lerp(BLACK, 0.82)
						gash.parts[step] = Kit.part(stage.folder, Vector3.one, stage.color)
						gash.rims[step] = Kit.part(stage.folder, Vector3.one, rim)
						gash.parts[step].Transparency, gash.rims[step].Transparency = 1, 1
					end
					table.insert(swipe.gashes, gash)
					-- The claw itself: tapering blocks with a glowing tip.
					local claw = Kit.rig(stage.folder)
					local place = CFrame.identity
					for piece = 1, 5 do
						local wide = 3.4 - piece * 0.5
						place = place * CFrame.Angles(0.26, 0, 0)
						local tint = if piece == 1
							then stage.color
							else stage.themes[2].main:Lerp(BLACK, 0.3 + piece * 0.08)
						local size = Vector3.new(0.7 + piece * 0.6, 0.7 + piece * 0.6, wide)
						Kit.solid(claw, size, place * CFrame.new(0, 0, -wide / 2), tint)
						place = place * CFrame.new(0, 0, -wide + 0.3)
					end
					claw.parts[1].Material = Enum.Material.Neon
					claw.parts[1].Color = Kit.dim(stage.color)
					claw.hub.CFrame = BASE * CFrame.new(0, 300, 0)
					table.insert(swipe.claws, claw)
				end
				table.insert(swipes, swipe)
			end
			Kit.boom("growl", 0.7)
		end,
		update = function(share, time)
			local bulge = Kit.smooth(0.74, 1, share)
			local places: { CFrame } = {}
			for i, home in homes do
				local near = math.exp(-(home.X ^ 2 + home.Y ^ 2) / 500)
				local shake = math.noise(time * 9, i) * bulge
				local jump = 0
				for _, swipe in swipes do
					local since = share - swipe.at
					if since > 0 and since < 0.1 then
						jump += math.sin(since * 60) * (0.1 - since) * 7
					end
				end
				local at = home + Vector3.new(0, 0, -near * bulge * 9 - near * jump)
				places[i] = BASE
					* CFrame.new(at)
					* CFrame.Angles(shake * 0.35, shake * 0.5, shake * 0.1)
			end
			workspace:BulkMoveTo(plates, places, Enum.BulkMoveMode.FireCFrameChanged)
			for _, swipe in swipes do
				local way = (share - swipe.at) / TEAR
				if way <= 0 then
					continue
				end
				if not swipe.heard then
					swipe.heard = true
					Kit.boom("tear", 1.1)
					Kit.hit(stage, 1.2)
				end
				local open = 1 + Kit.smooth(0, 0.12, share - swipe.at) * 0.5 + bulge * 0.9
				-- A finished gash stands still until the wall bulges.
				local still = share - swipe.at > 0.16 and bulge == 0
				for i, gash in swipe.gashes do
					for step, part in gash.parts do
						local from, to = (step - 1) / GASH_STEPS, step / GASH_STEPS
						if from > way or still then
							break
						end
						local a, b = gashPoint(gash, from), gashPoint(gash, to)
						local thick = math.sin((from + to) / 2 * math.pi) * gash.wide * open
						local front = Vector3.new(0, 0, WALL_Z - 1.2 - bulge * 9)
						part.Transparency = 0
						local long = (b - a).Magnitude + 0.35
						local place = BASE
							* CFrame.lookAt((a + b) / 2 + front, b + front, Vector3.zAxis)
						part.Size = Vector3.new(math.max(thick, 0.12), 0.3, long)
						part.CFrame = place
						local rim = gash.rims[step]
						rim.Transparency = 0
						rim.Size = Vector3.new(thick + 0.9, 0.2, long)
						rim.CFrame = place * CFrame.new(0, 0.2, 0)
					end
					local claw = swipe.claws[i].hub
					if way < 1.7 then
						local at = gashPoint(gash, way) + Vector3.new(0, 0, WALL_Z - 1)
						-- The arm comes from behind the camera, bent against the way it tears.
						local back = (gash.a - gash.b).Unit
						claw.CFrame = BASE
							* CFrame.lookAt(at, at + Vector3.new(0, 0, -1) + back * 0.5, back)
					elseif claw.Position.Y < BASE.Position.Y + 200 then
						claw.CFrame = BASE * CFrame.new(0, 300, 0)
					end
				end
			end
			stage.tremble = 0.03 + bulge * 0.5
			stage.push = share * 4
			stage.orbit = math.sin(share * 4) * 0.08
		end,
		finish = function()
			Kit.impact(stage, 0.3)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.6), 0.5)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("steel", 1.2)
			Kit.boom("roar", 1.3)
			Kit.boom("bang", 0.9)
			Kit.hit(stage, 3)
			local random = Random.new()
			Kit.burst(stage, Vector3.new(0, 0, WALL_Z), 70, 90, function(i)
				if i % 4 == 0 then
					return Vector3.new(0.4, 0.4, 4), stage.color
				end
				local size = Vector3.new(random:NextNumber(2, 7), random:NextNumber(2, 5), 1.2)
				return size, Color3.fromRGB(40, 44, 66), Enum.Material.Metal
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- A heart of bricks beats faster and faster, with every beat the ghosts come closer

local HEART = {
	".##.##.",
	"#######",
	"#######",
	".#####.",
	"..###..",
	"...#...",
}
local CELL = 2.7
local LINE_PIECES = 90

type Ghost = { rig: Rig, angle: number, height: number, turn: number }

local function buildGhost(parent: Instance, color: Color3): Rig
	local rig = Kit.rig(parent)
	local skin = color:Lerp(WHITE, 0.35)
	Kit.attach(rig, Vector3.new(5, 5, 4), CFrame.new(0, 0, 0), skin)
	Kit.attach(rig, Vector3.new(4, 1.4, 3), CFrame.new(0, 3, 0), skin)
	for i = -1, 1 do
		local long = if i == 0 then 1.4 else 2.4
		Kit.attach(rig, Vector3.new(1.4, long, 3.4), CFrame.new(i * 1.8, -2.4 - long / 2, 0), skin)
	end
	for _, side in { -1, 1 } do
		local brow = CFrame.new(side * 1.2, 0.8, -2.1) * CFrame.Angles(0, 0, side * 0.3)
		Kit.attach(rig, Vector3.new(1.2, 1.7, 0.3), brow, BLACK)
		local arm = CFrame.new(side * 3.1, -0.4, -1.6) * CFrame.Angles(0.5, 0, 0)
		Kit.attach(rig, Vector3.new(1.3, 1.3, 3.4), arm, skin)
	end
	Kit.attach(rig, Vector3.new(1.5, 1.5, 0.3), CFrame.new(0, -1.3, -2.1), BLACK)
	return rig
end

function Dark.heart(stage: Stage, seconds: number): Act
	local heart: Rig
	local spots: { Vector3 } = {}
	local ghosts: { Ghost } = {}
	local line: { BasePart } = {}
	local beats: { number } = {}
	local beaten = 0
	local FLAT = seconds * 0.8 -- it stops
	local LAST = seconds * 0.95 -- and beats once more
	return {
		seconds = seconds,
		begin = function()
			local time, gap = 0.25, 0.95
			while time < FLAT do
				table.insert(beats, time)
				time += gap
				gap = math.max(gap * 0.84, 0.36)
			end
			table.insert(beats, LAST)
			heart = Kit.rig(stage.folder)
			for row, text in HEART do
				for column = 1, #text do
					if text:sub(column, column) == "#" then
						for depth = -1, 1 do
							-- The outer layers are smaller, that makes it round.
							local edge = row == 1 or row >= 5 or column == 1 or column == #text
							if depth ~= 0 and edge then
								continue
							end
							local at = Vector3.new(4 - column, 3.5 - row, depth) * CELL
							local tint = stage.color
							Kit.attach(heart, Vector3.one * (CELL - 0.12), CFrame.new(at), tint)
							table.insert(spots, at)
						end
					end
				end
			end
			for i = 1, 8 do
				local theme = stage.themes[i % 2 + 1]
				table.insert(ghosts, {
					rig = buildGhost(stage.folder, theme.glow),
					angle = i / 8 * TAU + 0.2,
					height = math.sin(i * 2.6) * 5,
					turn = i * 1.3,
				})
			end
			for i = 1, LINE_PIECES do
				line[i] = Kit.part(stage.folder, Vector3.new(1.35, 1.1, 0.3), stage.themes[2].glow)
			end
		end,
		update = function(share, time)
			while beats[beaten + 1] and time >= beats[beaten + 1] do
				beaten += 1
				local power = beaten / #beats
				Kit.boom("heart", 0.9 + power * 0.7)
				Kit.hit(stage, 0.3 + power * 0.5)
			end
			local since = if beaten > 0 then time - beats[beaten] else 1
			-- Two thumps, as a real heart does.
			local pulse = math.exp(-9 * since)
				+ (if since > 0.16 then 0.6 * math.exp(-9 * (since - 0.16)) else 0)
			local dead = time > FLAT + 0.15 and time < LAST
			local size = 1 + pulse * 0.24 + (if time >= LAST then (time - LAST) * 2 else 0)
			local dark = if dead then 0.8 else 0.32 * (1 - math.min(pulse, 1))
			for i, part in heart.parts do
				part.Size = Vector3.one * (CELL - 0.12) * size
				Kit.place(part, CFrame.new(spots[i] * size))
				local shade = math.min(dark + i * 7 % 5 * 0.08, 0.95)
				part.Color = Kit.dim(stage.color:Lerp(BLACK, shade))
			end
			heart.hub.CFrame = BASE * CFrame.Angles(0, math.sin(time * 1.1) * 0.35, 0)

			local closer = beaten / #beats
			for _, ghost in ghosts do
				-- They move only while it is dark and stand still when the heart glows.
				local reach = 40 - closer * 19 - math.min(since, 0.3) * 6
				local angle = ghost.angle + beaten * 0.22 + math.min(since, 0.3) * 0.6
				local at = Vector3.new(
					math.cos(angle) * reach,
					ghost.height + math.sin(time * 2 + ghost.turn) * 1.2,
					math.sin(angle) * reach * 0.55
				)
				ghost.rig.hub.CFrame = BASE
					* CFrame.lookAt(at, Vector3.new(at.X * 0.3, 1, -30))
					* CFrame.Angles(0, 0, math.sin(time * 3 + ghost.turn) * 0.12)
				local hidden = if dead or time >= LAST
					then 1
					else math.clamp(0.88 - pulse * 0.75 - closer * 0.25, 0.1, 1)
				Kit.fade(ghost.rig, if beaten == 0 then 1 else hidden)
			end

			local places: { CFrame } = {}
			for i, _ in line do
				local x = (LINE_PIECES / 2 - i) * 1.3
				local age = since - i * 0.004
				local wave = 0
				if beaten > 0 and age > 0 and not dead then
					local swing = math.abs(i - LINE_PIECES / 2)
					wave = math.sin(age * 34 - swing * 0.35) * math.exp(-7 * age) * 9
				end
				places[i] = BASE * CFrame.new(x, -1 + wave, 15)
			end
			workspace:BulkMoveTo(line, places, Enum.BulkMoveMode.FireCFrameChanged)
			stage.tremble = if dead then 0 else closer * 0.12
			stage.push = share * 7
			stage.tone.Saturation = if dead then -0.7 else 0
		end,
		finish = function()
			stage.tone.Saturation = 0
			Kit.impact(stage, 0.3)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.5), 0.6)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("bang", 1)
			Kit.boom("roar", 0.9)
			Kit.hit(stage, 2.6)
			Kit.wave(stage, Vector3.zero, stage.color, 130, 0.8)
			Kit.burst(stage, Vector3.zero, 80, 80, function(i)
				local theme = stage.themes[i % 2 + 1]
				return Vector3.one * (1 + i % 3 * 0.7),
					if i % 3 == 0 then theme.glow else stage.color
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- The shadow of the creature stomps through the fog, as high as a house

local function blacken(model: Model)
	for _, item in model:GetDescendants() do
		if item:IsA("ParticleEmitter") or item:IsA("Light") or item:IsA("SurfaceAppearance") then
			item:Destroy()
		elseif item:IsA("BasePart") then
			if item:IsA("MeshPart") then
				item.TextureID = ""
			end
			item.Color = BLACK
			item.Material = Enum.Material.Neon -- black neon stays black in every light
			item.Reflectance = 0
		end
	end
end

function Dark.giant(stage: Stage, seconds: number, def: Types.CreatureDef): Act
	local model: Model
	local feet = 0 -- height of the pivot above the ground
	local fog: { ParticleEmitter } = {}
	local moon: { Part } = {}
	local stepped = 0
	local roared = false
	local STEPS = math.clamp(math.round(seconds * 0.75), 4, 8)
	return {
		seconds = seconds,
		begin = function()
			for i, size in { 70, 88, 110 } do
				local tint = stage.color:Lerp(WHITE, if i == 1 then 0.35 else 0)
				local disc = Kit.part(stage.folder, Vector3.new(0.2, size, size), tint)
				disc.Shape = Enum.PartType.Cylinder
				disc.Transparency = ({ 0.1, 0.55, 0.78 })[i]
				disc.CFrame = BASE * CFrame.new(0, 12, 118 + i) * CFrame.Angles(0, math.rad(90), 0)
				moon[i] = disc
			end
			local ground = Kit.part(stage.folder, Vector3.new(300, 1, 200), BLACK)
			ground.CFrame = BASE * CFrame.new(0, FLOOR - 0.5, 60)
			local sculpts
			model, sculpts = Kit.creature(stage.folder, def, nil, 40)
			CreatureModel.chunky(sculpts)
			-- Tall creatures must fit on the screen as well.
			model:ScaleTo(model:GetScale() * math.min(1, 34 / model:GetExtentsSize().Y))
			blacken(model)
			local box, size = model:GetBoundingBox()
			feet = model:GetPivot().Position.Y - (box.Position.Y - size.Y / 2)
			for i, z in { 8, 40, 80 } do
				local bank = Kit.part(stage.folder, Vector3.new(130, 14, 8), BLACK)
				bank.Transparency = 1
				bank.CFrame = BASE * CFrame.new(0, FLOOR + 5, z)
				local cloud = Kit.emitter(bank, {
					Texture = Kit.SMOKE,
					Color = ColorSequence.new(stage.color:Lerp(Color3.fromRGB(120, 125, 150), 0.6)),
					LightEmission = 0.35,
					Rate = 26,
					Lifetime = NumberRange.new(2.4, 3.6),
					Speed = NumberRange.new(1, 4),
					Rotation = NumberRange.new(0, 360),
					RotSpeed = NumberRange.new(-14, 14),
					Size = NumberSequence.new(20 + i * 3, 30 + i * 4),
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(0.25, 0.62),
						NumberSequenceKeypoint.new(1, 1),
					}),
				})
				cloud:Emit(26)
				fog[i] = cloud
			end
			Kit.boom("whisper", 0.8)
		end,
		update = function(share, time)
			local walk = math.clamp(share / 0.78, 0, 1) * STEPS
			local done = math.floor(walk)
			if done > stepped then
				stepped = done
				Kit.boom("stomp", 0.6 + done / STEPS * 0.8)
				Kit.hit(stage, 0.4 + done / STEPS * 1.1)
			end
			local part = walk % 1
			local way = (done + Kit.smooth(0.35, 1, part)) / STEPS
			local loom = Kit.smooth(0.8, 0.95, share)
			local lift = math.sin(Kit.smooth(0.35, 1, part) * math.pi) * 2.4 * (1 - loom)
			local lean = if done % 2 == 0 then 1 else -1
			if not roared and share > 0.84 then
				roared = true
				Kit.boom("roar", 1.5)
				Kit.hit(stage, 1.5)
			end
			model:PivotTo(
				BASE
					* CFrame.new(
						lean * math.sin(part * math.pi) * 1.5,
						FLOOR + feet + lift - loom * 3,
						94 - way * 66 - loom * 14
					)
					* CFrame.Angles(
						loom * -0.12 + math.sin(time * 34) * 0.012 * loom,
						math.sin(time * 0.9) * 0.25 * (1 - loom) + 0.25,
						lean * math.sin(part * math.pi) * 0.05
					)
			)
			for i, disc in moon do
				local size = ({ 70, 88, 110 })[i] * (1 + loom * 0.25)
				disc.Size = Vector3.new(0.2, size, size)
			end
			for _, cloud in fog do
				cloud.Rate = 26 * (1 - loom)
			end
			stage.tremble = 0.03 + loom * 0.5
			stage.push = share * 6
			stage.orbit = math.sin(share * 3) * 0.05
		end,
		finish = function()
			Kit.impact(stage, 0.35)
			Kit.flash(stage, stage.color:Lerp(WHITE, 0.5), 0.7)
			Kit.speedLines(stage.root, stage.color)
			Kit.boom("bang", 1.2)
			Kit.boom("thunder", 0.9)
			Kit.hit(stage, 3)
			Kit.wave(stage, Vector3.zero, stage.color, 150, 0.9)
		end,
	}
end

return Dark
