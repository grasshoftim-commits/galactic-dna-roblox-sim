--!strict
-- The show after every fusion, seen only by the owner. Show.Hatch is its beginning, Show.Stories
-- has what happens in space, Show.Catalog says which story a creature gets, Show.Result ends them all.
-- Built far away from everything else, the camera is taken there for some seconds.
-- When the camera must stay where it is, sparks and a card above the running game replace it.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local MutationLogic = require(Shared.Util.MutationLogic)

local BrickMesh = require(script.Parent.BrickMesh)
local Catalog = require(script.Parent.Show.Catalog)
local Elements = require(script.Parent.Show.Elements)
local Kit = require(script.Parent.Show.Kit)
local Result = require(script.Parent.Show.Result)
local Score = require(script.Parent.Show.Score)
local Title = require(script.Parent.Show.Title)
local Ui = require(script.Parent.Ui)

type Stage = Kit.Stage
type Act = Kit.Act
export type Reveal = Result.Reveal

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local FIELD_OF_VIEW = 60
local ROOM = 900
local FOLLOW = 7 -- how quickly the camera follows
local AMBIENT = Color3.fromRGB(150, 140, 155) -- so that rocks in space are not just black
local STARS = { WHITE, WHITE, Color3.fromRGB(170, 205, 255), Color3.fromRGB(255, 220, 170) }
local TAP_PAUSE = 0.6 -- the tap that skips the scenes must not close the result as well
local KEEP_GUIS = { FusionShow = true, MutationResult = true, Toasts = true }

local FusionShow = {}

local gui: ScreenGui
local stop: (() -> ())? = nil

-- Six walls that take the colour of the sky, and stars. Returns the walls.
local function buildRoom(folder: Folder): { Part }
	local walls: { Part } = {}
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local size = Vector3.one * ROOM * 2 - axis * (ROOM * 2 - 1)
			local wall = Kit.part(folder, size, BLACK)
			wall.CFrame = BASE * CFrame.new(axis * ROOM * side)
			table.insert(walls, wall)
		end
	end
	local random = Random.new(7)
	for _ = 1, 260 do
		local bright = random:NextNumber(0.25, 1)
		local tint = STARS[random:NextInteger(1, #STARS)]
		local star = Kit.part(folder, Vector3.one * bright * 8, BLACK:Lerp(tint, bright), true)
		star.CFrame = BASE * CFrame.new(random:NextUnitVector() * 820)
	end
	return walls
end

local function setControls(enabled: boolean)
	local scripts = Players.LocalPlayer:FindFirstChild("PlayerScripts")
	local module = scripts and scripts:FindFirstChild("PlayerModule")
	if module and module:IsA("ModuleScript") then
		local controls = (require :: any)(module):GetControls()
		if enabled then
			controls:Enable()
		else
			controls:Disable()
		end
	end
end

-- Hides every other screen; returns what brings them back.
local function hideScreens(): () -> ()
	local hidden: { ScreenGui } = {}
	for _, screen in Players.LocalPlayer:WaitForChild("PlayerGui"):GetChildren() do
		if screen:IsA("ScreenGui") and screen.Enabled and not KEEP_GUIS[screen.Name] then
			screen.Enabled = false
			table.insert(hidden, screen)
		end
	end
	return function()
		for _, screen in hidden do
			screen.Enabled = true
		end
	end
end

-- The ships and comets of the real sky would fly through the show.
local function hideSky(): () -> ()
	local sky = Workspace:FindFirstChild("SkyFx")
	if sky then
		sky.Parent = nil
	end
	return function()
		if sky then
			sky.Parent = Workspace
		end
	end
end

-- Remembers the camera; returns what gives it back.
local function takeCamera(): () -> ()
	local camera = Workspace.CurrentCamera
	local kind, frame, focus, view =
		camera.CameraType, camera.CFrame, camera.Focus, camera.FieldOfView
	return function()
		local current = Workspace.CurrentCamera
		current.CFrame, current.Focus = frame, focus
		current.FieldOfView = view
		current.CameraType = kind
	end
end

-- Black bars above and below, as in the cinema.
local function buildBars(root: Frame)
	for _, edge in { 0, 1 } do
		local bar = Ui.new("Frame", {
			AnchorPoint = Vector2.new(0, edge),
			BackgroundColor3 = BLACK,
			BorderSizePixel = 0,
			Position = UDim2.fromScale(0, edge),
			Size = UDim2.fromScale(1, 0),
			ZIndex = 4,
			Parent = root,
		})
		TweenService:Create(
			bar,
			TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 0.075) }
		):Play()
	end
