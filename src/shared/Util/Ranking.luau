--!strict
-- Pure rules of the leaderboards.

export type Entry = { userId: number, score: number }

local Ranking = {}

-- Joins the saved scores with those of this server. Every player appears once, with the better
-- score; equal scores keep a fixed order.
function Ranking.merge(saved: { Entry }, live: { Entry }, limit: number): { Entry }
	local best: { [number]: number } = {}
	for _, list in { saved, live } do
		for _, entry in list do
			best[entry.userId] = math.max(best[entry.userId] or 0, entry.score)
		end
	end
	local merged: { Entry } = {}
	for userId, score in best do
		if score > 0 then
			table.insert(merged, { userId = userId, score = score })
		end
	end
	table.sort(merged, function(a, b)
		if a.score ~= b.score then
			return a.score > b.score
		end
		return a.userId < b.userId
	end)
	return table.move(merged, 1, math.min(limit, #merged), 1, {})
end

-- What a record becomes in the data store, or nil if the stored one stays.
function Ranking.record(stored: unknown, score: number): number?
	if typeof(stored) == "number" and stored >= score then
		return nil
	end
	return score
end

-- What a sum becomes in the data store. Only the new part is ever sent, so a total that could not
-- be loaded, or was loaded too early, can never shrink. nil if there is nothing to add.
function Ranking.sum(stored: unknown, added: number): number?
	local whole = math.floor(added)
	if whole <= 0 then
		return nil
	end
	return (if typeof(stored) == "number" then math.max(stored, 0) else 0) + whole
end

-- German text of a time in seconds: 45 Min. or 12 Std. 05 Min.
function Ranking.formatDuration(seconds: number): string
	local minutes = math.floor(seconds / 60)
	local hours = minutes // 60
	if hours == 0 then
		return `{minutes} Min.`
	end
	return string.format("%d Std. %02d Min.", hours, minutes % 60)
end

return Ranking
