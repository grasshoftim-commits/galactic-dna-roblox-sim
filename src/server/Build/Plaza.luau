--!strict
-- The end of the avenue: round emblem, the gun trader in his shop and his stands.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local GunModel = require(ReplicatedStorage.Shared.GunModel)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Kit = require(script.Parent.Kit)
local ShopHouse = require(script.Parent.ShopHouse)
local ShopProps = require(script.Parent.ShopProps)
local ShopRoof = require(script.Parent.ShopRoof)
local Types = require(ReplicatedStorage.Shared.Types)

export type Shop = {
	trader: Vector3,
	arrival: CFrame, -- where the teleport puts a player, looking at the trader
}

local Plaza = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local ORANGE = Color3.fromRGB(255, 140, 40)
local STANDS = 6 -- there is room for three on each side

-- `at` is the floor below the trader, who looks to the -Z side of it.
local function buildTrader(parent: Instance, at: CFrame): BasePart
	local model = Kit.taggedModel(parent, "Trader", Contract.TAG_TRADER)
	local skin = Color3.fromRGB(235, 185, 140)
	local coat = Color3.fromRGB(28, 30, 40)
	local shirt = Color3.fromRGB(48, 52, 68)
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
		p.Color = Kit.neonColor(p.Color)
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

	-- Cool head with sunglasses and a cap.
	round("Head", Vector3.new(1.8, 1.8, 1.7), Vector3.new(0, 5.35, 0), skin)
	block("Head", Vector3.new(1.75, 0.45, 0.3), Vector3.new(0, 5.5, -0.8), dark)
	for _, x in { -0.45, 0.45 } do
		block("Head", Vector3.new(0.7, 0.5, 0.2), Vector3.new(x, 5.45, -0.92), Color3.new(0, 0, 0)).Reflectance =
			0.3
	end
	block("Head", Vector3.new(0.7, 0.1, 0.1), Vector3.new(0.05, 4.92, -0.78), dark)
	round("Head", Vector3.new(2, 1.5, 1.95), Vector3.new(0, 5.95, 0.05), coat)
	block("Head", Vector3.new(1.5, 0.15, 1.1), Vector3.new(0, 5.95, -1.2), coat)
	glow(block("Head", Vector3.new(0.6, 0.35, 0.1), Vector3.new(0, 6.25, -0.85), ORANGE))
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

local function buildStand(parent: Instance, at: CFrame, index: number, gun: Types.GunDef)
	local position = at.Position
	Kit.disc(parent, 2.7, 0.5, position + Vector3.new(0, 0.25, 0), Kit.METAL, METAL)
	Kit.disc(parent, 1.5, 2.2, position + Vector3.new(0, 1.4, 0), Kit.DARK, METAL)
	Kit.disc(parent, 2.45, 0.25, position + Vector3.new(0, 2.6, 0), gun.glow, Enum.Material.Neon)
	local glass = Kit.disc(
		parent,
		2.4,
		4,
		position + Vector3.new(0, 4.7, 0),
		Color3.fromRGB(190, 235, 255),
		Enum.Material.Glass
	)
	glass.Transparency = 0.85
	glass.CastShadow = false
	Kit.disc(parent, 2.45, 0.3, position + Vector3.new(0, 6.8, 0), Kit.METAL, METAL)

	local spinner = GunModel.build(gun)
	GunModel.anchor(spinner)
	-- Long guns are scaled down so that they can turn inside the glass, around their middle.
	local bounds, extent = spinner:GetBoundingBox()
	spinner.PrimaryPart = nil
	spinner.WorldPivot = CFrame.new(bounds.Position)
	spinner:ScaleTo(math.min(1.25, 4.4 / extent.Z))
	spinner:PivotTo(CFrame.new(position + Vector3.new(0, 4.7, 0)))
	ShopProps.exhibit(spinner, gun)
	spinner.Parent = Kit.taggedModel(parent, `Display{index}`, Contract.TAG_SPINNER)

	local plate =
		Kit.part(parent, Vector3.new(4, 1.5, 0.2), at * CFrame.new(0, 1.5, -1.8), Kit.DARK, METAL)
	local price = if gun.cost == 0
		then "Startwaffe"
		else `{(string.gsub(Balance.formatMoney(gun.cost), "%.0", ""))} $`
	Kit.text(plate, `{gun.name}\n{price}`, gun.glow)
	ShopProps.exhibit(plate, gun)