end

-- How the sparks of both parents find each other; share runs from 0 to 1.
local PATHS: { (share: number, side: number) -> (number, number) } = {
	-- a spiral
	function(share, side)
		local angle = share ^ 1.6 * 9
		local radius = 1 - share ^ 2.2
		return math.cos(angle) * radius * side, math.sin(angle) * radius * side * 0.8
	end,
	-- a double helix from the edges to the middle
	function(share, side)
		local calm = 1 - share ^ 3
		return (1 - share) * 1.3 * side, math.sin(share * 14) * 0.45 * calm * side
	end,
	-- they jump up like balls and crash
	function(share, side)
		local bounce = math.abs(math.cos(share * math.pi * 2.5)) * (1 - share * 0.5)
		return (1 - share) * side * 1.2, 0.7 * (1 - share) - bounce * 0.9 * (1 - share)
	end,
}
local lastPath = 0

-- Sparks meet above the running game, then the card opens.
local function playSpark(root: Frame, reveal: Reveal, color: Color3, finish: () -> ()): () -> ()
	local MEET = 0.9
	local themes = { Kit.themeOf(reveal.parents[1]), Kit.themeOf(reveal.parents[2]) }
	local rank = Catalog.rank(reveal.def, reveal.trait)
	lastPath = lastPath % #PATHS + 1
	local path = PATHS[lastPath]
	root.BackgroundColor3 = Color3.fromRGB(6, 6, 18)
	root.BackgroundTransparency = 1
	TweenService:Create(root, TweenInfo.new(0.25), { BackgroundTransparency = 0.4 }):Play()
	local trails: { { Frame } } = {}
	local tail = 14
	for index, theme in themes do
		trails[index] = {}
		for i = 1, tail do
			trails[index][i] = Ui.new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = theme.glow:Lerp(if i == 1 then WHITE else theme.accent, 0.6),
				BackgroundTransparency = (i - 1) / tail * 0.8,
				ZIndex = 3,
				Parent = root,
			}, { if lastPath == 2 then Ui.corner(3) else Ui.round() })
		end
	end
	local moveCard: (() -> ())? = nil
	local startedAt = os.clock()
	Score.play("charge", 0.35)
	return function()
		if moveCard then
			moveCard()
			return
		end
		local time = os.clock() - startedAt
		if time < MEET then
			local unit = math.min(root.AbsoluteSize.X, root.AbsoluteSize.Y)
			for index, trail in trails do
				for i, dot in trail do
					local share = math.clamp((time - (i - 1) * 0.014) / MEET, 0, 1)
					local x, y = path(share, if index == 1 then 1 else -1)
					local size = unit * 0.045 * (1 - (i - 1) / tail * 0.75)
					local planet = themes[index].planet
					if planet == "electro" then
						-- The tail is a jagged line that jumps, the one of fire flickers upwards.
						y += math.noise(i * 1.7, math.floor(time * 18), index) * 0.22
					elseif planet == "magma" then
						y -= ((i - 1) / tail) ^ 2 * 0.2
						x += math.noise(i * 0.6, time * 9, index) * 0.12
					end
					dot.Position = UDim2.new(0.5, x * unit * 0.36, 0.4, y * unit * 0.36)
					dot.Size = UDim2.fromOffset(size, size)
				end
			end
			return
		end
		for _, trail in trails do
			for _, dot in trail do
				dot:Destroy()
			end
		end
		Result.rings(root, { themes[1].glow, themes[2].glow })
		Elements.splash(root, themes, rank)
		Kit.speedLines(root, color)
		Score.play("hit", 0.3)
		moveCard = Result.card(root, reveal, finish)
	end
