--!strict
-- Mixes two creatures: one gives the body, the other some of its parts: head, back, sides, tail.
-- Every creature has something typical for each of them, and it keeps its own colours.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart
type CreatureDef = Types.CreatureDef

type Graft = {
	first: string, -- half of the name when the other creature gives the body
	last: string, -- half of the name when it gives the body
	-- As a body:
	isHead: (part: BodyPart) -> boolean, -- makes room for the new head
	neck: Vector3, -- middle of the new head
	headSize: number,
	back: CFrame, -- on the skin: +Y points out of the back, -Z to the head
	side: Vector3, -- left shoulder
	tail: Vector3,
	scale: number, -- of the extras
	-- As the other parent:
	headAt: Vector3, -- middle of the parts that isHead finds
	headFrom: number, -- their size
	onBack: { BodyPart }, -- seen from `back`
	onSide: { BodyPart }, -- left one, seen from `side`
	asTail: { BodyPart }, -- seen from `tail`
	face: { BodyPart }?, -- head to give away, if isHead finds none
}

local V = Vector3.new
local ORIGIN = Vector3.zero

local ULTRA_TIER = 8
local ORBIT_PIECES = 12

-- Bits that say which parts come from the second creature.
local HEAD, BACK, SIDES, TAIL = 1, 2, 4, 8
local ALL_PARTS = HEAD + BACK + SIDES + TAIL

local Hybrids = {}

Hybrids.ULTRA_TIER = ULTRA_TIER
Hybrids.ALL_PARTS = ALL_PARTS

local function namedHead(part: BodyPart): boolean
	return part[6] == "head"
end

