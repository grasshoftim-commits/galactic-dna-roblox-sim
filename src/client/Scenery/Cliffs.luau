--!strict
-- Covers the walls around a planet with crooked stones, and hangs ledges, flowers, lanterns and
-- waterfalls on them. Asks the finished world where its walls are, so it fits every planet.

local Blocks = require(script.Parent.Blocks)
local Life = require(script.Parent.Life)
local Models = require(script.Parent.Models)
local Shapes = require(script.Parent.Shapes)
local Themes = require(script.Parent.Themes)

local VARIANTS = 3
local LOOK_HEIGHT = 5 -- at which it looks for walls
local INSIDE, OUTSIDE = 34, 30 -- studs around the edge of the planet
local BEHIND = 90 -- how far away the next step may be
local LEAST_WALL, MOST_WALL = 10, 62
local LEDGE_WALL = 19
local LEDGE_EVERY, BASKET_EVERY = 5, 2
local FALLS = 4
local FALL_WALL = 14

export type Place = {
	id: string, -- of the planet
	origin: Vector3,
	radius: number,
	folder: Folder,
	landscape: Instance, -- what the server built
	theme: Themes.Theme,
	params: RaycastParams, -- hits only the landscape
	alive: () -> boolean, -- false as soon as the player has left
	share: number, -- less than 1 on weak devices
}
type Wall = { foot: CFrame, height: number }

local Cliffs = {}

-- Top of a part that stands upright.
local function top(part: BasePart): number
	local frame, half = part.CFrame, part.Size / 2
	return part.Position.Y
		+ math.abs(frame.XVector.Y) * half.X
		+ math.abs(frame.YVector.Y) * half.Y
		+ math.abs(frame.ZVector.Y) * half.Z
end

-- The first wall in this direction that rises above `base`.
local function find(place: Place, angle: number, base: number, reach: number): Wall?
	local out = Vector3.new(math.sin(angle), 0, math.cos(angle))
	local from = place.origin + out * (place.radius - INSIDE) + Vector3.yAxis * (base + LOOK_HEIGHT)
	local hit = workspace:Raycast(from, out * (INSIDE + reach), place.params)
	if not hit or not hit.Instance:IsA("BasePart") or math.abs(hit.Normal.Y) > 0.3 then
		return nil
	end
	local wall = hit.Instance :: BasePart
	if wall.Parent ~= place.landscape or wall.Transparency > 0.5 then
		return nil -- a landmark like the volcano, or an invisible wall
	end
	local height = top(wall) - place.origin.Y - base
	local wide = math.max(wall.Size.X, wall.Size.Z)
	if height < LEAST_WALL or height > MOST_WALL or wide < 12 then
		return nil -- a tree or a house
	end
	local normal = (hit.Normal * Vector3.new(1, 0, 1)).Unit
	if normal:Dot(-out) < 0.75 then
		normal = -out -- the side of a stone
	end
	local foot = Vector3.new(hit.Position.X, place.origin.Y + base, hit.Position.Z)
	return { foot = CFrame.lookAt(foot, foot + normal), height = height }
end

local function hangLantern(
	place: Place,
	life: Life.Life,
	shape: Blocks.Shape,
	hook: CFrame,
	lit: boolean
)
	local frame = Blocks.place(shape, place.folder, hook, Vector3.one)
	local lamp = Instance.new("Part")
	lamp.Name = "Lamp"
	lamp.Anchored = true
	lamp.CanCollide, lamp.CanTouch, lamp.CanQuery = false, false, false
	lamp.CastShadow = false
	lamp.Material = Enum.Material.Neon
	lamp.Color = place.theme.lamp:Lerp(Color3.new(0, 0, 0), 0.12)
	lamp.Size = Vector3.new(1, 1.5, 1)
	lamp.CFrame = hook * CFrame.new(0, -1.8, 0)
	if lit then
		local light = Instance.new("PointLight")
		light.Color = place.theme.lamp
		light.Range = 30
		light.Brightness = 1.7
		light.Shadows = false
		light.Parent = lamp
	end
	lamp.Parent = place.folder
	Life.swing(life, hook, { frame, lamp }, 0.09)
end
Cliffs.hangLantern = hangLantern

