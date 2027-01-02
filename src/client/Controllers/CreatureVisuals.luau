--!strict
-- Draws a model for every creature hitbox the server owns and animates it by code.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Balance = require(Shared.Util.Balance)
local Config = require(Shared.Config)
local Contract = require(Shared.Contract)
local BrickMesh = require(script.Parent.Parent.BrickMesh)
local ClientState = require(script.Parent.Parent.ClientState)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Cries = require(script.Parent.Parent.Cries)
local Dust = require(script.Parent.Parent.Dust)
local Gait = require(script.Parent.Parent.Gait)
local Motion = require(script.Parent.Parent.Motion)
local Creatures = require(Shared.Creatures)
local MutationLogic = require(Shared.Util.MutationLogic)
local Planets = require(Shared.Planets)
local Research = require(Shared.Research)
local Types = require(Shared.Types)

local FAR_DISTANCE = 170 -- beyond this a creature only updates a few times per second
local FAR_INTERVAL = 0.25
local BEHIND_INTERVAL = 0.1 -- behind the camera
-- Creatures that stand still move so little that fewer updates look the same from a distance.
local CALM_SPEED = 0.5
local CALM_NEAR, CALM_MIDDLE = 28, 60
local CALM_MIDDLE_INTERVAL, CALM_INTERVAL = 0.03, 0.06
local LIMB_DISTANCE = 110 -- beyond this legs and wings stand still; giants count as closer
local NOTICE_DISTANCE = 26 -- how near something must be to be looked at
local RAINBOW_INTERVAL = 0.1 -- also for flowing lava
local LAVA_SPEED = 5
-- The strongest creature rears up now and then and spits plasma and lava.
local ROAR_EVERY, ROAR_SECONDS = 9, 2.4
local WILD_LABEL_DISTANCE = 48 -- from the camera to the surface; only what is close has a name
local ACTIVE_LABEL_DISTANCE = 180 -- stunned or angry: the player needs the countdown
-- Small bricks are only worth it near the camera, and only for a few creatures at a time.
local BRICK_DISTANCE, BRICK_CREATURES = 85, 14
local BRICK_DISTANCE_TOUCH, BRICK_CREATURES_TOUCH = 50, 7
local BRICK_INTERVAL = 0.2
-- The nearest wild creatures have an outline in the colour of their rarity, so that nobody takes
-- them for a part of the landscape.
local OUTLINE_DISTANCE, OUTLINES, OUTLINES_TOUCH = 140, 12, 6
local OUTLINE_ALPHA = 0.15
local BRICK_FAR_DISTANCE = 1500
local TIP_INTERVAL = 1 -- seconds
local PEN_LABEL_DISTANCE = 34 -- up to twenty of them share one enclosure

local WHITE = Color3.new(1, 1, 1)
local ANGRY_RED = Color3.fromRGB(255, 35, 25)
local STAR_YELLOW = Color3.fromRGB(255, 225, 80)

-- Flowing lava: a bright wave runs down from part to part.
type Lava = { part: BasePart, dim: Color3, bright: Color3, height: number }

type Visual = {
	hitbox: BasePart,
	connection: RBXScriptConnection?,
	dirty: boolean,
	creatureId: string?,
	trait: string?,
	ufo: boolean,
	size: Types.Size, -- how large it came out of the machine
	state: string?,
	wakeAt: number?,
	leavesAt: number?, -- server time when it despawns
	-- Only set while a model exists:
	def: Types.CreatureDef?,
	model: Model?,
	core: BasePart?,
	limbs: { CreatureModel.Limb },
	rainbow: { BasePart }, -- parts that change their colour all the time
	lava: { Lava },
	skins: { CreatureModel.Skin },
	sculpts: { CreatureModel.Sculpt },
	detail: number, -- of the bricks, see showBricks
	roars: { ParticleEmitter },
	roar: number, -- 0 calm, 1 in the middle of a roar
	motion: Motion.Motion?, -- how its body moves
	senses: Motion.Senses,
	label: TextLabel?,
	header: string,
	baseColors: { [BasePart]: Color3 },
	halfHeight: number,
	halfWidth: number,
	-- State effects:
	angryEffects: { Instance },
	dust: Dust.Dust?, -- only while it hunts
	prey: Player?,
	stars: BasePart?,
	-- Animation:
	elapsed: number, -- time since the last animation update
	seed: number,
	nextRainbow: number, -- time of the next colour change
}

