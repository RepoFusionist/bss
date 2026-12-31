const UI = require("@s/ui_schema/builder")

return UI.Tab("蜂巢", "", {
	UI.Folder("蜂巢", {
		UI.Dropdown("使用蜂王浆的蜜蜂", "hive_rj_slots", {}, nil, { Multiple = true }),
		UI.Dropdown("需要变异的蜜蜂", "hive_mutations_slots", {}, nil, { Multiple = true }),
	}),
})
