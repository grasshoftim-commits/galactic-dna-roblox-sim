--!strict
-- The ghost hour on the horror planet, see GhostHour: the bell tolls, the light of every lantern
-- becomes a column that is seen from far away, then it gets dark and black hands reach out of the
-- ground around whoever stands outside of the light. The server decides who gets hurt.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local ClientState = require(script.Parent.Parent.ClientState)
local GhostHour = require(Shared.Util.GhostHour)
local HorrorMap = require(Shared.Util.HorrorMap)
local Sfx = require(script.Parent.Parent.Sfx)
local Ui = require(script.Parent.Parent.Ui)

local HANDS = 9
local NEAR, FAR = 4.5, 10 -- distance of a hand from the player
local LOST = 15 -- then it goes down and comes up again closer
local GROW_SECONDS = 0.45
local COLUMN = 90
local WARM = Color3.fromRGB(255, 205, 110)
local SHADOW, CLAW = Color3.fromRGB(20, 12, 34), Color3.fromRGB(170, 70, 255)
local NIGHT_TINT = Color3.fromRGB(150, 130, 215)
local WHITE = Color3.new(1, 1, 1)
local HIDDEN = CFrame.new(0, -500, 0)
local V, Angles = Vector3.new, CFrame.Angles

-- One hand: pieces with their place above the ground, when it is fully out. The fingers bend at
-- `curl`, the pieces of one finger in turn.
type Piece = { part: BasePart, at: CFrame, finger: number, joint: number }
type Hand = {
	pieces: { Piece },
	spot: Vector3,
	turn: number,
	size: number,
	grown: number,
	leaving: boolean,
	seed: number,
}

local GhostFx = {}

local folder: Folder
local columns: { BasePart } = {}
local discs: { BasePart } = {}
local hands: { Hand } = {}
local parts: { BasePart } = {}
local frames: { CFrame } = {}
local tone: ColorCorrectionEffect
local banner: TextLabel
local guide: Beam
local guideFrom: Attachment
local guideTo: Attachment
local rng = Random.new()

local dark, lit = 0, 0 -- 0 to 1, smoothed
local lastPhase: GhostHour.Phase = "Calm"

local function newPart(size: Vector3, color: Color3, material: Enum.Material): Part
	local part = Instance.new("Part")
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Material = material
	part.Size = size
	part.Color = color
	part.CFrame = HIDDEN
	part.Parent = folder
	return part
end

local function buildLights()
	for _, light in HorrorMap.LIGHTS do
		local ground = HorrorMap.ORIGIN + light.at + V(0, HorrorMap.heightAt(light.at), 0)
		local upright = CFrame.new(ground) * Angles(0, 0, math.pi / 2)
		local wide = light.radius * 2
		local disc = newPart(V(0.12, wide, wide), WARM, Enum.Material.Neon)
		disc.Shape = Enum.PartType.Cylinder
		disc.CFrame = upright * CFrame.new(0.32, 0, 0)
		table.insert(discs, disc)
		local column = newPart(V(COLUMN, wide * 0.8, wide * 0.8), WARM, Enum.Material.Neon)
		column.Shape = Enum.PartType.Cylinder
		column.CFrame = upright * CFrame.new(COLUMN / 2, 0, 0)
		table.insert(columns, column)
	end
end

local function buildHand(seed: number): Hand
	local pieces: { Piece } = {}
	local function piece(size: Vector3, at: CFrame, color: Color3, finger: number, joint: number)
		local neon = color == CLAW
		local part = newPart(size, color, if neon then Enum.Material.Neon else Enum.Material.Slate)
		table.insert(pieces, { part = part, at = at, finger = finger, joint = joint })
		table.insert(parts, part)
		table.insert(frames, HIDDEN)
	end
	piece(V(0.9, 5, 0.8), CFrame.new(0, 0.7, 0), SHADOW, 0, 0)
	piece(V(1.9, 1.7, 0.8), CFrame.new(0, 3.9, 0), SHADOW, 0, 0)
	for finger = 1, 4 do
		local root = CFrame.new((finger - 2.5) * 0.52, 4.7, 0) * Angles(0, 0, (2.5 - finger) * 0.12)
		piece(V(0.4, 1.3, 0.4), root, SHADOW, finger, 1)
		piece(V(0.32, 1.3, 0.32), root, SHADOW, finger, 2)
		piece(V(0.2, 0.6, 0.2), root, CLAW, finger, 3)
	end
	local thumb = CFrame.new(1, 3.6, 0) * Angles(0, 0, -0.9)
	piece(V(0.42, 1.2, 0.42), thumb, SHADOW, 5, 1)
	piece(V(0.22, 0.7, 0.22), thumb, CLAW, 5, 3)
	return {
		pieces = pieces,
		spot = Vector3.zero,
		turn = 0,
		size = rng:NextNumber(0.75, 1.35),
		grown = 0,
		leaving = true,
		seed = seed * 1.7,
	}
