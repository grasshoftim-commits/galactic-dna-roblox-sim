--!strict
-- The wheel of fortune over the whole screen, before a fusion. The server has rolled already; the wheel
-- only stops where it belongs. The greater the luck, the wilder the party at the end. A tap hurries it,
-- another one closes it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Fancy = require(script.Parent.Fancy)
local LuckWheel = require(Shared.Util.LuckWheel)
local Score = require(script.Parent.Show.Score)
local Sfx = require(script.Parent.Sfx)
local Types = require(Shared.Types)
local BigText = require(script.Parent.BigText)
local Ui = require(script.Parent.Ui)

local COLORS = Ui.COLORS
local WHITE = Color3.new(1, 1, 1)
local GOLD = Color3.fromRGB(255, 200, 30)
local MIDDLE = Vector2.new(0.5, 0.5)
local CENTER = Enum.TextXAlignment.Center
local TURNS = 6 -- of the whole wheel
local HURRY = 0.45 -- seconds to the end after a tap
local TICK_PAUSE = 0.045 -- least seconds between two clicks of the pointer
local BULBS = 24
local BULB_OFF = Color3.fromRGB(60, 24, 20)
local BULB_LIT, BULB_DARK = UDim2.fromScale(0.03, 0.03), UDim2.fromScale(0.02, 0.02)
local RADIUS = 10 -- of the wheel in its own little world
local FIELD_OF_VIEW = 20
local FILL = 0.9 -- share of the picture that the coloured fields take
local WEDGE = 15 -- degrees that one straight edge may cover

-- What the wheel says at the end, from x1 to x20, and how the letters look.
type Party = { word: string, pieces: number, rings: number, bolts: number, shake: number }
local PARTIES: { Party } = {
	{ word = "Nächstes Mal!", pieces = 0, rings = 0, bolts = 0, shake = 0 },
	{ word = "GLÜCK!", pieces = 14, rings = 1, bolts = 0, shake = 0 },
	{ word = "STARKES GLÜCK!", pieces = 34, rings = 2, bolts = 0, shake = 5 },
	{ word = "SUPER GLÜCK!", pieces = 60, rings = 3, bolts = 3, shake = 11 },
	{ word = "MEGA GLÜCK!", pieces = 90, rings = 4, bolts = 7, shake = 20 },
	{ word = "JACKPOT!!!", pieces = 130, rings = 6, bolts = 13, shake = 32 },
}

local WheelShow = {}

local gui: ScreenGui
local stop: (() -> ())? = nil
local random = Random.new()

---------------------------------------------------------------------------
-- Building

-- Right-angled triangle in the plane of the wheel.
local function triangle(
	parent: Instance,
	corner: Vector3,
	up: Vector3,
	side: Vector3,
	color: Color3
)
	local part = Instance.new("WedgePart")
	part.Anchored = true
	part.Material = Enum.Material.SmoothPlastic
	part.Color = color
	part.Size = Vector3.new(0.2, up.Magnitude, side.Magnitude)
	local y, z = up.Unit, -side.Unit
	part.CFrame = CFrame.fromMatrix(corner + up / 2 + side / 2, y:Cross(z), y, z)
	part.Parent = parent
end

-- Degrees clockwise from the top, seen from +Z.
local function spot(angle: number, radius: number): Vector3
	local turn = math.rad(angle)
	return Vector3.new(math.sin(turn) * radius, math.cos(turn) * radius, 0)
end

