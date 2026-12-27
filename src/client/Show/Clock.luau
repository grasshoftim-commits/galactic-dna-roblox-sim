--!strict
-- Scenes for the rarest results. A clock with gears ticks inside the black hole, faster and faster
-- while time runs backwards, and stops at twelve. For the very best the screen itself then cracks.

local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)

type Stage = Kit.Stage
type Rig = Kit.Rig
type Pane = { parts: { WedgePart }, places: { CFrame }, middle: Vector3, corners: { Vector3 } }

local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2
local GOLD = Color3.fromRGB(255, 190, 80)
local FREEZE = 0.55 -- seconds that everything stands still
local PANE_DISTANCE = 9
local PANE_SIZE = 2.7

local Clock = {}

type Gear = { rig: Rig, at: Vector3, teeth: number, way: number, phase: number }

-- Flat gear that faces the camera.
local function buildGear(
	parent: Instance,
	at: Vector3,
	radius: number,
	teeth: number,
	way: number,
	color: Color3
): Gear
	local rig = Kit.rig(parent)
	Kit.ring(rig, Kit.UPRIGHT, radius, radius * 0.22, { color, color }, 32)
	Kit.ring(rig, Kit.UPRIGHT, radius * 0.3, radius * 0.16, { color, color }, 16)
	for i = 1, teeth do
		local turn = CFrame.Angles(0, 0, i / teeth * TAU)
		local size = Vector3.new(TAU * radius / teeth * 0.5, radius * 0.2, 0.14)
		Kit.attach(rig, size, turn * CFrame.new(0, radius * 1.18, 0), color)
	end
	for i = 1, 5 do
		local turn = CFrame.Angles(0, 0, i / 5 * TAU)
		local size = Vector3.new(radius * 0.13, radius * 0.6, 0.12)
		Kit.attach(rig, size, turn * CFrame.new(0, radius * 0.62, 0), color)
	end
	return { rig = rig, at = at, teeth = teeth, way = way, phase = 0 }
end

-- When the clock ticks: slowly first, then faster and faster.
local function tickTimes(seconds: number): { number }
	local times: { number } = {}
	local time, gap = 0.45, 0.46
	while time < seconds do
		table.insert(times, time)
		gap = math.max(gap * 0.83, 0.07)
		time += gap
	end
	return times
end

