--!strict
-- One lab on its terrace: sign, mutation machine, treadmill, shelf, rocket pad, and one big
-- enclosure in the rear. Every lab level gives the enclosure a mightier look and room for more
-- creatures; the lab itself keeps its size.
-- Built in local space: the open front looks to -Z, the main avenue lies beyond it.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Decor = require(script.Parent.Decor)
local ControlPanel = require(script.Parent.ControlPanel)
local Kit = require(script.Parent.Kit)
local LaunchPad = require(script.Parent.LaunchPad)
local Machine = require(script.Parent.Machine)
local Paving = require(script.Parent.Paving)
local Pen = require(script.Parent.Pen)
local Reactor = require(script.Parent.Reactor)
local Rocket = require(script.Parent.Rocket)
local Treadmill = require(script.Parent.Treadmill)
local UpgradeButton = require(script.Parent.UpgradeButton)
local Workstation = require(script.Parent.Workstation)

export type Lab = {
	index: number,
	origin: CFrame,
	color: Color3,
	folder: Folder,
	spawn: SpawnLocation,
	doorstep: CFrame, -- in front of the entrance, for whoever fell off the island
	sign: TextLabel,
	labPad: CFrame, -- both pads look to the side where the rocket hatch is
	planetPads: { [string]: CFrame }, -- by planet id
	labRocket: Model,
	planetRockets: { [string]: Model },
	launchPrompt: ProximityPrompt,
	returnPrompts: { ProximityPrompt },
	rocketUpgrade: UpgradeButton.Button,
	machine: Machine.Machine,
	treadmill: Treadmill.Treadmill,
	prompts: { ProximityPrompt },
	upgrade: UpgradeButton.Button,
	computer: Workstation.Workstation,
	pen: Pen.Pen,
	penLevel: number,
	jars: { CFrame },
	props: Folder, -- runtime contents: jars and pen creatures
}

local Lab = {}

-- Local measures; the hub needs them to place the labs.
Lab.FRONT = -42 -- edge of the terrace towards the avenue

-- The hall with the enclosure starts behind the machine.
local PENS_START = 13.5
local END_LENGTH = 8 -- free space between the enclosure and the back wall
local BEAM_STEP = 16
local HALF = Reactor.HALF_WIDTH
local WALL, ROOF = Reactor.WALL_HEIGHT, Reactor.ROOF_HEIGHT

local HALL_LENGTH = Pen.FRONT_SPACE + Pen.LENGTH
local DEPTH = PENS_START + HALL_LENGTH + END_LENGTH -- where the inside ends

Lab.BACK = DEPTH + 2 -- edge of the terrace, the ridge begins there
Lab.RAMP = 20 -- length of the ramp in front of the terrace

local METAL, PANEL, DARK, FLOOR = Kit.METAL, Kit.PANEL, Kit.DARK, Kit.FLOOR
local PLATE = Color3.fromRGB(104, 110, 132)
local HULL = Color3.fromRGB(70, 75, 94)
local part, neon, disc = Kit.part, Kit.neon, Kit.disc
local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon

local ENTRANCE = -32
local GATE = 14 -- half width of the entrance
local GATE_HEIGHT = 12.2
local MACHINE = CFrame.new(0, 0.4, -4)
local PAD = 40 -- sideways distance of the rocket pad

-- Raised platform with railing and a ramp down to the avenue.
local function buildTerrace(
	folder: Folder,
	origin: CFrame,
	side: number,
	height: number,
	color: Color3
)
	local from, to = side * -(HALF + 2), side * 52 -- the rocket side is wider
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
		return math.abs(x + middle) < HALF - 7 and z > ENTRANCE - Lab.FRONT + 7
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
	local corner = side * (HALF + 1)
	rail(Vector3.new(corner, 0, Lab.BACK - 0.5), Vector3.new(to, 0, Lab.BACK - 0.5))
	rail(Vector3.new(from, 0, Lab.BACK - 0.5), Vector3.new(-corner, 0, Lab.BACK - 0.5))
