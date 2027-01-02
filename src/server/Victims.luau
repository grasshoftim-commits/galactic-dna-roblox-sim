--!strict
-- Who is on a planet and can be hurt there. Used by all dangers.

local PlayerState = require(script.Parent.Systems.PlayerState)

export type Victim = { player: Player, humanoid: Humanoid, root: BasePart }

local Victims = {}

function Victims.of(player: Player): Victim?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if humanoid and root and humanoid.Health > 0 then
		return { player = player, humanoid = humanoid, root = root }
	end
	return nil
end

function Victims.on(planetId: string): { Victim }
	local list: { Victim } = {}
	for player, profile in PlayerState.all() do
		if profile.location == "Planet" and profile.planet == planetId then
			local victim = Victims.of(player)
			if victim then
				table.insert(list, victim)
			end
		end
	end
	return list
end

-- `share` of the full health.
function Victims.hurt(victim: Victim, share: number)
	victim.humanoid:TakeDamage(victim.humanoid.MaxHealth * share)
end

return Victims
