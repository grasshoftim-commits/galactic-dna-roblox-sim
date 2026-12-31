--!strict
-- Light, haze and glow of the place where the player is. Flight tells which mood it is; everything
-- that builds its own scene in space holds it, so that no haze lies over that scene.

local ContentProvider = game:GetService("ContentProvider")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Glow = require(script.Parent.Ufo.Glow)
local Moods = require(script.Parent.Moods)

type Mood = Moods.Mood

-- The UFO event pulls every mood a little towards green; the tint is multiplied.
local GREEN_AMBIENT, GREEN_AMBIENT_SHARE = Color3.fromRGB(84, 158, 104), 0.4
local GREEN_SHIFT, GREEN_SHIFT_SHARE = Color3.fromRGB(12, 72, 24), 0.6
local GREEN_FOG, GREEN_FOG_SHARE = Color3.fromRGB(34, 104, 52), 0.4
local GREEN_AIR, GREEN_AIR_SHARE = Color3.fromRGB(60, 210, 100), 0.6
local GREEN_TINT = Color3.fromRGB(222, 255, 226)

-- Pictures around the world. The haze colours the white one, and space is black.
local FACES = { "Bk", "Dn", "Ft", "Lf", "Rt", "Up" }
local BLACK_SKY = "rbxasset://textures/blackBkg_square.png"
local PLAIN_SKY = "rbxasset://textures/SelfView/whiteRect.png"

local Air = {}

local atmosphere: Atmosphere
local bloom: BloomEffect
local colorCorrection: ColorCorrectionEffect
local clouds: Clouds
local skyShown = ""
local place: Mood? = nil -- where the player is
local shown: Mood? = nil -- differs from `place` while something holds the air
local shownGreen = 0 -- share of the UFO event
local holders = 0

function Air.init()
	colorCorrection = Instance.new("ColorCorrectionEffect")
	colorCorrection.Name = "PlanetMood"
	colorCorrection.Parent = Lighting

	-- Soft glow around everything neon: fire, lava, lamps.
	bloom = Instance.new("BloomEffect")
	bloom.Name = "Glow"
	bloom.Parent = Lighting

	atmosphere = Instance.new("Atmosphere")
	atmosphere.Name = "Haze"
	atmosphere.Offset = 0.2
	atmosphere.Glare = 0

	clouds = Instance.new("Clouds")
	task.spawn(function()
		local pictures = { PLAIN_SKY }
		for _, face in FACES do
			table.insert(pictures, `rbxasset://textures/sky/sky512_{face:lower()}.tex`)
		end
		pcall(ContentProvider.PreloadAsync, ContentProvider, pictures)
	end)
end

local function setSky(kind: string)
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if kind == skyShown or not sky then
		return
	end
	skyShown = kind
	for _, face in FACES do
		(sky :: any)[`Skybox{face}`] = if kind == "Blue"
			then `rbxasset://textures/sky/sky512_{face:lower()}.tex`
			elseif kind == "Plain" then PLAIN_SKY
			else BLACK_SKY
	end
end

-- Follows the UFO event, so it has to be called every frame.
function Air.refresh()
	local mood = if holders > 0 then Moods.SPACE else place
	local green = Glow.amount()
	if not mood or (shown == mood and shownGreen == green) then
		return
	end
	shown, shownGreen = mood, green
	Lighting.Ambient = mood.ambient:Lerp(GREEN_AMBIENT, GREEN_AMBIENT_SHARE * green)
	Lighting.OutdoorAmbient = mood.outdoor:Lerp(GREEN_AMBIENT, GREEN_AMBIENT_SHARE * green)
	Lighting.Brightness = mood.brightness
	Lighting.ClockTime = mood.clock
	Lighting.EnvironmentDiffuseScale = mood.bounce
	Lighting.ColorShift_Top = mood.shift:Lerp(GREEN_SHIFT, GREEN_SHIFT_SHARE * green)
	Lighting.FogColor = mood.fogColor:Lerp(GREEN_FOG, GREEN_FOG_SHARE * green)
	Lighting.FogStart = 0
	Lighting.FogEnd = mood.fogEnd
	local tint = mood.tint
	local greenest = Color3.new(tint.R * GREEN_TINT.R, tint.G * GREEN_TINT.G, tint.B * GREEN_TINT.B)
	colorCorrection.TintColor = tint:Lerp(greenest, green)
	colorCorrection.Contrast = mood.contrast
	colorCorrection.Saturation = mood.saturation
	local air = mood.air
	if air then
		atmosphere.Color = air.near:Lerp(GREEN_AIR, GREEN_AIR_SHARE * green)
		atmosphere.Decay = air.far:Lerp(GREEN_AIR, GREEN_AIR_SHARE * green)
		atmosphere.Density = air.density
		atmosphere.Haze = air.haze
	end
	setSky(if air and air.sky then air.sky else "Space")
	local above = air and air.clouds
	if above then
		clouds.Color = above.color:Lerp(GREEN_AIR, GREEN_AIR_SHARE * green)
		clouds.Cover, clouds.Density = above.cover, above.density
	end
	clouds.Parent = if above then Workspace.Terrain else nil
	-- The shows have a strong glow of their own.
	bloom.Intensity = if air then 0.4 else 0.3
	bloom.Size = if air then 24 else 18
	bloom.Threshold = if air then 1.4 else 1.5
	atmosphere.Parent = if air then Lighting else nil
end

function Air.apply(mood: Mood)
	place = mood
	Air.refresh()
end

-- Is there an open sky above, which hides the stars?
function Air.isDay(): boolean
	local air = shown and shown.air
	return air ~= nil and air.sky ~= nil
end

-- Colour of the floating lights, nil where there are none.
function Air.mote(): Color3?
	local air = shown and shown.air
	return if air then air.mote else nil
end

-- Clear space until the returned function is called.
function Air.hold(): () -> ()
	holders += 1
	Air.refresh()
	local held = true
	return function()
		if held then
			held = false
			holders -= 1
			Air.refresh()
		end
	end
end

return Air
