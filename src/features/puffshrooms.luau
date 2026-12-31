const Types = require("@s/types")
const StateConfig = require("@s/core/config").State
const StateQuests = require("@s/features/quests").State

const FieldAvailable = require("@s/features/field_available")
const GetBuffInfo = require("@s/remotes").GetBuffInfo

const Reader = require("@s/features/puff_reader")
const RARITIES = Reader.Rarities

const BLESSING_REFRESH = 2 * 3600 + 5 * 60

const function quest_rank(field: string, data: Types.Puffshroom?): number?
	if not (StateConfig.quest_enabled and StateConfig.quest_puffs) then
		return nil
	end

	for index, quest in StateQuests.Puffshrooms do
		if not quest.Field or quest.Field == field then
			if data then
				if quest.Level and data.Level < quest.Level then continue end
				const rank = if type(quest.Rarity) == "number" then quest.Rarity else RARITIES[quest.Rarity or ""] or 1
				if data.Rarity < rank then continue end
			end
			if StateConfig.quest_bear_priority then return index end
			return if StateConfig.quest_xmas_prio and quest.Theme == "Xmas" then 0 else 1
		end
	end

	return nil
end

const function already_maintained(): boolean
	if not StateConfig.puffs_maintain then
		return false
	end

	const start, combo = GetBuffInfo("Puffshroom Blessing")
	if not start or not combo or combo < 100 then return false end
	const tile = require("@s/remotes").GetBuffTile("Puffshroom Blessing")
	const duration = if tile and type(tile.TimerDur) == "number" then tile.TimerDur else BLESSING_REFRESH
	return workspace:GetServerTimeNow() - start < duration
end

const function IsPriorityField(field: string): boolean
	if StateConfig.puffs_priority_fields[field] then
		return true
	end

	if StateConfig.quest_enabled and StateConfig.quest_puffs then
		for _, quest in StateQuests.Puffshrooms do
			if quest.Field == field then
				return true
			end
		end
	end

	return false
end

const function IsFieldAllowed(field: string): boolean
	if StateConfig.puffs_fields_bl[field] or not FieldAvailable(field) then
		return false
	end

	return StateConfig.puffs_enabled and not already_maintained() or quest_rank(field) ~= nil
end

const function IsAllowed(data: Types.Puffshroom): boolean
	if quest_rank(data.Field, data) and not StateConfig.puffs_fields_bl[data.Field] and FieldAvailable(data.Field) then
		return Reader.Remaining(data) >= StateConfig.puffs_min_time
	end
	return StateConfig.puffs_enabled and not already_maintained() and data.Level >= StateConfig.puffs_min_lvl
		and data.Level <= StateConfig.puffs_max_lvl
		and data.Rarity >= (RARITIES[StateConfig.puffs_min_rarity] or 1)
		and Reader.Remaining(data) >= StateConfig.puffs_min_time
		and IsFieldAllowed(data.Field)
end

-- Share the same ordering between initial selection and arrival events.
-- Distance only breaks ties on selection, never interrupts a running task.
const function Prefer(a: Types.Puffshroom, b: Types.Puffshroom): boolean?
	if StateConfig.quest_bear_priority or StateConfig.quest_xmas_prio then
		const qa = quest_rank(a.Field, a) or math.huge
		const qb = quest_rank(b.Field, b) or math.huge
		if qa ~= qb then return qa < qb end
	end
	const pa = StateConfig.puffs_priority_fields[a.Field] == true
	const pb = StateConfig.puffs_priority_fields[b.Field] == true
	if pa ~= pb then return pa end
	if StateConfig.puffs_high_lvl_priority and a.Level ~= b.Level then return a.Level > b.Level end
	if a.Rarity ~= b.Rarity then return a.Rarity > b.Rarity end
	const prio_a, prio_b = IsPriorityField(a.Field), IsPriorityField(b.Field)
	return if prio_a ~= prio_b then prio_a else nil
end

return {
	Rarities = RARITIES,
	Prefer = Prefer,
	IsPriorityField = IsPriorityField,
	IsFieldAllowed = IsFieldAllowed,
	IsAllowed = IsAllowed,
}
