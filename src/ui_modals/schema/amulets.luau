const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Constants = require("@s/utils/constants/amulets")

const folders: { Types.SchemaFolder } = {}

for _, group in Constants.Groups do
	const prefix = "amulet_" .. group.Key
	const stats = Constants.StatsFor(group.Key)
	const names = {}
	for _, stat in stats do
		table.insert(names, stat.Name)
	end
	const controls: { Types.SchemaItem? } = {
		UI.Dropdown("属性", prefix .. "_stats", names, nil, { Multiple = true, Full = true }),
		UI.Slider("最低百分比", prefix .. "_min", 0, 100, 0, { Scale = true }),
	}
	for _, stat in stats do
		if stat.Absolute then
			const max, step = Constants.StatLimit(stat)
			table.insert(
				controls,
				UI.Slider(require("@s/utils/zhCN").Option(stat.Name) .. "最低值", prefix .. "_stat_" .. Constants.StatID(stat.Name), 0, max, 0, {
					Scale = true,
					Step = step,
				})
			)
		end
	end
	if group.Key == "star" then
		table.insert(
			controls,
			UI.Dropdown("被动技能", prefix .. "_passives", Constants.Passives, nil, { Multiple = true, Full = true })
		)
		table.insert(controls, UI.Switch("必须具备所有选中的被动技能", prefix .. "_all", false))
	end
	table.insert(folders, UI.Folder(group.Title, controls))
end

return UI.Tab("护符", "", folders)