end

-- Piece of the room: floor with tiles, both side walls and the roof. It starts at `at` and runs
-- to +Z.
-- `hiddenFrom`: from this distance on the enclosure hides the floor, except along the walls.
local function buildSegment(
	parent: Instance,
	at: CFrame,
	length: number,
	color: Color3,
	hiddenFrom: number?
)
	local width = HALF * 2
	local middle = at * CFrame.new(0, 0, length / 2)
	part(parent, Vector3.new(width, 0.22, length), middle * CFrame.new(0, 0.11, 0), DARK, STEEL)
	local paving = Paving.glowing(Paving.LAB, color)
	local seed = math.round(math.abs(at.X * 3 + at.Z * 7))
	Paving.lay(parent, at * CFrame.new(0, 0.4, 0), width, length, paving, seed, function(x, z)
		return hiddenFrom ~= nil and z > hiddenFrom and math.abs(x) < 20
	end, function(x)
		return math.abs(x) < 1 -- grates all along the middle
	end)
	Reactor.walls(parent, at, length, color)
end

-- End of the lab: free space, back wall and a big DNA helix.
local function buildBack(folder: Folder, origin: CFrame, color: Color3)
	local model = Instance.new("Model")
	model.Name = "Back"
	buildSegment(model, origin, END_LENGTH, color)
	Reactor.roof(model, origin, END_LENGTH, color)
	Decor.back(model, origin, END_LENGTH, color)
	local wall = origin * CFrame.new(0, 0, END_LENGTH)
	local shell = part(model, Vector3.new(HALF * 2, WALL, 1), wall, HULL, STEEL)
	shell.CFrame = wall * CFrame.new(0, WALL / 2, 0)
	shell.CastShadow = false
	Reactor.gable(model, wall)
	for i = -2, 2 do
		local at = wall * CFrame.new(i * 10, 7, -0.6)
		local panel = part(model, Vector3.new(9, 11, 0.4), at, PLATE, Enum.Material.DiamondPlate)
		panel.CanCollide = false
		neon(model, Vector3.new(0.25, 11, 0.3), at * CFrame.new(4.9, 0, -0.2), color)
	end
	Reactor.window(model, wall * CFrame.new(0, 6, -1), 3.4, color)
	for i = 0, 18 do
		local x, angle = -18 + i * 2, i * 0.55
		local rise = math.sin(angle) * 1.7
		for _, side in { -1, 1 } do
			Kit.ellipsoid(
				model,
				Vector3.one * 0.9,
				wall * CFrame.new(x, 13.6 + rise * side, -1.4 + math.cos(angle) * 0.4 * side),
				if side < 0 then Kit.tones(color).light else color,
				NEON
			)
		end
		local rung = Vector3.new(0.2, math.abs(rise) * 2 + 0.1, 0.2)
		part(model, rung, wall * CFrame.new(x, 13.6, -1.4), PANEL)
	end
	model.Parent = folder
end

-- Room around the enclosure.
local function buildHall(folder: Folder, origin: CFrame, color: Color3)
	local model = Instance.new("Model")
	model.Name = "Hall"
	local at = origin * CFrame.new(0, 0, PENS_START)
	local length = HALL_LENGTH
	buildSegment(model, at, length, color, Pen.FRONT_SPACE)
	Reactor.roof(model, at, length, color)
	local beams = math.round(length / BEAM_STEP)
	for i = 1, beams do
		Reactor.crossbeam(model, at * CFrame.new(0, 0, length * i / (beams + 0.5)), color)
	end
	Reactor.hazard(
		model,
		at * CFrame.new(0, 0.4, 1) * CFrame.Angles(0, math.rad(90), 0),
		HALF * 2 - 6
	)
	model.Parent = folder
end

local function buildPen(folder: Folder, origin: CFrame, level: number, color: Color3): Pen.Pen
	return Pen.build(folder, origin * CFrame.new(0, 0, PENS_START + Pen.FRONT_SPACE), level, color)
