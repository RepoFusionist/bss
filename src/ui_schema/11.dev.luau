const UI = require("@s/ui_schema/builder")

const function waypoint_options(folder_name: string): { string }
	const names = {}
	const folder = workspace:FindFirstChild(folder_name)

	if folder then
		for _, child in folder:GetChildren() do
			table.insert(names, child.Name)
		end
	end

	table.sort(names)
	return names
end

return UI.Tab("开发", "rbxassetid://10709807111", {
	UI.Folder("开发设置", {
		UI.Switch("显示寻路路线", "dev_draw_paths", false),
		UI.Button("打开 Roblox 控制台", "dev_open_console"),
		UI.Button("重新加入服务器", "dev_rejoin"),
		UI.Button("复制位置", "dev_copy_pos"),

		UI.Space(),
		UI.Label("外部工具"),
		UI.Button("打开网格编辑器", "dev_open_mesh_editor"),
		UI.Button("打开远程调用查看器", "dev_open_remote_spy"),
		UI.Button("打开 Dex", "dev_open_dex"),
	}, { Enabled = true }),
	UI.Folder("路径点", {
		UI.Dropdown("田地", "waypoint_fields", waypoint_options("FlowerZones"), nil, { Clear = true }),
		UI.Dropdown("任务角色", "waypoint_npcs", waypoint_options("NPCs"), nil, { Clear = true }),
		UI.Dropdown("商店", "waypoint_shops", waypoint_options("Shops"), nil, { Clear = true }),
		UI.Dropdown("玩具", "waypoint_toys", waypoint_options("Toys"), nil, { Clear = true }),
	}, { Right = true, Enabled_D = true }),
})
