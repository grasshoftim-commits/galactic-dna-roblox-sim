--!strict
-- The end of every fusion show: the new creature, big, turning and built of bricks, and over it
-- Show.Board with its name, rarity, mutation and income. It goes on in the place where the show has just
-- been; without one the creature hatches from the core here. While the camera must stay where it is,
-- e.g. on the treadmill, a card shows the same.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Types = require(Shared.Types)

local Board = require(script.Parent.Board)
local Core = require(script.Parent.Core)
local Elements = require(script.Parent.Elements)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Paint = require(script.Parent.Paint)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Act = Kit.Act

export type Reveal = Board.Reveal

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local RAINBOW_INTERVAL = 0.1
local GREEN = Config.UFO_COLOR
local TIMES = Timing.RESULT

local Result = {}

Result.BAR = "Bar" -- black bars of the cinema

function Result.colorOf(reveal: Reveal): Color3
	local trait = reveal.trait
	return if trait then trait.color else Creatures.RARITY_COLORS[reveal.def.tier]
end

-- How much larger it is shown; at its real size it would not fit on the screen.
local function growthOf(size: Types.Size): number
	return 1 + 0.12 * math.log(size.scale, 2)
end

---------------------------------------------------------------------------
-- In the world of the show

-- Little UFO that circles above the creature, with a pale beam below.
local function buildUfo(parent: Instance): Rig
	local rig = Kit.rig(parent)
	local cylinder, standing = Enum.PartType.Cylinder, CFrame.Angles(0, 0, math.rad(90))
	local hull = Color3.fromRGB(70, 80, 95)
	for _, layer in { { 0, 7, 0.7 }, { 0.6, 5, 0.6 }, { -0.6, 4.6, 0.6 } } do
		local size = Vector3.new(layer[3], layer[2], layer[2])
		local place = CFrame.new(0, layer[1], 0) * standing
		Kit.solid(rig, size, place, hull, Enum.Material.Metal, cylinder)
	end
	local ball = Enum.PartType.Ball
	local dome = Kit.solid(
		rig,
		Vector3.one * 3.2,
		CFrame.new(0, 1.1, 0),
		GREEN,
		Enum.Material.SmoothPlastic,
		ball
	)
	dome.Transparency = 0.35
	for i = 1, 8 do
		local spot = CFrame.Angles(0, i / 8 * TAU, 0) * CFrame.new(0, 0, -3.4)
		Kit.attach(rig, Vector3.one * 0.7, spot, if i % 2 == 0 then GREEN else WHITE, true)
	end
	for i = 1, 3 do
		local wide = 1.6 + i * 1.3
		local place = CFrame.new(0, 0.6 - i * 2, 0) * standing
		local beam = Kit.attach(rig, Vector3.new(2, wide, wide), place, GREEN)
		beam.Shape = cylinder
		beam.Transparency = 0.7 + i * 0.07
	end
	return rig
end

