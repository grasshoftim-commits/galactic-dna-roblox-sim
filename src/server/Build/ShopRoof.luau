--!strict
-- Roof of the gun trader's shop: a giant gun in front of a turning holographic crosshair, neon
-- signs to the front and the back, antenna, satellite dish and spotlights.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local Guns = require(ReplicatedStorage.Shared.Guns)
local Kit = require(script.Parent.Kit)
local ShopProps = require(script.Parent.ShopProps)
local ShopSign = require(script.Parent.ShopSign)

local ShopRoof = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local ORANGE = Color3.fromRGB(255, 140, 40)
local TOP = 15.1 -- upper side of the roof
local GUN_HEIGHT = 24.4
local EMBLEM_GUN = "photon"

-- Two rings of dashes and four lines. The model turns around the Y axis of its pivot, so the
-- pivot lies on its back.
local function buildCrosshair(folder: Folder, at: CFrame)
	local holder = Kit.taggedModel(folder, "Crosshair", Contract.TAG_SPINNER)
	holder:SetAttribute("Speed", 0.5)
	local model = Instance.new("Model")
	model.Name = "Hologram"
	local pivot = at * CFrame.Angles(math.rad(90), 0, 0)
	model.WorldPivot = pivot
	local function dash(angle: number, radius: number, size: Vector3, color: Color3)
		local spot = pivot * CFrame.Angles(0, angle, 0) * CFrame.new(0, 0, -radius)
		Kit.trim(model, size, spot, color, NEON).Transparency = 0.2
	end
	for i = 1, 16 do
		dash(i / 16 * math.pi * 2, 6, Vector3.new(1.7, 0.3, 0.4), Kit.CYAN)
	end
	for i = 1, 8 do
		dash((i + 0.5) / 8 * math.pi * 2, 3.2, Vector3.new(1.5, 0.25, 0.3), ORANGE)
	end
	for i = 1, 4 do
		dash(i / 4 * math.pi * 2, 6, Vector3.new(0.35, 0.3, 3.4), Kit.CYAN)
	end
	model.Parent = holder
end

-- `at` is the middle of the shop's floor, the front looks to -Z.
function ShopRoof.build(folder: Folder, at: CFrame)
	local sign = TOP + ShopSign.HEIGHT / 2 + 0.2
	ShopSign.build(folder, at * CFrame.new(0, sign, -7.8), ORANGE, Kit.CYAN)
	local back = at * CFrame.new(0, sign, 7.8) * CFrame.Angles(0, math.pi, 0)
	ShopSign.build(folder, back, ORANGE, Kit.CYAN)

	local function up(y: number): Vector3
		return (at * CFrame.new(0, y, 0)).Position
	end
	Kit.disc(folder, 3.2, 0.7, up(TOP + 0.35), Kit.METAL, METAL)
	local glow = Kit.disc(folder, 3.3, 0.25, up(TOP + 0.4), ORANGE, NEON)
	glow.CastShadow = false
	Kit.light(glow, ORANGE, 22, 1)
	Kit.disc(folder, 0.8, GUN_HEIGHT - TOP - 1.4, up((GUN_HEIGHT + TOP - 1.4) / 2), Kit.DARK, METAL)

	-- Seen from the side by everybody on the avenue, muzzle slightly raised.
	local aim = at
		* CFrame.new(0, GUN_HEIGHT, 0)
		* CFrame.Angles(0, math.rad(74), 0)
		* CFrame.Angles(math.rad(12), 0, 0)
	local gun = Guns.find(EMBLEM_GUN) or Guns.LIST[#Guns.LIST]
	ShopProps.gun(folder, gun, aim, Vector2.new(14.5, 6))
	buildCrosshair(folder, at * CFrame.new(0, GUN_HEIGHT, 3.4))

	for _, x in { -8, 8 } do
		for _, z in { -5, 5 } do
			local from = at * Vector3.new(x, TOP + 0.7, z)
			ShopProps.spotlight(folder, from, up(GUN_HEIGHT), Kit.CYAN)
		end
	end
	ShopProps.antenna(folder, at * CFrame.new(-14.7, TOP, 4), 12)
	ShopProps.antenna(folder, at * CFrame.new(-14.7, TOP, -4), 8)
	ShopProps.dish(folder, at * CFrame.new(13.2, TOP, 0), 6.5)

	-- Cooling unit and gas tank, seen from the flanks.
	local cooler = at * CFrame.new(12.5, TOP + 0.9, 4.6)
	Kit.part(folder, Vector3.new(4, 1.8, 3), cooler, Kit.METAL, METAL)
	local fan = Kit.disc(folder, 1.2, 0.15, cooler * Vector3.new(0, 0.95, 0), Kit.CYAN, NEON)
	fan.CastShadow = false
	local tank = at * CFrame.new(-12, TOP + 0.9, 0)
	local along = tank * CFrame.Angles(0, math.rad(90), 0)
	Kit.tube(folder, 5.5, 0.9, along, Kit.METAL, METAL)
	for _, x in { -1.6, 1.6 } do
		local band = Kit.tube(folder, 0.3, 0.98, along * CFrame.new(x, 0, 0), ORANGE, NEON)
		band.CastShadow = false
	end
end

return ShopRoof