function Clock.act(stage: Stage, seconds: number): Kit.Act
	local gears: { Gear } = {}
	local gold = Kit.tinted(stage, GOLD, 0.45) -- metal in the light of a planet
	local face: Rig
	local long: Rig
	local short: Rig
	local rim: Rig
	local times = tickTimes(seconds - FREEZE)
	local ticked = 0
	local frozen = false
	local front = Vector3.new(0, 0, -10)

	return {
		seconds = seconds,
		begin = function()
			local a, b = stage.themes[1], stage.themes[2]
			local dim = gold:Lerp(BLACK, 0.62)
			local middle = gold:Lerp(BLACK, 0.42)
			local back = Vector3.new(0, 0, -9)
			-- Teeth and radius have the same ratio, so the gears really mesh.
			table.insert(
				gears,
				buildGear(stage.folder, back + Vector3.new(1.6, -1.5, 0), 3, 20, 1, dim)
			)
			table.insert(
				gears,
				buildGear(stage.folder, back + Vector3.new(-2.55, 1.35, 0), 1.8, 12, -1, middle)
			)
			table.insert(
				gears,
				buildGear(stage.folder, back + Vector3.new(1.75, 3.2, -0.3), 1.35, 9, -1, middle)
			)
			face = Kit.rig(stage.folder)
			for i = 1, 12 do
				local turn = CFrame.Angles(0, 0, i / 12 * TAU)
				local main = i % 3 == 0
				local size =
					Vector3.new(if main then 0.42 else 0.2, if main then 1.3 else 0.7, 0.14)
				local tint = if main then WHITE else gold
				Kit.attach(face, size, turn * CFrame.new(0, 6 - size.Y / 2, 0), tint)
			end
			rim = Kit.rig(stage.folder)
			Kit.ring(rim, Kit.UPRIGHT, 6.6, 0.38, { a.glow, b.glow }, 60)
			long = Kit.rig(stage.folder)
			Kit.attach(long, Vector3.new(0.3, 5.6, 0.16), CFrame.new(0, 2.2, 0), WHITE)
			Kit.attach(long, Vector3.new(0.9, 0.9, 0.2), CFrame.Angles(0, 0, math.rad(45)), WHITE)
			short = Kit.rig(stage.folder)
			Kit.attach(short, Vector3.new(0.5, 3.6, 0.16), CFrame.new(0, 1.5, 0), gold)
		end,
		update = function(share, time)
			while times[ticked + 1] and time >= times[ticked + 1] do
				ticked += 1
				Kit.boom("tick", 0.8 + ticked / #times * 0.5)
				Kit.hit(stage, 0.1 + ticked / #times * 0.35)
			end
			local progress = ticked / #times
			if not frozen and ticked == #times and time > times[#times] + 0.1 then
				-- Twelve o'clock: no colour, no movement, no sound.
				frozen = true
				Kit.boom("bell", 1)
				stage.tone.Saturation = -1
				stage.tone.Contrast = 0.35
			end
			stage.flow = if frozen
				then 0
				else 1 - Kit.smooth(0, 0.6, progress) * 6 * (0.4 + progress)

			-- Every tick is a quick step that swings over the mark.
			local step = if ticked > 0 then Kit.overshoot((time - times[ticked]) / 0.1) else 0
			local count = math.max(ticked - 1, 0) + (if ticked > 0 then step else 0)
			local left = #times - count
			local grown = Kit.overshoot(time / 0.4)
			local place = BASE * CFrame.new(front * Vector3.new(1, 1, grown))
			face.hub.CFrame = place
			rim.hub.CFrame = place * CFrame.Angles(0, 0, count * -0.12)
			-- Seen from the camera, turning by a positive angle is clockwise.
			long.hub.CFrame = place * CFrame.new(0, 0, -0.35) * CFrame.Angles(0, 0, left * TAU / 12)
			short.hub.CFrame = place
				* CFrame.new(0, 0, -0.18)
				* CFrame.Angles(0, 0, left * TAU / 12 / 5)
			for _, gear in gears do
				gear.rig.hub.CFrame = BASE
					* CFrame.new(gear.at)
					* CFrame.Angles(0, 0, gear.way * count * TAU / gear.teeth)
			end
			local shown = 1 - Kit.smooth(0, 0.35, time)
			if shown > 0 or face.parts[1].Transparency > 0 then
				for _, rig in { face, rim, long, short } do
					Kit.fade(rig, shown)
				end
				for _, gear in gears do
					Kit.fade(gear.rig, shown)
				end
			end
			stage.tremble = if frozen then 0 else 0.05 + progress * 0.22
			stage.push = 4 + share * 9
			stage.orbit = 0
			-- The disc stands up and becomes the case of the clock.
			stage.tilt = Kit.smooth(0, 0.22, share)
		end,
		finish = function()
			stage.flow = 1
			Kit.impact(stage, 0.4)
			Kit.hit(stage, 3)
			Kit.flash(stage, WHITE, 0.4)
			Kit.speedLines(stage.root, gold)
			Kit.boom("bang", 1)
			Kit.wave(stage, front, gold, 120, 0.9)
			Kit.burst(stage, front, 70, 60, function(i)
				local long_ = if i % 2 == 0 then 2.4 else 0.8
				return Vector3.new(0.3, 0.3, long_), if i % 4 == 0 then WHITE else gold
			end)
		end,
	}
end

---------------------------------------------------------------------------
-- The screen breaks like glass

-- Two wedges fill any triangle.
local function placeTriangle(parts: { WedgePart }, a: Vector3, b: Vector3, c: Vector3)
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then
		c, a = a, c
	elseif acd > bcd and acd > abd then
		a, b = b, a
	end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local height = math.abs(ab:Dot(up))
	parts[1].Size = Vector3.new(0.05, height, math.abs(ab:Dot(back)))
	parts[1].CFrame = CFrame.fromMatrix((a + b) / 2, right, up, back)
	parts[2].Size = Vector3.new(0.05, height, math.abs(ac:Dot(back)))
	parts[2].CFrame = CFrame.fromMatrix((a + c) / 2, -right, up, -back)
end

local function newWedge(parent: Instance): WedgePart
	local wedge = Instance.new("WedgePart")
	wedge.Anchored = true
	wedge.CanCollide = false
	wedge.CanTouch = false
	wedge.CanQuery = false
	wedge.CastShadow = false
	wedge.Color = BLACK
	wedge.Material = Enum.Material.Neon
	wedge.Parent = parent
	return wedge
end

function Clock.shatterAct(stage: Stage, seconds: number): Kit.Act
	local panes: { Pane } = {}
	local cracked = 0
	local light: Part
	local glass: Folder
	local view = CFrame.identity
	local color = stage.themes[1].glow:Lerp(stage.themes[2].glow, 0.5)

	local function build()
		glass = Instance.new("Folder")
		local shape = Workspace.CurrentCamera.ViewportSize
		local high = PANE_DISTANCE * math.tan(math.rad(40)) * 2
		local rows = math.ceil(high / PANE_SIZE)
		local columns = math.ceil(high * shape.X / math.max(shape.Y, 1) / PANE_SIZE)
		local random = Random.new()
		local grid: { { Vector3 } } = {}
		for row = 0, rows do
			grid[row] = {}
			for column = 0, columns do
				local shift = PANE_SIZE * 0.36
				grid[row][column] = view
					* Vector3.new(
						(column - columns / 2) * PANE_SIZE + random:NextNumber(-shift, shift),
						(row - rows / 2) * PANE_SIZE + random:NextNumber(-shift, shift),
						-PANE_DISTANCE
					)
			end
		end
		for row = 1, rows do
			for column = 1, columns do
				local a, b = grid[row - 1][column - 1], grid[row - 1][column]
				local c, d = grid[row][column], grid[row][column - 1]
				for _, corners in { { a, b, c }, { a, c, d } } do
					local parts = { newWedge(glass), newWedge(glass) }
					placeTriangle(parts, corners[1], corners[2], corners[3])
					table.insert(panes, {
						parts = parts,
						places = {},
						middle = (corners[1] + corners[2] + corners[3]) / 3,
						corners = corners,
					})
				end
			end
		end
		-- The cracks run from the middle to the edge.
		local centre = view * Vector3.new(0, 0, -PANE_DISTANCE)
		table.sort(panes, function(x, y)
			return (x.middle - centre).Magnitude < (y.middle - centre).Magnitude
		end)
		light = Kit.part(glass, Vector3.new(80, 60, 0.05), color:Lerp(WHITE, 0.75))
		light.CFrame = view * CFrame.new(0, 0, -PANE_DISTANCE - 0.3)
		glass.Parent = stage.home
	end

	local function explode()
		light:Destroy()
		local random = Random.new()
		local ways: { Vector3 } = {}
		local spins: { Vector3 } = {}
		local parts: { BasePart } = {}
		for index, pane in panes do
			local flat = view:VectorToObjectSpace(pane.middle - view.Position)
			local out = Vector3.new(flat.X, flat.Y, 0) * random:NextNumber(1.6, 3.4)
			ways[index] = view:VectorToWorldSpace(out + Vector3.new(0, 0, random:NextNumber(-9, 5)))
			spins[index] = random:NextUnitVector() * random:NextNumber(1, 5)
			for i, part in pane.parts do
				pane.places[i] = part.CFrame
				table.insert(parts, part)
			end
		end
		local since = os.clock()
		table.insert(stage.movers, function(now)
			if not glass.Parent then
				return
			end
			local age = now - since
			if age > 1.6 then
				glass:Destroy()
				return
			end
			local places: { CFrame } = {}
			local fall = view.UpVector * -14 * age * age
			for index, pane in panes do
				local spin = spins[index] * age
				local move = CFrame.new(pane.middle + ways[index] * age * 1.6 + fall)
					* CFrame.fromEulerAnglesXYZ(spin.X, spin.Y, spin.Z)
					* CFrame.new(-pane.middle)
				for _, place in pane.places do
					table.insert(places, move * place)
				end
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end)
	end

	return {
		seconds = seconds,
		begin = function()
			view = stage.view
			build()
			stage.tremble = 0
		end,
		update = function(share)
			-- In three jerks, each one with a crack that can be heard.
			local jerk = if share < 0.25
				then 0
				elseif share < 0.5 then 0.12
				elseif share < 0.72 then 0.45
				else 1
			local wanted = math.floor(jerk * #panes)
			if wanted > cracked then
				Kit.boom("glass", 0.6 + jerk * 0.6)
				Kit.hit(stage, 0.12)
			end
			while cracked < wanted do
				cracked += 1
				local pane = panes[cracked]
				local corners: { Vector3 } = {}
				for i, corner in pane.corners do
					corners[i] = corner:Lerp(pane.middle, 0.09)
				end
				placeTriangle(pane.parts, corners[1], corners[2], corners[3])
			end
		end,
		finish = function()
			explode()
			Kit.boom("glass", 1.4)
			Kit.boom("bang", 1.2)
			Kit.boom("bell", 1)
			Kit.hit(stage, 3.5)
			Kit.speedLines(stage.root, color)
		end,
	}
end

return Clock
