const UI = require("@s/ui_schema/builder")
const Field = require("@s/movement/field")
const QuestPlanters = require("@s/utils/constants/planters/quest_planters")
const IsBeesmas = require("@s/remotes").IsBeesmas

return UI.Tab("任务", "rbxassetid://10709781824", {
	UI.Folder("任务", {
		UI.Switch("自动完成任务", "quest_enabled", false, { Tooltip = "自动接取已开启角色的任务。自动提交需在下方选择角色。" }),
		UI.Dropdown("自动接取和提交任务", "quest_claim", {
			"Bee Bear",
			"Black Bear",
			"Brown Bear",
			"Bucko Bee",
			"Dapper Bear",
			"Honey Bee",
			"Mother Bear",
			"Onett",
			"Panda Bear",
			"Polar Bear",
			"Riley Bee",
			"Science Bear",
			"Spirit Bear",
		}, nil, { Multiple = true }),
	}, { Enabled = true }),

	UI.Folder("任务设置", {
		UI.Dropdown("最佳蓝色田地", "quest_best_blue_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = Field.ListBlue,
		}),
		UI.Dropdown("最佳红色田地", "quest_best_red_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = Field.ListRed,
		}),
		UI.Dropdown("最佳白色田地", "quest_best_white_field", nil, "Auto", {
			Field = true,
			Start = "Auto",
			Width = 250,
			Values = Field.ListWhite,
		}),

		UI.Dropdown("粘液方式", "quest_goo_method", {
			"Passive",
			"Gumdrops",
		}, "Gumdrops"),

		UI.Switch("完成圣诞任务", "quest_xmas", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("圣诞任务优先", "quest_xmas_prio", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("优先选择有增益的任务田地", "quest_boosted_fields", false),
		UI.Switch("采集花粉", "quest_pollen", true),
		UI.Switch("采集粘液", "quest_goo", true),
		UI.Switch("击败怪物", "quest_mobs", true),
		UI.Switch("完成蚂蚁挑战相关任务", "quest_ants", false, { Tooltip = "使用“战斗 > 蚂蚁挑战”中的设置" }),
		UI.Switch("采集愤怒代币", "quest_rage_tokens", true),
		UI.Switch("击败砰砰蘑菇", "quest_puffs", true),

		UI.Switch("采集花瓣", "quest_petals", false),
		UI.Switch("在花簇附近采集", "quest_near_blooms", false, { Indent = true, ShowIf = { Id = "quest_petals" } }),

		UI.Switch("收集复制代币", "quest_duped_tokens", false),
		UI.Switch("向风之神殿捐赠", "quest_windshrine", false),
		UI.Switch("完成记忆配对", "quest_memory_match", true, { Tooltip = "按任务使用可用的配对机，可能消耗门票或蜂蜜" }),
		UI.Switch("分享果冻豆", "quest_share_beans", false),
		UI.Switch("制作物品", "quest_craft", false),
		UI.Switch("使用物品", "quest_items", false),
		UI.Switch("使用玩具", "quest_toys", false),
		UI.Switch("使用工具", "quest_tools", false),

		UI.Switch("放置种植器", "quest_planters", false),
		UI.Dropdown("允许的种植器", "quest_allowed_planters", QuestPlanters, nil, {
			ShowIf = { Id = "quest_planters" },
			Planter = true,
			Multiple = true,
			Width = 250,
		}),
		UI.Switch("不收获冒烟的种植器", "quest_planters_ignore_smoking", false, {
			ShowIf = { Id = "quest_planters" },
		}),

		UI.Switch("熊任务优先", "quest_bear_priority", false),
		UI.Button("配置熊优先级", "quest_bear_priority_open"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("主线任务开关", {
		UI.Switch("自动完成蜜蜂熊任务", "quest_beebear", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("自动完成软糖熊任务", "quest_gummybear", false, { ShowIf = { Id = IsBeesmas } }),
		--todo pathfinding stick bug
		--UI.Switch("自动挑战竹节虫", "quest_stickbug", false, { ShowIf = { Id = IsBeesmas } }),
		UI.Switch("自动完成黑熊任务", "quest_blackbear", false),
		UI.Switch("自动完成熊妈妈任务", "quest_motherbear", false),
		UI.Switch("自动完成熊猫任务", "quest_pandabear", false),
		UI.Switch("自动完成科学熊任务", "quest_sciencebear", false),
		UI.Switch("自动完成绅士熊任务", "quest_dapperbear", false),
		UI.Switch("自动完成奥内特任务", "quest_onett", false),
		UI.Switch("自动完成灵魂熊任务", "quest_spiritbear", false),
	}),

	UI.Folder("可重复任务开关", {
		UI.Switch("自动完成黑熊任务", "quest_blackbear2", false),
		UI.Switch("自动完成棕熊任务", "quest_brownbear", false),
		UI.Switch("自动完成巴克蜂任务", "quest_buckobee", false),
		UI.Switch("自动完成莱利蜂任务", "quest_rileybee", false),
		UI.Switch("自动完成蜂蜜蜂任务", "quest_honeybee", false),
		UI.Switch("自动完成北极熊任务", "quest_polarbear", false),
	}),

	UI.Folder("喂食设置", {
		UI.Switch("喂食蜜蜂", "quest_feed_bees", false),
		UI.Switch("升级蜜蜂", "quest_level_bees", false),
		UI.Switch("购买零食用于升级", "quest_treats", false),
		UI.Switch("使用皇家果冻", "quest_rj", false),

		UI.Dropdown("禁止使用皇家果冻的蜜蜂", "quest_rj_bee_bl", {
			"BasicBee",
			"BomberBee",
			"BraveBee",
			"BumbleBee",
			"CoolBee",
			"HastyBee",
			"LookerBee",
			"RadBee",
			"RascalBee",
			"StubbornBee",
		}, nil, { Multiple = true, Tooltip = "勾选的蜜蜂受保护，不会被任务使用皇家果冻替换。" }),
	}, { Right = true }),
})
