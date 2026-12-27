--!strict
-- The show after every fusion, seen only by the owner. Show.Catalog has the animations: short and
-- friendly ones for common results, long and scary ones for the rare. Show.Result ends all of them.
-- Built far away from everything else, the camera is taken there for some seconds.
-- When the camera must stay where it is, sparks and a card above the running game replace it.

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
local ShotSound = require(script.Parent.ShotSound)
local Ui = require(script.Parent.Ui)

type Stage = Kit.Stage
type Act = Kit.Act
export type Reveal = Result.Reveal

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local FIELD_OF_VIEW = 60
local ROOM = 300
local FOLLOW = 7 -- how quickly the camera follows
local TAP_PAUSE = 0.6 -- the tap that skips the scenes must not close the result as well
local CLIMB_SHARE = 0.75 -- how far the number gets before the result
local KEEP_GUIS = { FusionShow = true, MutationResult = true, Toasts = true }

local FusionShow = {}

local gui: ScreenGui
local stop: (() -> ())? = nil

local function buildRoom(folder: Folder)
	for _, axis in { Vector3.xAxis, Vector3.yAxis, Vector3.zAxis } do
		for _, side in { -1, 1 } do
			local size = Vector3.one * ROOM * 2 - axis * (ROOM * 2 - 1)
			Kit.part(folder, size, BLACK).CFrame = BASE * CFrame.new(axis * ROOM * side)
		end
	end
	local random = Random.new(7)
	for _ = 1, 110 do
		local direction = random:NextUnitVector()
		local at = Vector3.new(direction.X, direction.Y, math.abs(direction.Z) + 0.2).Unit * 230
		local bright = random:NextNumber(0.25, 1)
		local star = Kit.part(folder, Vector3.one * bright * 1.1, BLACK:Lerp(WHITE, bright), true)
		star.CFrame = BASE * CFrame.new(at)
	end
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
	local rank = Catalog.rank(reveal.def.tier, reveal.trait)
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
	ShotSound.boom(Workspace.CurrentCamera.CFrame.Position, "charge", 0.35)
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
		ShotSound.boom(Workspace.CurrentCamera.CFrame.Position, "bang", 0.3)
		moveCard = Result.card(root, reveal, finish)
	end
end

type Runner = { step: () -> (), tap: () -> () }

