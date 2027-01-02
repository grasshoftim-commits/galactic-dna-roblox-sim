--!strict
-- The end of the avenue: round emblem, the gun trader in his shop and his stands.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local Figure = require(script.Parent.Figure)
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
local STANDS = 6 -- there is room for three on each side

-- `at` is the floor below the trader, who looks to the -Z side of it.
local function buildTrader(parent: Instance, at: CFrame): BasePart
	local root = Figure.build(parent, "Trader", at, {
		tag = Contract.TAG_TRADER,
		look = "trader",
		scale = 0.92,
		skin = Color3.fromRGB(220, 154, 108),
		hair = Color3.fromRGB(44, 28, 22),
		shirt = Color3.fromRGB(43, 47, 60),
		trousers = Color3.fromRGB(92, 100, 66),
	})
	Figure.prompt(root, "Zorp, der Waffenhändler", "Gewehre ansehen", "Shop")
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