local GRAFTS: { [string]: Graft } = {
	spark_hedgehog = {
		first = "Stachel",
		last = "igel",
		-- A ball with a face: it is its own head, and a new one covers the face.
		isHead = function()
			return false
		end,
		face = {
			{ "Mesh:hedgehog_body", V(4.073, 3.96, 3.585), V(0, 0.02, 0.09), "skin", 0, "head" },
			{ "Mesh:hedgehog_face", V(1.346, 0.566, 0.394), V(0, 0, -1.68), "skin", 0, "head" },
		},
		neck = V(0, 0.5, -2),
		headSize = 2.9,
		back = CFrame.new(0, 1.8, 0.5),
		side = V(-1.6, 0.5, 0.2),
		tail = V(0, -0.2, 2.2),
		scale = 0.75,
		headAt = ORIGIN,
		headFrom = 3.9,
		onBack = { { "Mesh:crest_quillball", V(3.8, 3.7, 4.2), V(0, 0.2, 0), "skin" } },
		onSide = {
			{ "Mesh:crest_quills", V(2.2, 3, 2.6), V(-0.5, 0.4, 0), "skin", 60 },
		},
		asTail = {
			{
				"Mesh:crest_quills",
				V(2.2, 4, 2.2),
				V(0, 0.4, 1.2),
				"skin",
				CFrame.Angles(math.rad(75), 0, 0),
				"tail",
				ORIGIN,
			},
		},
	},
	volcano_turtle = {
		first = "Panzer",
		last = "kröte",
		isHead = namedHead,
		neck = V(0, 1.3, -3.1),
		headSize = 2.8,
		back = CFrame.new(0, 3.9, 0.8),
		side = V(-2.9, 1, 0.4),
		tail = V(0, 0, 3.8),
		scale = 1.05,
		headAt = V(0, 1, -2.5),
		headFrom = 3,
		onBack = { { "Mesh:turtle_body", V(3.8, 3.4, 3.7), V(0, 0.5, 0), "skin" } },
		onSide = {
			{ "Mesh:crest_volcano", V(2, 1.2, 2), V(-0.2, 0.3, 0), "skin", 50 },
		},
		asTail = {
			{ "Mesh:turtle_tail", V(1, 2, 2.4), V(0, 0, 0.9), "skin", 0, "tail", ORIGIN },
		},
	},
	ember_scorpion = {
		first = "Glut",
		last = "skorpion",
		-- Its face is part of the body, so a new head sits on top of it.
		isHead = function()
			return false
		end,
		face = { { "Mesh:scorpion_front", V(3.284, 3.06, 4.758), ORIGIN, "skin", 0, "head" } },
		neck = V(0, 2.5, -1.6),
		headSize = 2.6,
		back = CFrame.new(0, 2.3, 1),
		side = V(-1.4, 1, 0.4),
		tail = V(0, 1.6, 4.4),
		scale = 0.9,
		headAt = ORIGIN,
		headFrom = 3.8,
		onBack = { { "Mesh:crest_crystal", V(2.4, 3.2, 2.4), V(0, 1.1, 0), "skin" } },
		onSide = {
			{
				"Mesh:scorpion_claw_l",
				V(3.1, 2.6, 3.6),
				V(-1.5, -0.4, -1.6),
				"skin",
				0,
				"clawL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:scorpion_tail", V(1.7, 4.8, 5), V(0, 1.6, -0.6), "skin", 0, "sting", ORIGIN },
		},
	},
	inferno_shark = {
		first = "Inferno",
		last = "hai",
		isHead = namedHead,
		neck = V(0, 0.2, -4),
		headSize = 3.7,
		back = CFrame.new(0, 1.6, 0.6),
		side = V(-1.3, 0, 0.6),
		tail = V(0, 0.2, 4),
		scale = 0.95,
		headAt = V(0, -0.3, -4.4),
		headFrom = 3.8,
		onBack = { { "Mesh:crest_crystal", V(1.4, 4, 3), V(0, 1.4, 0), "skin" } },
		onSide = {
			{
				"Mesh:shark_fin_l",
				V(3.7, 2.4, 2.9),
				V(-1.6, -0.9, 0.4),
				"skin",
				0,
				"wingL",
				ORIGIN,
			},
		},
		asTail = {
			{
				"Mesh:shark_tail",
				V(4.8, 2.2, 1),
				V(0, 0.2, 1),
				"skin",
				CFrame.fromMatrix(ORIGIN, Vector3.yAxis, Vector3.zAxis, Vector3.xAxis),
				"tail",
				ORIGIN,
			},
		},
	},
	comet_lion = {
		first = "Kometen",
		last = "löwe",
		isHead = namedHead,
		neck = V(0, 2.4, -3.4),
		headSize = 4,
		back = CFrame.new(0, 1.3, 0.6),
		side = V(-1.4, 1, 0),
		tail = V(0, -0.4, 3.2),
		scale = 0.95,
		headAt = V(0, 2.55, -2.95),
		headFrom = 4.6, -- with the mane
		onBack = { { "Mesh:crest_flame", V(2.4, 3.4, 3.4), V(0, 0.8, 0), "skin" } },
		onSide = {
			{ "Mesh:lion_wing_l", V(3.3, 4.6, 1.7), V(-1.5, 1.9, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{
				"Mesh:lion_tail",
				V(3.643, 1.26, 2.2),
				V(0, 0, 1.9),
				"skin",
				CFrame.Angles(0, math.rad(58.5), 0),
				"tail",
				ORIGIN,
			},
		},
	},
	volcano_dragon = {
		first = "Vulkan",
		last = "lindwurm",
		isHead = namedHead,
		neck = V(0, 9.4, -8.6),
		headSize = 4.8,
		back = CFrame.new(0, 4.6, 2),
		side = V(-2.4, 3.4, 0),
		tail = V(0, 0.8, 5.8),
		scale = 1.7,
		headAt = V(0, 9.9, -8.65),
		headFrom = 5.6, -- with the horns
		onBack = { { "Mesh:crest_volcano", V(3, 2.6, 3), V(0, 0.8, 0), "skin" } },
		onSide = {
			{ "Mesh:dragon_wing_l", V(4.5, 5.3, 5.5), V(-2, 1.6, 0.7), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{
				"Mesh:dragon_tail",
				V(2.2, 2.2, 6.4),
				V(0, 0, 2.8),
				"skin",
				CFrame.Angles(0, math.pi, 0),
				"tail",
				ORIGIN,
			},
		},
	},
	spark_mouse = {
		first = "Funken",
		last = "maus",
		isHead = function(part)
			return part[6] == "ear" or part[6] == "head"
		end,
		neck = V(0, 0.6, -2.2),
		headSize = 2.6,
		back = CFrame.new(0, 1.1, 0.6),
		side = V(-1.4, 0.7, 0),
		tail = V(0, -0.1, 2.3),
		scale = 0.75,
		headAt = V(0, 0.7, -2.2),
		headFrom = 2.7,
		-- Three glowing stripes with sparks on the tips of the fur.
		onBack = Body.build({
			{ "Sphere", V(2.4, 1, 0.8), V(0, 0.1, -1), "accent" },
			{ "Sphere", V(2.6, 1.1, 0.8), V(0, 0.15, 0.2), "main" },
			{ "Sphere", V(2.2, 1, 0.8), V(0, 0.1, 1.3), "accent" },
		}, {
			{ "Wedge", V(0.3, 1.4, 0.8), V(-0.6, 1, 0.1), "accent", 18 },
		}),
		-- Big round ears as sails.
		onSide = {
			{ "Sphere", V(2.8, 2.6, 0.5), V(-1.6, 0.9, 0), "main", 20, "wingL", ORIGIN },
			{ "Sphere", V(1.9, 1.8, 0.3), V(-1.6, 0.9, -0.25), "accent", 20, "wingL", ORIGIN },
			{ "Sphere", V(0.7, 0.7, 0.6), V(-2.9, 1.7, 0), "light", 0, "wingL", ORIGIN },
		},
		-- Tail like a flash of lightning.
		asTail = {
			{
				"Block",
				V(0.45, 2.2, 0.8),
				V(0, 0.8, 0.7),
				"accent",
				CFrame.Angles(0.7, 0, 0),
				"tail",
				ORIGIN,
			},
			{
				"Block",
				V(0.45, 1.8, 0.8),
				V(0, 1.7, 1.4),
				"accent",
				CFrame.Angles(-0.6, 0, 0),
				"tail",
				ORIGIN,
			},
			{
				"Block",
				V(0.45, 2.6, 1),
				V(0, 3, 2.2),
				"accent",
				CFrame.Angles(0.7, 0, 0),
				"tail",
				ORIGIN,
			},
			{ "Sphere", V(0.9, 0.9, 1.2), V(0, 0.1, 0.1), "main", 0, "tail", ORIGIN },
		},
	},
	shock_eel = {
		first = "Zitter",
		last = "aal",
		isHead = namedHead,
		neck = V(0, 0.5, -3.3),
		headSize = 2.6,
		back = CFrame.new(0, 1, -0.6),
		side = V(-1, 0.3, -0.8),
		tail = V(0, 0.1, 5.6),
		scale = 0.75,
		headAt = V(0, 0.5, -3.5),
		headFrom = 2.7,
		-- High fin with glowing rays.
		onBack = {
			{ "Sphere", V(0.35, 2.4, 3.8), V(0, 0.9, 0.2), "main" },
			{ "Block", V(0.45, 2.2, 0.3), V(0, 1.2, -0.9), "accent" },
			{ "Block", V(0.45, 2.4, 0.3), V(0, 1.3, 0.1), "accent" },
			{ "Block", V(0.45, 2, 0.3), V(0, 1.1, 1.1), "accent" },
		},
		-- Broad fins of a ray.
		onSide = {
			{ "Sphere", V(3.8, 0.35, 2.4), V(-1.8, 0.2, 0.1), "main", -12, "wingL", ORIGIN },
			{ "Sphere", V(3.4, 0.4, 0.4), V(-1.8, 0.35, -0.7), "accent", -12, "wingL", ORIGIN },
			{ "Sphere", V(2.6, 0.4, 0.4), V(-1.8, 0.35, 0.5), "accent", -12, "wingL", ORIGIN },
		},
		asTail = {
			{ "Sphere", V(1.6, 1.6, 1.9), V(0, 0.1, 0.6), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1.7, 1.7, 0.4), V(0, 0.1, 1.1), "accent", 0, "tail", ORIGIN },
			{ "Sphere", V(1.3, 1.3, 1.9), V(0, 0.4, 2), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1.4, 1.4, 0.4), V(0, 0.4, 2.6), "accent", 0, "tail", ORIGIN },
			{ "Sphere", V(0.35, 2.4, 1.8), V(0, 0.7, 3.6), "accent", 0, "tail", ORIGIN },
		},
	},
	thunder_ram = {
		first = "Donner",
		last = "widder",
		isHead = namedHead,
		neck = V(0, 1.9, -3.4),
		headSize = 2.8,
		back = CFrame.new(0, 2.4, 0.5),
		side = V(-1.9, 1.2, -0.4),
		tail = V(0, 0.9, 3),
		scale = 0.85,
		headAt = V(0, 2, -3.4),
		headFrom = 2.8,
		-- A small thundercloud with a bolt.
		onBack = Body.build({
			{ "Sphere", V(2.4, 1.7, 2.6), V(0, 0.4, 0), "main" },
			{ "Block", V(0.4, 1.7, 0.7), V(0, 1.7, -0.2), "accent", CFrame.Angles(0.6, 0, 0) },
			{ "Block", V(0.4, 1.7, 0.7), V(0, 2.7, 0.2), "accent", CFrame.Angles(-0.5, 0, 0) },
		}, {
			{ "Sphere", V(1.7, 1.3, 1.9), V(-1, 0.2, 0.3), "light" },
		}),
		-- Curled horns on the shoulders.
		onSide = {
			{ "Sphere", V(1.3, 1.3, 1.3), V(-0.4, 0.3, 0), "bone" },
			{ "Sphere", V(1.2, 1.2, 1.2), V(-1.1, 0.9, 0.2), "accent" },
			{ "Sphere", V(1, 1, 1), V(-1.9, 1, -0.1), "main" },
			{ "Sphere", V(0.8, 0.8, 0.8), V(-2.4, 0.6, -0.6), "accent" },
			{ "Sphere", V(0.6, 0.6, 0.6), V(-2.4, 0.2, -1.1), "main" },
		},
		asTail = {
			{ "Sphere", V(1.9, 1.9, 1.9), V(0, 0.3, 0.8), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1.5, 1.5, 1.5), V(0, 0.9, 1.9), "light", 0, "tail", ORIGIN },
			{ "Sphere", V(1.1, 1.1, 1.1), V(0, 1.5, 2.8), "accent", 0, "tail", ORIGIN },
		},
	},
	tesla_colossus = {
		first = "Tesla",
		last = "koloss",
		isHead = namedHead,
		neck = V(0, 4.9, -0.5),
		headSize = 3.2,
		back = CFrame.new(0, 3.6, 1.8) * CFrame.Angles(math.rad(35), 0, 0),
		side = V(-2.5, 3.2, 1),
		tail = V(0, -1, 1.6),
		scale = 1.1,
		headAt = V(0, 4.8, -0.5),
		headFrom = 2.7,
		-- Tesla coil.
		onBack = {
			{ "Sphere", V(1.7, 0.7, 1.7), V(0, 0.2, 0), "main" },
			{ "Sphere", V(1.2, 0.45, 1.2), V(0, 0.7, 0), "accent" },
			{ "Sphere", V(1.2, 0.45, 1.2), V(0, 1.1, 0), "dark" },
			{ "Sphere", V(1.2, 0.45, 1.2), V(0, 1.5, 0), "accent" },
			{ "Sphere", V(1.2, 0.45, 1.2), V(0, 1.9, 0), "dark" },
			{ "Sphere", V(2, 0.7, 2), V(0, 2.4, 0), "main" },
			{ "Sphere", V(0.9, 0.9, 0.9), V(0, 3, 0), "accent" },
		},
		-- Iron shoulders with glowing rings.
		onSide = {
			{ "Sphere", V(1.9, 1.8, 2), V(-0.5, 0.2, 0), "main" },
			{ "Sphere", V(2, 0.4, 2.1), V(-0.5, 0.2, 0), "accent" },
			{ "Block", V(0.4, 1.3, 0.4), V(-0.7, 1.4, 0), "dark" },
			{ "Sphere", V(0.8, 0.8, 0.8), V(-0.7, 2.2, 0), "accent" },
		},
		-- Cable with a plug.
		asTail = Body.build({
			{ "Block", V(0.7, 0.7, 1.4), V(0, 0.1, 0.6), "dark", 0, "tail", ORIGIN },
			{ "Block", V(0.9, 0.9, 0.4), V(0, 0.2, 1.4), "accent", 0, "tail", ORIGIN },
			{ "Block", V(0.7, 0.7, 1.4), V(0, 0.4, 2.1), "dark", 0, "tail", ORIGIN },
			{ "Block", V(1.7, 1.4, 1.4), V(0, 0.6, 3.3), "main", 0, "tail", ORIGIN },
		}, {
			{ "Block", V(0.3, 0.3, 1.2), V(-0.45, 0.6, 4.4), "bone", 0, "tail", ORIGIN },
		}),
	},
	storm_dragon = {
		first = "Gewitter",
		last = "drache",
		isHead = namedHead,
		neck = V(0, 2.7, -3.6),
		headSize = 2.5,
		back = CFrame.new(0, 1.4, 0.4),
		side = V(-1.2, 1, 0),
		tail = V(0, 0.1, 2.6),
		scale = 0.75,
		headAt = V(0, 2.7, -3.9),
		headFrom = 2.4,
		-- Row of spikes.
		onBack = {
			{ "Wedge", V(0.5, 1.7, 1.4), V(0, 0.6, -1.6), "accent" },
			{ "Wedge", V(0.6, 2.2, 1.5), V(0, 0.9, -0.2), "main" },
			{ "Wedge", V(0.5, 1.9, 1.4), V(0, 0.8, 1.2), "accent" },
			{ "Wedge", V(0.4, 1.3, 1.1), V(0, 0.5, 2.3), "main" },
		},
		-- Wings of skin.
		onSide = {
			{ "Sphere", V(4.6, 0.5, 0.6), V(-2.1, 1.1, -0.6), "dark", -26, "wingL", ORIGIN },
			{ "Sphere", V(1.4, 0.18, 3.8), V(-1.1, 0.6, 1.1), "main", -26, "wingL", ORIGIN },
			{ "Sphere", V(1.4, 0.18, 3.4), V(-2.2, 1.1, 0.9), "main", -26, "wingL", ORIGIN },
			{ "Sphere", V(1.4, 0.18, 2.8), V(-3.3, 1.6, 0.7), "main", -26, "wingL", ORIGIN },
			{ "Sphere", V(0.3, 0.3, 3.8), V(-1.7, 1, 1), "accent", -26, "wingL", ORIGIN },
			{ "Sphere", V(0.3, 0.3, 3.2), V(-2.8, 1.5, 0.8), "accent", -26, "wingL", ORIGIN },
		},
		asTail = {
			{ "Sphere", V(1.3, 1.3, 1.8), V(0, 0, 0.6), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1, 1, 1.8), V(0, 0.2, 1.9), "main", 0, "tail", ORIGIN },
			{ "Wedge", V(0.25, 0.9, 0.8), V(0, 0.9, 0.9), "accent", 0, "tail", ORIGIN },
			{ "Wedge", V(0.25, 0.8, 0.8), V(0, 0.9, 2.1), "accent", 0, "tail", ORIGIN },
			{
				"Block",
				V(1.4, 0.3, 1.4),
				V(0, 0.4, 3.4),
				"flame",
				CFrame.Angles(0, math.rad(45), 0),
				"tail",
				ORIGIN,
			},
		},
	},
}

