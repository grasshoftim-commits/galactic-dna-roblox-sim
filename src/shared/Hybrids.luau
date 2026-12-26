--!strict
-- Mixes two creatures: one gives the body, the other its head and its typical extras (shell,
-- flame tail, rocks, wings). The parts of the second one keep their own colours.

local Body = require(script.Parent.Body)
local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart
type CreatureDef = Types.CreatureDef

type Graft = {
	first: string, -- half of the name when this creature gives the head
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
	head: { BodyPart }?, -- nil: the parts of the body that isHead finds
	headAt: Vector3, -- their middle
	headFrom: number, -- their size
	onBack: { BodyPart }, -- seen from `back`
	onSide: { BodyPart }, -- left one, seen from `side`
	asTail: { BodyPart }, -- seen from `tail`
}

local V = Vector3.new
local ORIGIN = Vector3.zero

local ULTRA_TIER = 8
local ORBIT_PIECES = 12

local Hybrids = {}

Hybrids.ULTRA_TIER = ULTRA_TIER

local function namedHead(part: BodyPart): boolean
	return part[6] == "head"
end

local GRAFTS: { [string]: Graft } = {
	ember_beetle = {
		first = "Glut",
		last = "käfer",
		isHead = namedHead,
		neck = V(0, 0.5, -3.3),
		headSize = 2.9,
		back = CFrame.new(0, 1.7, 0.7),
		side = V(-1.9, 1.3, 0.2),
		tail = V(0, 0.2, 3.1),
		scale = 1,
		headAt = V(0, 0.1, -3.2),
		headFrom = 2.3,
		-- Shell with glowing dots.
		onBack = Body.build({
			{ "Block", V(0.25, 0.5, 4), V(0, 0.75, 0.2), "accent" },
		}, {
			{ "Sphere", V(2.4, 2, 4.4), V(-1, 0, 0.2), "main", 12 },
			{ "Sphere", V(0.8, 0.45, 0.8), V(-1.15, 0.95, -0.7), "accent", 20 },
			{ "Sphere", V(0.7, 0.45, 0.7), V(-1.3, 0.85, 0.6), "accent", 25 },
			{ "Sphere", V(0.55, 0.4, 0.55), V(-0.95, 0.8, 1.6), "accent", 15 },
		}),
		onSide = {},
		asTail = {},
	},
	ash_hopper = {
		first = "Asche",
		last = "hopser",
		-- The face sits right on the round body.
		isHead = function(part)
			local offset = part[3] :: Vector3
			return part[6] == "ear" or offset.Y > 1 or (offset.Z < -1.5 and offset.Y > -0.6)
		end,
		neck = V(0, 1.8, -0.9),
		headSize = 2.9,
		back = CFrame.new(0, 1.1, 0.9) * CFrame.Angles(math.rad(25), 0, 0),
		side = V(-1.7, 0.2, 0.4),
		tail = V(0, -0.6, 1.9),
		scale = 0.8,
		head = Body.build({
			{ "Sphere", V(2.4, 2.2, 2.3), V(0, 0, 0), "main", 0, "head" },
			{ "Sphere", V(1.3, 0.9, 0.8), V(0, -0.45, -0.95), "dark", 0, "head" },
			{ "Sphere", V(0.4, 0.3, 0.3), V(0, -0.15, -1.35), "accent", 0, "head" },
		}, {
			{ "Sphere", V(0.6, 0.7, 0.4), V(-0.6, 0.3, -1), "accent", 0, "head" },
			{ "Sphere", V(0.8, 3, 0.5), V(-0.65, 2.1, 0.2), "main", 10, "head" },
			{ "Sphere", V(0.42, 2.3, 0.3), V(-0.67, 2.15, 0), "accent", 10, "head" },
		}),
		headAt = ORIGIN,
		headFrom = 2.4,
		-- Tufts of fur and a glowing pompom.
		onBack = Body.build({
			{ "Sphere", V(1.6, 1.2, 1.6), V(0, 0.2, -0.6), "main" },
			{ "Sphere", V(1.3, 1, 1.3), V(0, 0.25, 0.7), "accent" },
		}, {
			{ "Sphere", V(1.2, 1, 1.4), V(-0.9, 0, 0.2), "main" },
		}),
		onSide = {},
		asTail = {
			{ "Sphere", V(1.9, 1.9, 1.9), V(0, 0.3, 0.8), "accent", 0, "tail", ORIGIN },
			{ "Sphere", V(1.3, 1.3, 1.3), V(0, 0.9, 1.4), "main", 0, "tail", ORIGIN },
		},
	},
	lava_wolf = {
		first = "Lava",
		last = "wolf",
		isHead = namedHead,
		neck = V(0, 2, -3.7),
		headSize = 2.9,
		back = CFrame.new(0, 1.8, 0.2),
		side = V(-1.3, 1.3, -0.5),
		tail = V(0, 1, 3.5),
		scale = 0.8,
		headAt = V(0, 1.8, -3.7),
		headFrom = 2.6,
		-- Burning spikes and a flame tail.
		onBack = {
			{ "Wedge", V(0.6, 1.9, 1.4), V(0, 0.7, -1.7), "accent" },
			{ "Wedge", V(0.6, 1.7, 1.4), V(0, 0.65, -0.3), "accent" },
			{ "Wedge", V(0.5, 1.4, 1.3), V(0, 0.5, 1), "accent" },
			{ "Wedge", V(0.45, 1, 1.1), V(0, 0.3, 2.1), "accent" },
		},
		onSide = {},
		asTail = {
			{ "Sphere", V(1.2, 1.2, 2.6), V(0, 0.3, 1), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1, 1, 2.6), V(0, 0.8, 2.6), "accent", 0, "tail", ORIGIN },
		},
	},
	magma_golem = {
		first = "Magma",
		last = "golem",
		isHead = namedHead,
		neck = V(0, 4.9, -0.7),
		headSize = 3.6,
		back = CFrame.new(0, 2, 1.8) * CFrame.Angles(math.rad(90), 0, 0),
		side = V(-1.9, 3.2, 1.6),
		tail = V(0, -0.8, 1.6),
		scale = 1.15,
		headAt = V(0, 4.7, -0.6),
		headFrom = 2.7,
		-- Glowing crystals and boulders on the shoulders.
		onBack = Body.build({
			{ "Block", V(1.5, 1.1, 1.8), V(0, 0.2, 0.2), "main", 8 },
			{ "Wedge", V(0.9, 2, 1.1), V(0, 1.2, 0.1), "accent" },
		}, {
			{ "Block", V(0.6, 1.5, 0.6), V(-0.8, 0.7, -0.7), "accent", 22 },
			{ "Block", V(0.5, 1.2, 0.5), V(-0.8, 0.6, 1), "accent", 28 },
		}),
		onSide = {
			{ "Block", V(1.7, 1.5, 1.9), V(-0.5, 0.2, 0), "main", 16 },
			{ "Block", V(1.8, 0.3, 2), V(-0.5, 0, 0), "accent", 16 },
			{ "Wedge", V(0.6, 1, 1), V(-0.7, 1.3, 0.1), "accent", 14 },
		},
		asTail = {},
	},
	solar_phoenix = {
		first = "Sonnen",
		last = "phönix",
		isHead = namedHead,
		neck = V(0, 2.6, -2.7),
		headSize = 2.5,
		back = CFrame.new(0, 1.5, 0.4),
		side = V(-1, 1, 0.4),
		tail = V(0, 0, 2.2),
		scale = 0.7,
		headAt = V(0, 2.6, -2.7),
		headFrom = 1.9,
		-- Wings and tail feathers.
		onBack = {},
		onSide = {
			{ "Block", V(3, 0.5, 2), V(-1.4, 0.4, 0), "main", -20, "wingL", ORIGIN },
			{ "Block", V(2.4, 0.4, 1.7), V(-3.7, 1.4, 0), "main", -28, "wingL", ORIGIN },
			{ "Block", V(1.3, 0.2, 2.9), V(-1.6, 0.4, 1.9), "accent", -20, "wingL", ORIGIN },
			{ "Block", V(1.2, 0.2, 2.8), V(-3, 1, 1.8), "main", -24, "wingL", ORIGIN },
			{ "Block", V(1.1, 0.2, 2.6), V(-4.3, 1.7, 1.5), "accent", -28, "wingL", ORIGIN },
		},
		asTail = Body.build({
			{ "Sphere", V(0.8, 0.3, 4.6), V(0, 0.2, 2), "main", 0, "tail", ORIGIN },
			{ "Sphere", V(1.1, 0.4, 1.4), V(0, 0.2, 4.2), "accent", 0, "tail", ORIGIN },
		}, {
			{ "Sphere", V(0.6, 0.25, 3.8), V(-0.7, 0.1, 1.7), "accent", 0, "tail", ORIGIN },
		}),
	},
}

