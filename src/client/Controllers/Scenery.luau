--!strict
-- Dresses the planet where the player is: stony cliffs with ledges and waterfalls, plates and plants
-- on the ground, lanterns and small animals. It is built on arrival and thrown away on departure,
-- so that only one planet at a time costs anything. Between two flights the lobby is dressed the
-- same way. Only for the eye.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Client = script.Parent.Parent
local BrickMesh = require(Client.BrickMesh)
local Blocks = require(Client.Scenery.Blocks)
local Cliffs = require(Client.Scenery.Cliffs)
local ClientState = require(Client.ClientState)
local Ground = require(Client.Scenery.Ground)
local Life = require(Client.Scenery.Life)
local Lobby = require(Client.Scenery.Lobby)
local Meadow = require(Client.Scenery.Meadow)
local Models = require(Client.Scenery.Models)
local Planets = require(Shared.Planets)
local Shapes = require(Client.Scenery.Shapes)
local Themes = require(Client.Scenery.Themes)

local ROOM_TIME = 2 -- seconds to wait for it
local TOUCH_SHARE = 0.55 -- phones get fewer things

local Scenery = {}

local here: string? = nil
local folder: Folder? = nil
local life: Life.Life? = nil

-- The creatures leave some memory for the things of a place.
local function makeRoom(id: string, alive: () -> boolean)
	BrickMesh.reserve(Models.triangles(id))
	local patience = os.clock() + ROOM_TIME
	while not BrickMesh.hasRoom() and os.clock() < patience and alive() do
		task.wait(0.1)
	end
end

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
		id = id,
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
	makeRoom(id, place.alive)
	local own = Life.new(theme, planet.origin.Y)
	Life.addFlyers(own, parent, place.share)
	life = own
	local pictures = Ground.build(place)
	if not place.alive() then
		return
	end
	Models.dress(landscape, parent, id, place.alive)
	if not place.alive() then
		return
	end
	local lantern = Models.shape(`{id}_lantern`, Shapes.lantern(theme))
	local plants: { Blocks.Shape } = {}
	for index, prop in theme.props do
		plants[index] = Models.get(prop.kind)
			or Blocks.shape(Shapes.plant(prop.kind, prop.colors or {}, index * 7))
		task.wait()
	end
	if place.alive() then
		Cliffs.build(place, own, lantern, plants)
	end
	if place.alive() then
		Meadow.build(place, own, lantern, plants, pictures)
	end
end

local function buildLobby(parent: Folder)
	local function alive(): boolean
		return folder == parent
	end
	makeRoom(Lobby.ID, alive)
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	local world = Workspace:WaitForChild("GameWorld")
	Lobby.build(world, parent, if touch then TOUCH_SHARE else 1, alive, function()
		Models.dress(world, parent, Lobby.ID, alive)
	end)
end

local function update()
	local snapshot = ClientState.get()
	if not snapshot then
		return
	end
	local planet = snapshot.planet or Lobby.ID
	if planet == here then
		return
	end
	here = planet
	life = nil
	if folder then
		folder:Destroy()
		folder = nil
		Blocks.release()
		Models.forget()
		BrickMesh.reserve(0)
	end
	local fresh = Instance.new("Folder")
	fresh.Name = "Scenery"
	fresh.Parent = Workspace
	folder = fresh
	task.spawn(function()
		local ok, message
		if planet == Lobby.ID then
			ok, message = pcall(buildLobby, fresh)
		else
			ok, message = pcall(build, planet, fresh)
		end
		if not ok then
			warn(`[Scenery] {message}`) -- everything stays as the server built it
		end
	end)
end

function Scenery.start()
	ClientState.observe(update)
	update()
	RunService.PreRender:Connect(function(dt)
		local camera, own = Workspace.CurrentCamera, life
		if camera and own then
			Life.update(own, camera.CFrame, os.clock(), dt)
			Models.turn(Workspace:GetServerTimeNow())
		end
	end)
end

return Scenery