local function buildFields(parent: GuiObject)
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	local far = RADIUS / FILL / math.tan(math.rad(FIELD_OF_VIEW / 2))
	camera.CFrame = CFrame.new(0, 0, far)
	local view = Ui.new("ViewportFrame", {
		Ambient = WHITE,
		BackgroundTransparency = 1,
		CurrentCamera = camera,
		LightColor = Color3.new(0, 0, 0),
		Size = UDim2.fromScale(1, 1),
		Parent = parent,
	}, { camera })
	for _, slice in LuckWheel.SLICES do
		local pieces = math.ceil((slice.to - slice.from) / WEDGE)
		local step = (slice.to - slice.from) / pieces
		for index = 1, pieces do
			local a = spot(slice.from + (index - 1) * step, RADIUS)
			local b = spot(slice.from + index * step, RADIUS)
			local corner = (a + b) / 2
			triangle(view, corner, -corner, a - corner, slice.color)
			triangle(view, corner, -corner, b - corner, slice.color)
		end
		-- A golden line between two fields, with a peg at its end.
		local line = Instance.new("Part")
		line.Anchored = true
		line.Material = Enum.Material.SmoothPlastic
		line.Color = GOLD
		line.Size = Vector3.new(0.16, RADIUS, 0.1)
		line.CFrame = CFrame.Angles(0, 0, -math.rad(slice.from)) * CFrame.new(0, RADIUS / 2, 0.12)
		line.Parent = view
		local peg = Instance.new("Part")
		peg.Anchored = true
		peg.Shape = Enum.PartType.Ball
		peg.Material = Enum.Material.SmoothPlastic
		peg.Color = WHITE
		peg.Size = Vector3.one * 0.62
		peg.Position = spot(slice.from, RADIUS * 0.955) + Vector3.zAxis * 0.3
		peg.Parent = view
	end
end

local function buildNames(parent: GuiObject)
	for _, slice in LuckWheel.SLICES do
		local middle = (slice.from + slice.to) / 2
		local at = spot(middle, 0.5 * FILL * 0.74)
		local narrow = slice.to - slice.from < 24
		Ui.tileLabel(`x{slice.factor}`, 46, {
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(0.5 + at.X, 0.5 - at.Y),
			Rotation = if narrow then middle - 90 else middle,
			Size = if narrow then UDim2.fromScale(0.2, 0.066) else UDim2.fromScale(0.18, 0.1),
			TextXAlignment = CENTER,
			ZIndex = 3,
			Parent = parent,
		})
	end
end

-- Gold ring with bulbs around the fields; it does not turn.
local function buildRim(parent: GuiObject): { Frame }
	Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(FILL + 0.02, FILL + 0.02),
		ZIndex = 4,
		Parent = parent,
	}, {
		Ui.round(),
		Ui.new("UIStroke", { Name = "Ring", Color = GOLD, Thickness = 14 }),
	})
	local bulbs: { Frame } = {}
	for index = 1, BULBS do
		local at = spot(index / BULBS * 360, (FILL + 0.055) / 2)
		bulbs[index] = Ui.new("Frame", {
			AnchorPoint = MIDDLE,
			BackgroundColor3 = WHITE,
			Position = UDim2.fromScale(0.5 + at.X, 0.5 - at.Y),
			Size = UDim2.fromScale(0.02, 0.02),
			ZIndex = 5,
			Parent = parent,
		}, { Ui.round() })
	end
	return bulbs
end

-- Red arrow at the top; it turns around its upper end when a field passes.
local function buildPointer(parent: GuiObject): Frame
	local holder = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.03),
		Size = UDim2.fromScale(0.16, 0.16),
		ZIndex = 7,
		Parent = parent,
	})
	Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundColor3 = COLORS.red,
		Position = UDim2.fromScale(0.5, 0.62),
		Rotation = 45,
		Size = UDim2.fromScale(0.42, 0.42),
		ZIndex = 7,
		Parent = holder,
	}, { Ui.corner(4), Ui.stroke(Color3.fromRGB(140, 14, 40), 4) })
	Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundColor3 = COLORS.red,
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.62, 0.62),
		ZIndex = 8,
		Parent = holder,
	}, { Ui.round(), Ui.stroke(Color3.fromRGB(140, 14, 40), 4) })
	Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundColor3 = WHITE,
		Position = UDim2.fromScale(0.5, 0.4),
		Size = UDim2.fromScale(0.26, 0.26),
		ZIndex = 9,
		Parent = holder,
	}, { Ui.round() })
	return holder
end