-- Two of a kind: the mutation shows in poisonous green.
local TOXIC = Color3.fromRGB(130, 255, 60)

function Hybrids.id(bodyId: string, headId: string, tier: number): string
	return `{bodyId}*{headId}*{tier}`
end

-- Ids of both parents and the tier, or nil for an ordinary creature.
function Hybrids.parse(id: string): (string?, string?, number?)
	local body, head, tier = id:match("^([%a_]+)%*([%a_]+)%*(%d+)$")
	return body, head, tonumber(tier)
end

function Hybrids.canMix(id: string): boolean
	return GRAFTS[id] ~= nil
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
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			frame * (((part[3] :: Vector3) - from) * scale),
			part[4] .. "2",
			frame.Rotation * CFrame.Angles(0, 0, math.rad(part[5] or 0)),
			part[6],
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

-- `income` belongs to the tier, everything else to the parents.
function Hybrids.build(
	base: CreatureDef,
	other: CreatureDef,
	tier: number,
	income: number
): CreatureDef
	local graft, gift = GRAFTS[base.id], GRAFTS[other.id]
	assert(graft and gift, `cannot mix {base.id} and {other.id}`)
	local double = base.id == other.id

	local replacesTail = not double and #gift.asTail > 0
	local body = select(base.body, function(part)
		return not graft.isHead(part) and not (replacesTail and part[6] == "tail")
	end)

	local head = gift.head or select(other.body, gift.isHead)
	local scale = graft.headSize / gift.headFrom
	local joint = graft.neck + V(0, -0.3, 0.45) * graft.headSize
	if double then
		-- Two heads and crystals growing out of the back.
		for _, side in { -1, 1 } do
			local at = graft.neck + V(side * graft.headSize * 0.5, 0, 0)
			local frame = CFrame.new(at) * CFrame.Angles(0, math.rad(-side * 16), 0)
			transplant(body, head, gift.headAt, frame, scale * 0.85, joint)
		end
		transplant(body, GRAFTS.magma_golem.onBack, ORIGIN, graft.back, graft.scale)
	else
		transplant(body, head, gift.headAt, CFrame.new(graft.neck), scale, joint)
		transplant(body, gift.onBack, ORIGIN, graft.back, graft.scale)
		local sides = Body.build({}, gift.onSide)
		for index, part in sides do
			-- Body.build returns left and right in turn.
			local at = if index % 2 == 1 then graft.side else graft.side * V(-1, 1, 1)
			transplant(body, { part }, ORIGIN, CFrame.new(at), graft.scale)
		end
		transplant(body, gift.asTail, ORIGIN, CFrame.new(graft.tail), graft.scale)
	end

	local ultra = tier == ULTRA_TIER
	if ultra then
		addRegalia(body, graft, base.size, joint)
	end

	local def = table.clone(base)
	local name = if double then `Doppel-{base.name}` else gift.first .. graft.last
	def.id = Hybrids.id(base.id, other.id, tier)
	def.name = if ultra then `ULTRA {name}` else name
	def.tier = tier
	def.income = income
	def.spawnWeight = 0
	def.body = body
	def.second = {
		main = if double then base.main:Lerp(TOXIC, 0.35) else other.main,
		accent = if double then TOXIC else other.accent,
		material = other.material,
	}
	def.ultra = ultra
	return def
end

return Hybrids
