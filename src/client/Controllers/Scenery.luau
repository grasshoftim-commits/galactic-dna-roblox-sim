--!strict
-- Dresses the planet where the player is: stony cliffs with ledges and waterfalls, plates and plants
-- on the ground, lanterns and small animals. It is built on arrival and thrown away on departure,
-- so that only one planet at a time costs anything. Only for the eye.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = script.Parent.Parent
local Blocks = require(Client.Scenery.Blocks)
local Cliffs = require(Client.Scenery.Cliffs)
local ClientState = require(Client.ClientState)
local Life = require(Client.Scenery.Life)
local Meadow = require(Client.Scenery.Meadow)
local Planets = require(Shared.Planets)
local Shapes = require(Client.Scenery.Shapes)
local Themes = require(Client.Scenery.Themes)

local TOUCH_SHARE = 0.55 -- phones get fewer things

local Scenery = {}

local here: string? = nil
local folder: Folder? = nil
local life: Life.Life? = nil

local function build(id: string, parent: Folder)
	local planet = Planets.find(id)
	local theme = Themes[id]
	local world = Workspace:WaitForChild("GameWorld")
	local landscape = world:FindFirstChild(`{id:sub(1, 1):upper()}{id:sub(2)}Planet`)
	if not planet or not theme or not landscape then
		return
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { landscape }
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local place: Cliffs.Place = {
		origin = planet.origin,
		radius = planet.radius,
		folder = parent,
		landscape = landscape,
		theme = theme,
		params = params,
		alive = function()
			return folder == parent
		end,
		share = if touch then TOUCH_SHARE else 1,
	}
	local own = Life.new(theme, planet.origin.Y)
	Life.addFlyers(own, parent, place.share)
	life = own
	local lantern = Blocks.shape(Shapes.lantern(theme))
	local plants: { Blocks.Shape } = {}
	for index, prop in theme.props do
		plants[index] = Blocks.shape(Shapes.plant(prop.kind, prop.colors, index * 7))
		task.wait()
	end
	if place.alive() then
		Cliffs.build(place, own, lantern, plants)
	end
	if place.alive() then
		Meadow.build(place, own, lantern, plants)
	end
end

local function update()
	local snapshot = ClientState.get()
	local planet = if snapshot then snapshot.planet else nil
	if planet == here then
		return
	end
	here = planet
	life = nil
	if folder then
		folder:Destroy()
		folder = nil
		Blocks.release()
	end
	if planet then
		local fresh = Instance.new("Folder")
		fresh.Name = "Scenery"
		fresh.Parent = Workspace
		folder = fresh
		task.spawn(function()
			local ok, message = pcall(build, planet, fresh)
			if not ok then
				warn(`[Scenery] {message}`) -- the planet stays as the server built it
			end
		end)
	end
end

function Scenery.start()
	ClientState.observe(update)
	update()
	RunService.PreRender:Connect(function(dt)
		local camera, own = Workspace.CurrentCamera, life
		if camera and own then
			Life.update(own, camera.CFrame, os.clock(), dt)
		end
	end)
end

return Scenery
