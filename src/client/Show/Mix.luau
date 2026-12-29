--!strict
-- How every fusion begins: the DNA of both parents comes together, brick by brick, while the server
-- is still working. There are four ways to do it, never the same one twice in a row. When the result
-- is there, everything shrinks into one block: the new creature is fused, but nobody knows it yet.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage

export type Mix = {
	act: Kit.Act,
	-- The result is known: the end begins now, or as soon as the shortest time is over.
	land: () -> (),
}

type Piece = {
	part: Part,
	side: number, -- 1 is the first parent, on the left of the screen
	share: number, -- height in the strand, 0 to 1
	home: CFrame, -- in the finished double helix
	alone: CFrame, -- in the DNA of its own parent
	luck: number,
}
type Way = {
	-- Where the DNA of one parent is; p runs from 0 to 1.
	base: (side: number, p: number, time: number) -> CFrame,
	-- How far a brick already belongs to the new DNA, 0 to 1.
	joined: (piece: Piece, p: number) -> number,
	arc: number, -- how high the bricks fly on their way
	hits: { number }, -- moments when something crashes
	camera: (stage: Stage, p: number, side: number) -> (),
}

local V = Vector3.new
local BASE, WHITE = Kit.BASE, Kit.WHITE
local FLOOR = Kit.FLOOR
local TAU = math.pi * 2
local SMOOTH, METAL = Enum.Material.SmoothPlastic, Enum.Material.Metal
local CYLINDER = Enum.PartType.Cylinder
local STANDING = CFrame.Angles(0, 0, math.rad(90))
local smooth = Kit.smooth

local STEPS = 22
local HEIGHT, RADIUS, TWIST = 19, 4.6, 1.35 * TAU
local BRICK = 1.5
local MIDDLE = 1 -- height of the DNA
local SHRINK = 0.45 -- seconds until all bricks are in the middle
local CLOSING = 1.75 -- seconds from there to the end
local WAIT_AT = 0.86 -- how far the mixing gets before the result is there

local Mix = {}

---------------------------------------------------------------------------
-- The four ways

