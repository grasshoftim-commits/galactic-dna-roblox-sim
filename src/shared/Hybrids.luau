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
	face: { BodyPart }?, -- head to give away
}

local V = Vector3.new
local ORIGIN = Vector3.zero
-- Parts that several creatures give away.
local SPIKES, FLAME = "Mesh:crest_spikes", "Mesh:crest_flame"
local BOLT, HORN = "Mesh:crest_bolt", "Mesh:crest_horn"
local TIPPED = CFrame.Angles(math.rad(65), 0, 0) -- points backwards
local DIAMOND = CFrame.Angles(math.rad(45), 0, math.rad(35)) -- a cube standing on its corner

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
		isHead = namedHead,
		neck = V(0, 0.3, -2),
		headSize = 2.9,
		back = CFrame.new(0, 2, 0.7),
		side = V(-1.9, 0.6, 0.5),
		tail = V(0, 0.3, 2.4),
		scale = 0.8,
		headAt = V(0, 0.2, -1.85),
		headFrom = 3.1,
		onBack = { { SPIKES, V(2.9, 3, 3.4), V(0, 0.8, 0), "skin" } },
		onSide = { { SPIKES, V(1.9, 2.2, 2.2), V(-0.6, 0.2, 0), "skin", 70 } },
		asTail = {
			{ SPIKES, V(1.8, 2.4, 1.8), V(0, 0.2, 0.8), "skin", TIPPED, "tail", ORIGIN },
		},
	},
	volcano_turtle = {
		first = "Panzer",
		last = "kröte",
		isHead = namedHead,
		neck = V(0, 0, -3),
		headSize = 3,
		back = CFrame.new(0, 2.9, 1.1),
		side = V(-2.7, 0.4, 1.1),
		tail = V(0, -0.4, 4),
		scale = 1.05,
		headAt = V(0, -0.19, -2.87),
		headFrom = 3.5,
		onBack = { { "Mesh:turtle_body", V(3.7, 3, 3.9), V(0, 0.8, 0), "skin" } },
		onSide = { { "Mesh:turtle_body", V(2, 1.7, 2), V(-0.4, 0.2, 0), "skin", 70 } },
		asTail = {
			{
				"Mesh:turtle_body",
				V(1.8, 1.9, 1.8),
				V(0, 0.1, 0.7),
				"skin",
				TIPPED,
				"tail",
				ORIGIN,
			},
		},
	},
	ember_scorpion = {
		first = "Glut",
		last = "skorpion",
		-- Its face is part of the body, so a new head sits on top of it.
		isHead = function()
			return false
		end,
		-- The body reaches far back into the neck of the other one.
		face = {
			{ "Mesh:scorpion_body", V(3.253, 2.511, 3.4), V(0, 0, 0.6), "skin", 0, "head" },
			{ "Mesh:scorpion_eyes", V(2.525, 0.928, 0.322), V(0, 0.18, -1.03), "skin", 0, "head" },
		},
		neck = V(0, 2.3, -1.9),
		headSize = 2.6,
		back = CFrame.new(0, 1.4, 0.3),
		side = V(-1.6, 0.4, 0.3),
		tail = V(0, 0.5, 2.8),
		scale = 0.9,
		headAt = ORIGIN,
		headFrom = 3.1,
		onBack = { { SPIKES, V(2.4, 2.6, 2.6), V(0, 0.7, 0), "skin" } },
		onSide = {
			{
				"Mesh:scorpion_claw_l",
				V(2.4, 2.8, 3),
				V(-1.3, -0.4, -1.5),
				"skin",
				0,
				"clawL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:scorpion_tail", V(1.8, 4.2, 5.2), V(0, 1.7, -0.9), "skin", 0, "sting", ORIGIN },
		},
	},
	inferno_shark = {
		first = "Inferno",
		last = "hai",
		isHead = namedHead,
		neck = V(0, 0.4, -3),
		headSize = 4.4,
		back = CFrame.new(0, 2.8, 0.4),
		side = V(-2.4, 0.4, 0.8),
		tail = V(0, 0.5, 3.4),
		scale = 1.1,
		headAt = V(0, 0.46, -2.81),
		headFrom = 4.8,
		-- A fin of the side, standing upright.
		onBack = { { "Mesh:shark_fin_l", V(3.6, 1.6, 2.6), V(0, 1.3, 0), "skin", -90 } },
		onSide = {
			{ "Mesh:shark_fin_l", V(3.5, 2, 1.8), V(-1.5, -0.6, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{ "Mesh:shark_tail", V(4, 3.4, 0.9), V(0, 0.2, 0.5), "skin", 0, "tail", ORIGIN },
		},
	},
	comet_lion = {
		first = "Kometen",
		last = "löwe",
		isHead = namedHead,
		neck = V(0, 0.6, -2.7),
		headSize = 4.4,
		back = CFrame.new(0, 0.1, 1.2),
		side = V(-1.4, -0.7, 0.4),
		tail = V(0, -0.7, 3.3),
		scale = 0.95,
		headAt = V(0, 0.6, -2.75),
		headFrom = 5.4, -- with the mane
		onBack = { { FLAME, V(2.8, 3.4, 3.4), V(0, 0.9, 0), "skin" } },
		onSide = { { FLAME, V(1.9, 2.8, 1.9), V(-0.9, 0.5, 0), "skin", 60 } },
		asTail = {
			{ "Mesh:lion_tail", V(5.6, 3, 1.7), V(0, 1.1, 0.5), "skin", 0, "tail", ORIGIN },
		},
	},
	volcano_dragon = {
		first = "Vulkan",
		last = "lindwurm",
		isHead = namedHead,
		neck = V(0, 3.1, -5.1),
		headSize = 5,
		back = CFrame.new(0, 1.7, 2),
		side = V(-2, 0.9, -0.8),
		tail = V(0, -1, 3.6),
		scale = 1.5,
		headAt = V(0, 3.1, -5.2),
		headFrom = 6, -- with the horns
		onBack = { { SPIKES, V(2.2, 2.6, 3.8), V(0, 0.7, 0), "skin" } },
		onSide = {
			{
				"Mesh:dragon_wing_l",
				V(4.6, 4.6, 3.8),
				V(-1.9, 1.9, 0),
				"skin",
				0,
				"wingL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:dragon_tail", V(4.7, 2.3, 3.3), V(0, 0, 1.2), "skin", 0, "tail", ORIGIN },
		},
	},
	spark_mouse = {
		first = "Funken",
		last = "maus",
		isHead = namedHead,
		neck = V(0, 0.4, -1.4),
		headSize = 2.6,
		back = CFrame.new(0, 0.3, 0.6),
		side = V(-0.8, -0.3, 0.4),
		tail = V(0, -0.1, 1.2),
		scale = 0.65,
		headAt = V(0, 0.4, -1.33),
		headFrom = 3.3, -- the ears stick out
		onBack = { { BOLT, V(2.2, 3.6, 0.9), V(0, 1.4, 0), "skin" } },
		onSide = { { BOLT, V(1.7, 2.8, 0.8), V(-1, 0.8, 0), "skin", 50 } },
		asTail = {
			{ "Mesh:mouse_tail", V(2.2, 4, 2.7), V(-0.8, 1.6, 0.3), "skin", 0, "tail", ORIGIN },
		},
	},
	shock_eel = {
		first = "Zitter",
		last = "aal",
		isHead = namedHead,
		neck = V(0, 0.2, -3.1),
		headSize = 3.5,
		back = CFrame.new(0, 1.8, -0.4),
		side = V(-1.4, 0.3, -0.6),
		tail = V(0, 0.8, 3.6),
		scale = 0.9,
		headAt = V(0, 0.18, -3.29),
		headFrom = 3.8,
		-- Pointed crystals, like the ones it has itself.
		onBack = {
			{ "Block", V(1.3, 1.3, 1.3), V(0, 0.3, -1.6), "ice", DIAMOND },
			{ "Block", V(1.6, 1.6, 1.6), V(0, 0.5, 0), "ice", DIAMOND },
			{ "Block", V(1.1, 1.1, 1.1), V(0, 0.2, 1.5), "ice", DIAMOND },
		},
		onSide = {
			{ "Mesh:eel_fin_l", V(2.4, 2.8, 0.7), V(-1.1, 0.3, 0), "skin", 0, "wingL", ORIGIN },
		},
		asTail = {
			{ "Mesh:eel_tail", V(4.6, 2.2, 0.5), V(0, 0.8, 0.4), "skin", 0, "tail", ORIGIN },
		},
	},
	thunder_ram = {
		first = "Donner",
		last = "widder",
		isHead = namedHead,
		neck = V(0, 1.2, -2.6),
		headSize = 4,
		back = CFrame.new(0, 3.8, 0.8),
		side = V(-1.9, 1, 0.4),
		tail = V(0, 0.4, 3.5),
		scale = 1,
		headAt = V(0, 1.2, -2.58),
		headFrom = 5, -- the horns stick out
		-- Blocks of white wool.
		onBack = {
			{ "Block", V(2.6, 1.3, 3.6), V(0, 0.2, 0), "wool" },
			{ "Block", V(3.1, 0.9, 2.4), V(0, 0.1, 0), "wool" },
			{ "Block", V(1.7, 0.8, 2.2), V(0, 1.1, 0), "wool" },
		},
		-- Curled horns on the shoulders.
		onSide = {
			{ HORN, V(2.6, 2.7, 1.1), V(-0.6, 0.4, 0), "skin", CFrame.Angles(0, math.pi / 2, 0) },
		},
		asTail = {
			{ BOLT, V(1.5, 3, 0.8), V(0, 0.5, 1.2), "skin", TIPPED, "tail", ORIGIN },
		},
	},
	tesla_colossus = {
		first = "Tesla",
		last = "koloss",
		isHead = namedHead,
		neck = V(0, 3.5, 0),
		headSize = 3.4,
		back = CFrame.new(0, 1.4, 2.2) * CFrame.Angles(math.rad(50), 0, 0),
		side = V(-2.4, 1.9, 0.1),
		tail = V(0, -1.2, 2.2),
		scale = 1.1,
		headAt = V(0, 3.6, 0.1),
		headFrom = 3.6,
		-- Two towers with glowing tips.
		onBack = {
			{ "Block", V(0.9, 2, 0.9), V(-0.9, 0.7, 0), "steel" },
			{ "Block", V(0.9, 2, 0.9), V(0.9, 0.7, 0), "steel" },
			{ "Block", V(0.7, 0.7, 0.7), V(-0.9, 2, 0), "accent" },
			{ "Block", V(0.7, 0.7, 0.7), V(0.9, 2, 0), "accent" },
		},
		-- An extra pair of arms.
		onSide = {
			{
				"Mesh:colossus_arm_l",
				V(2.2, 4.8, 2.5),
				V(-1.1, -0.9, 0),
				"skin",
				CFrame.Angles(0, math.pi, 0),
				"strideA",
				ORIGIN,
			},
		},
		-- Exhaust of a rocket.
		asTail = {
			{ "Block", V(1.4, 1.4, 1.8), V(0, 0, 0.7), "steel", 0, "tail", ORIGIN },
			{ "Block", V(1, 1, 0.6), V(0, 0, 1.8), "accent", 0, "tail", ORIGIN },
		},
	},
	storm_dragon = {
		first = "Gewitter",
		last = "drache",
		isHead = namedHead,
		neck = V(0, 2.9, -4.5),
		headSize = 3.8,
		back = CFrame.new(0, 1.6, 0.6),
		side = V(-1.5, 1.1, -1.2),
		tail = V(0, 0.2, 2.4),
		scale = 1.1,
		headAt = V(0, 2.9, -4.57),
		headFrom = 4.2,
		onBack = {
			{ "Block", V(1.4, 1.4, 1.4), V(0, 0.4, -1.3), "ice", DIAMOND },
			{ "Block", V(1.8, 1.8, 1.8), V(0, 0.6, 0.2), "ice", DIAMOND },
			{ "Block", V(1.3, 1.3, 1.3), V(0, 0.3, 1.8), "ice", DIAMOND },
		},
		onSide = {
			{
				"Mesh:storm_wing_l",
				V(4.6, 4.4, 2),
				V(-1.9, 1.7, -0.6),
				"skin",
				0,
				"wingL",
				ORIGIN,
			},
		},
		asTail = {
			{ "Mesh:storm_tail", V(5, 2.7, 3), V(0, 0.3, 1.2), "skin", 0, "tail", ORIGIN },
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
