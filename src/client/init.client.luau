--!strict
-- Client entry point. Two-phase bootstrap: init() every module in Controllers,
-- then start() every module, so start() can rely on all others being ready.

local FIRST = "Story" -- its black cover hides the world while the rest gets ready

local folder = script:FindFirstChild("Controllers")

local loaded: { { name: string, module: any } } = {}
if folder then
	for _, child in folder:GetChildren() do
		if child:IsA("ModuleScript") then
			table.insert(loaded, { name = child.Name, module = (require :: any)(child) })
			-- The engine stops a script that runs too long without a pause; slow devices need them.
			task.wait()
		end
	end
end
table.sort(loaded, function(a, b)
	if (a.name == FIRST) ~= (b.name == FIRST) then
		return a.name == FIRST
	end
	return a.name < b.name
end)

for _, entry in loaded do
	if typeof(entry.module.init) == "function" then
		entry.module.init()
		task.wait()
	end
end

for _, entry in loaded do
	if typeof(entry.module.start) == "function" then
		task.spawn(entry.module.start)
	end
end

print("[galactic-dna-roblox-sim] client started")
