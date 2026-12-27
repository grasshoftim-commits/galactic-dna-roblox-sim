--!strict
-- Helpers for bodies made of Types.BodyPart lists.

local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

local V = Vector3.new

-- Other half of a mirrored pair: opposite legs and wings move in turn.
local OPPOSITE: { [string]: string } = {
	legA = "legB",
	legB = "legA",
	crawlA = "crawlB",
	crawlB = "crawlA",
	wingL = "wingR",
	wingR = "wingL",
	strideA = "strideB",
	strideB = "strideA",
	skitterA = "skitterB",
	skitterB = "skitterA",
	clawL = "clawR",
	clawR = "clawL",
}

local Body = {}

local function mirrorX(v: Vector3): Vector3
	return Vector3.new(-v.X, v.Y, v.Z)
end

-- Roll in degrees, or a rotation; the mirror image turns the other way around Y and Z.
local function mirrorTurn(turn: any): any
	if typeof(turn) == "CFrame" then
		local x, y, z = turn:ToOrientation()
		return CFrame.fromOrientation(x, -y, -z)
	end
	return -(turn or 0)
end

-- Adds the right half to every part of `pairs`, which only describes the left one (-X).
function Body.build(single: { BodyPart }, pairs: { BodyPart }): { BodyPart }
	local body = table.clone(single)
	for _, left in pairs do
		local motion, joint = left[6], left[7]
		table.insert(body, left)
		table.insert(body, {
			((left[1] :: string):gsub("_l$", "_r")),
			left[2],
			mirrorX(left[3]),
			left[4],
			mirrorTurn(left[5]),
			if motion then OPPOSITE[motion] or motion else nil,
			if joint then mirrorX(joint) else nil,
		})
	end
	return body
end

function Body.join(...: { BodyPart }): { BodyPart }
	local all: { BodyPart } = {}
	for _, list in { ... } do
		table.move(list, 1, #list, #all + 1, all)
	end
	return all
end

-- Shiny eye with iris, pupil and a reflection; `at` is its middle on the surface of the head.
function Body.eye(at: Vector3, size: number): { BodyPart }
	return {
		{ "Sphere", V(1, 1.15, 0.6) * size, at, "eye", 0, "head" },
		{ "Sphere", V(0.66, 0.78, 0.3) * size, at + V(0.04, 0, -0.2) * size, "accent", 0, "head" },
		{ "Sphere", V(0.36, 0.52, 0.16) * size, at + V(0.05, 0, -0.3) * size, "pupil", 0, "head" },
		{ "Sphere", V(0.2, 0.2, 0.1) * size, at + V(-0.1, 0.22, -0.34) * size, "glint", 0, "head" },
	}
end

-- Three claws in front of a paw.
function Body.claws(at: Vector3, step: number, motion: string, joint: Vector3): { BodyPart }
	local list: { BodyPart } = {}
	for index = -1, 1 do
		local claw = V(0.2, 0.24, 0.5) * (step / 0.34)
		local spot = at + V(index * step, 0, 0)
		table.insert(list, { "Sphere", claw, spot, "bone", 0, motion, joint })
	end
	return list
end

return Body
