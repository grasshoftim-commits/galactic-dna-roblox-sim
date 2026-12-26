--!strict
-- Round plaza in front of the middle of the station, with the gun trader and his stands.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local GunModel = require(ReplicatedStorage.Shared.GunModel)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Kit = require(script.Parent.Kit)

export type Shop = {
	trader: Vector3,
	arrival: CFrame, -- where the teleport puts a player, looking at the trader
}

local Plaza = {}

local RADIUS = 34
local RAIL_SEGMENTS = 40
local METAL = Enum.Material.Metal

-- `at` is the floor below the trader, who looks to the -Z side of it.
local function buildTrader(parent: Instance, at: CFrame): BasePart
	local model = Kit.taggedModel(parent, "Trader", Contract.TAG_TRADER)
	local skin = Color3.fromRGB(120, 205, 130)
	local coat = Color3.fromRGB(95, 55, 40)
	local shirt = Color3.fromRGB(45, 50, 75)
	local dark = Kit.DARK

	local root = Kit.part(model, Vector3.one, at * CFrame.new(0, 3, 0), dark)
	root.Name = "Root"
	root.Transparency = 1
	root.CanCollide = false
	model.PrimaryPart = root

	local function block(group: string, size: Vector3, offset: Vector3, color: Color3): Part
		local p = Kit.part(model, size, at * CFrame.new(offset), color)
		p:SetAttribute("Group", group)
		return p
	end
	local function round(group: string, size: Vector3, offset: Vector3, color: Color3): Part
		local p = Kit.ellipsoid(model, size, at * CFrame.new(offset), color)
		p:SetAttribute("Group", group)
		return p
	end
	local function glow(p: Part): Part
		p.Material = Enum.Material.Neon
		return p
	end

	-- Legs do not belong to a group: he stands still.
	for _, x in { -0.55, 0.55 } do
		Kit.part(model, Vector3.new(0.9, 1.9, 0.95), at * CFrame.new(x, 1.25, 0), shirt)
		Kit.part(model, Vector3.new(1, 0.6, 1.4), at * CFrame.new(x, 0.3, -0.2), dark)
	end

	block("Body", Vector3.new(2.2, 2.3, 1.2), Vector3.new(0, 3.3, 0), shirt)
	block("Body", Vector3.new(0.8, 2.9, 1.45), Vector3.new(-0.85, 3, 0), coat)
	block("Body", Vector3.new(0.8, 2.9, 1.45), Vector3.new(0.85, 3, 0), coat)
	block("Body", Vector3.new(2.5, 2.9, 0.3), Vector3.new(0, 3, 0.7), coat)
	block("Body", Vector3.new(2.5, 0.35, 1.5), Vector3.new(0, 2.2, 0), dark)
	glow(block("Body", Vector3.new(0.5, 0.4, 0.2), Vector3.new(0, 2.2, -0.8), Kit.GOLD))
	glow(block("Body", Vector3.new(0.3, 0.3, 0.1), Vector3.new(-0.85, 3.8, -0.75), Kit.CYAN))

	-- Head of a friendly alien with goggles, antennae and a wide hat.
	round("Head", Vector3.new(1.9, 1.8, 1.8), Vector3.new(0, 5.35, 0), skin)
	block("Head", Vector3.new(2, 0.6, 0.5), Vector3.new(0, 5.5, -0.65), dark)
	glow(round("Head", Vector3.new(0.6, 0.55, 0.3), Vector3.new(-0.42, 5.5, -0.9), Kit.CYAN))
	glow(round("Head", Vector3.new(0.6, 0.55, 0.3), Vector3.new(0.42, 5.5, -0.9), Kit.CYAN))
	block("Head", Vector3.new(0.7, 0.12, 0.1), Vector3.new(0, 4.92, -0.8), dark)
	block("Head", Vector3.new(2.9, 0.2, 2.9), Vector3.new(0, 6.1, 0), coat)
	block("Head", Vector3.new(1.7, 0.9, 1.7), Vector3.new(0, 6.6, 0), coat)
	block("Head", Vector3.new(1.75, 0.25, 1.75), Vector3.new(0, 6.3, 0), Kit.GOLD)
	for _, x in { -1.05, 1.05 } do
		block("Head", Vector3.new(0.12, 1, 0.12), Vector3.new(x, 6.7, 0), skin)
		glow(round("Head", Vector3.one * 0.4, Vector3.new(x, 7.3, 0), Kit.VIOLET))
	end

	for side, group in { [-1] = "ArmL", [1] = "ArmR" } do
		round(group, Vector3.new(1, 1, 1.1), Vector3.new(side * 1.55, 4.15, 0), coat)
		block(group, Vector3.new(0.75, 1.7, 0.85), Vector3.new(side * 1.6, 3.3, 0), coat)
		round(group, Vector3.new(0.8, 0.8, 0.8), Vector3.new(side * 1.6, 2.25, 0), skin)
	end

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Gewehre ansehen"
	prompt.ObjectText = "Zorp, der Waffenhändler"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Menu", "Shop")
	prompt.Parent = root
	return root
