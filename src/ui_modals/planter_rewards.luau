const Types = require("@s/types")
const Config = require("@s/core/config")
const Rewards = require("@s/features/planter_rewards")
const display = require("@s/utils/zhCN").Option
const Store = require("@s/features/planter_rewards_store")
const Utils = require("@s/library/utils")
const CreateModal = require("@s/library/elements/modal")
const CreateDropdown = require("@s/library/elements/dropdown")

local current: Frame?

type Row = { Frame: Frame, Description: TextLabel, Search: string }

const function label(parent: Instance, text: string, position: UDim2, size: UDim2): TextLabel
	const item = Instance.new("TextLabel")
	item.BackgroundTransparency = 1
	item.Font = Enum.Font.GothamMedium
	item.TextColor3 = Color3.new(1, 1, 1)
	item.TextSize = 12
	item.TextWrapped = true
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.TextYAlignment = Enum.TextYAlignment.Top
	item.Position = position
	item.Size = size
	item.Text = text
	item.Parent = parent
	return item
end

const function button(parent: Instance, text: string, x: number, action: () -> ()): TextButton
	const item = Instance.new("TextButton")
	item.BackgroundColor3 = Utils.ObjectColor
	item.BorderSizePixel = 0
	item.Font = Enum.Font.GothamBold
	item.TextColor3 = Color3.new(1, 1, 1)
	item.TextSize = 11
	item.Text = text
	item.Position = UDim2.new(1, x, 0, 5)
	item.Size = UDim2.fromOffset(50, 20)
	Utils.AddCorner(item, 4)
	item.Activated:Connect(function()
		action()
	end)
	item.Parent = parent
	return item
end

const function fields(entry: Rewards.Reward): string
	const translated = {}
	for _, name in entry.Fields do table.insert(translated, display(name)) end
	return table.concat(translated, if entry.Alternatives then " 或 " else " → ")
end

const function set_value(id: string, value: Types.ConfigValue, silent: boolean?)
	Config.Set(id, value, silent)
end

return function(library: Types.UI)
	if current then
		current:Destroy()
		current = nil
		return
	end
	const modal = CreateModal(library.Screen, library.Main, "种植器奖励")
	current = modal.Instance
	const box = modal.Box
	const search = box.TextBox
	const rows: { [string]: Row } = {}
	local visible = true

	label(
		box,
		"种植器完全成熟后收获会开始计时。点「已收获」从现在计时，点「重置」清除记录。冷却时间为估算值。",
		UDim2.new(),
		UDim2.new(1, -10, 0, 52)
	)
	const saved = Config.Values.planters_rewards_selected
	CreateDropdown(
		box,
		"其他奖励",
		"planters_rewards_selected",
		Rewards.Names,
		if type(saved) == "table" then saved else {},
		set_value,
		{
			Multiple = true,
			Full = true,
		}
	)

	const function refresh()
		const timers = Store.Timers()
		const now = Store.Now()
		const query = string.lower(search.Text)
		for _, entry in Rewards.List do
			const row = rows[entry.ID]
			if row then
				const amount = if entry.Amount then entry.Amount .. " · " else ""
				row.Description.Text = `{amount}{fields(entry)}\n{Rewards.Status(entry, timers[entry.ID], now)}`
				row.Frame.Visible = query == "" or string.find(row.Search, query, 1, true) ~= nil
			end
		end
	end

	for _, entry in Rewards.List do
		const frame = Instance.new("Frame")
		frame.BackgroundTransparency = 1
		frame.Size = UDim2.new(1, -10, 0, 72)
		frame.Parent = box
		const planter = Rewards.DisplayName(entry.Planter)
		const title = display(planter) .. " · " .. display(entry.Name)
		label(frame, title, UDim2.new(), UDim2.new(1, -108, 0, 32))
		const description = label(frame, "", UDim2.fromOffset(0, 32), UDim2.new(1, 0, 0, 40))
		rows[entry.ID] =
			{ Frame = frame, Description = description, Search = string.lower(table.concat({title, fields(entry), planter, entry.Name, Rewards.Fields(entry)}, " ")) }
		if entry.Cooldown > 0 then
			button(frame, "已收获", -110, function()
				Store.Mark(entry.ID)
				refresh()
			end)
			button(frame, "重置", -55, function()
				Store.Reset(entry.ID)
				refresh()
			end)
		end
	end

	search:GetPropertyChangedSignal("Text"):Connect(function()
		box.CanvasPosition = Vector2.zero
		refresh()
	end)
	modal.Instance.Destroying:Once(function()
		visible = false
		if current == modal.Instance then
			current = nil
		end
	end)

	const function tick()
		if visible and current == modal.Instance then
			refresh()
			task.delay(1, tick)
		end
	end
	refresh()
	task.delay(1, tick)
end