local CreatureVisuals = {}

-- Does it belong to a player?
local function isOwned(visual: { state: string? }): boolean
	return visual.state == "Pen" or visual.state == "Held"
end

local visuals: { [BasePart]: Visual } = {}
local folder: Folder

local function clearStateEffects(visual: Visual)
	for _, effect in visual.angryEffects do
		effect:Destroy()
	end
	table.clear(visual.angryEffects)
	visual.dust = nil
	for part, color in visual.baseColors do
		part.Color = color
	end
	for _, skin in visual.skins do
		skin.surface.Color = skin.color
		skin.surface.EmissiveTint = skin.tint
	end
	for _, sculpt in visual.sculpts do
		CreatureModel.tintBricks(sculpt)
	end
	if visual.stars then
		visual.stars:Destroy()
		visual.stars = nil
	end
end

local function clearModel(visual: Visual)
	clearStateEffects(visual)
	table.clear(visual.baseColors)
	if visual.model then
		visual.model:Destroy()
	end
	visual.def = nil
	visual.model = nil
	visual.core = nil
	visual.limbs = {}
	visual.rainbow = {}
	visual.lava = {}
	visual.skins = {}
	visual.sculpts = {}
	visual.detail = 0
	visual.roars = {}
	visual.label = nil
	visual.motion = nil
end

local function labelDistance(visual: Visual): number
	if isOwned(visual) then
		return PEN_LABEL_DISTANCE + visual.halfWidth + visual.halfHeight * 2
	elseif visual.state == "Stunned" or visual.state == "Chase" then
		return ACTIVE_LABEL_DISTANCE
	end
	-- The label hangs above the back, which is far away on a large creature.
	return WILD_LABEL_DISTANCE + math.max(visual.halfWidth, visual.halfHeight * 1.5)
end

local function createLabel(core: BasePart, top: number, maxDistance: number): TextLabel
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "Info"
	billboard.Size = UDim2.fromOffset(220, 100)
	billboard.SizeOffset = Vector2.new(0, 0.5) -- text grows upwards from the anchor point
	billboard.StudsOffsetWorldSpace = Vector3.new(0, top + 1, 0)
	billboard.MaxDistance = maxDistance
	billboard.LightInfluence = 0
	billboard.ResetOnSpawn = false

	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextSize = 15
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextYAlignment = Enum.TextYAlignment.Bottom
	label.RichText = true
	label.Text = ""
	label.Parent = billboard

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1.5
	stroke.Transparency = 0.3
	stroke.Parent = label

	billboard.Parent = core
	return label
end

-- What a creature may look at: players, and others that make a fuss or simply pass by.
local function interesting(visual: Visual): BasePart?
	local hitbox = visual.hitbox
	local reach = NOTICE_DISTANCE + visual.halfWidth * 2
	local best: BasePart?, bestGap = nil, reach
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and root:IsA("BasePart") then
			local gap = (root.Position - hitbox.Position).Magnitude * 0.7
			if gap < bestGap then
				best, bestGap = root, gap
			end
		end
	end
	for other, its in visuals do
		if other ~= hitbox then
			local gap = (other.Position - hitbox.Position).Magnitude
			if its.state == "Stunned" or its.state == "Chase" then
				gap *= 0.4
			end
			if gap < bestGap then
				best, bestGap = other, gap
			end
		end
	end
	return best
end

-- Height of the ground on the planet of a wild creature.
local function groundOf(visual: Visual): ((position: Vector3) -> number)?
	local def = visual.def
	local planet = if def and not isOwned(visual) then Planets.find(def.planet) else nil
	if not planet then
		return nil
	end
	return function(position)
		return planet.heightAt(position - planet.origin)
	end
