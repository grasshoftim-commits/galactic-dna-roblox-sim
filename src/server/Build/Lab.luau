--!strict
-- One lab on its terrace: sign, mutation machine, treadmill, shelf, rocket pad, and a corridor
-- with pens on both sides. Every lab level adds a row of pens and moves the back wall.
-- Built in local space: the open front looks to -Z, the main avenue lies beyond it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Decor = require(script.Parent.Decor)
local Kit = require(script.Parent.Kit)
local Machine = require(script.Parent.Machine)
local Paving = require(script.Parent.Paving)
local Pen = require(script.Parent.Pen)
local Rocket = require(script.Parent.Rocket)
local Treadmill = require(script.Parent.Treadmill)
local UpgradeButton = require(script.Parent.UpgradeButton)

export type Lab = {
	index: number,
	origin: CFrame,
	height: number, -- of the terrace
	color: Color3,
	folder: Folder,
	spawn: SpawnLocation,
	sign: TextLabel,
	labPad: CFrame, -- both pads look to the side where the rocket hatch is
	planetPad: CFrame,
	labRocket: Model,
	planetRocket: Model,
	launchPrompt: ProximityPrompt,
	returnPrompt: ProximityPrompt,
	machine: BasePart,
	treadmill: Treadmill.Treadmill,
	prompts: { ProximityPrompt },
	upgrade: UpgradeButton.Button,
	rows: { Model }, -- two pens each, the first row is next to the entrance
	back: Model, -- end of the corridor with the back wall
	pens: { Pen.Pen },
	jars: { CFrame },
	props: Folder, -- runtime contents: jars and pen creatures
}

local Lab = {}

-- Local measures; the hub needs them to place the labs.
Lab.FRONT = -42 -- edge of the terrace towards the avenue

-- The corridor starts behind the machine; every row of pens is one segment of it.
local PENS_START = 9.5
local ROW_LENGTH = 14
local END_LENGTH = 8 -- free space between the last row and the back wall
local PEN_X = 15.4

-- Where the inside of a lab of this level ends.
function Lab.depth(level: number): number
	return PENS_START + (Config.PEN_ROWS + level - 1) * ROW_LENGTH + END_LENGTH
end

Lab.BACK = Lab.depth(1) + 2 -- edge of the terrace; larger labs reach beyond it
Lab.RAMP = 20 -- length of the ramp in front of the terrace

local METAL, PANEL, DARK, FLOOR = Kit.METAL, Kit.PANEL, Kit.DARK, Kit.FLOOR
local part, neon, disc = Kit.part, Kit.neon, Kit.disc
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass

local ENTRANCE = -32
local PAD = 40 -- sideways distance of the rocket pad

-- Raised platform with railing and a ramp down to the avenue.
local function buildTerrace(
	folder: Folder,
	origin: CFrame,
	side: number,
	height: number,
	color: Color3
)
	local from, to = side * -24, side * 52 -- the rocket side is wider
	local width, depth = math.abs(to - from), Lab.BACK - Lab.FRONT
	local middle = (from + to) / 2
	local centre = origin * CFrame.new(middle, 0, (Lab.FRONT + Lab.BACK) / 2)
	part(
		folder,
		Vector3.new(width, height + 1.7, depth),
		centre * CFrame.new(0, -height / 2 - 1.1, 0),
		METAL,
		STEEL
	)
	-- The floor of the lab hides the plates below it.
	local start = origin * CFrame.new(middle, 0.05, Lab.FRONT)
	local seed = math.round(math.abs(origin.X * 3 + origin.Z * 7)) + height
	Paving.lay(folder, start, width, depth, Paving.DECK, seed, function(x, z)
		return math.abs(x + middle) < 15 and z > ENTRANCE - Lab.FRONT + 7
	end)

	-- Light strips on the front wall and along the edge.
	local front = origin * CFrame.new(middle, 0, Lab.FRONT)
	neon(folder, Vector3.new(width, 0.25, 0.4), front * CFrame.new(0, 0.05, -0.1), color)
	if height > 0 then
		neon(folder, Vector3.new(width, 0.4, 0.3), front * CFrame.new(0, -height + 1, -0.1), color)
		local ramp = Vector3.new(28, height, Lab.RAMP)
		local rampAt = origin * CFrame.new(0, -height / 2, Lab.FRONT - Lab.RAMP / 2)
		Kit.wedge(folder, ramp, rampAt, FLOOR, Enum.Material.DiamondPlate)
	end
	for _, x in { -14, 14 } do
		local a = origin * Vector3.new(x, -height + 0.15, Lab.FRONT - Lab.RAMP)
		local b = origin * Vector3.new(x, 0.15, Lab.FRONT)
		Kit.beam(folder, a, b, 0.4, color, NEON)
	end

	-- Open at the ramp and in front of the rocket hatch's walkway, closed everywhere else.
	local function rail(a: Vector3, b: Vector3)
		Kit.rail(folder, origin * a, origin * b, color)
	end
	rail(Vector3.new(from, 0, Lab.FRONT + 0.5), Vector3.new(side * -14.5, 0, Lab.FRONT + 0.5))
	rail(Vector3.new(side * 14.5, 0, Lab.FRONT + 0.5), Vector3.new(to, 0, Lab.FRONT + 0.5))
	rail(Vector3.new(to, 0, Lab.FRONT + 0.5), Vector3.new(to, 0, Lab.BACK))
	rail(Vector3.new(from, 0, Lab.FRONT + 0.5), Vector3.new(from, 0, Lab.BACK))
	rail(Vector3.new(side * 23, 0, Lab.BACK - 0.5), Vector3.new(to, 0, Lab.BACK - 0.5))
	rail(Vector3.new(from, 0, Lab.BACK - 0.5), Vector3.new(side * -23, 0, Lab.BACK - 0.5))
