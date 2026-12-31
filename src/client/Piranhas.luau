--!strict
-- Piranhas in the murky ponds of the jungle planet. They swim in circles with their backs out of the
-- water, jump when the player comes near and snap at whoever stands in it. Only a show for this
-- player: the server takes the health, see Harm.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local JungleMap = require(Shared.Util.JungleMap)
local ShotSound = require(script.Parent.ShotSound)

local rgb = Color3.fromRGB
local V = Vector3.new

local ACTIVE_RANGE = 140 -- fish farther away stand still
local ALERT_RANGE = 13 -- studs from the edge of the water
local SWIM_HEIGHT = 0.2
local CHASE_SPEED = 11
local SOUND_RANGE, SOUND_GAP = 75, 0.2
local SPARKLE = "rbxasset://textures/particles/sparkles_main.dds"
local FOAM = rgb(214, 232, 190)

local BELLY, FIN = rgb(240, 74, 40), rgb(200, 34, 44)
local WHITE, BLACK = rgb(255, 252, 236), rgb(20, 16, 24)
local BACKS = { rgb(52, 92, 122), rgb(70, 72, 110), rgb(40, 112, 104) }

type Piece = { size: Vector3, at: CFrame, tint: Color3, joint: string? }
type Leap = { from: Vector3, to: Vector3, high: number, start: number, seconds: number }
type Fish = {
	parts: { BasePart },
	places: { CFrame },
	joints: { string },
	at: Vector3, -- offset from the middle of its pond
	heading: number, -- 0 looks to -Z
	lane: number, -- radius of its circle
	angle: number,
	turn: number, -- 1 or -1: which way round
	speed: number,
	phase: number,
	nextLeap: number,
	leap: Leap?,
}
type Pond = {
	centre: Vector3,
	radius: number,
	fish: { Fish },
	parts: { BasePart },
	frames: { CFrame },
	source: Part,
	drops: ParticleEmitter,
}

local Piranhas = {}

local folder: Folder? = nil
local ponds: { Pond } = {}
local lastSplash = 0

local JAW, TAIL = CFrame.new(0, -0.5, -1.1), CFrame.new(0, 0, 1.2)

-- Looks along -Z; big head, underbite and an angry brow.
local function shape(back: Color3): { Piece }
	return {
		{ size = V(1.4, 2.2, 2.7), at = CFrame.new(0, 0, 0), tint = back },
		{ size = V(1.5, 0.9, 2.3), at = CFrame.new(0, -0.78, -0.1), tint = BELLY },
		{ size = V(1.3, 1.4, 1), at = CFrame.new(0, 0.2, -1.7), tint = back },
		{ size = V(1.1, 0.4, 0.2), at = CFrame.new(0, -0.6, -2.1), tint = WHITE },
		{ size = V(1.56, 0.7, 0.7), at = CFrame.new(0, 0.4, -1.5), tint = WHITE },
		{ size = V(1.66, 0.36, 0.36), at = CFrame.new(0, 0.34, -1.66), tint = BLACK },
		{
			size = V(1.7, 0.3, 1.1),
			at = CFrame.new(0, 0.84, -1.5) * CFrame.Angles(-0.35, 0, 0),
			tint = back:Lerp(BLACK, 0.45),
		},
		{
			size = V(0.3, 1.5, 1.4),
			at = CFrame.new(0, 1.3, 0.3) * CFrame.Angles(0.5, 0, 0),
			tint = FIN,
		},
		{
			size = V(2.8, 0.2, 0.8),
			at = CFrame.new(0, -0.5, 0) * CFrame.Angles(0.4, 0, 0),
			tint = FIN,
		},
		{ size = V(1.44, 0.6, 1.5), at = CFrame.new(0, -0.95, -1.85), tint = BELLY, joint = "Jaw" },
		{ size = V(1.2, 0.5, 0.2), at = CFrame.new(0, -0.5, -2.45), tint = WHITE, joint = "Jaw" },
		{ size = V(0.6, 1.1, 0.9), at = CFrame.new(0, 0, 1.6), tint = back, joint = "Tail" },
		{ size = V(0.3, 2.4, 1), at = CFrame.new(0, 0.1, 2.4), tint = FIN, joint = "Tail" },
	}
end