end

local function buildModel(visual: Visual)
	clearModel(visual)
	local id = visual.creatureId
	local def = id and Creatures.find(id)
	if not def then
		return -- attributes have not arrived yet
	end

	local trait = if visual.trait then MutationLogic.traitInfo(visual.trait) else nil
	local held = visual.state == "Held"
	local own = if visual.state == "Pen"
		then Creatures.penScale(def) * visual.size.scale
		elseif held then Creatures.heldScale(def, visual.size.scale)
		else def.scale
	local scale = own * (if trait and not held then trait.scale else 1)
	local model, limbs, skins, sculpts = CreatureModel.build(def, scale, trait)
	local core = model.PrimaryPart :: BasePart
	if visual.ufo then
		CreatureModel.addUfoGlow(model, core, sculpts, skins)
	end
	local extents = model:GetExtentsSize()

	for _, child in model:GetChildren() do
		if child:IsA("BasePart") and child ~= core and child.Name ~= CreatureModel.JOINT then
			visual.baseColors[child] = child.Color
			if CreatureModel.isRainbow(child.Name, trait) then
				table.insert(visual.rainbow, child)
			elseif CreatureModel.isLava(child.Name) then
				table.insert(visual.lava, {
					part = child,
					dim = child.Color:Lerp(Color3.fromRGB(200, 25, 0), 0.45),
					bright = child.Color:Lerp(Color3.fromRGB(255, 170, 40), 0.65),
					height = child.Position.Y, -- the core is still in the origin
				})
			end
		end
	end

	visual.def = def
	visual.model = model
	visual.core = core
	visual.limbs = limbs
	visual.skins = skins
	visual.sculpts = sculpts
	for _, child in model:GetDescendants() do
		if child:IsA("ParticleEmitter") and child.Name == CreatureModel.ROAR then
			table.insert(visual.roars, child)
		end
	end
	visual.halfHeight = def.size.Y * scale / 2
	visual.halfWidth = extents.X / 2
	visual.header = string.format(
		'%s\n<font color="#%s">%s</font>',
		def.name,
		Creatures.RARITY_COLORS[def.tier]:ToHex(),
		Creatures.RARITY_NAMES[def.tier]
	)
	visual.label = createLabel(core, extents.Y / 2, labelDistance(visual))
	visual.motion = Motion.new(limbs, def.motion, core.Size, visual.halfWidth, def.id)
	visual.senses.heightAt = groundOf(visual)
	visual.senses.interest = function()
		return interesting(visual)
	end
	model.Parent = folder
end

local function addAngryEffects(visual: Visual, core: BasePart)
	for part, color in visual.baseColors do
		part.Color = color:Lerp(ANGRY_RED, if part.Name == "accent" then 0.85 else 0.5)
	end
	for _, skin in visual.skins do
		skin.surface.Color = skin.color:Lerp(ANGRY_RED, 0.55)
		skin.surface.EmissiveTint = ANGRY_RED
	end
	for _, sculpt in visual.sculpts do
		CreatureModel.tintBricks(sculpt, ANGRY_RED)
	end

	local light = Instance.new("PointLight")
	light.Color = ANGRY_RED
	light.Brightness = 4
	light.Range = math.clamp(visual.halfWidth * 5, 20, 60)
	light.Parent = core

	local steam = Instance.new("ParticleEmitter")
	steam.Texture = "rbxasset://textures/particles/fire_main.dds"
	steam.Color = ColorSequence.new(Color3.fromRGB(255, 130, 60), ANGRY_RED)
	steam.LightEmission = 0.8
	steam.Rate = 25
	steam.Lifetime = NumberRange.new(0.3, 0.6)
	steam.Speed = NumberRange.new(4, 7)
	steam.SpreadAngle = Vector2.new(25, 25)
	steam.Size = NumberSequence.new(math.max(1.8, visual.halfWidth * 0.5), 0)
	steam.Transparency = NumberSequence.new(0.2, 1)
	steam.Parent = core

	local def = visual.def
	if def then
		local dust = Dust.new(core, def.planet, visual.halfWidth)
		visual.dust = dust
		table.insert(visual.angryEffects, dust.spot)
	end
	table.insert(visual.angryEffects, light)
	table.insert(visual.angryEffects, steam)
