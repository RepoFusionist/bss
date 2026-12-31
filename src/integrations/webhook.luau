const State = require("@s/state")
const StateConfig = require("@s/core/config").State
const Tasks = require("@s/core/tasks")
const Services = require("@s/services")
const HttpService = Services.HttpService
const Player = Services.LocalPlayer

const Transport = require("@s/integrations/webhook_transport")
const Events = require("@s/integrations/webhook_events")
const Payload = require("@s/integrations/webhook_payload")
const GetUrl = require("@s/integrations").GetUrl
const Format = require("@s/utils/format")

const request_fn = request or http_request
const Snapshot = require("@s/features/session_stats")
const Remotes = require("@s/remotes")
const started = os.clock()

local last_test = -math.huge

const function notify(title: string, message: string, success: boolean)
	const handler = State.Notify
	if handler then
		handler(title, message, { Type = if success then "success" else "error" })
	end
end

const function get_stat(stats: Instance?, name: string): string?
	const stat = if stats then stats:FindFirstChild(name) else nil
	if stat and (stat:IsA("NumberValue") or stat:IsA("IntValue")) then
		const value = stat.Value
		if value == value and math.abs(value) < math.huge then
			return Format.FormatNum(value)
		end
	end
	return nil
end

const function completed(): { string }?
	if not StateConfig.webhook_quest_done then
		return nil
	end
	const ok, list = pcall(function()
		return table.clone(Remotes.Cache().Quests.Completed)
	end)
	return if ok then list else nil
end

const function extras(quests: string?)
	local fields = {}
	const function add(name: string, value: string?, wide: boolean?)
		if value and value ~= "" then
			table.insert(fields, { name = name, value = value, inline = not wide })
		end
	end
	-- One field for the four readings keeps a full batch within 25 fields.
	const readings = {}
	const function reading(title: string, value: string?)
		if value and value ~= "" then table.insert(readings, `{title}：{value}`) end
	end
	reading("服务器运行时间", Snapshot.Server)
	reading("本次蜂蜜收益", Snapshot.Gain)
	reading("每小时蜂蜜", Snapshot.Rate)
	reading("过去一小时蜂蜜", Snapshot.Hour)
	add("运行统计", table.concat(readings, "\n"), true)
	add("自动采集", if StateConfig.autofarm then "已开启" else "已关闭")
	add("本次累计", Events.Summary(), true)
	if StateConfig.webhook_balloon then
		const ok, pollen = pcall(function()
			const balloon = Remotes.Cache().HiveBalloon
			return if balloon then balloon.Pollen else 0
		end)
		if ok and type(pollen) == "number" and pollen >= 0 and pollen < math.huge then
			add("蜂巢气球花粉", Format.FormatNum(pollen))
		end
	end
	if StateConfig.webhook_nectars then
		const lines = {}
		const now = workspace:GetServerTimeNow()
		for _, name in { "Comforting", "Invigorating", "Motivating", "Refreshing", "Satisfying" } do
			const ok, tile = pcall(Remotes.GetBuffTile, name .. " Nectar")
			if ok and tile and type(tile.TimerStart) == "number" and type(tile.TimerDur) == "number" then
				const left = tile.TimerStart + tile.TimerDur - now
				if left > 0 and left < math.huge then
					table.insert(lines, name .. ": " .. Format.FormatTime(left))
				end
			end
		end
		add("生效中的花蜜", table.concat(lines, "\n"), true)
	end
	add("已完成任务", quests, true)
	return fields
end

