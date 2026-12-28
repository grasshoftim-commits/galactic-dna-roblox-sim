--!strict
-- The trader shows a gun only once it can be bought, so every player sees other stands: guns that
-- are still to come are nothing but black shapes, and their plates do not tell what they are.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local Contract = require(Shared.Contract)
local Guns = require(Shared.Guns)

type Look = { color: Color3, material: Enum.Material, reflectance: number }

local SECRET = "🔒 Geheim"
local BLACK = Color3.new(0, 0, 0)

local GunShow = {}

-- What the plates and the guns really look like; forgotten together with the instances.
local texts: { [TextLabel]: string } = setmetatable({}, { __mode = "k" }) :: any
local looks: { [BasePart]: Look } = setmetatable({}, { __mode = "k" }) :: any
local known = 1

local function paint(piece: Instance, open: boolean)
	if piece:IsA("TextLabel") then
		local text = texts[piece] or piece.Text
		texts[piece] = text
		piece.Text = if open then text else SECRET
	elseif piece:IsA("Light") or piece:IsA("ParticleEmitter") or piece:IsA("Beam") then
		piece.Enabled = open
	end
end

local function shade(part: BasePart, open: boolean)
	local look = looks[part]
	if not look then
		look = { color = part.Color, material = part.Material, reflectance = part.Reflectance }
		looks[part] = look
	end
	-- Neon would stay visible as a glow, and metal would mirror the surroundings.
	part.Color = if open then look.color else BLACK
	part.Material = if open then look.material else Enum.Material.SmoothPlastic
	part.Reflectance = if open then look.reflectance else 0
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