end

-- Three small stars welded to an invisible hub; spinning the hub moves all of them.
local function createStars(radius: number): BasePart
	local hub = Instance.new("Part")
	hub.Name = "DizzyStars"
	hub.Size = Vector3.one * 0.2
	hub.Transparency = 1
	hub.Anchored = true
	hub.CanCollide = false
	hub.CanTouch = false
	hub.CanQuery = false
	hub.CFrame = CFrame.identity
	for index = 1, 3 do
		local relative = CFrame.Angles(0, index / 3 * math.pi * 2, 0)
			* CFrame.new(0, 0, -radius)
			* CFrame.Angles(math.rad(45), 0, math.rad(45))
		local star = Instance.new("Part")
		star.Size = Vector3.one * (0.3 + radius * 0.17)
		star.Color = STAR_YELLOW
		star.Material = Enum.Material.Neon
		star.Massless = true
		star.CanCollide = false
		star.CanTouch = false
		star.CanQuery = false
		star.CastShadow = false
		star.CFrame = relative
		star.Parent = hub
		local weld = Instance.new("Weld")
		weld.Part0 = hub
		weld.Part1 = star
		weld.C0 = relative
		weld.Parent = star
	end
	return hub
end

-- The training value that is enough to get away from a wild creature, with the gun in the hand.
local function speedTip(visual: Visual): string
	local def, snapshot = visual.def, ClientState.get()
	if not def or not snapshot then
		return ""
	end
	local training = Balance.tempoFor(def, snapshot.gun, Research.speed(snapshot.research))
	if not training then
		return '\n<font color="#FF5A46">Hol dir erst ein besseres Gewehr</font>'
	end
	-- Two digits are enough and do not change all the time.
	if training > 10 then
		local unit = 10 ^ (math.floor(math.log10(training)) - 1)
		training = math.ceil(training / unit) * unit
	end
	local enough = snapshot.speed >= training
	local text = Balance.formatMoney(math.max(training, Config.SPEED_START))
	return `\n<font color="{if enough then "#7CFF8A" else "#FF5A46"}">Tempo-Tipp: {text}{if enough
		then " ✓"
		else ""}</font>`
end

local function updateText(visual: Visual)
	local label = visual.label
	if not label then
		return
	end
	local text = visual.header
	if visual.ufo then
		text ..= `\n<font color="#{Config.UFO_COLOR:ToHex()}" size="19">🛸 UFO x{Config.UFO_MULTIPLIER}</font>`
	end
	if not isOwned(visual) then
		text ..= speedTip(visual)
	end
	if visual.state == "Stunned" and visual.wakeAt then
		local left = math.max(0, visual.wakeAt - Workspace:GetServerTimeNow())
		local seconds = string.format("%.1f", left):gsub("%.", ",")
		local color = if left < 1.5 then "#FF5A46" else "#FFE150"
		text ..= `\n<font color="{color}" size="22">{seconds} s</font>`
	elseif visual.state == "Chase" then
		text = `<font color="#FF3A2A" size="24">WÜTEND!</font>\n{text}`
	elseif visual.leavesAt then
		-- Right below the name.
		local left = math.max(0, math.ceil(visual.leavesAt - Workspace:GetServerTimeNow()))
		text = `{visual.header}\n<font color="#FF4632">Despawnt in {left} s</font>{text:sub(
			#visual.header + 1
		)}`
	elseif isOwned(visual) then
		local trait = if visual.trait then MutationLogic.traitInfo(visual.trait) else nil
		if trait then
			text ..= `\n<font color="#{trait.color:ToHex()}">{trait.name} x{trait.multiplier}</font>`
		end
		local size = visual.size
		if size.scale > 1 then
			text ..= `\n<font color="#{size.color:ToHex()}">{size.name} x{Balance.formatFactor(
				size.multiplier
			)}</font>`
		end
		local quality = visual.hitbox:GetAttribute("Quality")
		if typeof(quality) == "number" then
			text ..= `\nQualität {math.round(quality * 100)} %`
		end
		local income = visual.hitbox:GetAttribute("Income")
		if typeof(income) == "number" then
			text ..= `\n<font color="#7CFF8A">+{Balance.formatIncome(income)} $/s</font>`
		end
	end
	if label.Text ~= text then
		label.Text = text
	end
