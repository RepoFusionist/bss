-- Read the same local stock and potential used by the upstream #180 summary.
-- An empty cache is normal before the shop has loaded. No purchase is made.
const Types = require("@s/types")
const Services = require("@s/services")
const display = require("@s/utils/zhCN").Option
const CreateModal = require("@s/library/elements/modal")
const CreateLabel = require("@s/library/elements/label")
const CreateButton = require("@s/library/elements/button")

local current: Frame?
const function read_stock()
	const tools = Services.ReplicatedStorage:FindFirstChild("ShopTools")
	const cycling = tools and tools:FindFirstChild("CyclingShopTools")
	return if cycling then require(cycling).GetCache() else nil
end

return function(library: Types.UI)
	if current then
		current:Destroy()
		current = nil
		return
	end
	const modal = CreateModal(library.Screen, library.Main, "绅士熊商店")
	current = modal.Instance
	modal.Instance.Destroying:Once(function()
		if current == modal.Instance then current = nil end
	end)
	const box = modal.Box
	box.TextBox:Destroy()
	const function label(text: string)
		const row = CreateLabel(box, text)
		row.AutomaticSize = Enum.AutomaticSize.Y
		row.TextWrapped = true
		return row
	end
	label("这里仅显示商店库存和装备潜力。上游尚未实现自动购买。")
	const refresh = CreateButton(box, "刷新库存")
	const result = label("正在读取库存…")
	local busy = false
	const function update()
		if busy or current ~= modal.Instance then return end
		busy = true
		const ok, stock = pcall(read_stock)
		busy = false
		if current ~= modal.Instance then return end
		local offers = {}
		if ok and type(stock) == "table" then
			for key, item in stock do
				const slot = tonumber(tostring(key):match("%d+") or "")
				const pack = type(item) == "table" and type(item.Packs) == "table" and item.Packs[1]
				if slot and type(pack) == "table" and type(item.DisplayName) == "string" then
					const potential = if type(pack.Quality) == "number" then tostring(math.round(pack.Quality * 50) / 10) else "未知"
					table.insert(offers, { Slot = slot, Text = `第 {slot} 格　{display(item.DisplayName)}　潜力 {potential}` })
				end
			end
		end
		table.sort(offers, function(a, b) return a.Slot < b.Slot end)
		const lines = {}
		for _, offer in offers do table.insert(lines, offer.Text) end
		result.Text = if #lines > 0 then table.concat(lines, "\n\n") else "暂无库存数据。请先打开游戏内的绅士熊商店，再点「刷新库存」。"
	end
	refresh.Activated:Connect(update)
	update()
end
