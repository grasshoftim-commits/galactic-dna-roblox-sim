--!strict
-- Moves creatures between enclosure and inventory, sells them and DNA at the stand and sets them
-- free.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local Creatures = require(ReplicatedStorage.Shared.Creatures)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Stock = require(ReplicatedStorage.Shared.Util.Stock)
local Types = require(ReplicatedStorage.Shared.Types)
local World = require(script.Parent.World)

local Inventory = {}

local function find(list: { { uid: string } }, uid: unknown): number?
	for index, item in list do
		if item.uid == uid then
			return index
		end
	end
	return nil
end

local function changed(player: Player, profile: PlayerState.Profile)
	profile.storageChanged = true
	Plots.refresh(player)
	PlayerState.push(player)
end

-- From the inventory into the enclosure. If that is full, its weakest creature makes room.
local function onEquip(player: Player, uid: unknown)
	local profile = PlayerState.get(player)
	local index = if profile then find(profile.storage, uid) else nil
	if not profile or not index then
		return
	end
	local creature = table.remove(profile.storage, index) :: Types.OwnedCreature
	if #profile.creatures >= Balance.penCapacity(profile.labLevel) then
		local weakest = Stock.weakest(profile.creatures) :: number
		local out = table.remove(profile.creatures, weakest) :: Types.OwnedCreature
		table.insert(profile.storage, out)
		local name = Creatures.get(out.creatureId).name
		PlayerState.notify(player, `Getauscht! {name} ist jetzt im Inventar.`, "Info")
	end
	table.insert(profile.creatures, creature)
	changed(player, profile)
end

local function onStore(player: Player, uid: unknown)
	local profile = PlayerState.get(player)
	local index = if profile then find(profile.creatures, uid) else nil
	if not profile or not index then
		return
	end
	if #profile.storage >= Config.STORAGE_CAPACITY then
		PlayerState.notify(player, "Dein Inventar ist voll. Verkaufe zuerst Kreaturen!", "Bad")
		return
	end
	table.insert(profile.storage, table.remove(profile.creatures, index) :: Types.OwnedCreature)
	changed(player, profile)
end

local function onEquipBest(player: Player)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	local capacity = Balance.penCapacity(profile.labLevel)
	if not Stock.canImprove(profile.creatures, profile.storage, capacity) then
		PlayerState.notify(player, "Deine besten Kreaturen sind schon im Gehege!", "Info")
		return
	end
	profile.creatures, profile.storage = Stock.arrange(profile.creatures, profile.storage, capacity)
	changed(player, profile)
	PlayerState.notify(player, "Deine besten Kreaturen sind jetzt im Gehege!", "Good")
end

local function isAtStand(player: Player): boolean
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	return humanoid ~= nil
		and humanoid.Health > 0
		and root ~= nil
		and root:IsA("BasePart")
		and (root.Position - World.sellStand).Magnitude <= Config.SELL_RANGE
end

-- `uids` is what the player saw and chose, so nothing else is ever sold. Takes these things out of
-- `list` and pays for them.
local function sell<T>(
	player: Player,
	profile: PlayerState.Profile,
	list: { T & { uid: string } },
	uids: { [unknown]: unknown },
	priceOf: (item: T, factor: number) -> number,
	one: string,
	many: string
)
	if not isAtStand(player) then
		PlayerState.notify(player, "Geh näher an den Verkaufsstand heran.", "Bad")
		return
	end
	local factor = PlayerState.factorOf(profile)
	local count, total = 0, 0
	for slot = 1, #list do
		local uid = uids[slot]
		if typeof(uid) ~= "string" then
			break
		end
		local index = find(list, uid)
		if index then
			total += priceOf(table.remove(list, index) :: any, factor)
			count += 1
		end
	end
	if count == 0 then
		return
	end
	profile.money += total
	changed(player, profile)
	local what = if count == 1 then `1 {one}` else `{count} {many}`
	local money = string.gsub(Balance.formatMoney(total), "%.", ",")
	PlayerState.notify(player, `{what} verkauft: +{money} $`, "Good")
end

-- Only creatures of the inventory count; those in the enclosure are safe.
local function onSell(player: Player, uids: unknown)
	local profile = PlayerState.get(player)
	if profile and typeof(uids) == "table" and profile.location == "Lab" then
		sell(player, profile, profile.storage, uids :: any, Stock.price, "Kreatur", "Kreaturen")
	end
end

-- Only DNA from the shelf; samples in the fusion machine are already gone from it.
local function onSellDna(player: Player, uids: unknown)
	local profile = PlayerState.get(player)
	if profile and typeof(uids) == "table" and profile.location == "Lab" then
		sell(player, profile, profile.dna, uids :: any, Stock.dnaPrice, "DNA-Probe", "DNA-Proben")
	end
end

local function onRelease(player: Player, uid: unknown)
	local profile = PlayerState.get(player)
	if not profile then
		return
	end
	for _, list in { profile.creatures, profile.storage } do
		local index = find(list, uid)
		if index then
			table.remove(list, index)
			changed(player, profile)
			return
		end
	end
end

function Inventory.start()
	Net.handle("EquipCreature", 4, 8, onEquip)
	Net.handle("StoreCreature", 4, 8, onStore)
	Net.handle("EquipBest", 2, 3, onEquipBest)
	Net.handle("SellCreatures", 2, 3, onSell)
	Net.handle("SellDna", 2, 3, onSellDna)
	Net.handle("ReleaseCreature", 3, 6, onRelease)
end

return Inventory