-- From 1 for x1 to 6 for x20.
local function rankOf(factor: number): number
	local rank = 1
	for index, field in Config.WHEEL do
		if field.factor <= factor then
			rank = index
		end
	end
	return math.min(rank, #PARTIES)
end

local function sound(rank: number)
	if rank == 1 then
		Sfx.play("fail", 1.1)
	elseif rank == 2 then
		Score.play("pop", 1)
		Score.play("bell", 0.5, 1.2)
	elseif rank == 3 then
		Score.play("slam", 0.5)
		Score.play("bell", 0.8, 1.3)
	elseif rank == 4 then
		Score.play("slam", 0.8)
		Score.play("thunder", 0.5)
		Score.play("stingTrait", 0.6)
	elseif rank == 5 then
		Score.play("slam", 1.1)
		Score.play("thunder", 0.8)
		Score.play("stingTrait", 0.9)
		Sfx.play("rebirth", 1.25)
	else
		Score.play("nova", 0.9)
		Score.play("thunder", 1)
		Score.play("stingTrait", 1.1)
		Sfx.play("rebirth", 1)
	end
end

-- The factor as large as the screen allows, with its word below. Returns what moves it; the time
-- begins at 0 when the wheel stops.
local function buildPrize(root: Frame, factor: number, rank: number, color: Color3, super: boolean)
	local party = PARTIES[rank]
	local holder: Frame = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromScale(0.96, 0.6),
		ZIndex = 14,
		Parent = root,
	})
	local scale: UIScale = Ui.new("UIScale", { Scale = 0, Parent = holder })
	if rank >= 2 then
		local glow = Fancy.light(holder, "glow", color, 1.5 + rank * 0.12)
		glow.ImageTransparency = 0.15
		Fancy.rays(holder, color:Lerp(WHITE, 0.3), 1.2 + rank * 0.22, 10 + rank * 9)
	end
	if rank >= 5 then
		local second = Fancy.rays(holder, GOLD, 1.8 + rank * 0.1, -34)
		second.ImageTransparency = 0.3
	end
	local number = BigText.new({
		AnchorPoint = MIDDLE,
		Position = UDim2.fromScale(0.5, 0.38),
		Size = UDim2.fromScale(0.9, 0.76),
		ZIndex = 15,
		Parent = holder,
	})
	local word = Ui.tileLabel(
		if super then `{Config.SUPER_NAME:upper()}: ULTRA GARANTIERT!` else party.word,
		62,
		{
			AnchorPoint = MIDDLE,
			Position = UDim2.fromScale(0.5, 0.86),
			Size = UDim2.fromScale(0.96, 0.2),
			TextXAlignment = CENTER,
			ZIndex = 15,
			Parent = holder,
		}
	)
	for _, label: GuiObject in { number.frame, word } do
		if rank >= 5 then
			Fancy.rainbow(label, if rank >= 6 then 0.62 else 0.45)
		elseif rank >= 3 then
			Fancy.shine(label, color)
		else
			number.tint(color:Lerp(WHITE, 0.3))
			word.TextColor3 = color:Lerp(WHITE, 0.3)
		end
	end
	if rank >= 3 then
		Fancy.sparkles(holder, color, rank * 4, 30 + rank * 8, 16)
	end

	local counted = 0
	local count = if rank >= 3 then 0.22 + rank * 0.07 else 0 -- seconds until the number is complete
	local full = false
	return function(time: number, shake: (power: number) -> ())
		local share = if count > 0 then math.clamp(time / count, 0, 1) else 1
		local now = math.max(1, math.floor(1 + (factor - 1) * share + 1e-6))
		if now ~= counted then
			counted = now
			number.set(`x{now}`)
			if rank >= 3 and share < 1 then
				Score.play("pop", 0.4, 0.8 + share)
			end
		end
		if share >= 1 and not full then
			full = true
			sound(rank)
			shake(party.shake)
			local at = UDim2.fromScale(0.5, 0.45)
			for index = 1, party.rings do
				task.delay((index - 1) * 0.11, function()
					if root.Parent then
						local tint = if index % 2 == 0 then WHITE else color
						Fancy.ring(root, at, tint, 0.9 + index * 0.25, 0.75)
					end
				end)
			end
			Fancy.burst(root, at, party.pieces, 0.4 + rank * 0.07, {
				color,
				GOLD,
				WHITE,
				if rank >= 5 then COLORS.pink else color,
				if rank >= 5 then COLORS.cyan else GOLD,
			})
			if rank >= 3 then
				local flash = Ui.new("Frame", {
					BackgroundColor3 = color:Lerp(WHITE, 0.4),
					BackgroundTransparency = 0.75 - rank * 0.11,
					Size = UDim2.fromScale(1, 1),
					ZIndex = 13,
					Parent = root,
				})
				TweenService:Create(flash, TweenInfo.new(0.55), { BackgroundTransparency = 1 })
					:Play()
			end
			for index = 1, party.bolts do
				task.delay(index * 0.09, function()
					if root.Parent then
						local angle = random:NextNumber(0, math.pi * 2)
						local to = MIDDLE + Vector2.new(math.cos(angle), math.sin(angle)) * 0.62
						Fancy.bolt(root, Vector2.new(0.5, 0.45), to, color, 0.13)
					end
				end)
			end
		end
		-- It crashes in much too large, and keeps beating the harder the luckier.
		local since = math.max(time - count, 0)
		local crash = if full then 0.32 * math.exp(-7 * since) else 0
		local beat = math.abs(math.sin(since * 4.5)) ^ 6 * 0.014 * rank
		scale.Scale = (0.55 + 0.45 * math.clamp(time / math.max(count, 0.12), 0, 1)) + crash + beat
		holder.Rotation = math.sin(since * 2.6) * rank * 0.45
	end
