--!strict
-- Client entry point. Two-phase bootstrap: init() every module in Controllers,
-- then start() every module, so start() can rely on all others being ready.

local folder = script:FindFirstChild("Controllers")

local loaded: { [string]: any } = {}
if folder then
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			loaded[child.Name] = (require :: any)(child)
		end
	end
end

for _, module in loaded do
	if typeof(module.init) == "function" then
		module.init()
	end
end

for _, module in loaded do
	if typeof(module.start) == "function" then
		task.spawn(module.start)
	end
end

print("[galactic-dna-roblox-sim] client started")
