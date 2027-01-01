--!strict
-- The way up through the rarities, which every fusion show tells in its own way: first those that every
-- planet has, then the one that is only found where the creature comes from. Also the big number that
-- climbs along with it.

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Config = require(Shared.Config)
local Creatures = require(Shared.Creatures)
local Hybrids = require(Shared.Hybrids)
local MutationLogic = require(Shared.Util.MutationLogic)

local Kit = require(script.Parent.Kit)
local Title = require(script.Parent.Title)
local Ui = require(script.Parent.Parent.Ui)

export type Counter = {
	climb: (rung: number, seconds: number) -> (), -- races through this rarity
	land: (color: Color3) -> (), -- the number stands
	step: () -> (),
	close: () -> (),
}

local WHITE = Kit.WHITE
local CENTER = Enum.TextXAlignment.Center

local Ladder = {}

-- Rarities on the way to this one.
function Ladder.rungs(tier: number): { number }
	local rungs: { number } = {}
	for step = 1, math.min(tier, Hybrids.COMMON_TIERS) do
		rungs[step] = step
	end
	if tier > Hybrids.COMMON_TIERS then
		table.insert(rungs, tier)
	end
	return rungs
end

-- What the number passes at the end of a rarity, as exact as the result.
function Ladder.goal(tier: number?): number
	return if tier then MutationLogic.exact(Config.SHOW_ODDS[tier], `rung {tier}`) else 1
end

-- The number and the name of the rarity at the top of the screen. `target`: the N of "1 in N".
function Ladder.counter(stage: Kit.Stage, tier: number, target: number): Counter
	local rungs = Ladder.rungs(tier)
	local holder = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Name = Title.NAME, -- goes away with everything else when the scenes are skipped
		Position = UDim2.fromScale(0.5, 0.2),
		Size = UDim2.fromScale(0.8, 0.2),
		ZIndex = 5,
		Parent = stage.root,
	})
	local scale: UIScale = Ui.new("UIScale", { Parent = holder })
	local function line(y: number, height: number, size: number): TextLabel
		return Ui.tileLabel("", size, {
			Position = UDim2.fromScale(0, y),
			Size = UDim2.fromScale(1, height),
			TextXAlignment = CENTER,
			ZIndex = 5,
			Parent = holder,
		})
	end
	local name, number = line(0, 0.34, 40), line(0.34, 0.66, 92)
	local from, to, long, kickedAt = 1, 1, 1, os.clock()
	local landed = false
	local function paint(color: Color3)
		name.TextColor3 = color:Lerp(WHITE, 0.15)
		number.TextColor3 = color:Lerp(WHITE, 0.4)
		kickedAt = os.clock()
	end
	holder.Visible = false
	return {
		climb = function(rung, seconds)
			holder.Visible = true
			from = Ladder.goal(rungs[rung - 1])
			to = if rung == #rungs then target else Ladder.goal(rungs[rung])
			long = seconds
			name.Text = Creatures.RARITY_NAMES[rungs[rung]]:upper()
			paint(Creatures.RARITY_COLORS[rungs[rung]])
		end,
		land = function(color)
			landed = true
			paint(color)
		end,
		step = function()
			local since = os.clock() - kickedAt
			local share = if landed then 1 else math.clamp(since / long, 0, 1)
			number.Text =
				`1 zu {Ui.dots(if landed then target else Title.between(from, to, share))}`
			scale.Scale = (if landed then 1.25 else 1) * (1 + 0.4 * math.exp(-9 * since))
			holder.Rotation = math.sin(since * 21) * 3 * math.exp(-5 * since)
		end,
		close = function()
			holder:Destroy()
		end,
	}
end

return Ladder
