--!strict
-- Small 3D pictures of creatures. They are built one per frame, so that a menu full of them never
-- hitches. First they are a few large blocks; the plates follow as soon as they are ready, as long as
-- there is memory for them.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local BrickMesh = require(script.Parent.Parent.BrickMesh)
local CreatureModel = require(script.Parent.Parent.CreatureModel)
local Types = require(Shared.Types)
local Ui = require(script.Parent.Parent.Ui)

export type Picture = {
	view: ViewportFrame,
	camera: Camera,
	blank: TextLabel, -- until the model is there
	wanted: Types.CreatureDef?,
	shown: Types.CreatureDef?,
	model: Model?,
	sculpts: { CreatureModel.Sculpt },
	kept: { string }?, -- pieces that are reserved for this picture
	middle: Vector3,
	size: Vector3,
	angle: number,
	queued: boolean,
}

local FIELD_OF_VIEW = 30
local HALF_TAN = math.tan(math.rad(FIELD_OF_VIEW / 2))
local START_ANGLE = -0.6
local MARGIN = 160 -- pixels above and below a list

local Picture = {}

local queue: { Picture } = {}
local working = false
local plating = false
local live: { [Picture]: boolean } = {} -- all with a model, true once they have their plates

-- Moves the camera so that the creature just fits, seen from the front and a little from above.
local function aim(picture: Picture)
	if not picture.model then
		return
	end
	local shape = picture.view.AbsoluteSize
	local aspect = if shape.X > 1 and shape.Y > 1 then shape.X / shape.Y else 1
	local size = picture.size
	local long = Vector2.new(size.X, size.Z).Magnitude
	local needed = math.max(size.Y / 2 + long * 0.12, long * 0.46 / aspect)
	local distance = needed / HALF_TAN + long * 0.3
	local angle = picture.angle
	local away = Vector3.new(math.sin(angle), 0.28, -math.cos(angle)).Unit
	picture.camera.CFrame = CFrame.lookAt(picture.middle + away * distance, picture.middle)
end

local function remove(picture: Picture)
	if picture.model then
		picture.model:Destroy()
		picture.model = nil
	end
	if picture.kept then
		BrickMesh.release(picture.kept)
		picture.kept = nil
	end
	picture.sculpts = {}
	live[picture] = nil
	picture.shown = nil
	picture.blank.Visible = true
end

-- Swaps the blocks for the plates, all at once. Returns whether there is nothing left to do.
local function plate(picture: Picture): boolean
	if not picture.kept then
		local names: { string } = {}
		for _, sculpt in picture.sculpts do
			if not BrickMesh.isMissing(sculpt.mesh) and not table.find(names, sculpt.mesh) then
				table.insert(names, sculpt.mesh)
			end
		end
		if not BrickMesh.keep(names) then
			return false -- perhaps later, when others are gone
		end
		picture.kept = names
	end
	local ready = true
	for _, name in picture.kept :: { string } do
		if not BrickMesh.get(name) and not BrickMesh.isMissing(name) then
			ready = false
		end
	end
	if ready then
		for _, sculpt in picture.sculpts do
			if not BrickMesh.isMissing(sculpt.mesh) then
				CreatureModel.setBricks(sculpt, true, true)
			end
		end
	end
	return ready
end

-- Is it on the screen, or scrolled out of its list?
local function isSeen(picture: Picture): boolean
	local view = picture.view
	local list = view:FindFirstAncestorOfClass("ScrollingFrame")
	if not list then
		return true
	end
	local top = view.AbsolutePosition.Y - list.AbsolutePosition.Y
	return top + view.AbsoluteSize.Y > 0 and top < list.AbsoluteSize.Y
end

-- Gives the room of a picture out of sight to somebody else, it is made of blocks again.
local function freeOne()
	for picture in live do
		if picture.kept and not isSeen(picture) then
			for _, sculpt in picture.sculpts do
				CreatureModel.setBricks(sculpt, false)
			end
			CreatureModel.chunky(picture.sculpts)
			BrickMesh.release(picture.kept)
			picture.kept = nil
			live[picture] = false
			return
		end
	end
end

