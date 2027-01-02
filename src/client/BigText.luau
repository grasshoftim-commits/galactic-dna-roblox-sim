--!strict
-- Numbers of any size. The engine never draws text larger than 100 points, which is small on a large
-- screen; these digits are painted once into one picture and can be as large as the screen.

local AssetService = game:GetService("AssetService")

local Ui = require(script.Parent.Ui)

local CELL = Vector2.new(92, 128) -- pixels of one character in the picture
local COLUMNS = 8
local SIZE = Vector2.new(CELL.X * COLUMNS, CELL.Y * 2)
local STROKE = 12 -- half the width of a line
local RIM = 7 -- dark edge around it
local DARK = 0.1

local ORDER = "0123456789xzu."
local ADVANCE: { [string]: number } = { ["1"] = 60, x = 70, z = 66, u = 68, ["."] = 36, [" "] = 30 }
local WIDE = 74 -- all other characters

type Line = { Vector2 }

export type BigText = {
	frame: GuiObject, -- colour it with a UIGradient
	set: (text: string) -> (),
	tint: (color: Color3) -> (),
}

local BigText = {}

local function at(x: number, y: number): Vector2
	return Vector2.new(x, y)
end

-- Adds a piece of an ellipse; 0 degrees is right, 90 is down.
local function bow(
	line: Line,
	x: number,
	y: number,
	wide: number,
	high: number,
	from: number,
	to: number
): Line
	local steps = math.ceil(math.abs(to - from) / 18)
	for step = 0, steps do
		local angle = math.rad(from + (to - from) * step / steps)
		table.insert(line, at(x + math.cos(angle) * wide, y + math.sin(angle) * high))
	end
	return line
end

local function shapes(): { [string]: { Line } }
	local two = bow({}, 46, 50, 20, 19, 190, 390)
	table.insert(two, at(27, 97))
	table.insert(two, at(66, 97))
	local u = bow({ at(30, 57) }, 46, 80, 16, 16, 180, 0)
	table.insert(u, at(62, 57))
	return {
		["0"] = { bow({}, 46, 64, 20, 33, 0, 360) },
		["1"] = { { at(37, 43), at(53, 31), at(53, 97) } },
		["2"] = { two },
		["3"] = { bow(bow({}, 44, 48, 19, 17, 200, 450), 44, 81, 21, 16, 270, 520) },
		["4"] = { { at(56, 97), at(56, 31), at(25, 76), at(67, 76) } },
		["5"] = { bow({ at(63, 31), at(32, 31), at(29, 61) }, 45, 76, 21, 21, 220, 510) },
		["6"] = { bow({}, 46, 77, 20, 20, 0, 360), { at(56, 31), at(29, 68) } },
		["7"] = { { at(26, 31), at(66, 31), at(41, 97) } },
		["8"] = { bow({}, 46, 47, 17, 16, 0, 360), bow({}, 46, 80, 20, 17, 0, 360) },
		["9"] = { bow({}, 46, 51, 20, 20, 0, 360), { at(63, 60), at(36, 97) } },
		x = { { at(30, 57), at(62, 97) }, { at(62, 57), at(30, 97) } },
		z = { { at(31, 57), at(61, 57), at(31, 97), at(61, 97) } },
		u = { u },
		["."] = { { at(46, 96), at(46, 97) } },
	}
end

local image: EditableImage? = nil
local ready = false

local function paint(target: EditableImage)
	local all = shapes()
	for index = 1, #ORDER do
		local lines = all[ORDER:sub(index, index)]
		local pixels = buffer.create(CELL.X * CELL.Y * 4)
		for row = 0, CELL.Y - 1 do
			for column = 0, CELL.X - 1 do
				local x, y = column + 0.5, row + 0.5
				local nearest = math.huge
				for _, line in lines do
					for corner = 2, #line do
						local a, b = line[corner - 1], line[corner]
						local wide, high = b.X - a.X, b.Y - a.Y
						local long = math.max(wide * wide + high * high, 1e-3)
						local share = math.clamp(((x - a.X) * wide + (y - a.Y) * high) / long, 0, 1)
						local left = x - a.X - wide * share
						local up = y - a.Y - high * share
						nearest = math.min(nearest, left * left + up * up)
					end
				end
				local away = math.sqrt(nearest)
				local fill = math.clamp(STROKE - away + 0.5, 0, 1)
				local value = DARK + (1 - 0.16 * y / CELL.Y - DARK) * fill
				local spot = (row * CELL.X + column) * 4
				for channel = 0, 2 do
					buffer.writeu8(pixels, spot + channel, math.round(value * 255))
				end
				local cover = math.clamp(STROKE + RIM - away + 0.5, 0, 1)
				buffer.writeu8(pixels, spot + 3, math.round(cover * 255))
			end
		end
		local cell = Vector2.new((index - 1) % COLUMNS, (index - 1) // COLUMNS)
		target:WritePixelsBuffer(cell * CELL, CELL, pixels)
		task.wait() -- one character per frame
	end
end

-- Paints the characters in the background. Until then, and without memory, normal text is shown.
function BigText.prepare()
	if image then
		return
	end
	local made, result = pcall(function()
		return AssetService:CreateEditableImage({ Size = SIZE })
	end)
	if not made or not result then
		return
	end
	image = result
	task.spawn(function()
		paint(result)
		ready = true
	end)
end

-- Fills the place given by `props` as far as the text allows, in its middle. Only digits, points,
-- spaces and the letters x, z and u.
function BigText.new(props: { [string]: any }): BigText
	local picture = image
	if not picture or not ready then
		props.TextXAlignment = Enum.TextXAlignment.Center
		local label = Ui.tileLabel("", 100, props)
		return {
			frame = label,
			set = function(text)
				label.Text = text
			end,
			tint = function(color)
				label.TextColor3 = color
			end,
		}
	end
	props.BackgroundTransparency = 1
	local group: CanvasGroup = Ui.new("CanvasGroup", props)
	local shape: UIAspectRatioConstraint = Ui.new("UIAspectRatioConstraint", { AspectRatio = 1 })
	local row = Ui.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		Parent = group,
	}, { shape })
	local glyphs: { ImageLabel } = {}
	local shown = ""
	return {
		frame = group,
		set = function(text)
			if text == shown then
				return
			end
			shown = text
			local total = CELL.X - WIDE -- room for the rims at both ends
			for index = 1, #text do
				total += ADVANCE[text:sub(index, index)] or WIDE
			end
			shape.AspectRatio = total / CELL.Y
			local pen = (CELL.X - WIDE) / 2
			for index = 1, math.max(#text, #glyphs) do
				local glyph = glyphs[index]
				if not glyph then
					glyph = Ui.new("ImageLabel", {
						AnchorPoint = Vector2.new(0.5, 0),
						BackgroundTransparency = 1,
						ImageContent = Content.fromObject(picture),
						ImageRectSize = CELL,
						Parent = row,
					})
					glyphs[index] = glyph
				end
				local character = text:sub(index, index)
				local place = if character == "" then nil else ORDER:find(character, 1, true)
				glyph.Visible = place ~= nil
				local advance = if character == "" then 0 else ADVANCE[character] or WIDE
				if place then
					glyph.ImageRectOffset =
						Vector2.new((place - 1) % COLUMNS * CELL.X, (place - 1) // COLUMNS * CELL.Y)
					glyph.Position = UDim2.fromScale((pen + advance / 2) / total, 0)
					glyph.Size = UDim2.fromScale(CELL.X / total, 1)
				end
				pen += advance
			end
		end,
		tint = function(color)
			group.GroupColor3 = color
		end,
	}
end

return BigText
