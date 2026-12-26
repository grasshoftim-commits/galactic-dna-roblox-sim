--!strict
-- One lab on its terrace: sign, glass pens, mutation machine, treadmill, shelf and rocket pad.
-- Built in local space: the open front looks to -Z, the main avenue lies beyond it.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Kit = require(script.Parent.Kit)
local Rocket = require(script.Parent.Rocket)
local Treadmill = require(script.Parent.Treadmill)

export type Lab = {
	index: number,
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
	pens: { CFrame }, -- floor centre of each pen, facing the lab entrance
	jars: { CFrame },
	props: Folder, -- runtime contents: jars and pen creatures
}

local Lab = {}

-- Local measures; the hub needs them to place the labs.
Lab.FRONT = -42 -- edge of the terrace towards the avenue
Lab.BACK = 43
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
		Vector3.new(width, height + 2, depth),
		centre * CFrame.new(0, -height / 2 - 0.95, 0),
		METAL,
		STEEL
	)

	-- Light strips on the front wall and along the edge.
	local front = origin * CFrame.new(middle, 0, Lab.FRONT)
	neon(folder, Vector3.new(width, 0.25, 0.4), front * CFrame.new(0, 0.05, -0.1), color)
	if height > 0 then
		neon(folder, Vector3.new(width, 0.4, 0.3), front * CFrame.new(0, -height + 1, -0.1), color)
		local ramp = Vector3.new(28, height, Lab.RAMP)
		local rampAt = origin * CFrame.new(0, -height / 2, Lab.FRONT - Lab.RAMP / 2)
		Kit.wedge(folder, ramp, rampAt, FLOOR, STEEL)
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
end

-- Room with open front, sign, beams and the helix on the back wall. Returns the sign.
local function buildShell(folder: Folder, origin: CFrame, color: Color3): TextLabel
	part(folder, Vector3.new(44, 0.4, 74), origin * CFrame.new(0, 0.2, 4), FLOOR)
	part(folder, Vector3.new(44, 15, 1), origin * CFrame.new(0, 7.5, 41), DARK, STEEL)
	for i = -2, 2 do
		local panel = part(
			folder,
			Vector3.new(7.6, 11, 0.4),
			origin * CFrame.new(i * 8.6, 7, 40.4),
			color:Lerp(DARK, 0.75),
			STEEL
		)
		panel.CanCollide = false
		neon(folder, Vector3.new(0.25, 11, 0.3), origin * CFrame.new(i * 8.6 + 4.1, 7, 40.2), color)
	end
	for _, side in { -1, 1 } do
		local glass = part(
			folder,
			Vector3.new(0.6, 11, 74),
			origin * CFrame.new(side * 22, 5.5, 4),
			color,
			GLASS
		)
		glass.Transparency = 0.75
		neon(folder, Vector3.new(0.8, 0.5, 74), origin * CFrame.new(side * 22, 11.2, 4), color)
		neon(folder, Vector3.new(0.3, 0.2, 74), origin * CFrame.new(side * 21.4, 0.5, 4), color)
		part(folder, Vector3.new(1.4, 1.2, 74), origin * CFrame.new(side * 22, 0.6, 4), DARK, STEEL)
	end
	neon(folder, Vector3.new(44, 0.15, 0.8), origin * CFrame.new(0, 0.42, ENTRANCE), color)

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

	-- Floor tiles, ceiling beams with lamps, and a big DNA helix on the back wall.
	for x = -2, 2 do
		part(folder, Vector3.new(0.12, 0.04, 73), origin * CFrame.new(x * 8, 0.4, 4), METAL)
	end
	for z = -3, 5 do
		part(folder, Vector3.new(43, 0.04, 0.12), origin * CFrame.new(0, 0.4, z * 8), METAL)
	end
	for _, z in { -12, 12, 34 } do
		part(folder, Vector3.new(45, 0.8, 1.4), origin * CFrame.new(0, 14, z), DARK, STEEL)
		local lamp = neon(folder, Vector3.new(26, 0.3, 0.7), origin * CFrame.new(0, 13.5, z), color)
		Kit.light(lamp, color:Lerp(Color3.new(1, 1, 1), 0.55), 34, 0.45)
		for _, side in { -1, 1 } do
			part(
				folder,
				Vector3.new(0.9, 14, 0.9),
				origin * CFrame.new(side * 22, 7, z),
				DARK,
				STEEL
			)
		end
	end
	for i = 0, 18 do
		local x, angle = -18 + i * 2, i * 0.55
		local rise = math.sin(angle) * 1.7
		for _, side in { -1, 1 } do
			Kit.ellipsoid(
				folder,
				Vector3.one * 0.9,
				origin * CFrame.new(x, 10.8 + rise * side, 39.6 + math.cos(angle) * 0.4 * side),
				if side < 0 then Kit.CYAN else color,
				NEON
			)
		end
		local rung = Vector3.new(0.2, math.abs(rise) * 2 + 0.1, 0.2)
		part(folder, rung, origin * CFrame.new(x, 10.8, 39.6), PANEL)
	end
	return sign
end

