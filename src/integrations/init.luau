const function GetUrl(subdomain: string, t: string?): string
	if subdomain == "script.lua" then
		return require("@s/features/rejoin_url").Source()
	elseif t == "dashboard" then
		return `https://gumtune.net/{subdomain}`
	elseif t == "dashboard_api" then
		return `https://api.gumtune.net/{subdomain}`
	elseif t == "dashboard_websocket" then
		return `wss://api.gumtune.net/websocket/{subdomain}`
	elseif t == "websocket" then
		return `ws://88.99.190.15:8080/{subdomain}`
	else
		return `https://chris12089.github.io/atlas/{subdomain}`
	end
end

const request_fn = request or http_request
const State = require("@s/state")

const function HttpRequest(data: { [string]: any }, message: string): (string?, number?)
	if State.Paused or not State.Active then
		return nil, nil
	end

	const ok, req = pcall(request_fn, data)
	if not ok or type(req) ~= "table" then
		if State.Console then State.Console.Error(message, "请求失败") end
		return nil, nil
	end
	const status = tonumber(req.StatusCode or req.status_code or req.Status)
	if not status or status < 200 or status >= 300 or status % 1 ~= 0 then
		if State.Console then State.Console.Error(message, status or "状态码无效") end
		return nil, status
	end
	return req.Body or req.body or "", status
end

return {
	GetUrl = GetUrl,
	Req = HttpRequest,
}
