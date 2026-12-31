const UI = require("@s/ui_schema/builder")
const Field = require("@s/movement/field")

return UI.Tab("Robo Bear 挑战", "rbxassetid://113324128574355", {
	UI.Folder("Robo Bear 挑战", {
		UI.Switch("自动 Robo Bear 挑战（RBC）", "rbc_enabled", false),
		UI.Dropdown("预设", "rbc_preset", {
			"Blue",
			"Red",
			"White",
		}, "Red"),
		UI.Dropdown("待购买的驱动器", "rbc_buy_drives", {
			"Blue",
			"Red",
			"White",
			"Glitched",
		}, nil, { Drives = true, Multiple = true }),
		UI.Switch("达到轮次时退出", "rbc_quit_at_round", false),
		UI.Switch(
			"达到轮次时禁用 RBC",
			"rbc_disable_at_round",
			false,
			{ Tooltip = "适合想手动进行下一轮时使用" }
		),
		UI.Slider("最小轮次", "rbc_disable_at_round_min", 4, 25, 15),
		UI.Switch("自动购买 Robo 通行证", "rbc_buy_pass", false),
		UI.Slider("购买冷却（分钟）", "rbc_pass_cooldown", 0, 120, 0),
		UI.Switch("维持 10 层精准", "rbc_precise", false, { Remote = true }),
		UI.Slider("最小轮次（精准）", "rbc_precise_min", 1, 15, 5),
		UI.Switch("重抽以获得数字蜜蜂", "rbc_reroll_bees", false),
		UI.Slider("最大重抽次数（蜜蜂）", "rbc_reroll_bees_max", 0, 5, 2),
		UI.Switch("击杀金色齿轮割草机", "rbc_gold_cog", true),
		UI.Slider("最大轮次（金色齿轮）", "rbc_gold_cog_max", 1, 22, 6),
		UI.Switch("自动使用材料", "rbc_materials", false),
		UI.Button("配置材料（RBC）", "rbc_materials_open"),
		UI.Button("配置蜜蜂优先级", "rbc_beepriority_open"),
	}, { Enabled = true }),

	UI.Folder("玩具", {
		UI.Switch("自动使用增益道具", "rbc_boosters", false),
		UI.Switch("仅在 RBC 中使用增益道具", "rbc_booster_srbc", false, { Indent = true }), --todo check what this was
		UI.Slider("最小轮次（增益道具）", "rbc_boosters_round", 1, 25, 20),
		UI.Switch("自动贴纸堆叠器", "rbc_stacker", false),
		UI.Switch("仅在 RBC 中使用堆叠器", "rbc_stacker_rbc", false, { Indent = true }), --todo check what this was
		UI.Slider("最小轮次（堆叠器）", "rbc_stacker_round", 1, 25, 20),
	}, { Enabled_D = true }),

	UI.Folder("任务设置", {
		UI.Dropdown(
			"最佳蓝色田地",
			"rbc_best_blue_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListBlue }
		),
		UI.Dropdown(
			"最佳红色田地",
			"rbc_best_red_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListRed }
		),
		UI.Dropdown(
			"最佳白色田地",
			"rbc_best_white_field",
			nil,
			"None",
			{ Field = true, Start = "None", Width = 250, Values = Field.ListWhite }
		),
		UI.Dropdown("粘液方式", "rbc_goo_method", { "Passive", "Gumdrops" }, "Gumdrops"),
		UI.Switch("自动主页任务", "rbc_homepage", false),
		UI.Slider("最小等级（主页任务）", "rbc_homepage_min", 1, 10, 1),
		UI.Switch("选择齿轮奖励最多的任务", "rbc_highest_cog", false),
		UI.Switch("允许转化类任务", "rbc_cog_convert", false, { Indent = true }),
		UI.Slider("齿轮任务最大轮次", "rbc_cog_max_round", 1, 15, 9),

		UI.Switch("蜂巢颜色不符时重抽", "rbc_reroll_quests", false),
		UI.Slider("重抽所需最小轮次", "rbc_reroll_quests_min", 4, 25, 10),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("升级设置", {
		UI.Switch("购买齿轮升级", "rbc_cog_upgrades", true),
		UI.Switch("购买后重抽", "rbc_reroll_upgrades", false),
		UI.Slider("最大重抽次数（升级）", "rbc_reroll_upgrades_max", 0, 5, 2),
		UI.Switch("购买自定义升级", "rbc_upgrades", false),
		UI.Button("配置升级", "rbc_upgrades_open"),
	}, { Right = true }),

	UI.Folder("装备设置", {
		UI.Switch("自动装备面具", "rbc_mask", false),
		UI.Slider("最小轮次（面具）", "rbc_mask_min_round", 4, 25, 5),
		UI.Dropdown(
			"最佳蓝色面具",
			"rbc_blue_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Diamond Mask",
			{ Width = 250 }
		),
		UI.Dropdown(
			"最佳红色面具",
			"rbc_red_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Demon Mask",
			{ Width = 250 }
		),
		UI.Dropdown(
			"最佳白色面具",
			"rbc_white_mask",
			{ "Diamond Mask", "Bubble Mask", "Demon Mask", "Fire Mask", "Gummy Mask", "Honey Mask" },
			"Gummy Mask",
			{ Width = 250 }
		),
		UI.Switch("自动装备工具", "rbc_tool", false),
		UI.Slider("最小轮次（工具）", "rbc_tool_min_round", 4, 25, 4),
		UI.Dropdown(
			"最佳蓝色工具",
			"rbc_blue_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Tide Popper",
			{ Width = 250 }
		),
		UI.Dropdown(
			"最佳红色工具",
			"rbc_red_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Dark Scythe",
			{ Width = 250 }
		),
		UI.Dropdown(
			"最佳白色工具",
			"rbc_white_tool",
			{ "Dark Scythe", "Gummyballer", "Tide Popper", "Petal Wand" },
			"Gummyballer",
			{ Width = 250 }
		),
	}, { Right = true }),

	UI.Folder("护符设置", {
		UI.Switch("自动齿轮护符", "amulet_cog", false),
		UI.Switch("自动保留旧护符", "amulet_cog_old", false),
		UI.Button("配置护符（齿轮）", "amulet_cog_open"),
	}, { Right = true }),
})
