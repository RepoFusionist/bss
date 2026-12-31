type Data = {
	Player: string,
	Uptime: string,
	Honey: string?,
	Pollen: string?,
	Capacity: string?,
	Field: string?,
	Timestamp: string,
	Icon: string,
	Test: boolean,
	Extra: { { name: string, value: string, inline: boolean } }?,
}

local function Build(data: Data)
	local fields = {
		{ name = "玩家", value = data.Player, inline = false },
		{ name = "运行时间", value = data.Uptime, inline = true },
		{ name = "蜂蜜", value = data.Honey or "暂无数据", inline = true },
		{ name = "花粉", value = data.Pollen or "暂无数据", inline = true },
	}

	if data.Capacity then
		table.insert(fields, { name = "容量", value = data.Capacity, inline = true })
	end

	if data.Field and data.Field ~= "" then
		table.insert(fields, { name = "田地", value = data.Field, inline = true })
	end

	for _, field in ipairs(data.Extra or {}) do
		table.insert(fields, field)
	end

	return {
		username = "Atlas BSS",
		avatar_url = data.Icon,
		embeds = {
			{
				author = { name = "Atlas BSS", icon_url = data.Icon },
				title = if data.Test then "通知测试" else "状态更新",
				description = if data.Test then "这是一条测试通知。" else "Atlas BSS 正在运行。",
				color = 0xE5A93B,
				fields = fields,
				timestamp = data.Timestamp,
			},
		},
	}
end

local function Completed(previous: { string }?, current: { string }?): string?
	if not previous or not current or #current <= #previous then
		return nil
	end
	for i, name in ipairs(previous) do
		if current[i] ~= name then
			return nil
		end
	end
	local names = {}
	for i = #previous + 1, #current do
		local name = current[i]
		if type(name) ~= "string" or #name > 180 or name == "" or #names >= 5 then
			break
		end
		table.insert(names, name)
	end
	local remaining = #current - #previous - #names
	if remaining > 0 then
		table.insert(names, "+" .. remaining .. " more")
	end
	return table.concat(names, "\n")
end

return { Build = Build, Completed = Completed }
