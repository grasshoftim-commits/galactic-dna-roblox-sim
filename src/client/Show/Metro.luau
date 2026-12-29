--!strict
-- The big city around the street of Show.City, up to the horizon: hundreds of towers full of lit
-- windows. Every tower is a stack of a few boxes with a painted front, so that it can burn, break
-- and fall without costing much.

local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local City = require(script.Parent.City)
local Kit = require(script.Parent.Kit)
local Paint = require(script.Parent.Paint)

export type Path = (time: number) -> (CFrame, boolean) -- where it is, and whether it lies still
export type Floor = {
	parts: { BasePart }, -- the first one wears the windows
	offsets: { CFrame },
	middle: CFrame,
	size: Vector3,
	path: Path?,
	from: number,
}
export type Tower = {
	floors: { Floor },
	foot: Vector3,
	wide: number,
	height: number,
	kind: number,
	inner: boolean, -- stands where the houses of the street were
	hit: boolean,
	gone: boolean, -- also the last blow has reached it
	hidden: boolean,
}
export type Metro = {
	towers: { Tower },
	show: (inner: boolean) -> (),
	fly: (floor: Floor, wait: number, path: Path) -> (),
	step: (look: Vector3) -> (), -- where the camera looks
}

local V = Vector3.new
local BASE = Kit.BASE
local AWAY = V(0, -2600, 0)
local PITCH = 66 -- from tower to tower; Paint draws the streets for the same grid
local COUNT = 17
local CLEAR = 34

local Metro = {}

Metro.HEART = V(0, City.GROUND, 246) -- the tallest tower of all
local MIDDLE = Metro.HEART.Z - PITCH * 3

local NEONS = {
	Color3.fromRGB(40, 210, 255),
	Color3.fromRGB(255, 60, 210),
	Color3.fromRGB(150, 90, 255),
	Color3.fromRGB(255, 80, 120),
	Color3.fromRGB(60, 140, 255),
}
local WALL = Color3.fromRGB(26, 28, 52)

