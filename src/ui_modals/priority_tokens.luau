const Types = require("@s/types")
const display = require("@s/utils/zhCN").Option
const Config = require("@s/core/config")

const ShowIf = require("@s/library/show_if")
const Utils = require("@s/library/utils")

const CreateButton = require("@s/library/elements/button")
const CreateModal = require("@s/library/elements/modal")
const CreateFolder = require("@s/library/elements/folder")
const CreateSwitch = require("@s/library/elements/switch")

const DupedTokens = require("@s/utils/constants/priority/duped")
const Tokens = require("@s/utils/constants/priority/tokens")

const folders = {
	{ Title = "技能代币", Lists = { DupedTokens, Tokens.Ability }, Icons = false },
	{ Title = "战利品", Lists = { Tokens.Loot }, Icons = true },
	{ Title = "零食", Lists = { Tokens.Treats }, Icons = true },
}

local modal_instance: Frame?

const function create_buttons(parent: Instance, lists: typeof(folders[1].Lists))
	const row = Instance.new("Frame")
	row.BackgroundTransparency = 1
	row.Size = UDim2.new(1, 0, 0, 20)
	Utils.AddListLayout(row, 4).FillDirection = Enum.FillDirection.Horizontal
	row.Parent = parent

	const function add(title: string, get_value: (default: boolean?) -> boolean?)
		CreateButton(row, title).Activated:Connect(function()
			const updated = table.clone(Config.State.priority_tokens)

			for _, list in lists do
				for _, token in list do
					updated[token.Name] = get_value(token.Default)
				end
			end

			Config.Set("priority_tokens", updated)
		end)
	end

	-- stylua: ignore start
	add("全选", function() return true end)
	add("全不选", function() return nil end)
	add("重置", function(default) return default end)
	-- stylua: ignore end
end

return function(library: Types.UI)
	if modal_instance then
		modal_instance:Destroy()
		modal_instance = nil
		return
	end

	const saved = Config.State.priority_tokens
	const modal = CreateModal(library.Screen, library.Main, "代币优先级", Vector2.new(300, 200))
	modal_instance = modal.Instance

	const box = modal.Box
	const search = box.TextBox

	const switches: { [GuiObject]: string } = {}
	const updates: { [string]: (Types.ConfigValue) -> () } = {}

	search.LayoutOrder = -1
	for i, data in folders do
		const folder = CreateFolder(nil, data.Title, box, nil, { Enabled = true })
		folder.Instance.BackgroundColor3 = Utils.ModalTabsBackColor
		folder.Instance.LayoutOrder = i
		create_buttons(folder.Box, data.Lists)

		for _, list in data.Lists do
			for _, token in list do
				const name = token.Name
				const id = `priority_tokens_{name}`
				const enabled = type(saved) == "table" and saved[name] == true

				const switch = CreateSwitch(folder.Box, display(name), id, enabled, function(_id, value)
					const updated = table.clone(Config.State.priority_tokens)
					updated[name] = if value then true else nil
					Config.Set("priority_tokens", updated)
				end)

				if data.Icons then
					Utils.AddSwitchIcon(switch, `rbxassetid://{token.Icon}`)
				end

				updates[name] = Config.GetUpdateEvent(id)
				switches[switch] = string.lower(name .. " " .. display(name))
			end
		end
	end

	search:GetPropertyChangedSignal("Text"):Connect(function()
		const text = string.lower(search.Text)
		box.CanvasPosition = Vector2.zero

		for switch, name in switches do
			ShowIf.SetVisible(switch, string.find(name, text, 1, true) ~= nil, false)
		end
	end)

	const unsubscribe = Config.Subscribe("priority_tokens", function(value)
		if type(value) == "table" then
			for name, update in updates do
				update(value[name] == true)
			end
		end
	end)

	modal.Instance.Destroying:Once(function()
		modal_instance = nil
		unsubscribe()
	end)
end
