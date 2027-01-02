--!strict
-- Three worldwide leaderboards: best income per second, highest speed and most time in the game.
-- Every player has one saved number per list, so players who are offline stay on the boards.
-- Progress itself is not saved yet and starts at zero after joining or a rebirth; that is why
-- income and speed keep the record and not the current value. The time adds up over all visits.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Util.Balance)
local Board = require(script.Parent.Parent.Build.Board)
local Config = require(ReplicatedStorage.Shared.Config)
local PlayerState = require(script.Parent.PlayerState)
local Ranking = require(ReplicatedStorage.Shared.Util.Ranking)
local World = require(script.Parent.World)

type Record = {
	stored: number, -- what is known to be in the data store
	score: number, -- best value of this server; unused by sums
	added: number, -- not saved yet; only used by sums
	saving: boolean,
}
type List = {
	name: string, -- of the data store
	board: Board.Board,
	sums: boolean, -- adds up instead of keeping the best value
	measure: (profile: PlayerState.Profile, seconds: number) -> number,
	format: (score: number) -> string,
	store: OrderedDataStore?,
	records: { [number]: Record }, -- of everybody who was on this server
	top: { Ranking.Entry },
	shown: string,
}

local Leaderboard = {}

-- Values from Studio (test buttons!) never get onto the real boards.
local STUDIO = RunService:IsStudio()
local SAVE_ATTEMPTS = 3
local CLOSE_SECONDS = 25

local names: { [number]: string } = {}
local unknownNames: { [number]: boolean } = {} -- not asked again before the next sync

local function newList(
	name: string,
	board: Board.Board,
	sums: boolean,
	measure: (PlayerState.Profile, number) -> number,
	format: (number) -> string
): List
	local list: List = {
		name = if STUDIO then `{name}Studio` else name,
		board = board,
		sums = sums,
		measure = measure,
		format = format,
		store = nil,
		records = {},
		top = {},
		shown = "",
	}
	-- Fails in a place that was never published.
	local ok, result = pcall(function()
		return DataStoreService:GetOrderedDataStore(list.name)
	end)
	if ok then
		list.store = result
	else
		warn(`[Leaderboard] {list.name}: only this server is ranked: {result}`)
	end
	return list
end

local function save(list: List, userId: number)
	local record = list.records[userId]
	local target = list.store
	if not target or not record or record.saving then
		return
	end
	local pending = if list.sums then record.added >= 1 else record.score > record.stored
	if not pending then
		return
	end
	record.saving = true
	for attempt = 1, SAVE_ATTEMPTS do
		local score, added = record.score, math.floor(record.added)
		local ok, result = pcall(function()
			return target:UpdateAsync(tostring(userId), function(old: any)
				if list.sums then
					return Ranking.sum(old, added)
				end
				return Ranking.record(old, score)
			end)
		end)
		if ok then
			if list.sums then
				record.added -= added
				record.stored = if typeof(result) == "number" then result else record.stored + added
			else
				record.stored = score
			end
			break
		end
		warn(`[Leaderboard] {list.name}: saving failed ({attempt}/{SAVE_ATTEMPTS}): {result}`)
		if attempt < SAVE_ATTEMPTS then
			task.wait(2 ^ attempt)
		end
	end
	record.saving = false
end

-- The board needs the old total of a sum at once; saving works without it, see Ranking.sum.
local function loadTotal(list: List, userId: number, record: Record)
	local target = list.store
	if not target then
		return
	end
	local ok, result = pcall(function()
		return target:GetAsync(tostring(userId))
	end)
	if ok and typeof(result) == "number" then
		record.stored = math.max(record.stored, result)
	elseif not ok then
		warn(`[Leaderboard] {list.name}: loading a total failed: {result}`)
	end
end