-- Two tubes feeding a glowing core.
local function buildMachine(folder: Folder, at: CFrame): Part
	part(folder, Vector3.new(12, 1.6, 7), at * CFrame.new(0, 1.2, 0), METAL)
	for _, side in { -1, 1 } do
		local color = if side < 0 then Kit.CYAN else Kit.VIOLET
		local foot = at * Vector3.new(side * 4.2, 0, 0)
		disc(folder, 1.4, 6, foot + Vector3.new(0, 5, 0), color, GLASS).Transparency = 0.45
		disc(folder, 1.7, 0.6, foot + Vector3.new(0, 2.2, 0), PANEL, STEEL)
		disc(folder, 1.7, 0.6, foot + Vector3.new(0, 8.2, 0), PANEL, STEEL)
		disc(folder, 0.5, 5, foot + Vector3.new(0, 5, 0), color, NEON)
		local pipe = at * CFrame.new(side * 2.4, 8.4, 0) * CFrame.Angles(0, 0, math.rad(side * -20))
		part(folder, Vector3.new(3.4, 0.6, 0.6), pipe, PANEL, STEEL)
	end
	local core = neon(folder, Vector3.new(3.4, 3.4, 3.4), at * CFrame.new(0, 5, 0), Kit.VIOLET)
	core.Name = "MachineCore"
	core.Shape = Enum.PartType.Ball
	core:SetAttribute("OwnerUserId", 0)
	CollectionService:AddTag(core, Contract.TAG_MACHINE)
	return core
end

-- Glass showcase: front row on the floor, back row raised so both are visible.
local function buildPen(folder: Folder, floor: CFrame, height: number, color: Color3): CFrame
	part(
		folder,
		Vector3.new(13, height, 14),
		floor * CFrame.new(0, height / 2 + 0.2, 0),
		METAL,
		STEEL
	)
	local top = floor * CFrame.new(0, height + 0.2, 0)
	local plate = part(folder, Vector3.new(11.6, 0.1, 12.6), top * CFrame.new(0, 0.02, 0), color)
	plate.Transparency = 0.6
	plate.CanCollide = false
	local function glass(size: Vector3, offset: CFrame)
		local pane = part(folder, size, top * offset, color, GLASS)
		pane.Transparency = 0.88
		pane.CanCollide = false
		pane.CanQuery = false
		pane.CastShadow = false
	end
	glass(Vector3.new(12.6, 8, 0.15), CFrame.new(0, 4, -6.8))
	for _, side in { -1, 1 } do
		glass(Vector3.new(0.15, 8, 13.4), CFrame.new(side * 6.35, 4, 0))
		neon(folder, Vector3.new(0.25, 8, 0.25), top * CFrame.new(side * 6.35, 4, -6.8), color)
		neon(folder, Vector3.new(0.2, 0.2, 13.6), top * CFrame.new(side * 6.35, 8, 0), color)
	end
	neon(folder, Vector3.new(12.9, 0.25, 0.25), top * CFrame.new(0, 8, -6.8), color)
	neon(folder, Vector3.new(13, 0.25, 0.4), top * CFrame.new(0, 0.1, -6.9), color)
	return top
end

local function buildDnaTube(folder: Folder, at: Vector3, color: Color3)
	disc(folder, 1.2, 0.8, at + Vector3.new(0, 0.4, 0), DARK, STEEL)
	disc(folder, 1.2, 0.8, at + Vector3.new(0, 9.2, 0), DARK, STEEL)
	local glass = disc(folder, 1, 8, at + Vector3.new(0, 4.8, 0), color, GLASS)
	glass.Transparency = 0.8
	glass.CastShadow = false
	Kit.helix(folder, at + Vector3.new(0, 1, 0), 7.6, 0.6, 10, 0.22, Kit.CYAN, color)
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

	local machine = buildMachine(folder, origin * CFrame.new(-13, 0, -4))
	local mutatePrompt =
		Kit.ownedPrompt(machine, "DNA verschmelzen", "Mutationsmaschine", "Mutation")
	local treadmill = Treadmill.build(
		folder,
		origin * CFrame.new(-15, 0.4, -22),
		origin * CFrame.new(-7, 0.4, -23),
		color
	)

	-- DNA shelf: three boards with four slots each.
	local jars: { CFrame } = {}
	for row = 0, 2 do
		part(folder, Vector3.new(3, 0.4, 19), origin * CFrame.new(19, 1.8 + row * 3, -5), METAL)
		for column = 0, 3 do
			table.insert(jars, origin * CFrame.new(19, 3.1 + row * 3, -12 + column * 4.6))
		end
	end

	local pens: { CFrame } = {}
	for i = 0, Config.PEN_COUNT - 1 do
		local row = i // 3
		local floor = origin * CFrame.new(-14 + (i % 3) * 14, 0, 16 + row * 16)
		table.insert(pens, buildPen(folder, floor, 0.8 + row * 4, color))
	end
	for _, x in { -7, 7 } do
		buildDnaTube(folder, origin * Vector3.new(x, 0.4, 7.4), color)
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

	return {
		index = index,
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
		prompts = {
			mutatePrompt,
			treadmill.prompt,
			treadmill.upgradePrompt,
			launchPrompt,
			returnPrompt,
		},
		pens = pens,
		jars = jars,
		props = props,
	}
end

return Lab
