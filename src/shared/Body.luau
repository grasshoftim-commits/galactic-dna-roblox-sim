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

-- "Mesh:<name>" is a shape like "Block"; the slot "skin" keeps the texture of the mesh.
function Body.mesh(
	name: string,
	size: Vector3,
	offset: Vector3,
	motion: string?,
	joint: Vector3?,
	turn: CFrame?
): BodyPart
	return { `Mesh:{name}`, size, offset, "skin", turn or 0, motion, joint }
end

-- The meshes are measured from their common middle; `lift` puts the feet on the bottom of the hitbox.
function Body.place(scale: number, lift: number, parts: { BodyPart }): { BodyPart }
	local up = V(0, lift, 0)
	local body: { BodyPart } = {}
	for _, part in parts do
		local joint = part[7] :: Vector3?
		table.insert(body, {
			part[1],
			(part[2] :: Vector3) * scale,
			(part[3] :: Vector3) * scale + up,
			part[4],
			part[5],
			part[6],
			if joint then joint * scale + up else nil,
		})
	end
	return body
end

return Body
