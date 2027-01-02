--!strict
-- Carrying a creature in the hand, and giving it to another player who stands beside.

local Debris = game:GetService("Debris")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Index = require(script.Parent.Index)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Stock = require(ReplicatedStorage.Shared.Util.Stock)

local SPARK_SECONDS = 1.2
local PAUSE = 6 -- seconds between two presents for the same player, so that nobody gets flooded

local Presents = {}

local lastTry: { [Player]: { [Player]: number } } = {} -- giver, receiver, time

local function aliveRoot(player: Player): BasePart?
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return root
	end
	return nil
end

-- Takes a creature into the hand; without a uid it puts away the one that is there.
local function onHold(player: Player, uid: unknown)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	if uid == nil then
		profile.holding = nil
	elseif
		typeof(uid) == "string"
		and profile.location == "Lab"
		and not profile.atComputer
		and aliveRoot(player)
		and Stock.find(profile, uid)
	then
		profile.holding = uid
	else
		return
	end
	Plots.refresh(player)
	PlayerState.push(player)
end

local function celebrate(root: BasePart)
	local spot = Instance.new("Attachment")
	spot.Name = "PresentSparks"
	local sparks = Instance.new("ParticleEmitter")
	sparks.Texture = "rbxasset://textures/particles/sparkles_main.dds"
	sparks.Color = ColorSequence.new(Color3.fromRGB(255, 220, 70), Color3.fromRGB(255, 90, 190))
	sparks.LightEmission = 1
	sparks.Rate = 70
	sparks.Lifetime = NumberRange.new(0.6, 1.2)
	sparks.Speed = NumberRange.new(6, 12)
	sparks.SpreadAngle = Vector2.new(180, 180)
	sparks.Size = NumberSequence.new(0.9, 0)
	sparks.Parent = spot
	spot.Parent = root
	task.delay(SPARK_SECONDS, function()
		sparks.Enabled = false
	end)
	Debris:AddItem(spot, SPARK_SECONDS * 2)
end

-- Always the creature in the hand, so that both players have seen what it is.
local function onGive(player: Player, userId: unknown)
	local profile = PlayerState.get(player)
	local receiver = if typeof(userId) == "number" then Players:GetPlayerByUserId(userId) else nil
	local other = if receiver then PlayerState.get(receiver) else nil
	if not profile or not receiver or not other or receiver == player or not profile.holding then
		return
	end
	if profile.location ~= "Lab" or other.location ~= "Lab" then
		return
	end
	local from, to = aliveRoot(player), aliveRoot(receiver)
	if not from or not to then
		return
	end
	if (from.Position - to.Position).Magnitude > Config.GIVE_RANGE then
		PlayerState.notify(player, `Geh näher an {receiver.DisplayName} heran.`, "Bad")
		return
	end
	local tries = lastTry[player] or {}
	lastTry[player] = tries
	if os.clock() - (tries[receiver] or -PAUSE) < PAUSE then
		PlayerState.notify(player, "Warte kurz, bevor du wieder etwas verschenkst.", "Info")
		return
	end
	tries[receiver] = os.clock()
	if not Plots.hasRoom(other) then
		PlayerState.notify(player, `{receiver.DisplayName} hat keinen Platz mehr.`, "Bad")
		PlayerState.notify(
			receiver,
			`{player.DisplayName} will dir etwas schenken, aber bei dir ist alles voll!`,
			"Bad"
		)
		return
	end
	local creature = Stock.give(profile, other, profile.holding, PlayerState.newUid())
	if not creature then
		return
	end
	profile.holding = nil
	local name = Creatures.get(creature.creatureId).name
	Index.discover(receiver, creature.creatureId)
	for _, one in { player, receiver } do
		Plots.refresh(one)
		PlayerState.push(one)
	end
	celebrate(to)
	PlayerState.notify(player, `🎁 Du hast {receiver.DisplayName} {name} geschenkt!`, "Good")
	PlayerState.notify(receiver, `🎁 {player.DisplayName} schenkt dir {name}!`, "Good")
end

function Presents.start()
	Players.PlayerRemoving:Connect(function(player)
		lastTry[player] = nil
		for _, tries in lastTry do
			tries[player] = nil
		end
	end)
	Net.handle("HoldCreature", 3, 6, onHold)
	Net.handle("GiveCreature", 1, 2, onGive)
end

return Presents
