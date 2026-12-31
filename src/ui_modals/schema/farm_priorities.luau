const UI = require("@s/ui_schema/builder")
const Default = require("@s/utils/farm_priorities").Default

return UI.Tab("采集优先级", "", {
	UI.Folder("采集优先级", {
		UI.TextBox("采集优先级", "farm_priorities", Default),
	}),
})
