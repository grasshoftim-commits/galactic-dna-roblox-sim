--!strict
-- The two muscular people of the lobby, the gun trader and the buyer. The server builds them from a
-- few blocks; clients put the figures of tools/worlds/traders.py over them and move their groups, see
-- PlazaFx. The measures are those of the Blender figure and get multiplied by `scale`.

local Kit = require(script.Parent.Kit)

export type Dress = {
	tag: string,
	look: string, -- lobby_<look>_body, _head, _arml, _armr
	scale: number,
	skin: Color3,
	hair: Color3,
	shirt: Color3,
	trousers: Color3,
}

local Figure = {}

-- `at` is the floor below the figure, which looks to the -Z side of it. Returns its root.
function Figure.build(parent: Instance, name: string, at: CFrame, dress: Dress): BasePart
	local model = Kit.taggedModel(parent, name, dress.tag)
	model:SetAttribute("Size", dress.scale)
	local root = Kit.part(model, Vector3.one, at * CFrame.new(0, 3, 0), Kit.DARK)
	root.Name = "Root"
	root.Transparency = 1
	root.CanCollide = false
	model.PrimaryPart = root

	local function group(id: string, blocks: { { size: Vector3, at: Vector3, color: Color3 } })
		local piece =
			Kit.look(model, `lobby_{dress.look}_{id:lower()}`, at, Vector3.one * dress.scale)
		piece:SetAttribute("Group", id)
		for _, block in blocks do
			local spot = at * CFrame.new(block.at * dress.scale)
			Kit.part(piece, block.size * dress.scale, spot, block.color)
		end
	end
	group("Body", {
		{ size = Vector3.new(2.2, 3.2, 1.1), at = Vector3.new(0, 1.6, 0), color = dress.trousers },
		{ size = Vector3.new(3.2, 2.7, 1.4), at = Vector3.new(0, 4.5, 0), color = dress.shirt },
	})
	group("Head", {
		{ size = Vector3.new(1.8, 2.6, 1.8), at = Vector3.new(0, 7.3, 0), color = dress.skin },
		{ size = Vector3.new(1.8, 0.6, 1.9), at = Vector3.new(0, 8.8, 0), color = dress.hair },
	})
	for side, id in { [-1] = "ArmL", [1] = "ArmR" } do
		group(id, {
			{
				size = Vector3.new(1, 3.5, 1.1),
				at = Vector3.new(side * 2.2, 4.2, 0),
				color = dress.skin,
			},
		})
	end
	return root
end

-- What opens the menu of the figure.
function Figure.prompt(root: BasePart, name: string, action: string, menu: string)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = action
	prompt.ObjectText = name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 16
	prompt.RequiresLineOfSight = false
	prompt:SetAttribute("Menu", menu)
	prompt.Parent = root
end

return table.freeze(Figure)
