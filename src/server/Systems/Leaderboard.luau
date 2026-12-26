--!strict
-- Worldwide leaderboard of the best income per second. Every player has one saved record, so
-- players who are offline stay on the board. Progress itself is not saved yet and starts at zero
-- after joining; that is why this keeps the record and not the current income.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerState)
local Ranking = require(ReplicatedStorage.Shared.Util.Ranking)
local World = require(script.Parent.World)

type Record = { score: number, saved: number, saving: boolean }

local Leaderboard = {}

-- Records from Studio (test buttons!) never get onto the real board.
local STORE_NAME = if RunService:IsStudio() then "BestIncomeStudio" else "BestIncome"
local SAVE_ATTEMPTS = 3
local CLOSE_SECONDS = 25

local store: OrderedDataStore? = nil
local records: { [number]: Record } = {} -- of everybody who was on this server
local savedTop: { Ranking.Entry } = {}
local names: { [number]: string } = {}
local unknownNames: { [number]: boolean } = {} -- not asked again before the next sync
local lastShown = ""

local function openStore()
	-- Fails in a place that was never published.
	local ok, result = pcall(function()
		return DataStoreService:GetOrderedDataStore(STORE_NAME)
	end)
	if ok then
		store = result
	else
		warn(`[Leaderboard] only this server is ranked: {result}`)
	end
end

local function save(userId: number)
	local record = records[userId]
	local target = store
	if not target or not record or record.saving or record.score <= record.saved then
		return
	end
	record.saving = true
	for attempt = 1, SAVE_ATTEMPTS do
		local score = record.score
		local ok, message = pcall(function()
			target:UpdateAsync(tostring(userId), function(old: any)
				if typeof(old) == "number" and old >= score then
					return nil -- keeps the better record
				end
				return score
			end)
		end)
		if ok then
			record.saved = score
			break
		end
		warn(`[Leaderboard] saving failed ({attempt}/{SAVE_ATTEMPTS}): {message}`)
		if attempt < SAVE_ATTEMPTS then
			task.wait(2 ^ attempt)
		end
	end
	record.saving = false
end

local function sample()
	for player, profile in PlayerState.all() do
		-- Data stores sort whole numbers only.
		local score = math.round(PlayerState.incomeOf(profile))
		local record = records[player.UserId]
		if not record then
			record = { score = 0, saved = 0, saving = false }
			records[player.UserId] = record
		end
		record.score = math.max(record.score, score)
		names[player.UserId] = player.DisplayName
	end
end

local function loadTop(): boolean
	local target = store
	if not target then
		return false
	end
	local ok, result = pcall(function()
		return target:GetSortedAsync(false, Config.LEADERBOARD_SIZE):GetCurrentPage()
	end)
	if not ok then
		warn(`[Leaderboard] loading failed: {result}`)
		return false
	end
	local top: { Ranking.Entry } = {}
	for _, item in result :: { { key: string, value: number } } do
		local userId = tonumber(item.key)
		if userId then
			table.insert(top, { userId = userId, score = item.value })
		end
	end
	savedTop = top
	return true
end

local function nameOf(userId: number): string
	if unknownNames[userId] then
		return "Unbekannt"
	end
	if not names[userId] then
		local ok, name = pcall(function()
			return Players:GetNameFromUserIdAsync(userId)
		end)
		if not ok then
			unknownNames[userId] = true
			return "Unbekannt"
		end
		names[userId] = name
	end
	return names[userId]
end

local function show()
	local live: { Ranking.Entry } = {}
	for userId, record in records do
		table.insert(live, { userId = userId, score = record.score })
	end
	local rows = {}
	local summary = {}
	for _, entry in Ranking.merge(savedTop, live, Config.LEADERBOARD_SIZE) do
		local amount = Balance.formatIncome(entry.score):gsub("%.", ",")
		local row = { userId = entry.userId, name = nameOf(entry.userId), score = `{amount} $/s` }
		table.insert(rows, row)
		table.insert(summary, `{row.userId} {row.name} {row.score}`)
	end
	-- Unchanged boards cause no network traffic.
	local text = table.concat(summary, "\n")
	if text ~= lastShown then
		lastShown = text
		World.board.show(rows)
	end
end

local function saveAll()
	for userId in records do
		task.spawn(save, userId)
	end
end

local function isSaving(): boolean
	for _, record in records do
		if record.saving then
			return true
		end
	end
	return false
end

function Leaderboard.start()
	World.board.show({})
	openStore()
	Players.PlayerRemoving:Connect(function(player)
		save(player.UserId)
	end)
	game:BindToClose(function()
		sample()
		saveAll()
		local deadline = os.clock() + CLOSE_SECONDS
		while isSaving() and os.clock() < deadline do
			task.wait(0.1)
		end
	end)

	local nextSync = 0
	while true do
		sample()
		if os.clock() >= nextSync then
			nextSync = os.clock() + Config.LEADERBOARD_SYNC_SECONDS
			table.clear(unknownNames)
			saveAll()
			local online = loadTop()
			World.board.note(
				if online
					then "Auch Spieler, die offline sind, bleiben auf der Liste"
					else "Weltweite Liste nicht erreichbar, hier zählt nur dieser Server"
			)
		end
		show()
		task.wait(1)
	end
end

return Leaderboard
