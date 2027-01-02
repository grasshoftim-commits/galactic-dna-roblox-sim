--!strict
-- The wheel of fortune before every fusion: it says how many times the luck counts. Pure rules, the
-- server rolls and the client only shows where the wheel stops.

local Shared = script.Parent.Parent
local Config = require(Shared.Config)
local MutationLogic = require(script.Parent.MutationLogic)

type Rng = () -> number
-- Angles in degrees, clockwise from the top of a wheel that has not turned yet.
export type Slice = { factor: number, color: Color3, from: number, to: number }

local LuckWheel = {}

local BEST = 1
for _, field in Config.WHEEL do
	BEST = math.max(BEST, field.factor)
end
LuckWheel.BEST = BEST

-- Every field is as large on the wheel as its chance. The large ones are cut into several slices that
-- lie apart, so that the rarest ones always have a neighbour that hurts.
local function buildSlices(): { Slice }
	local open: { { factor: number, color: Color3, size: number, left: number, all: number } } = {}
	local total = 0
	for _, field in Config.WHEEL do
		total += field.slices
		table.insert(open, {
			factor = field.factor,
			color = field.color,
			size = field.chance / field.slices * 360,
			left = field.slices,
			all = field.slices,
		})
	end
	local slices: { Slice } = {}
	local angle = 0
	local last = 0
	for _ = 1, total do
		-- Whoever has waited longest for a slice comes next, but never the same one twice in a row.
		local pick, most = 0, -1
		for index, field in open do
			local need = field.left / field.all + field.left * 0.01
			if field.left > 0 and index ~= last and need > most then
				pick, most = index, need
			end
		end
		if pick == 0 then
			pick = last
		end
		local field = open[pick]
		field.left -= 1
		last = pick
		table.insert(slices, {
			factor = field.factor,
			color = field.color,
			from = angle,
			to = angle + field.size,
		})
		angle += field.size
	end
	return slices
end
LuckWheel.SLICES = buildSlices()

-- `dry`: turns in a row that brought less than Config.WHEEL_GOOD. After too many of them the next one
-- is a good one for sure. `super`: this turn is super luck, a gift.
function LuckWheel.roll(rng: Rng, dry: number, super: boolean): number
	if super then
		return BEST
	end
	local roll = rng()
	local factor = Config.WHEEL[1].factor
	for _, field in Config.WHEEL do
		if roll < field.chance then
			factor = field.factor
			break
		end
		roll -= field.chance
	end
	if dry >= Config.WHEEL_PATIENCE then
		factor = math.max(factor, Config.WHEEL_COMFORT)
	end
	return factor
end

-- How many dry turns there are after this one.
function LuckWheel.dryAfter(dry: number, factor: number): number
	return if factor < Config.WHEEL_GOOD then dry + 1 else 0
end

-- The luck of a fusion when the wheel has multiplied everything.
function LuckWheel.apply(
	luck: number,
	bonus: MutationLogic.TraitBonus,
	factor: number
): (number, MutationLogic.TraitBonus)
	local traits: MutationLogic.TraitBonus = {}
	for _, trait in Config.TRAITS do
		traits[trait.id] = (1 + (bonus[trait.id] or 0)) * factor - 1
	end
	return (1 + luck) * factor - 1, traits
end

-- How long everybody can look at the factor; the greater the luck, the longer the party.
function LuckWheel.showSeconds(factor: number): number
	return Config.WHEEL_SHOW_SECONDS + 1.7 * math.min(factor / 10, 1)
end

-- Where the wheel stops for this factor: an angle inside one of its slices, not too close to an edge.
function LuckWheel.stopAt(factor: number, rng: Rng): number
	local fitting: { Slice } = {}
	for _, slice in LuckWheel.SLICES do
		if slice.factor == factor then
			table.insert(fitting, slice)
		end
	end
	local slice = fitting[math.min(1 + math.floor(rng() * #fitting), #fitting)]
	return slice.from + (slice.to - slice.from) * (0.15 + 0.7 * rng())
end

return LuckWheel