end

local function buildStand(parent: Instance, at: CFrame, index: number)
	local gun = Guns.LIST[index]
	local position = at.Position
	Kit.disc(parent, 2.2, 0.5, position + Vector3.new(0, 0.25, 0), Kit.METAL, METAL)
	Kit.disc(parent, 1.5, 2.2, position + Vector3.new(0, 1.4, 0), Kit.DARK, METAL)
	Kit.disc(parent, 1.8, 0.25, position + Vector3.new(0, 2.6, 0), gun.glow, Enum.Material.Neon)
	local glass = Kit.disc(
		parent,
		1.8,
		4,
		position + Vector3.new(0, 4.7, 0),
		Color3.fromRGB(190, 235, 255),
		Enum.Material.Glass
	)
	glass.Transparency = 0.85
	glass.CastShadow = false
	Kit.disc(parent, 1.8, 0.3, position + Vector3.new(0, 6.8, 0), Kit.METAL, METAL)

	local spinner = GunModel.build(gun)
	GunModel.anchor(spinner)
	spinner:PivotTo(CFrame.new(position + Vector3.new(0, 4.1, 0)))
	spinner.Parent = Kit.taggedModel(parent, `Display{index}`, Contract.TAG_SPINNER)

	local plate =
		Kit.part(parent, Vector3.new(4, 1.5, 0.2), at * CFrame.new(0, 1.5, -1.8), Kit.DARK, METAL)
	local price = if gun.cost == 0
		then "Startwaffe"
		else `{(string.gsub(Balance.formatMoney(gun.cost), "%.0", ""))} $`
	Kit.text(plate, `{gun.name}\n{price}`, gun.glow)
end

