--!strict
-- A small card at the top of the screen when one of the best creatures of a planet appears, wherever the
-- player is right now: who it is, on which planet, and that it is worth the trip.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Net = require(Shared.Net)
local Planets = require(Shared.Planets)
local Types = require(Shared.Types)

local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)
local Hud = require(script.Parent.Hud)

local COLORS = Ui.COLORS
local SECONDS = 7
local MAX_WAITING = 3
local HEIGHT = 84
local SHOWN, HIDDEN = UDim2.new(0.5, 0, 0, 6), UDim2.new(0.5, 0, 0, -HEIGHT - 70)
local SLIDE_IN = TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SLIDE_OUT = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

type News = { def: Types.CreatureDef, ufo: boolean }

local RareNews = {}

local gui: ScreenGui
local waiting: { News } = {}
local busy = false

local function picture(def: Types.CreatureDef, color: Color3, parent: Instance)
	local viewport = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(175, 175, 205),
		BackgroundColor3 = color:Lerp(COLORS.dark, 0.75),
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(-0.6, -1, 0.8),
		Position = UDim2.fromOffset(9, 9),
		Size = UDim2.fromOffset(HEIGHT - 18, HEIGHT - 18),
		Parent = parent,
	}, { Ui.corner(10) })
	task.spawn(function()
		CreatureModel.prepare(def)
		if not viewport.Parent then
			return -- the news are over already
		end
		local model, _, _, sculpts = CreatureModel.build(def, 1)
		CreatureModel.chunky(sculpts)
		model.Parent = viewport
		local size = model:GetExtentsSize().Magnitude
		local camera = Instance.new("Camera")
		camera.FieldOfView = 35
		camera.CFrame = CFrame.lookAt(Vector3.new(0.55, 0.3, -1).Unit * size * 1.35, Vector3.zero)
		camera.Parent = viewport
		viewport.CurrentCamera = camera
	end)
end

local function show(news: News)
	local def = news.def
	local color = Creatures.RARITY_COLORS[def.tier]
	local planet = Planets.find(def.planet)
	local card = Ui.panel({
		AnchorPoint = Vector2.new(0.5, 0),
		Position = HIDDEN,
		Size = UDim2.new(0.92, 0, 0, HEIGHT),
		Parent = gui,
	}, color)
	Ui.sizeLimit(Vector2.zero, Vector2.new(470, HEIGHT)).Parent = card
	picture(def, color, card)
	local function line(text: string, y: number, height: number, size: number, tint: Color3)
		return Ui.label(text, size, {
			Position = UDim2.fromOffset(HEIGHT + 4, y),
			Size = UDim2.new(1, -HEIGHT - 16, 0, height),
			TextColor3 = tint,
			Parent = card,
		})
	end
	local rarity = Creatures.RARITY_NAMES[def.tier]:upper()
	line(
		if news.ufo
			then `🛸 {rarity} MIT UFO x{Config.UFO_MULTIPLIER}!`
			else `✨ {rarity} GESICHTET!`,
		9,
		19,
		16,
		color
	)
	line(def.name, 27, 28, 26, COLORS.text).Font = Enum.Font.FredokaOne
	local place = if planet then planet.name else "einem Planeten"
	line(`ist auf dem {place} erschienen – hol es dir!`, 56, 18, 15, COLORS.muted)

	Sfx.play("perfect", 0.75)
	Hud.makeRoom(HEIGHT)
	TweenService:Create(card, SLIDE_IN, { Position = SHOWN }):Play()
	task.wait(SECONDS)
	local out = TweenService:Create(card, SLIDE_OUT, { Position = HIDDEN })
	out:Play()
	Hud.makeRoom(0)
	out.Completed:Wait()
	card:Destroy()
end

function RareNews.init()
	gui = Ui.screen("RareNews", 45)
end

function RareNews.start()
	Net.event("RareSpawn").OnClientEvent:Connect(function(creatureId: string, ufo: boolean?)
		local def = Creatures.find(creatureId)
		if not def then
			return
		end
		table.insert(waiting, { def = def, ufo = ufo == true })
		if #waiting > MAX_WAITING then
			table.remove(waiting, 1)
		end
		if busy then
			return
		end
		busy = true
		while #waiting > 0 do
			show(table.remove(waiting, 1) :: News)
		end
		busy = false
	end)
end

return RareNews