-- Two of a kind: the mutation shows in poisonous green.
local TOXIC = Color3.fromRGB(130, 255, 60)

-- `parts`: which ones come from the second creature, 1 to ALL_PARTS.
function Hybrids.id(bodyId: string, otherId: string, tier: number, parts: number): string
	return `{bodyId}*{otherId}*{tier}*{parts}`
end

-- Ids of both parents, the tier and the parts, or nil for an ordinary creature.
function Hybrids.parse(id: string): (string?, string?, number?, number?)
	local body, other, tier, parts = id:match("^([%a_]+)%*([%a_]+)%*(%d+)%*(%d+)$")
	local mask = tonumber(parts)
	if not mask or mask < 1 or mask > ALL_PARTS then
		return nil, nil, nil, nil
	end
	return body, other, tonumber(tier), mask
end

function Hybrids.canMix(id: string): boolean
	return GRAFTS[id] ~= nil
end

local function rotationOf(part: BodyPart): CFrame
	local turn = part[5]
	return if typeof(turn) == "CFrame" then turn else CFrame.Angles(0, 0, math.rad(turn or 0))
end

-- Copies parts that were written around `from` to `frame`; their colours become the second set.
local function transplant(
	body: { BodyPart },
	parts: { BodyPart },
	from: Vector3,
	frame: CFrame,
	scale: number,
	joint: Vector3?
)
	for _, part in parts do
		local ownJoint = part[7] :: Vector3?
		-- Ears nod with the head they are on.
		local motion = if joint and part[6] == "ear" then "head" else part[6]
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			frame * (((part[3] :: Vector3) - from) * scale),
			part[4] .. "2",
			frame.Rotation * rotationOf(part),
			motion,
			joint or (if ownJoint then frame * ((ownJoint - from) * scale) else nil),
		})
	end
