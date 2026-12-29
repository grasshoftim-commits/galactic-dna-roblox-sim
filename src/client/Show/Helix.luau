--!strict
-- The DNA of the fusion: a double helix out of bricks, one strand in the colour of each parent.

local Kit = require(script.Parent.Kit)

local V = Vector3.new
local TAU = math.pi * 2
local SMOOTH = Enum.Material.SmoothPlastic
local CYLINDER = Enum.PartType.Cylinder

local STEPS = 24
local DNA_RADIUS = 3.7
local TWIST = 1.3 * TAU
local BRICK = 1.35

export type Dna = { model: Model, rig: Kit.Rig, colors: { Color3 } }

local Helix = {}

Helix.HEIGHT = 15

function Helix.build(parent: Instance, stage: Kit.Stage, tint: Color3): Dna
	local model = Instance.new("Model")
	model.Parent = parent
	local rig = Kit.rig(model)
	model.PrimaryPart = rig.hub
	local a, b = stage.themes[1], stage.themes[2]
	for step = 0, STEPS - 1 do
		local share = step / (STEPS - 1)
		local y = (share - 0.5) * Helix.HEIGHT
		local turn = CFrame.Angles(0, share * TWIST, 0)
		for side, theme in { a, b } do
			local x = if side == 1 then DNA_RADIUS else -DNA_RADIUS
			local place = turn * CFrame.new(x, y, 0)
			local color = if step % 2 == 0 then theme.accent else theme.glow
			local brick = Kit.solid(rig, V(BRICK, BRICK, BRICK * 1.25), place, color, SMOOTH)
			brick.Reflectance = 0.08
			-- A stud on the outside, like on all bricks of the game.
			local stud = V(0.35, BRICK * 0.6, BRICK * 0.6)
			local out = CFrame.new(math.sign(x) * (BRICK / 2 + 0.17), 0, 0)
			Kit.solid(rig, stud, place * out, color, SMOOTH, CYLINDER)
		end
		if step % 2 == 1 then
			for i = 1, 4 do
				local x = (i - 2.5) * DNA_RADIUS * 0.42
				local color = if i <= 2 then b.glow else a.glow
				local size = V(DNA_RADIUS * 0.4, BRICK * 0.55, BRICK * 0.55)
				Kit.attach(rig, size, turn * CFrame.new(x, y, 0), color:Lerp(tint, 0.35))
			end
		end
	end
	local colors: { Color3 } = {}
	for i, part in rig.parts do
		colors[i] = part.Color
	end
	return { model = model, rig = rig, colors = colors }
end

return Helix