end

type Runner = { step: () -> (), tap: () -> () }

-- Runs the scenes one after the other and moves the camera. The last one is the result.
local function runActs(
	stage: Stage,
	acts: { Act },
	elements: Elements.Handle,
	hint: TextLabel,
	finish: () -> ()
): Runner
	local room = Instance.new("Folder")
	room.Name = "Room"
	local walls = buildRoom(room)
	room.Parent = stage.home
	local current, startedAt = 0, 0
	local before, total = 0, 0 -- seconds of the scenes that are over and of all together
	for index = 1, #acts - 1 do
		total += acts[index].seconds
	end
	local last = os.clock()
	local push, orbit, zoom, lift, roll = 0, 0, 0, 0, 0

	local function begin(index: number)
		current = index
		startedAt = os.clock()
		hint.Visible = index < #acts -- the result has its own
		local new = acts[index]
		local folder = Instance.new("Folder")
		folder.Parent = stage.home
		stage.folder = folder
		if index == #acts then
			elements.meet()
		end
		new.begin()
	end

	local function step()
		local now = os.clock()
		local passed = math.min(now - last, 0.1)
		last = now
		if current == 0 then
			begin(1)
		elseif now - startedAt >= acts[current].seconds then
			local old = acts[current]
			if current == #acts then
				finish()
				return
			end
			old.update(1, old.seconds)
			if old.finish then
				old.finish()
			end
			stage.folder:Destroy()
			before += old.seconds
			begin(current + 1)
		end
		local act = acts[current]
		local time = now - startedAt
		act.update(math.clamp(time / math.max(act.seconds, 0.01), 0, 1), math.max(time, 0))
		for _, wall in walls do
			wall.Color = wall.Color:Lerp(stage.sky, math.min(passed * 9, 1))
		end
		Kit.moveShards(stage, now)
		elements.step(passed, math.clamp((before + time) / math.max(total, 0.01), 0, 1))

		local follow = 1 - math.exp(-FOLLOW * passed)
		push += (stage.push - push) * follow
		orbit += (stage.orbit - orbit) * follow
		zoom += (stage.zoom - zoom) * follow
		lift += (stage.lift - lift) * follow
		roll += (stage.roll - roll) * follow
		-- A story may take over the camera; then it goes exactly where it says, at any speed.
		local direct = stage.eye
		local shake = stage.tremble + stage.jolt * math.exp(-5 * (now - stage.joltAt))
		local wobble = Vector3.new(math.noise(now * 13, 1), math.noise(now * 13, 2), 0) * shake * 2
		local camera = Workspace.CurrentCamera
		-- Portrait screens are narrow, so the camera stands farther back.
		local shape = camera.ViewportSize
		local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
		local eye = CFrame.Angles(0, orbit, 0)
			* Vector3.new(Kit.EYE.X, Kit.EYE.Y + lift, Kit.EYE.Z * back + push)
		local look, lens, tilt = Vector3.zero, FIELD_OF_VIEW + zoom, roll
		if direct then
			look, lens, tilt = stage.look, stage.lens, stage.roll
			eye = look + (direct - look) * back
			wobble *= math.max((eye - look).Magnitude / 46, 0.15)
		end
		stage.view = CFrame.lookAt(BASE * (eye + wobble), BASE * (look + wobble * 1.4))
			* CFrame.Angles(0, 0, tilt)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = lens
		camera.CFrame = stage.view
		camera.Focus = BASE
	end

	-- The first tap skips the scenes, the next one closes the result.
	local function tap()
		if current == #acts then
			if os.clock() - startedAt < TAP_PAUSE then
				return
			end
			if stage.ready then
				finish()
			else
				stage.hurry = true
			end
			return
		end
		for _, child in stage.home:GetChildren() do
			if child ~= room and child ~= elements.folder then
				child:Destroy()
			end
		end
		for _, child in stage.root:GetChildren() do
			if child.Name == Title.NAME then
				child:Destroy()
			end
		end
		table.clear(stage.shards)
		stage.lift, stage.roll = 0, 0
		stage.eye, stage.calm = nil, false
		Score.skip()
		stage.tone.Saturation, stage.tone.Contrast, stage.tone.Brightness = 0, 0, 0
		begin(#acts)
	end
	return { step = step, tap = tap }
end

-- The bricks of the result are built during the show, so that they are ready at its end.
local function orderBricks(reveal: Reveal)
	local order = Kit.pieces(reveal.def, Kit.RESULT_SIZE)
	local names: { [string]: boolean } = {}
	for _, name in order do
		names[name] = true
	end
	BrickMesh.pin(names)
	for _, name in order do
		BrickMesh.get(name) -- starts the work
	end
end

-- Calls `done` when the result is closed.
function FusionShow.play(reveal: Reveal, done: (() -> ())?)
	if stop then
		stop()
	end
	local color = Result.colorOf(reveal)
	local rank = Catalog.rank(reveal.def, reveal.trait)
	local planets = { reveal.parents[1].planet, reveal.parents[2].planet }
	orderBricks(reveal)

	local root = Ui.new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Parent = gui,
	})
	local connection: RBXScriptConnection? = nil
	local cleanups: { () -> () } = {}
	local over = false
	-- Ends the show at once, e.g. because the next one is waiting.
	local function cancel()
		if over then
			return
		end
		over = true
		stop = nil
		if connection then
			connection:Disconnect()
		end
		for _, cleanup in cleanups do
			cleanup()
		end
		root:Destroy()
		BrickMesh.pin(nil) -- all clones are gone now
	end
	local function finish()
		if not over then
			cancel()
			if done then
				done()
			end
		end
	end
	stop = cancel

	-- A mistake in the show must never leave the player on a black screen.
	local function run(step: () -> ())
		connection = RunService.PreRender:Connect(function()
			local worked, problem = pcall(step)
			if not worked then
				warn(`[FusionShow] {reveal.def.id}: {problem}`)
				finish()
			end
		end)
	end

	if reveal.quick then
		run(playSpark(root, reveal, color, finish))
		return
	end

	local home = Instance.new("Folder")
	home.Name = "FusionShow"
	home.Parent = Workspace
	local tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "FusionTone"
	tone.Parent = Workspace.CurrentCamera
	-- Everything that shines gets a wide glow; the one of the game is much weaker.
	local bloom = Instance.new("BloomEffect")
	bloom.Name = "FusionBloom"
	bloom.Intensity, bloom.Size, bloom.Threshold = 0.9, 30, 1.1
	bloom.Parent = Workspace.CurrentCamera
	local stage: Stage = {
		home = home,
		folder = home,
		root = root,
		flash = Ui.new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 3,
			Parent = root,
		}),
		tone = tone,
		themes = { Kit.themeOf(reveal.parents[1]), Kit.themeOf(reveal.parents[2]) },
		color = color,
		shards = {},
		push = 0,
		orbit = 0,
		zoom = 0,
		tremble = 0,
		joltAt = 0,
		jolt = 0,
		view = BASE,
		lift = 0,
		roll = 0,
		look = Vector3.zero,
		lens = FIELD_OF_VIEW,
		calm = false,
		mirror = Catalog.mirrored(reveal.def),
		sky = BLACK,
		glow = 0.9,
		ready = false,
		hurry = false,
	}
	stage.color = Kit.vivid(color, stage.themes[1])
	if planets[1] == planets[2] then
		stage.color = stage.color:Lerp(stage.themes[1].glow, 0.25)
	end
	if reveal.parents[1].id == reveal.parents[2].id then
		-- Two of a kind: the second one in brighter colours.
		local twin = stage.themes[2]
		twin.accent = twin.accent:Lerp(WHITE, 0.45)
		twin.glow = twin.glow:Lerp(WHITE, 0.45)
	end

	buildBars(root)
	local hint = Ui.label("Tippen zum Überspringen", 14, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.9625),
		Size = UDim2.new(0.8, 0, 0, 18),
		TextColor3 = Color3.fromRGB(120, 125, 150),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
		Parent = root,
	})
	local acts = Catalog.acts(stage, rank, reveal.def)
	table.insert(acts, Result.act(stage, reveal, rank))
	local runner = runActs(stage, acts, Elements.attach(stage, rank), hint, finish)
	Ui.button("", BLACK, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
		Parent = root,
	}, runner.tap):ClearAllChildren()
	Score.open()
	table.insert(cleanups, Score.close)
	local ambient = Lighting.Ambient
	Lighting.Ambient = AMBIENT
	table.insert(cleanups, function()
		Lighting.Ambient = ambient
	end)
	table.insert(cleanups, hideSky())
	table.insert(cleanups, hideScreens())
	table.insert(cleanups, takeCamera())
	table.insert(cleanups, function()
		home:Destroy()
		tone:Destroy()
		bloom:Destroy()
		ProximityPromptService.Enabled = true
		setControls(true)
	end)
	ProximityPromptService.Enabled = false
	setControls(false)
	run(function()
		runner.step()
		bloom.Intensity += (stage.glow - bloom.Intensity) * 0.2
	end)
