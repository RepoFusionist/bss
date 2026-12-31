const Types = require("@s/types")
const Order = require("@s/tasks/order")
const CreateOrder = require("@s/utils/order")

const titles: { [Types.TaskName]: string? } = {
	showers = "星雨",
	precise = "精准目标",
	duped_smiley = "数字笑脸",
	duped_bear = "数字熊形态",
	petals = "花瓣",
	duped_tokens = "数字复制代币",
	coconuts = "椰子",
	lobs = "抛射物",
	token_link = "代币链接",
	prio_token = "优先代币",
	sparkles = "闪光点",
	clouds = "云朵",
	blooms = "花簇",
	fuzz_bombs = "绒毛炸弹",
	bubbles = "气泡",
	flames = "火焰",
	token = "其他代币",
	leaves = "叶子",
	flower = "花朵",
}

const items: { CreateOrder.Item } = {}

for _, name in Order.farm :: { Types.TaskName } do
	const title = titles[name]

	if title then
		table.insert(items, { Name = name, Title = title })
	end
end

return CreateOrder(items)