local function newPart(parent: Instance, size: Vector3, tint: Color3): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Color = tint
	part.Parent = parent
	return part
end

local function newFish(root: Instance, pond: Pond, index: number, rng: Random): Fish
	local scale = rng:NextNumber(0.8, 1.1)
	local lane = (pond.radius - 2.4) * (0.42 + index % 3 * 0.26)
	local angle = rng:NextNumber(0, math.pi * 2)
	local fish: Fish = {
		parts = {},
		places = {},
		joints = {},
		at = V(math.cos(angle), 0, math.sin(angle)) * lane,
		heading = 0,
		lane = lane,
		angle = angle,
		turn = if index % 2 == 0 then 1 else -1,
		speed = rng:NextNumber(3.5, 5.5),
		phase = rng:NextNumber(0, 6),
		nextLeap = 0,
		leap = nil,
	}
	for _, piece in shape(BACKS[index % #BACKS + 1]) do
		local part = newPart(root, piece.size * scale, piece.tint)
		table.insert(fish.parts, part)
		table.insert(fish.places, piece.at.Rotation + piece.at.Position * scale)
		table.insert(fish.joints, piece.joint or "")
		table.insert(pond.parts, part)
		table.insert(pond.frames, CFrame.identity)
	end
	return fish
end

local function build(): Folder
	local root = Instance.new("Folder")
	root.Name = "Piranhas"
	local rng = Random.new(31)
	for _, spot in JungleMap.PONDS do
		local source = newPart(root, Vector3.one, WHITE)
		source.Transparency = 1
		local drops = Instance.new("ParticleEmitter")
		drops.Texture = SPARKLE
		drops.Enabled = false
		drops.Color = ColorSequence.new(FOAM)
		drops.Size = NumberSequence.new(1.1, 0.2)
		drops.Speed = NumberRange.new(9, 20)
		drops.Lifetime = NumberRange.new(0.35, 0.75)
		drops.SpreadAngle = Vector2.new(50, 50)
		drops.EmissionDirection = Enum.NormalId.Top
		drops.Acceleration = V(0, -55, 0)
		drops.Transparency = NumberSequence.new(0.1, 0.8)
		drops.Parent = source
		local pond: Pond = {
			centre = JungleMap.ORIGIN + spot.at,
			radius = spot.radius,
			fish = {},
			parts = {},
			frames = {},
			source = source,
			drops = drops,
		}
		for index = 1, if spot.radius > 10 then 4 else 3 do
			table.insert(pond.fish, newFish(root, pond, index, rng))
		end
		table.insert(ponds, pond)
	end
	return root
end

local function splash(pond: Pond, at: Vector3, own: Vector3?)
	local position = pond.centre + V(at.X, 0.8, at.Z)
	pond.source.CFrame = CFrame.new(position)
	pond.drops:Emit(16)
	local distance = if own then (own - position).Magnitude else SOUND_RANGE
	if distance < SOUND_RANGE and os.clock() - lastSplash > SOUND_GAP then
		lastSplash = os.clock()
		ShotSound.boom(position, "splash", 1 - distance / SOUND_RANGE)
	end
end

local function within(offset: Vector3, radius: number): Vector3
	local flat = V(offset.X, 0, offset.Z)
	return if flat.Magnitude > radius then flat.Unit * radius else flat
end

-- `prey` is the player as an offset from the middle of the pond, nil if nobody is near.
local function startLeap(pond: Pond, fish: Fish, prey: Vector3, inWater: boolean, time: number)
	local way = V(prey.X, 0, prey.Z) - fish.at
	local distance = way.Magnitude
	if distance < 0.1 then
		return
	end
	local reach = if inWater
		then math.max(distance - 1.6, 0.6)
		else math.min(distance, 5 + math.random() * 3)
	local to = within(fish.at + way.Unit * reach, pond.radius - 1.8)
	fish.leap = {
		from = fish.at,
		to = to,
		high = if inWater then 2.4 + math.random() * 1.4 else 4 + math.random() * 3,
		start = time,
		seconds = if inWater then 0.5 else 0.85,
	}
	fish.heading = math.atan2(-way.X, -way.Z)
	fish.nextLeap = time
		+ (if inWater then 0.7 + math.random() * 0.6 else 1.4 + math.random() * 2.6)
end

local function swim(pond: Pond, fish: Fish, prey: Vector3?, inWater: boolean, dt: number)
	local goal: Vector3
	local speed = fish.speed
	if prey and inWater then
		-- Around the feet, everyone on its own side.
		local side = V(math.cos(fish.phase), 0, math.sin(fish.phase)) * 2.6
		goal = within(prey + side, pond.radius - 1.8)
		speed = CHASE_SPEED
	else
		fish.angle += fish.turn * speed / fish.lane * dt
		goal = V(math.cos(fish.angle), 0, math.sin(fish.angle)) * fish.lane
		speed *= 1.5 -- catches up after a jump
	end
	local way = goal - fish.at
	local step = math.min(speed * dt, way.Magnitude)
	if way.Magnitude > 0.01 then
		fish.at += way.Unit * step
	end
	local look = if prey and inWater
		then prey - fish.at
		else V(-math.sin(fish.angle), 0, math.cos(fish.angle)) * fish.turn
	local gap = math.atan2(-look.X, -look.Z) - fish.heading
	gap = (gap + math.pi) % (math.pi * 2) - math.pi
	fish.heading += gap * (1 - math.exp(-9 * dt))
end

local function updatePond(pond: Pond, own: Vector3?, time: number, dt: number)
	local prey = if own then own - pond.centre else nil
	local distance = if prey then V(prey.X, 0, prey.Z).Magnitude else math.huge
	if distance > pond.radius + ALERT_RANGE then
		prey = nil
	end
	local inWater = prey ~= nil and distance <= pond.radius and prey.Y < 5
	local index = 0
	for _, fish in pond.fish do
		if prey and not fish.leap and time >= fish.nextLeap then
			-- Not all at once when somebody arrives.
			if fish.nextLeap == 0 then
				fish.nextLeap = time + math.random() * 1.2
			else
				startLeap(pond, fish, prey, inWater, time)
				if fish.leap then
					splash(pond, fish.at, own)
				end
			end
		end
		local height, pitch, jaw = SWIM_HEIGHT + math.sin(time * 2.4 + fish.phase) * 0.12, 0, 0.1
		local leap = fish.leap
		if leap then
			local share = math.clamp((time - leap.start) / leap.seconds, 0, 1)
			fish.at = leap.from:Lerp(leap.to, share)
			height += leap.high * 4 * share * (1 - share)
			pitch = 0.95 * (1 - 2 * share)
			jaw = 0.15 + 0.6 * math.abs(math.sin(share * math.pi * 3))
			if share >= 1 then
				fish.leap = nil
				splash(pond, fish.at, own)
			end
		else
			swim(pond, fish, prey, inWater, dt)
			if inWater then
				jaw = 0.1 + 0.5 * math.abs(math.sin(time * 14 + fish.phase))
			end
		end
		local wag = math.sin(time * (if leap or inWater then 26 else 9) + fish.phase) * 0.5
		local body = CFrame.new(pond.centre + fish.at + V(0, height, 0))
			* CFrame.Angles(0, fish.heading - wag * 0.18, 0)
			* CFrame.Angles(pitch, 0, 0)
		local lower = body * JAW * CFrame.Angles(-jaw, 0, 0) * JAW:Inverse()
		local tail = body * TAIL * CFrame.Angles(0, wag, 0) * TAIL:Inverse()
		for number, place in fish.places do
			local joint = fish.joints[number]
			index += 1
			pond.frames[index] = (
				if joint == "Jaw" then lower elseif joint == "Tail" then tail else body
			) * place
		end
	end
	Workspace:BulkMoveTo(pond.parts, pond.frames, Enum.BulkMoveMode.FireCFrameChanged)
end

-- Every frame; `own` is where the player is.
function Piranhas.update(shown: boolean, own: Vector3?, time: number, dt: number)
	if not shown then
		if folder then
			folder.Parent = nil
		end
		return
	end
	local root = folder
	if not root then
		root = build()
		folder = root
		for _, pond in ponds do
			updatePond(pond, nil, time, 0)
		end
	end
	if root and root.Parent ~= Workspace then
		root.Parent = Workspace
	end
	for _, pond in ponds do
		if own and (own - pond.centre).Magnitude < ACTIVE_RANGE then
			updatePond(pond, own, time, dt)
		end
	end
end

return Piranhas