-- Runs the scenes one after the other and moves the camera. The last one is the result.
local function runActs(
	stage: Stage,
	acts: { Act },
	climb: Result.Climb?,
	elements: Elements.Handle,
	hint: TextLabel,
	finish: () -> ()
): Runner
	local room = Instance.new("Folder")
	room.Name = "Room"
	buildRoom(room)
	room.Parent = stage.home
	local current, startedAt = 0, 0
	local before, total = 0, 0 -- seconds of the scenes that are over and of all together
	for index = 1, #acts - 1 do
		total += acts[index].seconds
	end
	local last = os.clock()
	local flowed = 0
	local push, orbit, zoom = 0, 0, 0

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
		if climb and new.goal then
			climb.goTo(new.goal, new.seconds)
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
			if not old.keep then
				stage.folder:Destroy()
			end
			before += old.seconds
			begin(current + 1)
		end
		local act = acts[current]
		local time = now - startedAt
		act.update(math.clamp(time / math.max(act.seconds, 0.01), 0, 1), math.max(time, 0))
		if climb and current < #acts then
			climb.step()
		end
		flowed += passed * stage.flow
		for _, move in stage.movers do
			move(now, flowed)
		end
		Kit.moveShards(stage, now)
		elements.step(passed, math.clamp((before + time) / math.max(total, 0.01), 0, 1))

		local follow = 1 - math.exp(-FOLLOW * passed)
		push += (stage.push - push) * follow
		orbit += (stage.orbit - orbit) * follow
		zoom += (stage.zoom - zoom) * follow
		local shake = stage.tremble + stage.jolt * math.exp(-5 * (now - stage.joltAt))
		local wobble = Vector3.new(math.noise(now * 13, 1), math.noise(now * 13, 2), 0) * shake * 2
		local camera = Workspace.CurrentCamera
		-- Portrait screens are narrow, so the camera stands farther back.
		local shape = camera.ViewportSize
		local back = math.clamp(shape.Y / math.max(shape.X, 1), 1, 1.8)
		local eye = CFrame.Angles(0, orbit, 0)
			* Vector3.new(Kit.EYE.X, Kit.EYE.Y, Kit.EYE.Z * back + push)
		stage.view = CFrame.lookAt(BASE * (eye + wobble), BASE * (wobble * 1.4))
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = FIELD_OF_VIEW + zoom
		camera.CFrame = stage.view
		camera.Focus = BASE
	end

	-- The first tap skips the scenes, the next one closes the result.
	local function tap()
		if current == #acts then
			if os.clock() - startedAt > TAP_PAUSE then
				finish()
			end
			return
		end
		for _, child in stage.home:GetChildren() do
			if child ~= room and child ~= elements.folder then
				child:Destroy()
			end
		end
		table.clear(stage.shards)
		table.clear(stage.movers)
		stage.hole, stage.flow, stage.tilt = false, 1, 0
		stage.tone.Saturation, stage.tone.Contrast, stage.tone.Brightness = 0, 0, 0
		begin(#acts)
	end
	return { step = step, tap = tap }
end

-- The scenes of one animation and the result.
local function chooseActs(
	stage: Stage,
	reveal: Reveal,
	animation: Catalog.Animation,
	climb: Result.Climb?,
	rank: number
): { Act }
	local acts = animation.acts(stage, Catalog.seconds(rank), reveal.def, reveal.parents)
	local odds = reveal.odds
	if odds then
		for index, act in acts do
			act.goal = math.max(math.round(odds ^ (index / #acts * CLIMB_SHARE)), 2)
		end
	end
	table.insert(acts, Result.act(stage, reveal, climb, rank))
	return acts
end

-- The bricks of the result are built during the show, so that they are ready at its end. If there
-- is room, the parents get theirs as well.
local function orderBricks(reveal: Reveal, withParents: boolean)
	local order = Kit.pieces(reveal.def, Kit.RESULT_SIZE)
	local triangles = 0
	for _, name in order do
		triangles += BrickMesh.triangles(name)
	end
	if withParents then
		for _, parent in reveal.parents do
			local extra: { string } = {}
			local cost = 0
			for _, name in Kit.pieces(parent, Kit.PARENT_SIZE) do
				if not table.find(order, name) then
					table.insert(extra, name)
					cost += BrickMesh.triangles(name)
				end
			end
			if triangles + cost <= BrickMesh.limit() * 0.8 then
				triangles += cost
				table.move(extra, 1, #extra, #order + 1, order)
			end
		end
	end
	local names: { [string]: boolean } = {}
	for _, name in order do
		names[name] = true
	end
	BrickMesh.pin(names)
	for _, name in order do
		BrickMesh.get(name) -- starts the work, the result comes first
	end
end

-- Calls `done` when the result is closed.
function FusionShow.play(reveal: Reveal, done: (() -> ())?)
	if stop then
		stop()
	end
	local color = Result.colorOf(reveal)
	local rank = Catalog.rank(reveal.def.tier, reveal.trait)
	local planets = { reveal.parents[1].planet, reveal.parents[2].planet }
	local animation = Catalog.pick(rank, planets, reveal.animation)
	orderBricks(reveal, animation.parents == true and not reveal.quick)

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
				warn(`[FusionShow] {animation.id}: {problem}`)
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
		hole = false,
		shards = {},
		push = 0,
		orbit = 0,
		zoom = 0,
		tremble = 0,
		joltAt = 0,
		jolt = 0,
		view = BASE,
		flow = 1,
		tilt = 0,
		movers = {},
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
	local climb = if reveal.odds then Result.climb(root) else nil
	local hint = Ui.label("Tippen zum Überspringen", 14, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.9625),
		Size = UDim2.new(0.8, 0, 0, 18),
		TextColor3 = Color3.fromRGB(120, 125, 150),
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
		Parent = root,
	})
	local acts = chooseActs(stage, reveal, animation, climb, rank)
	local runner = runActs(stage, acts, climb, Elements.attach(stage, rank), hint, finish)
	Ui.button("", BLACK, {
		AutoButtonColor = false,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 9,
		Parent = root,
	}, runner.tap):ClearAllChildren()
	table.insert(cleanups, hideSky())
	table.insert(cleanups, hideScreens())
	table.insert(cleanups, takeCamera())
	table.insert(cleanups, function()
		home:Destroy()
		tone:Destroy()
		ProximityPromptService.Enabled = true
		setControls(true)
	end)
	ProximityPromptService.Enabled = false
	setControls(false)
	run(runner.step)
end

-- For the test panel: every animation in turn, without a real fusion. Every round has other
-- planets for the same animation, and sometimes an extra mutation. Returns what is shown.
local PREVIEW_PARENTS = {
	{ "ember_scorpion", "thunder_ram" }, -- mixed
	{ "shock_eel", "tesla_colossus" }, -- electro
	{ "spark_hedgehog", "volcano_turtle" }, -- magma
}
local PREVIEW_TRAITS = { "None", "Gold", "None", "Diamond", "None", "Rainbow" }
local PREVIEW_UFO = 5 -- every fifth one has the UFO trait

local function previewPair(count: number, planet: string?): { string }
	for shift = 0, #PREVIEW_PARENTS - 1 do
		local pair = PREVIEW_PARENTS[(count + shift) % #PREVIEW_PARENTS + 1]
		for _, id in pair do
			if not planet or Creatures.get(id).planet == planet then
				return pair
			end
		end
	end
	return PREVIEW_PARENTS[1]
end

local previewed, previews = 0, 0
function FusionShow.preview(id: string?): string
	previewed = previewed % #Catalog.LIST + 1
	local animation = Catalog.LIST[previewed]
	for index, other in Catalog.LIST do
		if other.id == id then
			previewed, animation = index, other
		end
	end
	-- One step more after every round, so that nothing stays together for ever.
	local round = previews // #Catalog.LIST
	local pair = previewPair(previewed + round, animation.planet)
	local traitId = PREVIEW_TRAITS[(previews + round) % #PREVIEW_TRAITS + 1]
	local trait = MutationLogic.traitInfo(traitId)
	local ufo = (previews + round) % PREVIEW_UFO == PREVIEW_UFO - 1
	previews += 1
	-- The extra mutation raises the rank, the animation must still fit.
	local rank = math.random(animation.from, animation.to)
	local tier = math.max(rank - (Catalog.rank(1, trait) - 1), 1)
	local parts = math.random(1, Hybrids.ALL_PARTS)
	local a, b = Creatures.get(pair[1]), Creatures.get(pair[2])
	FusionShow.play({
		def = Creatures.get(Hybrids.id(pair[1], pair[2], tier, parts)),
		trait = trait,
		ufo = ufo,
		quality = Config.QUALITY_MAX,
		odds = if tier >= Config.SHOW_MIN_TIER then MutationLogic.showOdds(tier, traitId) else nil,
		parents = { a, b },
		quick = false,
		animation = animation.id,
	})
	local text = `{animation.name} ({Creatures.RARITY_NAMES[tier]}, {a.planet}+{b.planet}`
	if trait then
		text ..= `, {trait.name}`
	end
	return text .. (if ufo then ", UFO)" else ")")
end

function FusionShow.init()
	gui = Ui.screen("FusionShow", 34)
	gui.IgnoreGuiInset = true
end

return FusionShow