end

local function select(parts: { BodyPart }, test: (part: BodyPart) -> boolean): { BodyPart }
	local found: { BodyPart } = {}
	for _, part in parts do
		if test(part) then
			table.insert(found, part)
		end
	end
	return found
end

-- Golden crown and a ring of light around the body.
local function addRegalia(body: { BodyPart }, graft: Graft, size: Vector3, joint: Vector3)
	local radius = graft.headSize * 0.32
	local top = graft.neck + V(0, graft.headSize * 0.62, 0.2)
	for index = 1, 6 do
		local turn = CFrame.Angles(0, index * math.pi / 3, 0)
		local spike = CFrame.new(top) * turn * CFrame.new(0, 0, -radius)
		local band = V(radius * 1.2, 0.35, 0.2)
		table.insert(body, { "Block", band, spike.Position, "gold", turn, "head", joint })
		local tip = spike * V(0, 0.45, 0)
		table.insert(body, { "Block", V(0.28, 0.8, 0.2), tip, "gold", turn, "head", joint })
	end

	local orbit = math.clamp(math.max(size.X, size.Z) / 2 + 0.8, 3, 5)
	local length = 2 * orbit * math.tan(math.pi / ORBIT_PIECES) * 0.7
	local tilt = CFrame.Angles(math.rad(12), 0, 0)
	for index = 1, ORBIT_PIECES do
		local piece = tilt
			* CFrame.Angles(0, index * 2 * math.pi / ORBIT_PIECES, 0)
			* CFrame.new(0, 0, -orbit)
		local block = V(length, 0.3, 0.3)
		table.insert(
			body,
			{ "Block", block, piece.Position, "rainbow", piece.Rotation, "orbit", ORIGIN }
		)
	end