end

local function buildScreen()
	local gui = Ui.screen("GhostHour", 5)
	banner = Ui.label("", 26, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.22),
		Size = UDim2.new(0.9, 0, 0, 64),
		TextStrokeTransparency = 0.15,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		Visible = false,
		Parent = gui,
	})
	tone = Instance.new("ColorCorrectionEffect")
	tone.Name = "GhostHour"
	tone.Enabled = false
	tone.Parent = Lighting
end

local function buildGuide()
	local anchor = newPart(Vector3.one, WHITE, Enum.Material.SmoothPlastic)
	anchor.Transparency = 1
	guideFrom, guideTo = Instance.new("Attachment"), Instance.new("Attachment")
	guideFrom.Parent, guideTo.Parent = anchor, anchor
	anchor.CFrame = CFrame.new(HorrorMap.ORIGIN)
	guide = Instance.new("Beam")
	guide.Attachment0, guide.Attachment1 = guideFrom, guideTo
	guide.FaceCamera = true
	guide.LightEmission = 1
	guide.LightInfluence = 0
	guide.Width0, guide.Width1 = 0.5, 1.4
	guide.Color = ColorSequence.new(WARM)
	guide.Transparency = NumberSequence.new(0.35)
	guide.Enabled = false
	guide.Parent = anchor
end

-- Comes out of the ground somewhere around the player.
local function rise(hand: Hand, offset: Vector3)
	local angle, far = rng:NextNumber(0, math.pi * 2), rng:NextNumber(NEAR, FAR)
	local spot = V(offset.X, 0, offset.Z) + V(math.cos(angle), 0, math.sin(angle)) * far
	if HorrorMap.isBlocked(spot, 1) or GhostHour.inLight(spot) then
		return -- tries again in the next frame
	end
	hand.spot = spot + V(0, HorrorMap.heightAt(spot), 0)
	hand.leaving = false
end

local function moveHands(offset: Vector3?, time: number, dt: number)
	local index = 0
	for _, hand in hands do
		local at = hand.spot
		if offset and hand.leaving and hand.grown <= 0 then
			rise(hand, offset)
			at = hand.spot
		elseif
			not offset
			or V(offset.X - at.X, 0, offset.Z - at.Z).Magnitude > LOST
			or GhostHour.inLight(at)
		then
			hand.leaving = true
		end
		local way = if hand.leaving then -1.6 else 1
		hand.grown = math.clamp(hand.grown + way * dt / GROW_SECONDS, 0, 1)
		if offset then
			hand.turn = math.atan2(at.X - offset.X, at.Z - offset.Z)
		end
		local out = hand.grown * hand.grown * (3 - 2 * hand.grown)
		local sway = math.sin(time * 3.1 + hand.seed)
		-- Leans towards the player and closes the fingers again and again.
		local base = CFrame.new(HorrorMap.ORIGIN + at)
			* CFrame.new(0, -6.5 * hand.size * (1 - out), 0)
			* Angles(0, hand.turn, 0)
			* Angles(-0.3 - 0.16 * sway, 0, sway * 0.12)
		local close = 0.35 + 0.3 * math.sin(time * 5.3 + hand.seed * 2)
		for _, piece in hand.pieces do
			index += 1
			if hand.grown <= 0 then
				frames[index] = HIDDEN
				continue
			end
			local place = piece.at
			local size = piece.part.Size.Y
			if piece.joint == 1 then
				place *= Angles(-close * 0.5, 0, 0) * CFrame.new(0, size / 2 / hand.size, 0)
			elseif piece.joint == 2 then
				place *= Angles(-close * 0.5, 0, 0) * CFrame.new(0, 1.2, 0)
				place *= Angles(-close * 1.2, 0, 0) * CFrame.new(0, 0.6, 0)
			elseif piece.joint == 3 then
				place *= Angles(-close * 0.5, 0, 0) * CFrame.new(0, 1.15, 0)
				if piece.finger < 5 then
					place *= Angles(-close * 1.2, 0, 0) * CFrame.new(0, 1.2, 0)
				end
				place *= Angles(-close, 0, 0) * CFrame.new(0, 0.25, 0)
			end
			frames[index] = base * (place.Rotation + place.Position * hand.size)
		end
	end
	Workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged)
