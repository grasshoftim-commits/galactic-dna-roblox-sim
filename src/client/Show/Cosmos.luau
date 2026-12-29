--!strict
-- Things in space for the stories of the fusion show: black holes, galaxies, planets out of
-- bricks, tunnels, and swarms that fall into something. All places are seen from Kit.BASE.

local Workspace = game:GetService("Workspace")

local Kit = require(script.Parent.Kit)

type Rig = Kit.Rig

local V = Vector3.new
local BASE, WHITE, BLACK = Kit.BASE, Kit.WHITE, Kit.BLACK
local TAU = math.pi * 2

export type Colors = { hot: Color3, glow: Color3, pale: Color3 }
export type Hole = {
	-- `size`: 1 is the full one. The ring of light always faces the camera.
	step: (time: number, eye: Vector3, size: number, at: Vector3?) -> (),
	fade: (transparency: number) -> (),
}
export type Globe = {
	parts: { Part },
	out: { Vector3 }, -- direction of every plate
	-- `away`: how far every plate is lifted off the ground.
	step: (at: Vector3, turn: CFrame, away: (index: number, out: Vector3) -> number) -> (),
}
export type Swarm = {
	parts: { Part },
	step: (time: number, place: CFrame, reach: number, speed: number) -> (),
}

local Cosmos = {}

local function mix(a: number, b: number, t: number): number
	return a + (b - a) * t
end

-- Directions that are spread evenly over a ball.
function Cosmos.spread(count: number): { Vector3 }
	local list: { Vector3 } = {}
	for i = 1, count do
		local y = 1 - (i - 0.5) / count * 2
		local flat = math.sqrt(1 - y * y)
		local angle = i * 2.39996
		list[i] = V(math.cos(angle) * flat, y, math.sin(angle) * flat)
	end
	return list
end

-- A black ball, light bent around it, and a glowing disc that falls in.
function Cosmos.hole(parent: Instance, radius: number, colors: Colors, tilt: CFrame): Hole
	local random = Random.new()
	local model = Instance.new("Model")
	model.Parent = parent
	local heart = Kit.rig(model)
	model.PrimaryPart = heart.hub
	Kit.attach(heart, Vector3.one * radius * 2, CFrame.identity, BLACK, true)

	local halo = Kit.rig(model)
	local flat = Kit.UPRIGHT
	Kit.ring(halo, flat, radius * 1.08, radius * 0.09, { colors.pale, colors.pale }, 44)
	Kit.ring(halo, flat, radius * 1.3, radius * 0.24, { colors.glow, colors.hot }, 44)

	local discs: { Rig } = {}
	for band = 1, 4 do
		local rig = Kit.rig(model)
		local from = 1.25 + band * 0.55
		for i = 1, 30 do
			local at = radius * (from + random:NextNumber(0, 0.55))
			local angle = i / 30 * TAU + random:NextNumber(-0.08, 0.08)
			local long = at * random:NextNumber(0.16, 0.42)
			local size = V(long, radius * 0.03, radius * random:NextNumber(0.08, 0.32))
			local heat = (band - 1) / 3 + random:NextNumber(-0.15, 0.15)
			local tint = if heat < 0.4
				then colors.pale:Lerp(colors.glow, math.clamp(heat / 0.4, 0, 1))
				else colors.glow:Lerp(colors.hot, math.clamp((heat - 0.4) / 0.6, 0, 1))
			local place = CFrame.Angles(0, angle, 0)
				* CFrame.new(0, random:NextNumber(-0.04, 0.04) * radius, -at)
			Kit.attach(rig, size, place, tint)
		end
		discs[band] = rig
	end

	local shown = 1
	return {
		step = function(time, eye, size, at)
			local wanted = math.max(size, 0.02)
			if math.abs(wanted - shown) > 0.002 then
				shown = wanted
				model:ScaleTo(wanted)
			end
			local spot = at or Vector3.zero
			local place = BASE * CFrame.new(spot)
			heart.hub.CFrame = place
			if (eye - spot).Magnitude > 0.1 then
				halo.hub.CFrame = CFrame.lookAt(BASE * spot, BASE * eye)
					* CFrame.Angles(0, 0, time * 0.7)
			end
			for band, rig in discs do
				rig.hub.CFrame = place * tilt * CFrame.Angles(0, time * (4.6 - band * 0.8), 0)
			end
		end,
		fade = function(transparency)
			Kit.fade(heart, transparency)
			Kit.fade(halo, transparency)
			for _, rig in discs do
				Kit.fade(rig, transparency)
			end
		end,
	}
