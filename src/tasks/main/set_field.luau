const Manager = require("@s/core/manager")
const Config = require("@s/core/config")
const StateConfig = Config.State
const Field = require("@s/movement/field")
const State = require("@s/state")
const Badges = require("@s/features/badges")
const Boosts = require("@s/features/boosts")

const Quests = require("@s/features/quests")
const Fields = require("@s/features/quest_fields")
const Remotes = require("@s/remotes")
const Rotation = require("@s/features/field_rotation").New()
local next_check = 0
local target: string?

const function quest_field(): string?
	if not StateConfig.quest_enabled then
		next_check = 0
		target = nil
		return nil
	end
	const now = os.clock()
	if now >= next_check then
		next_check = now + 3
		target = nil
		const ok, err = pcall(Quests.Refresh)
		if not ok then
			if State.Console then
				State.Console.Warn("Quest refresh failed", tostring(err))
			end
			next_check = now + 15
			return nil
		end
		const server_time = workspace:GetServerTimeNow()
		target = Fields.Select(Quests.State.List, Field.FieldNames, {
			Blue = Field.ListBlue(),
			Red = Field.ListRed(),
			White = Field.ListWhite(),
		}, {
			Blue = StateConfig.quest_best_blue_field,
			Red = StateConfig.quest_best_red_field,
			White = StateConfig.quest_best_white_field,
		}, State.FieldName, function(name)
			if not StateConfig.quest_boosted_fields then
				return 0
			end
			return Fields.ActiveBoost(Remotes.GetBuffTile(name .. " Boost"), server_time)
		end, StateConfig.quest_xmas_prio)
	end
	return if target and Field.FieldNames[target] then target else nil
end

Manager.Add("set_field", function()
	const quest = quest_field()
	const badge = if StateConfig.badges then Badges.GetField() else nil
	const field = quest or Boosts.FarmField() or badge or Rotation.Get(StateConfig, Field.FieldNames, os.clock()) or StateConfig.field

	if field ~= State.FieldName then
		Field.Set(field, true, true)
	end

	const console = assert(State.Console)
	console.Status(true, if quest then `任务田地 {field}` else `正在采集 {field}`)
	return "farm"
end)

Manager.EnabledTasks.set_field = true

const function refresh()
	Badges.Reset()
	Manager.Cancel("set_field", true, State.Task1, "Cancelled")
end

for _, name in { "badges", "badges_bl", "badges_prio" } do
	Config.OnChange(name, refresh)
end

return nil
