--!strict
-- The creature that a player carries around: a tool whose invisible handle is a small hitbox. So the
-- character stretches out its arm by itself, and every client draws the creature as it does all others.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local MutationLogic = require(ReplicatedStorage.Shared.Util.MutationLogic)
local Types = require(ReplicatedStorage.Shared.Types)

local HeldPet = {}

local tools: { [Player]: Tool } = {} -- wherever a client may have put them

local function build(creature: Types.OwnedCreature): Tool
	local def = Creatures.get(creature.creatureId)
	local size = def.size * Creatures.heldScale(def, MutationLogic.sizeInfo(creature.size).scale)

	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = size
	handle.Transparency = 1
	handle.CanCollide = false
	handle.CanQuery = false
	handle.CanTouch = false
	handle.CastShadow = false
	handle.Massless = true
	handle:SetAttribute("CreatureId", creature.creatureId)
	handle:SetAttribute("State", "Held")
	handle:SetAttribute("Trait", creature.trait)
	handle:SetAttribute("Ufo", creature.ufo or nil)
	handle:SetAttribute("SizeId", creature.size)
	handle:SetAttribute("Quality", creature.quality)
	handle:SetAttribute("Income", creature.income)
	CollectionService:AddTag(handle, Contract.TAG_CREATURE)

	local tool = Instance.new("Tool")
	tool.Name = Contract.HELD_NAME
	tool.CanBeDropped = false
	tool.ManualActivationOnly = true
	tool.ToolTip = def.name
	tool.Grip = CFrame.new(0, -size.Y / 2, size.Z * 0.15) -- it sits on the hand
	tool:SetAttribute("Uid", creature.uid)
	handle.Parent = tool
	return tool
end

-- Shows this creature in the hand, or none. `onStow` is called when the player puts it away.
function HeldPet.show(player: Player, creature: Types.OwnedCreature?, onStow: () -> ())
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local backpack = player:FindFirstChildOfClass("Backpack")
	local old = tools[player]
	if old then
		if creature and old.Parent == character and old:GetAttribute("Uid") == creature.uid then
			return
		end
		tools[player] = nil
		old:Destroy()
	end
	if not creature or not humanoid or not backpack or humanoid.Health <= 0 then
		return
	end
	local tool = build(creature)
	tools[player] = tool
	tool.Parent = backpack
	humanoid:EquipTool(tool)
	tool.Unequipped:Once(onStow)
end

Players.PlayerRemoving:Connect(function(player)
	local tool = tools[player]
	if tool then
		tools[player] = nil
		tool:Destroy()
	end
end)

return HeldPet
