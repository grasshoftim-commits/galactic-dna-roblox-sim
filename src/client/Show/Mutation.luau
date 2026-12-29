--!strict
-- What happens to a creature that mutates. Golden plates forge it in, diamonds grow around it until
-- they cover it, or the seven colours of the rainbow wind around it. Then the shell bursts and the
-- creature stands there in its new look.

local Workspace = game:GetService("Workspace")

local Cosmos = require(script.Parent.Cosmos)
local Kit = require(script.Parent.Kit)
local Score = require(script.Parent.Score)

export type Shell = {
	step: (share: number, time: number) -> (), -- closed at 1
	burst: () -> (),
}

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local smooth = Kit.smooth
local METAL = Enum.Material.Metal
local SOUNDS = 6 -- how often the shell is heard while it closes

local Mutation = {}

-- Calls `play` again and again while the share rises.
local function ladder(play: (index: number) -> ()): (share: number) -> ()
	local heard = 0
	return function(share)
		local index = math.floor(share * SOUNDS)
		if index > heard and index < SOUNDS then
			heard = index
			play(index)
		end
	end
end

local function throw(
	stage: Kit.Stage,
	at: Vector3,
	pick: (i: number) -> (Vector3, Color3, Enum.Material?)
)
	Kit.wave(stage, at, WHITE, 110, 0.9)
	Kit.burst(stage, at, 70, 75, pick)
end

local function gold(stage: Kit.Stage, at: Vector3, radius: number): Shell
	local COUNT = 96
	local out = Cosmos.spread(COUNT)
	local wide = radius * math.sqrt(4 * math.pi / COUNT) * 1.15
	local tint = Color3.fromRGB(255, 185, 40)
	local parts: { BasePart } = {}
	for i = 1, COUNT do
		local part = Kit.part(stage.folder, V(wide, wide, 0.8), tint)
		part.Material = METAL
		part.Color = tint:Lerp(BLACK, i % 3 * 0.12)
		part.Reflectance = 0.25
		parts[i] = part
	end
	local sound = ladder(function(index)
		Score.play("clank", 0.5 + index * 0.08, 0.8 + index * 0.16)
		Kit.hit(stage, 0.3 + index * 0.08)
	end)
	return {
		step = function(share, time)
			sound(share)
			local places: { CFrame } = {}
			for i, direction in out do
				-- From below to the top, each on its own bow through the picture.
				local born = (1 - direction.Y) / 2 * 0.62
				local come = smooth(born, born + 0.3, share)
				local swing = CFrame.Angles(0, (1 - come) * 4 + time * 0.8, 0)
				local spot = swing * (direction * (radius + (1 - come) ^ 1.5 * 85))
				places[i] = BASE
					* CFrame.new(at)
					* CFrame.lookAt(spot, spot * 2)
					* CFrame.Angles((1 - come) * 9, 0, 0)
				if share > 0.86 then
					parts[i].Material = Enum.Material.Neon
					parts[i].Color = Kit.dim(tint:Lerp(WHITE, (share - 0.86) * 4))
				end
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		burst = function()
			for _, part in parts do
				part:Destroy()
			end
			Score.play("clank", 1.2, 1.5)
			throw(stage, at, function(i)
				local size = wide * (0.3 + i % 3 * 0.2)
				return V(size, size, 0.6), tint:Lerp(BLACK, i % 3 * 0.12), METAL
			end)
		end,
	}
end

