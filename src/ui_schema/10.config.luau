const UI = require("@s/ui_schema/builder")
const State = require("@s/state")

const Autoload = require("@s/features/config/autoload")
const Utils = require("@s/features/config/files")

return UI.Tab("配置", "rbxassetid://10747372167", {
	UI.Folder("配置", {
		UI.Label("已加载配置：?", "config_loaded"),
		UI.Dropdown("选择配置", "config_select", nil, nil, { Values = Utils.ListConfigs }),
		UI.Button("加载配置", "config_load"),
		UI.Button("复制配置", "config_duplicate"),
		UI.Button("保存到配置", "config_save", {
			Confirm = function()
				return `再次点击即可保存到 {State.SelectedConfig}`
			end,
		}),
		UI.Button("删除配置", "config_delete", {
			Confirm = function()
				return `再次点击即可删除 {State.SelectedConfig}`
			end,
		}),
	}, { Enabled = true }),

	UI.Folder("创建与重命名", {
		UI.TextBox("创建新配置", "config_create", nil, { Clear = true }),
		UI.TextBox("重命名选中的配置", "config_rename", nil, { Clear = true }),
	}, { Enabled = true }),

	UI.Folder("自动加载", {
		UI.Label("将自动加载配置：?", "profile_current"),
		UI.Dropdown("选择档案", "profile_select", nil, nil, { Values = Autoload.GetMap }),
		UI.TextBox("添加档案（用户名）", "profile_add", nil, { Clear = true }),
		UI.Button("为档案设置配置", "profile_set"),
		UI.Button("删除档案", "profile_delete", {
			Confirm = function()
				return `再次点击即可删除 {State.SelectedProfile.Username}`
			end,
		}),
	}, { Right = true, Enabled_D = true }),

	UI.Folder("导入与导出", {
		UI.Label("以下内容不参与导入和导出"),
		UI.Label("Webhook 和控制面板的连接设置"),
		UI.Label("- 贴纸丢弃与蜜蜂装备丢弃设置"),
		UI.Button("导出配置到剪贴板", "config_export", { Local = true }),
		UI.Label("这将替换当前已加载的配置"),
		UI.TextBox("导入配置", "config_import", nil, { Clear = true }),
	}, { Right = true, Enabled_D = true }),
})
