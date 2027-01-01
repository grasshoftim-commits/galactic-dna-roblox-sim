--!strict
-- The end of every fusion show: the new creature, big, turning and built of bricks, above a board with
-- its name, rarity, mutation and income. It goes on in the city where the creature has just stopped;
-- without one the creature hatches from the core here. While the camera must stay where it is, e.g.
-- on the treadmill, a card shows the same.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Types = require(Shared.Types)

local Core = require(script.Parent.Core)
local Elements = require(script.Parent.Elements)
local Gait = require(script.Parent.Parent.Gait)
local Kit = require(script.Parent.Kit)
local Look = require(script.Parent.Look)
local Realm = require(script.Parent.Realm)
local Score = require(script.Parent.Score)
local Timing = require(script.Parent.Timing)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Act = Kit.Act

export type Reveal = {
	def: Types.CreatureDef,
	trait: Types.Trait?,
	quality: number,
	size: Types.Size,
	odds: number, -- the N of "1 in N", see MutationLogic.showOdds
	ufo: boolean?, -- has the UFO trait on top
	parents: { Types.CreatureDef }, -- two of them
	quick: boolean, -- without the scenes, e.g. on the treadmill
}

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local COLORS = Ui.COLORS
local INK = Color3.fromRGB(8, 8, 20)
local BOARD = Color3.fromRGB(10, 11, 24)
local CENTER = Enum.TextXAlignment.Center
local TAU = math.pi * 2
local COUNT_SECONDS = 0.8
local RAINBOW_INTERVAL = 0.1
local GREEN = Config.UFO_COLOR
local TIMES = Timing.RESULT

local Result = {}

function Result.colorOf(reveal: Reveal): Color3
	local trait = reveal.trait
	return if trait then trait.color else Creatures.RARITY_COLORS[reveal.def.tier]
end

-- "GROSS": upper() only knows plain letters.
local function shout(size: Types.Size): string
	return (size.name:gsub("ß", "SS"):upper())
end

-- "3x größer, 5x Geld"
local function effectOf(size: Types.Size): string
	return `{Balance.formatFactor(size.scale)}x größer, {Balance.formatFactor(size.multiplier)}x Geld`
end

-- How much larger it is shown; at its real size it would not fit on the screen.
local function growthOf(size: Types.Size): number
	return 1 + 0.12 * math.log(size.scale, 2)
end

---------------------------------------------------------------------------
-- The number "1 in N"

local function numberLabel(parent: Instance, color: Color3, maxSize: number): TextLabel
	local label = Ui.label("1 zu 1", maxSize, {
		Font = Enum.Font.FredokaOne,
		Size = UDim2.fromScale(1, 1),
		TextColor3 = WHITE,
		TextXAlignment = CENTER,
		Parent = parent,
	})
	Ui.new("UIStroke", { Color = INK, Thickness = 4, Parent = label })
	Ui.new("UIGradient", {
		Color = ColorSequence.new(color:Lerp(WHITE, 0.75), color),
		Rotation = 90,
		Parent = label,
	})
	return label
end

-- The final number on top of the screen. Returns what moves it.
local function buildNumber(
	parent: Instance,
	odds: number,
	color: Color3,
	from: number,
	colorful: boolean
): (time: number) -> ()
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.155),
		Size = UDim2.fromScale(0.94, 0.13),
		ZIndex = 4,
		Parent = parent,
	})
	local scale = Ui.new("UIScale", { Parent = holder })
	local label = numberLabel(holder, color, 100)
	local gradient = label:FindFirstChildOfClass("UIGradient")
	return function(time)
		holder.Visible = time >= 0
		local share = math.clamp(time / COUNT_SECONDS, 0, 1)
		label.Text = `1 zu {Ui.dots(Title.between(from, odds, share))}`
		local landed = math.max(time - COUNT_SECONDS, 0)
		scale.Scale = 0.6 + 0.4 * share + 0.28 * math.exp(-7 * landed) * share ^ 6
		if colorful and gradient then
			-- The rarest numbers shine in all colours.
			local hue = time * 0.25
			gradient.Rotation = 0
			gradient.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromHSV(hue % 1, 0.55, 1)),
				ColorSequenceKeypoint.new(0.5, Color3.fromHSV((hue + 0.25) % 1, 0.55, 1)),
				ColorSequenceKeypoint.new(1, Color3.fromHSV((hue + 0.5) % 1, 0.55, 1)),
			})
		end
	end
