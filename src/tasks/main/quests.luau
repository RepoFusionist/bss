const Types = require("@s/types")
const Manager = require("@s/core/manager")
const State = require("@s/state")

const Config = require("@s/core/config")
const StateConfig = Config.State

const Quests = require("@s/features/quests")
const CanEquip = require("@s/features/equipment").CanEquip
const StateQuests = Quests.State
const QuestTasks = StateQuests.Tasks

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames

const FieldAvailable = require("@s/features/field_available")
const Cache = require("@s/remotes").Cache
const PetalFields = require("@s/utils/constants/petal_fields")

const field_fallbacks: { [string]: { string }? } = {
	["Stump Field"] = { "Pine Tree Forest", "Bamboo Field" },
	["Coconut Field"] = { "Spider Field" },
}

const function find_available(list: { string }?): string?
	if list then
		for _, field in list do
			if FieldAvailable(field) then
				return field
			end
		end
	end

	return nil
end

const function get_best_field(color: string): string?
	local field: string
	local list: { string }

	if color == "Blue" then
		field, list = StateConfig.quest_best_blue_field, Field.ListBlue()
	elseif color == "Red" then
		field, list = StateConfig.quest_best_red_field, Field.ListRed()
	elseif color == "White" then
		field, list = StateConfig.quest_best_white_field, Field.ListWhite()
	else
		return nil
	end

	if not FieldNames[field] then
		field = list[#list]
	end

	if not field then
		return nil
	end

	return if FieldAvailable(field) then field else find_available(field_fallbacks[field])
end

const function get_quest_field(quest: Types.QuestData): string?
	const field = quest.Field
	if field then
		return if FieldAvailable(field) then field else nil
	end

	const color = quest.Color
	if not color then
		return if quest.Tool then StateConfig.field else nil
	end

	if quest.Type ~= "Petals" then
		return get_best_field(color)
	end

	return if color == "Any" then StateConfig.field else find_available(PetalFields[color])
end

const function get_target(quest: Types.QuestData): string
	if quest.Type == "Duped" then
		return "复制代币"
	elseif quest.Type == "Goo" then
		return "粘液"
	end

	const name = if quest.Type == "Petals" then "花瓣" else "花粉"
	return if quest.Color then `{require("@s/utils/zhCN").Option(quest.Color)}{name}` else name
end

Manager.Add("quests", function(context)
	Quests.Refresh()
	table.clear(QuestTasks)

	if next(StateQuests.Items) then
		context.QuestItems = StateQuests.Items
		Manager.EnabledTasks.materials = true
	end

	local candidates = StateQuests.List
	-- Keep explicit bear order. Within normal farming, give a boosted quest field first refusal.
	if StateConfig.quest_boosted_fields and not StateConfig.quest_bear_priority and #candidates > 1 then
		local Fields = require("@s/features/quest_fields")
		local now = workspace:GetServerTimeNow()
		local target = Fields.Select(candidates, FieldNames,
			{Blue=Field.ListBlue(), Red=Field.ListRed(), White=Field.ListWhite()},
			{Blue=StateConfig.quest_best_blue_field, Red=StateConfig.quest_best_red_field, White=StateConfig.quest_best_white_field},
			State.FieldName, function(name)
				return Fields.ActiveBoost(require("@s/remotes").GetBuffTile(name .. " Boost"), now)
			end, StateConfig.quest_xmas_prio)
		if target then
			for i, quest in candidates do
				if get_quest_field(quest) == target
					and (not StateConfig.quest_xmas_prio or candidates[1].Theme ~= "Xmas" or quest.Theme == "Xmas")
				then
					candidates = table.clone(candidates)
					table.remove(candidates, i)
					table.insert(candidates, 1, quest)
					break
				end
			end
		end
	end
	for _, quest in candidates do
		const tool = quest.Tool
		if tool and not (CanEquip(tool) and CanEquip(Cache().EquippedCollector)) then
			continue
		end

		const field = get_quest_field(quest)
		if not field then
			continue
		end

		if field ~= State.FieldName then
			Field.Set(field, true, true)
		end

		if quest.Type == "Duped" then
			QuestTasks.DupedTokens = true
		elseif quest.Type == "Petals" then
			QuestTasks.Petals = true
			QuestTasks.Blooms = StateConfig.quest_near_blooms or nil
		elseif quest.Type == "Goo" and StateConfig.quest_goo_method == "Gumdrops" then
			context.Gumdrops = true
			Manager.EnabledTasks.materials = true
		end

		context.Tool = tool
		StateQuests.Current = quest
		const console = assert(State.Console)
		console.Status(true, `自动任务：在{require("@s/utils/zhCN").Option(field)}采集{get_target(quest)}（{quest.Title}）`)
		return "farm"
	end

	StateQuests.Current = nil
	return true
end)

const FlowersToggle = require("@s/listeners/events/flowers")
Config.OnChange("quest_ants", FlowersToggle)
FlowersToggle()

const BloomsToggle = require("@s/listeners/hooks/blooms")
Config.OnChange("quest_near_blooms", BloomsToggle)
BloomsToggle()

const PuffshroomsToggle = require("@s/listeners/events/puffshrooms")
Config.OnChange("quest_puffs", PuffshroomsToggle)
PuffshroomsToggle()

const function refresh()
	Quests.Reset()
	Manager.Cancel("quests", StateConfig.quest_enabled, State.Task1, "Cancelled", true)
end

for _, name in
	{
		"quest_boosted_fields",
		"quest_best_blue_field",
		"quest_best_red_field",
		"quest_best_white_field",
		"quest_goo_method",
		"quest_items",
		"quest_xmas",
		"quest_xmas_prio",
		"quest_bear_priority",
		"quest_bear_order",
		"quest_pollen",
		"quest_goo",
		"quest_petals",
		"quest_tools",
	}
do
	Config.OnChange(name, refresh)
end

Config.OnChange("quest_enabled", function()
	refresh()
	PuffshroomsToggle()
end)

refresh()
return nil
