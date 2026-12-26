--!strict
-- Lava on the planet burns players: every second in it costs a fixed share of their health.
-- The time is counted continuously, so running through quickly hurts less than standing still.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Contract = require(ReplicatedStorage.Shared.Contract)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local PlayerState = require(script.Parent.PlayerState)

local TICK = 0.1
local FLAMES = "LavaFlames"

local Lava = {}

-- Everyone sees a burning player; the owner also gets a warning from the client.
local function showBurning(character: Model, root: BasePart, burning: boolean)
	if (character:GetAttribute(Contract.IN_LAVA) == true) == burning then
		return
	end
	character:SetAttribute(Contract.IN_LAVA, burning)
	local flames = root:FindFirstChild(FLAMES)
	if burning and not flames then
		local fire = Instance.new("Fire")
		fire.Name = FLAMES
		fire.Size = 6
		fire.Heat = 8
		fire.Parent = root
	elseif not burning and flames then
		flames:Destroy()
	end
end

local function update(player: Player, onPlanet: boolean, dt: number)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = humanoid and humanoid.RootPart
	if not character or not humanoid or not root then
		return
	end
	local feet = root.Position - Vector3.new(0, humanoid.HipHeight + root.Size.Y / 2, 0)
	local burning = onPlanet
		and humanoid.Health > 0
		and PlanetMap.touchesLava(feet - PlanetMap.ORIGIN)
	showBurning(character, root, burning)
	if burning then
		humanoid:TakeDamage(humanoid.MaxHealth * Config.LAVA_DAMAGE_SHARE * dt)
	end
end

function Lava.start()
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < TICK then
			return
		end
		local step = math.min(elapsed, 0.5)
		elapsed = 0
		for player, profile in PlayerState.all() do
			update(player, profile.location == "Planet" and profile.planet == "magma", step)
		end
	end)
end

return Lava
