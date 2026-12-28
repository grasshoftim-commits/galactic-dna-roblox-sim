--!strict
-- Creatures for the news, made of a few hundred coarse bricks. They come from the same brick grids
-- as the big ones, but need no built meshes, whose memory belongs to the creatures of the game.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickGrid = require(Shared.BrickGrid)
local Creatures = require(Shared.Creatures)
local Stage = require(script.Parent.Stage)

type Limb = { group: Stage.Group, motion: string, pivot: CFrame }
export type Actor = {
	body: Stage.Group,
	limbs: { Limb },
	height: number, -- of the whole body
	length: number,
	floats: boolean,
}

local BrickActor = {}

local ALONG = 15 -- bricks along the longest side
local MAX_STUDS = 40
local FILLED = 0.22 -- share of small bricks that makes a big one
local ALIKE = 0.19 -- colours closer than this become one
local BUDGET = 0.004 -- seconds of work without a break
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new()

local frameStart = 0

local function pause()
	if os.clock() - frameStart > BUDGET then
		task.wait()
		frameStart = os.clock()
	end
end

-- Maps every colour to the first one that looks nearly the same, so that bricks can be longer.
local function simplify(palette: { Color3 }): { number }
	local map: { number } = {}
	for index, color in palette do
		map[index] = index
		for other = 1, index - 1 do
			local known = palette[other]
			local away = Vector3.new(color.R - known.R, color.G - known.G, color.B - known.B)
			if map[other] == other and away.Magnitude < ALIKE then
				map[index] = other
				break
			end
		end
	end
	return map
end

local function addPiece(
	stage: Stage.Stage,
	group: Stage.Group,
	grid: BrickGrid.Grid,
	rest: CFrame,
	stretch: Vector3, -- from the units of the grid to studs
	step: number, -- this many small bricks become one
	studs: number
): number
	local map = simplify(grid.palette)
	local nx = math.ceil(grid.x / step)
	local ny = math.ceil(grid.y / step)
	local nz = math.ceil(grid.z / step)
	local counts: { [number]: { [number]: number } } = {}
	for index, color in grid.cells do
		if color > 0 then
			local at = index - 1
			local x = at % grid.x // step
			local y = at // grid.x % grid.y // step
			local z = at // (grid.x * grid.y) // step
			local key = x + 1 + (y + 1) * 100 + (z + 1) * 10000
			local cell = counts[key]
			if not cell then
				cell = {}
				counts[key] = cell
			end
			local tone = map[color]
			cell[tone] = (cell[tone] or 0) + 1
		end
	end
	pause()

	local least = FILLED * step ^ 3
	if math.min(grid.x, grid.y, grid.z) < step * 2 then
		least /= 3 -- thin wings and legs would vanish
	end
	local cells: { [number]: number } = {}
	for key, cell in counts do
		local sum, best, most = 0, 0, 0
		for tone, count in cell do
			sum += count
			if count > most then
				best, most = tone, count
			end
		end
		if sum >= least then
			cells[key] = best
		end
	end

	-- A single brick between others takes their colour, that calms the skin down. Eyes stay.
	local calm: { [number]: number } = {}
	for key, tone in cells do
		calm[key] = tone
		if grid.glow[tone] then
			continue
		end
		local around: { [number]: number } = {}
		local best, most = tone, 0
		for _, way in { 1, -1, 100, -100, 10000, -10000 } do
			local other = cells[key + way]
			if other and not grid.glow[other] then
				around[other] = (around[other] or 0) + 1
				if around[other] > most then
					best, most = other, around[other]
				end
			end
		end
		if most >= 3 and (around[tone] or 0) <= 1 then
			calm[key] = best
		end
	end
	cells = calm

	local function hidden(key: number): boolean
		return cells[key + 1] ~= nil
			and cells[key - 1] ~= nil
			and cells[key + 100] ~= nil
			and cells[key - 100] ~= nil
			and cells[key + 10000] ~= nil
			and cells[key - 10000] ~= nil
	end

	local small = Vector3.new(grid.width, grid.height, grid.width) * stretch
	local brick = small * step
	-- Middle of the big brick 0, 0, 0.
	local first = (grid.corner + Vector3.one * (step - 1) / 2) * small
	local flat = CFrame.Angles(0, 0, math.pi / 2)
	for z = 1, nz do
		for y = 1, ny do
			local x = 1
			while x <= nx do
				local key = x + y * 100 + z * 10000
				local tone = cells[key]
				if not tone or hidden(key) then
					x += 1
					continue
				end
				local long = 1
				while cells[key + long] == tone and not hidden(key + long) and long < 4 do
					long += 1
				end
				local own = grid.palette[tone]
				local glows = grid.glow[tone] == true
				local shade = (x * 5 + y * 7 + z * 11) % 3 * 0.045
				local color = if glows then own else own:Lerp(WHITE, 0.08):Lerp(BLACK, shade)
				local middle = first + Vector3.new(x - 1 + (long - 1) / 2, y - 1, z - 1) * brick
				local size = Vector3.new(brick.X * long, brick.Y, brick.Z) * 0.985
				Stage.add(stage, group, size, rest * CFrame.new(middle), color, nil, glows)
				for i = 0, long - 1 do
					if studs > 0 and not cells[key + i + 100] then
						studs -= 1
						local top = first
							+ Vector3.new(x - 1 + i, y - 1, z - 1) * brick
							+ Vector3.new(0, brick.Y * 0.6, 0)
						local width = brick.X * 0.6
						Stage.add(
							stage,
							group,
							Vector3.new(brick.Y * 0.25, width, width),
							rest * CFrame.new(top) * flat,
							color,
							Enum.PartType.Cylinder,
							glows
						)
					end
				end
				x += long
			end
		end
		pause()
	end
	return studs