function Result.act(stage: Stage, core: Core.Core, reveal: Reveal, rank: number): Act
	local def, trait = reveal.def, reveal.trait
	local realm = Realm.of(def.planet)
	local color = Result.colorOf(reveal)
	local first = Realm.vivid(Creatures.RARITY_COLORS[def.tier], realm)
	local rainbow = trait ~= nil and trait.look == "Rainbow"
	local light = if rank >= 4 then realm.glow else stage.color -- of the scene before
	local beast: Look.Creature
	local moveNumber: ((time: number) -> ())? = nil
	local halo: Rig
	local sun: Paint.Disc
	local shade: Paint.Disc
	local seen = false -- the scene before has shown the creature already
	local ufo: Rig?
	local title: Title.Handle?
	local shot = rank >= 4 -- thrown at the camera instead of floating out
	local outAt: number? = nil
	local boardAt = 0

	-- Seconds after it came out.
	local growFrom, growTo, told = 0, 0, 0 -- set in begin
	local growth = growthOf(reveal.size)
	local grew = 1 -- so much larger it is now
	local pulses = 0
	local teaser: (() -> ())? -- takes the number away until the board comes
	local finished = false

	local function announce(big: string, small: string, tint: Color3)
		if title then
			title.close()
		end
		local text = Title.new(stage.root)
		text.set(big, small, tint)
		title = text
	end

	local function comeOut(time: number)
		outAt = time
		if stage.ground then
			Score.play("roar", 0.8)
		else
			core.burst()
			Kit.cue(stage, "out", 1)
		end
		if reveal.ufo then
			ufo = buildUfo(stage.folder)
		end
		if trait and not seen then
			-- In the city it was announced when the creature hatched.
			announce(`{trait.name:upper()}!`, "MUTATION", color)
			Score.play("stingTrait", 0.8)
		else
			-- The number is there right away, and makes room for whatever is announced next.
			local holder = Ui.new("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 4,
				Parent = stage.root,
			})
			moveNumber = Board.number(holder, reveal.odds, first, 1, false)
			boardAt = time
			teaser = function()
				moveNumber = nil
				teaser = nil
				holder:Destroy()
			end
		end
		if seen then
			return
		end
		if shot then
			Kit.flash(stage, realm.pale, 0.6)
			Kit.speedLines(stage.root, realm.glow)
			Kit.hit(stage, 0.6 + rank * 0.18)
			Score.play("slam", 0.6)
			Kit.wave(stage, Vector3.zero, realm.glow, 90, 0.8)
			Kit.burst(stage, Vector3.new(0, 3, 4), 8 + rank * 3, 30 + rank * 4, function(i)
				local tint = if i % 3 == 0
					then realm.pale
					elseif i % 3 == 1 then realm.glow
					else first
				return Vector3.one * (0.5 + i % 4 * 0.3), tint, nil
			end)
			Score.play(realm.sting, 0.5 + rank * 0.05)
		else
			Score.play("pop")
			Score.play("bell", 0.5)
		end
	end

	local function openBoard(time: number)
		finished = true
		stage.ready = true
		if teaser then
			teaser()
		end
		boardAt = time
		if title then
			-- The number takes its place once it is gone.
			title.close()
			boardAt += 0.25
		end
		-- Starts close to the end, but never at a round number.
		local from = math.ceil(reveal.odds * 0.17)
		moveNumber = Board.open(stage.root, reveal, color, from)
		-- The cinema is over: the black bars make room.
		for _, child in stage.root:GetChildren() do
			if child.Name == Result.BAR then
				TweenService:Create(child, Ui.FAST, { Size = UDim2.fromScale(1, 0) }):Play()
			end
		end
		Kit.hit(stage, 0.5 + rank * 0.1)
		Kit.speedLines(stage.root, color)
		Score.play("slam", 0.5)
	end

	-- Swells in three jolts to its size, then everybody is told what that means.
	local function swell(since: number)
		if growth == 1 or since < growFrom then
			return
		end
		local share = math.clamp((since - growFrom) / (growTo - growFrom), 0, 1)
		local size = reveal.size
		if pulses == 0 and teaser then
			teaser()
		end
		local reached = math.min(math.floor(share * 3) + 1, 3)
		if reached > pulses and not stage.hurry then
			pulses = reached
			Score.play("hit", 0.4 + pulses * 0.15, 0.8 + pulses * 0.12)
			Kit.hit(stage, 0.3 + pulses * 0.25 * growth)
			if pulses == 3 then
				announce(`{Board.shout(size)}!`, Board.effectOf(size), size.color)
				Score.play("slam", 0.4 + growth * 0.25)
				Kit.speedLines(stage.root, size.color)
				Kit.wave(stage, Elements.CREATURE, size.color, 60 * growth, 0.8)
			end
		end
		-- Every jolt shoots a little over its goal.
		local step = share * 3 - (reached - 1)
		local reach = if share >= 1 then 3 else reached - 1 + Kit.overshoot(step * 1.6)
		grew = 1 + (growth - 1) * reach / 3
	end

	local act: Act
	act = {
		seconds = 60,
		begin = function()
			stage.ready, stage.hurry = false, false
			seen = stage.ground ~= nil and not stage.fresh
			local named = trait ~= nil and not seen
			local calm = (if seen then TIMES.street else TIMES.told)
				+ (if named then TIMES.trait else 0)
			growFrom = calm - 0.3
			growTo = growFrom + TIMES.grow
			told = if growth > 1 then growTo + TIMES.size else calm
			act.seconds = 6 + rank * 0.5 + told
			if stage.ground then
				core.hide()
				stage.glow = if stage.ground then 0.24 else 0.4
			else
				Core.open(stage, light, 0.35)
				core.tail(false)
				core.feed(true)
				if rank >= 4 then
					core.dress(def.planet)
				else
					core.glow(stage.color)
				end
				stage.sky = realm.sky:Lerp(BLACK, 0.72)
				stage.glow = 0.75
			end
			beast = Look.creature(stage.folder, reveal)
			beast.model:ScaleTo(beast.full * 0.02)
			halo = Kit.rig(stage.folder)
			-- Rings of light in the colours of both parents.
			local a, b = stage.themes[1], stage.themes[2]
			Kit.ring(halo, Kit.UPRIGHT, 12, 0.7, { a.glow, b.glow }, 60)
			Kit.ring(halo, Kit.UPRIGHT, 13.8, 0.3, { b.accent, a.accent }, 60)
			Kit.fade(halo, 1)
			-- A sun of light behind it.
			sun = Paint.disc(stage.folder, "rays", color, 1.6, true)
			shade = Paint.disc(stage.folder, "glow", first, 1.4, true)
			Kit.lamp(
				stage.folder,
				Vector3.new(-6, 14, -32),
				first:Lerp(WHITE, 0.8),
				55,
				if stage.ground then 1.2 else 1.8
			)
			stage.tremble, stage.orbit, stage.zoom, stage.push = 0, 0, 0, 0
			stage.lift, stage.roll = 0, 0
		end,
		update = function(_, time)
			if stage.backdrop then
				stage.backdrop()
			end
			beast.step(time)
			local ground = stage.ground
			local start = if ground then 0 else TIMES.start
			if not outAt then
				if time >= start and (ground or beast.bricked() or time >= TIMES.patience) then
					comeOut(time)
				else
					-- The last moment of the core.
					local share = math.clamp(time / start, 0, 1)
					core.crack(share)
					core.step(Elements.CREATURE, 4.6 + share * 1.4)
				end
			end
			local since = if outAt then time - outAt else 0
			if outAt and stage.hurry and since < told then
				-- Tapped: everything that is left happens at once.
				outAt = time - told
				since = told
			end
			local grown, z
			if shot then
				-- Up to the lens in a flash, slow motion there, then back to its place.
				local rush = 1 - (1 - math.clamp(since / 0.28, 0, 1)) ^ 3
				grown = rush
				z = 6 - rush * 28 + Kit.smooth(0.65, 1.35, since) * 7
			else
				grown = math.max(Kit.overshoot(since / 0.6), 0)
				z = -16
			end
			if since <= 0 then
				grown = 0
			end
			local pace = 1 - Kit.smooth(0.5, 1.2, since)
			if ground then
				-- One leap up to the lens, then it stands on the street.
				grown = 1
				z = -16 - math.sin(math.min(since / 0.9, 1) * math.pi) * 9
			end
			if since > 0 then
				swell(since)
			end
			local model = beast.model
			local wanted = beast.full * math.max(grown, 0.02) * grew
			if math.abs(model:GetScale() - wanted) > 1e-3 then
				model:ScaleTo(wanted)
			end
			-- It looks at you, and turns when everything is told.
			local turn = (if ground then 0 else (1 - Kit.smooth(0, 0.6, since)) * -4)
				+ 0.35 * (if ground then Kit.smooth(0, 0.9, since) else 1)
				+ (if finished then math.max(time - boardAt - 1, 0) * 0.9 else 0)
			local bob = math.sin(time * 1.8) * 0.3
			local tall = if ground
				then ground - beast.feet * grew + math.sin(math.min(since / 0.9, 1) * math.pi) * 3
				else 3.4 - beast.middle * math.min(grown, 1) * grew + bob
			model:PivotTo(
				BASE * CFrame.new(0, tall, z) * CFrame.Angles(0, turn, math.sin(time * 1.3) * 0.02)
			)
			Gait.move(beast.limbs, {
				phase = time * 13,
				time = time,
				moving = if ground then pace else 0,
				awake = 1,
				roar = if ground then pace else 0,
				floats = false,
			}, model:GetScale())
			if outAt and not finished and since >= told then
				openBoard(time)
			end
			if moveNumber then
				moveNumber(time - boardAt)
			end
			if title then
				title.step()
			end
			if ufo then
				-- Flies in from above; narrow screens get a smaller circle.
				local shape = workspace.CurrentCamera.ViewportSize
				local wide = math.min(16, 26 * shape.X / math.max(shape.Y, 1))
				local angle = since * 0.8
				local high = 13.5 + (1 - Kit.smooth(0.3, 1.2, since)) * 30
				local at = Vector3.new(math.cos(angle) * wide, high, math.sin(angle) * 6 - 10)
				ufo.hub.CFrame = BASE
					* CFrame.new(at + Vector3.new(0, math.sin(time * 2.4) * 0.5, 0))
					* CFrame.Angles(0.2, 0, math.sin(angle) * 0.2)
					* CFrame.Angles(0, time * 2, 0)
			end
			local shown = Kit.smooth(0.1, 0.7, since)
			halo.hub.CFrame = BASE
				* CFrame.new(0, 3.4, -4)
				* CFrame.Angles(0, 0, time * 0.6)
				* CFrame.new(0, 0, (1 - shown) * 20)
			if not ground and halo.parts[1].Transparency > 0 then
				Kit.fade(halo, 1 - shown)
			end
			local camera = BASE:PointToObjectSpace(workspace.CurrentCamera.CFrame.Position)
			local spot = Vector3.new(0, 4, -5)
			local wide = (if ground then 46 else 74) + math.sin(time * 2) * 2
			if rainbow then
				sun.tint(Color3.fromHSV(time * 0.2 % 1, 0.6, 1))
			end
			sun.step(Paint.facing(spot, camera, time * 0.25), wide * shown, 1 - shown * 0.42)
			shade.step(Paint.facing(spot, camera), wide * 0.9 * shown, 1 - shown * 0.2)
		end,
	}
	return act
