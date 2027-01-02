--!strict
-- Rita Raketa, the reporter: a blocky figure from the waist up that always stands in front of the
-- camera. She looks to +Z, right is the side where the news happen.

local Stage = require(script.Parent.Stage)

export type Reporter = {
	body: Stage.Group,
	head: Stage.Group,
	lids: Stage.Group,
	closed: Stage.Group,
	open: Stage.Group,
	mic: Stage.Group, -- arm that holds the microphone
	arm: Stage.Group, -- the other one, for gestures
	hand: Stage.Group,
}

local Reporter = {}

local rgb = Color3.fromRGB
local SKIN, SHADE = rgb(244, 196, 160), rgb(226, 166, 130)
local HAIR, STRAND = rgb(150, 62, 32), rgb(188, 88, 44)
local BLAZER, LAPEL = rgb(28, 84, 200), rgb(18, 56, 146)
local SHIRT, RED = rgb(250, 250, 255), rgb(225, 30, 60)
local DARK, CYAN = rgb(24, 26, 38), rgb(80, 230, 255)

local NECK = CFrame.new(0, -0.15, 0)
local SHOULDER = Vector3.new(1.42, -0.62, 0)
local ELBOW = CFrame.new(0, -1.25, 0) -- from the shoulder

function Reporter.build(stage: Stage.Stage): Reporter
	local box, ball = Stage.box, Stage.ball
	local v = Vector3.new
	local reporter: Reporter = {
		body = Stage.group(stage),
		head = Stage.group(stage),
		lids = Stage.group(stage),
		closed = Stage.group(stage),
		open = Stage.group(stage),
		mic = Stage.group(stage),
		arm = Stage.group(stage),
		hand = Stage.group(stage),
	}

	local body = reporter.body
	box(stage, body, v(0.62, 0.6, 0.6), v(0, -0.28, 0), SHADE)
	box(stage, body, v(2.3, 2.9, 1.1), v(0, -1.95, 0), BLAZER)
	box(stage, body, v(2.9, 0.55, 1.05), v(0, -0.72, 0), BLAZER) -- shoulders
	box(stage, body, v(0.8, 1.5, 0.12), v(0, -1.2, 0.56), SHIRT)
	box(stage, body, v(0.5, 0.35, 0.14), v(0, -0.62, 0.55), SKIN)
	for _, side in { -1, 1 } do
		local lapel = CFrame.new(side * 0.44, -1.2, 0.62) * CFrame.Angles(0, 0, side * -0.3)
		Stage.add(stage, body, v(0.36, 1.6, 0.14), lapel, LAPEL)
		local collar = CFrame.new(side * 0.27, -0.6, 0.63) * CFrame.Angles(0, 0, side * -0.7)
		Stage.add(stage, body, v(0.2, 0.55, 0.12), collar, SHIRT)
	end
	ball(stage, body, 0.2, v(0, -0.86, 0.64), CYAN, true) -- pendant
	box(stage, body, v(0.34, 0.34, 0.08), v(-0.82, -1.3, 0.6), RED) -- badge of the show
	box(stage, body, v(0.16, 0.16, 0.1), v(-0.82, -1.3, 0.62), SHIRT)

	-- Everything of the head is relative to the neck.
	local head = reporter.head
	box(stage, head, v(1.4, 1.42, 1.25), v(0, 0.85, 0), SKIN)
	box(stage, head, v(1.1, 0.2, 1.1), v(0, 0.1, 0.02), SKIN) -- chin
	box(stage, head, v(0.18, 0.2, 0.16), v(0, 0.72, 0.68), SHADE)
	box(stage, head, v(1.78, 2.1, 0.75), v(0, 0.75, -0.5), HAIR)
	box(stage, head, v(1.72, 0.5, 1.55), v(0, 1.68, -0.02), HAIR)
	box(stage, head, v(1.3, 0.22, 1.2), v(0, 2, -0.1), STRAND)
	for _, side in { -1, 1 } do
		box(stage, head, v(0.32, 1.95, 1), v(side * 0.84, 0.72, -0.05), HAIR)
		box(stage, head, v(0.2, 1.2, 0.24), v(side * 0.86, 0.5, 0.5), STRAND)
		box(stage, head, v(0.42, 0.3, 0.7), v(side * 0.86, -0.32, -0.1), STRAND) -- curls
		ball(stage, head, 0.24, v(side * 0.86, 0.02, 0.6), CYAN, true) -- earrings
		-- Big eyes with lashes and brows.
		box(stage, head, v(0.4, 0.42, 0.06), v(side * 0.33, 0.92, 0.63), SHIRT)
		box(stage, head, v(0.24, 0.32, 0.06), v(side * 0.31, 0.9, 0.66), rgb(40, 140, 90))
		box(stage, head, v(0.13, 0.2, 0.06), v(side * 0.31, 0.89, 0.68), DARK)
		box(stage, head, v(0.09, 0.09, 0.04), v(side * 0.31 + 0.06, 0.99, 0.71), SHIRT, true)
		box(stage, head, v(0.48, 0.08, 0.1), v(side * 0.34, 1.15, 0.66), DARK)
		local brow = CFrame.new(side * 0.36, 1.3, 0.64) * CFrame.Angles(0, 0, side * -0.12)
		Stage.add(stage, head, v(0.44, 0.09, 0.08), brow, HAIR)
		box(stage, head, v(0.26, 0.13, 0.04), v(side * 0.5, 0.56, 0.63), rgb(245, 150, 140))
		local lid = v(side * 0.33, 0.93, 0.72)
		box(stage, reporter.lids, v(0.42, 0.44, 0.06), lid, SHADE)
		box(stage, reporter.lids, v(0.46, 0.07, 0.08), lid - v(0, 0.2, 0), DARK)
	end
	-- Fringe that falls to one side.
	for index, x in { -0.56, -0.2, 0.16, 0.52 } do
		local tall = 0.62 - index * 0.09
		local place = CFrame.new(x, 1.72 - tall / 2, 0.68) * CFrame.Angles(0, 0, 0.18)
		Stage.add(stage, head, v(0.42, tall, 0.2), place, if index % 2 == 0 then STRAND else HAIR)
	end
	box(stage, reporter.closed, v(0.56, 0.12, 0.08), v(0, 0.36, 0.64), RED)
	box(stage, reporter.closed, v(0.1, 0.1, 0.08), v(0.3, 0.42, 0.63), RED)
	box(stage, reporter.closed, v(0.1, 0.1, 0.08), v(-0.3, 0.42, 0.63), RED)
	box(stage, reporter.open, v(0.54, 0.36, 0.08), v(0, 0.33, 0.64), RED)
	box(stage, reporter.open, v(0.4, 0.22, 0.08), v(0, 0.32, 0.66), rgb(90, 14, 30))
	box(stage, reporter.open, v(0.38, 0.08, 0.08), v(0, 0.42, 0.67), SHIRT)

	-- Arm with the microphone, relative to the body.
	local mic = reporter.mic
	box(stage, mic, v(0.62, 1.5, 0.75), v(-1.45, -1.25, 0.1), BLAZER)
	local fore = CFrame.lookAt(v(-1.1, -1.5, 0.85), v(-0.55, -0.95, 1.3))
	Stage.add(stage, mic, v(0.55, 0.55, 1.4), fore, BLAZER)
	box(stage, mic, v(0.5, 0.5, 0.5), v(-0.55, -0.92, 1.35), SKIN)
	local grip = CFrame.new(-0.5, -0.75, 1.38) * CFrame.Angles(-0.25, 0, -0.2)
	Stage.add(stage, mic, v(0.22, 1.1, 0.22), grip, DARK)
	Stage.add(stage, mic, v(0.5, 0.36, 0.5), grip * CFrame.new(0, 0.42, 0), RED)
	Stage.add(stage, mic, v(0.52, 0.12, 0.52), grip * CFrame.new(0, 0.42, 0), SHIRT)
	local tip = grip * CFrame.new(0, 0.78, 0)
	Stage.add(stage, mic, v(0.46, 0.46, 0.46), tip, rgb(70, 74, 90), Enum.PartType.Ball)

	-- The other arm hangs from the shoulder, its forearm from the elbow.
	box(stage, reporter.arm, v(0.62, 1.45, 0.75), v(0, -0.6, 0), BLAZER)
	box(stage, reporter.hand, v(0.56, 1.05, 0.6), v(0, -0.5, 0), BLAZER)
	box(stage, reporter.hand, v(0.5, 0.18, 0.56), v(0, -1.05, 0), SHIRT)
	box(stage, reporter.hand, v(0.46, 0.46, 0.4), v(0, -1.3, 0), SKIN)
	box(stage, reporter.hand, v(0.16, 0.3, 0.2), v(-0.26, -1.2, 0.14), SKIN) -- thumb
	return reporter
