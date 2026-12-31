const Rewards = require("@s/features/planter_rewards")
const RewardStore = require("@s/features/planter_rewards_store")
const Planters = require("@s/features/planters")
const Field = require("@s/movement/field")
const Harvest = require("@s/features/planters/harvest")
const Planting = require("@s/features/planters/plant")
const function reward_candidates(values: Planters.PlanterConfig): { Rewards.Reward }
	const result = Rewards.Candidates(values, RewardStore.Timers(), RewardStore.Now())
	table.sort(result, function(a: Rewards.Reward, b: Rewards.Reward)
		const a_progress = Rewards.Progress(a, RewardStore.History(a.Planter))
		const b_progress = Rewards.Progress(b, RewardStore.History(b.Planter))
		if a_progress ~= b_progress then
			return a_progress > b_progress
		end
		if a.Chance ~= b.Chance then
			return a.Chance ~= true
		end
		return (table.find(Rewards.List, a) or 0) < (table.find(Rewards.List, b) or 0)
	end)
	return result
end

return function(values, existing, isQuest)
	local candidates = reward_candidates(values)
	local held, used = {}, {}
	for _, planter in existing do
		local field = Field.Find(planter.Pos)
		if field then used[field] = true end
		if not field or isQuest(planter) then continue end
		for _, entry in candidates do
			if Rewards.Matches(planter.Type, entry.Planter) and Rewards.FieldMatches(entry, field, RewardStore.History(entry.Planter)) then
				held[planter.ActorID] = true
				if Rewards.Full(planter.GrowthPercent) and Harvest.HarvestAny({planter}) then return true, held end
				break
			end
		end
	end
	if Planting.CanPlant() then
		for _, entry in candidates do
			local field = Rewards.AvailableField(entry, Field.FieldNames, used, RewardStore.History(entry.Planter))
			if field then
				local kind, place = Planters.FindSpecific(Rewards.DisplayName(entry.Planter), field)
				if kind and place then
					if not Planting.Plant(kind, place, entry.Name) then return true, held end
					return false, held
				end
			end
		end
	end
	return false, held
end