local function diamond(stage: Kit.Stage, at: Vector3, radius: number): Shell
	local COUNT = 84
	local out = Cosmos.spread(COUNT)
	local tint = Color3.fromRGB(110, 215, 255)
	local parts: { BasePart } = {}
	local sizes: { Vector3 } = {}
	for i = 1, COUNT do
		local thick = radius * (0.2 + i % 4 * 0.05)
		sizes[i] = V(thick, thick, radius * (0.85 + i % 5 * 0.2))
		local part = Kit.part(stage.folder, V(0.05, 0.05, 0.05), tint:Lerp(WHITE, i % 4 * 0.2))
		if i % 4 ~= 0 then
			part.Material = Enum.Material.Ice
			part.Color = tint:Lerp(WHITE, i % 4 * 0.2)
			part.Reflectance = 0.2
		end
		parts[i] = part
	end
	local sound = ladder(function(index)
		Score.play("crack", 0.6 + index * 0.12, 0.8 + index * 0.12)
		if index % 2 == 0 then
			Score.play("bell", 0.4, 1 + index * 0.1)
		end
		Kit.hit(stage, 0.3 + index * 0.08)
	end)
	return {
		step = function(share, time)
			sound(share)
			local places: { CFrame } = {}
			for i, direction in out do
				-- They shoot out one after the other, and tighten at the end.
				local born = (i * 7 % COUNT) / COUNT * 0.72
				local grown = math.max(Kit.overshoot((share - born) / 0.16), 0)
				if share < born then
					grown = 0
				end
				local size = sizes[i] * math.max(grown, 0.01)
				if grown < 1 or parts[i].Size.Z ~= size.Z then
					parts[i].Size = size
				end
				local far = radius * (1.25 - 0.6 * grown)
				local spot = CFrame.Angles(0, time * 0.5, 0) * (direction * far)
				places[i] = BASE
					* CFrame.new(at)
					* CFrame.lookAt(spot, spot * 2)
					* CFrame.Angles(0, 0, i)
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end,
		burst = function()
			for _, part in parts do
				part:Destroy()
			end
			Score.play("glass", 1.4)
			Score.play("ice", 1)
			throw(stage, at, function(i)
				local long = 2 + i % 5 * 1.4
				return V(1, 1, long),
					tint:Lerp(WHITE, i % 4 * 0.22),
					if i % 3 == 0 then nil else Enum.Material.Ice
			end)
		end,
	}
end

local function rainbow(stage: Kit.Stage, at: Vector3, radius: number): Shell
	local COLORS = 7
	local rings: { Kit.Rig } = {}
	for i = 1, COLORS do
		local rig = Kit.rig(stage.folder)
		local tint = Color3.fromHSV((i - 1) / COLORS, 0.85, 1)
		Kit.ring(rig, CFrame.identity, radius, 2.6, { tint, tint:Lerp(WHITE, 0.35) }, 34)
		rig.hub.CFrame = BASE * CFrame.new(0, 0, -900)
		rings[i] = rig
	end
	local core = Cosmos.orb(stage.folder, WHITE, WHITE)
	local sound = ladder(function(index)
		Score.play("whip", 0.8, 0.8 + index * 0.12)
		Score.play("bell", 0.35 + index * 0.06, 0.8 + index * 0.15)
		Kit.hit(stage, 0.3)
	end)
	return {
		step = function(share, time)
			sound(share)
			for i, rig in rings do
				local born = (i - 1) / COLORS * 0.6
				local come = smooth(born, born + 0.22, share)
				-- Past the camera, over the creature, then around it on an axis of its own.
				local place = V(0, 0, -60 * (1 - come))
				local around = CFrame.Angles(
					math.rad(90) * (1 - come) + time * (1.5 + share * 5) * come,
					0,
					i / COLORS * math.pi + time * (1 + share * 4)
				)
				rig.hub.CFrame = if share < born
					then BASE * CFrame.new(0, 0, -900)
					else BASE * CFrame.new(at + place) * around
			end
			core.step(
				at,
				radius * smooth(0.78, 1, share) ^ 2 * 1.05,
				Color3.fromHSV(time * 0.8 % 1, 0.35, 1)
			)
		end,
		burst = function()
			for _, rig in rings do
				rig.hub:Destroy()
			end
			core.step(V(0, 0, -900), 0)
			Score.play("bell", 1, 1.4)
			for i = 1, COLORS do
				task.delay(i * 0.05, function()
					if stage.home.Parent then
						Kit.wave(
							stage,
							at,
							Color3.fromHSV((i - 1) / COLORS, 0.85, 1),
							50 + i * 16,
							0.8
						)
					end
				end)
			end
			throw(stage, at, function(i)
				return Vector3.one * (0.7 + i % 3 * 0.5),
					Color3.fromHSV(i / COLORS % 1, 0.85, 1),
					nil
			end)
		end,
	}
end

-- `look`: see Config.TRAITS. A new trait gets the rings until it has a shell of its own.
function Mutation.new(stage: Kit.Stage, look: string, at: Vector3, radius: number): Shell
	if look == "Gold" then
		return gold(stage, at, radius)
	elseif look == "Diamond" then
		return diamond(stage, at, radius)
	end
	return rainbow(stage, at, radius)
end

return Mutation
