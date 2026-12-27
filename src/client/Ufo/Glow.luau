--!strict
-- How green the universe is during the UFO event: 0 not at all, 1 fully.

local Workspace = game:GetService("Workspace")

local ClientState = require(script.Parent.Parent.ClientState)

local FADE_IN, FADE_OUT = 6, 5 -- seconds

local Glow = {}

function Glow.amount(): number
	local started, left = ClientState.ufoEvent()
	-- The fusion show has a stage and colours of its own.
	if not started or Workspace:FindFirstChild("FusionShow") then
		return 0
	end
	local elapsed = Workspace:GetServerTimeNow() - started
	local share = math.clamp(math.min(elapsed / FADE_IN, left / FADE_OUT), 0, 1)
	-- In steps, so that nobody has to repaint for an invisible difference.
	return math.round(share * share * (3 - 2 * share) * 100) / 100
end

return Glow
