--!strict
-- The trader shows a gun only once it can be bought, so every player sees other stands: guns that
-- are still to come are nothing but black shapes, and their plates do not tell what they are.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Guns = require(Shared.Guns)

local SECRET = "🔒 Geheim"
local BLACK = Color3.new(0, 0, 0)

local GunShow = {}

-- What a plate or a gun really looks like is kept in attributes on the thing itself: a table with weak
-- keys forgets instances that still exist, and then black would pass for the true colour.
local TEXT, COLOR, MATERIAL, REFLECTANCE =
	"TrueText", "TrueColor", "TrueMaterial", "TrueReflectance"

local known = 1

local function paint(piece: Instance, open: boolean)
	if piece:IsA("TextLabel") then
		local text = piece:GetAttribute(TEXT)
		if typeof(text) ~= "string" then
			text = piece.Text
			piece:SetAttribute(TEXT, text)
		end
		piece.Text = if open then text else SECRET
	elseif piece:IsA("Light") or piece:IsA("ParticleEmitter") or piece:IsA("Beam") then
		piece.Enabled = open
	end
end

local function shade(part: BasePart, open: boolean)
	if part:GetAttribute(COLOR) == nil then
		part:SetAttribute(COLOR, part.Color)
		part:SetAttribute(MATERIAL, part.Material.Name)
		part:SetAttribute(REFLECTANCE, part.Reflectance)
	end
	if open then
		part.Color = part:GetAttribute(COLOR) :: Color3
		part.Material = (Enum.Material :: any)[part:GetAttribute(MATERIAL)]
		part.Reflectance = part:GetAttribute(REFLECTANCE) :: number
	else
		-- Neon would stay visible as a glow, and metal would mirror the surroundings.
		part.Color = BLACK
		part.Material = Enum.Material.SmoothPlastic
		part.Reflectance = 0
	end
end

local function show(exhibit: Instance)
	local id = exhibit:GetAttribute("Gun")
	local open = typeof(id) == "string" and Guns.isOpen(id, known)
	-- Plates keep their colour, only their text changes.
	local gun = exhibit:IsA("Model")
	for _, piece in exhibit:GetDescendants() do
		if gun and piece:IsA("BasePart") then
			shade(piece, open)
		else
			paint(piece, open)
		end
	end
end

local function onAdded(exhibit: Instance)
	show(exhibit)
	exhibit.DescendantAdded:Connect(function()
		task.defer(show, exhibit) -- streamed in later
	end)
end

function GunShow.start()
	CollectionService:GetInstanceAddedSignal(Contract.TAG_GUN):Connect(onAdded)
	for _, exhibit in CollectionService:GetTagged(Contract.TAG_GUN) do
		onAdded(exhibit)
	end
	ClientState.observe(function(snapshot)
		if snapshot.knownGun ~= known then
			known = snapshot.knownGun
			for _, exhibit in CollectionService:GetTagged(Contract.TAG_GUN) do
				show(exhibit)
			end
		end
	end)
end

return GunShow