end

-- Smooth way from 0 to 1 and back while `time` is between `from` and `to`.
local function during(time: number, from: number, to: number): number
	local share = math.clamp(math.min(time - from, to - time) / 0.45, 0, 1)
	return share * share * (3 - 2 * share)
end

-- `line` seconds into the current sentence, nil while she says nothing.
function Reporter.pose(reporter: Reporter, at: CFrame, time: number, line: number?, seed: number)
	local talking = line ~= nil and line < 7.6
	local since = line or 0
	-- Every sentence has another gesture: pointing at the scene, a raised hand, or both hands calm.
	local kind = if line then seed % 3 else 2
	local point = if kind == 0 then during(since, 0.8, 5) else 0
	local raise = if kind == 1 then during(since, 1.2, 4.6) else 0
	local glance = if kind == 0 then during(since, 1.2, 3.4) else during(since, 7.7, 9)

	local breath = math.sin(time * 1.9) * 0.025
	local body = at * CFrame.new(0, breath, 0) * CFrame.Angles(0, math.sin(time * 0.6) * 0.05, 0)
	reporter.body.at = body
	local nod = if talking then math.sin(time * 5.3) * 0.045 + math.sin(time * 2.1) * 0.04 else 0
	local tilt = math.sin(time * 1.1) * 0.035
	local head = body * NECK * CFrame.Angles(nod, glance * 0.62 + math.sin(time * 0.8) * 0.06, tilt)
	reporter.head.at = head

	-- Blinks every few seconds, sometimes twice.
	local blink = time % 3.7
	local shut = blink < 0.13 or (time % 11.1 > 0.3 and time % 11.1 < 0.42)
	reporter.lids.at = if shut then head else Stage.AWAY
	-- Syllables of different length.
	local syllable = math.sin(time * 17) + math.sin(time * 11.3) * 0.8
	local wide = talking and syllable > 0 and (since * 1.3) % 3 < 2.75
	reporter.open.at = if wide then head else Stage.AWAY
	reporter.closed.at = if wide then Stage.AWAY else head

	reporter.mic.at = body * CFrame.new(0, math.sin(time * 2.3) * 0.03, 0)
	local swing = math.sin(time * 6) * 0.08 * (point + raise)
	local shoulder = body
		* CFrame.new(SHOULDER)
		* CFrame.Angles(-0.12 - raise * 0.5, 0, 0.1 + point * 1.05 + raise * 0.25 + swing)
	reporter.arm.at = shoulder
	reporter.hand.at = shoulder
		* ELBOW
		* CFrame.Angles(-0.35 - raise * 1.7 - point * 0.3, 0, point * 0.55 - raise * 0.2 + swing)
end

return Reporter
