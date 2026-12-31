const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Titles = require("@s/utils/constants/memory_match")
const GameTypes = require("@s/remotes").MemoryMatchGameTypes

const folders: { Types.SchemaFolder } = {}

for name: string, data: typeof(GameTypes.Basic) in GameTypes do
	const names: { string } = {}
	for _, pool in data.Pool do
		table.insert(names, pool.Name)
	end

	const folder = UI.Folder(Titles[name] or name, {
		UI.Dropdown("黑名单物品", `memorymatch_bl_{name}`, names, nil, {
			Multiple = true,
			Width = 250,
		}),
		UI.Dropdown("稀有物品优先级", `memorymatch_rare_{name}`, {}, nil, {
			Multiple = true,
			Width = 250,
		}),
	})

	table.insert(folders, folder)
end

table.sort(folders, function(a: Types.SchemaFolder, b: Types.SchemaFolder)
	return a.Title < b.Title
end)

return UI.Tab("记忆配对物品黑名单", "", folders, "memorymatch_bl_open")
