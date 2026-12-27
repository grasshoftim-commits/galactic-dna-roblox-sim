--!strict
-- Six looks for the fusion machine, one per level. Every level must look mightier than the one
-- before: taller, more parts, more light. The self test checks height and number of parts.
-- Local space: the front looks to -Z, the core floats at CORE_HEIGHT. Four pipes and posts of the
-- hall have to fit, so nothing reaches farther than RADIUS, and the lid is always at the same
-- height.

local Kit = require(script.Parent.Kit)
local Workshop = require(script.Parent.Workshop)

type Shop = Workshop.Workshop
type Skin = {
	name: string,
	color: Color3,
	coreSize: number,
	coreColor: Color3,
	build: (Shop) -> (),
}

local MachineSkins = {}

MachineSkins.CORE_HEIGHT = 6.7
MachineSkins.CORNER = 8.4 -- distance of the four outer pillars from the middle
MachineSkins.RADIUS = 10.8

local STEEL = Enum.Material.Metal
local NEON = Enum.Material.Neon
local GLASS = Enum.Material.Glass
local DARK, METAL = Kit.DARK, Kit.METAL

local WHITE = Color3.new(1, 1, 1)
local BLUE = Color3.fromRGB(50, 130, 255)
local PINK = Color3.fromRGB(255, 70, 200)
local ORANGE = Color3.fromRGB(255, 130, 30)
local ICE = Color3.fromRGB(120, 215, 255)
local GOLD = Color3.fromRGB(255, 185, 50)
local VIOLET = Color3.fromRGB(165, 70, 255)
local BLACK = Color3.fromRGB(16, 15, 24)
local NIGHT = Color3.fromRGB(26, 30, 74)

local CORE = MachineSkins.CORE_HEIGHT
local CORNER = MachineSkins.CORNER

-- Point at an angle around the middle.
local function around(angle: number, radius: number, y: number): Vector3
	return Vector3.new(math.sin(angle) * radius, y, math.cos(angle) * radius)
end

local function corners(place: (angle: number, index: number) -> ())
	for i = 0, 3 do
		place(math.pi / 4 + i * math.pi / 2, i)
	end
end

-- Stepped platform with light rings.
local function platform(shop: Shop, metal: Color3, second: Color3, trim: Color3)
	shop.disc(7, 0.6, 0, 0.3, 0, metal)
	shop.disc(7.1, 0.15, 0, 0.45, 0, trim, NEON)
	shop.disc(5.6, 1.2, 0, 0.6, 0, second)
	shop.disc(5.7, 0.15, 0, 1, 0, shop.color, NEON)
	shop.disc(4.4, 2, 0, 1, 0, metal)
	shop.disc(3.5, 0.2, 0, 2.05, 0, trim, NEON)
end

-- Lid that holds the main tube; the pipes of the hall end in it.
local function lid(shop: Shop, metal: Color3, second: Color3, trim: Color3)
	shop.disc(4.2, 1.2, 0, 11.6, 0, metal)
	shop.disc(4.3, 0.3, 0, 11.5, 0, shop.color, NEON)
	shop.disc(5.4, 1.2, 0, 12.8, 0, second)
	shop.disc(5.5, 0.35, 0, 12.7, 0, trim, NEON)
	shop.disc(3.6, 0.8, 0, 13.8, 0, metal)
end

local function glassTube(shop: Shop, radius: number, tint: Color3)
	local glass = shop.disc(radius, 9.4, 0, CORE, 0, tint, GLASS)
	glass.Transparency = 0.8
	glass.CastShadow = false
end

local function nameplate(shop: Shop, text: string)
	local plate = shop.at * CFrame.new(0, 1.9, -5.9) * CFrame.Angles(math.rad(12), 0, 0)
	local sign = Kit.part(shop.skin, Vector3.new(7, 1.5, 0.3), plate, DARK, STEEL)
	for _, side in { -1, 1 } do
		Kit.neon(
			shop.skin,
			Vector3.new(7.2, 0.12, 0.35),
			plate * CFrame.new(0, side * 0.78, 0),
			shop.color
		)
	end
	Kit.text(sign, text, WHITE)
