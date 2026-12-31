const UI = require("@s/ui_schema/builder")
const IsBeesmas = require("@s/remotes").IsBeesmas

return UI.Tab("战斗", "rbxassetid://10734975692", {
	UI.Folder("战斗", {
		UI.Label("自动出战需要开启「采集 → 自动采集」"),
		--todo demon mask pathfinding
		--[[ UI.Switch("自动装备恶魔面具", "demon_mask", false, { Tooltip = "默认面具在转化设置中选择" }),
		UI.Dropdown("恶魔面具白名单", "demon_mask_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "demon_mask" } }), ]]

		UI.Switch("自动使用毒刺", "stingers", false),
		UI.Dropdown("毒刺白名单", "stingers_wl", {
			"Ant Challenge",
			"Coconut Crab",
			"Commando Chick",
			"King Beetle",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
			"Tunnel Bear",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "stingers" } }),

		UI.Switch("自动星锯", "starsaw", false),
		UI.Dropdown("星锯白名单", "starsaw_wl", {
			"Ant Challenge",
			"Commando Chick",
			"Mondo Chick",
			"Robo Party",
			"Snowbear",
			"Stick Bug",
			"Stump Snail",
		}, nil, { Multiple = true, Indent = true, ShowIf = { Id = "starsaw" } }),
	}, { Enabled = true }),

	UI.Folder("普通怪刷新", {
		UI.Label("出战：检查中", "mob_hunt_status"),
		UI.Label("瓢虫：读取中", "timer_mob_ladybug"),
		UI.Label("犀牛甲虫：读取中", "timer_mob_beetle"),
		UI.Label("蜘蛛：读取中", "timer_mob_spider"),
		UI.Label("螳螂：读取中", "timer_mob_mantis"),
		UI.Label("蝎子：读取中", "timer_mob_scorpion"),
		UI.Label("狼人：读取中", "timer_mob_werewolf"),
	}, { Right = true, Enabled_D = true }),
	UI.Folder("Boss 刷新计时", {
		UI.Label("突击小鸡：读取中", "timer_commando"),
		UI.Label("椰子蟹：读取中", "timer_crab"),
		UI.Label("隧道熊：读取中", "timer_tunnel"),
		UI.Label("甲虫王：读取中", "timer_beetle"),
		UI.Label("树桩蜗牛：读取中", "timer_snail"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("首领", {
		UI.Label("突击小鸡仅支持刷新计时"),
		UI.Switch("等待幼年之爱", "baby_love", false),
		UI.Switch("采集幼年之爱", "baby_love_farm", false, { Indent = true }),
		UI.Switch("自动击杀隧道熊", "tunnel_bear", false),
		UI.Switch("自动击杀甲虫王", "king_beetle", false),
		UI.Switch("自动甲虫王护符", "amulet_kb", false, {
			Tooltip = "有筛选条件时要求全部满足。未设置条件时优先比较转化率，转化率相同则比较属性总值。",
		}),
		UI.Switch("自动保留旧护符", "amulet_kb_old", false),
		UI.Button("配置甲虫王护符", "amulet_kb_open"),
	}),

	UI.Folder("怪物", {
		UI.Switch("自动躲避怪物", "avoid_mobs", true),
		UI.Switch("自动击杀蚜虫", "aphid", true),
		UI.Switch("自动击杀瓢虫", "ladybug", false),
		UI.Switch("自动击杀犀牛甲虫", "beetle", false),
		UI.Switch("自动击杀蜘蛛", "spider", false),
		UI.Switch("自动击杀螳螂", "mantis", false),
		UI.Switch("自动击杀蝎子", "scorpion", false),
		UI.Switch("自动击杀狼人", "werewolf", false),
	}),

	UI.Folder("凶恶蜜蜂", {
		UI.Switch("自动击杀凶恶蜜蜂", "vicious", false),
		UI.Switch("仅每日奖励", "vicious_daily", false, { Indent = true, Tooltip = "按本设备记录的击杀判断，每天北京时间 08:00 重置。" }),
		UI.Switch("仅天赋凶恶蜜蜂", "vicious_gifted", false, { Indent = true }),
		UI.Switch("若已天赋则忽略每日限制", "vicious_ignore", false, { Indent = true }),
		UI.Slider("最小等级", "vicious_min", 1, 12, 1),
		UI.Slider("最大等级", "vicious_max", 1, 12, 12),
	}),

	UI.Folder("风之蜜蜂", {
		UI.Label("此功能尚未完成"),
		UI.Switch("自动击杀风之蜜蜂", "windy", false),
		UI.Slider("最小等级", "windy_min", 1, 25, 1),
		UI.Slider("最大等级", "windy_max", 1, 25, 25),
		UI.Switch("停止采集降级战利品", "windy_degrade", false),
		UI.Slider("每日最大击杀数", "windy_max_kills", 1, 20, 5),
	}, { Right = true }),

	UI.Folder("椰子蟹", {
		UI.Label("需要至少 35 只蜜蜂"),
		UI.Switch("自动击杀椰子蟹", "crab", false),
		UI.Switch("自动使用油", "crab_oil", false),
	}),

	--todo pathfinding commando chick
	--[[ UI.Folder("突击小鸡", {
		UI.Switch("自动击杀突击小鸡（仅计时）", "commando", false),
		UI.Switch("缩入壳中时重生", "commando_shell", true),
		UI.Switch("协助小号", "commando_help", false),
		--todo alt whitelist
	}), ]]

	UI.Folder("Mondo 小鸡", {
		UI.Switch("自动击杀 Mondo 小鸡", "mondo", false),
		UI.Switch("收集 Mondo 小鸡战利品", "mondo_loot", false),
		UI.Slider("剩余几分钟时出战（从首次发现估算）", "mondo_time", 1, 15, 15),
		UI.Switch("准备击杀 Mondo 小鸡（待实现）", "mondo_prep", false),
		UI.Slider("刷新前时间（秒）", "mondo_prep_time", 1, 60, 20),
	}),

	UI.Folder("树桩蜗牛", {
		UI.Label("需要解锁树桩田"),
		UI.Switch("自动挑战树桩蜗牛", "snail", false),
		UI.Switch("自动贝壳护符", "amulet_snail", false),
		UI.Switch("自动保留旧护符", "amulet_snail_old", false),
		UI.Button("配置护符", "amulet_snail_open"),
	}, { Right = true }),

	UI.Folder("蚂蚁挑战", {
		UI.Switch("自动蚂蚁挑战", "ant", false, { Tooltip = "需要 20 只蜜蜂和一张蚂蚁通行证" }),
		UI.Switch("自动购买蚂蚁通行证", "ant_buy_pass", false, {
			Tooltip = "没有通行证时会消耗票券购买",
			Indent = true,
			ShowIf = { Id = "ant" },
		}),
		UI.Switch("自动蚂蚁护符", "amulet_ant", false),
		UI.Switch("自动保留旧护符", "amulet_ant_old", false),
		UI.Button("配置护符", "amulet_ant_open"),
	}, { Right = true }),

	UI.Folder("圣诞活动", {
		UI.Switch("自动雪熊", "snowbear", false, {
			Tooltip = "需要熊猫的蜜蜂节任务",
		}),
		UI.Switch("自动参加 Robo 派对", "roboparty", false),
		UI.Switch("自动开启 Robo 派对", "roboparty_spawn", false),
		UI.Dropdown("要击杀的怪物", "roboparty_mobs_bl", {
			"Party Cogmower",
			"Party Cogturret",
			"Party Mechsquito",
			"Party Mega Mechsquito",
		}, nil, { Multiple = true, Blacklist = true }),
	}, { Right = true, ShowIf = { Id = IsBeesmas } }),
})
