--!strict
-- The planets of the game as seen from the lobby: one row in the southern sky, every next planet
-- is further away and higher. Those the own rocket reaches look like small versions of themselves;
-- of the others only the grey shape is there. The name stands beside every one of them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Globe = require(script.Parent.Parent.Space.Globe)
local Planets = require(Shared.Planets)

-- The row passes the roofs of the labs on the right and ends above the news screen. It ends before
-- the nebula and the stars of SkyFx (1500 and 1700 studs away), which would cover the last planets.
local FIRST = Vector3.new(-430, 182, 418)
local LAST = Vector3.new(40, 808, 1118)
local BUNCHED = 1.45 -- above 1 the near planets are closer together, so the row looks even
local RADIUS = 30
local RANGE = 1500 -- of the camera from the lobby; on the planets nothing is shown
local LABEL_RANGE = 2200
local TURN_SPEED = 0.05 -- radians per second
local TICK = 1 / 15 -- far away and slow, that looks smooth
local AXIS = Vector3.new(0.12, 1, 0.05).Unit
local WHITE = Color3.new(1, 1, 1)
local GREY = Color3.fromRGB(92, 92, 104) -- of a planet nobody has reached yet
local PALE = Color3.fromRGB(196, 196, 208)

type Stop = {
	planet: Planets.Planet,
	centre: Vector3,
	model: Model?,
	open: boolean?, -- nil until the first snapshot
	glow: Frame,
	name: TextLabel,
}

local PlanetRow = {}

local folder: Folder
local stops: { Stop } = {}

local function billboard(anchor: BasePart, size: UDim2, offset: Vector3): BillboardGui
	local gui = Instance.new("BillboardGui")
	gui.Size = size
	gui.StudsOffset = offset
	gui.LightInfluence = 0
	gui.MaxDistance = LABEL_RANGE
	gui.Parent = anchor
	return gui
end

-- Circles on top of each other: the glow gets weaker towards the outside.
local function buildGlow(anchor: BasePart, color: Color3): Frame
	local widest = 1.5
	local width = RADIUS * 2 * widest
	local holder = Instance.new("Frame")
	holder.BackgroundTransparency = 1
	holder.Size = UDim2.fromScale(1, 1)
	for _, layer in { { 1.5, 0.93 }, { 1.36, 0.9 }, { 1.24, 0.85 }, { 1.15, 0.76 }, { 1.08, 0.6 } } do
		local halo = Instance.new("Frame")
		halo.AnchorPoint = Vector2.new(0.5, 0.5)
		halo.Position = UDim2.fromScale(0.5, 0.5)
		halo.Size = UDim2.fromScale(layer[1] / widest, layer[1] / widest)
		halo.BorderSizePixel = 0
		halo.BackgroundColor3 = color
		halo.BackgroundTransparency = layer[2]
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = halo
		halo.Parent = holder
	end
	holder.Parent = billboard(anchor, UDim2.fromScale(width, width), Vector3.zero)
	return holder
end

local function buildName(anchor: BasePart, words: string, distance: number): TextLabel
	-- The row climbs to the left, so there is always room at the upper right. A few pixels on top
	-- of the size in studs keep the names readable on phones.
	local size = UDim2.new(distance * 0.15, 60, distance * 0.0185, 7)
	local plate = billboard(anchor, size, Vector3.new(RADIUS * 0.6, RADIUS * 1.1, RADIUS * 1.4))
	plate.SizeOffset = Vector2.new(0.5, 0.5)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextStrokeColor3 = Color3.fromRGB(10, 8, 26)
	label.TextStrokeTransparency = 0.2
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = words
	label.Parent = plate
	return label
end

local function buildStop(planet: Planets.Planet, index: number): Stop
	local share = (index - 1) / math.max(#Planets.LIST - 1, 1)
	local centre = FIRST:Lerp(LAST, share / (share + (1 - share) * BUNCHED))
	local anchor = Instance.new("Part")
	anchor.Name = planet.id
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Position = centre
	anchor.Parent = folder
	return {
		planet = planet,
		centre = centre,
		model = nil,
		open = nil,
		glow = buildGlow(anchor, planet.accent),
		name = buildName(anchor, planet.name, centre.Magnitude),
	}
end

local function setOpen(stop: Stop, open: boolean)
	stop.open = open
	if stop.model then
		stop.model:Destroy()
	end
	local model = Globe.build(stop.planet.id, stop.planet.color, stop.planet.accent, {
		radius = RADIUS,
		detail = 1,
		ring = true,
		world = true,
		shadow = if open then nil else GREY,
	})
	-- The pivot is the middle of the planet, not of everything that stands on it.
	model.WorldPivot = CFrame.identity
	model.PrimaryPart = nil
	model:PivotTo(CFrame.new(stop.centre))
	model.Parent = folder
	stop.model = model
	stop.glow.Visible = open
	stop.name.TextColor3 = if open then stop.planet.accent:Lerp(WHITE, 0.45) else PALE
end

local function turn(time: number)
	for index, stop in stops do
		local model = stop.model
		if model then
			-- The best side starts towards the lobby.
			local look = CFrame.lookAt(stop.centre, Vector3.new(0, stop.centre.Y, 0))
			local spin = CFrame.fromAxisAngle(AXIS, (time * TURN_SPEED + index) % (math.pi * 2))
			model:PivotTo(look * CFrame.Angles(0, math.pi, 0) * spin)
		end
	end
end

function PlanetRow.start()
	folder = Instance.new("Folder")
	folder.Name = "PlanetRow"
	for index, planet in Planets.LIST do
		table.insert(stops, buildStop(planet, index))
	end
	ClientState.observe(function(snapshot)
		for _, stop in stops do
			local open = snapshot.rocketLevel >= stop.planet.rocketLevel
			if stop.open ~= open then
				setOpen(stop, open)
			end
		end
	end)

	local nextTurn = 0
	RunService.PreRender:Connect(function()
		local camera = Workspace.CurrentCamera
		local near = camera ~= nil and camera.CFrame.Position.Magnitude < RANGE
		folder.Parent = if near then Workspace else nil
		if near and os.clock() >= nextTurn then
			nextTurn = os.clock() + TICK
			turn(os.clock())
		end
	end)
end

return PlanetRow