end

-- `income` belongs to the tier, everything else to the parents. Two of a kind always get two heads.
function Hybrids.build(
	base: CreatureDef,
	other: CreatureDef,
	tier: number,
	income: number,
	parts: number
): CreatureDef
	local graft, gift = GRAFTS[base.id], GRAFTS[other.id]
	assert(graft and gift, `cannot mix {base.id} and {other.id}`)
	local double = base.id == other.id
	local function takes(part: number): boolean
		return bit32.band(parts, part) ~= 0
	end

	local newHead = double or takes(HEAD)
	local body = select(base.body, function(part)
		return not (newHead and graft.isHead(part)) and not (takes(TAIL) and part[6] == "tail")
	end)

	local head = gift.face or select(other.body, gift.isHead)
	local scale = graft.headSize / gift.headFrom
	local joint = graft.neck + V(0, -0.3, 0.45) * graft.headSize
	if double then
		for _, side in { -1, 1 } do
			local at = graft.neck + V(side * graft.headSize * 0.5, 0, 0)
			local frame = CFrame.new(at) * CFrame.Angles(0, math.rad(-side * 16), 0)
			transplant(body, head, gift.headAt, frame, scale * 0.85, joint)
		end
	elseif newHead then
		transplant(body, head, gift.headAt, CFrame.new(graft.neck), scale, joint)
	end
	if takes(BACK) then
		transplant(body, gift.onBack, ORIGIN, graft.back, graft.scale)
	end
	if takes(SIDES) then
		local sides = Body.build({}, gift.onSide)
		for index, part in sides do
			-- Body.build returns left and right in turn.
			local at = if index % 2 == 1 then graft.side else graft.side * V(-1, 1, 1)
			transplant(body, { part }, ORIGIN, CFrame.new(at), graft.scale)
		end
	end
	if takes(TAIL) then
		transplant(body, gift.asTail, ORIGIN, CFrame.new(graft.tail), graft.scale)
	end

	local ultra = tier == ULTRA_TIER
	if ultra then
		addRegalia(body, graft, base.size, joint)
	end

	local def = table.clone(base)
	local name = if double then `Doppel-{base.name}` else gift.first .. graft.last
	def.id = Hybrids.id(base.id, other.id, tier, parts)
	def.name = if ultra then `ULTRA {name}` else name
	def.tier = tier
	def.income = income
	def.spawnWeight = 0
	def.body = body
	def.second = {
		main = if double then base.main:Lerp(TOXIC, 0.35) else other.main,
		accent = if double then TOXIC else other.accent,
		material = other.material,
		gloss = other.gloss,
		tint = if double then TOXIC else nil,
	}
	def.ultra = ultra
	def.strongBody = base.tier > other.tier
	return def
end

return Hybrids