local function plateAll()
	while next(live) do
		for picture, plated in table.clone(live) do
			if not plated and live[picture] == false and isSeen(picture) then
				live[picture] = plate(picture)
				if not picture.kept then
					freeOne()
				end
			end
		end
		task.wait(0.1)
	end
	plating = false
end

local function build(picture: Picture, def: Types.CreatureDef)
	local model, _, _, sculpts = CreatureModel.build(def, 1)
	CreatureModel.chunky(sculpts)
	-- Viewports do not show them, they would only cost memory.
	for _, child in model:GetDescendants() do
		if child:IsA("ParticleEmitter") or child:IsA("Light") then
			child:Destroy()
		end
	end
	local frame, size = model:GetBoundingBox()
	picture.middle, picture.size = frame.Position, size
	picture.model, picture.shown = model, def
	picture.blank.Visible = false
	model.Parent = picture.view
	aim(picture)
	picture.sculpts = sculpts
	live[picture] = false
	if not plating then
		plating = true
		task.spawn(plateAll)
	end
end

local function work()
	while #queue > 0 do
		RunService.PreRender:Wait()
		local picture = table.remove(queue, 1) :: Picture
		picture.queued = false
		local def = picture.wanted
		if def and picture.shown ~= def then
			remove(picture)
			local ok, problem = pcall(CreatureModel.prepare, def)
			-- Meanwhile the menu may want something else; then it is in the queue again.
			if ok and picture.wanted == def and picture.shown ~= def then
				ok, problem = pcall(build, picture, def)
			end
			if not ok then
				warn(`no picture of {def.id}: {problem}`)
			end
		end
	end
	working = false
end

function Picture.create(props: { [string]: any }, placeholder: string?): Picture
	local camera = Instance.new("Camera")
	camera.FieldOfView = FIELD_OF_VIEW
	local view = Ui.new("ViewportFrame", {
		Ambient = Color3.fromRGB(205, 205, 222),
		BackgroundTransparency = 1,
		CurrentCamera = camera,
		LightColor = Color3.new(1, 1, 1),
		LightDirection = Vector3.new(0.5, -1, 1),
	}, { camera })
	for key, value in props do
		if key ~= "Parent" then
			view[key] = value
		end
	end
	local blank = Ui.label(placeholder or "🧬", 60, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.6, 0.6),
		TextTransparency = if placeholder then 0 else 0.6,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = view,
	})
	local picture: Picture = {
		view = view,
		camera = camera,
		blank = blank,
		wanted = nil,
		shown = nil,
		model = nil,
		sculpts = {},
		kept = nil,
		middle = Vector3.zero,
		size = Vector3.one,
		angle = START_ANGLE,
		queued = false,
	}
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		aim(picture)
	end)
	view.Destroying:Connect(function()
		picture.wanted = nil
		remove(picture)
	end)
	view.Parent = props.Parent
	return picture
end

-- Shows this creature as soon as it is its turn; nil frees the model.
function Picture.show(picture: Picture, def: Types.CreatureDef?)
	if picture.wanted == def then
		return
	end
	picture.wanted = def
	picture.angle = START_ANGLE
	if not def then
		remove(picture)
		return
	end
	if picture.shown and picture.shown ~= def then
		remove(picture)
	end
	if not picture.queued then
		picture.queued = true
		table.insert(queue, picture)
		if not working then
			working = true
			task.spawn(work)
		end
	end
end

-- In a long list only the creatures in sight, and those just outside of it, are worth a model.
type Item = { frame: GuiObject, picture: Picture, def: Types.CreatureDef }
function Picture.showVisible(list: ScrollingFrame, items: { [any]: any })
	local top, height = list.AbsolutePosition.Y, list.AbsoluteSize.Y
	for _, entry in items do
		local item = entry :: Item
		local at, size = item.frame.AbsolutePosition.Y - top, item.frame.AbsoluteSize.Y
		local visible = at + size > -MARGIN and at < height + MARGIN
		Picture.show(item.picture, if visible then item.def else nil)
	end
end

function Picture.turn(picture: Picture, angle: number)
	picture.angle = START_ANGLE + angle
	aim(picture)
end

return Picture
