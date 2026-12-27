--!strict
-- Ten looks for the treadmill, one per level. Every level must look mightier than the one before:
-- taller, more parts, more light. The self test checks height and number of parts.
-- Local space of the treadmill: the runner looks to -Z, the console stands at z = -5.

local Kit = require(script.Parent.Kit)
local Workshop = require(script.Parent.Workshop)

local TreadmillSkins = {}

local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL

local GOLD = Color3.fromRGB(255, 185, 50)
local ICE = Color3.fromRGB(120, 215, 255)
local BLACK = Color3.fromRGB(18, 18, 28)

type Skin = { name: string, color: Color3, build: (Workshop.Workshop) -> () }

local GREY = Color3.fromRGB(150, 155, 170)
local SIDES = { -1, 1 }

TreadmillSkins.LIST = {
	{
		name = "STARTER",
		color = Color3.fromRGB(210, 220, 235),
		build = function(shop)
			shop.frame(GREY, 0)
		end,
	},
	{
		name = "BATTERIE",
		color = Color3.fromRGB(50, 140, 255),
		build = function(shop)
			shop.frame(GREY, 0.4)
			for _, side in SIDES do
				shop.block(Vector3.new(1.8, 1.2, 2), CFrame.new(side * 3.9, 0.6, -4.2), METAL)
				shop.tube(0.7, 5.2, side * 3.9, 1.4, -4.2, DARK)
			end
		end,
	},
	{
		name = "WINDTURBO",
		color = Color3.fromRGB(40, 230, 235),
		build = function(shop)
			shop.frame(METAL, 0.5)
			shop.armour(METAL, 3.4, 1.2, 2)
			for _, side in SIDES do
				local x, y = side * 4.4, 6.8
				shop.block(Vector3.new(0.8, 5.2, 0.8), CFrame.new(x, 2.6, -5), DARK)
				local face = CFrame.new(x, y, -4.6) * CFrame.Angles(math.rad(90), 0, 0)
				shop.wheel(1.9, 0.5, CFrame.new(x, y, -5.1), DARK)
				shop.wheel(1.95, 0.15, CFrame.new(x, y, -5), shop.color, NEON)
				shop.wheel(1.6, 0.6, CFrame.new(x, y, -5.05), BLACK)
				shop.spinner(face, side * 9, function(model, place)
					for i = 0, 2 do
						local blade = place
							* CFrame.Angles(0, math.rad(i * 60), 0)
							* CFrame.Angles(math.rad(12), 0, 0)
						Kit.neon(model, Vector3.new(2.7, 0.12, 0.5), blade, shop.color)
					end
				end)
			end
		end,
	},
	{
		name = "PLASMA",
		color = Color3.fromRGB(70, 245, 90),
		build = function(shop)
			shop.frame(METAL, 0.7)
			shop.armour(METAL, 3.7, 1.4, 3)
			for _, side in SIDES do
				shop.tube(0.9, 6.6, side * 4.5, 1, -4.4, DARK)
				shop.tube(0.7, 3.4, side * 4.5, 1, 0, DARK)
				shop.tube(0.6, 2.2, side * 4.5, 1, 3.8, DARK)
				-- Feed pipes step down from tube to tube.
				local top = Vector3.new(side * 4.5, 8, -4.4)
				local middle, last =
					Vector3.new(side * 4.5, 4.8, 0), Vector3.new(side * 4.5, 3.5, 3.8)
				shop.bar(top, middle, 0.35, GREY)
				shop.bar(middle, last, 0.35, GREY)
				shop.bar(top, Vector3.new(0, 7.2, -5), 0.45, GREY)
				shop.particles(side * 4.5, 8, -4.4, Kit.SPARKLE, 8, 0.5, 4)
			end
		end,
	},
	{
		name = "TESLA",
		color = Color3.fromRGB(165, 60, 255),
		build = function(shop)
			shop.frame(METAL, 0.9)
			shop.armour(DARK, 3.8, 1.6, 4)
			local tall, short = {}, {}
			for _, side in SIDES do
				tall[side] = shop.coil(1, 8.2, side * 4.6, -4.4, DARK)
				short[side] = shop.coil(0.75, 4.6, side * 4.6, 3.4, DARK)
				shop.arc(tall[side], short[side])
			end
			shop.arc(tall[-1], tall[1])
			shop.arc(tall[-1], tall[1])
		end,
	},
	{
		name = "REAKTOR",
		color = Color3.fromRGB(255, 60, 200),
		build = function(shop)
			shop.frame(METAL, 1.1)
			shop.armour(DARK, 4, 1.8, 5)
			local core = Vector3.new(0, 8.6, -5.2)
			shop.core(2.6, core.Y, core.Z, METAL, Color3.fromRGB(255, 130, 230))
			for _, side in SIDES do
				local tall = shop.coil(1.1, 8.8, side * 4.7, -4.4, DARK)
				local short = shop.coil(0.8, 5.4, side * 4.7, 3.4, DARK)
				shop.arc(tall, core)
				shop.arc(tall, core)
				shop.arc(short, tall)
			end
			shop.particles(0, core.Y, core.Z, Kit.SPARKLE, 14, 0.7, 5)
		end,
	},
	{
		name = "FUSION",
		color = Color3.fromRGB(255, 130, 30),
		build = function(shop)
			shop.frame(METAL, 1.2)
			shop.armour(DARK, 4.2, 2, 5)
			-- The runner is inside two big hoops.
			shop.hoop(3, 4.8, 5.3, 0.7, DARK)
			shop.hoop(-1.5, 5.2, 5.7, 0.8, DARK)
			local core = Vector3.new(0, 9.4, -5.4)
			shop.core(3, core.Y, core.Z, METAL, Color3.fromRGB(255, 190, 80))
			for _, side in SIDES do
				shop.tube(1, 8, side * 5, 1, -5, DARK)
				shop.arc(Vector3.new(side * 5, 9.2, -5), core)
				shop.arc(Vector3.new(side * 5, 9.2, -5), Vector3.new(0, 10.8, -1.5))
				shop.particles(side * 5, 9.6, -5, Kit.FIRE, 22, 1.8, 7)
				shop.disc(1, 1.2, side * 4.6, 1.4, 5.2, METAL)
				shop.particles(side * 4.6, 2.2, 5.2, Kit.FIRE, 16, 1.3, 5)
			end
		end,
	},
	{
		name = "ÜBERLADUNG",
		color = Color3.fromRGB(255, 35, 45),
		build = function(shop)
			shop.frame(BLACK, 1.4)
			shop.armour(BLACK, 4.4, 2.2, 6)
			shop.hoop(3, 5, 5.6, 0.8, BLACK)
			shop.hoop(-1.5, 5.4, 6, 0.9, BLACK)
			local core = Vector3.new(0, 10, -5.6)
			shop.core(3.5, core.Y, core.Z, BLACK, Color3.fromRGB(255, 110, 80))
			for _, side in SIDES do
				local tips = {}
				for index, z in { -5, 4.4 } do
					-- Claws bend outwards and back in over the runner.
					local height = if index == 1 then 13.4 else 10.4
					local a = Vector3.new(side * 4.8, 1, z)
					local b = Vector3.new(side * 6, height * 0.55, z)
					local c = Vector3.new(side * 4, height, z)
					shop.bar(a, b, 1.3, BLACK)
					shop.bar(b, c, 0.9, BLACK)
					local out = Vector3.new(side * 0.5, 0.2, 0)
					shop.bar(a + out, b + out, 0.45, shop.color, true)
					shop.bar(b + out, c + out * 0.6, 0.35, shop.color, true)
					shop.ball(1.4, c.X, c.Y, c.Z)
					tips[index] = c
				end
				shop.arc(tips[1], core)
				shop.arc(tips[1], core)
				shop.arc(tips[1], tips[2])
				shop.arc(tips[2], Vector3.new(0, 11.2, -1.5))
				shop.particles(side * 4.8, 2.4, 5.2, Kit.FIRE, 26, 1.8, 8)
			end
			for i = -2, 2 do
				local foot = Vector3.new(i * 1.1, 11.4, -5.8)
				local tip = Vector3.new(i * 1.7, 13.6 - math.abs(i) * 0.6, -6)
				shop.bar(foot, tip, 0.5, shop.color, true)
			end
		end,
	},
	{
		name = "GOLDTITAN",
		color = GOLD,
		build = function(shop)
			local gold = Color3.fromRGB(205, 125, 25)
			shop.frame(gold, 1.6)
			shop.armour(gold, 4.6, 2.4, 6)
			shop.hoop(3, 5, 5.8, 0.8, gold)
			shop.hoop(-1.5, 5.6, 6.3, 1, gold)
			local core = Vector3.new(0, 11, -5.8)
			shop.core(4.2, core.Y, core.Z, gold, ICE)
			for _, side in SIDES do
				shop.tube(1.2, 11, side * 5.4, 1, -5.4, gold, ICE)
				shop.tube(0.9, 7, side * 5.4, 1, 4.6, gold, ICE)
				local top = Vector3.new(side * 5.4, 13, -5.4)
				shop.ball(1.8, top.X, top.Y, top.Z)
				shop.arc(top, core, ICE)
				shop.arc(top, core, ICE)
				shop.arc(top, Vector3.new(side * 5.4, 8.4, 4.6), ICE)
				shop.particles(top.X, top.Y, top.Z, Kit.SPARKLE, 14, 0.9, 6)
				shop.bar(
					Vector3.new(side * 2, 12, -5.9),
					Vector3.new(side * 5, 16, -6.4),
					0.9,
					gold
				)
			end
			shop.spinningRing(CFrame.new(0, 15.4, -3), 3.6, 0.6, 1.2, gold, 4)
			shop.spinningRing(CFrame.new(0, 17.2, -3), 2.3, 0.5, -1.8, gold, 0)
		end,
	},
	{
		name = "KOSMOS",
		color = Color3.fromRGB(110, 190, 255),
		build = function(shop)
			local gold = Color3.fromRGB(215, 135, 30)
			local violet = Color3.fromRGB(180, 80, 255)
			shop.frame(BLACK, 1.8)
			shop.armour(BLACK, 4.8, 2.6, 7)
			shop.hoop(4.4, 5, 6, 0.8, gold)
			shop.hoop(1, 5.6, 6.5, 0.9, gold)
			shop.hoop(-2.4, 6.2, 7, 1, gold)
			local core = Vector3.new(0, 12.4, -6)
			shop.core(5.2, core.Y, core.Z, gold, ICE)
			-- Beam of light into the sky.
			shop.disc(0.9, 14, 0, 21, -6, ICE, NEON)
			shop.disc(1.7, 14, 0, 21, -6, shop.color, GLASS).Transparency = 0.7
			for _, side in SIDES do
				shop.tube(1.4, 13, side * 5.6, 1, -5.6, gold, ICE)
				shop.tube(1, 9, side * 5.6, 1, 4.8, gold, violet)
				local top = Vector3.new(side * 5.6, 15.4, -5.6)
				local back = Vector3.new(side * 5.6, 11, 4.8)
				shop.ball(2.2, top.X, top.Y, top.Z)
				shop.ball(1.5, back.X, back.Y, back.Z, violet)
				for _ = 1, 3 do
					shop.arc(top, core)
				end
				shop.arc(top, back, violet)
				shop.arc(back, Vector3.new(0, 12.6, 1), violet)
				shop.particles(top.X, top.Y, top.Z, Kit.SPARKLE, 20, 1.1, 8)
				shop.particles(side * 5, 3, 5.4, Kit.FIRE, 26, 1.8, 8)
				-- Three wing blades behind the core.
				for i = 1, 3 do
					local foot = Vector3.new(side * 2.4, 10.5 + i, -6.6)
					local tip = Vector3.new(side * (8.6 - i * 1.3), 13.4 + i * 2.6, -7.4)
					shop.bar(foot, tip, 0.9, gold)
					local lift = Vector3.new(0, 0.55, 0)
					shop.bar(foot + lift, tip + lift, 0.3, shop.color, true)
				end
			end
			local middle = CFrame.new(0, 21, -6)
			shop.spinningRing(middle * CFrame.new(0, -2, 0), 5, 0.7, 0.9, gold, 6)
			shop.spinningRing(middle * CFrame.new(0, 1.4, 0), 3.8, 0.6, -1.5, gold, 4)
			shop.spinningRing(middle * CFrame.new(0, 4.4, 0), 2.7, 0.5, 2.2, gold, 3)
		end,
	},
} :: { Skin }

-- Builds the look of a level. `at` is the floor below the middle of the belt.
function TreadmillSkins.build(level: number, at: CFrame): Model
	local style = TreadmillSkins.LIST[math.clamp(level, 1, #TreadmillSkins.LIST)]
	local skin = Instance.new("Model")
	skin.Name = "Skin"
	style.build(Workshop.new(skin, at, style.color, `{style.name}\nStufe {level}`))
	for _, piece in skin:GetDescendants() do
		-- Only base and belt are solid, so nobody gets stuck between the handrails.
		if piece:IsA("BasePart") then
			piece.CanCollide = false
			piece.CanQuery = false
			piece.CanTouch = false
		end
	end
	return skin
end

return TreadmillSkins