end

-- Piece of the room: floor with tiles and both glass walls. It starts at `at` and runs to +Z.
-- `halfVisible`: nothing beyond this distance from the middle can be seen, pens stand there.
local function buildSegment(
	parent: Instance,
	at: CFrame,
	length: number,
	color: Color3,
	halfVisible: number?
)
	local middle = at * CFrame.new(0, 0, length / 2)
	part(parent, Vector3.new(44, 0.22, length), middle * CFrame.new(0, 0.11, 0), DARK, STEEL)
	local paving = Paving.glowing(Paving.LAB, color)
	local seed = math.round(math.abs(at.X * 3 + at.Z * 7))
	Paving.lay(parent, at * CFrame.new(0, 0.4, 0), 44, length, paving, seed, function(x)
		return halfVisible ~= nil and math.abs(x) > halfVisible
	end)
	for _, side in { -1, 1 } do
		local wall = middle * CFrame.new(side * 22, 0, 0)
		local glass =
			part(parent, Vector3.new(0.6, 11, length), wall * CFrame.new(0, 5.5, 0), color, GLASS)
		glass.Transparency = 0.75
		neon(parent, Vector3.new(0.8, 0.5, length), wall * CFrame.new(0, 11.2, 0), color)
		neon(parent, Vector3.new(0.3, 0.2, length), wall * CFrame.new(side * -0.6, 0.5, 0), color)
		part(parent, Vector3.new(1.4, 1.2, length), wall * CFrame.new(0, 0.6, 0), DARK, STEEL)
	end
end

-- Ceiling beam with a lamp, carried by two posts.
local function buildBeam(parent: Instance, at: CFrame, color: Color3)
	part(parent, Vector3.new(45, 0.8, 1.4), at * CFrame.new(0, 14, 0), DARK, STEEL)
	local lamp = neon(parent, Vector3.new(26, 0.3, 0.7), at * CFrame.new(0, 13.5, 0), color)
	Kit.light(lamp, color:Lerp(Color3.new(1, 1, 1), 0.55), 34, 0.45)
	for _, side in { -1, 1 } do
		part(parent, Vector3.new(0.9, 14, 0.9), at * CFrame.new(side * 22, 7, 0), DARK, STEEL)
	end
end

-- Block that carries the floor where the lab is longer than its terrace.
local function buildBase(parent: Instance, at: CFrame, length: number, height: number)
	local size = Vector3.new(45, height + 2, length)
	part(parent, size, at * CFrame.new(0, -height / 2 - 0.95, length / 2), METAL, STEEL)
end

-- End of the corridor: free space, back wall and a big DNA helix. Moves when the lab grows.
local function buildBack(folder: Folder, origin: CFrame, height: number, color: Color3): Model
	local model = Instance.new("Model")
	model.Name = "Back"
	model.WorldPivot = origin
	buildSegment(model, origin, END_LENGTH, color)
	buildBase(model, origin, END_LENGTH + 1.9, height)
	Decor.back(model, origin, END_LENGTH, color)
	local wall = origin * CFrame.new(0, 0, END_LENGTH)
	part(model, Vector3.new(44, 15, 1), wall * CFrame.new(0, 7.5, 0), DARK, STEEL)
	for i = -2, 2 do
		local at = wall * CFrame.new(i * 8.6, 7, -0.6)
		local panel = part(model, Vector3.new(7.6, 11, 0.4), at, color:Lerp(DARK, 0.75), STEEL)
		panel.CanCollide = false
		neon(model, Vector3.new(0.25, 11, 0.3), at * CFrame.new(4.1, 0, -0.2), color)
	end
	for i = 0, 18 do
		local x, angle = -18 + i * 2, i * 0.55
		local rise = math.sin(angle) * 1.7
		for _, side in { -1, 1 } do
			Kit.ellipsoid(
				model,
				Vector3.one * 0.9,
				wall * CFrame.new(x, 10.8 + rise * side, -1.4 + math.cos(angle) * 0.4 * side),
				if side < 0 then Kit.CYAN else color,
				NEON
			)
		end
		local rung = Vector3.new(0.2, math.abs(rise) * 2 + 0.1, 0.2)
		part(model, rung, wall * CFrame.new(x, 10.8, -1.4), PANEL)
	end
	model.Parent = folder
	return model