function Metro.build(parent: Instance, pause: () -> ()): Metro
	local random = Random.new()
	local folder = Instance.new("Folder")
	folder.Name = "Metro"
	folder.Parent = parent
	local ground = City.GROUND
	local thrifty = UserInputService.TouchEnabled
	local towers: { Tower } = {}
	local active: { Floor } = {}

	local streets = Paint.box(folder, V(PITCH * COUNT, PITCH * COUNT, 1), "streets", WALL)
	-- Lies on its back, one of its painted sides looks up.
	local lying = BASE * CFrame.new(0, ground - 0.7, MIDDLE) * CFrame.Angles(math.pi / 2, 0, 0)
	streets.CFrame = lying + AWAY

	local function addTower(x: number, z: number, inner: boolean)
		local heart = x == 0 and math.abs(z - Metro.HEART.Z) < 1
		local far = (V(x, ground, z) - Metro.HEART).Magnitude
		local near = math.clamp(1 - far / 520, 0, 1)
		local count = if heart
			then 6
			elseif near > 0.55 then random:NextInteger(2, 4)
			else random:NextInteger(1, 3)
		local wide = if heart then 54 else random:NextNumber(30, 45)
		local kind = random:NextInteger(1, Paint.TOWERS)
		local foot = if heart
			then V(x, ground, z)
			else V(x + random:NextNumber(-3, 3), ground, z + random:NextNumber(-3, 3))
		local one: Tower = {
			floors = {},
			foot = foot,
			wide = wide,
			height = 0,
			kind = kind,
			inner = inner,
			hit = false,
			gone = false,
			hidden = false,
		}
		local high = ground
		for index = 1, count do
			local tall = if heart then 52 else random:NextNumber(30, 50) * (0.75 + near * 0.6)
			local size = V(wide, tall, wide)
			local floor: Floor = {
				parts = {},
				offsets = {},
				middle = CFrame.new(foot.X, high + tall / 2, foot.Z),
				size = size,
				from = 0,
			}
			local function add(part: BasePart, at: CFrame)
				table.insert(floor.parts, part)
				table.insert(floor.offsets, at)
				part.CFrame = BASE * floor.middle * at + AWAY
			end
			add(Paint.box(folder, size, `lit {kind}`, WALL), CFrame.identity)
			if index == count or index == 1 and not thrifty then
				-- A line of light around the edge.
				local rim = Kit.part(folder, V(wide + 1, 1.6, wide + 1), NEONS[kind])
				add(rim, CFrame.new(0, tall / 2, 0))
				local roof = Kit.part(folder, V(wide - 1.5, 1.6, wide - 1.5), WALL)
				roof.Material = Enum.Material.Concrete
				roof.Color = WALL
				add(roof, CFrame.new(0, tall / 2 + 0.3, 0))
			end
			if index == count then
				local mast = random:NextNumber(12, 26) * (if heart then 2 else 1)
				if heart or random:NextNumber() < 0.45 then
					local pole = Kit.part(folder, V(1.6, mast, 1.6), WALL)
					pole.Material = Enum.Material.Metal
					add(pole, CFrame.new(0, (tall + mast) / 2, 0))
					local lamp = Kit.part(folder, Vector3.one * 3.4, Color3.fromRGB(255, 50, 50))
					add(lamp, CFrame.new(0, tall / 2 + mast, 0))
				end
			elseif random:NextNumber() < 0.2 then
				-- A glowing picture as tall as a house.
				local tint = NEONS[random:NextInteger(1, #NEONS)]
				local board = Kit.part(folder, V(wide * 0.5, tall * 0.55, 1), tint)
				add(board, CFrame.new(0, 0, -wide / 2 - 0.6))
			end
			table.insert(one.floors, floor)
			high += tall
			wide *= random:NextNumber(0.66, 0.86)
		end
		one.height = high - ground
		table.insert(towers, one)
		pause()
	end

	for i = 0, COUNT - 1 do
		for k = 0, COUNT - 1 do
			local x, z = (i - COUNT // 2) * PITCH, MIDDLE + (k - COUNT // 2) * PITCH
			local street = x == 0 and z > -100 and z < Metro.HEART.Z - 10
			-- The creature stands here later, as large as the towers.
			local den = math.abs(x) < 70 and z > -80 and z < 130
			local edge = math.max(math.abs(i - COUNT // 2), math.abs(k - COUNT // 2)) > 6
			if street or den or (thrifty and edge) then
				continue
			end
			addTower(x, z, math.abs(x) < 170 and z > -290 and z < 320)
		end
	end

	local function place(tower: Tower)
		for _, floor in tower.floors do
			for index, part in floor.parts do
				part.CFrame = BASE * floor.middle * floor.offsets[index]
			end
		end
	end

	local function veil(tower: Tower, hidden: boolean)
		tower.hidden = hidden
		for _, floor in tower.floors do
			for _, part in floor.parts do
				part.LocalTransparencyModifier = if hidden then 1 else 0
			end
		end
	end

	return {
		towers = towers,
		show = function(inner)
			if not inner then
				streets.CFrame = lying
			end
			for _, one in towers do
				if one.inner == inner then
					place(one)
				end
			end
		end,
		fly = function(floor, wait, path)
			if not floor.path then
				table.insert(active, floor)
			end
			floor.path = path
			floor.from = os.clock() + wait
		end,
		step = function(look)
			local now = os.clock()
			local eye = BASE:PointToObjectSpace(Workspace.CurrentCamera.CFrame.Position)
			-- No tower may stand right in front of the camera or hide what it looks at.
			local line = V(look.X - eye.X, 0, look.Z - eye.Z)
			local long = math.max(line.Magnitude, 1)
			for _, one in towers do
				local away = V(one.foot.X - eye.X, 0, one.foot.Z - eye.Z).Magnitude
				local hidden = away < one.wide * 0.5 + CLEAR
					and eye.Y < one.foot.Y + one.height + 16
				local to = V(one.foot.X - eye.X, 0, one.foot.Z - eye.Z)
				local along = to:Dot(line) / long ^ 2
				if not hidden and along > 0 and along < 0.68 then
					local beside = (to - line * along).Magnitude
					local high = eye.Y + (look.Y - eye.Y) * along
					hidden = beside < one.wide * 0.6 + long * along * 0.12
						and high < one.foot.Y + one.height
				end
				if hidden ~= one.hidden then
					veil(one, hidden)
				end
			end
			local parts: { BasePart }, places: { CFrame } = {}, {}
			for index = #active, 1, -1 do
				local floor = active[index]
				local time = now - floor.from
				local path = floor.path
				if time < 0 or not path then
					continue
				end
				local middle, over = path(time)
				floor.middle = middle
				local at = BASE * middle
				for i, part in floor.parts do
					table.insert(parts, part)
					table.insert(places, at * floor.offsets[i])
				end
				if over then
					floor.path = nil
					active[index] = active[#active]
					active[#active] = nil
				end
			end
			if #parts > 0 then
				Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			end
		end,
	}
end

-- Falls over like a tree, around its lower edge, towards `way`, and sinks into its own dust.
function Metro.topple(floor: Floor, way: Vector3, seconds: number, sink: number): Path
	local start = floor.middle
	local down = start.Position.Y - floor.size.Y / 2 - City.GROUND
	local hinge = V(way.X, 0, way.Z) * floor.size.X / 2 - V(0, floor.size.Y / 2, 0)
	local axis = V(0, 1, 0):Cross(way).Unit
	local lean = math.rad(math.random(70, 96))
	return function(time)
		local t = math.min(time / seconds, 1)
		local angle = lean * t ^ 2.4
		-- What stood on others also falls down while it turns.
		local drop = down * math.min(t * 1.05, 1) ^ 2
		local settle = math.clamp(time - seconds, 0, 1.4) / 1.4 * sink
		local pivot = start.Position + hinge + way * down * 0.35 * t - V(0, drop + settle, 0)
		local turned = CFrame.new(pivot)
			* CFrame.fromAxisAngle(axis, angle)
			* CFrame.new(-hinge)
			* start.Rotation
		return turned, time > seconds + 1.4
	end
end

-- Goes down where it stands, crooked.
function Metro.sink(floor: Floor, depth: number, lean: Vector3, seconds: number): Path
	local start = floor.middle
	return function(time)
		local t = math.min(time / seconds, 1)
		local eased = t * t * (3 - 2 * t)
		return start * CFrame.new(0, -depth * eased, 0) * CFrame.Angles(
			lean.X * eased,
			lean.Y * eased,
			lean.Z * eased
		),
			t >= 1
	end
end

-- Thrown through the air; where it comes down it stays, half buried.
function Metro.thrown(floor: Floor, speed: Vector3, spin: Vector3): Path
	local start = floor.middle
	local pull = 95
	local rest = City.GROUND + floor.size.X * 0.12
	local fall = math.max(start.Position.Y - rest, 0)
	local lands = (speed.Y + math.sqrt(speed.Y ^ 2 + 2 * pull * fall)) / pull
	return function(time)
		local t = math.min(time, lands)
		local at = start.Position + speed * t - V(0, pull * t * t / 2, 0)
		return CFrame.new(at) * start.Rotation * CFrame.Angles(spin.X * t, spin.Y * t, spin.Z * t),
			time >= lands
	end
end

return Metro