end

-- Applies the current attributes. Safe to call at any time, in any attribute order.
local function refresh(visual: Visual)
	local hitbox = visual.hitbox
	local id = hitbox:GetAttribute("CreatureId")
	local trait = hitbox:GetAttribute("Trait")
	local ufo = hitbox:GetAttribute("Ufo") == true
	local sizeId = hitbox:GetAttribute("SizeId")
	local size = MutationLogic.sizeInfo(if typeof(sizeId) == "string" then sizeId else nil)
	local state = hitbox:GetAttribute("State")
	local wakeAt = hitbox:GetAttribute("WakeAt")

	local creatureId = if typeof(id) == "string" then id else nil
	local traitId = if typeof(trait) == "string" then trait else nil
	local newState = if typeof(state) == "string" then state else nil
	local stateChanged = newState ~= visual.state
	local lookChanged = creatureId ~= visual.creatureId
		or traitId ~= visual.trait
		or ufo ~= visual.ufo
		or size ~= visual.size

	visual.creatureId = creatureId
	visual.trait = traitId
	visual.ufo = ufo
	visual.size = size
	visual.state = newState
	visual.wakeAt = if typeof(wakeAt) == "number" then wakeAt else nil
	local leavesAt = hitbox:GetAttribute(Contract.LEAVES_AT)
	visual.leavesAt = if typeof(leavesAt) == "number" then leavesAt else nil
	local thief = hitbox:GetAttribute(Contract.THIEF)
	visual.prey = if typeof(thief) == "number" then Players:GetPlayerByUserId(thief) else nil

	if lookChanged or not visual.model then
		buildModel(visual)
		stateChanged = true
	end

	local core = visual.core
	if core and stateChanged then
		clearStateEffects(visual)
		local billboard = core:FindFirstChild("Info")
		if billboard and billboard:IsA("BillboardGui") then
			billboard.MaxDistance = labelDistance(visual)
		end
		if newState == "Chase" then
			addAngryEffects(visual, core)
		elseif newState == "Stunned" then
			local stars = createStars(math.clamp(visual.halfHeight * 0.7, 1.4, 9))
			stars.Parent = folder
			visual.stars = stars
		end
	end
	updateText(visual)
end

-- Whom an angry creature runs after.
local function preyOf(visual: Visual): BasePart?
	local prey = if visual.state == "Chase" then visual.prey else nil
	local character = prey and prey.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return if root and root:IsA("BasePart") then root else nil
end

-- Dust under the feet and the voice, both only as far as they can be noticed.
local function showLife(visual: Visual, motion: Motion.Motion, core: BasePart, close: boolean)
	local landing, cry = motion.landing, motion.cry
	motion.landing, motion.cry = 0, nil
	if not close then
		return
	end
	local dust = visual.dust
	if dust and landing > 0 then
		local place = CFrame.new(motion.landedAt) * CFrame.Angles(0, motion.yaw.at, 0)
		Dust.kick(dust, place, motion.length, landing)
	end
	if cry then
		Cries.play(cry, core, motion.weight, isOwned(visual))
	end
end

-- Starts and ends the roar of the creatures that have one.
local function updateRoar(visual: Visual, time: number)
	if #visual.roars == 0 then
		return
	end
	local moment = (time + visual.seed) % ROAR_EVERY
	local roaring = moment < ROAR_SECONDS and visual.state ~= "Stunned"
	visual.roar = if roaring then math.sin(moment / ROAR_SECONDS * math.pi) else 0
	for _, emitter in visual.roars do
		emitter.Enabled = visual.roar > 0.35
	end
