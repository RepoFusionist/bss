const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option

const Beequips = require("@s/utils/constants/beequips")

const prefix = "bqdel_"
const folders: { Types.SchemaFolder } = {
	UI.Folder("设置", {
		UI.Switch("保留已上蜡的装备", "bqdel_keep_waxed", true),
	}),
}

for _, name in Beequips do
	const key = name:gsub(" ", "_"):lower()

	const controls: { Types.SchemaItem? } = {
		UI.Switch(Display(name), prefix .. key, false),

		UI.Slider("允许删除的最高星级", prefix .. key .. "_stars", 0, 5, 2, {
			Indent = true,
			ShowIf = { Id = prefix .. key },
		}),
	}

	table.insert(folders, UI.Folder(Display(name), controls))
end

return UI.Tab("删除蜜蜂装备", "", folders)
