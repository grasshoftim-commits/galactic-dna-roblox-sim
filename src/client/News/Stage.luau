--!strict
-- The small world inside the news monitor. Parts belong to groups that move as a whole; a scene
-- only sets `at` of its groups, then one flush moves everything that changed.

export type Group = {
	parts: { BasePart },
	rests: { CFrame },
	at: CFrame,
	last: CFrame?,
}
export type Stage = {
	world: WorldModel,
	groups: { Group },
	flash: number, -- 0 to 1, lights up the whole picture
}

local Stage = {}

Stage.AWAY = CFrame.new(0, -900, 0) -- nobody sees what is here

local NEON = Enum.Material.Neon

function Stage.new(parent: Instance): Stage
	local world = Instance.new("WorldModel")
	world.Parent = parent
	return { world = world, groups = {}, flash = 0 }
end

function Stage.group(stage: Stage, at: CFrame?): Group
	local group: Group = { parts = {}, rests = {}, at = at or CFrame.identity, last = nil }
	table.insert(stage.groups, group)
	return group
end

function Stage.add(
	stage: Stage,
	group: Group,
	size: Vector3,
	rest: CFrame,
	color: Color3,
	shape: Enum.PartType?,
	glows: boolean?
): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Size = size
	part.Color = color
	part.Material = if glows then NEON else Enum.Material.SmoothPlastic
	if shape then
		part.Shape = shape
	end
	part.CFrame = group.at * rest
	part.Parent = stage.world
	table.insert(group.parts, part)
	table.insert(group.rests, rest)
	return part
end

function Stage.box(
	stage: Stage,
	group: Group,
	size: Vector3,
	at: Vector3,
	color: Color3,
	glows: boolean?
): Part
	return Stage.add(stage, group, size, CFrame.new(at), color, nil, glows)
end

function Stage.ball(
	stage: Stage,
	group: Group,
	diameter: number,
	at: Vector3,
	color: Color3,
	glows: boolean?
): Part
	local size = Vector3.one * diameter
	return Stage.add(stage, group, size, CFrame.new(at), color, Enum.PartType.Ball, glows)
end

-- Upright cylinder.
function Stage.disc(
	stage: Stage,
	group: Group,
	radius: number,
	height: number,
	at: Vector3,
	color: Color3,
	glows: boolean?
): Part
	local size = Vector3.new(height, radius * 2, radius * 2)
	local rest = CFrame.new(at) * CFrame.Angles(0, 0, math.pi / 2)
	return Stage.add(stage, group, size, rest, color, Enum.PartType.Cylinder, glows)
end

function Stage.flush(stage: Stage)
	local parts: { BasePart }, places: { CFrame } = {}, {}
	for _, group in stage.groups do
		if group.at ~= group.last then
			group.last = group.at
			for index, part in group.parts do
				table.insert(parts, part)
				table.insert(places, group.at * group.rests[index])
			end
		end
	end
	if #parts > 0 then
		stage.world:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return Stage
