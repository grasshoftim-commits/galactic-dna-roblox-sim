--!strict
-- The two glowing lanes between the gun trader and the leaderboard. LobbyMap.PADS says where they
-- are, clients add the running arrows (PadFx), Systems/SpeedPads makes players faster.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = require(script.Parent.Kit)
local LobbyMap = require(ReplicatedStorage.Shared.Util.LobbyMap)

local SpeedPads = {}

local METAL = Enum.Material.SmoothPlastic
local NEON = Enum.Material.Neon

local function buildPad(folder: Folder, pad: LobbyMap.Pad)
	local at = CFrame.lookAt(pad.from, pad.to) -- runs to -Z
	local length = (pad.to - pad.from).Magnitude
	local middle = at * CFrame.new(0, 0, -length / 2)
	local width, top = pad.width, LobbyMap.PAD_TOP

	local slab = Vector3.new(width, top + 0.1, length)
	Kit.part(folder, slab, middle * CFrame.new(0, (top - 0.1) / 2, 0), Kit.DARK, METAL).CastShadow =
		false
	local shine = Vector3.new(width - 1.2, 0.03, length - 0.6)
	Kit.trim(folder, shine, middle * CFrame.new(0, top, 0), pad.color, NEON).Transparency = 0.72
	for _, side in { -1, 1 } do
		local edge = middle * CFrame.new(side * (width / 2 - 0.2), top, 0)
		Kit.trim(folder, Vector3.new(0.4, 0.16, length), edge, pad.color, NEON)
		-- Low posts mark both ends.
		for _, z in { -0.4, 0.4 - length } do
			local post = at * CFrame.new(side * (width / 2 + 0.35), 1.2, z)
			Kit.trim(folder, Vector3.new(0.6, 2.4, 0.6), post, Kit.DARK, METAL)
			Kit.trim(
				folder,
				Vector3.new(0.7, 0.4, 0.7),
				post * CFrame.new(0, 1, 0),
				pad.color,
				NEON
			)
		end
	end
	for _, z in { -0.2, 0.2 - length } do
		local bar = at * CFrame.new(0, top, z)
		Kit.trim(folder, Vector3.new(width - 0.8, 0.16, 0.4), bar, pad.color, NEON)
	end

	-- Lies on the floor, readable for whoever is about to run.
	local plate = at
		* CFrame.new(0, top + 0.03, -LobbyMap.PAD_LABEL / 2 - 0.4)
		* CFrame.Angles(math.rad(90), 0, 0)
		* CFrame.Angles(0, 0, math.pi)
	local size = Vector3.new(width - 1, LobbyMap.PAD_LABEL - 0.6, 0.06)
	Kit.text(Kit.trim(folder, size, plate, Kit.DARK, METAL), pad.label, pad.color)
end

function SpeedPads.build(root: Instance)
	local folder = Instance.new("Folder")
	folder.Name = "SpeedPads"
	for _, pad in LobbyMap.PADS do
		buildPad(folder, pad)
	end
	folder.Parent = root
end

return SpeedPads