end

local function helix(shop: Shop, parent: Instance, base: Vector3, height: number, radius: number)
	Kit.helix(parent, shop.at * base, height, radius, 12, 0.5, Kit.CYAN, PINK)
end

-- Bent beam with a light strip on its back.
local function arm(shop: Shop, points: { Vector3 }, thickness: number, metal: Color3, glow: Color3)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		shop.bar(a, b, thickness, metal)
		local out = Vector3.new(a.X + b.X, 0, a.Z + b.Z)
		local lift = (if out.Magnitude > 0.1 then out.Unit else Vector3.yAxis) * thickness * 0.42
		shop.bar(a + lift, b + lift, thickness * 0.35, glow, true)
	end
end

-- Pointed crystal standing on `frame`, glowing inside.
local function crystal(parent: Instance, frame: CFrame, width: number, height: number, tint: Color3)
	local trunk = height * 0.72
	local size = Vector3.new(width, trunk, width)
	local shell = Kit.part(parent, size, frame * CFrame.new(0, trunk / 2, 0), tint, GLASS)
	shell.Transparency = 0.35
	local heart = Vector3.new(width * 0.45, trunk * 0.95, width * 0.45)
	Kit.neon(parent, heart, frame * CFrame.new(0, trunk / 2, 0), tint)
	for side = 0, 1 do
		local tip = frame
			* CFrame.Angles(0, side * math.pi, 0)
			* CFrame.new(0, trunk + (height - trunk) / 2, -width / 4)
		local wedge = Vector3.new(width, height - trunk, width / 2)
		Kit.wedge(parent, wedge, tip, tint:Lerp(WHITE, 0.4), GLASS).Transparency = 0.15
	end
end

local function star(model: Instance, place: CFrame, size: number, tint: Color3)
	Kit.neon(model, Vector3.one * size, place, tint).Shape = Enum.PartType.Ball
end