end

local function updateInterval(visual: Visual, distance: number, behind: boolean): number
	local motion = visual.motion
	if distance > FAR_DISTANCE then
		return FAR_INTERVAL
	elseif behind then
		return BEHIND_INTERVAL
	elseif
		(motion ~= nil and motion.pace > CALM_SPEED)
		or visual.state == "Stunned"
		or distance < CALM_NEAR
	then
		return 0
	end
	return if distance < CALM_MIDDLE then CALM_MIDDLE_INTERVAL else CALM_INTERVAL
end

local function animate(visual: Visual, frameTime: number, time: number, camera: CFrame)
	local core, motion = visual.core, visual.motion
	if not core or not motion then
		return
	end
	local hitbox = visual.hitbox

	visual.elapsed += frameTime
	local cameraDistance = (hitbox.Position - camera.Position).Magnitude
	-- Nobody sees the limbs of a creature behind the camera.
	local behind = camera:PointToObjectSpace(hitbox.Position).Z > hitbox.Size.Magnitude

	if
		motion.placed
		and visual.elapsed < updateInterval(visual, cameraDistance - visual.halfWidth, behind)
	then
		return
	end
	local dt = math.max(visual.elapsed, 1e-4)
	visual.elapsed = 0

	local close = cameraDistance - visual.halfWidth < LIMB_DISTANCE and not behind
	local senses = visual.senses
	senses.state = visual.state
	senses.near = close
	senses.wakeIn = if visual.wakeAt then visual.wakeAt - Workspace:GetServerTimeNow() else 100
	updateRoar(visual, time)
	senses.roar = visual.roar
	senses.prey = preyOf(visual)
	local target = hitbox.CFrame * CFrame.new(0, -hitbox.Size.Y / 2, 0)
	if visual.state == "Held" then
		motion.placed = false -- it must not lag behind the hand, nor run in it
	end
	local place, height = Motion.update(motion, target, time, dt, senses)
	if visual.state == "Held" then
		place = hitbox.CFrame -- it cannot walk, the hand carries it
	end
	core.CFrame = place
	showLife(visual, motion, core, close)
	if close then
		Gait.move(visual.limbs, Motion.pose(motion, place, time, senses))
		if time >= visual.nextRainbow then
			visual.nextRainbow = time + RAINBOW_INTERVAL
			for index, part in visual.rainbow do
				part.Color = Color3.fromHSV((time * 0.2 + index * 0.03) % 1, 0.8, 1)
			end
			-- The glow of the lava wanders through the body.
			for _, skin in visual.skins do
				local wave = math.sin(time * 2.4 + skin.height * 0.5)
				skin.surface.EmissiveStrength = skin.strength * (1 + wave * 0.3 + visual.roar)
				if skin.rainbow then
					local color = Color3.fromHSV((time * 0.2 + skin.height * 0.05) % 1, 0.7, 1)
					skin.surface.Color = color
					skin.surface.EmissiveTint = color
				end
			end
			if visual.state ~= "Chase" then -- angry creatures stay red
				for _, lava in visual.lava do
					local wave = math.sin(time * LAVA_SPEED + lava.height * 2.2) * 0.5 + 0.5
					lava.part.Color = lava.dim:Lerp(lava.bright, wave)
				end
			end
		end
	end

	if visual.stars then
		visual.stars.CFrame = CFrame.new(motion.position + Vector3.new(0, height * 2 + 0.6, 0))
			* CFrame.Angles(0, time * 4 % (math.pi * 2), 0)
	end
	if visual.state == "Stunned" then
		updateText(visual) -- countdown
	end
end

-- detail 0: smooth, 1: plates that stay stiff, 2: plates that bend
local function showBricks(visual: Visual, detail: number)
	visual.detail = detail
	for _, sculpt in visual.sculpts do
		-- A piece without bricks stays smooth.
		local wanted = detail > 0 and not BrickMesh.isMissing(sculpt.mesh)
		CreatureModel.setBricks(sculpt, wanted, detail == 1)
		if wanted and visual.state == "Chase" then
			CreatureModel.tintBricks(sculpt, ANGRY_RED)
		end
	end
