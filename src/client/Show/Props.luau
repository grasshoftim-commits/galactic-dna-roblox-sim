--!strict
-- The things of the fusion shows that were made in Blender, see tools/worlds/show.py and the planets
-- there. They are built one after the other while the show already runs, and grow out of the ground as
-- soon as they are ready. The things of the last show stay, so the same one starts at once.

local Workspace = game:GetService("Workspace")

local Client = script.Parent.Parent
local Blocks = require(Client.Scenery.Blocks)
local BrickMesh = require(Client.BrickMesh)
local ClientState = require(Client.ClientState)
local Kit = require(script.Parent.Kit)
local Lobby = require(Client.Scenery.Lobby)
local Models = require(Client.Scenery.Models)

-- Places are seen from Kit.BASE.
export type Prop = {
	put: (place: CFrame) -> (),
	tint: (color: Color3?) -> (), -- of everything that shines on it; nil: it goes out
}
export type Props = {
	stand: (name: string, place: CFrame, scale: number) -> Prop,
	move: (name: string, scale: number) -> Prop, -- hidden until `put`
	step: () -> (), -- in every frame, after everything was put
	close: () -> (),
}
type Entry = {
	name: string,
	scale: number,
	place: CFrame,
	fixed: boolean, -- it grows out of the ground
	parts: { BasePart },
	rests: { CFrame }, -- of the parts, seen from the foot
	glows: { BasePart },
	usual: { Color3 },
	tint: Color3?,
	tinted: boolean,
	tall: number,
	bornAt: number,
	moved: boolean,
}

local AWAY = CFrame.new(0, -3000, 0)
local GROW = 0.45 -- seconds
local OUT = Color3.fromRGB(34, 30, 44) -- a light that is off

local Props = {}

local kept: { [string]: boolean } = {} -- built for the last show

-- Names of things that the planet or the lobby around the player is made of.
local function isNeeded(name: string): boolean
	local snapshot = ClientState.get()
	local here = snapshot and snapshot.planet or Lobby.ID
	return name:sub(1, #here + 1) == `{here}_`
end

local function paint(entry: Entry)
	for index, part in entry.glows do
		local color = entry.tint
		if not entry.tinted then
			part.Material, part.Color = Enum.Material.Neon, entry.usual[index]
		elseif color then
			part.Material, part.Color = Enum.Material.Neon, Kit.dim(color)
		else
			part.Material, part.Color = Enum.Material.SmoothPlastic, OUT
		end
	end
end

function Props.new(folder: Folder): Props
	local open = true
	local entries: { Entry } = {}
	local queue: { Entry } = {}
	local working = false
	local now: { [string]: boolean } = {}
	local cost = 0

	local function build(entry: Entry)
		local ok, shape = pcall(Models.get, entry.name)
		if not ok or not shape or not open then
			return
		end
		local size = Vector3.one * entry.scale
		local function add(one: Blocks.Shape, glow: boolean)
			local part = one.part:Clone()
			part.Size = one.part.Size * size
			part.CFrame = Kit.BASE * AWAY
			part.Parent = folder
			table.insert(entry.parts, part)
			table.insert(entry.rests, Blocks.stand(one, CFrame.identity, size))
			if glow or part.Material == Enum.Material.Neon then
				table.insert(entry.glows, part)
				table.insert(entry.usual, part.Color)
			end
		end
		add(shape, false)
		for _, glow in shape.more or {} do
			add(glow, true)
		end
		entry.tall = shape.part.Size.Y * entry.scale
		entry.bornAt = os.clock()
		entry.moved = true
		if entry.tinted then
			paint(entry)
		end
		table.insert(entries, entry)
	end

	local function work()
		if working then
			return
		end
		working = true
		task.defer(function()
			-- What nobody needs any more makes room.
			for name in kept do
				if not now[name] and not isNeeded(name) then
					Models.drop(name)
				end
			end
			kept = now
			local snapshot = ClientState.get()
			BrickMesh.reserve(Models.triangles(snapshot and snapshot.planet or Lobby.ID) + cost)
			while open and #queue > 0 do
				build(table.remove(queue, 1) :: Entry)
			end
			working = false
		end)
	end

	local function add(name: string, place: CFrame, scale: number, fixed: boolean): Prop
		local entry: Entry = {
			name = name,
			scale = scale,
			place = place,
			fixed = fixed,
			parts = {},
			rests = {},
			glows = {},
			usual = {},
			tint = nil,
			tinted = false,
			tall = 0,
			bornAt = 0,
			moved = false,
		}
		if not now[name] then
			now[name] = true
			cost += Models.cost(name)
		end
		table.insert(queue, entry)
		work()
		return {
			put = function(goal)
				entry.place = goal
				entry.moved = true
			end,
			tint = function(color)
				entry.tint, entry.tinted = color, true
				paint(entry)
			end,
		}
	end

	return {
		stand = function(name, place, scale)
			return add(name, place, scale, true)
		end,
		move = function(name, scale)
			return add(name, AWAY, scale, false)
		end,
		step = function()
			local time = os.clock()
			local parts: { BasePart }, places: { CFrame } = {}, {}
			for _, entry in entries do
				local age = time - entry.bornAt
				local growing = entry.fixed and age < GROW + 0.2
				if entry.moved or growing then
					entry.moved = false
					local at = Kit.BASE * entry.place
					if growing then
						at *= CFrame.new(0, (Kit.overshoot(age / GROW) - 1) * entry.tall, 0)
					end
					for index, part in entry.parts do
						table.insert(parts, part)
						table.insert(places, at * entry.rests[index])
					end
				end
			end
			if #parts > 0 then
				Workspace:BulkMoveTo(parts, places, Enum.BulkMoveMode.FireCFrameChanged)
			end
		end,
		close = function()
			open = false
			table.clear(queue)
		end,
	}
end

return Props
