--!strict
-- Pure sorting of the leaderboard.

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

return Ranking
