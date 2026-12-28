--!strict
-- The gun trader in the middle of the station, and the teleport to him and back.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Net = require(ReplicatedStorage.Shared.Net)
local PlayerState = require(script.Parent.PlayerState)
local Plots = require(script.Parent.Plots)
local Training = require(script.Parent.Training)
local World = require(script.Parent.World)

local Shop = {}

local function aliveRoot(player: Player): (Model?, BasePart?)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if character and humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
		return character, root
	end
	return nil, nil
end

local function onSelectGun(player: Player, id: unknown)
	local profile = PlayerState.get(player)
	local gun = if typeof(id) == "string" then Guns.find(id) else nil
	local _, root = aliveRoot(player)
	if not profile or not gun or not root or profile.location ~= "Lab" then
		return
	end
	if (root.Position - World.shop.trader).Magnitude > Config.SHOP_RANGE then
		PlayerState.notify(player, "Geh näher an den Händler heran.", "Bad")
		return
	end
	if not table.find(profile.guns, gun.id) then
		if not Guns.isOpen(gun.id, profile.knownGun) then
			PlayerState.notify(player, "Kauf zuerst die Waffe davor.", "Bad")
			return
		end
		if profile.money < gun.cost then
			PlayerState.notify(player, "Dafür reicht dein Geld noch nicht.", "Bad")
			return
		end
		profile.money -= gun.cost
		table.insert(profile.guns, gun.id)
		profile.knownGun = math.max(profile.knownGun, Guns.indexOf(gun.id))
		PlayerState.notify(player, `{gun.name} gekauft! Viel Erfolg bei der Jagd.`, "Good")
	end
	profile.gun = gun.id
	PlayerState.push(player)
end

local function onTeleport(player: Player, target: unknown)
	local profile = PlayerState.get(player)
	local lab = Plots.labOf(player)
	if not profile or not lab or profile.location ~= "Lab" or profile.atComputer then
		return
	end
	if target ~= "Shop" and target ~= "Lab" then
		return
	end
	Training.stop(player)
	local character = aliveRoot(player)
	if character then
		local destination = if target == "Shop"
			then World.shop.arrival
			else lab.spawn.CFrame
				* CFrame.new(0, 4, 0)
				* CFrame.Angles(0, math.pi, 0) -- into the lab
		character:PivotTo(destination)
		task.spawn(function()
			pcall(function()
				player:RequestStreamAroundAsync(destination.Position)
			end)
		end)
	end
end

function Shop.start()
	Net.handle("SelectGun", 4, 4, onSelectGun)
	Net.handle("Teleport", 1, 2, onTeleport)
end

return Shop
