const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option
const Smiley = require("@s/utils/constants/smiley")

const folders: { Types.SchemaFolder } = {}
const prefix = "smiley_"

for _, condition in Smiley do
	const title = condition.title
	const value = condition.value

	const controls: { Types.SchemaItem? } = {
		UI.Switch(Display(title), prefix .. value, false),
	}

	if condition.max then
		const min = condition.min or 0
		const default = condition.default or 2

		-- stylua: ignore
		table.insert(controls, UI.Slider("最小值", prefix .. value .. "_min", min, condition.max, default, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = prefix .. value },
		}))
	end

	table.insert(folders, UI.Folder(Display(title), controls))
end

return UI.Tab("笑脸条件", "", folders, "smiley_open")
