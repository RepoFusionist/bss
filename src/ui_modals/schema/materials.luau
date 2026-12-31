const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option
const Materials = require("@s/features/materials")

const passives = {
	{ Suffix = "pop", Name = "Pop Star" },
	{ Suffix = "scorch", Name = "Scorching Star" },
	{ Suffix = "gummy", Name = "Gummy Star" },
}

const folders: { Types.SchemaFolder } = {}

for _, material in Materials.List do
	const name = material.Name
	const prefix = Materials.ConfigPrefix(name)
	const unit = if material.Seconds then "秒" else "分钟"

	const controls: { Types.SchemaItem? } = {
		UI.Switch(Display(name), prefix, false),
		UI.Slider(`使用间隔（{unit}）`, prefix .. "_interval", material.Seconds or 1, 60, material.DefaultInterval, {
			Scale = true,
		}),
		UI.Switch("间隔后使用", prefix .. "_after_interval", false),
	}

	if name == "Stinger" then
		-- stylua: ignore
		table.insert(controls, UI.Switch("自动星锯", prefix .. "_star_saw", false, {
			Tooltip = "拥有星锯且另一个 SSA 被动生效时使用毒刺。",
		}))
	else
		for _, passive in passives do
			table.insert(controls, UI.Switch(Display(passive.Name) .. "生效时使用", `{prefix}_{passive.Suffix}`, false))
		end
	end

	table.insert(folders, UI.Folder(Display(name), controls))
end

return UI.Tab("材料", "", folders, "materials_open")