end

type Entry = { visual: Visual, distance: number }
local outlines: { Highlight } = {}

-- `sorted`: the nearest ones first.
local function updateOutlines(sorted: { Entry }, most: number)
	local used = 0
	for _, entry in sorted do
		local visual = entry.visual
		if used >= most or entry.distance > OUTLINE_DISTANCE then
			break
		end
		if not isOwned(visual) and visual.model and visual.def then
			used += 1
			local outline = outlines[used]
			if not outline then
				outline = Instance.new("Highlight")
				outline.DepthMode = Enum.HighlightDepthMode.Occluded
				outline.FillTransparency = 1
				outline.OutlineTransparency = OUTLINE_ALPHA
				outline.Parent = folder
				outlines[used] = outline
			end
			outline.Adornee = visual.model
			outline.OutlineColor = Creatures.RARITY_COLORS[visual.def.tier]:Lerp(WHITE, 0.35)
			outline.Enabled = true
		end
	end
	for index = used + 1, #outlines do
		outlines[index].Enabled = false
		outlines[index].Adornee = nil
	end
end

-- All creatures are built from plates; only the ones nearby bend.
local function updateBricks(camera: CFrame)
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local reach = if touch then BRICK_DISTANCE_TOUCH else BRICK_DISTANCE
	local most = if touch then BRICK_CREATURES_TOUCH else BRICK_CREATURES
	local all: { Entry } = {}
	local later: { Entry } = {} -- on another planet
	for hitbox, visual in visuals do
		if #visual.sculpts == 0 then
			continue
		end
		local distance = (hitbox.Position - camera.Position).Magnitude - visual.halfWidth * 2
		if visual.detail == 2 then
			distance *= 0.85 -- no flickering at the border
		end
		local entry = { visual = visual, distance = distance }
		if distance < BRICK_FAR_DISTANCE then
			table.insert(all, entry)
		else
			table.insert(later, entry)
			if visual.detail > 0 then
				showBricks(visual, 0)
			end
		end
	end
	table.sort(all, function(a, b)
		return a.distance < b.distance
	end)
	updateOutlines(all, if touch then OUTLINES_TOUCH else OUTLINES)

	-- A second creature of the same kind costs nothing, and neither does bending.
	local wanted: { [string]: boolean } = {}
	local spent = BrickMesh.pinnedTriangles()
	local function reserve(visual: Visual): boolean
		local cost = 0
		for _, sculpt in visual.sculpts do
			local name = sculpt.mesh
			if not wanted[name] then
				cost += BrickMesh.triangles(name)
			end
		end
		if spent + cost > BrickMesh.limit() then
			return false
		end
		spent += cost
		for _, sculpt in visual.sculpts do
			wanted[sculpt.mesh] = true
		end
		return true
	end
	-- All pieces at once, so that no creature is half smooth and half brick.
	local function isReady(visual: Visual): boolean
		local ready = true
		for _, sculpt in visual.sculpts do
			local name = sculpt.mesh
			if not BrickMesh.get(name) and not BrickMesh.isMissing(name) then
				ready = false
			end
		end
		return ready
	end

	local far: { [Visual]: boolean } = {}
	for _, entry in all do
		far[entry.visual] = reserve(entry.visual)
	end
	local near: { [Visual]: boolean } = {}
	local count = 0
	for _, entry in all do
		if entry.distance < reach and count < most and reserve(entry.visual) then
			count += 1
			near[entry.visual] = true
		end
	end
	-- What is left gets the creatures ready that the player may visit next.
	table.sort(later, function(a, b)
		return a.distance < b.distance
	end)
	local prepared: { Visual } = {}
	for _, entry in later do
		if reserve(entry.visual) then
			table.insert(prepared, entry.visual)
		end
	end
	for _, entry in all do
		local visual = entry.visual
		if
			(visual.detail == 2 and not near[visual]) or (visual.detail == 1 and not far[visual])
		then
			-- The memory of the small ones goes to somebody else.
			showBricks(visual, if far[visual] and isReady(visual) then 1 else 0)
		end
	end
	BrickMesh.want(wanted)

	local waiting = false
	for _, entry in all do
		local visual = entry.visual
		if visual.detail == 0 and far[visual] then
			if isReady(visual) then
				showBricks(visual, 1)
			else
				waiting = true
			end
		elseif visual.detail == 0 and visual.def then
			-- No room for its bricks: without a smooth mesh it is made of a few plain blocks.
			CreatureModel.chunkySoon(visual.def, visual.sculpts)
		end
	end
	for _, entry in all do
		-- The small ones take longer; first of all nobody should be smooth any more.
		if near[entry.visual] and entry.visual.detail ~= 2 and not waiting then
			if isReady(entry.visual) then
				showBricks(entry.visual, 2)
			else
				waiting = true
			end
		end
	end
	if not waiting then
		for _, visual in prepared do
			if not isReady(visual) then
				break
			end
		end
	end