end

-- Gives the enclosure the look of a level and shows the price of the next one.
function Lab.setLevel(lab: Lab, level: number)
	if level ~= lab.penLevel then
		lab.pen.model:Destroy()
		lab.pen = buildPen(lab.folder, lab.origin, level, lab.color)
		lab.penLevel = level
	end
	UpgradeButton.show(lab.upgrade, level, Balance.labCost(level))
end

-- Changes the look of the rockets and what the prompt at the launch pad does.
function Lab.setRocketLevel(lab: Lab, level: number)
	Rocket.setLevel(lab.labRocket, level)
	for _, rocket in lab.planetRockets do
		Rocket.setLevel(rocket, level)
	end
	local choice = level > 1
	lab.launchPrompt.ActionText = if choice then "Ziel auswählen" else "Zum Magma-Planeten"
	lab.launchPrompt:SetAttribute("Menu", if choice then "Planets" else nil)
	UpgradeButton.show(
		lab.rocketUpgrade,
		level,
		Balance.rocketCost(level),
		Rocket.nameOf(level + 1)
	)
end

-- Entrance hall with front wall, sign and beams. Returns the sign.
local function buildShell(folder: Folder, origin: CFrame, color: Color3): TextLabel
	local start = -33
	buildSegment(folder, origin * CFrame.new(0, 0, start), PENS_START - start, color)
	-- The tallest treadmills need the glass above them.
	local glassEnd = -9
	Reactor.roof(folder, origin * CFrame.new(0, 0, start), glassEnd - start, color, 1)
	Reactor.roof(folder, origin * CFrame.new(0, 0, glassEnd), PENS_START - glassEnd, color)

	-- Walkway from the entrance to the machine.
	local walkway = MACHINE.Z - 11.4 - ENTRANCE
	local path = origin * CFrame.new(0, 0.4, ENTRANCE + walkway / 2)
	for _, side in { -1, 1 } do
		Reactor.hazard(folder, path * CFrame.new(side * 3.5, 0, 0), walkway)
	end
	neon(folder, Vector3.new(0.2, 0.1, walkway), path * CFrame.new(0, 0.03, 0), color)
	local threshold = origin
		* CFrame.new(0, 0.4, ENTRANCE - 1.2)
		* CFrame.Angles(0, math.rad(90), 0)
	Reactor.hazard(folder, threshold, GATE * 2)

	-- Front wall around the entrance.
	local gate = origin * CFrame.new(0, 0, ENTRANCE)
	local function slab(size: Vector3, at: CFrame, tint: Color3, material: Enum.Material?): Part
		local p = part(folder, size, gate * at, tint, material or STEEL)
		p.CastShadow = false
		return p
	end
	Reactor.gable(folder, gate)
	local above = WALL - GATE_HEIGHT
	slab(Vector3.new(GATE * 2, above, 1), CFrame.new(0, WALL - above / 2, 0), HULL)
	for _, side in { -1, 1 } do
		local width = HALF - GATE
		local at = CFrame.new(side * (GATE + width / 2), WALL / 2, 0)
		slab(Vector3.new(width, WALL, 1), at, HULL)
		slab(Vector3.new(width - 3, 8, 1.3), at, PLATE, Enum.Material.DiamondPlate)
		neon(folder, Vector3.new(width - 3, 0.25, 1.4), gate * at * CFrame.new(0, 4.4, 0), color)
		neon(folder, Vector3.new(width - 3, 0.25, 1.4), gate * at * CFrame.new(0, -4.4, 0), color)
		-- Warning stripes beside the entrance, readable from the avenue.
		local post = gate * CFrame.new(side * (GATE + 0.8), 6, -0.55)
		Reactor.hazard(folder, post * CFrame.Angles(math.rad(-90), 0, 0), 11.6)
	end
	local signPart =
		part(folder, Vector3.new(27, 6.4, 1.8), gate * CFrame.new(0, 15.6, 0), DARK, STEEL)
	local sign = Kit.text(signPart, "", color:Lerp(Color3.new(1, 1, 1), 0.25), true)
	for _, y in { GATE_HEIGHT, 19 } do
		neon(folder, Vector3.new(28, 0.4, 2.1), gate * CFrame.new(0, y, 0), color)
	end
	for _, side in { -1, 1 } do
		neon(folder, Vector3.new(0.4, 7.2, 2.1), gate * CFrame.new(side * 13.8, 15.6, 0), color)
		-- The edges of the roof glow, so that the lab can be seen from far away.
		local a = gate * Vector3.new(side * HALF, WALL + 0.4, -0.7)
		local b = gate * Vector3.new(side * 8, ROOF + 0.4, -0.7)
		Kit.beam(folder, a, b, 0.4, color, NEON)
	end

	for _, z in { -16.5, PENS_START - 0.8 } do
		Reactor.crossbeam(folder, origin * CFrame.new(0, 0, z), color)
	end
	return sign