end

local function announce(phase: GhostHour.Phase, left: number, safe: boolean)
	local seconds = math.ceil(left)
	if phase == "Bell" then
		banner.Text = if safe
			then `🔔 GEISTERSTUNDE in {seconds}\nHier im Licht bist du sicher!`
			else `🔔 GEISTERSTUNDE in {seconds}\nLauf ins Licht einer Laterne!`
		banner.TextColor3 = WARM
	elseif phase == "Dark" then
		banner.Text = if safe
			then `👻 Bleib im Licht! Noch {seconds}`
			else `👻 GEISTERSTUNDE! Noch {seconds}`
		banner.TextColor3 = if safe then WARM else CLAW:Lerp(WHITE, 0.4)
	end
	banner.Visible = phase ~= "Calm"
end

local function clear()
	folder.Parent = nil
	tone.Enabled = false
	banner.Visible = false
	guide.Enabled = false
	dark, lit = 0, 0
	lastPhase = "Calm"
	for _, hand in hands do
		hand.grown, hand.leaving = 0, true
	end
end

local function update(dt: number)
	local snapshot = ClientState.get()
	local here = snapshot ~= nil
		and snapshot.location == "Planet"
		and snapshot.planet == "horror"
		and not Players.LocalPlayer:GetAttribute("Flying")
	if not here then
		if folder.Parent then
			clear()
		end
		return
	end
	folder.Parent = Workspace

	local time = Workspace:GetServerTimeNow()
	local phase, left = GhostHour.at(time)
	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local offset = if root and root:IsA("BasePart") then root.Position - HorrorMap.ORIGIN else nil
	local safe = offset == nil or GhostHour.inLight(offset)

	if phase ~= lastPhase then
		if phase == "Bell" and left > GhostHour.BELL - 1.5 then
			Sfx.play("ghostBell")
		elseif phase == "Dark" and left > GhostHour.DARK - 1.5 then
			Sfx.play("ghostHour")
		end
		lastPhase = phase
	end
	announce(phase, left, safe)

	local quick = 1 - math.exp(-4 * dt)
	dark += ((if phase == "Dark" then 1 elseif phase == "Bell" then 0.35 else 0) - dark) * quick
	lit += ((if phase == "Calm" then 0 else 1) - lit) * quick
	tone.Enabled = dark > 0.01
	tone.Brightness = -0.13 * dark
	tone.Contrast = 0.12 * dark
	tone.Saturation = -0.3 * dark
	tone.TintColor = WHITE:Lerp(NIGHT_TINT, dark)
	-- A weak spot of light always shows where one is safe.
	local pulse = 0.5 + 0.5 * math.sin(time * 5)
	for index, disc in discs do
		disc.Transparency = 0.93 - lit * (0.33 + 0.12 * pulse)
		columns[index].Transparency = 1 - lit * (0.09 + 0.05 * pulse)
	end

	guide.Enabled = offset ~= nil and phase ~= "Calm" and not safe
	if offset and guide.Enabled then
		local goal = GhostHour.nearest(offset)
		local ground = V(0, HorrorMap.heightAt(goal) + 2, 0)
		guideFrom.WorldPosition = HorrorMap.ORIGIN + offset - V(0, 2, 0)
		guideTo.WorldPosition = HorrorMap.ORIGIN + goal + ground
	end
	moveHands(if phase == "Dark" and not safe then offset else nil, time, dt)
end

function GhostFx.init()
	folder = Instance.new("Folder")
	folder.Name = "GhostFx"
	buildLights()
	for index = 1, HANDS do
		table.insert(hands, buildHand(index))
	end
	buildScreen()
	buildGuide()
end

function GhostFx.start()
	RunService.PreRender:Connect(update)
end

return GhostFx