end

-- Spiral arms out of glowing bricks around a bright heart, flat in the XZ plane.
function Cosmos.galaxy(
	parent: Instance,
	radius: number,
	arms: number,
	count: number,
	colors: { Color3 }
): Rig
	local random = Random.new()
	local rig = Kit.rig(parent)
	for i = 1, count do
		local share = random:NextNumber() ^ 0.75
		local far = radius * (0.08 + share * 0.92)
		local wide = 0.12 + 0.3 * (1 - share)
		local angle = (i % arms) / arms * TAU
			+ share * 4.4
			+ random:NextNumber(-1, 1) * random:NextNumber() * wide * 2
		local high = random:NextNumber(-1, 1) * radius * 0.07 * (1 - share) ^ 2
		local size = radius * random:NextNumber(0.004, 0.012) * (1.5 - share * 0.7)
		local tint = colors[random:NextInteger(1, #colors)]
		if share < 0.25 or random:NextNumber() < 0.15 then
			tint = tint:Lerp(WHITE, 0.65)
		end
		local place = CFrame.new(math.cos(angle) * far, high, math.sin(angle) * far)
			* CFrame.Angles(0, -angle, 0)
		Kit.attach(rig, V(size, size, size * random:NextNumber(1, 2.8)), place, tint)
	end
	local heart =
		Kit.attach(rig, V(1, 0.6, 1) * radius * 0.07, CFrame.identity, colors[1]:Lerp(WHITE, 0.8))
	Instance.new("SpecialMesh", heart).MeshType = Enum.MeshType.Sphere
	for i = 1, 3 do
		local wide = radius * (0.09 + i * 0.045)
		local veil = Kit.attach(rig, V(wide, wide * 0.4, wide), CFrame.identity, colors[1])
		Instance.new("SpecialMesh", veil).MeshType = Enum.MeshType.Sphere
		veil.Transparency = 0.6 + i * 0.1
	end
	return rig
end

-- A planet out of plates; what is inside shines through the gaps.
function Cosmos.globe(
	parent: Instance,
	radius: number,
	count: number,
	paint: (part: Part, index: number, out: Vector3) -> ()
): Globe
	local random = Random.new(count)
	local out = Cosmos.spread(count)
	local parts: { Part } = {}
	local wide = radius * math.sqrt(4 * math.pi / count) * 1.12
	for i, direction in out do
		local thick = radius * random:NextNumber(0.14, 0.24)
		local part = Kit.part(parent, V(wide, wide, thick), BLACK)
		part.Material = Enum.Material.Slate
		paint(part, i, direction)
		parts[i] = part
	end
	return {
		parts = parts,
		out = out,
		step = function(at, turn, away)
			local places: { CFrame } = {}
			local middle = BASE * CFrame.new(at) * turn
			for i, direction in out do
				local lifted = away(i, direction)
				local spin = CFrame.Angles(lifted * 0.05 * (i % 3), lifted * 0.04, i % 4 * 0.4)
				places[i] = middle
					* CFrame.lookAt(
						direction * (radius + lifted),
						direction * (radius * 3 + lifted)
					)
					* spin
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end,
	}
end

-- Things that circle in a disc and fall into its middle, again and again.
function Cosmos.swarm(parent: Instance, count: number, make: (index: number) -> Part): Swarm
	local random = Random.new()
	local parts: { Part } = {}
	local start: { number }, angle: { number }, high: { number } = {}, {}, {}
	for i = 1, count do
		local part = make(i)
		part.Parent = parent
		parts[i] = part
		start[i], angle[i] = random:NextNumber(), random:NextNumber(0, TAU)
		high[i] = random:NextNumber(-0.09, 0.09)
	end
	return {
		parts = parts,
		step = function(time, place, reach, speed)
			local places: { CFrame } = {}
			for i in parts do
				local way = (start[i] + time * speed) % 1
				local far = reach * (1 - way) ^ 1.4 + 0.5
				local turn = angle[i] + 7 * way ^ 1.6 + time * 0.4
				local at = V(math.cos(turn) * far, high[i] * far, math.sin(turn) * far)
				local ahead = V(-math.sin(turn), 0, math.cos(turn)) * far - at * 0.5
				places[i] = BASE * place * CFrame.lookAt(at, at + ahead)
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end,
	}
end

-- Long lines beside a straight way along Z. The camera races past them.
function Cosmos.streaks(
	parent: Instance,
	count: number,
	from: number,
	to: number,
	near: number,
	colors: { Color3 }
)
	local random = Random.new()
	local rig = Kit.rig(parent)
	for i = 1, count do
		local angle = random:NextNumber(0, TAU)
		local far = near * random:NextNumber(1, 2.6)
		local size = V(0.35, 0.35, random:NextNumber(10, 34)) * (near / 20)
		local at = V(math.cos(angle) * far, math.sin(angle) * far, mix(from, to, i / count))
		Kit.attach(rig, size, CFrame.new(at), colors[i % #colors + 1])
	end
end

-- Dust that glows, hanging in space.
function Cosmos.nebula(
	parent: Instance,
	at: Vector3,
	size: Vector3,
	from: Color3,
	to: Color3,
	count: number,
	puff: number? -- how wide one cloud is
)
	local cloud = Kit.part(parent, size, BLACK)
	cloud.Transparency = 1
	cloud.CFrame = BASE * CFrame.new(at)
	local wide = puff or math.clamp(size.Magnitude * 0.3, 10, 90)
	Kit.emitter(cloud, {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(from, to),
		Rate = 0,
		Lifetime = NumberRange.new(9, 12),
		Speed = NumberRange.new(0.2, 2),
		SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-8, 8),
		Size = NumberSequence.new(wide * 0.8, wide),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.06, 0.72),
			NumberSequenceKeypoint.new(0.9, 0.8),
			NumberSequenceKeypoint.new(1, 1),
		}),
	}):Emit(count)
