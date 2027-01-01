--!strict
-- DNA fusion machine with its control panel built onto its side. The looks are in
-- MachineSkins, the core and the collision parts stay the same on every level.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Contract = require(ReplicatedStorage.Shared.Contract)
local ControlPanel = require(script.Parent.ControlPanel)
local Kit = require(script.Parent.Kit)
local MachineSkins = require(script.Parent.MachineSkins)
local UpgradeButton = require(script.Parent.UpgradeButton)

export type Machine = {
	model: Model,
	floor: CFrame,
	core: BasePart, -- clients animate it while a mutation runs
	light: PointLight,
	upgrade: UpgradeButton.Button,
}

local Machine = {}

-- Shows the look of a level, and the next price on the panel. Clients read the level to
-- celebrate an upgrade.
function Machine.setLevel(machine: Machine, level: number)
	local core = machine.core
	if core:GetAttribute("Level") ~= level then
		local old = machine.model:FindFirstChild("Skin")
		if old then
			old:Destroy()
		end
		local look = MachineSkins.LIST[level]
		MachineSkins.build(level, machine.floor).Parent = machine.model
		core.Size = Vector3.one * MachineSkins.coreSize(level)
		core.Color = Kit.neonColor(look.core)
		machine.light.Color = look.theme.color
		machine.light.Range = 16 + level
		core:SetAttribute("Level", level)
	end
	local coming = MachineSkins.LIST[level + 1]
	UpgradeButton.show(machine.upgrade, level, Balance.fusionCost(level), coming and coming.name)
end

-- The front looks to -Z. `panelAt` is the floor below whoever stands at the control panel.
function Machine.build(folder: Folder, at: CFrame, panelAt: CFrame, color: Color3): Machine
	local model = Instance.new("Model")
	model.Name = "FusionMachine"
	model.Parent = folder

	local function solid(radius: number, height: number, spot: Vector3)
		local middle = at * (spot + Vector3.new(0, height / 2, 0))
		local p = Kit.disc(model, radius, height, middle, Kit.DARK)
		p.Name = "Collision"
		p.Transparency = 1
		p.CanQuery = false
	end
	solid(7, 0.6, Vector3.zero)
	solid(5.6, 1.2, Vector3.zero)
	solid(4.4, 13.8, Vector3.zero)
	for i = 0, 3 do
		local corner = CFrame.Angles(0, math.rad(45 + i * 90), 0)
		solid(1.7, 8, corner * Vector3.new(0, 0, -MachineSkins.CORNER))
	end

	local middle = at * CFrame.new(0, MachineSkins.CORE_HEIGHT, 0)
	local core = Kit.neon(model, Vector3.one, middle, Kit.VIOLET)
	core.Name = "MachineCore"
	core.Shape = Enum.PartType.Ball
	core:SetAttribute("OwnerUserId", 0)

	-- The control panel stands with its back against the machine: a housing and two pipes join them.
	local socket = at * Vector3.new(-6, 0.6, 0)
	local back = panelAt * CFrame.new(0, 0, 3.6)
	local inside = at * Vector3.new(-3.6, 0, 0)
	local function join(height: number, thickness: number, tint: Color3, material: Enum.Material)
		local up = Vector3.new(0, height, 0)
		Kit.beam(model, back.Position + up, inside + up, thickness, tint, material)
	end
	join(1.1, 2.6, Kit.DARK, Enum.Material.SmoothPlastic)
	join(2.3, 0.35, color, Enum.Material.Neon)
	join(3.6, 0.9, Kit.METAL, Enum.Material.SmoothPlastic)

	local machine: Machine = {
		model = model,
		floor = at,
		core = core,
		light = Kit.light(core, Kit.VIOLET, 18, 1),
		upgrade = ControlPanel.build(folder, panelAt, "Fusion", color, socket),
	}
	Machine.setLevel(machine, 1)
	CollectionService:AddTag(core, Contract.TAG_MACHINE)
	return machine
end

return Machine