local function sample(lists: { List }, seconds: number)
	for player, profile in PlayerState.all() do
		names[player.UserId] = player.DisplayName
		for _, list in lists do
			local record = list.records[player.UserId]
			if not record then
				record = { stored = 0, score = 0, added = 0, saving = false }
				list.records[player.UserId] = record
				if list.sums then
					task.spawn(loadTotal, list, player.UserId, record)
				end
			end
			local value = list.measure(profile, seconds)
			if list.sums then
				record.added += value
			else
				-- Data stores sort whole numbers only.
				record.score = math.max(record.score, math.round(value))
			end
		end
	end
end

local function loadTop(list: List): boolean
	local target = list.store
	if not target then
		return false
	end
	local ok, result = pcall(function()
		return target:GetSortedAsync(false, Config.LEADERBOARD_SIZE):GetCurrentPage()
	end)
	if not ok then
		warn(`[Leaderboard] {list.name}: loading failed: {result}`)
		return false
	end
	local top: { Ranking.Entry } = {}
	for _, item in result :: { { key: string, value: number } } do
		local userId = tonumber(item.key)
		if userId then
			table.insert(top, { userId = userId, score = item.value })
		end
	end
	list.top = top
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

local function show(list: List)
	local live: { Ranking.Entry } = {}
	for userId, record in list.records do
		local score = if list.sums then record.stored + record.added else record.score
		table.insert(live, { userId = userId, score = score })
	end
	local rows = {}
	local summary = {}
	for _, entry in Ranking.merge(list.top, live, Config.LEADERBOARD_SIZE) do
		local row = {
			userId = entry.userId,
			name = nameOf(entry.userId),
			score = list.format(entry.score),
		}
		table.insert(rows, row)
		table.insert(summary, `{row.userId} {row.name} {row.score}`)
	end
	-- Unchanged boards cause no network traffic.
	local text = table.concat(summary, "\n")
	if text ~= list.shown then
		list.shown = text
		list.board.show(rows)
	end
end

local function saveAll(lists: { List })
	for _, list in lists do
		for userId in list.records do
			task.spawn(save, list, userId)
		end
	end
end

local function isSaving(lists: { List }): boolean
	for _, list in lists do
		for _, record in list.records do
			if record.saving then
				return true
			end
		end
	end
	return false
end

function Leaderboard.start()
	local boards = World.boards
	for _, board in { boards.income, boards.speed, boards.time } do
		board.show({})
	end
	local lists = {
		newList("BestIncome", boards.income, false, function(profile)
			return PlayerState.incomeOf(profile)
		end, function(score)
			return `{(string.gsub(Balance.formatIncome(score), "%.", ","))} $/s`
		end),
		newList("BestSpeed", boards.speed, false, function(profile)
			return profile.speed
		end, function(score)
			return (string.gsub(Balance.formatMoney(score), "%.", ","))
		end),
		newList("PlaySeconds", boards.time, true, function(_, seconds)
			return seconds
		end, Ranking.formatDuration),
	}

	Players.PlayerRemoving:Connect(function(player)
		for _, list in lists do
			task.spawn(save, list, player.UserId)
		end
	end)
	local last = os.clock()
	local function measure()
		local now = os.clock()
		sample(lists, now - last)
		last = now
	end
	game:BindToClose(function()
		measure()
		saveAll(lists)
		local deadline = os.clock() + CLOSE_SECONDS
		while isSaving(lists) and os.clock() < deadline do
			task.wait(0.1)
		end
	end)

	local function sync()
		while true do
			table.clear(unknownNames)
			saveAll(lists)
			for _, list in lists do
				list.board.note(
					if loadTop(list)
						then "Auch Spieler, die offline sind, bleiben auf der Liste"
						else "Weltweite Liste nicht erreichbar, hier zählt nur dieser Server"
				)
			end
			task.wait(Config.LEADERBOARD_SYNC_SECONDS)
		end
	end
	measure()
	task.spawn(sync)
	while true do
		measure()
		for _, list in lists do
			show(list)
		end
		task.wait(1)
	end
end

return Leaderboard
