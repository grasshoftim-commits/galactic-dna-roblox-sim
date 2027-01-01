--!strict
-- Things that stand around the gun trader's shop: crates, ammo, barrels, generator, roof gear.
-- Every builder gets the floor below the thing as a CFrame.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Contract = require(ReplicatedStorage.Shared.Contract)
local GunModel = require(ReplicatedStorage.Shared.GunModel)
local Kit = require(script.Parent.Kit)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)
local Types = require(ReplicatedStorage.Shared.Types)

local ShopProps = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local PLATE = Enum.Material.SmoothPlastic
local ORANGE = Color3.fromRGB(255, 140, 40)
local LIME = Color3.fromRGB(150, 255, 70)
local OLIVE = Color3.fromRGB(62, 78, 74)

-- Clients switch the light of this part on and off, see PlazaFx.
function ShopProps.animate(part: BasePart, effect: "Letter" | "Chase" | "Blink", index: number)
	part:SetAttribute("Effect", effect)
	part:SetAttribute("Index", index)
	CollectionService:AddTag(part, LobbyMap.TAG_SHOP_LIGHT)
end

-- Guns that cannot be bought yet are black shapes, see GunShow.
function ShopProps.exhibit(thing: Instance, def: Types.GunDef)
	thing:SetAttribute("Gun", def.id)
	CollectionService:AddTag(thing, Contract.TAG_GUN)
end

-- Gun as large as `limit` (length, height) allows. Its middle is at `at`, the barrel points to -Z.
function ShopProps.gun(parent: Instance, def: Types.GunDef, at: CFrame, limit: Vector2): Model
	local model = GunModel.build(def)
	GunModel.anchor(model)
	local bounds, extent = model:GetBoundingBox()
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new(bounds.Position)
	model:ScaleTo(math.min(limit.X / extent.Z, limit.Y / extent.Y))
	model:PivotTo(at)
	model.Parent = parent
	return model
end

function ShopProps.crate(parent: Instance, at: CFrame, size: number, glow: Color3)
	local middle = at * CFrame.new(0, size / 2, 0)
	local skin = Kit.skin(parent, "crate", at, Vector3.one * size)
	Kit.part(skin, Vector3.one * size, middle, Kit.METAL, PLATE)
	Kit.trim(parent, Vector3.new(size + 0.1, 0.25, size + 0.1), middle, glow, NEON)
end

-- Ammunition box with a handle.
function ShopProps.canister(parent: Instance, at: CFrame)
	Kit.part(parent, Vector3.new(1.2, 1.5, 2.2), at * CFrame.new(0, 0.75, 0), OLIVE, METAL)
	Kit.trim(parent, Vector3.new(1.24, 0.3, 2.24), at * CFrame.new(0, 1.05, 0), ORANGE, NEON)
	Kit.trim(parent, Vector3.new(0.25, 0.3, 1), at * CFrame.new(0, 1.65, 0), Kit.DARK, METAL)
end

function ShopProps.barrel(parent: Instance, at: CFrame)
	local floor = at.Position
	Kit.disc(parent, 0.95, 2.7, floor + Vector3.new(0, 1.35, 0), Kit.DARK, METAL)
	for index, band in { { 0.98, 0.7, 1.4 }, { 0.6, 0.12, 2.76 } } do
		local middle = floor + Vector3.new(0, band[3], 0)
		local glow = Kit.disc(parent, band[1], band[2], middle, LIME, NEON)
		glow.CanCollide = false
		glow.CastShadow = false
		glow.Name = `Glow{index}`
	end
end

-- Lying drum with coils that light up one after the other.
function ShopProps.generator(parent: Instance, at: CFrame)
	Kit.part(parent, Vector3.new(8, 0.7, 3.6), at * CFrame.new(0, 0.35, 0), Kit.DARK, PLATE)
	local axis = at * CFrame.new(0, 2.4, 0)
	Kit.tube(parent, 6, 1.4, axis, Kit.METAL, METAL)
	for i = 0, 3 do
		local coil =
			Kit.tube(parent, 0.4, 1.6, axis * CFrame.new(-2.1 + i * 1.4, 0, 0), Kit.CYAN, NEON)
		coil.CanCollide = false
		coil.CastShadow = false
		ShopProps.animate(coil, "Chase", i)
	end
	for _, side in { -1, 1 } do
		Kit.tube(parent, 0.6, 1.75, axis * CFrame.new(side * 3.1, 0, 0), Kit.DARK, METAL)
		local pipe = (at * CFrame.new(side * 2, 4.7, 0.6)).Position
		Kit.disc(parent, 0.35, 2.2, pipe, Kit.DARK, METAL).CanCollide = false
	end
	local console = at * CFrame.new(0, 1.4, -1.8)
	Kit.part(parent, Vector3.new(1.8, 1.5, 0.5), console, Kit.DARK, METAL)
	local screen = console * CFrame.new(0, 0.1, -0.28)
	Kit.trim(parent, Vector3.new(1.4, 0.9, 0.1), screen, LIME, NEON)
end

function ShopProps.antenna(parent: Instance, at: CFrame, height: number)
	local foot = at.Position
	local top = foot + Vector3.new(0, height, 0)
	Kit.beam(parent, foot, top, 0.35, Kit.METAL, METAL).CanCollide = false
	for i = 1, 3 do
		local bar = at * CFrame.new(0, height * (0.5 + i * 0.13), 0)
		Kit.trim(parent, Vector3.new(3.8 - i * 0.8, 0.16, 0.16), bar, Kit.PANEL, METAL)
	end
	local tip = Kit.trim(parent, Vector3.one * 0.6, CFrame.new(top), Color3.new(1, 0.15, 0.1), NEON)
	ShopProps.animate(tip, "Blink", 0)
end

-- The dish opens to the +X side of `at`, tilted up.
function ShopProps.dish(parent: Instance, at: CFrame, height: number)
	local foot = at.Position
	Kit.beam(parent, foot, foot + Vector3.new(0, height, 0), 0.6, Kit.DARK, METAL)
	local axis = at * CFrame.new(0, height, 0) * CFrame.Angles(0, 0, math.rad(35))
	for i, radius in { 0.9, 1.8, 2.5 } do
		local bowl = Kit.tube(parent, 0.32, radius, axis * CFrame.new(i * 0.3, 0, 0), Kit.PANEL)
		bowl.CanCollide = false
	end
	local feed = Vector3.new(2.8, 0.16, 0.16)
	Kit.trim(parent, feed, axis * CFrame.new(2.4, 0, 0), Kit.DARK, METAL)
	local tip = axis * CFrame.new(3.8, 0, 0)
	ShopProps.animate(Kit.trim(parent, Vector3.one * 0.5, tip, Kit.CYAN, NEON), "Blink", 1)
end

function ShopProps.spotlight(parent: Instance, from: Vector3, target: Vector3, color: Color3)
	local aim = CFrame.lookAt(from, target)
	Kit.trim(parent, Vector3.new(1, 1, 1.3), aim, Kit.DARK, METAL)
	Kit.trim(parent, Vector3.new(0.8, 0.8, 0.12), aim * CFrame.new(0, 0, -0.68), color, NEON)
end

return ShopProps
