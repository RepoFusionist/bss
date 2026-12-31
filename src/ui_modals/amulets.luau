const Types = require("@s/types")
const Config = require("@s/core/config")
const Constants = require("@s/utils/constants/amulets")
const display = require("@s/utils/zhCN").Option
const CreateModal = require("@s/library/elements/modal")
const CreateDropdown = require("@s/library/elements/dropdown")
const CreateSlider = require("@s/library/elements/slider")
const CreateSwitch = require("@s/library/elements/switch")

local current: Frame?

const function set_value(id: string, value: Types.ConfigValue, silent: boolean?)
	Config.Set(id, value, silent)
end

const function number_value(id: string): number
	const value = Config.Values[id]
	return if type(value) == "number" then value else 0
end

const function label(parent: Instance, text: string)
	const item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.GothamMedium
	item.TextColor3 = Color3.new(1, 1, 1)
	item.TextSize = 13
	item.TextWrapped = true
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Size = UDim2.new(1, -10, 0, 52)
	item.Text = text
	item.Parent = parent
end

return function(library: Types.UI, key: string)
	if current then
		current:Destroy()
		current = nil
	end
	local selected: Constants.Group?
	for _, group in Constants.Groups do
		if group.Key == key then
			selected = group
			break
		end
	end
	if not selected then
		return
	end
	const modal = CreateModal(library.Screen, library.Main, selected.Title .. "护符")
	current = modal.Instance
	modal.Instance.Destroying:Once(function()
		if current == modal.Instance then
			current = nil
		end
	end)
	const box = modal.Box
	box.TextBox.Visible = false
	const prefix = "amulet_" .. selected.Key
	label(
		box,
		if selected.Key == "kb"
			then "所选属性必须全部达标。未设置条件时优先比较转化率。「自动保留旧护符」优先。"
			else "所选属性必须全部达标。没有筛选条件时保留已有护符，星星护符升阶时可替换。"
	)

	const names = {}
	const stats = Constants.StatsFor(selected.Key)
	for _, stat in stats do
		table.insert(names, stat.Name)
	end
	const stats_id = prefix .. "_stats"
	const saved = Config.Values[stats_id]
	CreateDropdown(box, "属性", stats_id, names, if type(saved) == "table" then saved else {}, set_value, {
		Multiple = true,
		Full = true,
	})
	const min_id = prefix .. "_min"
	CreateSlider(box, "最低百分比", min_id, 0, 100, number_value(min_id), set_value, { Scale = true })
	for _, stat in stats do
		if stat.Absolute then
			const max, step = Constants.StatLimit(stat)
			const id = prefix .. "_stat_" .. Constants.StatID(stat.Name)
			CreateSlider(box, display(stat.Name) .. "最低值", id, 0, max, number_value(id), set_value, {
				Scale = true,
				Step = step,
			})
		end
	end
	if selected.Key == "star" then
		const id = prefix .. "_passives"
		const saved_passives = Config.Values[id]
		CreateDropdown(
			box,
			"被动技能",
			id,
			Constants.Passives,
			if type(saved_passives) == "table" then saved_passives else {},
			set_value,
			{
				Multiple = true,
				Full = true,
			}
		)
		const all = prefix .. "_all"
		CreateSwitch(box, "必须具备所有选中的被动技能", all, Config.Values[all] == true, set_value)
		label(
			box,
			"至尊双被动每次额外消耗 4900 亿蜂蜜。勾选被动后，普通抽取至少命中一项，双被动需命中两项（只选一项时命中该项）。也可要求全部命中。"
		)
	end
end
