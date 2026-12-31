const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option

const Petals = require("@s/utils/constants/petals")
const Total = #Petals

return function(title: string, prefix: string)
	const folders: { Types.SchemaFolder } = {}

	for _, petal in Petals do
		const key = string.lower(petal)

		const controls: { Types.SchemaItem? } = {
			UI.Switch(Display(petal), prefix .. key, true),

			UI.Slider("优先级", prefix .. key .. "_prio", 1, Total, 1, {
				Scale = true,
				Indent = true,
				ShowIf = { Id = prefix .. key },
			}),
		}

		table.insert(folders, UI.Folder(Display(petal), controls))
	end

	return UI.Tab(title, "", folders)
end