-- `centre` lies on floor level. The station is on the +Z side; railing segments that would stand
-- on it (z > openZ) are left out.
function Plaza.build(root: Instance, centre: Vector3, openZ: number): Shop
	local folder = Instance.new("Folder")
	folder.Name = "Plaza"
	folder.Parent = root
	local middle = CFrame.new(centre)

	Kit.disc(folder, RADIUS, 4, centre - Vector3.new(0, 2.02, 0), Kit.METAL, METAL)
	Kit.disc(folder, RADIUS - 3, 0.2, centre + Vector3.new(0, 0.02, 0), Kit.DARK, METAL)
	Kit.disc(folder, 18.4, 0.2, centre + Vector3.new(0, 0.05, 0), Kit.CYAN, Enum.Material.Neon)
	Kit.disc(folder, 18, 0.2, centre + Vector3.new(0, 0.08, 0), Kit.FLOOR)
	-- Glowing underside, so the plaza seems to hover.
	Kit.disc(folder, 20, 3, centre - Vector3.new(0, 5, 0), Kit.DARK, METAL)
	Kit.disc(folder, 14, 0.6, centre - Vector3.new(0, 6.6, 0), Kit.VIOLET, Enum.Material.Neon)

	local width = 2 * math.pi * RADIUS / RAIL_SEGMENTS + 0.4
	for i = 1, RAIL_SEGMENTS do
		local at = middle
			* CFrame.Angles(0, i / RAIL_SEGMENTS * math.pi * 2, 0)
			* CFrame.new(0, 0, -(RADIUS - 0.4))
		if at.Position.Z < openZ then
			Kit.part(folder, Vector3.new(0.4, 3, 0.4), at * CFrame.new(0, 1.5, 0), Kit.PANEL, METAL)
			Kit.neon(folder, Vector3.new(width, 0.25, 0.3), at * CFrame.new(0, 3, 0), Kit.CYAN)
			local wall =
				Kit.part(folder, Vector3.new(width, 60, 0.6), at * CFrame.new(0, 30, 0), Kit.PANEL)
			wall.Transparency = 1
			wall.CanQuery = false
		end
	end

	-- The trader looks towards the station (+Z), so his booth is turned around.
	local booth = middle * CFrame.new(0, 0.2, -14) * CFrame.Angles(0, math.pi, 0)
	local trader = buildTrader(folder, booth)
	Kit.part(folder, Vector3.new(12, 2.6, 1.6), booth * CFrame.new(0, 1.3, -3), Kit.METAL, METAL)
	Kit.part(folder, Vector3.new(12.6, 0.3, 2.2), booth * CFrame.new(0, 2.7, -3), Kit.PANEL)
	Kit.neon(folder, Vector3.new(12, 0.25, 0.2), booth * CFrame.new(0, 1.9, -3.85), Kit.GOLD)
	for _, side in { -1, 1 } do
		local pillar = booth * CFrame.new(side * 7, 5.5, 1)
		Kit.part(folder, Vector3.new(0.8, 11, 0.8), pillar, Kit.PANEL, METAL)
		Kit.neon(folder, Vector3.new(0.3, 9, 0.2), pillar * CFrame.new(0, 0, -0.5), Kit.CYAN)
		Kit.part(
			folder,
			Vector3.new(2.4, 1.8, 1.8),
			booth * CFrame.new(side * 4.5, 0.9, 2.5),
			Kit.DARK,
			METAL
		)
		Kit.neon(
			folder,
			Vector3.new(2, 0.2, 0.1),
			booth * CFrame.new(side * 4.5, 1.2, 1.58),
			Kit.GOLD
		)
	end
	-- Striped awning.
	for i = -4, 4 do
		Kit.part(
			folder,
			Vector3.new(1.8, 0.3, 8),
			booth * CFrame.new(i * 1.8, 10.8, -1) * CFrame.Angles(math.rad(-10), 0, 0),
			if i % 2 == 0 then Kit.VIOLET else Kit.PANEL
		)
	end
	local sign = Kit.part(
		folder,
		Vector3.new(16, 3, 0.5),
		booth * CFrame.new(0, 13.4, -2.5),
		Kit.DARK,
		METAL
	)
	Kit.text(sign, "WAFFENHÄNDLER", Kit.GOLD, true)
	Kit.light(sign, Kit.GOLD, 24, 0.4)

	-- Three guns on each side, all plates facing the middle of the plaza.
	local focus = centre + Vector3.new(0, 0, 6)
	for index in Guns.LIST do
		local side = if index <= 3 then -1 else 1
		local step = (index - 1) % 3
		local spot = centre + Vector3.new(side * (20 + step * 2.5), 0.1, -13 + step * 9.5)
		buildStand(folder, CFrame.lookAt(spot, Vector3.new(focus.X, spot.Y, focus.Z)), index)
	end

	return {
		trader = trader.Position,
		arrival = CFrame.new(centre + Vector3.new(0, 4, 0)),
	}
end

return Plaza
