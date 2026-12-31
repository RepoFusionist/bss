const Config = require("@s/core/config")
const MAX_ENTRIES = 40
const MAX_FIELD = 1000
const MAX_MESSAGE = 400

export type Entry = { Category: string, Message: string, Time: number }

type ConfigValue = boolean | number | string | { [string]: boolean? }

const categories: { [string]: string } = {
	balloon = "webhook_balloon",
	nectars = "webhook_nectars",
	planters = "webhook_planters",
	items = "webhook_items",
	console = "webhook_console",
	quest = "webhook_quest_done",
	stickers = "webhook_stickers",
	beequips = "webhook_beequips",
	drives = "webhook_drives",
	dappershop = "webhook_dappershop",
	disconnect = "webhook_disconnect",
}

const titles: { [string]: string } = {
	balloon = "气球花粉",
	nectars = "花蜜",
	planters = "种植器",
	items = "物品",
	console = "控制台",
	quest = "任务",
	stickers = "贴纸",
	beequips = "蜜蜂装备",
	drives = "数字蜂驱动器",
	dappershop = "绅士熊商店",
	disconnect = "断线",
}

const entries: { Entry } = {}
const stats: { [string]: number } = {}


const function clean(value: unknown): string
	if type(value) ~= "string" then
		return ""
	end
	local text = value:match("^%s*(.-)%s*$") or ""
	if #text > MAX_MESSAGE then
		text = string.sub(text, 1, (utf8.offset(text, 0, MAX_MESSAGE - 2) or 1) - 1) .. "..."
	end
	return text
end

const function enabled(category: string): boolean
	const key = categories[category]
	return key ~= nil and Config.Values[key] == true
end

const function Record(category: string, message: unknown)
	if not Config.State.webhook or not enabled(category) then
		return
	end
	if category == "console" and type(message) == "string" then
		const lower = message:lower()
		for _, needle in { "://", "webhook", "password", "authorization", "secret", "api_key", "api key", "cookie", "bearer ", "token=", "dashboard_key", "private_server", "密钥", "密码" } do
			if lower:find(needle, 1, true) then return end
		end
		for _, id in { "webhook_url", "webhook_graph_url", "dashboard_key", "private_server_link", "rejoin_url" } do
			const secret = Config.Values[id]
			if type(secret) == "string" and secret ~= "" and message:find(secret, 1, true) then return end
		end
	end
	const text = clean(message)
	if text == "" then
		return
	end
	const now = os.clock()
	for i = #entries, math.max(1, #entries - 10), -1 do
		const entry = entries[i]
		if entry.Category == category and entry.Message == text and now - entry.Time < 2 then
			return
		end
	end
	if #entries >= MAX_ENTRIES then
		table.remove(entries, 1)
	end
	table.insert(entries, { Category = category, Message = text, Time = now })
end

const function Stat(key: string, amount: number?)
	if not Config.State.webhook or type(key) ~= "string" or key == "" then
		return
	end
	if amount ~= nil and (type(amount) ~= "number" or amount ~= amount or amount <= 0 or amount >= math.huge) then
		return
	end
	if not enabled(if key == "Balloon Pollen" then "balloon" else "planters") then return end
	stats[key] = (stats[key] or 0) + (amount or 1)
end

const function reset()
	table.clear(entries)
	table.clear(stats)
end

const function snapshot(fields)
	local pending = {}
	local totals = table.clone(stats)
	local groups = {}
	local budget = 3200
	for _, event in entries do
		if enabled(event.Category) then
			const key = event.Category
			const text = event.Message
			const prev = groups[key] or ""
			if #prev + #text + 1 > MAX_FIELD or budget < #text + 1 then continue end
			groups[key] = if prev == "" then text else prev .. "\n" .. text
			budget -= #text + 1
		end
		pending[event] = true
	end
	for key, text in groups do
		table.insert(fields, { name = titles[key], value = text, inline = false })
	end
	for key, count in totals do
		const category = if key == "Balloon Pollen" then "balloon" else "planters"
		if enabled(category) then
			table.insert(fields, { name = if category == "balloon" then "气球新增花粉" else "收获种植器", value = tostring(count), inline = true })
		end
	end
	-- A request yields. Keep notifications received while it was in flight.
	return function()
		for i = #entries, 1, -1 do
			if pending[entries[i]] then table.remove(entries, i) end
		end
		for key, count in totals do
			if stats[key] then stats[key] = if stats[key] > count then stats[key] - count else nil end
		end
	end
end

Config.Subscribe("webhook", reset)
Config.Subscribe("webhook_url", reset)
for category, id in categories do
	Config.Subscribe(id, function(value)
		if value then return end
		for i = #entries, 1, -1 do
			if entries[i].Category == category then table.remove(entries, i) end
		end
		if category == "balloon" then stats["Balloon Pollen"] = nil end
		if category == "planters" then stats["Planters Harvested"] = nil end
	end)
end
return { Record = Record, Stat = Stat, Snapshot = snapshot }