end

---------------------------------------------------------------------------
-- The board with its name

local function titleOf(reveal: Reveal): string
	local trait, size = reveal.trait, reveal.size
	if size.scale > 1 then
		return `{shout(size)}! {effectOf(size)}`
	elseif reveal.def.ultra then
		return "ULTRA-PET!!!"
	elseif trait then
		return `{trait.name:upper()}-MUTATION!`
	elseif reveal.ufo then
		return "UFO-MUTATION!"
	elseif reveal.def.tier >= 5 then
		return "UNGLAUBLICH!"
	end
	return "Neues Mutanten-Pet!"
end

-- Fills `board` with everything about the creature.
local function fillBoard(board: Frame, reveal: Reveal, color: Color3)
	local def, trait = reveal.def, reveal.trait
	local traitColor = if trait then trait.color else color
	local function line(
		text: string,
		x: number,
		y: number,
		width: number,
		height: number,
		maxSize: number,
		tint: Color3
	): TextLabel
		return Ui.label(text, maxSize, {
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(width, height),
			TextColor3 = tint,
			TextXAlignment = CENTER,
			ZIndex = 6,
			Parent = board,
		})
	end
	line(titleOf(reveal), 0.05, 0.08, 0.9, 0.13, 22, traitColor:Lerp(WHITE, 0.35))
	local name = line(def.name, 0.04, 0.21, 0.92, 0.26, 50, color:Lerp(WHITE, 0.15))
	name.Font = Enum.Font.FredokaOne
	Ui.new("UIStroke", { Color = color:Lerp(BLACK, 0.72), Thickness = 3, Parent = name })

	local chips = {
		{ text = Creatures.RARITY_NAMES[def.tier], color = Creatures.RARITY_COLORS[def.tier] },
	}
	if trait then
		local text = `{trait.name} x{Ui.income(trait.multiplier)}`
		table.insert(chips, { text = text, color = traitColor })
	elseif not reveal.ufo and reveal.size.scale == 1 then
		table.insert(chips, { text = "Keine Extra-Mutation", color = COLORS.muted })
	end
	if reveal.size.scale > 1 then
		local size = reveal.size
		local text = `{size.name} x{Balance.formatFactor(size.multiplier)}`
		table.insert(chips, { text = text, color = size.color })
	end
	if reveal.ufo then
		local text = `UFO x{Ui.income(Config.UFO_MULTIPLIER)}`
		table.insert(chips, { text = text, color = GREEN })
	end
	table.insert(chips, { text = `Qualität {Ui.percent(reveal.quality)}`, color = COLORS.cyan })
	if def.strongBody then
		local bonus = Ui.income(Config.MUTATION_BODY_BONUS)
		table.insert(chips, { text = `Starker Körper x{bonus}`, color = COLORS.green })
	end
	for index, chip in chips do
		local width = 0.92 / #chips
		local label = line(
			chip.text,
			0.04 + (index - 1) * width + 0.006,
			0.5,
			width - 0.012,
			0.15,
			17,
			chip.color:Lerp(WHITE, 0.3)
		)
		label.BackgroundColor3 = chip.color:Lerp(BLACK, 0.78)
		label.BackgroundTransparency = 0
		Ui.corner(8).Parent = label
		Ui.new("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
			PaddingTop = UDim.new(0, 3),
			PaddingBottom = UDim.new(0, 3),
			Parent = label,
		})
	end
	local income = Balance.income(
		def.id,
		reveal.quality,
		if trait then trait.id else "None",
		reveal.ufo,
		reveal.size.id
	)
	local money = line(`+{Ui.income(income)} pro Sekunde`, 0.05, 0.68, 0.9, 0.15, 30, COLORS.gold)
	money.Font = Enum.Font.FredokaOne
	line("Tippen zum Schließen", 0.05, 0.85, 0.9, 0.07, 13, COLORS.muted)