end

-- `count` guns, evenly spread from the cheapest to the most expensive one.
local function spread(guns: { Types.GunDef }, count: number): { Types.GunDef }
	if #guns <= count then
		return table.clone(guns)
	end
	local picked: { Types.GunDef } = {}
	for i = 0, count - 1 do
		table.insert(picked, guns[math.round(1 + i * (#guns - 1) / (count - 1))])
	end
	return picked
end

-- What is on show where. No gun is shown twice as long as there are enough of them.
local function chooseGuns(): { { Types.GunDef } }
	local left = table.clone(Guns.LIST)
	local shows: { { Types.GunDef } } = {}
	for index, count in { STANDS, ShopHouse.WALL_GUNS, ShopHouse.WINDOW_GUNS } do
		if #left < count then
			left = table.clone(Guns.LIST)
		end
		shows[index] = spread(left, count)
		for _, gun in shows[index] do
			table.remove(left, table.find(left, gun) :: number)
		end
	end
	return shows
end

-- Rings with a DNA symbol, flat on the floor.
local function buildEmblem(root: Folder, centre: Vector3)
	local folder = Kit.look(root, "lobby_emblem", CFrame.new(centre + Vector3.new(0, 0.3, 0)))
	local rings = {
		{ 15, Kit.DARK, METAL },
		{ 14, Kit.CYAN, NEON },
		{ 13.4, Kit.METAL, METAL },
		{ 10.4, Kit.CYAN, NEON },
		{ 9.9, Color3.fromRGB(35, 55, 110), METAL },
	}
	for i, ring in rings do
		local top = 0.08 + i * 0.05
		local radius, color, material =
			ring[1] :: number, ring[2] :: Color3, ring[3] :: Enum.Material
		Kit.disc(folder, radius, 0.2, centre + Vector3.new(0, top - 0.1, 0), color, material)
	end
	local function point(i: number, side: number): Vector3
		return centre + Vector3.new(math.sin(i * 0.5) * 2.6 * side, 0.36, -7 + i)
	end
	for i = 1, 14 do
		for _, side in { -1, 1 } do
			Kit.beam(folder, point(i - 1, side), point(i, side), 0.45, Kit.CYAN, NEON)
		end
		Kit.beam(folder, point(i, -1), point(i, 1) + Vector3.new(0.01, 0, 0), 0.2, Kit.PANEL, NEON)
	end
end

-- `centre` is the middle of the emblem; the kiosk stands north of it and looks to +Z.
function Plaza.build(root: Instance, centre: Vector3): Shop
	local folder = Instance.new("Folder")
	folder.Name = "Plaza"
	folder.Parent = root

	buildEmblem(folder, centre)
	local kiosk = CFrame.new(centre + Vector3.new(0, 0, -46)) * CFrame.Angles(0, math.pi, 0)
	local shows = chooseGuns()
	ShopHouse.build(folder, kiosk, shows[2], shows[3])
	ShopRoof.build(folder, kiosk)
	local trader = buildTrader(folder, kiosk * CFrame.new(0, 0.25, -0.5))

	-- Half of the guns on each side, all plates facing the middle of the plaza.
	for index, gun in shows[1] do
		local side = if index <= STANDS / 2 then -1 else 1
		local step = (index - 1) % (STANDS / 2)
		local spot = centre + Vector3.new(side * 18.5, 0.1, -32 + step * 11)
		local focus = Vector3.new(centre.X, spot.Y, spot.Z + 6)
		buildStand(folder, CFrame.lookAt(spot, focus), index, gun)
	end

	return {
		trader = trader.Position,
		arrival = CFrame.new(centre + Vector3.new(0, 4, -33)),
	}
end

return Plaza
