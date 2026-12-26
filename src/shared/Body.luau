--!strict
-- Helpers for bodies made of Types.BodyPart lists.

local Types = require(script.Parent.Types)

type BodyPart = Types.BodyPart

-- Other half of a mirrored pair: opposite legs and wings move in turn.
local OPPOSITE: { [string]: string } = {
	legA = "legB",
	legB = "legA",
	crawlA = "crawlB",
	crawlB = "crawlA",
	wingL = "wingR",
	wingR = "wingL",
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
			left[1],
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

return Body
