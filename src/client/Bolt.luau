--!strict
-- Electric arcs and lightning made of short glowing bars that flicker and fade. The bars are
-- reused, because a thunderstorm needs hundreds of them.

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

export type Look = {
	width: number,
	color: Color3,
	seconds: number,
	jitter: number?, -- sideways, share of the length of one piece
	pieces: number?,
	branches: number?,
	halo: boolean?, -- wider transparent bars around the core
}

type Bar = { part: Part, base: number }
type Active = { bars: { Bar }, born: number, seconds: number }

local MAX_FREE = 400
local PARKED = CFrame.new(0, -5000, 0)
local WHITE = Color3.new(1, 1, 1)

local Bolt = {}

local folder: Folder? = nil
local free: { Part } = {}
local active: { Active } = {}

local function takePart(): Part
	local part = table.remove(free)
	if not part then
		part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Parent = folder
	end
	return part :: Part
end

local function update()
	local time = os.clock()
	for index = #active, 1, -1 do
		local bolt = active[index]
		local age = (time - bolt.born) / bolt.seconds
		if age >= 1 then
			active[index] = active[#active]
			active[#active] = nil
			for _, bar in bolt.bars do
				if #free < MAX_FREE then
					bar.part.CFrame = PARKED
					table.insert(free, bar.part)
				else
					bar.part:Destroy()
				end
			end
		else
			-- Two flashes, then it dies away.
			local flicker = if age < 0.5 and math.random() < 0.3 then 0.55 else 0
			local gone = math.clamp(age * age + flicker, 0, 1)
			for _, bar in bolt.bars do
				bar.part.Transparency = bar.base + (1 - bar.base) * gone
			end
		end
	end
end

local function bar(
	list: { Bar },
	a: Vector3,
	b: Vector3,
	width: number,
	color: Color3,
	base: number
)
	local part = takePart()
	local length = (b - a).Magnitude
	part.Size = Vector3.new(width, width, length + width * 0.6)
	part.Color = color
	part.Transparency = base
	local up = if math.abs((b - a).Unit.Y) > 0.99 then Vector3.xAxis else Vector3.yAxis
	part.CFrame = CFrame.lookAt((a + b) / 2, b, up)
	table.insert(list, { part = part, base = base })
end

local function trace(list: { Bar }, from: Vector3, to: Vector3, look: Look, width: number)
	local length = (to - from).Magnitude
	if length < 0.5 then
		return
	end
	local pieces = look.pieces or math.clamp(math.round(length / 6), 3, 14)
	local sway = length / pieces * (look.jitter or 0.45)
	local last = from
	for i = 1, pieces do
		local point = from:Lerp(to, i / pieces)
		if i < pieces then
			point += Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5) * 2 * sway
		end
		bar(list, last, point, width, look.color:Lerp(WHITE, 0.55), 0)
		if look.halo then
			bar(list, last, point, width * 3, look.color, 0.65)
		end
		last = point
	end
end

function Bolt.draw(from: Vector3, to: Vector3, look: Look)
	if not folder then
		local created = Instance.new("Folder")
		created.Name = "Bolts"
		created.Parent = Workspace
		folder = created
		RunService.PreRender:Connect(update)
	end
	local bars: { Bar } = {}
	trace(bars, from, to, look, look.width)
	local way = to - from
	for _ = 1, look.branches or 0 do
		local start = from + way * (0.2 + math.random() * 0.5)
		local side = Vector3.new(math.random() - 0.5, math.random() - 0.5, math.random() - 0.5)
		local tip = start + way * (0.12 + math.random() * 0.16) + side * way.Magnitude * 0.35
		trace(bars, start, tip, {
			width = look.width,
			color = look.color,
			seconds = look.seconds,
			jitter = look.jitter,
			pieces = 4,
		}, look.width * 0.5)
	end
	table.insert(active, { bars = bars, born = os.clock(), seconds = look.seconds })
end

return Bolt