end

-- Adds a piece of corridor with a pen on either side, both open to the corridor.
local function addRow(lab: Lab)
	local index = #lab.rows + 1
	local at = lab.origin * CFrame.new(0, 0, PENS_START + (index - 1) * ROW_LENGTH)
	local model = Instance.new("Model")
	model.Name = `Row{index}`
	buildSegment(model, at, ROW_LENGTH, lab.color, 11)
	if index > Config.PEN_ROWS then
		buildBase(model, at, ROW_LENGTH, lab.height)
	end
	local middle = at * CFrame.new(0, 0, ROW_LENGTH / 2)
	buildBeam(model, middle, lab.color)
	Decor.row(model, at, ROW_LENGTH, lab.color)
	for _, side in { -1, 1 } do
		local strip = middle * CFrame.new(side * 5.4, 0.42, 0)
		neon(model, Vector3.new(0.3, 0.1, ROW_LENGTH), strip, lab.color)
		local floor = middle
			* CFrame.new(side * PEN_X, 0.4, 0)
			* CFrame.Angles(0, math.rad(side * 90), 0)
		table.insert(lab.pens, Pen.build(model, floor, 0.6, lab.color))
	end
	model.Parent = lab.folder
	table.insert(lab.rows, model)
end

-- Grows or shrinks the lab to a level and shows the price of the next one.
function Lab.setLevel(lab: Lab, level: number)
	local rows = Config.PEN_ROWS + level - 1
	while #lab.rows < rows do
		addRow(lab)
	end
	while #lab.rows > rows do
		local row = table.remove(lab.rows)
		if row then
			row:Destroy()
		end
		table.remove(lab.pens)
		table.remove(lab.pens)
	end
	lab.back:PivotTo(lab.origin * CFrame.new(0, 0, Lab.depth(level) - END_LENGTH))

	local cost = Balance.labCost(level)
	local title = if cost
		then `LABOR VERGRÖSSERN\n{Balance.penCount(level + 1)} Gehege`
		else `LABOR: {Balance.penCount(level)} GEHEGE`
	UpgradeButton.show(lab.upgrade, title, cost)
end

-- Entrance hall with open front, sign and beams. Returns the sign.
local function buildShell(folder: Folder, origin: CFrame, color: Color3): TextLabel
	buildSegment(folder, origin * CFrame.new(0, 0, -33), PENS_START + 33, color)
	neon(folder, Vector3.new(44, 0.15, 0.8), origin * CFrame.new(0, 0.42, ENTRANCE), color)
	-- The light lines of the corridor continue in the grooves of the hall.
	for _, x in { -5.5, 5.5 } do
		local groove = origin * CFrame.new(x, 0.34, (ENTRANCE + PENS_START) / 2)
		neon(folder, Vector3.new(0.14, 0.1, PENS_START - ENTRANCE), groove, color)
	end

	-- Portal with slanted corners around the entrance.
	local gate = origin * CFrame.new(0, 0, ENTRANCE)
	local signPart =
		part(folder, Vector3.new(27, 6.4, 0.8), gate * CFrame.new(0, 15.6, 0), DARK, STEEL)
	local sign = Kit.text(signPart, "", color:Lerp(Color3.new(1, 1, 1), 0.25), true)
	for _, y in { 12.2, 19 } do
		neon(folder, Vector3.new(28, 0.4, 1.1), gate * CFrame.new(0, y, 0), color)
	end
	for _, side in { -1, 1 } do
		neon(folder, Vector3.new(0.4, 7.2, 1.1), gate * CFrame.new(side * 13.8, 15.6, 0), color)
		part(folder, Vector3.new(2.4, 11, 2.4), gate * CFrame.new(side * 22, 5.5, 0), DARK, STEEL)
		neon(folder, Vector3.new(0.5, 9.4, 0.3), gate * CFrame.new(side * 22, 5.5, -1.3), color)
		part(folder, Vector3.new(3.4, 1.2, 3.4), gate * CFrame.new(side * 22, 0.6, 0), METAL, STEEL)
		local a = gate * Vector3.new(side * 22, 11, 0)
		local b = gate * Vector3.new(side * 14, 17, 0)
		Kit.beam(folder, a, b, 1.8, DARK, STEEL)
		local out = gate:VectorToWorldSpace(Vector3.new(0, 0, -1))
		Kit.beam(folder, a + out, b + out, 0.4, color, NEON)
	end

	for _, z in { -14, 9 } do
		buildBeam(folder, origin * CFrame.new(0, 0, z), color)
	end
	return sign