end

local function onAdded(instance: Instance)
	if not instance:IsA("BasePart") or visuals[instance] then
		return
	end
	local visual: Visual = {
		hitbox = instance,
		connection = nil,
		dirty = true,
		creatureId = nil,
		trait = nil,
		ufo = false,
		size = Config.SIZES[1],
		state = nil,
		wakeAt = nil,
		def = nil,
		model = nil,
		core = nil,
		limbs = {},
		rainbow = {},
		lava = {},
		skins = {},
		sculpts = {},
		detail = 0,
		roars = {},
		roar = 0,
		motion = nil,
		senses = {
			state = nil,
			roar = 0,
			wakeIn = 100,
			near = false,
			heightAt = nil,
			interest = function()
				return nil
			end,
		},
		label = nil,
		header = "",
		baseColors = {},
		halfHeight = 0,
		halfWidth = 0,
		angryEffects = {},
		dust = nil,
		prey = nil,
		stars = nil,
		elapsed = 0,
		seed = math.random() * 10,
		nextRainbow = 0,
	}
	-- Several attributes usually change together; apply them once in the next frame.
	visual.connection = instance.AttributeChanged:Connect(function()
		visual.dirty = true
	end)
	visuals[instance] = visual
end

local function onRemoved(instance: Instance)
	local visual = visuals[instance :: BasePart]
	if not visual then
		return
	end
	visuals[instance :: BasePart] = nil
	if visual.connection then
		visual.connection:Disconnect()
	end
	clearModel(visual)
end

function CreatureVisuals.start()
	-- Without this the creatures are plain for a moment until their textures arrive.
	task.spawn(function()
		ContentProvider:PreloadAsync({ Shared:WaitForChild("CreatureMeshes") })
	end)
	folder = Instance.new("Folder")
	folder.Name = "CreatureVisuals"
	folder.Parent = Workspace

	CollectionService:GetInstanceAddedSignal(Contract.TAG_CREATURE):Connect(onAdded)
	CollectionService:GetInstanceRemovedSignal(Contract.TAG_CREATURE):Connect(onRemoved)
	for _, instance in CollectionService:GetTagged(Contract.TAG_CREATURE) do
		onAdded(instance)
	end

	-- The tip depends on the place of the creature, the training and the gun.
	task.spawn(function()
		while true do
			task.wait(TIP_INTERVAL)
			for _, visual in visuals do
				if not isOwned(visual) and visual.state ~= "Stunned" then
					updateText(visual)
				end
			end
		end
	end)

	local nextBricks = 0
	RunService.PreRender:Connect(function(dt)
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local cameraFrame = camera.CFrame
		local time = os.clock()
		for _, visual in visuals do
			if visual.dirty then
				visual.dirty = false
				refresh(visual)
			end
			animate(visual, dt, time, cameraFrame)
		end
		if time >= nextBricks then
			nextBricks = time + BRICK_INTERVAL
			updateBricks(cameraFrame)
		end
	end)
end

return CreatureVisuals
