const UI = require("@s/ui_schema/builder")
const Field = require("@s/movement/field")
const Nectars = require("@s/utils/constants/planters/nectars")
const BlenderItems = require("@s/utils/constants/blender_items")
const IsBeesmas = require("@s/remotes").IsBeesmas
const HiveSelect = require("@s/features/hive_select")

return UI.Tab("玩具", "rbxassetid://10747361919", {
	UI.NavBar("玩具", {
		UI.Folder("玩具", {
			UI.Switch("自动使用玩具", "toys_enabled", false),
			UI.Switch("自动蜂蜜风暴", "honeystorm", false),
			UI.Switch("自动财富时钟", "wealth_clock", false),
			UI.Switch("自动幼苗召唤器", "sprout_summoner", false),
			UI.Switch("自动流星雨", "meteor", false, { Cannon = true, Glider = true }),
		}, { Enabled = true }),

		UI.Folder("发放机", {
			UI.Switch("自动蓝莓发放器", "dispenser_blueberry", false, { Group = true }),
			UI.Switch("自动蜂蜜发放器", "dispenser_honey", false, { Group = true }),
			UI.Switch("自动草莓发放器", "dispenser_strawberry", false, { Group = true }),
			UI.Switch("自动零食发放器", "dispenser_treat", false, { Group = true }),
			UI.Switch("自动椰子发放器", "dispenser_coconut", false),
			UI.Switch("自动蚂蚁通行证发放器", "dispenser_antpass", false),
			UI.Switch("自动 Robo 通行证发放器", "dispenser_robopass", false),
			UI.Switch("自动蜂王浆发放器", "dispenser_royaljelly", false, { Cannon = true, Glider = true }),
			UI.Switch("自动胶水发放器", "dispenser_glue", false),
		}, { Right = true, Enabled_D = true }),

		UI.Folder("圣诞活动", {
			UI.Switch("自动圣诞盛宴", "beesmas_feast", false, { ShowIf = { Id = IsBeesmas } }),
			UI.Switch("自动蜡烛", "candles", false),
			UI.Switch("自动姜饼屋", "gingerbread_house", false),
			UI.Switch("自动使用奥内特瓶盖画", "onett_lid_art", false),
			UI.Switch("自动茶炊", "samovar", false),
			UI.Switch("自动袜子", "stockings", false),
			UI.Switch("自动造雪机", "snow_machine", false),
			UI.Button("检查姜饼屋", "check_gingerbread_house"),
		}, { Right = true }),

		UI.Folder("记忆配对", {
			UI.Switch("自动翻牌", "memorymatch_autoplay", true, { Tooltip = "关闭后手动选牌。点击卡牌可随时接管本局。" }),
		UI.Switch("自动记忆配对", "memorymatch_basic", false),
			UI.Switch("自动超级记忆配对", "memorymatch_mega", false),
			UI.Switch("自动夜间记忆配对", "memorymatch_night", false),
			UI.Switch("自动极限记忆配对", "memorymatch_extreme", false),
			UI.Switch("自动冬季记忆配对", "memorymatch_winter", false, { ShowIf = { Id = IsBeesmas } }),
			UI.Button("配置物品黑名单", "memorymatch_bl_open"),
			UI.Switch("优先配对稀有物品", "memorymatch_rare_hunt", false),
			UI.Button("设置稀有物品优先级", "memorymatch_rare_open", {
				ShowIf = { Id = "memorymatch_rare_hunt" },
			}),
		}),

		UI.Folder("软糖信标", {
			UI.Switch("自动软糖信标", "gummy_beacon", false),
			UI.Switch("自动激活", "gummy_beacon_activate", false),
			UI.Dropdown("允许的田地", "gummy_beacon_fields_bl", nil, {}, {
				Field = true,
				Multiple = true,
				Blacklist = true,
				Values = Field.List,
			}),
		}, { Right = true }),
	}),
	UI.NavBar("田地增益", {
		UI.Folder("增益器", {
			UI.Switch("自动使用增益道具", "boosters_enabled", false),
			UI.Switch(
				"需要田地增益道具",
				"boosters_required",
				false,
				{ Tooltip = "使用其他增益道具前需要先使用田地增益道具" }
			),
			UI.Dropdown(
				"允许的田地",
				"boosters_fields_bl",
				nil,
				{},
				{ Field = true, Multiple = true, Blacklist = true, Values = Field.List }
			),
			UI.Dropdown("允许的增益道具", "boosters_allowed", {
				"Field Booster",
				"Blue Field Booster",
				"Red Field Booster",
				"Loaded Dice",
				"Smooth Dice",
				"Field Dice",
				"Glitter",
			}, nil, { Multiple = true }),

			UI.Switch("采集有增益的田地", "boosters_farm", false, {
				Tooltip = "允许的田地增益层数高于当前田地时，切换到该田地采集。",
			}),
			UI.Switch("高层增益期间优先采集", "boosters_first", false, {
				Tooltip = "有至少 2 层增益时，暂停普通怪、种植器、玩具和任务，直到增益结束。",
			}),
			UI.Slider("采集所需最低田地增益", "boosters_min", 1, 5, 1),
			UI.Slider("目标田地增益", "boosters_wanted", 1, 5, 1),
			UI.Slider("增益剩余多少秒时可用骰子", "boosters_dice_time", 0, 120, 90),
		}, { Enabled = true }),

		UI.Folder("风之神殿", {
			UI.Switch("自动风之神殿", "windshrine", false),
			UI.Switch("采集风", "winds_farm", false),
			UI.Dropdown("允许的田地", "winds_fields_bl", nil, {}, {
				Field = true,
				Multiple = true,
				Blacklist = true,
				Values = Field.List,
			}),
			UI.TextBox("物品名称", "windshrine_item", "Gumdrops", { Width = 200 }),
			UI.TextBox("数量", "windshrine_amount", 1, { Width = 200, Number = true }),
			UI.Switch("自动捐赠云瓶", "vials_donate", false, {
				Tooltip = "捐出所有云瓶。若也开启了自动捐赠，云瓶不足时改为捐赠指定物品。",
			}),
			UI.Slider("最少捐赠数量", "vials_min", 1, 10, 5, {
				Indent = true,
				ShowIf = { Id = "vials_donate" },
			}),
			UI.Button("查看恩惠", "windshrine_check_favour"),
		}, { Right = true, Enabled_D = true }),
	}),
	UI.NavBar("物品", {
		UI.Folder("定时使用物品", {
			UI.Button("设置物品使用间隔", "item_intervals_open"),
		}, { Enabled = true }),

		UI.Folder("贴纸", {
			UI.Switch("自动贴纸堆叠器", "stacker", false),
			UI.Switch("无贴纸时使用票券", "stacker_tickets", true),
			UI.Button("配置贴纸（堆叠）", "sticker_stacker_open"),

			UI.Switch("自动丢弃贴纸", "stacker_discard", false, {
				Confirm = "永久丢弃在“配置贴纸（丢弃）”中已选但未放置的贴纸？",
			}),
			UI.Button("配置贴纸（丢弃）", "sticker_discard_open"),

			UI.Switch("自动贴纸打印机", "printer", false),
			UI.Dropdown("蛋的种类", "printer_eggs", {
				"Basic Egg",
				"Silver Egg",
				"Gold Egg",
				"Diamond Egg",
				"Mythic Egg",
				"Star Egg",
				"Gifted Silver Egg",
				"Gifted Gold Egg",
				"Gifted Diamond Egg",
				"Gifted Mythic Egg",
			}, nil, { Multiple = true }),
		}, { Enabled = true }),

		UI.Folder("绅士熊商店", {
			UI.Switch("自动购买蜜蜂装备（待实现）", "dapper", false),
			UI.Slider("允许的槽位", "dapper_slots", 1, 5, 5),
			UI.Button("查看装备库存与潜力", "bqs_buy_open"),

			UI.Switch("自动删除蜜蜂装备", "bq_del", false, {
				Confirm = "永久删除在“配置删除”中选定的蜜蜂装备？",
				ConfirmOn = "Enable",
				Tooltip = "只删除仓库和收件箱中的装备。保留已穿戴、装备盒内和收件箱中标记保留的装备。",
			}),
			UI.Button("配置删除", "bqs_del_open"),

			UI.Switch("显示真实潜力", "bq_real_pot", false),
			UI.Switch("显示蜡预测", "bq_wax_predictor", false),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("制作", {
		UI.Folder("材料", {
			UI.Switch("自动使用材料", "materials", false),
			UI.Button("配置材料使用间隔", "materials_open"),
		}, { Enabled = true }),

		UI.Folder("搅拌机", {
			UI.Switch("自动使用搅拌机", "blender", false, {
				Tooltip = "需要解锁徽章公会",
			}),
			UI.Dropdown("待制作物品", "blender_items", BlenderItems, nil, { Multiple = true }),
			UI.Switch("制作缺少的材料", "blender_ingredients", false, {
				Tooltip = "先制作目标物品缺少的原料",
			}),
			UI.TextBox("目标库存数量", "blender_target", 10, { Width = 200, Number = true }),
			UI.Slider("每单数量上限", "blender_max", 1, 100, 10),
		}, { Enabled_D = true }),

		UI.Folder("花蜜浓缩器", {
			UI.Switch("自动花蜜冷凝器", "condenser", false),
			UI.Dropdown("花蜜类型", "condenser_nectars", Nectars, nil, { Multiple = true }),
			UI.Slider("保留花蜜时长（小时）", "condenser_keep", 0, 12, 8),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("蜂巢", {
		UI.Folder("蜂王浆", {
			UI.Label("重抽选中的蜜蜂，直到全部变为目标蜜蜂。"),

			UI.Switch("自动使用蜂王浆", "hive_rj", false, {
				ConfirmOn = "Enable",
				Confirm = function()
					return HiveSelect.Confirm("jelly")
				end,
			}),
			UI.Button("选择蜜蜂", "hive_rj_slots_open"),
			UI.Label("尚未选择", "hive_rj_slots_text"),
			UI.Dropdown("目标蜜蜂", "hive_rj_bee", {
				"Basic",
				"Bomber",
				"Brave",
				"Bumble",
				"Cool",
				"Hasty",
				"Looker",
				"Rad",
				"Rascal",
				"Stubborn",
				"Bubble",
				"Bucko",
				"Commander",
				"Demo",
				"Exhausted",
				"Fire",
				"Frosty",
				"Honey",
				"Rage",
				"Riley",
				"Shocked",
				"Baby",
				"Carpenter",
				"Demon",
				"Diamond",
				"Lion",
				"Music",
				"Ninja",
				"Shy",
				"Buoyant",
				"Fuzzy",
				"Precise",
				"Spicy",
				"Tadpole",
				"Vector",
			}, "Diamond"),
			UI.Switch("必须为天赋蜜蜂", "hive_rj_gifted", true),
			UI.Switch("允许替换天赋蜜蜂", "hive_rj_replace_gifted", false),
			UI.Switch("允许替换神话蜜蜂", "hive_rj_mythic", false),
			UI.Slider("蜂王浆上限（千份）", "hive_rj_limit", 1, 500, 10),
		}, { Enabled_D = true }),

		UI.Folder("变异", {
			UI.Label("喂食浆果，直到每只蜜蜂都获得目标变异。"),

			UI.Switch("自动变异", "hive_mutations", false, {
				ConfirmOn = "Enable",
				Confirm = function()
					return HiveSelect.Confirm("mutations")
				end,
			}),
			UI.Button("选择蜜蜂", "hive_mutations_slots_open"),
			UI.Label("尚未选择", "hive_mutations_slots_text"),
			UI.Dropdown("目标变异", "hive_mutation_types", {
				"Convert Amount x",
				"Convert Amount +",
				"Gather Amount x",
				"Gather Amount +",
				"Attack x",
				"Attack +",
				"Energy",
				"Instant Conversion",
				"Movespeed",
				"Critical Chance",
				"Ability Rate",
			}, nil, { Multiple = true }),
			UI.Switch("使用霓虹莓", "hive_neonberry", true, {
				Tooltip = "辐射状态下变异概率提高至 10 倍。一颗霓虹莓约持续 10 分钟。",
			}),
			UI.Slider("苦莓用量上限", "hive_berry_limit", 10, 5000, 500, { Step = 10 }),
		}, { Right = true, Enabled_D = true }),
	}),

	UI.NavBar("蜂巢", {
		UI.Folder("蜂巢升级", {
			UI.Switch("自动升级蜂巢", "hive_lvl_up", false, {
				Tooltip = "优先给等级最低的蜜蜂喂零食",
			}),
			UI.Switch("自动购买零食", "hive_buy_treats", false, {
				Tooltip = "花费蜂蜜购买升至目标等级所需的零食",
			}),
			UI.Slider("目标等级", "hive_target_lvl", 2, 25, 10),

			UI.Label("所需蜂蜜：0?", "hive_honey_needed"),
			UI.Button("刷新蜂蜜", "hive_refresh_honey"),
		}, { Enabled = true }),
	}),

	--[[ UI.Folder("成长", {
		UI.Label("说明文档和部分蜂巢功能仍在开发中"),
		UI.Label("默认采用蓝蜂路线"),

		UI.Switch("自动推进", "prog", false),
		UI.TextBox("导入路线", "prog_import", nil, { Clear = true, Width = 200 }),
		UI.Button("导出路线", "prog_export"),
		UI.Button("重置路线", "prog_reset"),
		UI.Space(10),

		UI.Label("下一蜂巢槽位：0?", "prog_next_slot"),
		UI.Label("下一物品：?", "prog_next_item"),
		UI.Label("需求：?", "prog_reqs"),
	}), ]]

	--todo pathfinding moon amulet
	--[[ UI.Folder("自动获取月亮护符", {
		UI.Switch("自动获取月亮护符", "moon_amulet", false, {
			Tooltip = "找到符合替换条件的护符后停止",
		}),
		UI.Button("设置月亮护符", "moon_amulet_open"),
	}, { Right = true }), ]]

	UI.Folder("自动获取星星护符", {
		UI.Switch(
			"自动星之护符",
			"star_amulet",
			false,
			{ Cannon = true, Tooltip = "找到符合替换条件的护符后停止" }
		),
		UI.Switch("抽取双被动", "star_amulet_double", false),
		UI.Button("配置护符（星之）", "star_amulet_open"),
		UI.Space(5),

		UI.Label("可用抽取次数：0?", "star_amulet_rolls"),
		UI.Button("刷新可用抽取次数", "star_amulet_refresh"),
	}, { Right = true }),

	--[[ UI.Folder("蜂巢", {
		UI.Button("选择位置（蜜蜂）", "hive_bee_open"),
		UI.Switch("自动获取天赋基础蜜蜂", "hive_gifted_basic", false, { Bee = true }),
		UI.Switch("购买基础蛋", "hive_buy_eggs", true),
		UI.Slider("购买数量（蛋）", "hive_eggs_amount", 5, 100, 10, { Step = 5 }),
		UI.Switch("购买蜂王浆", "hive_buy_rj", true),
		UI.Slider("购买数量（蜂王浆）", "hive_rj_amount", 10, 100, 100, { Step = 10 }),
		UI.Switch("一次性全部购买", "hive_buy_all", false),

		-- stylua: ignore
		UI.Label("一次购买超过游戏允许的数量（如多枚基础蛋）有被检测的风险。"),
		UI.Space(10),

		UI.Switch("自动使用蜂王浆", "hive_rj", false, { Bee = true }),
		UI.Switch("出现任意天赋蜜蜂即停止", "hive_rj_stop_gifted", false),
		UI.Dropdown("蜜蜂种类（蜂王浆）", "hive_rj_bee_types", nil, nil, { Multiple = true }),
		UI.Dropdown("按蜜蜂稀有度停止", "hive_rj_rarity", {
			"Any Common",
			"Any Rare",
			"Any Epic",
			"Any Legendary",
			"Any Mythic",
		}, nil, { Multiple = true }),
		UI.Space(10),

		UI.Switch("自动变异", "hive_mutations", false, { Bee = true }),
		UI.Switch("使用霓虹莓", "hive_neonberry", true),
		UI.Dropdown("喂食类型", "hive_feed_type", { "Bitterberry", "Royal Jelly" }, "Bitterberry"),
		UI.Slider("喂食数量", "hive_feed_amount", 1, 200, 50),
		UI.Dropdown("蜜蜂种类", "hive_mutations_bee_types", nil, nil, { Multiple = true }),
		UI.Button("配置变异", "hive_mutations_open"),
	}, { Right = true }), ]]
})