end

-- `side` is 1 or -1: on which local X side the rocket stands. `planetPads` look where the hatches
-- are, one for every planet.
function Lab.build(
	root: Instance,
	index: number,
	origin: CFrame,
	side: number,
	height: number,
	color: Color3,
	planetPads: { [string]: CFrame }
): Lab
	local folder = Instance.new("Folder")
	folder.Name = `Lab{index}`
	folder.Parent = root

	buildTerrace(folder, origin, side, height, color)
	local sign = buildShell(folder, origin, color)
	buildHall(folder, origin, color)
	buildBack(folder, origin * CFrame.new(0, 0, DEPTH - END_LENGTH), color)
	Decor.hall(folder, origin, MACHINE, color)
	sign.Text = `Labor {index}\nfrei`

	-- New arrivals look out over the avenue.
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "Spawn"
	spawn.Anchored = true
	spawn.Neutral = true
	spawn.Duration = 0
	spawn.Size = Vector3.new(7, 0.3, 7)
	spawn.Color = Kit.neonColor(color)
	spawn.Material = NEON
	spawn.CFrame = origin * CFrame.new(-8.6, 0.5, -22)
	spawn.Parent = folder

	-- The players stand here in front of the consoles: one has its back on the machine, the other one
	-- stands before the treadmill, left of the entrance, and looks at whoever comes in.
	local machine = Machine.build(
		folder,
		origin * MACHINE,
		origin * CFrame.new(-9.7, 0.4, -4) * CFrame.Angles(0, math.rad(90), 0),
		color
	)
	local mutatePrompt =
		Kit.ownedPrompt(machine.core, "DNA verschmelzen", "Verschmelzungsmaschine", "Mutation")
	mutatePrompt.MaxActivationDistance = 16
	local treadmill = Treadmill.build(
		folder,
		origin * CFrame.new(17.2, 0.4, -18.5),
		origin * CFrame.new(14.6, 0.4, -29.2) * CFrame.Angles(0, math.rad(50), 0),
		color
	)

	-- In the corner beside the entrance, facing the front wall.
	local computer = Workstation.build(
		folder,
		origin * CFrame.new(-19.2, 0.4, -29.2) * CFrame.Angles(0, math.pi, 0),
		color
	)

	-- DNA shelf: three boards with ten slots each, the front row first.
	local jars: { CFrame } = {}
	for row = 0, 2 do
		local y = 1.8 + row * 3
		part(folder, Vector3.new(3, 0.4, 19), origin * CFrame.new(23, y, -3), PLATE, STEEL)
		neon(folder, Vector3.new(0.1, 0.12, 19), origin * CFrame.new(21.45, y, -3), color)
	end
	for _, x in { 22.2, 24 } do
		for row = 0, 2 do
			for column = 0, 4 do
				local spot = CFrame.new(x, 3.1 + row * 3, -10.4 + column * 3.7)
				table.insert(jars, origin * spot)
			end
		end
	end
	for _, z in { -12.4, 6.4 } do
		for _, x in { 21.7, 24.3 } do
			part(folder, Vector3.new(0.4, 10, 0.4), origin * CFrame.new(x, 5.2, z), DARK, STEEL)
		end
	end

	-- Beside the ramp, on the side without the rocket.
	local upgrade = UpgradeButton.build(
		folder,
		origin * CFrame.new(side * -18, 0.05, -38.6),
		"Labor",
		Vector2.new(8, 4)
	)

	local penSign = origin * CFrame.new(0, 14.4, PENS_START - 1.6)
	local penSignPart = part(folder, Vector3.new(20, 2.6, 0.6), penSign, DARK, STEEL)
	Kit.text(penSignPart, "MUTANTEN-GEHEGE", Color3.new(1, 1, 1), true)
	for _, y in { -1.4, 1.4 } do
		neon(folder, Vector3.new(20.4, 0.2, 0.8), penSign * CFrame.new(0, y, 0), color)
	end

	-- Landing pad beside the lab, and this lab's own pad on the planet.
	local labPad = origin * CFrame.new(side * PAD, 0, -14)
	local pads = { labPad }
	for _, pad in planetPads do
		table.insert(pads, pad)
	end
	for _, pad in pads do
		local at = pad.Position
		disc(folder, 10, 0.4, at + Vector3.new(0, 0.2, 0), DARK, STEEL)
		disc(folder, 8.6, 0.4, at + Vector3.new(0, 0.26, 0), color, NEON)
		disc(folder, 7.8, 0.4, at + Vector3.new(0, 0.32, 0), METAL, STEEL)
	end
	local labRocket, launchPrompt = Rocket.build(labPad, color, "Zum Magma-Planeten")
	labRocket.Parent = folder
	-- Not parented until the player is on that planet.
	local planetRockets: { [string]: Model } = {}
	local returnPrompts: { ProximityPrompt } = {}
	for id, pad in planetPads do
		local rocket, prompt = Rocket.build(pad, color, "Zurück zum Labor")
		planetRockets[id] = rocket
		table.insert(returnPrompts, prompt)
	end
	LaunchPad.build(folder, labPad, side, color)
	-- In front of the launch pad, beside the way to the hatch.
	local rocketUpgrade = ControlPanel.build(
		folder,
		origin * CFrame.new(side * 45.2, 0.1, -30.6) * CFrame.Angles(0, math.rad(side * 45), 0),
		"Rakete",
		color,
		origin * Vector3.new(side * 43, 0.4, -23.4)
	)

	local props = Instance.new("Folder")
	props.Name = "Props"
	props.Parent = folder

	local lab: Lab = {
		index = index,
		origin = origin,
		color = color,
		folder = folder,
		spawn = spawn,
		doorstep = origin * CFrame.new(0, 4, ENTRANCE - 5) * CFrame.Angles(0, math.pi, 0),
		sign = sign,
		labPad = labPad,
		planetPads = planetPads,
		labRocket = labRocket,
		planetRockets = planetRockets,
		launchPrompt = launchPrompt,
		returnPrompts = returnPrompts,
		rocketUpgrade = rocketUpgrade,
		machine = machine,
		treadmill = treadmill,
		upgrade = upgrade,
		computer = computer,
		prompts = {
			upgrade.prompt,
			mutatePrompt,
			computer.prompt,
			treadmill.prompt,
			treadmill.upgrade.prompt,
			launchPrompt,
			rocketUpgrade.prompt,
			machine.upgrade.prompt,
			table.unpack(returnPrompts),
		},
		pen = buildPen(folder, origin, 1, color),
		penLevel = 1,
		jars = jars,
		props = props,
	}
	Lab.setLevel(lab, 1)
	Lab.setRocketLevel(lab, 1)
	return lab
end

return Lab