end

-- A flat ring of light that races outwards, e.g. after a star has burst.
export type Shock = { step: (time: number) -> () }
function Cosmos.shock(
	parent: Instance,
	place: CFrame,
	reach: number,
	seconds: number,
	color: Color3
): Shock
	local parts: { Part } = {}
	local pieces = 52
	for i = 1, pieces do
		parts[i] = Kit.part(parent, Vector3.one, color:Lerp(WHITE, i % 2 * 0.5))
	end
	return {
		step = function(time)
			local share = math.clamp(time / seconds, 0, 1)
			local far = reach * (1 - (1 - share) ^ 3) + 0.5
			local size =
				V(TAU * far / pieces * 1.15, reach * 0.004, reach * 0.022 * (1 - share) + 0.05)
			local places: { CFrame } = {}
			for i, part in parts do
				part.Size = size
				part.Transparency = 0.15 + 0.85 * share ^ 2
				places[i] = BASE
					* place
					* CFrame.Angles(0, i / pieces * TAU, 0)
					* CFrame.new(0, 0, -far)
			end
			Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
		end,
	}
end

-- A ball of light for suns, cores and stars: a bright core, two thin veils, and a soft halo behind.
export type Orb = {
	step: (at: Vector3, radius: number, core: Color3?) -> (),
	fade: (transparency: number) -> (),
}
function Cosmos.orb(parent: Instance, core: Color3, veil: Color3): Orb
	local WIDTH, CLEAR = { 1, 1.035, 1.08 }, { 0, 0.55, 0.82 }
	local parts: { Part } = {}
	for i = 1, 3 do
		parts[i] = Kit.part(parent, Vector3.one, if i == 1 then core else veil, true)
		parts[i].Transparency = CLEAR[i]
	end
	local halo = Kit.emitter(parts[1], {
		Texture = Kit.SMOKE,
		Color = ColorSequence.new(core:Lerp(veil, 0.5), veil),
		Enabled = false,
		Rate = 16,
		Lifetime = NumberRange.new(0.7, 1.1),
		LockedToPart = true,
		Speed = NumberRange.new(0),
		Rotation = NumberRange.new(0, 360),
		RotSpeed = NumberRange.new(-25, 25),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.4, 0.72),
			NumberSequenceKeypoint.new(1, 1),
		}),
	})
	local haloFor = 0 -- radius that the halo was made for
	return {
		step = function(at, radius, tint)
			for i, part in parts do
				part.Size = Vector3.one * math.max(radius * 2 * WIDTH[i], 0.05)
				part.CFrame = BASE * CFrame.new(at)
			end
			if tint then
				parts[1].Color = Kit.dim(tint)
			end
			if radius < 0.2 then
				if halo.Enabled then
					halo.Enabled = false
					halo:Clear()
				end
				haloFor = 0
			elseif math.abs(radius - haloFor) > haloFor * 0.06 then
				haloFor = radius
				halo.Enabled = true
				halo.Size = NumberSequence.new(radius * 2, radius * 2.7)
				halo.ZOffset = -radius
			end
		end,
		fade = function(transparency)
			for i, part in parts do
				part.Transparency = CLEAR[i] + (1 - CLEAR[i]) * transparency
			end
			if transparency > 0.5 then
				halo.Enabled = false
			end
		end,
	}