end

local function buildBoard(parent: Instance, props: { [string]: any }): Frame
	local board = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = BOARD,
		BackgroundTransparency = 0.06,
		ZIndex = 5,
	}, { Ui.corner(16) })
	for key, value in props do
		board[key] = value
	end
	board.Parent = parent
	return board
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
	local rays: Rig?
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
		if trait and not stage.ground then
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
			moveNumber = buildNumber(holder, reveal.odds, first, 1, false)
			boardAt = time
			teaser = function()
				moveNumber = nil
				teaser = nil
				holder:Destroy()
			end
		end
		if stage.ground then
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
		moveNumber = buildNumber(stage.root, reveal.odds, color, from, rank >= 8)
		local board = buildBoard(stage.root, {
			Position = UDim2.fromScale(0.5, 0.79),
			Size = UDim2.fromScale(0.9, 0.31),
		})
		Ui.sizeLimit(Vector2.zero, Vector2.new(680, 260)).Parent = board
		fillBoard(board, reveal, color)
		Ui.popIn(board, 0.2)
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
				announce(`{shout(size)}!`, effectOf(size), size.color)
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
			local named = trait ~= nil and not stage.ground
			local calm = (if stage.ground then TIMES.street else TIMES.told)
				+ (if named then TIMES.trait else 0)
			growFrom = calm - 0.3
			growTo = growFrom + TIMES.grow
			told = if growth > 1 then growTo + TIMES.size else calm
			act.seconds = 6 + rank * 0.5 + told
			if stage.ground then
				core.hide()
				stage.glow = 0.24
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
			if rank >= 3 and not stage.ground then
				-- Beams of light that turn slowly behind it.
				local fan = Kit.rig(stage.folder)
				local count = 8 + rank * 2
				for i = 1, count do
					local turn = CFrame.Angles(0, 0, i / count * TAU)
					local size = Vector3.new(if i % 2 == 0 then 3.4 else 1.5, 120, 0.1)
					local tint = if rainbow
						then Color3.fromHSV(i / count, 0.65, 1)
						elseif trait then color
						else first
					Kit.attach(fan, size, turn * CFrame.new(0, 66, 0), tint)
				end
				Kit.fade(fan, 1)
				rays = fan
			end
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
			if halo.parts[1] and halo.parts[1].Transparency > 0 then
				Kit.fade(halo, 1 - shown)
			end
			if rays then
				rays.hub.CFrame = BASE * CFrame.new(0, 2, 34) * CFrame.Angles(0, 0, time * 0.16)
				if since < 1 or rays.parts[1].Transparency == 1 then
					Kit.fade(rays, 1 - shown * 0.24)
				end
			end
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
	local board = buildBoard(root, {
		Position = UDim2.fromScale(0.5, 0.68),
		Size = UDim2.fromScale(0.9, 0.34),
	})
	Ui.sizeLimit(Vector2.zero, Vector2.new(560, 240)).Parent = board
	fillBoard(board, reveal, color)
	Ui.popIn(board, 0.2)
	local moveNumber = buildNumber(root, reveal.odds, color, 1, reveal.def.tier >= 8)

	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(88, 88, 104),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		LightColor = WHITE,
		LightDirection = Vector3.new(0.5, -1, 1),
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(0.9, 0.36),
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

	local touch = Ui.button("", BLACK, {
		AutoButtonColor = false,
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.68),
		Size = UDim2.fromScale(0.9, 0.34),
		ZIndex = 8,
		Parent = root,
	}, close)
	touch:ClearAllChildren()
	Ui.sizeLimit(Vector2.zero, Vector2.new(560, 240)).Parent = touch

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
		moveNumber(time)
		-- The camera goes around it; that is cheaper than turning all parts.
		local angle = -0.5 + time * 0.9
		local grown = math.max(Kit.overshoot(time / 0.5), 0.05)
		local away = Vector3.new(math.sin(angle), 0.3, -math.cos(angle)).Unit
		-- Larger ones come closer, but never too close.
		local from = middle.Position
			+ away * size.Magnitude * 1.05 / grown / (1 + (growthOf(reveal.size) - 1) * 0.3)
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