end

-- `side` is 1 or -1: on which local X side the rocket stands. `planetPad` looks where its hatch is.
function Lab.build(
	root: Instance,
	index: number,
	origin: CFrame,
	side: number,
	height: number,
	color: Color3,
	planetPad: CFrame
): Lab
	local folder = Instance.new("Folder")
	folder.Name = `Lab{index}`
	folder.Parent = root

	buildTerrace(folder, origin, side, height, color)
	local sign = buildShell(folder, origin, color)
	Decor.hall(folder, origin, ENTRANCE, PENS_START, color)
	sign.Text = `Labor {index}\nfrei`

	-- New arrivals look out over the avenue.
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(7, 0.3, 7)
	spawn.Color = color
	spawn.Material = NEON
	spawn.CFrame = origin * CFrame.new(6, 0.5, -20)
	spawn.Parent = folder

	local machine = Machine.build(folder, origin * CFrame.new(-8, 0.4, -4))
	local mutatePrompt =
		Kit.ownedPrompt(machine, "DNA verschmelzen", "Verschmelzungsmaschine", "Mutation")
	mutatePrompt.MaxActivationDistance = 16
	local treadmill = Treadmill.build(
		folder,
		origin * CFrame.new(-15, 0.4, -22),
		origin * CFrame.new(-7, 0.4, -23)
	)

	-- DNA shelf: three boards with four slots each.
	local jars: { CFrame } = {}
	for row = 0, 2 do
		part(folder, Vector3.new(3, 0.4, 19), origin * CFrame.new(19, 1.8 + row * 3, -5), METAL)
		for column = 0, 3 do
			table.insert(jars, origin * CFrame.new(19, 3.1 + row * 3, -12 + column * 4.6))
		end
	end

	-- Beside the ramp, on the side without the rocket.
	local upgrade = UpgradeButton.build(
		folder,
		origin * CFrame.new(side * -18, 0.05, -38.6),
		"Labor",
		Vector2.new(8, 4)
	)

	local penSign = origin * CFrame.new(0, 15.8, 8.6)
	local penSignPart = part(folder, Vector3.new(20, 2.6, 0.6), penSign, DARK, STEEL)
	Kit.text(penSignPart, "MUTANTEN-GEHEGE", Color3.new(1, 1, 1), true)
	for _, y in { -1.4, 1.4 } do
		neon(folder, Vector3.new(20.4, 0.2, 0.8), penSign * CFrame.new(0, y, 0), color)
	end

	-- Landing pad beside the lab, and this lab's own pad on the planet.
	local labPad = origin * CFrame.new(side * PAD, 0, -14)
	for _, pad in { labPad, planetPad } do
		local at = pad.Position
		disc(folder, 10, 0.4, at + Vector3.new(0, 0.2, 0), DARK, STEEL)
		disc(folder, 8.6, 0.4, at + Vector3.new(0, 0.26, 0), color, NEON)
		disc(folder, 7.8, 0.4, at + Vector3.new(0, 0.32, 0), METAL, STEEL)
	end
	local labRocket, launchPrompt = Rocket.build(labPad, color, "Zum Magma-Planeten")
	labRocket.Parent = folder
	-- Not parented until the player is on the planet.
	local planetRocket, returnPrompt = Rocket.build(planetPad, color, "Zurück zum Labor")

	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = folder

	local lab: Lab = {
		index = index,
		origin = origin,
		height = height,
		color = color,
		folder = folder,
		spawn = spawn,
		sign = sign,
		labPad = labPad,
		planetPad = planetPad,
		labRocket = labRocket,
		planetRocket = planetRocket,
		launchPrompt = launchPrompt,
		returnPrompt = returnPrompt,
		machine = machine,
		treadmill = treadmill,
		upgrade = upgrade,
		prompts = {
			upgrade.prompt,
			mutatePrompt,
			treadmill.prompt,
			treadmill.upgrade.prompt,
			launchPrompt,
			returnPrompt,
		},
		rows = {},
		back = buildBack(folder, origin, height, color),
		pens = {},
		jars = jars,
		props = props,
	}
	Lab.setLevel(lab, 1)
	return lab
end

return Lab