end

-- What is far behind every story: two clouds of glowing dust and small galaxies.
function Cosmos.sky(parent: Instance, glow: Color3, accent: Color3)
	local random = Random.new()
	local start = random:NextNumber(0, TAU)
	-- A third colour beside the glow, so that the dust is never all the same.
	local hue, full, value = glow:ToHSV()
	local neighbour = Color3.fromHSV((hue + 0.88) % 1, math.max(full, 0.75), value)
	for i = 1, 7 do
		local angle = start + i / 7 * TAU
		local at = V(math.sin(angle) * 560, random:NextNumber(-210, 230), math.cos(angle) * 560)
		local tint = if i % 3 == 0 then glow elseif i % 3 == 1 then accent else neighbour
		Cosmos.nebula(parent, at, V(330, 170, 330), tint, tint:Lerp(BLACK, 0.4), 11, 230)
	end
	for i = 1, 4 do
		local angle = start + 0.5 + i / 4 * TAU
		local rig =
			Cosmos.galaxy(parent, random:NextNumber(50, 95), 2 + i % 2, 54, { glow, accent, WHITE })
		local at = V(math.sin(angle) * 640, random:NextNumber(-260, 280), math.cos(angle) * 640)
		rig.hub.CFrame = BASE
			* CFrame.new(at)
			* CFrame.Angles(random:NextNumber(0.5, 1.2), 0, random:NextNumber(-0.8, 0.8))
	end
end

-- Closed line with `sides` corners, facing Z: gates, tunnels, rings.
function Cosmos.polygon(
	rig: Rig,
	place: CFrame,
	sides: number,
	radius: number,
	width: number,
	color: Color3
)
	for i = 1, sides do
		local a, b = (i - 1) / sides * TAU, i / sides * TAU
		local from = place * V(math.cos(a) * radius, math.sin(a) * radius, 0)
		local to = place * V(math.cos(b) * radius, math.sin(b) * radius, 0)
		Kit.bar(rig, from, to, width, color)
	end
end

-- Fire, sparks or snow that something leaves behind on its way.
function Cosmos.tail(
	parent: Instance,
	texture: string,
	from: Color3,
	to: Color3,
	size: number,
	rate: number
): Part
	local source = Kit.part(parent, Vector3.one * size * 0.5, BLACK)
	source.Transparency = 1
	Kit.emitter(source, {
		Texture = texture,
		Color = ColorSequence.new(from, to),
		Rate = rate,
		Lifetime = NumberRange.new(0.5, 1),
		Speed = NumberRange.new(size * 0.2, size),
		SpreadAngle = Vector2.new(180, 180),
		Rotation = NumberRange.new(0, 360),
		Size = NumberSequence.new(size, 0),
		Transparency = NumberSequence.new(0.2, 1),
	})
	return source
end

-- A blow with everything: light, splinters and a wave, `size` studs wide.
function Cosmos.blast(stage: Kit.Stage, at: Vector3, colors: Colors, size: number, count: number)
	Kit.flash(stage, colors.pale, 0.55)
	Kit.hit(stage, 1.8)
	Kit.wave(stage, at, colors.glow, size, 0.9)
	Kit.burst(stage, at, count, size * 0.6, function(i)
		local tint = if i % 3 == 0
			then colors.pale
			elseif i % 3 == 1 then colors.glow
			else colors.hot
		local thick = size * 0.004 * (1 + i % 3)
		return V(thick, thick, thick * (2 + i % 5)), tint, nil
	end)
end

return Cosmos
