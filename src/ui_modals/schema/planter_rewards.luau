const UI = require("@s/ui_schema/builder")
const Rewards = require("@s/features/planter_rewards")

return UI.Tab("种植器奖励", "", {
	UI.Folder("奖励", {
		UI.Dropdown("其他奖励", "planters_rewards_selected", Rewards.Names, nil, { Multiple = true, Full = true }),
	}),
})
