const Priority = require("@s/features/token_priority")
const UI = require("@s/ui_schema/builder")
const Field = require("@s/movement/field")
const IsBeesmas = require("@s/remotes").IsBeesmas

const Services = require("@s/services")
const Players = Services.Players
const Player = Services.LocalPlayer

const function list_players(): { string }
	const names = {}
	for _, player in Players:GetPlayers() do
		if player ~= Player then
			table.insert(names, player.Name)
		end
	end
	return names
end

return UI.Tab("采集", "rbxassetid://10723407389", {
	UI.NavBar("功能", {
		UI.Folder("采集", {
			UI.Dropdown("田地", "field", nil, "Dandelion Field", {
				Field = true,
				Values = Field.List,
			}),
			UI.Switch("轮换采集田地", "multi_field", false),
			UI.Dropdown("田地 2", "field2", nil, "None", {
				Field = true,
				Start = "None",
				Values = Field.List,
				ShowIf = { Id = "multi_field" },
			}),
			UI.Dropdown("田地 3", "field3", nil, "None", {
				Field = true,
				Start = "None",
				Values = Field.List,
				ShowIf = { Id = "multi_field" },
			}),
			UI.Slider("田地轮换间隔（分钟）", "field_switch_interval", 1, 60, 10, {
				ShowIf = { Id = "multi_field" },
			}),
			UI.Switch("自动采集", "autofarm", false),
			UI.Slider("单次采集时限（分钟，0 为关闭）", "gather_time", 0, 60, 0),
		}, { Enabled = true }),

		UI.Folder("面向设置", {
			UI.Switch("潮汐涌动时面向气球", "face_balloons", false),
			UI.Switch("潮汐涌动时面向金色气球", "face_gballoons", false),

			UI.Switch("面向气泡", "face_bubbles", false),
			UI.Switch("面向金色气泡", "face_gbubbles", false),

			UI.Switch("面向花簇", "face_blooms", false),
			UI.Switch("面向中心", "face_center", false),

			UI.Switch("面向指定方向", "face_direction", false),
			UI.Dropdown("朝向", "face_direction_dir", { "North", "West", "South", "East" }, "North", {
				ShowIf = { Id = "face_direction" },
			}),

			UI.Switch("面向火焰", "face_fires", false),
			UI.Switch("刷新火焰", "face_refresh", false, { Indent = true }),
			UI.Dropdown("面向方式", "face_method", { "Shift Lock", "BodyGyro" }, "Shift Lock"),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("指引之星设置", {
			UI.Switch("在指引之星所在田地采集", "guiding", false),
			UI.Dropdown(
				"允许的田地",
				"guidingfieldsbl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true, Width = 250 }
			),
		}, { Enabled_D = true }),

		UI.Folder("跟随玩家", {
			UI.Label("以下两项同时为真时不会生效："), --todo remove label and use notification when enabling
			UI.Label("- 已开启“隐藏其他玩家”"),
			UI.Label("- WebSocket 已禁用"),

			UI.Dropdown("跟随玩家", "follow", nil, "None", { Start = "None", Values = list_players }),
			UI.Dropdown(
				"允许的田地",
				"follow_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Switch("仅放置洒水器", "follow_sprinkler_only", false),
		}),

		UI.Folder("徽章", {
			UI.Switch("刷徽章进度", "badges", false),
			UI.Dropdown(
				"允许的徽章",
				"badges_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown("优先级", "badges_prio", {
				"Highest Level",
				"Lowest Level",
				"Lowest Pollen Needed",
			}, "Lowest Pollen Needed"),
			UI.Switch("自动领取徽章", "badges_claim", false),
		}),
	}),
	UI.NavBar("代币", {
		UI.Folder("代币", {
			UI.Switch("采集数字笑脸", "smiley", true, { Settings = "smiley_open" }),
			UI.Switch("采集数字复制代币", "duped_tokens", false, { Settings = "duped_tokens_open" }),

			UI.Switch("采集蜂蜜代币", "honey_tokens", false),
			UI.Switch("忽略蜂蜜代币", "ignore_honey_tokens", false, { Tooltip = "覆盖采集和拾取掉落时的蜂蜜代币设置" }),
			UI.Dropdown("采集优先类别", "priority", Priority.Options, nil, { Multiple = true, Width = 250 }),
			UI.Dropdown("拾取掉落优先类别", "priority_loot", Priority.Options, nil, { Multiple = true, Width = 250 }),
			UI.Button("配置代币优先级", "priority_tokens_open"),
		}, { Enabled = true }),

		UI.Folder("采集设置", {
			UI.Button("采集优先级", "farm_priorities_open"),
			UI.Switch("自动触发软糖之星", "gummy_star", true),

			UI.Switch("采集花簇", "blooms", false, { Settings = "blooms_open" }),
			UI.Switch("采集花瓣", "petals", true, { Settings = "petals_open" }),
			UI.Switch("接住抛射物", "lobs", true, { Settings = "lobs_open" }),

			UI.Switch("收集绒毛炸弹", "fuzz_bombs", false),
			UI.Switch("采集树叶", "leaves", false),
			UI.Switch("采集闪光点", "sparkles", false),
			UI.Switch("追踪萤火虫", "fireflies", false, { Tooltip = "夜间前往萤火虫落下的田地" }),
			UI.Switch("采集印记", "marks", false),

			UI.Switch("在云朵下采集", "clouds", true),
			UI.Switch("在气球下采集", "balloons", false),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("红色", {
			UI.Switch("自动触发灼热之星（0 = 不限制）", "scorching", true),
			UI.Slider("最大灼热分数", "scorching_score", 0, 250, 250, {
				Indent = true,
				ShowIf = { Id = "scorching" },
			}),

			UI.Switch("自动对齐 X 火焰（≥ 18 时）", "xflame", false),
			UI.Slider("对齐所需最少灼热代币", "xflame_tokens", 0, 29, 25, {
				Indent = true,
				ShowIf = { Id = "xflame" },
			}),

			UI.Switch("采集火焰", "flames", false),
			UI.Switch("采集精准目标", "precise", true),

			UI.Switch("采集精准印记", "precise_mark", true, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
			UI.Switch("用精准准星维持专注", "precise_focus", false, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
			UI.Switch("用精准准星维持红色增益", "precise_red_boost", false, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
			UI.Switch("站在印记处叠灼热增益代币", "precise_mark_stand", false, {
				Indent = true,
				ShowIf = { Id = "precise" },
			}),
		}, { Enabled_D = true }),

		UI.Folder("蓝色", {
			UI.Switch("自动触发流行之星", "pop_star", true),
			UI.Switch("采集气泡", "bubbles", false),
			UI.Switch("优先收集金色气泡", "bubbles_gold", false, { Indent = true }),
		}, { Enabled_D = true }),

		UI.Folder("椰子与星雨", {
			UI.Switch("接住连击椰子", "combo", true),
			UI.Switch("更换田地（备用）", "combo_field", false, { Indent = true }),
			UI.Slider("最大连击数量", "combo_amount", 1, 100, 100),
			UI.Label("设为 100 以始终采集"),

			UI.Switch("接住椰子", "coconuts", true),
			UI.Switch("接住落星", "showers", true),
			UI.Switch("收集陨石", "meteors", true),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("转化", {
		UI.Folder("转化设置", {
			UI.Switch("转化蜂蜜", "convert_honey", true),
			UI.Slider("开始转化的背包占用率（%）", "convert_honey_at", 1, 100, 100, {
				Indent = true,
				ShowIf = { Id = "convert_honey" },
			}),

			UI.Switch("转化前等待", "convert_wait", false),
			UI.Slider("等待时间（秒）", "convert_wait_time", 1, 60, 15, {
				Indent = true,
				ShowIf = { Id = "convert_wait" },
			}),

			UI.Switch("站在精准准星处", "convert_precise_stand", true),
			UI.Slider("进入精准准星的背包占用率（%）", "convert_precise_stand_at", 1, 100, 75, {
				Indent = true,
				ShowIf = { Id = "convert_precise_stand" },
			}),

			UI.Switch("灼热之星期间站进精准准星", "convert_precise_scorching", false),
			UI.Slider("进入精准准星的背包占用率（%）", "convert_precise_scorching_at", 1, 100, 75, {
				Indent = true,
				ShowIf = { Id = "convert_precise_scorching" },
			}),

			UI.Switch("站进椰子落点进行转化", "convert_coconut_stand", false),
			UI.Slider("进入椰子落点的背包占用率（%）", "convert_coconut_stand_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			UI.Switch("使用椰子", "convert_coconut_use", false, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),
			UI.Slider("使用椰子的背包占用率（%）", "convert_coconut_use_at", 1, 100, 85, {
				Indent = true,
				ShowIf = { Id = "convert_coconut_stand" },
			}),

			UI.Switch("立即转化", "convert_instant", false),
			UI.Dropdown("立即转化类型", "convert_allowed_instants", {
				"Honey Wreath",
				"Micro Converter",
				"Ticket Converters",
				"Whirligig",
			}, nil, { Multiple = true, Width = 250, Indent = true, ShowIf = { Id = "convert_instant" } }),

			UI.Switch("收集节日祝福", "convert_festive_gift", false),
			UI.Switch("仅在田地内转化", "convert_field", false),
			UI.Switch("田地增益结束后转化", "convert_after_boost", false),
			UI.Switch("转化时重置", "convert_reset", false),
		}, { Enabled = true }),

		UI.Folder("气球设置", {
			UI.Switch("转化蜂巢气球", "convert_balloon", false),
			UI.Slider("转化气球时机（祝福剩余分钟）", "convert_balloon_at", 5, 55, 30),
			UI.Switch("使用酶转化气球", "convert_enzymes", false),

			UI.Switch("背包满时转化气球", "convert_balloon_bag", false),
			UI.Switch("需要最大气泡膨胀", "convert_balloon_bloat", false, {
				Indent = true,
				ShowIf = { Id = "convert_balloon_bag" },
			}),

			UI.Switch("气球转化自动戴蜂蜜面具", "convert_honey_mask", false),
			UI.Switch("蜂蜜花环转化自动戴蜂蜜面具", "convert_honey_mask_wreath", false, {
				Tooltip = "需开启即时转化并选中蜂蜜花环",
				ShowIf = { Id = IsBeesmas },
			}),

			--todo move this to settings after adding back demon mask, and add default as none with warning when enabling any auto mask
			--also move honey wreath mask to beesmas settings
			UI.Dropdown("默认面具", "convert_default_mask", {
				"Demon Mask",
				"Diamond Mask",
				"Gummy Mask",
				"Bubble Mask",
				"Fire Mask",
			}, "Diamond Mask", { Width = 250 }),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("圣诞活动设置", {
			UI.Switch("转化时维持清凉微风", "convert_cool_breeze", false),
			UI.Switch("仅转化气球", "convert_cool_breeze_balloon", false, {
				Tooltip = "设为 0 时对所有气球生效",
				Indent = true,
				ShowIf = { Id = "convert_cool_breeze" },
			}),
			UI.Slider("最低气球祝福层数", "convert_cool_breeze_blessing_min", 0, 100, 0, {
				Indent = true,
				ShowIf = { Id = "convert_cool_breeze,convert_cool_breeze_balloon" },
			}),
			UI.Switch("使用雪花转化", "convert_snowflake", false),
			UI.Slider("使用雪花的背包占用率（%）", "convert_snowflake_at", 1, 100, 95, {
				Indent = true,
				ShowIf = { Id = "convert_snowflake" },
			}),
		}, { Right = true, Enabled_D = true, ShowIf = { Id = IsBeesmas } }),
	}),

	UI.NavBar("幼苗与砰砰蘑菇", {
		UI.Folder("幼苗设置", {
			UI.Switch("采集幼苗", "sprouts_enabled", false),
			UI.Dropdown(
				"允许的田地",
				"sprouts_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown("幼苗稀有度", "sprouts_rarity_bl", {
				"Basic",
				"Rare",
				"Moon",
				"Gummy",
				"Epic+",
			}, nil, { Multiple = true, Blacklist = true }),

			UI.Switch("自动种植幼苗", "sprouts_plant", false),
			UI.Switch("仅白天", "sprouts_plant_day", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.Switch("仅夜晚", "sprouts_plant_night", false, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.Switch("收集代币", "sprouts_collect", true, { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
			UI.TextBox("种植数量", "sprouts_amount", nil, {
				Number = true,
				Clear = true,
				Width = 178,
				Indent = true,
				ShowIf = { Id = "sprouts_plant" },
			}),
			UI.Label("剩余数量：0?", "sprouts_left", { Indent = true, ShowIf = { Id = "sprouts_plant" } }),
		}, { Enabled = true }),

		UI.Folder("砰砰蘑菇", {
			UI.Switch("击败砰砰蘑菇", "puffs_enabled", false),
			UI.Switch("高等级优先", "puffs_high_lvl_priority", false),
			UI.Switch("维持 100 层祝福", "puffs_maintain", false),
			UI.Slider("最小等级", "puffs_min_lvl", 1, 30, 1),
			UI.Slider("最大等级", "puffs_max_lvl", 1, 30, 15),
			UI.Slider("最短时间（秒）", "puffs_min_time", 1, 60, 30),

			UI.Dropdown("最低稀有度", "puffs_min_rarity", {
				"Common",
				"Rare",
				"Epic",
			}, "Common"),

			UI.Dropdown(
				"允许的田地",
				"puffs_fields_bl",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true, Blacklist = true }
			),
			UI.Dropdown(
				"优先田地",
				"puffs_priority_fields",
				Field.AllFields,
				nil,
				{ Field = true, Multiple = true }
			),
		}, { Right = true, Enabled_D = true }),
	}),
})