local WAYS: { Way } = {
	-- A zip: from the bottom to the top the strands find each other.
	{
		base = function(side, _, time)
			return CFrame.new(side * 17, MIDDLE + math.sin(time * 1.6 + side) * 0.6, 0)
				* CFrame.Angles(0, time * 1.5 * side, side * 0.1)
		end,
		joined = function(piece, p)
			return smooth(0, 0.32, p * 1.12 - 0.12 - piece.share * 0.68)
		end,
		arc = 2.5,
		hits = { 0.2, 0.5, 0.8 },
		camera = function(stage, p, side)
			stage.orbit = side * (0.5 - p * 0.9)
			stage.lift = -9 + p * 14
			stage.push = p * 9
		end,
	},
	-- Two moons that circle closer and closer.
	{
		base = function(side, p, _)
			local angle = p ^ 1.8 * 17
			local far = 19 * (1 - smooth(0.1, 0.95, p) * 0.75)
			local turn = CFrame.Angles(0, angle, 0)
			return CFrame.new(0, MIDDLE, 0)
				* turn
				* CFrame.new(side * far, math.sin(angle) * 2 * side, 0)
				* CFrame.Angles(0, -angle * 2, side * 0.25)
		end,
		joined = function(piece, p)
			return smooth(0.62 + piece.luck * 0.12, 0.95, p)
		end,
		arc = 0,
		hits = { 0.62, 0.9 },
		camera = function(stage, p, side)
			stage.orbit = side * p * 0.7
			stage.lift = 20 - p * 16
			stage.push = -6 + p * 16
			stage.roll = side * math.sin(p * math.pi) * 0.12
		end,
	},
	-- Both lie on their sides and ram each other like bulls: twice in vain, then they break.
	{
		base = function(side, p, time)
			local rush = math.abs(math.cos(p * math.pi * 2.5)) * (1 - p * 0.35)
			return CFrame.new(side * (HEIGHT / 2 + rush * 17), MIDDLE, 0)
				* CFrame.Angles(time * 5 * side, 0, 0)
				* CFrame.Angles(0, 0, side * math.pi / 2)
		end,
		joined = function(piece, p)
			return smooth(0.6 + piece.luck * 0.1, 0.8 + piece.luck * 0.2, p)
		end,
		arc = 13,
		hits = { 0.2, 0.6 },
		camera = function(stage, p, side)
			stage.orbit = side * (-0.35 + p * 0.7)
			stage.lift = -5 + math.sin(p * math.pi) * 8
			stage.push = if p < 0.6 then 0 else 8
		end,
	},
	-- Brick by brick they are sucked through the air into the machine.
	{
		base = function(side, p, time)
			return CFrame.new(side * 21, MIDDLE - 2, 12)
				* CFrame.Angles(0, time * (1 + p * 7) * side, 0)
		end,
		joined = function(piece, p)
			local start = piece.luck * 0.68
			return smooth(start, start + 0.28, p)
		end,
		arc = 11,
		hits = { 0.3, 0.6, 0.85 },
		camera = function(stage, p, side)
			stage.orbit = side * (-0.8 + p * 1.2)
			stage.lift = 3 - p * 7
			stage.push = p * 13
			stage.zoom = 8 - p * 10
		end,
	},
}
local lastWay = math.random(#WAYS)

---------------------------------------------------------------------------

local function buildPieces(parent: Instance, stage: Stage): { Piece }
	local random = Random.new()
	local pieces: { Piece } = {}
	local function add(
		side: number,
		share: number,
		x: number,
		size: Vector3,
		color: Color3,
		shines: boolean,
		stud: boolean
	)
		local part = Kit.part(parent, size, color)
		if not shines then
			part.Material, part.Color, part.Reflectance = SMOOTH, color, 0.06
		end
		if stud then
			part.Shape = CYLINDER
		end
		local y = (share - 0.5) * HEIGHT
		table.insert(pieces, {
			part = part,
			side = side,
			share = share,
			home = CFrame.Angles(0, share * TWIST, 0) * CFrame.new(side * x, y, 0),
			alone = CFrame.Angles(0, share * TWIST * 1.4, 0) * CFrame.new(x * 0.62, y, 0),
			luck = random:NextNumber(),
		})
	end
	for step = 0, STEPS - 1 do
		local share = step / (STEPS - 1)
		for index, theme in { stage.themes[1], stage.themes[2] } do
			local side = if index == 1 then 1 else -1
			local color = if step % 2 == 0 then theme.accent else theme.glow
			add(side, share, RADIUS, V(BRICK, BRICK, BRICK * 1.3), color, false, false)
			local stud = V(0.4, BRICK * 0.62, BRICK * 0.62)
			add(side, share, RADIUS + BRICK / 2 + 0.2, stud, color, false, true)
			if step % 2 == 1 then
				local rung = V(RADIUS * 0.8, BRICK * 0.5, BRICK * 0.5)
				add(side, share, RADIUS * 0.45, rung, theme.glow, true, false)
			end
		end
	end
	return pieces
end

-- The ground belongs to both parents: on each side stand the rocks, towers, crystals or obelisks of
-- the planet its DNA comes from. In the middle is the mouth of the fusion machine.
local function buildPlace(parent: Instance, stage: Stage)
	local random = Random.new()
	local rig = Kit.rig(parent)
	for index, theme in { stage.themes[1], stage.themes[2] } do
		local side = if index == 1 then 1 else -1
		local realm = Realm.of(theme.planet)
		local ground = Kit.part(parent, V(210, 2, 320), realm.ground)
		ground.Material, ground.Color = realm.material, realm.ground:Lerp(Kit.BLACK, 0.35)
		ground.CFrame = BASE * CFrame.new(side * 105, FLOOR - 1, 90)
		for i = 0, 4 do
			local x = side * (36 + random:NextNumber(0, 6) + i * 4)
			local place = CFrame.new(x, FLOOR - 0.5, i * 25 + random:NextNumber(-4, 4))
				* CFrame.Angles(0, side * 0.3, 0)
			realm.build(rig, place, random:NextNumber(20, 34) + i * 4, random)
		end
		Kit.lamp(parent, V(side * 24, 6, -12), realm.glow, 60, 1.3)
		Kit.lamp(parent, V(side * 26, 12, 40), realm.hot, 60, 1.2)
		local line = Kit.part(parent, V(0.6, 0.3, 26), realm.glow)
		line.CFrame = BASE
			* CFrame.new(side * 18, FLOOR + 0.1, 0)
			* CFrame.Angles(0, math.pi / 2, 0)
	end
	local dark = Color3.fromRGB(38, 40, 58)
	local glow = stage.themes[1].glow:Lerp(stage.themes[2].glow, 0.5):Lerp(WHITE, 0.2)
	for i, wide in { 28, 23, 18 } do
		local place = CFrame.new(0, FLOOR + (i - 0.5) * 1.2, 0) * STANDING
		Kit.solid(rig, V(1.2, wide, wide), place, dark, METAL, CYLINDER)
		Kit.attach(rig, V(0.3, wide + 0.5, wide + 0.5), place, glow).Shape = CYLINDER
	end
end

-- The new creature is in here. Half of the block belongs to each parent.
local function buildBlock(parent: Instance, stage: Stage): Kit.Rig
	local rig = Kit.rig(parent)
	local size = 9
	for index, theme in { stage.themes[1], stage.themes[2] } do
		local side = if index == 1 then 1 else -1
		local place = CFrame.new(side * size / 4, 0, 0)
		local half =
			Kit.solid(rig, V(size / 2, size, size), place, theme.glow:Lerp(Kit.BLACK, 0.3), SMOOTH)
		half.Reflectance = 0.05
		for z = -1, 1, 2 do
			local spot = CFrame.new(side * size / 4, size / 2 + 0.5, z * size / 4) * STANDING
			Kit.solid(rig, V(1, 2.8, 2.8), spot, theme.glow:Lerp(Kit.BLACK, 0.3), SMOOTH, CYLINDER)
		end
	end
	for _, turn in { 0, math.pi / 2, math.pi, -math.pi / 2 } do
		local face = Kit.attach(
			rig,
			V(size, size, 0.1),
			CFrame.Angles(0, turn, 0) * CFrame.new(0, 0, -size / 2 - 0.08),
			WHITE
		)
		face.Transparency = 1
		local screen = Ui.new("SurfaceGui", {
			Face = Enum.NormalId.Front,
			LightInfluence = 0,
			PixelsPerStud = 20,
			SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
			Parent = face,
		})
		local mark = Ui.label("?", 170, {
			Font = Enum.Font.FredokaOne,
			Size = UDim2.fromScale(1, 1),
			TextColor3 = WHITE,
			TextXAlignment = Enum.TextXAlignment.Center,
			Parent = screen,
		})
		Ui.new("UIStroke", { Color = Color3.fromRGB(8, 8, 20), Thickness = 8, Parent = mark })
	end
	return rig
end

-- `expected`: seconds until the result will be there. `least`: seconds it takes at least.
function Mix.new(stage: Stage, expected: number, least: number): Mix
	local number = math.random(#WAYS - 1)
	if number >= lastWay then
		number += 1
	end
	lastWay = number
	local way = WAYS[number]

	local pieces: { Piece }
	local parts: { BasePart } = {}
	local block: Kit.Rig
	local title: Title.Handle?
	local trail: ParticleEmitter
	local time = 0
	local landed = false
	local closingAt: number? = nil -- when the bricks begin to shrink into the middle
	local reached, nextHit = 0, 1
	local fused = false
	local thrift = if UserInputService.TouchEnabled then 0.6 else 1
	local mirror = if stage.mirror then -1 else 1

	local function crash(power: number)
		local a, b = stage.themes[1], stage.themes[2]
		Kit.hit(stage, 0.7 + power)
		Kit.wave(stage, V(0, MIDDLE, 0), a.glow:Lerp(b.glow, 0.5), 45 + power * 40, 0.6)
		Kit.speedLines(stage.root, a.glow)
		Kit.burst(stage, V(0, MIDDLE, 0), math.round((12 + power * 16) * thrift), 40, function(i)
			local theme = if i % 2 == 0 then a else b
			return Vector3.one * (0.5 + i % 4 * 0.25),
				theme.glow,
				if i % 3 == 0 then SMOOTH else nil
		end)
		Score.play("hit", 0.45 + power * 0.3, 0.9 + power * 0.2)
		Score.play("charge", 0.5, 0.9 + power * 0.3)
	end

	local function fuse()
		fused = true
		for _, part in parts do
			part.Transparency = 1
		end
		trail.Enabled = false
		Kit.fade(block, 0)
		for _, part in block.parts do
			if part.Size.Z < 0.2 then
				part.Transparency = 1 -- only carries the question mark
			end
		end
		crash(1.2)
		Kit.flash(stage, WHITE, 0.45)
		Score.play("slam", 0.8)
		Score.play("bell", 0.7)
		local text = Title.new(stage.root)
		text.set("FUSIONIERT!", "NEUES PET", stage.themes[1].glow)
		title = text
	end

	local act: Kit.Act
	act = {
		seconds = math.huge,
		begin = function()
			local a, b = stage.themes[1], stage.themes[2]
			stage.sky = Realm.of(a.planet).sky:Lerp(Realm.of(b.planet).sky, 0.5)
			stage.glow = 0.8
			Score.bed("lab")
			Score.play("charge", 0.8)
			Score.rise(Realm.of(a.planet).rise, math.max(expected, least), 0.8)
			buildPlace(stage.folder, stage)
			pieces = buildPieces(stage.folder, stage)
			for i, piece in pieces do
				parts[i] = piece.part
			end
			block = buildBlock(stage.folder, stage)
			Kit.fade(block, 1)
			for _, screen in block.hub:GetDescendants() do
				if screen:IsA("SurfaceGui") then
					screen.Enabled = false
				end
			end
			local well = Kit.part(stage.folder, V(7, 14, 7), Kit.BLACK)
			well.Transparency = 1
			well.CFrame = BASE * CFrame.new(0, MIDDLE, 0)
			trail = Kit.emitter(well, {
				Texture = Kit.SPARKLE,
				Color = ColorSequence.new(a.glow, b.glow),
				Rate = 60 * thrift,
				Lifetime = NumberRange.new(0.5, 1.2),
				Speed = NumberRange.new(4, 16),
				SpreadAngle = Vector2.new(180, 180),
				Size = NumberSequence.new(1.5, 0),
			})
			stage.tremble = 0
			way.camera(stage, 0, mirror)
		end,
		update = function(_, now)
			local passed = math.max(now - time, 0)
			time = now
			-- Evenly up to the expected moment; then it waits, trembling, for the result.
			local pace = math.max(expected, least)
			local goal = if landed and time >= least then 1 else WAIT_AT
			if reached < goal then
				local speed = if goal == 1 and time >= pace then 0.9 else 1 / pace
				reached = math.min(reached + passed * speed, goal)
			end
			if reached >= 1 and not closingAt then
				closingAt = time
				act.seconds = time + CLOSING
			end
			while way.hits[nextHit] and reached >= way.hits[nextHit] do
				crash(nextHit / #way.hits)
				nextHit += 1
			end

			local closing = if closingAt then time - closingAt else 0
			local shrink = smooth(0, SHRINK, closing)
			if closingAt and closing >= SHRINK and not fused then
				fuse()
				for _, screen in block.hub:GetDescendants() do
					if screen:IsA("SurfaceGui") then
						screen.Enabled = true
					end
				end
			end
			if not fused then
				local spin = CFrame.new(0, MIDDLE, 0)
					* CFrame.Angles(0, time * 2 + shrink * 9, math.sin(time * 2) * 0.06)
				local first, second = way.base(1, reached, time), way.base(-1, reached, time)
				local places: { CFrame } = {}
				local shiver = smooth(0.6, 1, reached) * 0.25
				for i, piece in pieces do
					local q = way.joined(piece, reached)
					local place
					if q >= 1 then
						place = spin * piece.home
					else
						place = ((if piece.side == 1 then first else second) * piece.alone):Lerp(
							spin * piece.home,
							q
						)
						if q > 0 and way.arc > 0 then
							local high = math.sin(q * math.pi) * way.arc
							local swerve = (piece.luck - 0.5) * high
							place = CFrame.new(swerve, high * (0.4 + piece.luck * 0.6), -high * 0.3)
								* place
								* CFrame.Angles(q * TAU, q * TAU, 0)
						end
					end
					if shrink > 0 then
						place = place:Lerp(CFrame.new(0, MIDDLE, 0), shrink)
					elseif shiver > 0 then
						place += V(math.noise(i, time * 20), math.noise(time * 20, i), 0) * shiver
					end
					places[i] = BASE * place
				end
				Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			else
				local since = closing - SHRINK
				local grown = math.max(Kit.overshoot(since / 0.35), 0.05)
				block.hub.CFrame = BASE
					* CFrame.new(0, MIDDLE + math.abs(math.sin(since * 7)) * 2.2 * grown, 0)
					* CFrame.Angles(
						math.noise(since * 14, 5) * 0.25,
						(1 - math.min(since / 0.5, 1)) ^ 2 * -8 + math.sin(since * 9) * 0.14,
						math.noise(since * 14, 9) * 0.25
					)
			end
			if title then
				title.step()
			end
			way.camera(stage, reached, mirror)
			if closingAt then
				stage.push += shrink * 6
				stage.roll *= 1 - shrink
				stage.orbit *= 1 - shrink
				stage.lift *= 1 - shrink
			end
			stage.tremble = if fused then 0.12 else smooth(0.35, 1, reached) * 0.4
		end,
		finish = function()
			if title then
				title.close()
			end
			stage.tremble, stage.zoom, stage.roll = 0, 0, 0
			stage.push, stage.orbit, stage.lift = 0, 0, 0
		end,
	}
	return {
		act = act,
		land = function()
			landed = true
		end,
	}
end

return Mix
