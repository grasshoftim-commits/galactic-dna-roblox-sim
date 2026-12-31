--!strict
-- Ground that hurts: lava, freezing rivers, ponds full of piranhas and shadow energy. Every second
-- on it costs a fixed share of the health. The time is counted continuously, so running through
-- quickly hurts less than standing still.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Contract = require(ReplicatedStorage.Shared.Contract)
local GhostHour = require(ReplicatedStorage.Shared.Util.GhostHour)
local Hazards = require(ReplicatedStorage.Shared.Hazards)
local IceMap = require(ReplicatedStorage.Shared.Util.IceMap)
local JungleMap = require(ReplicatedStorage.Shared.Util.JungleMap)
local PlanetMap = require(ReplicatedStorage.Shared.Util.PlanetMap)
local Planets = require(ReplicatedStorage.Shared.Planets)
local PlayerState = require(script.Parent.PlayerState)
local ShadowMap = require(ReplicatedStorage.Shared.Util.ShadowMap)
local Victims = require(script.Parent.Parent.Victims)

local TICK = 0.1
local FLAMES = "LavaFlames"

-- Do these feet, as an offset from the planet, stand in it?
local TOUCHES: { [string]: (feet: Vector3) -> boolean } = {
	magma = PlanetMap.touchesLava,
	ice = IceMap.touchesRiver,
	jungle = JungleMap.touchesPond,
	shadow = ShadowMap.touchesFog,
	horror = function(feet)
		return GhostHour.hurts(feet, Workspace:GetServerTimeNow())
	end,
}

local Harm = {}

-- Everyone sees a burning player; the owner also gets a warning from the client.
local function show(player: Player, zone: string?)
	local character = player.Character
	if not character or character:GetAttribute(Contract.HARM) == zone then
		return
	end
	character:SetAttribute(Contract.HARM, zone)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	local flames = root:FindFirstChild(FLAMES)
	if zone == "magma" and not flames then
		local fire = Instance.new("Fire")
		fire.Name = FLAMES
		fire.Size = 6
		fire.Heat = 8
		fire.Parent = root
	elseif zone ~= "magma" and flames then
		flames:Destroy()
	end
end

local function update(player: Player, planetId: string?, dt: number)
	local victim = if planetId then Victims.of(player) else nil
	local planet, touches = Planets.find(planetId), if planetId then TOUCHES[planetId] else nil
	if not victim or not planet or not planetId or not touches then
		show(player, nil)
		return
	end
	local root = victim.root
	local feet = root.Position - Vector3.new(0, victim.humanoid.HipHeight + root.Size.Y / 2, 0)
	local hurts = touches(feet - planet.origin)
	show(player, if hurts then planetId else nil)
	if hurts then
		Victims.hurt(victim, Hazards.ZONES[planetId].damage * dt)
	end
end

function Harm.start()
	local elapsed = 0
	RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed < TICK then
			return
		end
		local step = math.min(elapsed, 0.5)
		elapsed = 0
		for player, profile in PlayerState.all() do
			update(player, if profile.location == "Planet" then profile.planet else nil, step)
		end
	end)
end

return Harm