end

-- For the test panel: one show after the other.
-- Returns what is shown.
type Preview = { a: string, b: string, tier: number, trait: string }
local PREVIEWS: { Preview } = {
	-- All twelve stories first, then the mutations and the weaker ones.
	{ a = "fire_phoenix", b = "ember_scorpion", tier = 6, trait = "None" },
	{ a = "volcano_dragon", b = "coal_wolf", tier = 6, trait = "None" },
	{ a = "comet_lion", b = "magma_bull", tier = 6, trait = "None" },
	{ a = "tesla_colossus", b = "thunder_ram", tier = 7, trait = "None" },
	{ a = "volt_griffin", b = "neon_viper", tier = 7, trait = "None" },
	{ a = "storm_dragon", b = "storm_raven", tier = 7, trait = "None" },
	{ a = "giant_mammoth", b = "polar_bear", tier = 8, trait = "None" },
	{ a = "glacier_kraken", b = "snow_hare", tier = 8, trait = "None" },
	{ a = "ice_dragon", b = "polar_bear", tier = 8, trait = "None" },
	{ a = "anubis_guard", b = "scarab", tier = 9, trait = "None" },
	{ a = "horus_falcon", b = "anubis_guard", tier = 9, trait = "None" },
	{ a = "pharaoh_titan", b = "anubis_guard", tier = 9, trait = "None" },
	{ a = "volcano_turtle", b = "tesla_colossus", tier = 6, trait = "Gold" },
	{ a = "giant_mammoth", b = "volcano_turtle", tier = 8, trait = "Diamond" },
	{ a = "pharaoh_titan", b = "giant_mammoth", tier = 9, trait = "Rainbow" },
	{ a = "ember_scorpion", b = "spark_hedgehog", tier = 1, trait = "None" },
	{ a = "shock_eel", b = "thunder_ram", tier = 3, trait = "None" },
	{ a = "ember_scorpion", b = "thunder_ram", tier = 4, trait = "None" },
	{ a = "giant_mammoth", b = "shock_eel", tier = 5, trait = "Gold" },
}

local previewed = 0
function FusionShow.preview(index: number?): string
	previewed = (index or previewed + 1) - 1
	previewed = previewed % #PREVIEWS + 1
	local entry = PREVIEWS[previewed]
	local trait = MutationLogic.traitInfo(entry.trait)
	local def = Creatures.get(Hybrids.id(entry.a, entry.b, entry.tier, Hybrids.ALL_PARTS))
	FusionShow.play({
		def = def,
		trait = trait,
		quality = Config.QUALITY_MAX,
		odds = if entry.tier >= Config.SHOW_MIN_TIER
			then MutationLogic.showOdds(entry.tier, entry.trait)
			else nil,
		parents = { Creatures.get(entry.a), Creatures.get(entry.b) },
		quick = false,
	})
	return `{Creatures.RARITY_NAMES[entry.tier]} {def.planet}`
		.. (if trait then ` {trait.name}` else "")
end

function FusionShow.init()
	gui = Ui.screen("FusionShow", 34)
	gui.IgnoreGuiInset = true
end

return FusionShow