end

local function plainColor(slot: string, main: Color3, accent: Color3): (Color3, boolean)
	if slot == "eye" then
		return WHITE, false
	elseif slot == "pupil" then
		return Color3.fromRGB(15, 12, 20), false
	elseif slot == "accent" or slot == "lava" or slot == "flame" then
		return accent, true
	elseif slot == "light" then
		return main:Lerp(WHITE, 0.38), false
	elseif slot == "dark" then
		return main:Lerp(BLACK, 0.55), false
	end
	return main, false
end

-- `length` is the longest side in studs. Takes several frames.
function BrickActor.build(stage: Stage.Stage, id: string, length: number, along: number?): Actor
	frameStart = os.clock()
	local def = Creatures.get(id)
	local longest = math.max(def.size.X, def.size.Y, def.size.Z)
	local scale = length / longest
	local actor: Actor = {
		body = Stage.group(stage, Stage.AWAY),
		limbs = {},
		height = def.size.Y * scale,
		length = def.size.Z * scale,
		floats = def.motion == "Float",
	}
	local studs = MAX_STUDS
	local known: { [string]: Limb } = {}
	local neck: Vector3? = nil
	for _, entry in def.body do
		local shape, size, offset = entry[1] :: string, entry[2] :: Vector3, entry[3] :: Vector3
		local turn = entry[5]
		local rest = CFrame.new(offset * scale)
			* (if typeof(turn) == "CFrame" then turn else CFrame.Angles(0, 0, math.rad(turn or 0)))
		local group = actor.body
		local motion = entry[6] :: string?
		if motion then
			local joint = entry[7] :: Vector3?
			if not joint then
				joint = if motion == "head"
					then neck or Vector3.new(0, offset.Y * 0.5, -1.5)
					else offset + Vector3.new(0, size.Y / 2, 0)
			end
			if motion == "head" then
				neck = joint
			end
			local pivot = CFrame.new((joint :: Vector3) * scale)
			local key = `{motion} {pivot.Position}`
			local limb = known[key]
			if not limb then
				limb = { group = Stage.group(stage, Stage.AWAY), motion = motion, pivot = pivot }
				known[key] = limb
				table.insert(actor.limbs, limb)
			end
			group = limb.group
			rest = pivot:Inverse() * rest
		end
		local mesh = shape:match("^Mesh:(.+)$")
		local grid = if mesh then BrickGrid.get(mesh, nil, pause) else nil
		if grid then
			local step = math.max(
				1,
				math.round(longest / (along or ALONG) / (grid.width * size.X / grid.size.X))
			)
			local stretch = size / grid.size * scale
			studs = addPiece(stage, group, grid, rest, stretch, step, studs)
		else
			local color, glows =
				plainColor((entry[4] :: string):gsub("2$", ""), def.main, def.accent)
			Stage.add(stage, group, size * scale, rest, color, nil, glows)
		end
	end
	return actor