end

---------------------------------------------------------------------------
-- As a card above the running game

-- A flat UFO in the corner of the picture.
local function addUfoSign(parent: Instance)
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.1),
		Rotation = -10,
		Size = UDim2.fromScale(0.3, 0.3),
		ZIndex = 5,
		Parent = parent,
	}, { Ui.new("UIAspectRatioConstraint", { AspectRatio = 2 }) })
	local function piece(x: number, y: number, width: number, height: number, color: Color3)
		Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(width, height),
			ZIndex = 5,
			Parent = holder,
		}, { Ui.round() })
	end
	piece(0.5, 0.36, 0.42, 0.62, Kit.dim(GREEN))
	piece(0.5, 0.6, 1, 0.36, Color3.fromRGB(95, 108, 125))
	for i = -1, 1 do
		piece(0.5 + i * 0.28, 0.62, 0.09, 0.18, GREEN)
	end
end

-- Returns what moves the card in every frame.
function Result.card(root: Frame, reveal: Reveal, close: () -> ()): () -> ()
	local color = Result.colorOf(reveal)
	local rainbow = reveal.trait ~= nil and reveal.trait.look == "Rainbow"
	local move = Board.open(root, reveal, color, 1)

	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(88, 88, 104),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		LightColor = WHITE,
		LightDirection = Vector3.new(0.5, -1, 1),
		Position = UDim2.fromScale(0.5, 0.64),
		Size = UDim2.fromScale(0.9, 0.41),
		ZIndex = 4,
		Parent = root,
	})
	local model, sculpts =
		Kit.creature(viewport, reveal.def, reveal.trait, Kit.RESULT_SIZE, reveal.ufo)
	if reveal.ufo then
		addUfoSign(viewport)
	end
	local middle, size = model:GetBoundingBox()
	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local area = Board.area()
	area.AutoButtonColor = false
	area.BackgroundTransparency = 1
	area.ZIndex = 9
	area.Parent = root
	local touch = Ui.button("", BLACK, area, close)
	touch:ClearAllChildren()
	Board.limit().Parent = touch

	local startedAt = os.clock()
	local bricked = false
	local nextRainbow = 0
	return function()
		local time = os.clock() - startedAt
		bricked = bricked or Kit.brickUp(sculpts)
		if rainbow and bricked and time >= nextRainbow then
			nextRainbow = time + RAINBOW_INTERVAL
			Look.paintRainbow(sculpts, time)
		end
		move(time)
		-- The camera goes around it; that is cheaper than turning all parts.
		local angle = -0.5 + time * 0.9
		local grown = math.max(Kit.overshoot(time / 0.5), 0.05)
		local away = Vector3.new(math.sin(angle), 0.3, -math.cos(angle)).Unit
		-- Larger ones come closer, but never too close.
		local from = middle.Position
			+ away * size.Magnitude * 1.3 / grown / (1 + (growthOf(reveal.size) - 1) * 0.12)
		camera.CFrame = CFrame.lookAt(from, middle.Position)
		if time > 5 + reveal.def.tier * 0.4 then
			close()
		end
	end
end

-- Rings of light that spread over the screen when the sparks meet.
function Result.rings(root: Frame, colors: { Color3 })
	for index, color in colors do
		local ring = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(0.5, 0.4),
			ZIndex = 3,
			Parent = root,
		}, { Ui.round() })
		local line = Ui.new("UIStroke", { Color = color, Thickness = 9, Parent = ring })
		local reach = root.AbsoluteSize.Y * (0.5 + index * 0.35)
		local info =
			TweenInfo.new(0.45 + index * 0.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		TweenService:Create(ring, info, { Size = UDim2.fromOffset(reach, reach) }):Play()
		TweenService:Create(line, info, { Thickness = 0, Transparency = 1 }):Play()
	end
end

return Result
