const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option

const Lobs = require("@s/utils/constants/lobs")
const Total = #Lobs

const folders: { Types.SchemaFolder } = {}
const prefix = "lobs_"

for _, lob in Lobs do
	const name = lob.Name
	const key = name:gsub(" ", "_"):lower()

	const controls: { Types.SchemaItem? } = {
		UI.Switch(Display(name), prefix .. key, true),

		UI.Slider("优先级", prefix .. key .. "_prio", 1, Total, 1, {
			Scale = true,
			Indent = true,
			ShowIf = { Id = prefix .. key },
		}),
	}

	table.insert(folders, UI.Folder(Display(name), controls))
end

return UI.Tab("抛射物优先级", "", folders, "lobs_open")