end

-- `at` is the point below its feet, it looks to -Z. `moving` from 0 to 1, `time` drives the steps.
function BrickActor.pose(actor: Actor, at: CFrame, time: number, moving: number, pace: number?)
	local phase = time * (pace or 9)
	local swing = math.sin(phase) * moving
	local lift = math.abs(math.sin(phase)) * actor.height * 0.05 * moving
	if actor.floats then
		lift += actor.height * (0.12 + math.sin(time * 2) * 0.05)
	end
	local body = at
		* CFrame.new(0, actor.height / 2 + lift, 0)
		* CFrame.Angles(math.cos(phase * 2) * 0.03 * moving, 0, math.sin(phase) * 0.05 * moving)
	actor.body.at = body
	local flap = if actor.floats then math.sin(time * 7) else math.sin(time * 3) * 0.4
	local wave = math.sin(time * 2.3)
	for _, limb in actor.limbs do
		local motion = limb.motion
		local angle = CFrame.identity
		if motion == "legA" or motion == "strideA" then
			angle = CFrame.Angles(swing * 0.6, 0, 0)
		elseif motion == "legB" or motion == "strideB" then
			angle = CFrame.Angles(-swing * 0.6, 0, 0)
		elseif motion == "hind" then
			angle = CFrame.Angles(swing * 0.25, 0, 0)
		elseif motion == "crawlA" or motion == "skitterA" then
			angle = CFrame.Angles(0, swing * 0.4, math.abs(swing) * 0.1)
		elseif motion == "crawlB" or motion == "skitterB" then
			angle = CFrame.Angles(0, -swing * 0.4, -math.abs(swing) * 0.1)
		elseif motion == "wingL" then
			angle = CFrame.Angles(0, 0, -flap * 0.5 - 0.05)
		elseif motion == "wingR" then
			angle = CFrame.Angles(0, 0, flap * 0.5 + 0.05)
		elseif motion == "tail" or motion == "sting" then
			angle = CFrame.Angles(math.sin(time * 1.7) * 0.1, math.sin(time * 5) * 0.25, 0)
		elseif motion == "head" then
			angle = CFrame.Angles(math.sin(time * 1.4) * 0.08, math.sin(time * 0.9) * 0.2, 0)
		elseif motion == "ear" then
			angle = CFrame.Angles(0.1 + 0.3 * math.abs(swing), 0, 0)
		elseif motion == "clawL" then
			angle = CFrame.Angles(0, wave * 0.25, 0)
		elseif motion == "clawR" then
			angle = CFrame.Angles(0, -wave * 0.25, 0)
		elseif motion == "orbit" then
			angle = CFrame.Angles(0, time * 1.3, 0)
		end
		limb.group.at = body * limb.pivot * angle
	end
end

function BrickActor.hide(actor: Actor)
	actor.body.at = Stage.AWAY
	for _, limb in actor.limbs do
		limb.group.at = Stage.AWAY
	end
end

return BrickActor