const function send(is_test: boolean, quests: string?): (boolean, string?)
	if State.Paused then return false, "已暂停" end
	const stats = Player:FindFirstChild("CoreStats")
	const fields = extras(quests)
	const acknowledge = if not is_test then Events.Snapshot(fields) else nil
	const payload = Payload.Build({
		Player = Player.Name,
		Extra = fields,
		Uptime = Snapshot.Uptime or Format.FormatTime(os.clock() - started),
		Honey = get_stat(stats, "Honey"),
		Pollen = get_stat(stats, "Pollen"),
		Capacity = get_stat(stats, "Capacity"),
		Field = State.FieldName,
		Timestamp = DateTime.now():ToIsoDate(),
		Icon = GetUrl("icon.png"),
		Test = is_test,
	})

	payload.allowed_mentions = { parse = {} }
	const ok, err = Transport.Send(request_fn, StateConfig.webhook_url, HttpService:JSONEncode(payload))
	if ok and acknowledge then acknowledge() end
	return ok, err
end

const function Refresh()
	Tasks.Cancel("webhook")

	if not State.Active or not State.Notify or not StateConfig.webhook then
		return
	end

	if not Transport.ValidateUrl(StateConfig.webhook_url) then
		notify("Webhook", "请输入有效的 Discord Webhook 地址。", false)
		return
	end

	Tasks.Add("webhook", function()
		local failures = 0
		local previous = completed()

		while not State.Paused and State.Active and StateConfig.webhook do
			const interval = math.clamp(StateConfig.webhook_interval, 1, 60)
			task.wait(interval * 60)

			if State.Paused or not State.Active or not StateConfig.webhook then
				break
			end

			const current = completed()
			const ok, err = send(false, Payload.Completed(previous, current))
			if ok then
				previous = current or previous
				failures = 0
			else
				failures += 1
				const console = State.Console
				if console then
					console.Warn("Webhook:", err)
				end

				if failures >= 3 then
					notify("通知已暂停", "连续发送失败三次，请检查地址后重新启用。", false)
					return
				end
			end
		end
	end)
end

const function Test()
	if State.Paused or not State.Active or not State.Notify or Tasks.Get("webhook_test") then
		return
	end

	const now = os.clock()
	if now - last_test < 5 then
		notify("Webhook", "请稍后再发送测试。", false)
		return
	end
	last_test = now

	Tasks.Add("webhook_test", function()
		const ok, err = send(true, nil)
		if State.Active then
			notify("通知测试", if ok then "测试消息已发送。" else err or "通知请求失败。", ok)
		end
	end)
end

local last_disconnect = -math.huge
const function Disconnect()
	if State.Paused or not StateConfig.webhook or not StateConfig.webhook_disconnect or os.clock() - last_disconnect < 30 then return end
	last_disconnect = os.clock()
	const id = tostring(StateConfig.webhook_disconnect_id or ""):match("^%s*(%d+)%s*$")
	const body = { content = "Atlas WebSocket 连接已断开", allowed_mentions = { parse = {} } }
	if id and #id >= 17 and #id <= 20 then
		body.content = "<@" .. id .. "> " .. body.content
		body.allowed_mentions.users = { id }
	end
	const ok = Transport.Send(request_fn, StateConfig.webhook_url, HttpService:JSONEncode(body))
	if not ok then Events.Record("disconnect", "WebSocket 连接已断开") end
end

const function GraphTest()
	if State.Paused or not State.Active or Tasks.Get("webhook_graph_test") then return end
	if os.clock() - last_test < 5 then
		notify("图表通知", "请稍后再发送测试。", false)
		return
	end
	last_test = os.clock()
	Tasks.Add("webhook_graph_test", function()
		const body = HttpService:JSONEncode({
			username = "Atlas BSS",
			embeds = { { title = "Atlas 图表通知测试", description = "图表接收地址测试成功。实际图表由 WebSocket 提供。" } },
		})
		const ok, err = Transport.Send(request_fn, StateConfig.webhook_graph_url, body)
		if State.Active then notify("图表通知", if ok then "测试已发送。" else err or "发送失败。", ok) end
	end)
end

return {
	GraphTest = GraphTest,
	Disconnect = Disconnect,
	Refresh = Refresh,
	Test = Test,
}
