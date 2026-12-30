--!strict
-- The stadium at the far end of the sports planet: a bowl that rises towards the back, a gate with
-- two towers in the front, and in the middle a golden cup as high as a skyscraper.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local SportsMap = require(ReplicatedStorage.Shared.Util.SportsMap)
local SportsShapes = require(script.Parent.SportsShapes)

local SportsStadium = {}

local WHITE, NIGHT, STEEL = SportsShapes.WHITE, SportsShapes.NIGHT, SportsShapes.STEEL
local GOLD, ORANGE, BLUE = SportsShapes.GOLD, SportsShapes.ORANGE, SportsShapes.BLUE
local CYAN, PINK = SportsShapes.CYAN, SportsShapes.PINK
local DEEP = Color3.fromRGB(196, 128, 22)

local NEON = Enum.Material.Neon
local METAL = Enum.Material.Metal

local SEGMENTS = 24
local OUTER = 122 -- radius of the facade
local GATE = 26 -- degrees to each side that stay open
local CUP = 216 -- height

local V = Vector3.new
local part, trim, disc = Kit.part, Kit.trim, Kit.disc
local ghost, shine = SportsShapes.ghost, SportsShapes.shine

local function buildBowl(root: Instance, centre: Vector3, rng: Random)
	local step = 360 / SEGMENTS
	local wide = 2 * OUTER * math.tan(math.rad(step / 2)) + 2
	for i = 0, SEGMENTS - 1 do
		local degrees = (i + 0.5) * step - 180
		if math.abs(degrees) > GATE then
			local back = (1 - math.cos(math.rad(degrees))) / 2 -- 1 at the far side
			local height = 58 + 62 * back
			-- Turned by half a circle, because the landing zone lies towards +Z.
			local frame = CFrame.new(centre) * CFrame.Angles(0, math.pi + math.rad(degrees), 0)
			local front = frame * CFrame.new(0, 0, -OUTER)
			local tint = if i % 2 == 0 then BLUE else WHITE
			if math.abs(degrees) < 125 then
				local wall = front * CFrame.new(0, height / 2, 0) * CFrame.Angles(0.09, 0, 0)
				part(root, V(wide, height + 4, 7), wall, tint)
				for k = 0, 1 do
					local y = height * (0.34 + k * 0.3) - height / 2
					local window = wall * CFrame.new(0, y, -3.7)
					trim(
						root,
						V(wide * 0.72, 4.4, 0.6),
						window,
						if k == 1 then ORANGE else CYAN,
						NEON
					)
				end
			end
			local corner = front * CFrame.new(wide / 2, height / 2 + 5, -1)
			part(root, V(5, height + 14, 10), corner, NIGHT, METAL)
			trim(root, V(1.4, height + 10, 0.8), corner * CFrame.new(0, 0, -5.2), ORANGE, NEON)
			-- White roof that leans inwards, with a line of light at its edge.
			local roof = front * CFrame.new(0, height + 9, 17) * CFrame.Angles(0.16, 0, 0)
			trim(root, V(wide * 0.98, 2.4, 44), roof, WHITE)
			trim(root, V(wide * 0.9, 1.4, 1.6), roof * CFrame.new(0, -0.4, 22), CYAN, NEON)
			if i % 3 == 0 then
				local pole = front * CFrame.new(0, height + 24, 0)
				trim(root, V(0.9, 32, 0.9), pole, STEEL, METAL)
				local shirt = SportsShapes.SHIRTS[i % #SportsShapes.SHIRTS + 1]
				local flag = pole * CFrame.new(7.4, 10.5, 0)
				trim(root, V(14, 9, 0.5), flag, shirt, Enum.Material.Fabric)
			end
			-- The seats at the far side can be seen over the front.
			if back > 0.5 then
				for tier = 0, 1 do
					local y = height * (0.42 + tier * 0.34)
					local seats = front
						* CFrame.new(0, y, 24 - tier * 13)
						* CFrame.Angles(0.62, 0, 0)
					local shade = if (i + tier) % 2 == 0 then BLUE else ORANGE
					trim(root, V(wide * 0.94, 2, 30), seats, shade)
					for _ = 1, 3 do
						local x, z = rng:NextNumber(-0.42, 0.42) * wide, rng:NextNumber(-13, 13)
						local shirts = SportsShapes.SHIRTS
						local shirt = shirts[rng:NextInteger(1, #shirts)]
						trim(root, V(5, 7, 4), seats * CFrame.new(x, 4, z), shirt)
					end
				end
			end
		end
	end
end

local function buildCup(root: Instance, foot: Vector3)
	local function ring(radius: number, low: number, high: number, tint: Color3?): BasePart
		local at = foot + V(0, (low + high) / 2 * CUP, 0)
		return shine(disc(root, radius, (high - low) * CUP, at, tint or GOLD))
	end
	ring(56, 0, 0.05, NIGHT)
	ghost(ring(56.6, 0.02, 0.03, CYAN)).Material = NEON
	ring(48, 0.05, 0.14, NIGHT)
	ghost(ring(48.5, 0.11, 0.125, GOLD))
	ring(38, 0.14, 0.17)
	ring(30, 0.17, 0.2, DEEP)
	ring(21, 0.2, 0.24)
	ring(10, 0.24, 0.42)
	ring(16, 0.3, 0.34, DEEP)
	ring(14, 0.4, 0.43)
	-- The bowl grows in smooth steps.
	for i = 0, 8 do
		local share = i / 8
		local radius = 18 + 28 * math.sin(share * math.pi / 2)
		ring(radius, 0.43 + share * 0.24, 0.462 + share * 0.24, if i % 4 == 3 then DEEP else GOLD)
	end
	ring(46, 0.7, 0.9)
	ghost(ring(46.6, 0.73, 0.745, PINK)).Material = NEON
	ghost(ring(46.6, 0.865, 0.88, CYAN)).Material = NEON
	ring(51, 0.9, 0.94)
	ghost(ring(44, 0.94, 0.942, NIGHT))

	local look = CFrame.new(foot) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local points = {
			V(side * 44, 0.86 * CUP, 0),
			V(side * 62, 0.88 * CUP, 0),
			V(side * 74, 0.8 * CUP, 0),
			V(side * 74, 0.68 * CUP, 0),
			V(side * 62, 0.57 * CUP, 0),
			V(side * 34, 0.53 * CUP, 0),
		}
		for i = 2, #points do
			local reach = (points[i] - points[i - 1]).Unit * 2.4
			local a, b = look * (points[i - 1] - reach), look * (points[i] + reach)
			ghost(shine(Kit.beam(root, a, b, 10, if i % 2 == 0 then GOLD else DEEP)))
		end
	end
	local badge = look * CFrame.new(0, 0.805 * CUP, -47)
	SportsShapes.star(root, badge, 38, WHITE)
	local star = look * CFrame.new(0, 1.12 * CUP, 0)
	SportsShapes.star(root, star, 46, GOLD)
	Kit.ring(root, star.Position, 40, 24, 1.4, 2.4, CYAN, NEON)
	local lamp = trim(root, Vector3.one, star, GOLD)
	lamp.Transparency = 1
	Kit.light(lamp, GOLD, 60, 3)
	Kit.emitter(lamp, {
		Name = "Glitter",
		Texture = Kit.SPARKLE,
		Rate = 9,
		Lifetime = NumberRange.new(3, 5),
		Speed = NumberRange.new(8, 16),
		SpreadAngle = Vector2.new(180, 180),
		Acceleration = V(0, -9, 0),
		LightEmission = 1,
		LightInfluence = 0,
		Size = NumberSequence.new(5, 0),
		Color = ColorSequence.new(GOLD),
	})
end

local function buildGate(root: Instance, centre: Vector3)
	local look = CFrame.new(centre + V(0, 0, 118)) * CFrame.Angles(0, math.pi, 0)
	for _, side in { -1, 1 } do
		local foot = look * CFrame.new(side * 50, 0, 0)
		part(root, V(22, 104, 20), foot * CFrame.new(0, 52, 0), NIGHT)
		for i = 0, 4 do
			local tint = if i % 2 == 0 then ORANGE else CYAN
			trim(root, V(22.8, 1.8, 20.8), foot * CFrame.new(0, 14 + i * 19, 0), tint, NEON)
		end
		part(root, V(28, 5, 26), foot * CFrame.new(0, 106, 0), WHITE)
		SportsShapes.cup(root, foot * V(0, 108.4, 0), 34, GOLD, 0)
		-- Long banners with a star.
		local banner = foot * CFrame.new(0, 58, -10.6)
		trim(root, V(13, 58, 0.5), banner, if side < 0 then BLUE else PINK, Enum.Material.Fabric)
		SportsShapes.star(root, banner * CFrame.new(0, 10, -0.5), 11, WHITE)
	end
	local beam = look * CFrame.new(0, 78, 0)
	part(root, V(80, 24, 12), beam, NIGHT)
	trim(root, V(80, 1.6, 12.8), beam * CFrame.new(0, 12.6, 0), GOLD, NEON)
	trim(root, V(80, 1.6, 12.8), beam * CFrame.new(0, -12.6, 0), GOLD, NEON)
	local board = beam * CFrame.new(0, 0, -6.4)
	SportsShapes.sign(root, V(74, 19, 0.6), board, "HALLE DER LEGENDEN", GOLD, NIGHT)
	-- A carpet of light leads to the cup.
	for i = 0, 3 do
		local step = look * CFrame.new(0, 0, 6 + i * 13)
		SportsShapes.paint(root, step, 62 - i * 3, 11, 0.3, if i % 2 == 0 then BLUE else CYAN)
	end
end

function SportsStadium.build(root: Instance, rng: Random)
	local centre = SportsMap.ORIGIN + SportsMap.STADIUM.at
	disc(root, 134, 5, centre - V(0, 2.4, 0), Color3.fromRGB(70, 80, 120), Enum.Material.Concrete)
	buildBowl(root, centre, rng)
	buildCup(root, centre)
	buildGate(root, centre)
end

return SportsStadium
