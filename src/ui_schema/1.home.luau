const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Credits = require("@s/utils/constants/credits")

const credits: { Types.SchemaItem? } = {}
for _, text in Credits do
	table.insert(credits, UI.Label(text))
end
table.insert(credits, UI.Button("复制 Discord 链接", "discord_copy"))

return UI.Tab("主页", "rbxassetid://10723415903", {
	UI.Folder("主页", {
		UI.Label("运行时间：00:00:00", "uptime"),
		UI.Label("服务器运行时间：00:00:00", "server_uptime"),
		UI.Label("本次会话蜂蜜：0?", "session_honey"),
		UI.Label("每小时蜂蜜：0?", "honey_per_hour"),
		UI.Label("最近一小时蜂蜜：0?", "honey_last_hour"),
		UI.Button("重置统计", "reset_stats"),
	}, { Enabled = true }),

	UI.Folder("致谢", credits, { Right = true, Enabled_D = true }),
}, nil, { Local = true })
