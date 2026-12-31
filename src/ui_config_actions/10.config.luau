const State = require("@s/state")
const Config = require("@s/core/config")
const GetUpdateEvent = Config.GetUpdateEvent
const OnChange = Config.OnChange

const Autoload = require("@s/features/config/autoload")
const Utils = require("@s/features/config/files")

const function update_config_labels()
	Config.Set("config_select", State.SelectedConfig, true)
	Config.Set("profile_select", State.SelectedProfile.Username, true)

	const loaded = GetUpdateEvent("config_loaded")
	const profile_current = GetUpdateEvent("profile_current")

	if loaded and profile_current then
		loaded(`已加载配置　{State.ActiveConfig}`)
		profile_current(`自动加载配置　{State.SelectedProfile.Autoload}`)
	end
end

type Options = {
	SkipRefresh: boolean?,
	Message: (string | (() -> string))?,
	CloseDropdown: ("config_select" | "profile_select")?,
}

const function handle_action_result(title: string, ok: boolean, err: string?, options: Options?)
	const notify = assert(State.Notify)
	if not ok then
		notify("错误", err or "配置操作失败", { Type = "error" })
		return
	end

	if options then
		const dropdown_id = options.CloseDropdown
		if dropdown_id then
			const event = Config.Events[dropdown_id]
			const close = if event then event.DropdownClose else nil

			if close then
				close()
			end
		end

		const message = options.Message
		if message then
			notify(title, if type(message) == "string" then message else message(), {
				Type = "success",
			})
		end
	end

	if not (options and options.SkipRefresh) then
		update_config_labels()
	end
end

const function register_action(id: string, title: string, action: () -> (boolean, string?), options: Options?)
	OnChange(id, function()
		const ok, err = action()
		handle_action_result(title, ok, err, options)
	end)
end

const function register_input_action(
	id: string,
	title: string,
	action: (value: string) -> (boolean, string?),
	options: Options?
)
	OnChange(id, function(value)
		if type(value) == "string" then
			const ok, err = action(value)
			handle_action_result(title, ok, err, options)
		end
	end)
end

OnChange("config_select", function(value)
	if type(value) == "string" then
		State.SelectedConfig = value
		update_config_labels()
	end
end)

register_action("config_load", "配置已加载", function()
	return Utils.LoadConfig(State.SelectedConfig)
end, {
	Message = function()
		return `已加载配置　{State.ActiveConfig}`
	end,
})

register_action("config_duplicate", "配置已复制", function()
	return Utils.DuplicateConfig(State.SelectedConfig)
end, { CloseDropdown = "config_select" })

register_action("config_save", "配置已保存", function()
	return Utils.SaveToConfig(State.SelectedConfig)
end, {
	Message = function()
		return `已保存到配置　{State.SelectedConfig}`
	end,
})

register_action("config_delete", "配置已删除", function()
	return Utils.DeleteConfig(State.SelectedConfig)
end, { Message = "已删除所选配置", CloseDropdown = "config_select" })

register_input_action("config_create", "配置已创建", Utils.CreateConfig, { CloseDropdown = "config_select" })

register_input_action("config_rename", "配置已重命名", function(value)
	return Utils.RenameConfig(State.SelectedConfig, value)
end, { CloseDropdown = "config_select" })

register_action("config_export", "配置已导出", function()
	setclipboard(Config.Export())
	return true, nil
end, { Message = "已复制配置到剪贴板", SkipRefresh = true })

register_input_action("config_import", "配置已导入", function(value)
	return Utils.ImportJSON(value)
end, {
	Message = "已从 JSON 导入配置",
	SkipRefresh = true,
})

register_input_action("profile_select", "档案已选择", Autoload.Select)
register_input_action("profile_add", "档案已添加", Autoload.Add, { CloseDropdown = "profile_select" })
register_action("profile_set", "档案已设置", Autoload.Set, { Message = "已为该档案设置配置" })

register_action(
	"profile_delete",
	"档案已删除",
	Autoload.Delete,
	{ Message = "已删除自动加载档案", CloseDropdown = "profile_select" }
)

return update_config_labels
