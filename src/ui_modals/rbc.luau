-- Reuse the live challenge settings. Each modal control needs its own update
-- binding, or closing a modal will detach the corresponding main-page widget.
const Types = require("@s/types")
const Config = require("@s/core/config")
const CreateModal = require("@s/library/elements/modal")
const Label = require("@s/library/elements/label")
const Switch = require("@s/library/elements/switch")
const Slider = require("@s/library/elements/slider")
const Dropdown = require("@s/library/elements/dropdown")

local current: Frame?
local active: string?

return function(library: Types.UI, mode: "bees" | "upgrades")
	if current then
		const same = active == mode
		current:Destroy()
		current, active = nil, nil
		if same then return end
	end
	const bees = mode == "bees"
	const modal = CreateModal(library.Screen, library.Main, if bees then "选蜂优先级" else "升级规则")
	current, active = modal.Instance, mode
	const box = modal.Box
	box.TextBox:Destroy()
	modal.Instance.Destroying:Once(function()
		if current == modal.Instance then current, active = nil, nil end
	end)

	const note = Label(box, if bees
		then "优先选数字蜂，其次按预设颜色、无色和其他颜色排序。同类优先选等级高的蜜蜂。颜色预设也用于挑战任务。"
		else "优先补足「主页」等级，再考虑齿轮收益和花粉加成。同一轮只买一次同名升级，跳过已满层或齿轮不足的选项。")
	note.TextWrapped = true
	note.AutomaticSize = Enum.AutomaticSize.Y

	const function control(key: string, title: string, min: number?, max: number?)
		const id = "rbc_modal_" .. key
		const saved = Config.Values[key]
		const function changed(_id: string, value: Types.ConfigValue)
			Config.Set(key, value)
		end
		if key == "rbc_preset" then
			Dropdown(box, title, id, { "Blue", "Red", "White" }, saved, changed, { Full = true })
		elseif min and max then
			Slider(box, title, id, min, max, if type(saved) == "number" then saved else min, changed, { Scale = true })
		else
			Switch(box, title, id, saved == true, changed)
		end
		const update = Config.GetUpdateEvent(id)
		if update then modal.Instance.Destroying:Once(Config.Subscribe(key, update)) end
	end

	if bees then
		control("rbc_preset", "优先颜色")
		control("rbc_reroll_bees", "重抽寻找数字蜂")
		control("rbc_reroll_bees_max", "最大重抽次数", 0, 5)
	else
		control("rbc_homepage", "优先升级「主页」")
		control("rbc_homepage_min", "「主页」目标等级", 1, 10)
		control("rbc_cog_upgrades", "购买齿轮收益升级")
		control("rbc_upgrades", "按预设颜色选花粉加成")
		control("rbc_reroll_upgrades", "购买后重抽")
		control("rbc_reroll_upgrades_max", "最大重抽次数", 0, 5)
	end
end
