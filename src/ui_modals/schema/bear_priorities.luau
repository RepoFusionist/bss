const UI = require("@s/ui_schema/builder")
const Default = require("@s/utils/bear_priorities").Default

return UI.Tab("任务角色优先级", "", {
	UI.Folder("任务角色优先级", {
		UI.TextBox("任务角色优先级", "quest_bear_order", Default),
	}),
})