-- Yields between the pieces.
function Cliffs.build(
	place: Place,
	life: Life.Life,
	lantern: Blocks.Shape,
	plants: { Blocks.Shape }
)
	local theme, folder = place.theme, place.folder
	local rng = Random.new(41)
	local count = math.floor(2 * math.pi * place.radius / (Shapes.CLIFF_WIDTH * 0.86))
	local walls: { [number]: Wall } = {}
	local behind: { Wall } = {} -- a higher step of the landscape
	for i = 1, count do
		local angle = i / count * math.pi * 2
		local wall = find(place, angle, 0, OUTSIDE)
		if wall then
			walls[i] = wall
			local second = find(place, angle, wall.height, BEHIND)
			if second then
				table.insert(behind, second)
			end
		end
	end
	local cliffs: { Blocks.Shape } = {}
	for i = 1, VARIANTS do
		cliffs[i] = Models.shape(`{place.id}_cliff{i}`, Shapes.cliff(theme, i * 31))
		task.wait()
	end
	if not place.alive() then
		return
	end
	for i, wall in walls do
		local scale = Vector3.new(1, wall.height / Shapes.CLIFF_HEIGHT, 1)
		local cliff = Blocks.place(cliffs[i % VARIANTS + 1], folder, wall.foot, scale)
		cliff.Name = "Cliff"
		cliff.CastShadow = true
		if i % 12 == 0 then
			task.wait()
		end
	end

	for i, wall in behind do
		local scale = Vector3.new(1.3, wall.height / Shapes.CLIFF_HEIGHT, 1.3)
		Blocks.place(cliffs[i % VARIANTS + 1], folder, wall.foot, scale).Name = "Cliff"
	end

	-- Waterfalls first, they need the space.
	local taken: { [number]: boolean } = {}
	local fall = Blocks.shape(Shapes.fall(theme))
	local pool = Blocks.shape(Shapes.pool(theme))
	if not place.alive() then
		return
	end
	for index = 1, FALLS do
		-- Not behind the rockets and not behind the landmark.
		local wanted = math.floor(count * ({ 0.14, 0.34, 0.66, 0.86 })[index])
		for try = 0, 8 do
			local spot = (wanted + (if try % 2 == 0 then 1 else -1) * (try // 2) - 1) % count + 1
			local wall = walls[spot]
			if wall and wall.height >= FALL_WALL and not taken[spot] then
				taken[spot] = true
				taken[spot % count + 1] = true
				local foot = wall.foot * CFrame.new(0, 0, -5.6)
				local sheet = Blocks.place(fall, folder, foot, Vector3.new(1, wall.height + 1, 1))
				sheet.Transparency = if theme.shines then 0 else 0.12
				sheet.Reflectance = if theme.shines then 0 else 0.06
				local lip = Blocks.place(
					fall,
					folder,
					foot * CFrame.new(0, wall.height + 0.6, 0.4) * CFrame.Angles(math.rad(90), 0, 0),
					Vector3.new(1, 7, 1)
				)
				lip.Transparency = sheet.Transparency
				Blocks.place(pool, folder, foot * CFrame.new(0, 0, -2.5), Vector3.one)
				Life.fall(life, foot, wall.height, theme, folder)
				break
			end
		end
	end

	local ledge = Models.shape(`{place.id}_ledge`, Shapes.ledge(theme, 3))
	local basket = Models.shape(`{place.id}_basket`, Shapes.basket(theme))
	if not place.alive() then
		return
	end
	for i, wall in walls do
		if taken[i] then
			continue
		end
		if i % LEDGE_EVERY == 0 and wall.height >= LEDGE_WALL then
			local y = wall.height * rng:NextNumber(0.42, 0.58)
			local foot = wall.foot * CFrame.new(0, y, -2)
			Blocks.place(ledge, folder, foot, Vector3.one).CastShadow = true
			for k = 1, 4 do
				local plant = plants[rng:NextInteger(1, #plants)]
				local spot = foot * CFrame.new(-7 + k * 2.8, 0, -rng:NextNumber(2.2, 4.4))
				Blocks.place(plant, folder, spot, Vector3.one * rng:NextNumber(0.9, 1.4))
			end
			hangLantern(
				place,
				life,
				lantern,
				foot * CFrame.new(0, -3.6, -6),
				i % (LEDGE_EVERY * 2) == 0
			)
		elseif i % BASKET_EVERY == 0 then
			local hook = wall.foot * CFrame.new(rng:NextNumber(-7, 7), wall.height - 0.5, -7)
			local size = rng:NextNumber(1, 1.5)
			local part = Blocks.place(basket, folder, hook, Vector3.one * size)
			if #(basket.more or {}) == 0 then
				Life.swing(life, hook, { part }, 0.07)
			end
		end
		if i % 8 == 0 then
			task.wait()
		end
	end
end

return table.freeze(Cliffs)
