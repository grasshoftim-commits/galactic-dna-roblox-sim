--!strict
-- Remembers a few things from visit to visit: whether the player has seen the story, and the daily
-- gifts. A gift is only handed out once the data store has confirmed it, so nobody gets it twice, not
-- even on two servers. In Studio, or in a place that was never published, there may be no store: then
-- all of it lasts for this visit.

local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local PlayerState = require(script.Parent.PlayerState)
local Rewards = require(ReplicatedStorage.Shared.Rewards)

type Record = {
	version: number,
	story: boolean,
	daysTaken: number,
	lastDay: number, -- number of the day of the last gift, see Rewards.dayOf
}

local Visits = {}

local STUDIO = RunService:IsStudio()
local STORE = if STUDIO then "VisitsStudio" else "Visits"
local ATTEMPTS = 3
local JOIN_SECONDS = 10 -- until a profile must exist

local store: DataStore? = nil
local records: { [Player]: Record } = {}
local busy: { [Player]: boolean } = {}
local shift: { [Player]: number } = {} -- days that the test panel has jumped ahead

-- Whatever lies in the store, this is a proper record.
local function read(data: unknown): Record
	local source: { [string]: unknown } = if typeof(data) == "table" then data :: any else {}
	local function number(key: string): number
		local value = source[key]
		return if typeof(value) == "number" and value == value then math.max(value, 0) else 0
	end
	return {
		version = 1,
		story = source.story == true,
		daysTaken = number("daysTaken"),
		lastDay = number("lastDay"),
	}
end

local function today(player: Player): number
	return Rewards.dayOf(os.time()) + (shift[player] or 0)
end

local function show(player: Player)
	local profile, record = PlayerState.get(player), records[player]
	if not profile or not record then
		return
	end
	profile.visit = {
		newcomer = not record.story,
		daysTaken = record.daysTaken,
		dayOpen = record.lastDay < today(player),
	}
end

-- Changes the record in the store. `change` returns false when there is nothing to do any more; it may
-- run several times. Returns whether the change was made.
local function update(player: Player, change: (record: Record) -> boolean): boolean
	local target = store
	if not target then
		local record = records[player] or read(nil)
		records[player] = record
		return change(record)
	end
	for attempt = 1, ATTEMPTS do
		local changed, latest = false, nil :: Record?
		local ok, problem = pcall(function()
			target:UpdateAsync(`user_{player.UserId}`, function(old: any)
				local record = read(old)
				changed = change(record)
				latest = record
				if not changed then
					return nil
				end
				return record, { player.UserId }
			end)
		end)
		if ok and latest then
			records[player] = latest
			return changed
		end
		warn(`[Visits] saving failed ({attempt}/{ATTEMPTS}): {problem}`)
		if attempt < ATTEMPTS then
			task.wait(2 ^ attempt)
		end
	end
	return false
end

-- Takes the gift of today. Returns its index in Rewards.DAYS, or nil if there is none. Yields.
function Visits.takeDay(player: Player): number?
	if not records[player] or busy[player] then
		return nil
	end
	busy[player] = true
	local index = 0
	local day = today(player)
	local taken = update(player, function(record)
		if record.lastDay >= day then
			return false
		end
		index = Rewards.nextDay(record.daysTaken)
		record.daysTaken += 1
		record.lastDay = day
		return true
	end)
	busy[player] = nil
	show(player)
	return if taken then index else nil
end

function Visits.storySeen(player: Player)
	local record = records[player]
	if not record or record.story then
		return
	end
	record.story = true -- at once, whatever the store says
	show(player)
	update(player, function(latest)
		latest.story = true
		return true
	end)
end

-- For the test panel.
function Visits.tellAgain(player: Player)
	local record = records[player]
	if record then
		record.story = false
		show(player)
	end
end

function Visits.nextDay(player: Player)
	shift[player] = (shift[player] or 0) + 1
	show(player)
end

local function load(player: Player)
	local target = store
	local data: unknown = nil
	if target then
		for attempt = 1, ATTEMPTS do
			local ok, result = pcall(function()
				return target:GetAsync(`user_{player.UserId}`)
			end)
			if ok then
				data = result
				break
			end
			warn(`[Visits] loading failed ({attempt}/{ATTEMPTS}): {result}`)
			if attempt == ATTEMPTS then
				if not STUDIO then
					return -- no gifts and no story, rather than the wrong ones
				end
				store = nil -- Studio without access to the stores
			else
				task.wait(if STUDIO then 0 else 2 ^ attempt)
			end
		end
	end
	local deadline = os.clock() + JOIN_SECONDS
	while not PlayerState.get(player) and os.clock() < deadline do
		task.wait()
	end
	if player.Parent ~= Players then
		return
	end
	records[player] = read(data)
	show(player)
	PlayerState.push(player)
end

function Visits.start()
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore(STORE)
	end)
	if ok then
		store = result
	else
		warn(`[Visits] nothing is remembered: {result}`)
	end
	Players.PlayerAdded:Connect(load)
	Players.PlayerRemoving:Connect(function(player)
		records[player], busy[player], shift[player] = nil, nil, nil
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(load, player)
	end
	-- At midnight the next gift is there.
	while true do
		task.wait(5)
		for player in records do
			show(player)
		end
	end
end

return Visits
