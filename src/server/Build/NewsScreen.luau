--!strict
-- The big LED monitor that floats above the leaderboards. Clients draw the news on it, see
-- Controllers.News; the server only builds the case, the hover engines and the running lights.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local NewsStories = require(ReplicatedStorage.Shared.NewsStories)
local ShopProps = require(script.Parent.ShopProps)

local NewsScreen = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon
local WIDTH, HEIGHT = 80, 45 -- 16:9
local CENTRE = Vector3.new(0, 69, 9) -- from the floor below the middle leaderboard
local TILT = math.rad(-7) -- looks down to the avenue a little
local RED = Color3.fromRGB(255, 45, 70)
local CYAN, VIOLET, DARK = Kit.CYAN, Kit.VIOLET, Kit.DARK

local function buildEngine(model: Model, at: CFrame)
	local position = at.Position
	local function up(y: number): Vector3
		return position + Vector3.new(0, y, 0)
	end
	Kit.disc(model, 4.4, 3, up(0), DARK, METAL)
	Kit.disc(model, 4.6, 0.5, up(0.6), CYAN, NEON)
	Kit.disc(model, 3.4, 2, up(2.2), Kit.METAL, METAL)
	Kit.disc(model, 3.6, 1.2, up(-2), Kit.METAL, METAL)
	Kit.disc(model, 3, 0.5, up(-2.6), CYAN, NEON)
	-- Rings of force that keep it in the air.
	for i = 1, 3 do
		Kit.ring(model, up(-3.2 - i * 1.6), 3.4 - i * 0.7, 14, 0.25, 0.45, CYAN, NEON)
	end
	local jet = Kit.trim(model, Vector3.new(1, 1, 1), CFrame.new(up(-2.8)), CYAN)
	jet.Transparency = 1
	Kit.emitter(jet, {
		Texture = Kit.SPARKLE,
		Color = ColorSequence.new(Color3.fromRGB(190, 245, 255), CYAN),
		LightEmission = 1,
		EmissionDirection = Enum.NormalId.Bottom,
		Rate = 10,
		Lifetime = NumberRange.new(0.6, 1),
		Speed = NumberRange.new(6, 9),
		SpreadAngle = Vector2.new(10, 10),
		Size = NumberSequence.new(1.8, 0),
	})
end

-- `stage` is the floor below the middle leaderboard, which looks to the -Z side of it.
function NewsScreen.build(root: Instance, stage: CFrame)
	local model = Instance.new("Model")
	model.Name = "NewsScreen"
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- readable from far away
	local at = stage * CFrame.new(CENTRE) * CFrame.Angles(TILT, 0, 0)

	local screen = Kit.part(
		model,
		Vector3.new(WIDTH, HEIGHT, 0.4),
		at * CFrame.new(0, 0, -1.4),
		Color3.fromRGB(8, 9, 20)
	)
	screen.Name = "Screen"
	screen.CastShadow = false
	CollectionService:AddTag(screen, NewsStories.TAG_SCREEN)

	-- Case with bevelled corners and two bright edges.
	local skin = Kit.skin(model, "news", at)
	Kit.part(skin, Vector3.new(WIDTH + 6, HEIGHT + 2, 2.4), at, DARK, METAL)
	Kit.part(skin, Vector3.new(WIDTH + 1, HEIGHT + 7, 2.4), at, DARK, METAL)
	Kit.part(
		skin,
		Vector3.new(WIDTH - 8, HEIGHT - 8, 3),
		at * CFrame.new(0, 0, 2.4),
		Kit.METAL,
		METAL
	)
	for _, side in { -1, 1 } do
		local row = at * CFrame.new(0, side * (HEIGHT / 2 + 0.45), -1.5)
		Kit.neon(model, Vector3.new(WIDTH + 1.8, 0.7, 0.7), row, RED)
		local column = at * CFrame.new(side * (WIDTH / 2 + 0.45), 0, -1.5)
		Kit.neon(model, Vector3.new(0.7, HEIGHT + 0.4, 0.7), column, RED)
		local top = at * CFrame.new(0, side * (HEIGHT / 2 + 3.6), 0)
		Kit.neon(model, Vector3.new(WIDTH, 0.5, 2.7), top, CYAN)
		local flank = at * CFrame.new(side * (WIDTH / 2 + 3.1), 0, 0)
		Kit.neon(model, Vector3.new(0.5, HEIGHT, 2.7), flank, VIOLET)
		-- Fat LED lamps that run around the picture.
		for i = 1, 20 do
			local x = (i - 10.5) * WIDTH / 20
			local spot = at * CFrame.new(x, side * (HEIGHT / 2 + 2.1), -1.4)
			local lamp = Kit.trim(model, Vector3.new(1.3, 1.3, 0.6), spot, Kit.PANEL, NEON)
			ShopProps.animate(lamp, "Chase", side * i)
		end
		for i = 1, 11 do
			local y = (i - 6) * HEIGHT / 11
			local spot = at * CFrame.new(side * (WIDTH / 2 + 1.9), y, -1.4)
			local lamp = Kit.trim(model, Vector3.new(1.3, 1.3, 0.6), spot, Kit.PANEL, NEON)
			ShopProps.animate(lamp, "Chase", side * i)
		end
		-- Arm with a hover engine.
		local shoulder = at * Vector3.new(side * (WIDTH / 2 + 2), -HEIGHT / 4, 1)
		local engine = CFrame.new(at * Vector3.new(side * (WIDTH / 2 + 9), -HEIGHT / 4 - 3, 1))
		Kit.beam(model, shoulder, engine.Position, 2.2, Kit.METAL, METAL)
		buildEngine(model, engine)
	end

	-- Sign on top with antennas, and the name on the back for those who fly by.
	local plate = at * CFrame.new(0, HEIGHT / 2 + 6.4, 0)
	local sign = Kit.part(model, Vector3.new(34, 5.4, 1.6), plate, DARK, METAL)
	Kit.text(sign, NewsStories.SHOW, Color3.fromRGB(255, 255, 255), true)
	Kit.neon(model, Vector3.new(34.8, 0.5, 1.9), plate * CFrame.new(0, 2.9, 0), RED)
	for _, side in { -1, 1 } do
		local foot = plate * Vector3.new(side * 21, -3, 0)
		local tip = foot + Vector3.new(side * 3, 9, 0)
		Kit.beam(model, foot, tip, 0.5, Kit.METAL, METAL)
		local bulb = Kit.trim(model, Vector3.one * 1.6, CFrame.new(tip), RED, NEON)
		bulb.Shape = Enum.PartType.Ball
		ShopProps.animate(bulb, "Blink", side + 1)
	end
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.CanTouch = false
			part.CastShadow = false
		end
	end
	model.Parent = root
end

return NewsScreen
