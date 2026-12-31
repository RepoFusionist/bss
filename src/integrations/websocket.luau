const StateConfig = require("@s/core/config").State
const StateFollow = require("@s/features/follow")
const Tasks = require("@s/core/tasks")

const Field = require("@s/movement/field")
const FieldNames = Field.FieldNames

const Integrations = require("@s/integrations")
const HttpRequest = Integrations.Req
const GetUrl = Integrations.GetUrl

const State = require("@s/state")
const Context = State.Context

const Services = require("@s/services")
const Players = Services.Players
const Player = Services.LocalPlayer
const HttpService = Services.HttpService

local socket: typeof(WebSocket.connect(nil :: any))?

const function clear_follow()
	StateFollow.Field = nil
	StateFollow.Following = nil
	StateFollow.Followed = nil

	const t1 = State.Task1
	if t1 and t1.Name == "set_field" then
		Context.Cancelled = true
	end
end

local generation = 0
local last_notice = -math.huge

const function notify_disconnect()
	if not StateConfig.webhook or not StateConfig.webhook_disconnect then return end
	const now = os.clock()
	if now - last_notice < 300 then return end
	last_notice = now
	task.spawn(require("@s/integrations/webhook").Disconnect)
end

const function disconnected(connection)
	if socket ~= connection then return end
	socket = nil
	clear_follow()
	if State.Active and not State.Paused and StateConfig.enable_websocket then
		assert(State.Console).Warn("WebSocket 连接已断开")
		notify_disconnect()
	end
end

const function Send(msg: { [string]: any })
	const connection = socket
	if not connection then return end
	task.spawn(function()
		if State.Paused or socket ~= connection or not State.Active or not StateConfig.enable_websocket then return end
		const ok = pcall(function()
			connection:Send(HttpService:JSONEncode(msg))
		end)
		if not ok and socket == connection then
			disconnected(connection)
			pcall(connection.Close, connection)
		end
	end)
end

Field.OnFollow(function(name)
	Send({ type = "farm_field", field = name })
end)

const function FollowPlayer()
	if not socket then
		return
	end

	const saved = StateConfig.follow
	const player = if saved ~= "None" then Players:FindFirstChild(saved) else nil

	Send({
		type = "follow",
		data = if saved ~= "None" and player and player:IsA("Player") then player.UserId else nil,
	})
end

const function graph(message: string)
	if not StateConfig.webhook_graph or type(StateConfig.webhook_graph_url) ~= "string" then return end
	const url = StateConfig.webhook_graph_url:match("^%s*(.-)%s*$") or ""
	if not require("@s/integrations/webhook_transport").ValidateUrl(url) then return end
	const name = if message:sub(2, 2) == "t" then "图表通知测试" else "Atlas BSS"
	const json = HttpService:JSONEncode({
		username = "Atlas BSS",
		avatar_url = GetUrl("icon.png"),
		embeds = { {
			author = { name = name, icon_url = GetUrl("icon.png") },
			image = { url = "attachment://image.png" },
		} },
	})
	const formData = '--boundary\r\nContent-Disposition: form-data; name="payload_json"\r\n\r\n'
		.. json .. "\r\n"
		.. '--boundary\r\nContent-Disposition: form-data; name="file[0]"; filename="image.png"\r\n'
		.. "Content-Type: image/png\r\n\r\n"
		.. message:sub(3)
		.. "\r\n--boundary--\r\n"
	HttpRequest({
		Method = "POST",
		Url = url,
		Headers = { ["Content-Type"] = "multipart/form-data; boundary=boundary" },
		Body = formData,
	}, "图表发送失败")
end

const function receive(message: string)
	if type(message) ~= "string" then return end
	const char = message:sub(1, 1)
	if char == "g" then graph(message) return end
	if char ~= "{" then return end
	const ok, content = pcall(HttpService.JSONDecode, HttpService, message)
	if not ok or type(content) ~= "table" or type(content.type) ~= "string" then return end
	if content.type == "farm_field" then
		const field = content.field
		if type(field) == "string" and FieldNames[field] and not StateConfig.follow_fields_bl[field] then
			StateFollow.Following = true
			StateFollow.Field = field
			if State.Task1 and State.Task1.Name == "set_field" then Context.Cancelled = true end
		end
	elseif content.type == "follow_stop" then
		StateFollow.Following = nil
		StateFollow.Field = nil
	elseif content.type == "followed" and type(content.value) == "boolean" then
		StateFollow.Followed = content.value
	end
	Send({ _id = content._id, type = "ack" })
end

-- PR 46's bounded-stack reconnect loop. An old callback cannot send or close
-- the replacement socket, even if the settings changed while connect yielded.
const function connect(id: number)
	const console = assert(State.Console)
	const function active()
		return id == generation and State.Active and not State.Paused and StateConfig.enable_websocket
	end
	while active() do
		const ok, connection = pcall(function()
			return WebSocket.connect(GetUrl(tostring(Player.UserId), "websocket"))
		end)
		if not active() then
			if ok and connection then pcall(connection.Close, connection) end
			return
		end
		if not ok or not connection then
			console.Error("WebSocket 连接失败，15 秒后重试")
			notify_disconnect()
		else
			socket = connection
			console.Log("WebSocket 已连接")
			connection.OnMessage:Connect(function(message)
				if active() and socket == connection then receive(message) end
			end)
			connection.OnClose:Connect(function() disconnected(connection) end)
			FollowPlayer()
			while active() and socket == connection do task.wait(1) end
			if socket == connection then
				socket = nil
				clear_follow()
				pcall(connection.Close, connection)
			end
		end
		if active() then task.wait(15) end
	end
end

const function Close()
	generation += 1
	Tasks.Cancel("websocket")
	const old = socket
	socket = nil
	if old then
		clear_follow()
		pcall(old.Close, old)
	end
end

const function Refresh()
	Close()
	if State.Active and not State.Paused and StateConfig.enable_websocket then
		const id = generation
		Tasks.Add("websocket", function() connect(id) end)
	end
end

return {
	Close = Close,
	Connect = Refresh,
	FollowPlayer = FollowPlayer,
	Send = Send,
}
