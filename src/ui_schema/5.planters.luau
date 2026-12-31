const Types = require("@s/types")
const UI = require("@s/ui_schema/builder")
const Display = require("@s/utils/zhCN").Option
const Field = require("@s/movement/field")

const Nectars = require("@s/utils/constants/planters/nectars")
const PlanterNames = require("@s/utils/constants/planters/planter_names")
const WaxPlanters = require("@s/utils/constants/planters/wax_planters")

--todo if no planters planted with more available show why it doesnt plant, like all motivating fields disabled
const PLANTERS_WITH_NONE = { "None" }
for _, name in PlanterNames do
	table.insert(PLANTERS_WITH_NONE, name)
end

const function field_dropdown(title: string, id: string, first: boolean)
	if first then
		return UI.Dropdown(title, id, nil, "Dandelion Field", { Field = true, Width = 250, Values = Field.List })
	end

	return UI.Dropdown(title, id, nil, "None", { Field = true, Start = "None", Width = 250, Values = Field.List })
end

const function manual_planter(index: number)
	local prefix = `planters_manual_planter{index}_`
	local children: { Types.SchemaItem? } = {
		UI.Switch("自动收获", prefix .. "harvest", false),
		UI.Switch("自动种植", prefix .. "plant", false),
	}

	if index == 1 then
		table.insert(children, UI.Switch("在田地中采集", "planters_manual_farm_field", false))
	end

	table.insert(children, UI.Switch("不收获冒烟的种植器", prefix .. "ignore_smoking", false))
	table.insert(
		children,
		UI.Dropdown("种植器", prefix .. "planter", PlanterNames, "Plastic Planter", { Planter = true, Width = 250 })
	)

	for field_index = 1, 4 do
		table.insert(
			children,
			field_dropdown(`田地 {field_index}`, prefix .. "field" .. field_index, field_index == 1)
		)
	end

	table.insert(children, UI.Switch("按百分比收获", prefix .. "harvest_at_percentage", true))
	table.insert(children, UI.Slider("收获所需生长进度（%）", prefix .. "harvest_at", 1, 100, 100))
	table.insert(children, UI.Switch("按时间收获", prefix .. "harvest_after_time", false))
	table.insert(children, UI.Slider("收获时间（小时）", prefix .. "time_to_harvest", 1, 16, 4))

	return UI.Folder(`种植器 {index}`, children, {
		ShowIf = { Id = "planters_method", Value = "Manual" },
	})
end

const function cycle(index: number)
	local prefix = `planters_cycles_cycle{index}_`
	local children: { Types.SchemaItem? } = {
		UI.Switch("按百分比收获", prefix .. "harvest_at_percentage", true),
		UI.Slider("收获所需生长进度（%）", prefix .. "harvest_at", 1, 100, 100),
		UI.Switch("按时间收获", prefix .. "harvest_after_time", false),
		UI.Slider("收获时间（小时）", prefix .. "time_to_harvest", 1, 6, 2),
		UI.Switch("不收获冒烟的种植器", prefix .. "ignore_smoking", false),
	}

	for planter_index = 1, 3 do
		table.insert(children, UI.Space(5))
		table.insert(children, UI.Label(`种植器 {planter_index}`))
		table.insert(
			children,
			UI.Dropdown("种植器", prefix .. "planter" .. planter_index, PLANTERS_WITH_NONE, "None", {
				Planter = true,
				Width = 250,
			})
		)
		table.insert(children, field_dropdown("田地", prefix .. "field" .. planter_index, true))
	end

	return UI.Folder(`轮换组 {index}`, children, {
		ShowIf = { Id = "planters_method", Value = "Cycles" },
	})
end

return UI.Tab("种植器", "rbxassetid://10747362748", {
	UI.Folder("种植器", {
		UI.Switch("自动种植器", "planters_enabled", false),
		UI.Dropdown("方式", "planters_method", { "Manual", "Nectar", "Cycles" }, "Manual", { Width = 250 }),
	}, { Enabled = true }),

	UI.Folder("种植器计时", {
		UI.Label("种植器 1：0?", "planter_timer1"),
		UI.Label("种植器 2：0?", "planter_timer2"),
		UI.Label("种植器 3：0?", "planter_timer3"),
	}, { Right = true, Enabled_D = true }),

	UI.Folder(
		"花蜜",
		(function()
			local children: { Types.SchemaItem? } = {
				UI.Switch("在田地中采集", "planters_nectar_farm_field", false),
				UI.Switch("不收获冒烟的种植器", "planters_nectar_ignore_smoking", false),
				UI.Switch("忽略田地退化", "planters_nectar_ignore_field_degradation", true),
				UI.Dropdown("预设", "planters_nectar_preset", { "Blue", "Red", "White", "Custom" }, "Custom", {
					Width = 250,
				}),
				UI.Dropdown("允许的种植器", "planters_nectar_allowed_planters", PlanterNames, nil, {
					Planter = true,
					Multiple = true,
					Width = 250,
				}),
				UI.Dropdown("允许的田地", "planters_nectar_fields_bl", Field.AllFields, nil, {
					Field = true,
					Multiple = true,
					Blacklist = true,
					Width = 250,
				}),
				UI.Switch("按百分比收获", "planters_nectar_harvest_at_percentage", false),
				UI.Slider("收获所需生长进度（%）", "planters_nectar_harvest_at", 1, 100, 100),
				UI.Switch("按时间收获", "planters_nectar_harvest_after_time", true),
				UI.Slider("收获时间（小时）", "planters_nectar_time_to_harvest", 1, 6, 2),
			}

			for index, name in Nectars do
				local key = string.lower(name)
				table.insert(children, UI.Switch(`采集{Display(name)}花蜜`, `planters_nectar_{key}`, false))
				table.insert(children, UI.Slider("优先级", `planters_nectar_{key}_p`, 1, 5, index))
				table.insert(children, UI.Slider("最小值（小时）", `planters_nectar_{key}_min`, 1, 24, 16))
			end

			table.insert(children, UI.Label("优先级 1 最重要"))
			return children
		end)(),
		{
			ShowIf = { Id = "planters_method", Value = "Nectar" },
			Enabled_D = true,
		}
	),

	UI.Folder("月度奖励", {
		UI.Label("完全收获后记录冷却时间，计时为估算值。"),
		UI.Switch("自动月度奖励", "planters_rewards_enabled", false),
		UI.Switch("采集漩涡蜡", "planters_rewards_swirled", false),
		UI.Dropdown("漩涡蜡种植器", "planters_rewards_swirled_p", WaxPlanters, nil, {
			Planter = true,
			Multiple = true,
		}),
		UI.Switch("采集腐蚀蜡", "planters_rewards_caustic", false),
		UI.Dropdown("腐蚀蜡种植器", "planters_rewards_caustic_p", WaxPlanters, nil, {
			Planter = true,
			Multiple = true,
		}),
		UI.Button("配置奖励", "planters_rewards_open"),
		UI.Button("打印计时", "planters_rewards_print_timers"),
	}, { Right = true, Enabled_D = true }),

	manual_planter(1),
	manual_planter(2),
	manual_planter(3),
	cycle(1),
	cycle(2),
	cycle(3),
	cycle(4),
	cycle(5),
})
