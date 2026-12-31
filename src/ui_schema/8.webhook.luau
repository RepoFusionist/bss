const UI = require("@s/ui_schema/builder")

return UI.Tab("Webhook 通知", "rbxassetid://10723426722", {
	UI.Folder("Webhook 通知", {
		UI.Label("定时发送玩家、运行时间、蜂蜜和花粉数据。"),
		UI.Switch("启用 Webhook", "webhook", false),
		UI.TextBox("Webhook 地址", "webhook_url", "", { Local = true }), --todo add guide with images on how to get webhook url
		UI.Slider("Webhook 间隔（分钟）", "webhook_interval", 1, 60, 5),
		UI.Button("发送测试", "webhook_test"),
	}, { Enabled = true }),

	UI.Folder("Webhook 设置", {
		UI.Label("支持气球、花蜜和已完成的任务。"),
		UI.Switch("发送气球花粉", "webhook_balloon", true),
		UI.Switch("发送花蜜", "webhook_nectars", true),
		UI.Switch("发送种植器", "webhook_planters", true),
		UI.Switch("发送物品", "webhook_items", true),
		UI.Switch("发送控制台", "webhook_console", false),
		UI.Switch("发送任务完成", "webhook_quest_done", false),
		UI.Switch("发送贴纸", "webhook_stickers", false),
		UI.Switch("发送蜜蜂装备", "webhook_beequips", false),
		UI.Switch("发送数字蜜蜂驱动器", "webhook_drives", true),
		UI.Switch("发送绅士熊商店信息", "webhook_dappershop", true),
		UI.Switch("发送断开连接通知", "webhook_disconnect", false),
		UI.TextBox("断开连接 Ping ID", "webhook_disconnect_id", ""),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("图表设置", {
		UI.Switch("已启用", "webhook_graph", false),
		UI.TextBox("Webhook 地址", "webhook_graph_url", "", { Local = true }),
		UI.Button("发送测试（图表）", "webhook_graph_test"),
	}),

	UI.Folder("仪表盘", {
		UI.Switch("启用仪表盘", "dashboard", false),
		UI.TextBox("API 密钥", "dashboard_key", "", { Local = true }),
		UI.Button("复制链接", "dashboard_copy"),
	}, { Local = true }),
})