local LIST: { Skin } = {
	{
		name = "DNA-MIXER",
		color = Kit.CYAN,
		coreSize = 1.8,
		coreColor = Kit.VIOLET,
		build = function(shop)
			platform(shop, DARK, METAL, BLUE)
			glassTube(shop, 3.4, Color3.fromRGB(130, 130, 255))
			shop.spinner(CFrame.new(0, CORE, 0), 0.8, function(model)
				helix(shop, model, Vector3.new(0, 2.6, 0), 8.2, 1.9)
			end)
			lid(shop, DARK, METAL, BLUE)
			corners(function(angle, index)
				local tint = if index % 2 == 0 then BLUE else PINK
				local foot = around(angle, CORNER, 0)
				shop.disc(1.7, 1.4, foot.X, 0.7, foot.Z, DARK)
				shop.tube(1.1, 5.4, foot.X, 1.3, foot.Z, DARK, tint)
				shop.disc(1.5, 1, foot.X, 7.1, foot.Z, DARK)
				local points = {
					around(angle, 4.6, 12.4),
					around(angle, 7.6, 11.6),
					around(angle, CORNER, 7.4),
				}
				arm(shop, points, 1.1, METAL, if index % 2 == 0 then ORANGE else BLUE)
			end)
		end,
	},
	{
		name = "PLASMA-OFEN",
		color = ORANGE,
		coreSize = 3,
		coreColor = Color3.fromRGB(255, 190, 70),
		build = function(shop)
			local rust = Color3.fromRGB(92, 60, 52)
			local red = Color3.fromRGB(255, 60, 25)
			platform(shop, DARK, rust, red)
			glassTube(shop, 3.2, ORANGE)
			for _, y in { 3.6, 9.8 } do
				shop.ball(1.9, 0, y, 0, red)
			end
			lid(shop, DARK, rust, red)
			-- Eight claws hold the plasma.
			for i = 0, 7 do
				local angle = i * math.pi / 4 + math.pi / 8
				local points =
					{ around(angle, 5.2, 1.2), around(angle, 5.7, 6.4), around(angle, 4.4, 11.4) }
				arm(shop, points, 0.8, rust, ORANGE)
			end
			corners(function(angle)
				local foot = around(angle, CORNER, 0)
				local top = shop.coil(1.1, 9, foot.X, foot.Z, DARK)
				local rim = around(angle, 5.3, 12.8)
				shop.arc(top, rim)
				shop.arc(top, rim, red)
				shop.particles(foot.X, 1.2, foot.Z, Kit.FIRE, 14, 1.6, 6)
				-- Horns on the lid.
				local points = { rim, around(angle, 7.2, 14), around(angle, 7.6, 16.4) }
				arm(shop, points, 0.9, rust, ORANGE)
			end)
			for i = 1, 3 do
				local y = 2.6 + i * 2.1
				local ring = shop.at * CFrame.new(0, y, 0)
				shop.ring(shop.skin, ring, 3.4, 18, 0.25, ORANGE, NEON)
			end
		end,
	},
	{
		name = "KRYO-KRISTALL",
		color = ICE,
		coreSize = 2.4,
		coreColor = Color3.fromRGB(190, 240, 255),
		build = function(shop)
			local steel = Color3.fromRGB(150, 172, 205)
			local deep = Color3.fromRGB(60, 130, 255)
			platform(shop, steel, METAL, deep)
			glassTube(shop, 3, ICE)
			lid(shop, steel, METAL, deep)
			-- A hedge of ice grows out of the platform.
			for i = 0, 15 do
				local angle = i * math.pi / 8 + 0.2
				if math.cos(angle) < -0.75 then
					continue -- the nameplate is there
				end
				local big = i % 2 == 0
				local tint = if i % 3 == 0 then deep else ICE
				local frame = shop.at
					* CFrame.new(around(angle, if big then 6 else 7.3, 0.2))
					* CFrame.Angles(0, angle, 0)
					* CFrame.Angles(math.rad(if big then 14 else 32), 0, 0)
				crystal(shop.skin, frame, if big then 1.3 else 0.9, if big then 6.2 else 3.6, tint)
			end
			corners(function(angle, index)
				local foot = around(angle, CORNER + 0.4, 0)
				local frame = shop.at * CFrame.new(foot) * CFrame.Angles(0, angle, 0)
				shop.disc(1.9, 0.8, foot.X, 0.4, foot.Z, steel)
				crystal(shop.skin, frame, 2.2, 14, if index % 2 == 0 then ICE else deep)
				local crown = shop.at
					* CFrame.new(around(angle, 4.6, 13))
					* CFrame.Angles(0, angle, 0)
					* CFrame.Angles(math.rad(28), 0, 0)
				crystal(shop.skin, crown, 1.4, 5.4, ICE)
				shop.particles(foot.X, 10, foot.Z, Kit.SPARKLE, 8, 0.7, 3)
			end)
			-- Shards float around the tube and above the lid.
			for level, y in { 5, 8.6 } do
				shop.spinner(
					CFrame.new(0, y, 0),
					if level == 1 then 0.9 else -0.9,
					function(model, at)
						for i = 1, 6 do
							local place = at
								* CFrame.Angles(0, i * math.pi / 3, 0)
								* CFrame.new(0, -0.8, -4.2)
							crystal(model, place, 0.6, 1.7, if i % 2 == 0 then ICE else deep)
						end
					end
				)
			end
			shop.spinningRing(CFrame.new(0, 15.6, 0), 5.6, 0.5, -0.7, steel, 8)
			crystal(shop.skin, shop.at * CFrame.new(0, 14, 0), 1.8, 5, ICE)
		end,
	},
	{
		name = "ANTIMATERIE",
		color = VIOLET,
		coreSize = 3.2,
		coreColor = Color3.fromRGB(225, 120, 255),
		build = function(shop)
			local acid = Color3.fromRGB(110, 255, 200)
			local iron = Color3.fromRGB(44, 38, 66)
			platform(shop, BLACK, iron, acid)
			lid(shop, BLACK, iron, acid)
			-- No glass any more: a gyroscope holds the core in the air.
			for i = 1, 3 do
				local tilt = CFrame.Angles(math.rad(35 * i), 0, math.rad(50 * i))
				shop.spinner(CFrame.new(0, CORE, 0), 1 + i * 0.5, function(model, at)
					local radius = 2.1 + i * 0.6
					shop.ring(model, at * tilt, radius, 24, 0.4, iron, STEEL)
					shop.ring(
						model,
						at * tilt * CFrame.new(0, 0.2, 0),
						radius,
						24,
						0.2,
						if i == 2 then acid else VIOLET,
						NEON
					)
				end)
			end
			for i = 0, 7 do
				local angle = i * math.pi / 4 + math.pi / 8
				arm(shop, { around(angle, 4.9, 1.2), around(angle, 4.6, 12.4) }, 0.5, iron, VIOLET)
			end
			corners(function(angle)
				local points = {
					around(angle, 8.8, 0),
					around(angle, 9.8, 6),
					around(angle, 9, 12),
					around(angle, 6.2, 17),
				}
				arm(shop, points, 1.7, BLACK, VIOLET)
				local foot, tip = points[1], points[4]
				shop.disc(1.9, 1.4, foot.X, 0.7, foot.Z, iron)
				shop.disc(2, 0.25, foot.X, 1.2, foot.Z, acid, NEON)
				shop.ball(1.6, tip.X, tip.Y, tip.Z, acid)
				shop.arc(tip, Vector3.new(0, CORE, 0))
				shop.arc(tip, Vector3.new(0, 14.4, 0), acid)
				shop.arc(tip, around(angle + math.pi / 2, 6.2, 17), VIOLET)
				shop.arc(points[2], Vector3.new(0, CORE, 0), acid)
				-- Fins on the outside of every claw.
				for i = 1, 4 do
					local inner = around(angle, 9.2, i * 2.4)
					shop.bar(inner, around(angle, 10.6, i * 2.4 + 1.3), 0.5, iron)
				end
			end)
			-- Cubes that nothing holds.
			shop.spinner(CFrame.new(0, 10, 0), -0.5, function(model, at)
				for i = 1, 12 do
					local place = at
						* CFrame.Angles(0, i * math.pi / 6, 0)
						* CFrame.new(0, math.sin(i * 2.1) * 3, -6.8)
						* CFrame.Angles(i, i * 2, 0)
					local glowing = i % 3 == 0
					local size = Vector3.one * (0.6 + i % 4 * 0.2)
					if glowing then
						Kit.neon(model, size, place, acid)
					else
						Kit.part(model, size, place, BLACK, STEEL)
					end
				end
			end)
			shop.spinningRing(CFrame.new(0, 16.2, 0), 4.6, 0.6, 1.4, iron, 6)
			shop.spinningRing(CFrame.new(0, 17.6, 0), 3.2, 0.5, -2, iron, 4)
			for i = 1, 4 do
				shop.ball(1.6 - i * 0.2, 0, 13.7 + i * 1.3, 0, if i % 2 == 0 then acid else VIOLET)
			end
		end,
	},
	{
		name = "GALAXIEN-SCHMIEDE",
		color = Color3.fromRGB(80, 130, 255),
		coreSize = 3.6,
		coreColor = Color3.fromRGB(255, 225, 170),
		build = function(shop)
			platform(shop, NIGHT, GOLD, PINK)
			glassTube(shop, 3, Color3.fromRGB(90, 110, 255))
			lid(shop, NIGHT, GOLD, PINK)
			-- A small galaxy turns around the tube.
			shop.spinner(
				CFrame.new(0, 7.4, 0) * CFrame.Angles(math.rad(8), 0, 0),
				0.7,
				function(model, at)
					for arms = 0, 2 do
						for i = 0, 39 do
							local share = i / 39
							local angle = arms * math.pi * 2 / 3 + share * 3.6
							local wobble = math.noise(i * 0.7, arms * 5)
							local place = at
								* CFrame.new(around(angle, 3.5 + share * 3.7, wobble * 1.2))
							local tint = GOLD:Lerp(PINK, math.min(share * 2, 1)):Lerp(BLUE, share)
							star(model, place, 1.35 - share * 0.7 + wobble * 0.5, tint)
						end
					end
				end
			)
			corners(function(angle, index)
				local foot = around(angle, 9, 0)
				shop.disc(1.7, 1.2, foot.X, 0.6, foot.Z, NIGHT)
				shop.disc(1.75, 0.25, foot.X, 1.1, foot.Z, PINK, NEON)
				shop.disc(0.9, 13, foot.X, 7, foot.Z, GOLD)
				for i = 1, 5 do
					local y = 1.6 + i * 2.1
					shop.disc(1.15, 0.35, foot.X, y, foot.Z, shop.color, NEON)
				end
				shop.disc(1.5, 0.8, foot.X, 13.7, foot.Z, NIGHT)
				-- Every pillar carries its own planet with a ring.
				local tint = ({ ORANGE, ICE, VIOLET, Color3.fromRGB(110, 255, 140) })[index + 1]
				local planet = shop.ball(2.4, foot.X, 16, foot.Z, tint)
				planet.Material = Enum.Material.Slate
				local tilt = CFrame.new(foot.X, 16, foot.Z) * CFrame.Angles(math.rad(24), angle, 0)
				shop.ring(shop.skin, shop.at * tilt, 1.7, 18, 0.22, tint:Lerp(WHITE, 0.5), NEON)
				shop.bar(around(angle, 9, 13.4), around(angle, 5.2, 12.8), 0.6, GOLD)
				shop.arc(around(angle, 9, 14.6), Vector3.new(0, 14.4, 0), PINK)
				shop.particles(foot.X, 14, foot.Z, Kit.SPARKLE, 10, 0.7, 5)
			end)
			-- Orrery above the lid.
			for i = 1, 3 do
				local radius = 1.9 + i * 1.3
				shop.spinner(CFrame.new(0, 15.6 + i * 0.35, 0), 1.7 - i * 0.4, function(model, at)
					shop.ring(model, at, radius, 26, 0.16, GOLD, STEEL)
					local tint = ({ ICE, ORANGE, PINK })[i]
					for side = 0, 1 do
						local place = at
							* CFrame.Angles(0, side * math.pi + i, 0)
							* CFrame.new(0, 0, -radius)
						star(model, place, 0.7 + i * 0.15, tint)
					end
				end)
			end
			shop.bar(Vector3.new(0, 14, 0), Vector3.new(0, 18.4, 0), 0.5, GOLD)
			local sun = shop.ball(2, 0, 19.4, 0, GOLD)
			Kit.light(sun, GOLD, 24, 1.2)
		end,
	},
	{
		name = "SINGULARITÄT",
		color = GOLD,
		coreSize = 4,
		coreColor = Color3.new(),
		build = function(shop)
			local hot = Color3.fromRGB(255, 110, 30)
			local gold = Color3.fromRGB(214, 160, 52)
			platform(shop, BLACK, gold, hot)
			lid(shop, BLACK, gold, hot)
			-- Black hole with its glowing disc.
			local tints = { Color3.fromRGB(255, 245, 215), GOLD, hot, Color3.fromRGB(230, 40, 90) }
			for i, tint in tints do
				shop.spinner(CFrame.new(0, CORE, 0), 3.4 - i * 0.6, function(model, at)
					local tilt = CFrame.Angles(math.rad(16), 0, math.rad(8))
					shop.ring(model, at * tilt, 2.2 + i * 0.48, 30, 0.42 - i * 0.05, tint, NEON)
				end)
			end
			local halo = shop.at * CFrame.new(0, CORE, 0) * CFrame.Angles(math.rad(90), 0, 0)
			shop.ring(shop.skin, halo, 2.35, 34, 0.16, tints[1], NEON)
			for i = 0, 7 do
				local angle = i * math.pi / 4 + math.pi / 8
				arm(shop, { around(angle, 5.1, 1.2), around(angle, 5.1, 12.4) }, 0.5, gold, hot)
				-- Spires of the crown.
				local spire =
					{ around(angle, 5.2, 13.2), around(angle, 6.6, 15.2), around(angle, 6.2, 17.2) }
				arm(shop, spire, 0.6, gold, GOLD)
			end
			corners(function(angle)
				local points = {
					around(angle, 9.2, 0),
					around(angle, 9.2, 9),
					around(angle, 9.8, 13),
					around(angle, 7.8, 17.2),
				}
				arm(shop, points, 1.8, BLACK, GOLD)
				local foot, tip = points[1], points[4]
				shop.disc(2, 1.6, foot.X, 0.8, foot.Z, gold)
				shop.disc(2.05, 0.3, foot.X, 1.4, foot.Z, hot, NEON)
				for i = 1, 4 do
					shop.disc(
						1.6,
						0.4,
						foot.X,
						1.6 + i * 1.9,
						foot.Z,
						if i % 2 == 0 then GOLD else gold,
						if i % 2 == 0 then NEON else STEEL
					)
				end
				shop.ball(1.8, tip.X, tip.Y, tip.Z, tints[1])
				for _ = 1, 2 do
					shop.arc(tip, Vector3.new(0, CORE, 0), hot)
				end
				shop.arc(tip, Vector3.new(0, 20, 0))
				shop.arc(points[2], Vector3.new(0, CORE, 0))
				-- Wings of three blades.
				for i = 1, 3 do
					local root = around(angle, 9.4, 8 + i * 1.4)
					for _, side in { -1, 1 } do
						local out = around(angle + side * (0.42 - i * 0.07), 10.4, 11 + i * 2)
						shop.bar(root, out, 0.45, gold)
						local lift = Vector3.new(0, 0.3, 0)
						shop.bar(root + lift, out + lift, 0.16, GOLD, true)
					end
				end
				shop.particles(foot.X, 1.8, foot.Z, Kit.FIRE, 18, 1.8, 7)
			end)
			-- Pillar of light through the roof ring.
			shop.disc(0.55, 7.4, 0, 17.8, 0, tints[1], NEON)
			shop.disc(1, 7.4, 0, 17.8, 0, GOLD, GLASS).Transparency = 0.7
			shop.spinningRing(CFrame.new(0, 15.8, 0), 4.2, 0.6, 1.1, gold, 8)
			shop.spinningRing(CFrame.new(0, 20.2, 0), 3, 0.5, -1.8, gold, 6)
			-- Rubble that falls into the hole.
			shop.spinner(CFrame.new(0, CORE, 0), 0.6, function(model, at)
				for i = 1, 18 do
					local place = at
						* CFrame.new(around(i * 2.4, 5.6 + i % 4 * 0.5, math.sin(i * 1.7) * 3.4))
						* CFrame.Angles(i, i * 3, 0)
					local size = Vector3.new(0.7, 0.5, 0.6) * (0.7 + i % 3 * 0.3)
					Kit.part(
						model,
						size,
						place,
						if i % 4 == 0 then gold else BLACK,
						Enum.Material.Slate
					)
				end
			end)
		end,
	},
}

MachineSkins.LIST = LIST

-- Builds the look of a level. `at` is the floor below the middle of the machine.
function MachineSkins.build(level: number, at: CFrame): Model
	local style = LIST[math.clamp(level, 1, #LIST)]
	local skin = Instance.new("Model")
	skin.Name = "Skin"
	local shop = Workshop.new(skin, at, style.color, style.name)
	style.build(shop)
	nameplate(shop, style.name)
	for _, piece in skin:GetDescendants() do
		-- The machine has its own simple collision parts.
		if piece:IsA("BasePart") then
			piece.CanCollide = false
			piece.CanQuery = false
			piece.CanTouch = false
		end
	end
	return skin
end

return MachineSkins