end

---------------------------------------------------------------------------

-- How far the wheel has turned, from 0 to 1: quick at first, and very slow at the end.
local function progress(share: number): number
	return 1 - (1 - math.clamp(share, 0, 1)) ^ 3.6
end

-- Calls `done` once, when the wheel is closed.
function WheelShow.spin(wheel: Types.Wheel, done: () -> ())
	WheelShow.cancel()
	local rank = rankOf(wheel.factor)
	local color = Config.WHEEL[math.min(rank, #Config.WHEEL)].color
	Score.open()
	local root: Frame = Ui.new("Frame", {
		BackgroundColor3 = if wheel.super
			then Color3.fromRGB(62, 24, 0)
			else Color3.fromRGB(10, 6, 34),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	TweenService:Create(root, Ui.FAST, { BackgroundTransparency = 0.12 }):Play()
	-- Light behind the wheel in the colour of the field at the pointer.
	local back: Frame = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.52),
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		Parent = root,
	})
	local aura = Fancy.light(back, "glow", COLORS.violet, 1.7)
	local beams = Fancy.light(back, "rays", COLORS.violet, 2.2)
	local counter = Fancy.light(back, "rays", WHITE, 1.5)
	counter.ImageTransparency = 0.55
	Fancy.sparkles(root, if wheel.super then GOLD else COLORS.cyan, 14, 34, 1)

	local stage = Ui.new("Frame", {
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromScale(0.94, 0.76),
		Parent = root,
	}, { Ui.new("UIAspectRatioConstraint", { AspectRatio = 1 }) })
	local disc = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = stage,
	})
	buildFields(disc)
	buildNames(disc)
	local bulbs = buildRim(stage)
	local ring = stage:FindFirstChild("Ring", true) :: UIStroke
	local pointer = buildPointer(stage)
	local hub = Ui.tile({
		AnchorPoint = MIDDLE,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.22, 0.22),
		ZIndex = 6,
		Parent = stage,
	}, if wheel.super then GOLD else COLORS.violet)
	for _, name in { "Studs", "Glint" } do
		local child = hub:FindFirstChild(name)
		if child then
			child:Destroy()
		end
	end
	local corner = hub:FindFirstChildOfClass("UICorner")
	if corner then
		corner.CornerRadius = UDim.new(1, 0)
	end
	Ui.tileLabel(if wheel.super then "⭐" else "🍀", 60, {
		AnchorPoint = MIDDLE,
		Position = UDim2.fromScale(0.5, 0.48),
		Size = UDim2.fromScale(0.72, 0.72),
		TextXAlignment = CENTER,
		ZIndex = 7,
		Parent = hub,
	})
	local title =
		Ui.tileLabel(if wheel.super then Config.SUPER_NAME:upper() .. "!" else "GLÜCKSRAD", 64, {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0.02),
			Size = UDim2.fromScale(0.9, 0.12),
			TextXAlignment = CENTER,
			ZIndex = 9,
			Parent = root,
		})
	if wheel.super then
		Fancy.rainbow(title, 0.55)
	else
		Fancy.shine(title, GOLD)
	end
	Ui.popIn(title, 0.5)
	Ui.popIn(stage, 0.6)

	local goal = 360 * TURNS
		- LuckWheel.stopAt(wheel.factor, function()
			return random:NextNumber()
		end)
	local startedAt, seconds = os.clock(), Config.WHEEL_SECONDS
	local from = 0 -- where the wheel was when it was hurried
	local stoppedAt: number? = nil
	local lastField, lastTick, kick = 0, 0, 0
	local tint = COLORS.violet
	local wobble, wobbleAt = 0, 0
	local prize: ((time: number, shake: (power: number) -> ()) -> ())? = nil
	local connection: RBXScriptConnection? = nil
	local over = false
	local function close()
		if over then
			return
		end
		over = true
		stop = nil
		if connection then
			connection:Disconnect()
		end
		root:Destroy()
		Score.close()
		done()
	end
	stop = close
	Score.rise("riseHuge", seconds, if wheel.super then 0.8 else 0.55)

	local function shake(power: number)
		wobble, wobbleAt = power, os.clock()
	end
	local function land(now: number)
		stoppedAt = now
		Score.play("charge", 0.5)
		prize = buildPrize(root, wheel.factor, rank, color, wheel.super)
		-- The wheel steps back behind the prize.
		local dim = Ui.new("Frame", {
			BackgroundColor3 = root.BackgroundColor3,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 12,
			Parent = root,
		})
		TweenService:Create(dim, Ui.FAST, { BackgroundTransparency = 0.4 }):Play()
		TweenService:Create(title, Ui.FAST, { Position = UDim2.fromScale(0.5, -0.2) }):Play()
	end

	Ui.button("", COLORS.dark, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 20,
		Parent = root,
	}, function()
		local now = os.clock()
		if stoppedAt then
			if now - stoppedAt > 0.9 then
				close()
			end
		elseif now - startedAt < seconds - HURRY then
			from = disc.Rotation
			startedAt, seconds = now, HURRY
			Score.skip()
		end
	end):ClearAllChildren()

	local last = os.clock()
	connection = RunService.PreRender:Connect(function()
		local now = os.clock()
		local passed = now - last
		last = now
		local share = math.clamp((now - startedAt) / seconds, 0, 1)
		if not stoppedAt then
			disc.Rotation = from + (goal - from) * progress(share)
			-- The pointer jumps at every edge that passes.
			local under = -disc.Rotation % 360
			local field = 0
			for index, slice in LuckWheel.SLICES do
				if under >= slice.from then
					field = index
				end
			end
			if field ~= lastField then
				lastField = field
				tint = LuckWheel.SLICES[field].color
				kick = -22
				if now - lastTick > TICK_PAUSE then
					lastTick = now
					Sfx.play("click", 1.1 + share * 0.5)
				end
			end
			if share >= 1 then
				land(now)
			end
		elseif now - stoppedAt > LuckWheel.showSeconds(wheel.factor) then
			close()
			return
		elseif prize then
			prize(now - stoppedAt, shake)
		end
		kick *= math.exp(-12 * passed)
		pointer.Rotation = kick
		-- The light follows the fields and grows towards the end.
		local follow = 1 - math.exp(-9 * passed)
		local glow = aura.ImageColor3:Lerp(tint, follow)
		aura.ImageColor3, beams.ImageColor3 = glow, glow:Lerp(WHITE, 0.15)
		aura.ImageTransparency = 0.45 - 0.35 * share
		beams.ImageTransparency = 0.5 - 0.35 * share
		beams.Rotation = now * 26 % 360
		counter.Rotation = -now * 17 % 360
		ring.Color = GOLD:Lerp(glow, 0.35 + 0.35 * math.sin(now * 9))
		local power = wobble * math.exp(-5 * (now - wobbleAt))
		root.Position = UDim2.fromOffset(
			math.noise(now * 21, 3) * power * 2,
			math.noise(now * 21, 8) * power * 2
		)
		for index, bulb in bulbs do
			local lit = if stoppedAt
				then (index + math.floor(now * 11)) % 2 == 0
				else (index - math.floor(now * 14)) % 4 == 0
			bulb.BackgroundColor3 = if lit then WHITE:Lerp(glow, 0.15) else glow:Lerp(BULB_OFF, 0.7)
			bulb.Size = if lit then BULB_LIT else BULB_DARK
		end
	end)
end

function WheelShow.cancel()
	if stop then
		stop()
	end
end

function WheelShow.init()
	BigText.prepare()
	gui = Ui.screen("LuckWheel", 46) -- above the news
	gui.ScreenInsets = Enum.ScreenInsets.None -- also beside the notch of a phone
end

return WheelShow
