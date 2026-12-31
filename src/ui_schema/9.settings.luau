const UI = require("@s/ui_schema/builder")
const Utils = require("@s/library/utils")

return UI.Tab("设置", Utils.SettingsIcon, {
	UI.Folder("移动", {
		UI.Switch("使用红色大炮", "cannon", false),
		UI.Switch("使用跳跃捷径", "jump_shortcuts", false),
		UI.Switch("使用滑翔翼", "glider", false),
	}, { Enabled = true }),

	UI.Folder("设置", {
		UI.Switch("匿名模式", "anonymous", false, {
			Tooltip = "在蜂巢和警报中隐藏名称（仅客户端）",
		}),
		UI.Switch("停滞恢复", "stuck_recovery", false, {
			Tooltip = "连续几分钟无收益时，先跳过当前任务，仍无收益则重置角色。",
		}),
		UI.Switch("启用 WebSocket", "enable_websocket", true, {
			Confirm = "关闭后将停用图表，跟随其他 Atlas 玩家时也不会实时更新田地。",
			ConfirmOn = "Disable",
		}),
		UI.Button("打开更新日志", "changelogs_open", { Local = true }),
	}, { Enabled_D = true }),

	UI.Folder("自动重新加入", {
		UI.Switch("自动重新加入", "auto_rejoin", false),
		UI.TextBox("重连后加载的脚本地址", "rejoin_url", nil, {
			Local = true, Tooltip = "留空使用鱼缸。只填写你信任的 HTTPS 地址，仅保存在本设备。",
		}),
		UI.Switch("无法重连时加入公共服务器", "auto_rejoin_public_fallback", true, {
			Tooltip = "私人服务器不可用或无法重新加入原服务器时，加入公共服务器。",
		}),
		UI.TextBox("私人服务器链接", "private_server_link", "", { Local = true }),
		UI.Button("加入私人服务器", "private_server_join"),
	}, { Enabled_D = true }),

	UI.Folder("游戏翻译", {
		UI.Switch("翻译游戏英文", "bss_translate", true, { Tooltip = "优先使用词库和游戏自带的简体中文翻译，保留游戏原文。" }),
		UI.Switch("在线补译（MyMemory）", "bss_translate_online", true, { ShowIf = { Id = "bss_translate" }, Tooltip = "仅将未命中的可见游戏文案发送给 MyMemory，排除聊天与可编辑的输入框。" }),
		UI.Label("等待游戏界面", "bss_translate_status"),
	}, { Enabled_D = true }),
	UI.Folder("用户界面", {
		UI.Switch("滑块文本框", "slider_text_boxes", false),
		UI.Switch("移动端切换按钮", "mobile_toggle", false),
		UI.Switch("启动时最小化", "start_minimized", false, { Indent = true, ShowIf = { Id = "mobile_toggle" } }),

		UI.TextBox("窗口标题", "window_title", ""),
		UI.TextBox("窗口背景（图片 ID 或 #色值）", "window_background", ""),
		UI.TextBox("窗口缩放（0.5 至 2）", "window_scale", 1, { Number = true }),
		UI.ColorPicker("配置颜色", "color", `#{Utils.OriginalColor:ToHex()}`),
	}, { Enabled_D = true }),

	UI.Folder("防卡顿", {
		UI.Switch("隐藏代币", "hide_tokens", false),
		UI.Switch("仅隐藏蜂蜜代币", "hide_honey_tokens", false, {
			Indent = true,
			ShowIf = { Id = "hide_tokens" },
		}),

		UI.Switch("隐藏特效", "hide_particles", false),
		UI.Dropdown("隐藏的特效", "hide_particles_bl", {
			"Precise Targets",
			"Flames",
			"Combo Coconuts",
			"Coconuts",
			"Lobs",
			"Bubbles",
			"Showers",
			"Star Saw",
			"Petals",
			"Triangulate",
		}, nil, { Multiple = true, Blacklist = true, Width = 250 }),

		UI.Switch("隐藏复制代币", "hide_duped_tokens", false),
		UI.Switch("隐藏花簇", "hide_blooms", false),
		UI.Switch("隐藏印记", "hide_marks", false),
		UI.Switch("销毁蜜蜂", "hide_bees", false),
		UI.Switch("销毁花朵", "hide_flowers", false),
		UI.Switch("销毁气球", "hide_balloons", false),
		UI.Switch("销毁贴图", "hide_textures", false, {
			Confirm = "关闭并重新加入可恢复纹理。请在 4 秒内再次点击确认。",
			ConfirmOn = "Enable",
		}),
		UI.Switch("销毁装饰物", "hide_decorations", false, {
			Confirm = "关闭并重新加入可恢复装饰。请在 4 秒内再次点击确认。",
			ConfirmOn = "Enable",
		}),
		UI.Switch("隐藏其他玩家", "hide_other_players", false),
		UI.Switch("隐藏游戏 UI", "hide_bss_ui", false),
		UI.Switch("防卡顿", "hide_main", false),
	}, { Right = true, Enabled_D = true }),
})
