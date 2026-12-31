const CreateSettings = require("@s/ui_modals/settings")
const CreateOrder = require("@s/ui_modals/order")

return {
	--no ui schema
	Changelogs = require("@s/ui_modals/changelogs"),

	DupedTokens = require("@s/ui_modals/duped_tokens"),
	PriorityTokens = require("@s/ui_modals/priority_tokens"),
	FarmPriorities = CreateOrder("采集优先级", "farm_priorities", require("@s/utils/farm_priorities")),
	BearPriorities = CreateOrder("任务角色优先级", "quest_bear_order", require("@s/utils/bear_priorities")),

	Hive = require("@s/ui_modals/hive"),
	RBC = require("@s/ui_modals/rbc"),
	Shop = require("@s/ui_modals/shop"),
	Materials = require("@s/ui_modals/materials"),
	MemoryMatch = require("@s/ui_modals/memory_match"),
	Stickers = require("@s/ui_modals/stickers"),

	Beequips = CreateSettings(
		require("@s/ui_modals/schema/beequips"),
		"将永久删除仓库和收件箱内选定的、星级不超过设定值的蜜蜂装备。"
	),
	Blooms = CreateSettings(require("@s/ui_modals/schema/blooms")),
	Lobs = CreateSettings(require("@s/ui_modals/schema/lobs")),
	Petals = CreateSettings(require("@s/ui_modals/schema/petals")),
	Smiley = CreateSettings(
		require("@s/ui_modals/schema/smiley"),
		"笑脸剩余不足 6 秒时会直接收集"
	),

	Amulets = require("@s/ui_modals/amulets"),
	PlanterRewards = require("@s/ui_modals/planter_rewards"),
	Schemas = {
		require("@s/ui_modals/schema/amulets"),
		require("@s/ui_modals/schema/planter_rewards"),
		require("@s/ui_modals/schema/bear_priorities"),
		require("@s/ui_modals/schema/beequips"),
		require("@s/ui_modals/schema/blooms"),
		require("@s/ui_modals/schema/duped_tokens"),
		require("@s/ui_modals/schema/farm_priorities"),
		require("@s/ui_modals/schema/hive"),
		require("@s/ui_modals/schema/lobs"),
		require("@s/ui_modals/schema/materials"),
		require("@s/ui_modals/schema/stickers_stacker"),
		require("@s/ui_modals/schema/stickers_discard"),
		require("@s/ui_modals/schema/smiley"),
		require("@s/ui_modals/schema/petals"),
		require("@s/ui_modals/schema/priority_tokens"),
		require("@s/ui_modals/schema/memory_match"),
	},
}
